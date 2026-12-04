import XCTest
import SwiftUI
@testable import SpotlightKit

@MainActor
final class SpotlightControllerTests: XCTestCase {
    private enum Target: String, SpotlightTarget { case calendar, diary, search, filters }

    func testNextCannotPrepareUntilOutgoingTipHasHidden() {
        let controller = SpotlightController(store: .ephemeral)
        controller.start(sequence())
        controller.updateTarget(target, token: controller.stepToken)
        controller.targetPreparationDidComplete(token: controller.stepToken)
        controller.presentationDidAppear()
        controller.presentationDidFinishAppearing()
        let previous = controller.stepToken
        controller.advance()
        XCTAssertTrue(controller.isTransitioningOut)
        controller.targetPreparationDidComplete(token: controller.stepToken)
        XCTAssertTrue(controller.isPreparingTarget)
        controller.transitionDidHide(token: previous)
        XCTAssertTrue(controller.isTransitioningOut)
        controller.transitionDidHide(token: controller.stepToken)
        XCTAssertFalse(controller.isTransitioningOut)
        controller.targetPreparationDidComplete(token: controller.stepToken)
        XCTAssertFalse(controller.isPreparingTarget)
        controller.cancel()
        controller.presentationDidFinishAppearing()
        XCTAssertFalse(controller.isPresentationReady)
    }

    func testInitialTargetWaitsForScrollCompletionBeforePresentation() {
        let controller = SpotlightController(store: .ephemeral)
        var events: [SpotlightEvent] = []
        controller.start(sequence(), onEvent: { events.append($0) })
        controller.updateTarget(target, token: controller.stepToken)
        controller.reveal(token: controller.stepToken)
        XCTAssertFalse(controller.isPresented)
        XCTAssertTrue(events.isEmpty)
        controller.targetPreparationDidComplete(token: controller.stepToken)
        XCTAssertTrue(controller.isPresented)
        controller.reveal(token: controller.stepToken)
        XCTAssertEqual(events.count, 1)
    }

    func testNextKeepsPresentationWhileWaitingAndIgnoresOldScrollCompletion() {
        let controller = SpotlightController(store: .ephemeral)
        let steps = sequence()
        var events: [SpotlightEvent] = []
        controller.start(steps, onEvent: { events.append($0) })
        let oldToken = controller.stepToken
        controller.updateTarget(target, token: oldToken)
        controller.targetPreparationDidComplete(token: oldToken)
        controller.advance()
        XCTAssertTrue(controller.isPresented)
        XCTAssertTrue(controller.isPreparingTarget)
        controller.targetPreparationDidComplete(token: oldToken)
        XCTAssertTrue(controller.isPreparingTarget)
        controller.updateTarget(target, token: controller.stepToken)
        controller.reveal(token: controller.stepToken)
        XCTAssertEqual(events, [.leaving(steps.steps[0], .advanced)])
        controller.targetPreparationDidComplete(token: controller.stepToken)
        controller.reveal(token: controller.stepToken)
        XCTAssertEqual(events.last, .opened(steps.steps[1]))
        controller.cancel()
        controller.targetPreparationDidComplete(token: controller.stepToken)
        XCTAssertFalse(controller.isPresented)
    }

    private func sequence(_ id: String = "home", isSkippable: Bool = true) -> SpotlightSequence {
        SpotlightSequence(id: id, isSkippable: isSkippable) {
            SpotlightStep(target: Target.calendar)
            SpotlightStep(target: Target.diary)
        }
    }

    func testUnrepresentableDelayIsRejectedWithoutReservingController() {
        let controller = SpotlightController(store: .ephemeral)
        let flow = sequence()
        for delay in [Double.nan, .infinity, .greatestFiniteMagnitude] {
            XCTAssertFalse(controller.start(flow, delay: delay))
        }
        XCTAssertTrue(controller.start(flow))
    }

    func testZeroDelayOverridesConfiguredPause() {
        let controller = SpotlightController(store: .ephemeral, behavior: .init(startDelay: 10))
        let flow = sequence()
        XCTAssertTrue(controller.start(flow, delay: 0))
        XCTAssertEqual(controller.currentStep?.id, flow.steps.first?.id)
    }

    func testConfiguredDelayWaitsBeforePreparingFirstStep() async throws {
        let controller = SpotlightController(store: .ephemeral, behavior: .init(startDelay: 0.05))
        let flow = sequence()
        XCTAssertTrue(controller.start(flow))
        XCTAssertNil(controller.currentStep)
        XCTAssertFalse(controller.start(flow))
        try await Task.sleep(for: .milliseconds(150))
        XCTAssertEqual(controller.currentStep?.id, flow.steps.first?.id)
    }

