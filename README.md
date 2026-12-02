<p align="center">
  <img src="Documentation/Images/mark.svg" width="88" height="88" alt="SpotlightKit">
</p>

<h1 align="center">SpotlightKit</h1>
<p align="center"><strong>English</strong> · <a href="README.ru.md">Русский</a></p>
<p align="center"><strong>A little guidance. A confident next step.</strong><br>Contextual onboarding for SwiftUI, with app-owned content and a small integration surface.</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-16%2B-111827" alt="iOS 16 or newer">
  <img src="https://img.shields.io/badge/Swift_tools-5.9%2B-F05138" alt="Swift tools 5.9 or newer">
  <img src="https://img.shields.io/badge/Swift_Package_Manager-supported-6366F1" alt="Swift Package Manager supported">
  <img src="https://img.shields.io/badge/dependencies-0-059669" alt="No third-party dependencies">
</p>

<p align="center">
  <a href="#installation">Installation</a> ·
  <a href="#quick-start">Quick start</a> ·
  <a href="#make-it-yours">Customization</a> ·
  <a href="Documentation/Guide.md">Integration guide</a> ·
  <a href="Documentation/Releasing.md">Releases</a>
</p>

## See it in action

<table>
  <tr>
    <td align="center"><img src="Documentation/Images/lessons-tab.png" width="270" alt="Step 1 of 5 highlights the Lessons tab between Home and Settings, with the tip above it."></td>
    <td align="center"><img src="Documentation/Images/back-to-examples.png" width="270" alt="Step 5 of 5 highlights the Back to examples button in the navigation bar, with the tip below it."></td>
  </tr>
  <tr>
    <td align="center"><strong>Step 1 · Lessons tab</strong></td>
    <td align="center"><strong>Step 5 · Back to examples</strong></td>
  </tr>
</table>

The SwiftUI example on iPhone 17e running iOS 26.5. Tapping Next opens the Lessons tab. [Tour source](Example/Modules/SpotlightExampleUI/Onboarding/AppOnboarding.swift)

## Why SpotlightKit?

- **A small API:** own a controller with `@Spotlight`, mark views with `.spotlightTarget(...)`, and attach one `.spotlight(...)` host.
- **Your content, your design:** define scenarios, messages, conditions, and custom SwiftUI tips in your app.
- **Predictable lifecycle:** explicit completion, skip, cancellation, and missing-target outcomes; navigation callbacks follow dismissal.
- **Adaptive presentation:** measured tips, scrollable long content, Dynamic Type, and Reduce Motion support for cutout/scroll animations.
- **Typed targets:** use enums instead of scattered string IDs. Group several views or explain the same target more than once.
- **Persistence included:** remember completed and skipped scenarios, isolate progress with a namespace, or opt into repeatable previews.
- **UIKit bridges:** address a target in the host's actual window, including views inside separate hosting controllers.

## Requirements

| Requirement | Value |
| --- | --- |
| Runtime | iOS 16+ / iPadOS 16+ |
| Package manifest | Swift tools 5.9+ |
| Frameworks | SwiftUI, Combine, UIKit |
| External dependencies | None |

The current test runs use Xcode 26.6 with iOS 16.1, 17.5 and 26.5 simulators. The package is iOS-only; `swift test` on a macOS host is not the supported test runner.

## Installation

During development, install from the `main` branch or a local checkout.

### Xcode

1. Choose **File → Add Package Dependencies…**.
2. Enter `https://github.com/kkkkkkkkkkkksd/SpotlightKit.git`.
3. Select **Branch** and enter `main`. Once a release tag is published, you can select its version instead.
4. Add the **SpotlightKit** product to every target that imports it.

### Package.swift

```swift
// Inside your package declaration:
dependencies: [
    .package(
        url: "https://github.com/kkkkkkkkkkkksd/SpotlightKit.git",
        branch: "main"
    )
],
targets: [
    .target(
        name: "YourFeature",
        dependencies: [.product(name: "SpotlightKit", package: "SpotlightKit")]
    )
]
```

For a local checkout, use `.package(path: "../SpotlightKit")` or **Add Local…** in Xcode. No application-specific adapter, code generation step, or custom compiler plugin is required.

