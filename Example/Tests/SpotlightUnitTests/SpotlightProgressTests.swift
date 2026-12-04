import XCTest
@testable import SpotlightKit

@MainActor
final class SpotlightProgressTests: XCTestCase {
    private enum Target: String, SpotlightTarget { case tab, row, same, a, b }

    private let guide = SpotlightSequence(id: "guide") {
        SpotlightStage(id: "home") {
            SpotlightStep(target: Target.tab)
        }
        SpotlightStage(id: "topics") {
            SpotlightStep(id: "filters", target: Target.row)
            SpotlightStep(id: "topic", target: Target.row)
        }
    }

    func testFreshControllersResumeAtLastConfirmationAcrossScreens() throws {
        let suite = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        func controller() -> SpotlightController {
            SpotlightController(store: .userDefaults(defaults))
        }

        let home = controller()
        XCTAssertFalse(home.start(guide))
        XCTAssertFalse(home.start(guide, stage: "topics"))
        var openedTopics = false
        XCTAssertTrue(home.start(guide, stage: "home", onComplete: { openedTopics = true }))
        home.presentationDidAppear()
        home.advance()
        XCTAssertFalse(openedTopics)
        home.presentationDidDismiss()
        XCTAssertTrue(openedTopics)

        let topics = controller()
        XCTAssertFalse(topics.start(guide, stage: "home"))
        XCTAssertTrue(topics.start(guide, stage: "topics"))
        XCTAssertEqual(topics.currentStep?.id, "filters")
        XCTAssertEqual(topics.currentIndex, 1)
        XCTAssertEqual(topics.stepCount, 3)
        topics.cancel()

        let relaunched = controller()
        XCTAssertTrue(relaunched.start(guide, stage: "topics"))
        XCTAssertEqual(relaunched.currentStep?.id, "filters")
        relaunched.advance()
        relaunched.cancel()
        let last = controller()
        XCTAssertTrue(last.start(guide, stage: "topics"))
        XCTAssertEqual(last.currentStep?.id, "topic")
        XCTAssertTrue(last.isLastStep)
        last.advance()
        XCTAssertFalse(controller().start(guide, stage: "topics"))
        XCTAssertFalse(controller().start(guide, stage: "home"))
    }

    func testOpenedProgressResumesOnlyAfterTheTipAppears() {
        let store = SpotlightStore.ephemeral
        let flow = SpotlightSequence(id: "opened", progress: .onStepOpened) {
            SpotlightStep(target: Target.a)
            SpotlightStep(target: Target.b)
        }
        let target = SpotlightResolvedTarget(frame: CGRect(x: 0, y: 0, width: 40, height: 40), cornerRadius: 0)

        let interrupted = SpotlightController(store: store)
        XCTAssertTrue(interrupted.start(flow))
        interrupted.reveal(token: interrupted.stepToken)
        interrupted.cancel()

        for expectedID in ["a", "b"] {
            let relaunched = SpotlightController(store: store)
            XCTAssertTrue(relaunched.start(flow))
            XCTAssertEqual(relaunched.currentStep?.id, AnyHashable(expectedID))
            let token = relaunched.stepToken
            relaunched.updateTarget(target, token: token)
            relaunched.targetPreparationDidComplete(token: token)
            relaunched.reveal(token: token)
            relaunched.cancel()
        }

        XCTAssertFalse(SpotlightController(store: store).start(flow))
    }

    func testSkipIsTerminalAndNeverOpensNextScreen() throws {
        let suite = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let controller = SpotlightController(store: .userDefaults(defaults))
        XCTAssertTrue(controller.start(guide, stage: "home", onComplete: { XCTFail("Skip navigated") }))
        controller.skip()
        let store = SpotlightStore.userDefaults(defaults)
        XCTAssertTrue(store.isSkipped(guide.id))
        XCTAssertFalse(store.isCompleted(guide.id))
        XCTAssertFalse(SpotlightController(store: store).start(guide, stage: "home"))
    }

    func testUnstagedProgressRetriesUnavailableTargetAndExplicitFinishEndsSequence() throws {
        let suite = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = SpotlightStore.userDefaults(defaults)
        let controller = SpotlightController(store: store, behavior: .init(missingTarget: .skipStep))
        let flow = SpotlightSequence(id: "flat", progress: .onStepAdvanced) {
            SpotlightStep(id: "a", target: Target.same)
            SpotlightStep(id: "b", target: Target.same)
            SpotlightStep(id: "c", target: Target.same)
        }
        XCTAssertTrue(controller.start(flow))
        controller.advance()
        controller.targetTimedOut(token: controller.stepToken)
        XCTAssertFalse(controller.isActive)
        XCTAssertTrue(controller.start(flow))
        XCTAssertEqual(controller.currentStep?.id, "b")
        controller.finish()
        XCTAssertTrue(store.isCompleted(flow.id))
        XCTAssertFalse(controller.start(flow))
    }

    func testPerStepRequiresUniqueStepIDsAndUniqueStageNames() {
        let controller = SpotlightController(store: .ephemeral)
        XCTAssertFalse(controller.start(SpotlightSequence(id: "implicit", progress: .onStepAdvanced) {
            SpotlightStep(target: Target.row)
            SpotlightStep(target: Target.row)
        }))
        XCTAssertFalse(controller.start(SpotlightSequence(id: "duplicate", progress: .onStepAdvanced) {
            SpotlightStep(id: "same", target: Target.a)
            SpotlightStep(id: "same", target: Target.b)
        }))
        let repeatedStage = SpotlightSequence(id: "duplicateStage") {
            SpotlightStage(id: "screen") { SpotlightStep(id: "a", target: Target.a) }
            SpotlightStage(id: "screen") { SpotlightStep(id: "b", target: Target.b) }
        }
        XCTAssertFalse(controller.start(repeatedStage, stage: "screen"))
    }
}
