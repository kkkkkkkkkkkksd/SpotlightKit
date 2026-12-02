<p align="center">
  <img src="Documentation/Images/mark.svg" width="88" height="88" alt="SpotlightKit">
</p>

<h1 align="center">SpotlightKit</h1>
<p align="center"><strong>English</strong> · <a href="README.ru.md">Русский</a></p>
<p align="center"><strong>A little guidance. A confident next step.</strong><br>Contextual onboarding for SwiftUI, with app-owned content and a small integration surface.</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-17%2B-111827" alt="iOS 17 or newer">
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
    <td align="center"><img src="Documentation/Images/workspace.png" width="270" alt="A rounded spotlight highlighting the workspace card, with a contextual explanation below it"></td>
    <td align="center"><img src="Documentation/Images/notes.png" width="270" alt="After advancing, the scroll view reveals a 100 by 100 Quick note target on the right and the callout appears above it"></td>
  </tr>
  <tr>
    <td align="center"><strong>Explain the next step</strong><br>Highlight a real view and attach your content.</td>
    <td align="center"><strong>Follow the context</strong><br>Scroll to the next target and adapt the callout.</td>
  </tr>
</table>

Actual iOS simulator captures from the self-contained [example app](Example/Modules/SpotlightExampleUI/SpotlightExampleView.swift). No account, network service, or host-app assets are required.

## Why SpotlightKit?

- **A small API:** own a controller with `@Spotlight`, mark views with `.spotlightTarget(...)`, and attach one `.spotlight(...)` host.
- **Your content, your design:** define scenarios, messages, conditions, and custom SwiftUI callouts in your app.
- **Predictable lifecycle:** explicit completion, skip, cancellation, and missing-target outcomes; navigation callbacks follow dismissal.
- **Adaptive presentation:** measured callouts, scrollable long content, Dynamic Type, and Reduce Motion support for cutout/scroll animations.
- **Typed targets:** use enums instead of scattered string IDs. Group several views or explain the same target more than once.
- **Persistence included:** remember completed and skipped scenarios, isolate progress with a namespace, or opt into repeatable previews.
- **UIKit bridges:** address a target in the host's actual window, including views inside separate hosting controllers.

## Requirements

| Requirement | Value |
| --- | --- |
| Runtime | iOS 17+ / iPadOS 17+ |
| Package manifest | Swift tools 5.9+ |
| Frameworks | SwiftUI, Observation, UIKit |
| External dependencies | None |

The current test runs use Xcode 26.6 with iOS 17.5 and iOS 26.5 simulators. The package is iOS-only; `swift test` on a macOS host is not the supported test runner.

## Installation

