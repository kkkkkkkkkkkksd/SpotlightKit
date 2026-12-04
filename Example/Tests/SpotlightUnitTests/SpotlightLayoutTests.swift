import XCTest
import SwiftUI
@testable import SpotlightKit

final class SpotlightLayoutTests: XCTestCase {
    func testLongTipFitsSafeAreaAndLeavesSpaceForOverlay() {
        let safe = CGRect(x: 0, y: 59, width: 393, height: 759)
        let style = SpotlightStyleToken(tipInsets: .init(top: 64, leading: 0, bottom: 8, trailing: 0))
        let result = SpotlightLayout.tip(cutout: CGRect(x: 20, y: 180, width: 350, height: 60),
                                             safeRect: safe, height: 1400, style: style)
        XCTAssertEqual(result.minX, 16)
        XCTAssertEqual(result.maxX, 377)
        XCTAssertEqual(result.minY, 252)
        XCTAssertEqual(result.maxY, 810)
    }

    func testAutomaticPlacementUsesMeasuredHeightInsteadOfScreenHalf() {
        let safe = CGRect(x: 0, y: 0, width: 320, height: 600)
        let result = SpotlightLayout.tip(cutout: CGRect(x: 0, y: 400, width: 320, height: 40),
                                             safeRect: safe, height: 200, style: .default)
        XCTAssertEqual(result.minY, 188)
        XCTAssertEqual(result.height, 200)
    }

    func testHugeTargetFallsBackToScrollableTipInsideSafeArea() {
        let safe = CGRect(x: 0, y: 44, width: 320, height: 500)
        let result = SpotlightLayout.tip(cutout: safe, safeRect: safe, height: 1000, style: .default)
        XCTAssertEqual(result.minY, 44)
        XCTAssertEqual(result.maxY, 544)
        XCTAssertEqual(result.width, 288)
    }

    func testExplicitAboveNearTopNeverPlacesTipOffscreen() {
        let safe = CGRect(x: 0, y: 59, width: 393, height: 759)
        let result = SpotlightLayout.tip(cutout: CGRect(x: 10, y: 60, width: 80, height: 40),
                                             safeRect: safe, height: 180, style: .init(tipPlacement: .above))
        XCTAssertTrue(safe.contains(result))
        XCTAssertEqual(result.height, 180)
    }

    func testHighlightPaddingUsesOnlySpecifiedEdges() {
        let rect = CGRect(x: 20, y: 30, width: 74, height: 48)
        func frame(_ padding: SpotlightHighlightPadding, direction: LayoutDirection = .leftToRight) -> CGRect? {
            SpotlightLayout.target(rect: rect, shape: .capsule, highlightPadding: padding, layoutDirection: direction)?.frame
        }
        XCTAssertEqual(frame(.init(bottom: 10)), CGRect(x: 20, y: 30, width: 74, height: 58))
        XCTAssertEqual(frame(.init(horizontal: 4, vertical: 2)), CGRect(x: 16, y: 28, width: 82, height: 52))
        XCTAssertEqual(frame(.init(horizontal: 3)), rect.insetBy(dx: -3, dy: 0))
        XCTAssertEqual(frame(.init(vertical: 5)), rect.insetBy(dx: 0, dy: -5))
        XCTAssertEqual(frame(2.5), rect.insetBy(dx: -2.5, dy: -2.5))
        let padding = SpotlightHighlightPadding(top: -2, leading: 3, bottom: 1, trailing: 7)
        XCTAssertEqual(frame(padding), CGRect(x: 17, y: 32, width: 84, height: 47))
        XCTAssertEqual(frame(padding, direction: .rightToLeft), CGRect(x: 13, y: 32, width: 84, height: 47))
        XCTAssertNil(frame(.init(bottom: -49)))
        XCTAssertNil(frame(.init(top: .nan)))
    }

    func testInvalidOrInvisibleTargetNeverBecomesFullscreenFallback() {
        XCTAssertNil(SpotlightLayout.target(rect: .null, shape: .capsule, highlightPadding: 8))
        XCTAssertNil(SpotlightLayout.target(rect: .zero, shape: .circle, highlightPadding: 8))
        XCTAssertNil(SpotlightLayout.target(rect: CGRect(x: 0, y: 0, width: 20, height: 20), shape: .capsule, highlightPadding: -30))
    }

    func testCircleEnclosesCornersAndCapsuleHandlesTallTargets() throws {
        let rect = CGRect(x: 0, y: 0, width: 30, height: 40)
        let circle = try XCTUnwrap(SpotlightLayout.target(rect: rect, shape: .circle, highlightPadding: 0))
        XCTAssertEqual(circle.frame, CGRect(x: -10, y: -5, width: 50, height: 50))
        let capsule = try XCTUnwrap(SpotlightLayout.target(rect: rect, shape: .capsule, highlightPadding: 2))
        XCTAssertEqual(capsule.cornerRadius, 17)
    }
}