    func testScreenCanAppearDuringDelayBeforeTargetIsReady() async throws {
        let controller = SpotlightController(store: .ephemeral, behavior: .init(requiresVisibleScreen: true, startDelay: 0.05))
        let flow = sequence()
        XCTAssertTrue(controller.start(flow))
        controller.screenDidAppear()
        XCTAssertNil(controller.currentStep)
        try await Task.sleep(for: .milliseconds(150))
        XCTAssertEqual(controller.currentStep?.id, flow.steps.first?.id)
        controller.targetPreparationDidComplete(token: controller.stepToken)
        XCTAssertFalse(controller.isPresented)
        controller.updateTarget(target, token: controller.stepToken)
        XCTAssertTrue(controller.isPresented)
    }

    func testDelayedStartWithHiddenScreenFinishesWithoutOpening() async throws {
        let controller = SpotlightController(store: .ephemeral, behavior: .init(requiresVisibleScreen: true))
        let flow = sequence()
        var outcomes: [SpotlightFinishReason] = []
        XCTAssertTrue(controller.start(flow, delay: 0.05, onEvent: { _ in
            XCTFail("No step should open on a hidden screen")
        }, onFinish: { outcomes.append($0) }))
        try await Task.sleep(for: .milliseconds(150))
        XCTAssertEqual(outcomes, [.cancelled])
        XCTAssertNil(controller.currentStep)
        controller.screenDidAppear()
        XCTAssertTrue(controller.start(flow))
    }

    func testLeavingDuringDelayCancelsWithoutOpeningOrBlockingNextStart() async throws {
        let controller = SpotlightController(store: .ephemeral, behavior: .init(requiresVisibleScreen: true))
        let flow = sequence()
        var outcomes: [SpotlightFinishReason] = []
        controller.screenDidAppear()
        XCTAssertTrue(controller.start(flow, delay: 0.05, onEvent: { _ in
            XCTFail("No step should open or close during the pause")
        }, onFinish: { outcomes.append($0) }))
        controller.screenDidDisappear()
        XCTAssertEqual(outcomes, [.cancelled])
        XCTAssertFalse(controller.start(flow, delay: 0))
        controller.screenDidAppear()
        XCTAssertTrue(controller.start(sequence("next")))
        let token = controller.stepToken
        try await Task.sleep(for: .milliseconds(150))
        XCTAssertEqual(controller.stepToken, token)
        XCTAssertEqual(outcomes, [.cancelled])
    }

    func testStartWaitsForTargetInsteadOfPresentingWholeScreen() {
        let controller = SpotlightController(store: .ephemeral)
        XCTAssertTrue(controller.start(sequence()))
        XCTAssertTrue(controller.isActive)
        XCTAssertFalse(controller.isPresented)
        XCTAssertEqual(controller.currentStep?.target as? Target, Target.calendar)
        XCTAssertEqual(controller.currentIndex, 0)
        XCTAssertTrue(controller.isFirstStep)
    }

    func testRevealIsEmittedOnceAfterTargetAndPresentationAreReady() {
        var events: [SpotlightEvent] = []
        let controller = SpotlightController(store: .ephemeral)
        let sequence = sequence()
        controller.start(sequence, onEvent: { events.append($0) })
        controller.reveal(token: controller.stepToken)
        XCTAssertTrue(events.isEmpty)
        controller.updateTarget(target, token: controller.stepToken)
        controller.targetPreparationDidComplete(token: controller.stepToken)
        XCTAssertTrue(controller.isPresented)
        controller.reveal(token: controller.stepToken)
        controller.reveal(token: controller.stepToken)
        XCTAssertEqual(events, [.opened(sequence.steps[0])])
    }

    func testExplicitFinishOnLastStepEmitsFinishRequestedOnce() {
        var events: [SpotlightEvent] = []
        var finished: [SpotlightFinishReason] = []
        let controller = SpotlightController(store: .ephemeral)
        let sequence = sequence()
        controller.start(sequence, onEvent: { events.append($0) }, onFinish: { finished.append($0) })
        controller.advance()
        XCTAssertEqual(controller.currentStep, sequence.steps[1])
        XCTAssertTrue(controller.isLastStep)
        XCTAssertTrue(finished.isEmpty)
        controller.finish()
        controller.finish()
        controller.advance()
        XCTAssertEqual(events, [.leaving(sequence.steps[0], .advanced), .leaving(sequence.steps[1], .finishRequested)])
        XCTAssertEqual(finished, [.completed])
        XCTAssertFalse(controller.isActive)
        XCTAssertFalse(controller.isPresented)
        XCTAssertEqual(controller.stepCount, 0)
    }

