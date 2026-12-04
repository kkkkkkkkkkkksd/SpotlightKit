import Combine
import UIKit

/// One controller per presentation host. All entry points share the same lifecycle.
@MainActor
public final class SpotlightController: ObservableObject {
    @Published public private(set) var currentStep: SpotlightStep?
    @Published public private(set) var currentIndex = 0
    @Published public private(set) var isPresented = false
    @Published public private(set) var stepToken = UUID()
    public let behavior: SpotlightBehavior
    /// Defaults for the next tour. Changes during a tour take effect on its next start.
    public var style: SpotlightStyleToken {
        willSet { objectWillChange.send() }
    }

    private var sequence: SpotlightSequence?
    private var revealed = false
    private var screenVisible = false
    private var presentationVisible = false
    private var awaitsDismissal = false
    private var pendingStart: Task<Void, Never>?
    private var pendingCompletion: (() -> Void)?
    private var onEvent: ((SpotlightEvent) -> Void)?
    private var onFinish: ((SpotlightFinishReason) -> Void)?
    private let store: SpotlightStore
    private var activeStyle: SpotlightStyleToken?
    @Published private var externalTargets: [AnyHashable: SpotlightExternalTarget] = [:]
    @Published private var bridgedTargets: [UUID: SpotlightBridgedTarget] = [:]
    @Published private(set) var resolvedTarget: SpotlightResolvedTarget?
    @Published private(set) var isPreparingTarget = false
    @Published private(set) var isTransitioningOut = false
    @Published private(set) var isPresentationReady = false

    public nonisolated init(
        style: SpotlightStyleToken = .default,
        store: SpotlightStore = .userDefaults(),
        behavior: SpotlightBehavior = .init()
    ) {
        self.style = style
        self.store = store
        self.behavior = behavior
    }

    public var isActive: Bool { currentStep != nil }
    public var isSkippable: Bool { sequence?.isSkippable ?? false }
    public var stepCount: Int { sequence?.steps.count ?? 0 }
    public var isFirstStep: Bool { currentIndex == 0 }
    public var isLastStep: Bool { currentIndex == stepCount - 1 }
    var presentationStyle: SpotlightStyleToken { activeStyle ?? style }

    /// A positive delay reserves the host. Once it elapses, the controller checks screen
    /// visibility before preparing the target. An accepted request that cannot start
    /// finishes with .cancelled. Zero delay checks visibility immediately.
    @discardableResult
    public func start(
        _ sequence: SpotlightSequence,
        delay: Double? = nil,
        onEvent: ((SpotlightEvent) -> Void)? = nil,
        onFinish: ((SpotlightFinishReason) -> Void)? = nil
    ) -> Bool {
        let delay = delay ?? behavior.startDelay
        guard delay.isFinite, delay < Double(Int64.max),
              pendingStart == nil, !isActive, !awaitsDismissal, !sequence.steps.isEmpty,
              delay > 0 || canStartOnScreen,
              Set(sequence.steps.map(\.id)).count == sequence.steps.count,
              canShow(sequence) else {
            return false
        }
        self.onFinish = onFinish
        if delay > 0 {
            pendingStart = Task { [weak self] in
                do { try await Task.sleep(for: .seconds(delay)) } catch { return }
                guard let self, !Task.isCancelled else { return }
                guard canStartOnScreen, canShow(sequence) else {
                    cancel()
                    return
                }
                pendingStart = nil
                begin(sequence, onEvent: onEvent)
            }
        } else {
            begin(sequence, onEvent: onEvent)
        }
        return true
    }

    public func advance() {
        moveForward(reason: .advanced)
    }

    public func finish() { end(.finishRequested) }
    public func cancel() {
        guard let pendingStart else {
            end(.cancelled)
            return
        }
        pendingStart.cancel()
        self.pendingStart = nil
        let completion = onFinish
        onFinish = nil
        completion?(.cancelled)
    }

    public func skip() {
        guard isSkippable else { return }
        end(.skipped)
    }

    public func setExternalTarget<Target: Hashable>(
        _ id: Target,
        shape: SpotlightHighlightShape? = nil,
        highlightPadding: SpotlightHighlightPadding? = nil,
        frameProvider: @escaping (UIWindow) -> CGRect?
    ) {
        externalTargets[AnyHashable(id)] = SpotlightExternalTarget(
            shape: shape, highlightPadding: highlightPadding, frameProvider: frameProvider
        )
    }

    public func removeExternalTarget<Target: Hashable>(_ id: Target) {
        externalTargets[AnyHashable(id)] = nil
    }

    func externalTarget(for id: AnyHashable) -> SpotlightExternalTarget? {
        if let registered = externalTargets[id] { return registered }
        guard let tab = id.base as? SpotlightTabItem else { return nil }
        return SpotlightExternalTarget(shape: nil, highlightPadding: nil, frameProvider: tab.frame(in:))
    }

