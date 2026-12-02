import SwiftUI

@MainActor
struct SpotlightOverlayView<Callout: View, Chrome: View>: View {
    @ObservedObject var controller: SpotlightController
    let style: SpotlightStyleToken
    let callout: (SpotlightCalloutContext) -> Callout
    let chrome: (SpotlightCalloutContext) -> Chrome

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var calloutHeight: CGFloat = 1
    @State private var displayedStep: DisplayedStep?
    @State private var calloutOpacity = 0.0
    @State private var cutoutProgress = 1.0
    @State private var settledToken: UUID?
    @State private var measuredToken: UUID?
    @State private var isCalloutInteractive = false
    @State private var animationPhase = 0.0
    @State private var phaseCompletion: (() -> Void)?
    @AccessibilityFocusState private var isCalloutFocused: Bool

    var body: some View {
        GeometryReader { container in
            overlay(safeAreaInsets: container.safeAreaInsets)
                .ignoresSafeArea(.container)
        }
        .onAppear { controller.presentationDidAppear() }
    }

    private func overlay(safeAreaInsets: EdgeInsets) -> some View {
        GeometryReader { geo in
            let origin = geo.frame(in: .global).origin
            let safeRect = CGRect(origin: .zero, size: geo.size).inset(by: safeAreaInsets)
            ZStack {
                if let displayedStep {
                    let cutout = displayedStep.target.frame.offsetBy(dx: -origin.x, dy: -origin.y)
                    let context = context(displayedStep, cutout: cutout, size: geo.size)
                    mask(cutout: cutout, radius: displayedStep.target.cornerRadius)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if controller.behavior.advancesOnBackgroundTap { context.advance() }
                        }
                        .accessibilityHidden(true)
                    calloutLayer(context, token: displayedStep.token, cutout: cutout, safeRect: safeRect)
                        .opacity(calloutOpacity)
                        .allowsHitTesting(isCalloutInteractive)
                        .accessibilityHidden(!isCalloutInteractive)
                    chrome(context)
                        .padding(safeAreaInsets)
                } else {
                    style.backdrop.color.opacity(style.backdrop.opacity)
                    ProgressView()
                        .accessibilityLabel(Text("Waiting for the highlighted element"))
                }
            }
            .modifier(SpotlightAnimationObserver(phase: animationPhase) { finishedPhase in
                guard animationPhase == finishedPhase, let completion = phaseCompletion else { return }
                phaseCompletion = nil
                completion()
            })
            .accessibilityAction(.escape) { controller.cancel() }
            .onSpotlightValueChange(of: controller.stepToken) { token in
                if controller.isTransitioningOut { hideCurrentStep(for: token) }
            }
            .onSpotlightValueChange(of: isCalloutReady, initial: true) { ready in
                if ready { showCalloutIfReady() }
            }
            .onSpotlightValueChange(of: readyStep, initial: true) { ready in
                guard let ready else { return }
                display(ready)
            }
        }
    }
}

private extension SpotlightOverlayView {
    struct CalloutMeasurement: Equatable {
        let token: UUID
        let height: CGFloat
    }

    struct DisplayedStep: Equatable {
        let token: UUID
        let step: SpotlightStep
        let index: Int
        let count: Int
        let isSkippable: Bool
        let target: SpotlightResolvedTarget
    }

    var readyStep: DisplayedStep? {
        guard !controller.isPreparingTarget, !controller.isTransitioningOut, let step = controller.currentStep,
              let target = controller.resolvedTarget else { return nil }
        return DisplayedStep(token: controller.stepToken, step: step, index: controller.currentIndex,
                             count: controller.stepCount, isSkippable: controller.isSkippable, target: target)
    }

    var motion: SpotlightMotion { style.motion.respectingReduceMotion(reduceMotion) }
    var calloutAnimation: Animation? { motion.curve.animation(duration: motion.calloutDuration) }
    var cutoutAnimation: Animation? { motion.curve.animation(duration: motion.cutoutDuration) }

    var isCalloutReady: Bool {
        guard let displayedStep else { return false }
        return controller.isActive && controller.isPresentationReady && !controller.isTransitioningOut
            && controller.stepToken == displayedStep.token && settledToken == displayedStep.token
            && measuredToken == displayedStep.token && calloutOpacity == 0
    }

