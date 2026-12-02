# Testing

Maintained tests are present in the 2026-12-02 source tree. Read the [project bindings](../PROJECT.md) and [runner commands](../../README.md#run-the-example-and-tests). Select an installed iOS simulator. The default example plan runs three XCTest bundles; use -only-testing to select one.

- [Unit tests](../../Example/Tests/SpotlightUnitTests) cover controller, ownership, style validation, persistence and geometry. SwiftPM runs the same source files independently.
- [Hosting tests](../../Example/Tests/SpotlightHostingTests) mount real SwiftUI views in a UIWindow, observe reveal and dismissal with bounded XCTest expectations, and inspect geometry and rendered pixels. Keep windows and stores local to the test.
- [UI tests](../../Example/Tests/SpotlightUITests) launch the example with ephemeral storage and wait for identified controls before advancing. The [test plan](../../Example/Tests/TestPlans/SpotlightExample.xctestplan) disables parallel execution per bundle. LessonFlowTests attach diagnostic images. LessonSnapshotTests compare two settled SwiftUI steps with PNG references.

Use create-test for requested new coverage and update-test for existing tests affected by a change. With maintained tests present, verify behavior through the applicable suites. The kit's no-tests policy is inactive. If the project later has no maintained automated tests, create and run temporary checks for complex changes and remove their task-owned fixtures and runner artifacts before a commit or merge request.

Changes to the native bar demos require the five-step SwiftUI and UIKit UI tests on three iPhone runtimes: 16.x, 17 through 25, and 26 or later. Run `bash Example/test-navigation.sh` from the repository root. Use `bash Example/test-navigation.sh --all` for the full plan. The runner prefers the three snapshot reference devices when installed. Inspect the step attachments when changing geometry.

## SwiftUI snapshots

The first step highlights the native Lessons tab. The last highlights the Back to examples button. Both cases launch the real SwiftUI flow in portrait, in Russian, with light appearance and the standard Large text size. Capture waits for the step to become accessible after its reveal. The comparison covers the screen below the top 40 points, preserving both native bars and excluding the system clock.

Run from the repository root with Xcode 26.6 and the three reference simulators. Other devices and runtimes skip these two cases. Each OS has its own directory under [__Snapshots__](../../Example/Tests/SpotlightUITests/__Snapshots__).

```sh
xcodegen generate -s Example/project.yml
xcodebuild test -project Example/SpotlightExample.xcodeproj -scheme SpotlightExample \
  -destination 'platform=iOS Simulator,name=iPhone 14 Pro,OS=16.1' \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro,OS=17.5' \
  -destination 'platform=iOS Simulator,name=iPhone 17e,OS=26.5' \
  -parallel-testing-enabled NO -only-testing:SpotlightUITests/LessonSnapshotTests
```

Comparison is the default. On failure, inspect the reference, actual and difference images in the XCTest result. To update an intentional visual change, prefix the xcodebuild command with `TEST_RUNNER_SPOTLIGHT_RECORD_SNAPSHOTS=1`. Limit the destination and test method to the affected references. Recording reports each written image as a test failure. Review the PNGs, then run the comparison again with the flag unset.
