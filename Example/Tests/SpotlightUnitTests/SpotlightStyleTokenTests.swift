import XCTest
@testable import SpotlightKit

final class SpotlightStyleTokenTests: XCTestCase {
    func testPartialTokensKeepDefaultsAndDurationsCanOverrideOnePhase() {
        let style = SpotlightStyleToken(transition: .fade, motion: .init(duration: 0.4, calloutDuration: 0.1))
        XCTAssertEqual(style.backdrop, .init())
        XCTAssertEqual(style.callout, .init())
        XCTAssertEqual(style.motion.cutoutDuration, 0.4)
        XCTAssertEqual(style.motion.scrollDuration, 0.4)
        XCTAssertEqual(style.motion.calloutDuration, 0.1)
        XCTAssertEqual(style.motion.curve, .easeInOut)
    }

    func testInvalidDurationsAndOpacityAreBoundedAfterInitializationAndMutation() {
        var motion = SpotlightStyleToken.Motion(duration: -.infinity, calloutDuration: -1)
        XCTAssertEqual(motion, .none)
        motion.calloutDuration = .nan
        motion.cutoutDuration = -0.5
        motion.scrollDuration = .infinity
        XCTAssertEqual(motion, .none)
        var backdrop = SpotlightStyleToken.Backdrop(opacity: 4)
        XCTAssertEqual(backdrop.opacity, 1)
        backdrop.opacity = -1
        XCTAssertEqual(backdrop.opacity, 0)
        backdrop.opacity = .nan
        XCTAssertEqual(backdrop.opacity, 0.7)
    }

    func testReduceMotionDisablesEveryPhaseWithoutChangingTheConfiguredToken() {
        let motion = SpotlightStyleToken.Motion(duration: 0.5, scrollDuration: 0.9, curve: .linear)
        XCTAssertEqual(motion.respectingReduceMotion(true), .none)
        XCTAssertFalse(motion.respectingReduceMotion(true).isAnimated)
        XCTAssertTrue(motion.isAnimated)
        XCTAssertEqual(motion.respectingReduceMotion(false), motion)
        XCTAssertEqual(motion.scrollDuration, 0.9)
        XCTAssertNil(SpotlightStyleToken.Motion.none.curve.animation(duration: 0))
    }
}