> First release: [SpotlightKit 0.0.1](https://github.com/kkkkkkkkkkkksd/SpotlightKit/tree/0.0.1).

### Xcode

1. Choose **File → Add Package Dependencies…**.
2. Enter `https://github.com/kkkkkkkkkkkksd/SpotlightKit.git`.
3. Select a published version. For a `0.0.x` release, **Up to Next Minor Version** starting at `0.0.1` keeps updates within that release line.
4. Add the **SpotlightKit** product to every target that imports it.

### Package.swift

```swift
// Inside your package declaration:
dependencies: [
    .package(
        url: "https://github.com/kkkkkkkkkkkksd/SpotlightKit.git",
        .upToNextMinor(from: "0.0.1")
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

    @Spotlight private var tour

    private var introduction: SpotlightSequence {
        SpotlightSequence(id: "workspace.introduction.v1") {
            SpotlightStep(target: Target.workspace, message: "Keep your ideas together.")
            SpotlightStep(target: Target.notes, message: "Capture a thought while it is fresh.")
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Button("Show me around") { tour.start(introduction) }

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
        .spotlight(tour)
    }
}
```

That is the integration: **one owner, target markers, one presentation host**. `start` returns `false` when the scenario is already completed/skipped, disabled, invalid, or the controller is busy. Use `.ephemeral` while iterating if you want to replay it.

## Make it yours

### Choose how progress is stored

Declare these properties inside your View or ViewModel:

```swift
@Spotlight var tour                                      // Persistent progress
@Spotlight(store: .ephemeral) var previewTour             // Replay freely
@Spotlight(store: .userDefaults(namespace: "help")) var helpTour
```

A namespace isolates completion, skips, and global opt-out. An application update does not reset a scenario with the same namespace and ID. To intentionally show revised guidance again, change the scenario ID, for example `workspace.introduction.v2`.

### Shape and animation

```swift
Text("Quick notes")
    .spotlightTarget(
        Target.notes,
        shape: .roundedRectangle(cornerRadius: 24),
        inset: 6
    )
```

Define one app-owned token. Every parameter is optional:

```swift
extension SpotlightStyleToken {
    static var onboarding: Self {
        .init(
            backdrop: .init(color: .black, opacity: 0.65),
            transition: .fade,
            motion: .init(duration: 0.25, calloutDuration: 0.15),
            callout: .init(buttonForeground: .indigo),
            calloutSpacing: 16
        )
    }
}

@Spotlight(style: .onboarding, store: .ephemeral)
private var tour

// The presentation host reads the owner's style.
ContentView()
    .spotlight(tour)
```

`@Spotlight` also works with no arguments. `style`, `store`, and `behavior` are independent options. The default store is namespaced UserDefaults; `.ephemeral` is an explicit choice for repeatable previews.

Choose `.move`, `.fade`, or `.scale` for the cutout. Motion configures callout, cutout, and automatic-scroll durations, plus a shared easing curve. UIKit owns the full-screen cross-dissolve timing; SpotlightKit does not replace it with a custom animator. Set `motion: .none` to disable animations; Reduce Motion is respected automatically.

Supported shapes are `.circle`, `.capsule`, and `.roundedRectangle(cornerRadius:)`. Step overrides take precedence over target settings, then owner defaults. Positive `inset` expands the cutout on each side. Change `tour.style` before starting a tour; an active tour keeps its original token until dismissal.

### Your own callout

```swift
.spotlight(tour) { context in
    VStack(alignment: .leading, spacing: 16) {
        Text("Step \(context.index + 1) of \(context.count)")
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
            Button(context.isLast ? "Finish" : "Continue", action: context.advance)
                .buttonStyle(.borderedProminent)
        }
    }
    .padding(20)
    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24))
}
```

The library measures your callout and constrains it to the available area. Long content scrolls. A `chrome:callout:` overload supports separate full-screen controls, such as a skip button; reserve space for them with `calloutInsets`.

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
- A long callout can overlap the target when neither side has enough room. It remains scrollable inside the available safe area.
- Only registered views can be highlighted. Native bar helpers target whole public bars, not private item subviews.
- Persistence is local. Multi-device synchronization and account routing belong to the app.
- No arbitrary `Shape` renderer, interaction-driven step completion, or automatic navigation between screens is provided yet.

## Run the example and tests

From the package root, with Xcode and [XcodeGen](https://github.com/yonaskolb/XcodeGen) installed:

```sh
xcodegen generate -s Example/project.yml
open Example/SpotlightExample.xcodeproj
```

Run the `SpotlightExample` scheme. Use the **Move / Fade / Shrink** picker, duration slider, and backdrop color picker to compare styles between a wide card and a 100×100 target. The callout hides before each transition and reappears after the new cutout settles. The example uses `.ephemeral`, so a finished or skipped tour can be started again.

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

Replace the destination with an installed simulator. Tests cover step transitions, cancellation, namespace isolation, View/ViewModel ownership, hosting boundaries, presentation dismissal, and Next/Skip interactions. Screenshots are diagnostic captures, not pixel-reference assertions.

## Versioning and releases

See the [commit message rules](Documentation/COMMITS.md) when contributing a change.

Package versions are **semantic Git tags**, such as `0.0.1`. They are separate from scenario IDs such as `workspace.introduction.v1`: upgrading the library does not implicitly replay your tours.

See [Releasing SpotlightKit](Documentation/Releasing.md) for repository layout, tag commands, version rules, and the release checklist. [CHANGELOG.md](CHANGELOG.md) tracks unreleased changes.

## License

A distribution license has not been selected for this package yet. No license badge or license grant is implied by this README.
