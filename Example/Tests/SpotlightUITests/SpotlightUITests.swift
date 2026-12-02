import XCTest

final class SpotlightUITests: XCTestCase {
    // Accommodate Simulator’s Slow Animations mode without adding fixed sleeps.
    func testNextScrollsToSecondTargetAndDoneDismissesTour() {
        verifyTour(style: "Move")
    }

    func testFadeTransitionCompletesTour() {
        verifyTour(style: "Fade")
    }

    func testShrinkTransitionCompletesTour() {
        verifyTour(style: "Shrink")
    }

    func testDurationSliderCanDisableAnimationsAndCompleteTour() {
        verifyTour(style: "Fade", disableAnimations: true)
    }

    private func verifyTour(style: String, disableAnimations: Bool = false) {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launch()
        app.buttons["example.playground"].tap()
        let option = app.segmentedControls["example.transition"].buttons[style]
        XCTAssertTrue(option.waitForExistence(timeout: 10))
        option.tap()
        if disableAnimations {
            let slider = app.sliders["example.duration"]
            XCTAssertTrue(slider.exists)
            slider.adjust(toNormalizedSliderPosition: 0)
        }
        let start = app.buttons["example.start"]
        XCTAssertTrue(start.waitForExistence(timeout: 10))
        start.tap()
        let next = app.buttons["spotlight.next"]
        XCTAssertTrue(next.waitForExistence(timeout: 30))
        XCTAssertTrue(app.staticTexts["All your ideas, in one place. Start with your workspace."].exists)
        let first = XCTAttachment(screenshot: app.screenshot())
        first.name = "\(style) - First target"
        first.lifetime = .keepAlways
        add(first)
        next.tap()
        let secondMessage = app.staticTexts["Save a quick note here. SpotlightKit scrolls to the right place for you."]
        XCTAssertTrue(secondMessage.waitForExistence(timeout: 30))
        XCTAssertTrue(next.isHittable)
        let second = XCTAttachment(screenshot: app.screenshot())
        second.name = "\(style) - Scrolled target"
        second.lifetime = .keepAlways
        add(second)
        next.tap()
        let result = app.staticTexts["example.result"]
        let completed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label == 'Tour completed'"), object: result)
        XCTAssertEqual(XCTWaiter.wait(for: [completed], timeout: 30), .completed)
        XCTAssertFalse(app.buttons["spotlight.next"].exists)
        let notes = app.staticTexts["example.notes"]
        XCTAssertTrue(notes.exists)
        XCTAssertEqual(notes.frame.width, 100, accuracy: 1)
        XCTAssertEqual(notes.frame.height, 100, accuracy: 1)
        XCTAssertGreaterThan(notes.frame.midX, app.frame.midX)
    }

    func testSkipDismissesAndEphemeralScenarioCanRestart() {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launch()
        app.buttons["example.playground"].tap()
        let start = app.buttons["example.start"]
        XCTAssertTrue(start.waitForExistence(timeout: 10))
        start.tap()
        let skip = app.buttons["spotlight.skip"]
        XCTAssertTrue(skip.waitForExistence(timeout: 30))
        skip.tap()
        let result = app.staticTexts["example.result"]
        let skipped = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label == 'Tour skipped'"), object: result)
        XCTAssertEqual(XCTWaiter.wait(for: [skipped], timeout: 30), .completed)
        XCTAssertFalse(app.buttons["spotlight.next"].exists)
        start.tap()
        XCTAssertTrue(app.buttons["spotlight.next"].waitForExistence(timeout: 30))
        XCTAssertTrue(app.staticTexts["All your ideas, in one place. Start with your workspace."].exists)
    }
}
