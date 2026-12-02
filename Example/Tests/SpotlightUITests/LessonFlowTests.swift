import CoreImage
import XCTest

final class LessonFlowTests: XCTestCase {
    func testSwiftUIBarsAndLessons() { runTour("SwiftUI") }
    func testUIKitBarsAndLessons() { runTour("UIKit") }

    private func runTour(_ kind: String) {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments += ["-AppleInterfaceStyle", "Light", "-AppleLanguages", "(ru)", "-AppleLocale", "ru_RU"]
        app.launch()
        app.buttons[kind].tap()
        let tabs = app.tabBars.firstMatch
        XCTAssertTrue(tabs.waitForExistence(timeout: 10))
        XCTAssertEqual(tabs.buttons.allElementsBoundByIndex.map(\.label), ["Главная", "Уроки", "Настройки"])
        tabs.buttons["Настройки"].tap()
        XCTAssertTrue(app.navigationBars["Настройки"].waitForExistence(timeout: 10))
        app.segmentedControls.buttons["Масштаб"].tap()
        tabs.buttons["Главная"].tap()
        XCTAssertTrue(app.navigationBars["Главная"].exists)
        let lessonTab = tabs.buttons["Уроки"].frame
        let otherTab = tabs.buttons["Настройки"].frame
        tabs.buttons["Уроки"].tap()
        let lessonsBar = app.navigationBars["Уроки"]
        let returnButton = lessonsBar.buttons["К примерам"].frame
        let besideReturnButton = CGRect(x: lessonsBar.frame.minX + 16, y: returnButton.minY,
                                        width: 40, height: returnButton.height)
        let lessons = app.screenshot()
        tabs.buttons["Главная"].tap()
        let home = app.screenshot()
        app.buttons["Начать обзор"].tap()
        for number in 1...5 {
            XCTAssertTrue(app.staticTexts["\(number) из 5"].waitForExistence(timeout: 30))
            let next = app.buttons[number == 5 ? "Готово" : "Далее"]
            let ready = XCTNSPredicateExpectation(predicate: NSPredicate(format: "hittable == true"), object: next)
            XCTAssertEqual(XCTWaiter.wait(for: [ready], timeout: 30), .completed)
            let screenshot = app.screenshot()
            let capture = XCTAttachment(screenshot: screenshot)
            capture.name = "\(kind)-step-\(number)"
            capture.lifetime = .keepAlways
            add(capture)
            if number == 1 {
                verifyCutout(screenshot, baseline: home, target: lessonTab, dimmed: otherTab, screen: app.frame)
            } else if number == 5 {
                verifyCutout(screenshot, baseline: lessons, target: returnButton, dimmed: besideReturnButton, screen: app.frame)
            }
            next.tap()
        }
        XCTAssertTrue(app.staticTexts["Обзор завершён"].waitForExistence(timeout: 30))
        XCTAssertTrue(app.navigationBars["Уроки"].exists)
        XCTAssertTrue(tabs.buttons["Уроки"].isSelected)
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
