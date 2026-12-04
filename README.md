<p align="center">
  <img src="Documentation/Images/mark.svg" width="88" height="88" alt="SpotlightKit">
</p>

<h1 align="center">SpotlightKit</h1>
<p align="center"><strong>English</strong> · <a href="README.ru.md">Русский</a></p>
<p align="center"><strong>A little guidance. A confident next step.</strong><br>Contextual onboarding for SwiftUI and UIKit, with app-owned content and a small integration surface.</p>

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
    <td align="center"><img src="Documentation/Images/back-to-examples.png" width="270" alt="Step 1 · Back to examples"></td>
    <td align="center"><img src="Documentation/Images/settings-tab.png" width="270" alt="Step 4 · Settings tab"></td>
  </tr>
  <tr>
    <td align="center"><strong>Step 1 · Back to examples</strong></td>
    <td align="center"><strong>Step 4 · Settings tab</strong></td>
  </tr>
</table>

The SwiftUI example on iPhone 17e running iOS 26.5. Finishing the fourth step opens Settings. [Tour source](Example/Modules/SpotlightExampleUI/Onboarding/AppOnboarding.swift)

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

Install SpotlightKit 0.0.1 through Xcode or Swift Package Manager.

### Xcode

1. Choose **File → Add Package Dependencies…**.
2. Enter `https://github.com/kkkkkkkkkkkksd/SpotlightKit.git`.
3. Select **Exact Version** and enter `0.0.1`.
4. Add the **SpotlightKit** product to every target that imports it.

### Package.swift

```swift
// Inside your package declaration:
dependencies: [
    .package(
        url: "https://github.com/kkkkkkkkkkkksd/SpotlightKit.git",
        exact: "0.0.1"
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
    enum Target: String, SpotlightTarget { case workspace, notes }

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

### Start after loading screen data

Install `.spotlight(onboarding)` on the screen that owns the flow. With `requiresVisibleScreen`, visibility is checked when the start delay ends, or immediately for a zero delay. Call the same method after updating the data and when the screen appears with cached data. A rejected request returns `false`; returning to the screen requires a fresh call. In SwiftUI, attach `.onAppear` after `.spotlight(onboarding)`; in UIKit, retry from `viewDidAppear`.

Set `SpotlightBehavior(startDelay: 0.5)` for a half-second pause before the first step of each sequence. The library default is zero seconds. Use `start(sequence, delay: 0)` to override the configured pause for one run. A delayed start returns `true` when scheduled, even if the host is still mounting. If visibility is required and the screen is hidden at the deadline, the request finishes with `.cancelled`. Target preparation and measurement start after this check. Calling `cancel()` or leaving the screen during the pause finishes it with `.cancelled` without recording progress.

```swift
@Spotlight(behavior: .init(requiresVisibleScreen: true)) var onboarding

private func startOnboardingIfNeeded() {
    guard content?.showsQuickNotes == true else { return }
    onboarding.start(AppOnboarding.home)
}
```

Here `content?.showsQuickNotes` represents an app-specific eligibility rule. Put the marker on the actual view with `.spotlightTarget(...)`. In a standard SwiftUI scroll view, SpotlightKit resolves the bounds and scrolls to the target, even when it starts below the fold. A custom container or a row that has yet to be created may need [scroll preparation](Documentation/Guide.md#custom-scrolling-and-hosting-boundaries).

When several screens share a design, keep the sequences in [AppOnboarding](Example/Modules/SpotlightExampleUI/Onboarding/AppOnboarding.swift) and reuse one app-level tip and style preset. For a button-only flow, set `advancesOnBackgroundTap` to `false` in the shared behavior preset.

### Mark a SwiftUI target

Use `.spotlightTarget(id)` on the view. The owner calls `onboarding.start(...)`, and `.spotlight(onboarding)` on a common ancestor receives the marked view’s bounds. This also works for the cards and toolbar button in the tabbed example.

Use `.spotlightTarget(id, in: onboarding)` when the target lives in a separate SwiftUI tree in the same window, such as a UIKit cell with its own `UIHostingController`. Pass the same controller that presents the tour so the cell can register its bounds directly.

### Mark a UIKit target

A `UIViewController` can host onboarding. The Home controller installs it in `viewDidLoad()` after `super.viewDidLoad()`.

```swift
spotlight(viewModel.onboarding, tip: { OnboardingTip(context: $0) })
```

A card inside Home finds its host automatically. The navigation bar owns the Back to examples button, so pass `in: viewModel.onboarding` for that button.

```swift
content.addPanel((L10n.workspace, "square.grid.2x2"))
    .spotlightTarget(AppOnboarding.HomeTarget.workspace)

let button = UIButton(type: .system, primaryAction: action)
    .spotlightTarget(AppOnboarding.HomeTarget.returnToExamples, in: viewModel.onboarding, shape: .capsule)
