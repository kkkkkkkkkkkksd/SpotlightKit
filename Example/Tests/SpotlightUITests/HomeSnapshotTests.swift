import XCTest

@MainActor
final class HomeSnapshotTests: ScreenSnapshotTestCase {
    func testSettingsTab() throws {
        let image = try captureOnboarding(at: 4)
        verify(image, named: "settings-tab", suite: "SwiftUI")
    }

    func testBackToExamplesButton() throws {
        let image = try captureOnboarding(at: 1)
        verify(image, named: "back-to-examples", suite: "SwiftUI")
    }

    private func captureOnboarding(at number: Int) throws -> UIImage {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments += [
            "-AppleInterfaceStyle", "Light", "-AppleLanguages", "(ru)", "-AppleLocale", "ru_RU",
            "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryL"
        ]
        app.launchArguments.append("-ephemeralOnboarding")
        app.launch()
        app.buttons["SwiftUI"].tap()
        app.buttons["Начать обзор"].tap()
        for step in 1...number {
            // The overlay exposes the step to accessibility once its reveal animation finishes.
            XCTAssertTrue(app.staticTexts["\(step) из 4"].waitForExistence(timeout: 15))
            if step < number { app.buttons["Далее"].tap() }
        }

        return try screenshotBelowStatusBar(in: app)
    }
}