    func testCompletionRunsAfterPresentationDismissalAndCanStartNextSequence() {
        let controller = SpotlightController(store: .ephemeral)
        var finished: [SpotlightFinishReason] = []
        let steps = sequence()
        var events: [SpotlightEvent] = []
        controller.start(steps, onEvent: { events.append($0) }, onFinish: { reason in
            finished.append(reason)
            controller.start(self.sequence("next"))
        })
        controller.updateTarget(target, token: controller.stepToken)
        controller.targetPreparationDidComplete(token: controller.stepToken)
        controller.presentationDidAppear()
        controller.finish()
        XCTAssertTrue(finished.isEmpty)
        XCTAssertEqual(events, [.leaving(steps.steps[0], .finishRequested)])
        XCTAssertFalse(controller.start(sequence("too-early")))
        controller.presentationDidDismiss()
        XCTAssertEqual(finished, [.completed])
        XCTAssertTrue(controller.isActive)
        controller.cancel()
    }

    func testSystemDismissalCancelsAndAllowsRestartWithoutCompleting() {
        var completions: [String] = []
        var exits: [SpotlightFinishReason] = []
        let store = SpotlightStore(isCompleted: { _ in false }, markCompleted: { completions.append($0) },
                                   isSkipped: { _ in false }, markSkipped: { _ in XCTFail("Unexpected skip") })
        let controller = SpotlightController(store: store)
        controller.start(sequence(), onFinish: { exits.append($0) })
        controller.updateTarget(target, token: controller.stepToken)
        controller.targetPreparationDidComplete(token: controller.stepToken)
        controller.presentationDidAppear()
        controller.presentationDidDismiss()
        XCTAssertFalse(controller.isActive)
        XCTAssertFalse(controller.isPresented)
        XCTAssertEqual(exits, [.cancelled])
        XCTAssertTrue(completions.isEmpty)
        XCTAssertTrue(controller.start(sequence()))
    }

    func testCancelDoesNotPersistCompletionAndEmitsLeaveOnce() {
        var completed: [String] = []
        var events: [SpotlightEvent] = []
        let store = SpotlightStore(isCompleted: { _ in false }, markCompleted: { completed.append($0) },
                                   isSkipped: { _ in false }, markSkipped: { _ in XCTFail("Unexpected skip") })
        let controller = SpotlightController(store: store)
        let sequence = sequence()
        controller.start(sequence, onEvent: { events.append($0) })
        controller.cancel()
        controller.cancel()
        XCTAssertEqual(events, [.leaving(sequence.steps[0], .cancelled)])
        XCTAssertTrue(completed.isEmpty)
        XCTAssertTrue(controller.start(sequence))
    }

    func testMissingTargetDeadlineCancelsWithoutCompleting() {
        var reasons: [SpotlightFinishReason] = []
        let controller = SpotlightController(store: .ephemeral)
        let steps = sequence()
        var events: [SpotlightEvent] = []
        controller.start(steps, onEvent: { events.append($0) }, onFinish: { reasons.append($0) })
        controller.targetTimedOut(token: controller.stepToken)
        XCTAssertEqual(events, [.leaving(steps.steps[0], .targetUnavailable)])
        XCTAssertEqual(reasons, [.targetUnavailable])
        XCTAssertFalse(controller.isActive)
        XCTAssertFalse(controller.isPresented)
    }

    func testLateGeometryAndTimeoutCannotAffectAnotherStep() {
        let controller = SpotlightController(store: .ephemeral)
        controller.start(sequence())
        let oldToken = controller.stepToken
        controller.advance()
        controller.updateTarget(target, token: oldToken)
        controller.targetTimedOut(token: oldToken)
        XCTAssertNil(controller.resolvedTarget)
        XCTAssertTrue(controller.isActive)
        XCTAssertEqual(controller.currentStep?.target as? Target, Target.diary)
    }

    func testAvailableTargetIgnoresDeadline() {
        let controller = SpotlightController(store: .ephemeral)
        controller.start(sequence())
        controller.updateTarget(target, token: controller.stepToken)
        controller.targetPreparationDidComplete(token: controller.stepToken)
        controller.targetTimedOut(token: controller.stepToken)
        XCTAssertTrue(controller.isActive)
    }

