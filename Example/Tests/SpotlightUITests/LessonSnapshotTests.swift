import XCTest

@MainActor
final class LessonSnapshotTests: ScreenSnapshotTestCase {
    func testLessonsTab() throws {
        let image = try captureTour(at: 1)
        verify(image, named: "lessons-tab", suite: "SwiftUI")
    }

    func testBackToExamplesButton() throws {
        let image = try captureTour(at: 5)
        verify(image, named: "back-to-examples", suite: "SwiftUI")
    }

    private func captureTour(at number: Int) throws -> UIImage {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments += [
            "-AppleInterfaceStyle", "Light", "-AppleLanguages", "(ru)", "-AppleLocale", "ru_RU",
            "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryL"
        ]
        app.launch()
        app.buttons["SwiftUI"].tap()
        app.buttons["Начать обзор"].tap()
        for step in 1...number {
            // The overlay exposes the step to accessibility once its reveal animation finishes.
            XCTAssertTrue(app.staticTexts["\(step) из 5"].waitForExistence(timeout: 15))
            if step < number { app.buttons["Далее"].tap() }
        }

        return try screenshotBelowStatusBar(in: app)
    }
}