    func animate(_ animation: Animation?, _ changes: () -> Void, completion: @escaping () -> Void) {
        guard let animation else {
            // There is no running animation to remove or await in this mode.
            withAnimation(nil, changes)
            completion()
            return
        }
        if #available(iOS 17, *) {
            withAnimation(animation, completionCriteria: .removed, changes, completion: completion)
        } else {
            phaseCompletion = completion
            withAnimation(animation) {
                changes()
                animationPhase += 1
            }
        }
    }

    func hideCurrentStep(for token: UUID) {
        settledToken = nil
        isCalloutInteractive = false
        isCalloutFocused = false
        animate(calloutAnimation) {
            calloutOpacity = 0
        } completion: {
            guard controller.isActive, controller.stepToken == token else { return }
            if style.transition == .move {
                controller.transitionDidHide(token: token)
            } else {
                animate(cutoutAnimation) {
                    cutoutProgress = 0
                } completion: {
                    controller.transitionDidHide(token: token)
                }
            }
        }
    }

    func display(_ ready: DisplayedStep) {
        guard displayedStep?.token != ready.token else {
            // Live geometry already follows its owner; never animate each measurement again.
            withAnimation(nil) { displayedStep = ready }
            return
        }
        let isFirst = displayedStep == nil
        settledToken = nil
        measuredToken = nil
        isCalloutInteractive = false
        calloutOpacity = 0
        if isFirst || style.transition != .move {
            withAnimation(nil) { displayedStep = ready }
        }
        animate(isFirst ? nil : cutoutAnimation) {
            displayedStep = ready
            cutoutProgress = 1
        } completion: {
            guard controller.isActive, controller.stepToken == ready.token else { return }
            settledToken = ready.token
        }
    }

    func showCalloutIfReady() {
        guard isCalloutReady, let displayedStep else { return }
        let token = displayedStep.token
        animate(calloutAnimation) {
            calloutOpacity = 1
        } completion: {
            guard controller.isActive, controller.stepToken == token, !controller.isTransitioningOut else { return }
            isCalloutInteractive = true
            isCalloutFocused = true
            controller.reveal(token: token)
        }
    }

    func mask(cutout: CGRect, radius: CGFloat) -> some View {
        ZStack {
            style.backdrop.color.opacity(style.backdrop.opacity)
            RoundedRectangle(cornerRadius: radius)
                .frame(width: cutout.width, height: cutout.height)
                .scaleEffect(style.transition == .scale ? cutoutProgress : 1)
                .opacity(style.transition == .fade ? cutoutProgress : 1)
                .position(x: cutout.midX, y: cutout.midY)
                .blendMode(.destinationOut)
        }
        .compositingGroup()
    }

    func calloutLayer(_ context: SpotlightCalloutContext, token: UUID, cutout: CGRect, safeRect: CGRect) -> some View {
        let frame = SpotlightLayout.callout(cutout: cutout, safeRect: safeRect, height: calloutHeight, style: style)
        return ScrollView {
            callout(context)
                .frame(maxWidth: .infinity)
                .fixedSize(horizontal: false, vertical: true)
                .background {
                    GeometryReader { measurement in
                        Color.clear.onSpotlightValueChange(of: CalloutMeasurement(token: token, height: measurement.size.height), initial: true) { value in
                            calloutHeight = value.height
                            measuredToken = value.token
                        }
                    }
                }
        }
        .spotlightScrollBounce()
        .frame(width: frame.width, height: frame.height)
        .position(x: frame.midX, y: frame.midY)
        .accessibilityElement(children: .contain)
        .accessibilityFocused($isCalloutFocused)
    }

    func context(_ displayed: DisplayedStep, cutout: CGRect, size: CGSize) -> SpotlightCalloutContext {
        SpotlightCalloutContext(
            step: displayed.step, index: displayed.index, count: displayed.count,
            isSkippable: displayed.isSkippable, cutoutFrame: cutout, containerSize: size,
            advance: {
                guard isCalloutInteractive, controller.stepToken == displayed.token, !controller.isPreparingTarget else { return }
                controller.advance()
            }, skip: controller.skip, finish: {
                guard isCalloutInteractive, controller.stepToken == displayed.token, !controller.isPreparingTarget else { return }
                controller.finish()
            }
        )
    }
}