    func testMissingTargetCanSkipToNextStep() {
        let controller = SpotlightController(store: .ephemeral, behavior: .init(missingTarget: .skipStep))
        let sequence = sequence()
        var events: [SpotlightEvent] = []
        var finished: [SpotlightFinishReason] = []
        controller.start(sequence, onEvent: { events.append($0) }, onFinish: { finished.append($0) })
        controller.targetTimedOut(token: controller.stepToken)
        XCTAssertEqual(controller.currentStep?.target as? Target, Target.diary)
        XCTAssertEqual(events, [.leaving(sequence.steps[0], .targetUnavailable)])
        XCTAssertTrue(finished.isEmpty)

        controller.targetTimedOut(token: controller.stepToken)
        XCTAssertEqual(events.last, .leaving(sequence.steps[1], .targetUnavailable))
        XCTAssertEqual(finished, [.targetUnavailable])
        XCTAssertFalse(controller.isActive)
    }

    func testEmptySequenceAndDuplicateExplicitIDsAreRejected() {
        let controller = SpotlightController(store: .ephemeral)
        XCTAssertFalse(controller.start(SpotlightSequence(id: "empty", steps: [])))
        XCTAssertFalse(controller.start(SpotlightSequence(id: "duplicates") {
            SpotlightStep(id: "same", target: Target.calendar)
            SpotlightStep(id: "same", target: Target.diary)
        }))
    }

    func testRepeatedStepWithoutExplicitIDAdvancesToCompletion() {
        let repeated = SpotlightStep(target: Target.calendar)
        let sequence = SpotlightSequence(id: "repeat-target", steps: [repeated, repeated])
        XCTAssertEqual(sequence.steps[0].id, AnyHashable(Target.calendar.rawValue))
        XCTAssertNotEqual(sequence.steps[0].id, sequence.steps[1].id)
        XCTAssertEqual(sequence, SpotlightSequence(id: sequence.id, steps: [repeated, repeated]))

        let controller = SpotlightController(store: .ephemeral)
        var reasons: [SpotlightFinishReason] = []
        var events: [SpotlightEvent] = []
        XCTAssertTrue(controller.start(sequence, onEvent: { events.append($0) }, onFinish: { reasons.append($0) }))
        XCTAssertEqual(controller.currentStep, sequence.steps[0])
        controller.advance()
        XCTAssertEqual(controller.currentStep, sequence.steps[1])
        XCTAssertTrue(reasons.isEmpty)
        controller.advance()
        XCTAssertEqual(events, [.leaving(sequence.steps[0], .advanced), .leaving(sequence.steps[1], .advanced)])
        XCTAssertEqual(reasons, [.completed])
    }

    func testExplicitIDTakesPrecedenceOverAnEarlierStringTarget() {
        let sequence = SpotlightSequence(id: "mixed") {
            SpotlightStep(target: Target.search)
            SpotlightStep(id: "search", target: Target.filters)
            SpotlightStep(id: "advanced", target: Target.filters)
        }
        let controller = SpotlightController(store: .ephemeral)
        XCTAssertTrue(controller.start(sequence))
        XCTAssertNotEqual(sequence.steps[0].id, sequence.steps[1].id)
        XCTAssertEqual(sequence.steps[1].id, AnyHashable("search"))
        XCTAssertEqual(sequence.steps[2].id, AnyHashable("advanced"))
    }

    func testOnAdvanceBelongsToTheStepEvenWhenTargetsRepeat() {
        var actions: [String] = []
        let controller = SpotlightController(store: .ephemeral)
        let steps = SpotlightSequence(id: "navigation") {
            SpotlightStep(target: Target.calendar, onAdvance: { actions.append("open") })
            SpotlightStep(target: Target.calendar, onAdvance: { actions.append("last") })
        }
        XCTAssertTrue(controller.start(steps))
        controller.skip()
        XCTAssertTrue(actions.isEmpty)

        XCTAssertTrue(controller.start(steps))
        controller.advance()
        XCTAssertEqual(controller.currentStep, steps.steps[1])
        controller.advance()
        XCTAssertEqual(actions, ["open"])
        XCTAssertFalse(controller.isActive)
    }