[Apple: adding package dependencies](https://developer.apple.com/documentation/xcode/adding-package-dependencies-to-your-app) · [SwiftPM: version requirements](https://docs.swift.org/swiftpm/documentation/packagemanagerdocs/addingdependencies/)

## Quick start

A complete two-step tour with built-in presentation:

```swift
import SwiftUI
import SpotlightKit

@MainActor
struct WorkspaceView: View {
    enum Target: Hashable { case workspace, notes }

    @Spotlight private var onboarding

    private var introduction: SpotlightSequence {
        SpotlightSequence(id: "workspace.introduction.v1") {
            SpotlightStep(target: Target.workspace, message: "Keep your ideas together.")
            SpotlightStep(target: Target.notes, message: "Capture a thought while it is fresh.")
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Button("Show me around") { onboarding.start(introduction) }

                Text("Your workspace")
                    .frame(maxWidth: .infinity, minHeight: 120)
                    .background(.indigo.opacity(0.1))
                    .spotlightTarget(Target.workspace)

                Text("Quick notes")
                    .frame(maxWidth: .infinity, minHeight: 120)
                    .background(.orange.opacity(0.1))
                    .spotlightTarget(Target.notes)
            }
            .padding()
        }
        .spotlight(onboarding)
    }
}
```

That is the integration: **one owner, target markers, one presentation host**. `start` returns `false` when the scenario is already completed/skipped, disabled, invalid, or the controller is busy. Use `.ephemeral` while iterating if you want to replay it.

Steps run in declaration order. To explain the same element twice, use the same `target` in both steps. Supply an explicit step `id` only when your app needs a stable name, for example in analytics.

### Mark a SwiftUI target

Use `.spotlightTarget(id)` on the view. The owner calls `onboarding.start(...)`, and `.spotlight(onboarding)` on a common ancestor receives the marked view’s bounds. This also works for the cards and toolbar button in the tabbed example.

Use `.spotlightTarget(id, in: onboarding)` when the target lives in a separate SwiftUI tree in the same window, such as a UIKit cell with its own `UIHostingController`. Pass the same controller that presents the tour so the cell can register its bounds directly.

To highlight a native SwiftUI or UIKit tab button, pass its visible localized title directly to the step. The title must identify one visible button in the host window.

```swift
SpotlightStep(
    target: SpotlightTabItem(titled: ExampleTab.lesson.title),
    message: "Find your lessons here."
)
```

If Next should open the screen for the following step, pass `onAdvance: openLessons` to the current step. This action runs only when advancing to another step.

## Make it yours

### Choose how progress is stored

Declare these properties inside your View or ViewModel:

```swift
@Spotlight var onboarding                                      // Persistent progress
@Spotlight(store: .ephemeral) var previewOnboarding             // Replay freely
@Spotlight(store: .userDefaults(namespace: "help")) var helpOnboarding
```

A namespace isolates completion, skips, and global opt-out. An application update does not reset a scenario with the same namespace and ID. To intentionally show revised guidance again, change the scenario ID, for example `workspace.introduction.v2`.

### Shape and animation

```swift
Text("Quick notes")
    .spotlightTarget(
        Target.notes,
        shape: .roundedRectangle(cornerRadius: 24),
        highlightPadding: 6
    )
```

Define one app-owned token. Every parameter is optional:

```swift
extension SpotlightStyleToken {
    static var onboarding: Self {
        .init(
            backdrop: .init(color: .black, opacity: 0.65),
            transition: .fade,
            motion: .init(duration: 0.25, tipDuration: 0.15),
            tip: .init(buttonForeground: .indigo),
            tipSpacing: 16
        )
    }
}

@Spotlight(style: .onboarding, store: .ephemeral)
private var onboarding

// The presentation host reads the owner's style.
ContentView()
    .spotlight(onboarding)
```

`@Spotlight` also works with no arguments. `style`, `store`, and `behavior` are independent options. The default store is namespaced UserDefaults; `.ephemeral` is an explicit choice for repeatable previews.

Choose `.move`, `.fade`, or `.scale` for the cutout. Motion configures tip, cutout, and automatic-scroll durations, plus a shared easing curve. UIKit owns the full-screen cross-dissolve timing; SpotlightKit does not replace it with a custom animator. Set `motion: .none` to disable animations; Reduce Motion is respected automatically.

Supported shapes are `.circle`, `.capsule`, and `.roundedRectangle(cornerRadius:)`. Step overrides take precedence over target settings, then owner defaults. Positive `highlightPadding` expands the cutout on each side. Change `onboarding.style` before starting a tour; an active tour keeps its original token until dismissal.

### Your own tip

Use `stepNumber` and `stepCount` for progress. Both Next and Done call `advance()`, which completes the tour on the last step.

```swift
.spotlight(onboarding, tip: { context in
    VStack(alignment: .leading, spacing: 16) {
        Text("Step \(context.stepNumber) of \(context.stepCount)")
            .font(.caption)
            .foregroundStyle(.secondary)

        if let message = context.step.message {
            Text(message)
        }

        HStack {
            if context.isSkippable {
                Button("Skip", action: context.skip)
            }
            Spacer()
            Button(context.isLastStep ? "Finish" : "Continue", action: context.advance)
                .buttonStyle(.borderedProminent)
        }
    }
    .padding(20)
    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24))
})
```

The library measures your tip and constrains it to the available area. Long content scrolls. Use `overlay:` for controls that stay in the presentation’s safe area, such as a skip button in the top corner. Use `tipInsets` to reserve room for those controls.

## Beyond the basics

The [integration guide](Documentation/Guide.md) includes:

- ViewModel ownership and dependency injection;
- conditional steps, repeated targets, and grouping;
- lifecycle callbacks and navigation after dismissal;
- missing targets, custom scrolling, and independent hosting trees;
- UIKit targets, namespace isolation, and account changes;
- behavior defaults and presentation configuration.

## Scope and limitations

- The cutout is **visual**. Touches do not pass through the modal overlay to the underlying control.
- One controller belongs to one presentation host. Start when the app can present; competing sheets are not coordinated automatically.
- Ordinary SwiftUI scrolling is supported. A custom or not-yet-created lazy target may need explicit preparation by the app.
- A long tip can overlap the target when neither side has enough room. It remains scrollable inside the available safe area.
- Only registered views can be highlighted. Native bar helpers target whole public bars, not private item subviews.
- Persistence is local. Multi-device synchronization and account routing belong to the app.
- No arbitrary `Shape` renderer, interaction-driven step completion, or automatic navigation between screens is provided yet.

## Run the example and tests

The example follows the app language (English or Russian). Edit UI text and step messages in the [example string catalog](Example/App/Localizable.xcstrings). The default library tip displays Skip, Next and Done in English.

From the package root, with Xcode and [XcodeGen](https://github.com/yonaskolb/XcodeGen) installed:

```sh
xcodegen generate -s Example/project.yml
open Example/SpotlightExample.xcodeproj
```

Edit the targets, messages and step order for both tours in [AppOnboarding.swift](Example/Modules/SpotlightExampleUI/Onboarding/AppOnboarding.swift).

Choose **SwiftUI** or **UIKit** on launch to run the same five-step lesson tour with native navigation and tab bars. The three tabs are Home, Lessons, and Settings. Choose a transition, duration, and backdrop color in Settings, then start the tour from Home. The first step highlights the Lessons tab button. Next opens Lessons. The last step highlights the return button in the navigation bar. The custom tip shows progress across all five steps. **Animation playground** opens the original two-target scroll demo. All examples use ephemeral storage.

Run `bash Example/test-navigation.sh` to exercise both lesson tours on installed iPhones from all three runtime groups (16.x, 17–25 and 26+). The command requires one simulator from each group and keeps screenshots as XCTest attachments. Use `bash Example/test-navigation.sh --all` to run the full test plan across the same three groups.

```sh
# Pure controller, ownership, persistence, and layout tests
xcodebuild test -scheme SpotlightKit \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro,OS=17.5'

# All three suites in the SpotlightExample test plan
xcodebuild test -project Example/SpotlightExample.xcodeproj \
  -scheme SpotlightExample \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro,OS=17.5'
```

In Xcode, select the `SpotlightExample` scheme and press ⌘U to run all suites. Under `Example/Tests`, unit tests exercise the package directly, hosting tests mount its views in an app window, and UI tests drive the demo as a user would. To run one suite from the command line, add a filter such as `-only-testing:SpotlightHostingTests`.

Replace the destination with an installed simulator. Tests cover step transitions, cancellation, namespace isolation, View/ViewModel ownership, hosting boundaries, presentation dismissal, and Next/Skip interactions. Snapshot tests compare the first and last SwiftUI steps against separate references for iPhone 14 Pro (iOS 16.1), iPhone 15 Pro (iOS 17.5) and iPhone 17e (iOS 26.5). [Running and updating snapshots](AI/testing/TESTING.md#swiftui-snapshots)

## Versioning and releases

See the [commit message rules](Documentation/COMMITS.md) when contributing a change.

Package versions are **semantic Git tags**, such as `0.0.1`. They are separate from scenario IDs such as `workspace.introduction.v1`: upgrading the library does not implicitly replay your tours.

See [Releasing SpotlightKit](Documentation/Releasing.md) for repository layout, tag commands, version rules, and the release checklist. [CHANGELOG.md](CHANGELOG.md) tracks unreleased changes.

## License

A distribution license has not been selected for this package yet. No license badge or license grant is implied by this README.
