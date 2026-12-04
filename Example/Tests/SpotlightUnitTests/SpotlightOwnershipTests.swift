import XCTest
import SwiftUI
@testable import SpotlightKit

@MainActor
final class SpotlightOwnershipTests: XCTestCase {
    func testWrapperKeepsStyleSeparateFromStoreAndFreezesItUntilDismissal() {
        let original = SpotlightStyleToken(backdrop: .init(color: .blue, opacity: 0.4), transition: .fade)
        let model = SpotlightModel(style: original, store: .ephemeral)
        let controller = model.spotlight
        XCTAssertEqual(controller.style, original)
        XCTAssertTrue(controller.start(sequence("styled")))
        controller.presentationDidAppear()
        controller.style.transition = .scale
        controller.style.backdrop.opacity = 0.8
        controller.style.motion = .none
        XCTAssertEqual(controller.presentationStyle, original)
        controller.finish()
        XCTAssertEqual(controller.presentationStyle, original, "Dismissal must use the same style as presentation")
        controller.presentationDidDismiss()
        XCTAssertTrue(controller.start(sequence("styled")), "Ephemeral storage is independent of styling")
        XCTAssertEqual(controller.presentationStyle.transition, .scale)
        XCTAssertEqual(controller.presentationStyle.backdrop.opacity, 0.8)
        XCTAssertEqual(controller.presentationStyle.motion, .none)
    }

    func testModelOwnsOneControllerAndDifferentModelsAreIndependent() {
        let first = makeNonisolatedModel()
        let second = SpotlightModel(store: .ephemeral)
        let controller = first.spotlight
        XCTAssertTrue(controller === first.spotlight)
        XCTAssertFalse(controller === second.spotlight)
        XCTAssertTrue(controller.start(sequence("home.v1")))
        XCTAssertTrue(first.spotlight.isActive)
        XCTAssertFalse(second.spotlight.isActive)
        first.spotlight.cancel()
        XCTAssertFalse(controller.isActive)
        XCTAssertTrue(controller === first.spotlight)
    }

    func testSystemDismissalCallbackCanStartNewOnboardingWithItsOwnStyleSnapshot() {
        let controller = SpotlightController(store: .ephemeral)
        let nextStyle = SpotlightStyleToken(transition: .fade)
        controller.start(sequence("first"), onFinish: { _ in
            controller.style = nextStyle
            XCTAssertTrue(controller.start(self.sequence("next")))
            controller.style.transition = .scale
        })
        controller.presentationDidAppear()
        controller.presentationDidDismiss()
        XCTAssertTrue(controller.isActive)
        XCTAssertEqual(controller.presentationStyle, nextStyle)
        XCTAssertEqual(controller.style.transition, .scale)
    }

    func testFreshOwnerRemembersCompletedAndSkippedSequencesWithSameNamespace() throws {
        let suite = "spotlight.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let first = SpotlightModel(store: .userDefaults(defaults, namespace: "product"))
        XCTAssertTrue(first.spotlight.start(sequence("home.v1")))
        first.spotlight.finish()
        XCTAssertTrue(first.spotlight.start(sequence("profile.v1")))
        first.spotlight.skip()

        let reopenedDefaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        let reopened = SpotlightModel(store: .userDefaults(reopenedDefaults, namespace: "product"))
        XCTAssertFalse(reopened.spotlight.start(sequence("home.v1")))
        XCTAssertFalse(reopened.spotlight.start(sequence("profile.v1")))
        XCTAssertTrue(reopened.spotlight.start(sequence("home.v2")))
    }

    func testEphemeralWrapperCanRepeatCompletedAndSkippedSequences() {
        let model = SpotlightModel(store: .ephemeral)
        XCTAssertTrue(model.spotlight.start(sequence("home")))
        model.spotlight.finish()
        XCTAssertTrue(model.spotlight.start(sequence("home")))
        model.spotlight.skip()
        XCTAssertTrue(model.spotlight.start(sequence("home")))
    }

    func testWrapperAppliesExplicitGlobalSkipBehavior() throws {
        let suite = "spotlight.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let model = SpotlightModel(store: .userDefaults(defaults), behavior: .init(skipScope: .allSequences))
        XCTAssertTrue(model.spotlight.start(sequence("home")))
        model.spotlight.skip()
        XCTAssertFalse(model.spotlight.start(sequence("profile")))
    }

    private enum Target: String, SpotlightTarget { case content }

    private func sequence(_ id: String) -> SpotlightSequence {
        SpotlightSequence(id: id) { SpotlightStep(target: Target.content) }
    }
}

// A nonisolated base class, as used by existing dependency-injected view models.
private class ModelBase {}
private final class SpotlightModel: ModelBase {
    @Spotlight var spotlight

    init(style: SpotlightStyleToken = .default, store: SpotlightStore, behavior: SpotlightBehavior = .init()) {
        _spotlight = Spotlight(style: style, store: store, behavior: behavior)
    }
}

// Compile-time coverage: property-wrapper isolation must not make DI construction MainActor-only.
private func makeNonisolatedModel() -> SpotlightModel {
    SpotlightModel(store: .ephemeral)
}