navigationItem.rightBarButtonItem = UIBarButtonItem(customView: button)
```

To highlight a native SwiftUI or UIKit tab button, pass its visible localized title directly to the step. The title must identify one visible button in the host window.

```swift
SpotlightStep(
    target: SpotlightTabItem(id: "settingsTab", titled: ExampleTab.settings.title),
    message: "Adjust the animation here."
)
```

If Next should open the screen for the following step, pass `onAdvance: openNextScreen` to the current step. This action runs only when advancing to another step.

The `.leaving` event for `advance()` reports `.advanced` on every step, including Done. An explicit `finish()` reports `.finishRequested`. Both finishing paths deliver `.completed` to `onFinish`.

## Make it yours

### Choose how progress is stored

Declare these properties inside your View or ViewModel:

```swift
@Spotlight var onboarding                                      // Persistent progress
@Spotlight(store: .ephemeral) var previewOnboarding             // Replay freely
@Spotlight(store: .userDefaults(namespace: "help")) var helpOnboarding
```

With the default progress mode for a flat sequence, `.wholeSequence`, the store records the outcome of an entire `SpotlightSequence` by its `id` when it completes or is skipped. Individual steps and the current index live only in memory. If the app quits mid-sequence, the next accepted `start()` begins at the first step.

A namespace isolates completion, skips, and global opt-out. An application update does not reset a scenario with the same namespace and ID. To intentionally show revised guidance again, change the scenario ID, for example `workspace.introduction.v2`.

### Choose when a step is saved

A step defaults to its target’s `spotlightID`. For a string-backed `SpotlightTarget` enum this is its `rawValue`. Use stable, distinct step IDs when saving progress. For two tips on the same view, pass `id:` to distinguish them.

- `.onStepOpened` saves the step when its tip finishes appearing. After an interruption, the next start continues with the following step.
- `.onStepAdvanced` saves the step on Next or Done. After an interruption, the open tip appears again.

For multiple screens, group the steps into `SpotlightStage`s. Stages default to `.onStepAdvanced` and also accept `.onStepOpened`.

```swift
enum NotesTarget: String, SpotlightTarget { case filter, firstNote }

let intro = SpotlightSequence(id: "workspace.intro") {
    SpotlightStage(id: "home") {
        SpotlightStep(target: SpotlightTabItem(id: "notesTab", titled: "Notes"))
    }
    SpotlightStage(id: "notes") {
        SpotlightStep(target: NotesTarget.filter)
        SpotlightStep(target: NotesTarget.firstNote)
    }
}

// Home
homeOnboarding.start(intro, stage: "home", onComplete: openNotes)

// Notes
notesOnboarding.start(intro, stage: "notes")
```

Each screen calls `start` when its data is ready. A stage starts only if it owns the next pending step. Skip ends the whole sequence. The stage’s `onComplete` runs after advancing from its last step and dismissing the overlay. Use `context.stepNumber` and `context.stepCount` for progress across all screens.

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

Supported shapes are `.circle`, `.capsule`, and `.roundedRectangle(cornerRadius:)`. Step overrides take precedence over target settings, then owner defaults. Use `highlightPadding: 9` for all edges, `.init(horizontal: 8, vertical: 4)` for the axes, or `.init(bottom: 10)` for one edge. Omitted edges are zero. Wrap a computed `CGFloat` with `.init(value)`. Change `onboarding.style` before starting a tour; an active tour keeps its original token until dismissal.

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
- Identify a single native tab by its unique visible title with `SpotlightTabItem(id:titled:)`. For a navigation button, mark its view with `spotlightTarget`.
- Persistence is local. Multi-device synchronization and account routing belong to the app.
- No arbitrary `Shape` renderer, interaction-driven step completion, or automatic navigation between screens is provided yet.

## Run the example and tests

The example follows the app language (English or Russian). Edit UI text and step messages in the [example string catalog](Example/App/Localizable.xcstrings). The default library tip displays Skip, Next and Done in English.

From the package root, with Xcode and [XcodeGen](https://github.com/yonaskolb/XcodeGen) installed:

```sh
xcodegen generate -s Example/project.yml
open Example/SpotlightExample.xcodeproj
```

Both Home implementations use the [same four-step sequence](Example/Modules/SpotlightExampleUI/Onboarding/AppOnboarding.swift). Compare the host and target registrations in the two screens. [SwiftUI · HomeView](Example/Modules/SpotlightExampleUI/SwiftUI/Screens/HomeView.swift) · [UIKit · HomeViewController](Example/Modules/SpotlightExampleUI/UIKit/Screens/HomeViewController.swift)

Choose **SwiftUI** or **UIKit** and start the tour on Home. The four tips highlight the navigation button, your workspace, a quick note below the fold and the Settings tab. SpotlightKit scrolls to the note. Done opens Settings, where you can adjust the appearance. Skip keeps you on Home.

Run `bash Example/test-navigation.sh` to exercise both Home implementations on installed iPhones from all three runtime groups (16.x, 17–25 and 26+). The command requires one simulator from each group and keeps screenshots as XCTest attachments. Use `bash Example/test-navigation.sh --all` to run the full test plan across the same three groups.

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

See [Releasing SpotlightKit](Documentation/Releasing.md) for repository layout, tag commands, version rules, and the release checklist. [CHANGELOG.md](CHANGELOG.md) lists changes by version.

## License

A distribution license has not been selected for this package yet. No license badge or license grant is implied by this README.