    func testMissingTargetAndCancellationByObserverBypassStepAction() {
        let controller = SpotlightController(store: .ephemeral, behavior: .init(missingTarget: .skipStep))
        let steps = SpotlightSequence(id: "navigation") {
            SpotlightStep(target: Target.calendar, onAdvance: { XCTFail("Unexpected navigation") })
            SpotlightStep(target: Target.diary)
        }
        XCTAssertTrue(controller.start(steps))
        controller.targetTimedOut(token: controller.stepToken)
        XCTAssertEqual(controller.currentStep, steps.steps[1])
        controller.cancel()

        XCTAssertTrue(controller.start(steps, onEvent: { event in
            if case .leaving(_, .advanced) = event { controller.cancel() }
        }))
        controller.advance()
        XCTAssertFalse(controller.isActive)
    }

    func testActiveSequenceCannotBeSilentlyReplaced() {
        let controller = SpotlightController(store: .ephemeral)
        controller.start(sequence())
        controller.advance()
        XCTAssertFalse(controller.start(sequence("another")))
        XCTAssertEqual(controller.currentIndex, 1)
    }

    func testNonSkippableSequenceRejectsProgrammaticSkip() {
        let controller = SpotlightController(store: .ephemeral)
        controller.start(sequence(isSkippable: false))
        controller.skip()
        XCTAssertTrue(controller.isActive)
    }

    func testStoreSeparatesCompletionSequenceSkipAndGlobalOptOut() throws {
        let name = "spotlight.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let store = SpotlightStore.userDefaults(defaults)
        let controller = SpotlightController(store: store)
        controller.start(sequence("completed"))
        controller.finish()
        XCTAssertTrue(store.isCompleted("completed"))
        XCTAssertFalse(controller.start(sequence("completed")))
        let skipped = sequence("skipped")
        var events: [SpotlightEvent] = []
        var finished: [SpotlightFinishReason] = []
        controller.start(skipped, onEvent: { events.append($0) }, onFinish: { finished.append($0) })
        controller.skip()
        XCTAssertEqual(events, [.leaving(skipped.steps[0], .skipped)])
        XCTAssertEqual(finished, [.skipped])
        XCTAssertTrue(store.isSkipped("skipped"))
        XCTAssertFalse(store.isCompleted("skipped"))
        XCTAssertFalse(controller.start(sequence("skipped")))
        XCTAssertTrue(controller.start(sequence("other")))
        controller.cancel()
        XCTAssertFalse(store.isSkipped("other"))
        XCTAssertTrue(controller.start(sequence("other")))
        controller.cancel()
        let global = SpotlightController(store: store, behavior: .init(skipScope: .allSequences))
        global.start(sequence("global"))
        global.skip()
        XCTAssertFalse(controller.start(sequence("never-shown")))
    }

    func testNamespacesIsolateCompletionSkipAndGlobalOptOut() throws {
        let name = "spotlight.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let first = SpotlightStore.userDefaults(defaults, namespace: "first")
        let second = SpotlightStore.userDefaults(defaults, namespace: "second")
        first.markCompleted("home.v1")
        first.markSkipped("profile.v1")
        first.disable()
        XCTAssertTrue(first.isCompleted("home.v1"))
        XCTAssertTrue(first.isSkipped("profile.v1"))
        XCTAssertTrue(first.isDisabled())
        XCTAssertFalse(second.isCompleted("home.v1"))
        XCTAssertFalse(second.isSkipped("profile.v1"))
        XCTAssertFalse(second.isDisabled())
        second.markCompleted("calendar.v1")
        XCTAssertFalse(first.isCompleted("calendar.v1"))
        // IDs and nested namespaces cannot collide with internal storage categories.
        let nested = SpotlightStore.userDefaults(defaults, namespace: "first.completed")
        nested.markCompleted("home.v1")
        XCTAssertFalse(nested.isDisabled())
        XCTAssertTrue(first.isCompleted("home.v1"))
    }

    func testBuilderSupportsConditionalAndRepeatedTargetSteps() {
        let includeDiary = false
        let sequence = SpotlightSequence(id: "builder") {
            SpotlightStep(target: Target.calendar)
            if includeDiary { SpotlightStep(target: Target.diary) }
            for index in 0..<2 { SpotlightStep(id: "repeat-\(index)", target: Target.calendar) }
        }
        XCTAssertEqual(sequence.steps.count, 3)
        XCTAssertEqual(Set(sequence.steps.map(\.id)).count, 3)
    }

    private var target: SpotlightResolvedTarget {
        SpotlightResolvedTarget(frame: CGRect(x: 20, y: 80, width: 100, height: 40), cornerRadius: 12)
    }
}