    func registerBridgedTarget(_ target: SpotlightBridgedTarget, id: UUID) {
        guard bridgedTargets[id]?.hasSameGeometry(as: target) != true else { return }
        bridgedTargets[id] = target
    }

    func removeBridgedTarget(_ id: UUID) {
        guard bridgedTargets[id] != nil else { return }
        bridgedTargets[id] = nil
    }

    func bridgedTargets(for id: AnyHashable, in window: UIWindow?) -> [SpotlightBridgedTarget] {
        guard let window else { return [] }
        return bridgedTargets.values
            .filter { $0.target == id && $0.view?.window === window }
            .sorted { ($0.frame.minY, $0.frame.minX) < ($1.frame.minY, $1.frame.minX) }
    }

    func updateTarget(_ target: SpotlightResolvedTarget?, token: UUID) {
        guard token == stepToken, isActive else { return }
        if resolvedTarget != target { resolvedTarget = target }
        if target != nil, !isPreparingTarget, !isPresented { isPresented = true }
    }

    func targetPreparationDidComplete(token: UUID) {
        guard token == stepToken, isActive, !isTransitioningOut else { return }
        isPreparingTarget = false
        if resolvedTarget != nil { isPresented = true }
    }

    func transitionDidHide(token: UUID) {
        guard token == stepToken, isActive else { return }
        isTransitioningOut = false
    }

    func reveal(token: UUID) {
        guard token == stepToken, !isPreparingTarget, resolvedTarget != nil, !revealed, let step = currentStep else { return }
        revealed = true
        onEvent?(.opened(step))
    }

    func targetTimedOut(token: UUID) {
        guard token == stepToken, isActive, resolvedTarget == nil else { return }
        switch behavior.missingTarget {
        case .cancel: end(.targetUnavailable)
        case .skipStep: moveForward(reason: .targetUnavailable)
        }
    }

    func screenDidAppear() { screenVisible = true }

    func screenDidDisappear() {
        screenVisible = false
        // The overlay can hide its own source after UIKit begins presenting it.
        let isShowingOverlay = behavior.requiresVisibleScreen ? presentationVisible : isPresented
        if !isShowingOverlay { cancel() }
    }

    func presentationDidAppear() { presentationVisible = true }

    func presentationDidFinishAppearing() {
        guard isPresented, isActive else { return }
        isPresentationReady = true
    }

    func presentationDidDismiss() {
        presentationVisible = false
        isPresentationReady = false
        activeStyle = nil
        // Covers an OS-driven dismissal as well as an explicit controller action.
        if isActive { end(.cancelled) }
        awaitsDismissal = false
        let completion = pendingCompletion
        pendingCompletion = nil
        completion?()
    }

    private var canStartOnScreen: Bool { !behavior.requiresVisibleScreen || screenVisible }

    private func canShow(_ sequence: SpotlightSequence) -> Bool {
        !store.isCompleted(sequence.id) && !store.isSkipped(sequence.id) && !store.isDisabled()
    }

    private func begin(_ sequence: SpotlightSequence, onEvent: ((SpotlightEvent) -> Void)?) {
        self.sequence = sequence
        self.onEvent = onEvent
        activeStyle = style
        currentIndex = 0
        activate(sequence.steps[0])
    }

    private func activate(_ step: SpotlightStep) {
        currentStep = step
        stepToken = UUID()
        revealed = false
        resolvedTarget = nil
        isPreparingTarget = true
        isTransitioningOut = presentationVisible
    }

    private func moveForward(reason: SpotlightStepExitReason) {
        guard let sequence, let step = currentStep else { return }
        guard currentIndex + 1 < sequence.steps.count else {
            end(reason)
            return
        }
        let handler = onEvent
        currentIndex += 1
        activate(sequence.steps[currentIndex])
        let nextToken = stepToken
        handler?(.leaving(step, reason))
        // An event observer may already have cancelled or advanced the new step.
        if reason == .advanced, stepToken == nextToken {
            step.onAdvance?()
        }
    }

    private func end(_ stepExit: SpotlightStepExitReason) {
        guard let sequence, let step = currentStep else { return }
        let reason = stepExit.sequenceOutcome
        let eventHandler = onEvent
        let finishHandler = onFinish
        switch reason {
        case .completed: store.markCompleted(sequence.id)
        case .skipped:
            store.markSkipped(sequence.id)
            if behavior.skipScope == .allSequences { store.disable() }
        case .cancelled, .targetUnavailable: break
        }
        currentStep = nil
        resolvedTarget = nil
        isPreparingTarget = false
        isTransitioningOut = false
        isPresentationReady = false
        self.sequence = nil
        onEvent = nil
        onFinish = nil
        currentIndex = 0
        stepToken = UUID()
        isPresented = false
        awaitsDismissal = presentationVisible
        if !awaitsDismissal { activeStyle = nil }
        if awaitsDismissal { pendingCompletion = { finishHandler?(reason) } }
        eventHandler?(.leaving(step, stepExit))
        if !awaitsDismissal { finishHandler?(reason) }
    }
}
