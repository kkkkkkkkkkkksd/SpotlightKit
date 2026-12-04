import CoreImage
import XCTest

final class HomeFlowTests: XCTestCase {
    func testSwiftUIHomeOnboarding() { runOnboarding("SwiftUI") }
    func testUIKitHomeOnboarding() { runOnboarding("UIKit") }
    func testSwiftUIAutomaticallyScrollsToNote() { verifyScroll("SwiftUI") }
    func testUIKitAutomaticallyScrollsToNote() { verifyScroll("UIKit") }

    private func launch(_ kind: String) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments += ["-AppleInterfaceStyle", "Light", "-AppleLanguages", "(ru)", "-AppleLocale", "ru_RU"]
        app.launchArguments.append("-ephemeralOnboarding")
        app.launch()
        app.buttons[kind].tap()
        return app
    }

    private func verifyScroll(_ kind: String) {
        let app = launch(kind)
        let note = app.staticTexts["Быстрая заметка"]
        XCTAssertFalse(note.isHittable)
        app.buttons["Начать обзор"].tap()
        for number in 1...3 {
            XCTAssertTrue(app.staticTexts["\(number) из 4"].waitForExistence(timeout: 20))
            app.buttons[number == 3 ? "Пропустить" : "Далее"].tap()
        }
        // Dismiss at the third target to inspect the actual underlying scroll position.
        let visible = XCTNSPredicateExpectation(predicate: NSPredicate(format: "hittable == true"), object: note)
        XCTAssertEqual(XCTWaiter.wait(for: [visible], timeout: 10), .completed)
        XCTAssertTrue(app.tabBars.buttons["Главная"].isSelected)
    }

    private func runOnboarding(_ kind: String) {
        let app = launch(kind)
        let tabs = app.tabBars.firstMatch
        XCTAssertEqual(tabs.buttons.allElementsBoundByIndex.map(\.label), ["Главная", "Настройки"])
        let home = tabs.buttons["Главная"].frame
        let settings = tabs.buttons["Настройки"].frame
        let bar = app.navigationBars["Главная"]
        let button = bar.buttons["К примерам"].frame
        let besideButton = CGRect(x: bar.frame.minX + 16, y: button.minY, width: 40, height: button.height)
        let baseline = app.screenshot()
        app.buttons["Начать обзор"].tap()
        for number in 1...4 {
            XCTAssertTrue(app.staticTexts["\(number) из 4"].waitForExistence(timeout: 20))
            let screenshot = app.screenshot()
            let capture = XCTAttachment(screenshot: screenshot)
            capture.name = "\(kind)-step-\(number)"
            capture.lifetime = .keepAlways
            add(capture)
            if number == 1 {
                verifyCutout(screenshot, baseline: baseline, target: button, dimmed: besideButton, screen: app.frame)
            } else if number == 4 {
                verifyCutout(screenshot, baseline: baseline, target: settings, dimmed: home, screen: app.frame)
            }
            app.buttons[number == 4 ? "Готово" : "Далее"].tap()
        }
        XCTAssertTrue(app.navigationBars["Настройки"].waitForExistence(timeout: 10))
        XCTAssertTrue(tabs.buttons["Настройки"].isSelected)
        app.buttons["К примерам"].tap()
        XCTAssertTrue(app.buttons[kind].waitForExistence(timeout: 10))
    }

    /// Compare real pixels inside the target and a neighbouring control with their undimmed appearance.
    private func verifyCutout(_ overlay: XCUIScreenshot, baseline: XCUIScreenshot, target: CGRect,
                              dimmed: CGRect, screen: CGRect, file: StaticString = #filePath, line: UInt = #line) {
        func brightness(_ shot: XCUIScreenshot, in rect: CGRect) -> Double {
            guard let cg = shot.image.cgImage, !rect.isEmpty else { return .nan }
            let scale = CGFloat(cg.width) / screen.width
            let sample = rect.insetBy(dx: rect.width * 0.2, dy: rect.height * 0.2)
            guard let crop = cg.cropping(to: sample.applying(.init(scaleX: scale, y: scale))) else { return .nan }
            let image = CIImage(cgImage: crop)
            let area = image.applyingFilter("CIAreaAverage", parameters: [kCIInputExtentKey: CIVector(cgRect: image.extent)])
            var rgba = [UInt8](repeating: 0, count: 4)
            CIContext().render(area, toBitmap: &rgba, rowBytes: 4, bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
                               format: .RGBA8, colorSpace: CGColorSpace(name: CGColorSpace.sRGB))
            return Double(rgba[0]) + Double(rgba[1]) + Double(rgba[2])
        }
        XCTAssertGreaterThan(brightness(overlay, in: target), brightness(baseline, in: target) * 0.8, file: file, line: line)
        XCTAssertLessThan(brightness(overlay, in: dimmed), brightness(baseline, in: dimmed) * 0.55, file: file, line: line)
    }
}
