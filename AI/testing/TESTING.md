# Testing

Maintained tests are present in the 2026-12-02 source tree. Read the [project bindings](../PROJECT.md) and [runner commands](../../README.md#run-the-example-and-tests). Select an installed iOS simulator. The default example plan runs three XCTest bundles; use -only-testing to select one.

- [Unit tests](../../Example/Tests/SpotlightUnitTests) cover controller, ownership, style validation, persistence and geometry. SwiftPM runs the same source files independently.
- [Hosting tests](../../Example/Tests/SpotlightHostingTests) mount real SwiftUI views in a UIWindow, observe reveal and dismissal with bounded XCTest expectations, and inspect geometry and rendered pixels. Keep windows and stores local to the test.
- [UI tests](../../Example/Tests/SpotlightUITests) launch the example with ephemeral storage and wait for identified controls before advancing. The [test plan](../../Example/Tests/TestPlans/SpotlightExample.xctestplan) disables parallel execution per bundle. Attachments are diagnostics. There is no snapshot-reference or performance-baseline suite.

Use create-test for requested new coverage and update-test for existing tests affected by a change. With maintained tests present, verify behavior through the applicable suites. The kit's no-tests policy is inactive. If the project later has no maintained automated tests, create and run temporary checks for complex changes and remove their task-owned fixtures and runner artifacts before a commit or merge request.

Changes to the native bar demos require the five-step SwiftUI and UIKit UI tests on two iPhone runtimes, one before iOS 26 and one on iOS 26 or later. Run `bash Example/test-navigation.sh` from the repository root. Inspect the step attachments when changing geometry.
