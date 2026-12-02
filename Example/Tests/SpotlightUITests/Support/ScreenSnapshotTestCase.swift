import SnapshotTesting
import XCTest

@MainActor
class ScreenSnapshotTestCase: XCTestCase {
    private var runtime: String {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        return "\(version.majorVersion).\(version.minorVersion)"
    }

    override func setUp() async throws {
        try await super.setUp()
        continueAfterFailure = false
        let device = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"]
        let references = ["16.1": "iPhone15,2", "17.5": "iPhone16,1", "26.5": "iPhone18,5"]
        try XCTSkipUnless(
            device != nil && references[runtime] == device,
            "References require iPhone 14 Pro (16.1), iPhone 15 Pro (17.5) or iPhone 17e (26.5)."
        )
    }

    func screenshotBelowStatusBar(in app: XCUIApplication) throws -> UIImage {
        let capture = try XCTUnwrap(app.screenshot().image.cgImage)
        let scale = CGFloat(capture.width) / app.frame.width
        // The reference iPhones place their status icons above 40 pt, clear of the toolbar cutout.
        let top = (40 * scale).rounded()
        let bounds = CGRect(x: 0, y: top, width: CGFloat(capture.width), height: CGFloat(capture.height) - top)
        let cropped = try XCTUnwrap(capture.cropping(to: bounds))
        return UIImage(cgImage: cropped, scale: scale, orientation: .up)
    }

    func verify(
        _ image: UIImage,
        named name: String,
        suite: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let directory = URL(fileURLWithPath: "\(file)").deletingLastPathComponent()
            .appendingPathComponent("__Snapshots__/iOS-\(runtime)")
        let recording = ProcessInfo.processInfo.environment["SPOTLIGHT_RECORD_SNAPSHOTS"] == "1"
        let failure = verifySnapshot(
            of: image,
            as: .image(scale: image.scale),
            named: name,
            record: recording ? .all : .never,
            snapshotDirectory: directory.path,
            file: file,
            testName: suite,
            line: line
        )
        if let failure { XCTFail(failure, file: file, line: line) }
    }
}
