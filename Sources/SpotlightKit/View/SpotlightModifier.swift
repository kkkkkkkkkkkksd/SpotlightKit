import SwiftUI

@MainActor
struct SpotlightModifier<Tip: View, Overlay: View>: ViewModifier {
    @ObservedObject var controller: SpotlightController
    private var style: SpotlightStyleToken { controller.presentationStyle }
    private var motion: SpotlightMotion { style.motion.respectingReduceMotion(reduceMotion) }
    let overlayContent: (SpotlightTipContext) -> Overlay
    let tip: (SpotlightTipContext) -> Tip

    @State private var window: UIWindow?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.locale) private var locale
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        // Observe attachment in the modifier body, before the first step requests an external target.
        let hostWindow = window
        return ScrollViewReader { proxy in
            content
                .background(SpotlightWindowReader { window = $0 })
                .overlayPreferenceValue(SpotlightPreferenceKey.self) { anchors in
                    GeometryReader { geo in
                        reporter(anchors: anchors, geo: geo, proxy: proxy, window: hostWindow)
                    }
                    .allowsHitTesting(false)
                }
                .background {
                    SpotlightPresentation(
                        isPresented: controller.isPresented,
                        animates: motion.isAnimated,
                        onPresent: controller.presentationDidAppear,
                        onPresented: controller.presentationDidFinishAppearing,
                        onDismiss: controller.presentationDidDismiss
                    ) {
                        SpotlightOverlayView(controller: controller, style: style, tip: tip, overlayContent: overlayContent)
                            .environment(\.dynamicTypeSize, dynamicTypeSize)
                            .environment(\.layoutDirection, layoutDirection)
                            .environment(\.locale, locale)
                            .environment(\.colorScheme, colorScheme)
                    }
                }
                .onDisappear {
                    // Presenting the cover can hide its source. Only cancel when no cover owns the flow.
                    if !controller.isPresented { controller.cancel() }
                }
        }
    }
}

private extension SpotlightModifier {
    @ViewBuilder
    func reporter(anchors: [AnyHashable: [SpotlightAnchor]], geo: GeometryProxy, proxy: ScrollViewProxy, window: UIWindow?) -> some View {
        let token = controller.stepToken
        let targetAnchors = controller.currentStep.flatMap { anchors[$0.target] } ?? []
        let bridged = controller.currentStep.map { controller.bridgedTargets(for: $0.target, in: window) } ?? []
        let prepare = targetAnchors.first?.prepare ?? bridged.first?.view?.prepare
        let scrollTarget = targetAnchors.first?.scrollTarget ?? bridged.first?.view?.scrollTarget
        let external = controller.currentStep.flatMap { controller.externalTarget(for: $0.target) }
        let target = resolvedTarget(anchors: targetAnchors, bridged: bridged, external: external, geo: geo, window: window)
        Color.clear
            .onSpotlightValueChange(of: TargetMeasurement(token: token, target: target), initial: true) { measurement in
                controller.updateTarget(measurement.target, token: measurement.token)
            }
            .task(id: PreparationID(token: token, hasCustomPreparation: prepare != nil,
                                   hasScrollTarget: scrollTarget != nil, awaitingExit: controller.isTransitioningOut)) {
                guard controller.isActive, !controller.isTransitioningOut else { return }
                if let prepare {
                    prepare()
                } else if controller.behavior.scrollsToTarget, external == nil, let step = controller.currentStep {
                    if let scrollTarget {
                        await scrollTarget.reveal(duration: motion.scrollDuration, curve: motion.curve.uiCurve)
                    } else {
                        // Materialize a lazy target without starting an unobservable UIKit scroll animation.
                        proxy.scrollTo(SpotlightScrollID(id: step.target), anchor: .center)
                    }
                    guard !Task.isCancelled else { return }
                }
                controller.targetPreparationDidComplete(token: token)
            }
            .task(id: TimeoutID(token: token, hasTarget: target != nil, isPreparing: controller.isPreparingTarget)) {
                guard controller.isActive, !controller.isPreparingTarget, target == nil else { return }
                do { try await Task.sleep(for: controller.behavior.targetTimeout) }
                catch { return }
                guard !Task.isCancelled else { return }
                controller.targetTimedOut(token: token)
            }
    }

    func resolvedTarget(
        anchors: [SpotlightAnchor], bridged: [SpotlightBridgedTarget],
        external: SpotlightExternalTarget?, geo: GeometryProxy, window: UIWindow?
    ) -> SpotlightResolvedTarget? {
        guard let step = controller.currentStep else { return nil }
        let hostFrame = geo.frame(in: .global)
        let swiftUIFrame = anchors.reduce(CGRect.null) { $0.union(geo[$1.anchor]) }
            .offsetBy(dx: hostFrame.minX, dy: hostFrame.minY)
            .intersection(hostFrame)
        let bridgedFrame = bridged.reduce(CGRect.null) { rect, target in
            guard let window, let frame = target.view?.visibleFrame(in: window, hostFrame: hostFrame) else { return rect }
            return rect.union(frame)
        }
        let frame: CGRect
        let shape: SpotlightHighlightShape
        let highlightPadding: CGFloat
        if !anchors.isEmpty || !bridged.isEmpty {
            frame = swiftUIFrame.union(bridgedFrame)
            shape = step.shape ?? anchors.first?.shape ?? bridged.first?.shape ?? style.shape
            highlightPadding = step.highlightPadding ?? anchors.first?.highlightPadding ?? bridged.first?.highlightPadding ?? style.highlightPadding
        } else if let window, let external, let externalFrame = external.frameProvider(window) {
            frame = externalFrame.intersection(window.bounds)
            shape = step.shape ?? external.shape ?? style.shape
            highlightPadding = step.highlightPadding ?? external.highlightPadding ?? style.highlightPadding
        } else { return nil }
        return SpotlightLayout.target(rect: frame, shape: shape, highlightPadding: highlightPadding)
    }
}

private struct TargetMeasurement: Equatable {
    let token: UUID
    let target: SpotlightResolvedTarget?
}

private struct PreparationID: Equatable {
    let token: UUID
    let hasCustomPreparation: Bool
    let hasScrollTarget: Bool
    let awaitingExit: Bool
}

private struct TimeoutID: Equatable {
    let token: UUID
    let hasTarget: Bool
    let isPreparing: Bool
}
