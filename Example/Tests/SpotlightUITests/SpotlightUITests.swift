import XCTest

final class SpotlightUITests: XCTestCase {
    // Accommodate Simulator’s Slow Animations mode without adding fixed sleeps.
    func testMoveTransitionCompletesOnboarding() {
        verifyOnboarding(style: "Move")
    }

    func testFadeTransitionCompletesOnboarding() {
        verifyOnboarding(style: "Fade")
    }

    func testShrinkTransitionCompletesOnboarding() {
        verifyOnboarding(style: "Shrink")
    }

    func testDurationSliderCanDisableAnimationsAndCompleteOnboarding() {
        verifyOnboarding(style: "Fade", disableAnimations: true)
    }

    private func verifyOnboarding(style: String, disableAnimations: Bool = false) {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launchArguments.append("-ephemeralOnboarding")
        app.launch()
        app.buttons["SwiftUI"].tap()
        app.tabBars.buttons["Settings"].tap()
        app.segmentedControls.buttons[style].tap()
        if disableAnimations {
            app.sliders.firstMatch.adjust(toNormalizedSliderPosition: 0)
        }
        app.tabBars.buttons["Home"].tap()
        app.buttons["Start tour"].tap()
        for step in 1...4 {
            XCTAssertTrue(app.staticTexts["\(step) of 4"].waitForExistence(timeout: 30))
            app.buttons[step == 4 ? "Done" : "Next"].tap()
        }
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 10))
    }

    func testSkipDismissesAndEphemeralScenarioCanRestart() {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launchArguments.append("-ephemeralOnboarding")
        app.launch()
        app.buttons["SwiftUI"].tap()
        let start = app.buttons["Start tour"]
        start.tap()
        let skip = app.buttons["Skip"]
        XCTAssertTrue(skip.waitForExistence(timeout: 20))
        skip.tap()
        XCTAssertTrue(start.waitForExistence(timeout: 10))
        XCTAssertTrue(app.tabBars.buttons["Home"].isSelected)
        start.tap()
        XCTAssertTrue(app.staticTexts["1 of 4"].waitForExistence(timeout: 20))
    }
}
