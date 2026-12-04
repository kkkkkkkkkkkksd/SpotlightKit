# Integration guide

[← README](../README.md)

## Ownership

Use `@Spotlight` inside a SwiftUI View or a view model:

```swift
@MainActor
final class WorkspaceViewModel {
    enum Target: String, SpotlightTarget { case workspace }

    @Spotlight var onboarding

    func showIntroduction() {
        onboarding.start(SpotlightSequence(id: "workspace.v1") {
            SpotlightStep(target: Target.workspace, message: "Keep your ideas together.")
        })
    }
}
```

In a View, SwiftUI state retains the selected controller across value reconstruction while the view identity stays the same. In a view model, the controller belongs to that model. The wrapper does not read uninstalled SwiftUI State in a view model.

`SpotlightController` conforms to `ObservableObject` and is `@MainActor`. SwiftUI views with `@Spotlight` observe it automatically. A view that accepts a controller and displays its state directly can use `@ObservedObject`. Constructing it and obtaining its reference do not require main-actor isolation; reading its state and invoking its actions do. The wrapper does not silently dispatch work to another actor or isolate an entire view model. No controller subclass is required.

For dependency injection, instantiate `SpotlightController(style:store:behavior:)` directly and pass the same instance to its owner and presentation host. All three arguments are optional.

Store and behavior are fixed for the owner's lifetime. Passing different initializer arguments during a redraw of the same View does not replace its existing controller. Create a new owner or change the View identity to change the account or persistence scope. Change the existing controller's `style` to configure the next onboarding sequence. One controller must not be shared by independent presentation hosts.

### Screen visibility

Set `SpotlightBehavior(requiresVisibleScreen: true)` to require a visible host before target preparation. Apply `.spotlight` to the SwiftUI screen or install it on the owning UIKit view controller. A host on a tab container tracks the container’s lifetime. Visibility follows screen appearance and disappearance. It does not measure the highlighted view’s position or decide whether the app’s data is ready.

With visibility required, a zero-delay start on a hidden host returns `false` immediately. A delayed request can be scheduled before appearance. At the deadline a hidden screen finishes the attempt with `.cancelled`, while a visible screen begins target preparation. Leaving while an accepted start is still preparing cancels that attempt. Retry from the screen’s appearance callback when data is already available. With the default value of `false`, a controller can still accept a start before the host appears.

Attach the host outside the loading/content switch. After loading, call `onboarding.start(sequence)` to use `behavior.startDelay` (seconds), or pass `delay: 0.5` to override it for one run. The pause starts after acceptance, before target preparation. A second start during the pause returns `false`.

## Define scenarios and targets

A scenario has a stable string ID. Mark views and declare steps with the same `SpotlightTarget` value. The default step ID is the target’s `spotlightID`. A string-backed enum gets this property from its raw value:

```swift
enum WorkspaceTarget: String, SpotlightTarget { case search, favorites, notes }

func makeIntroduction(includesFavorites: Bool) -> SpotlightSequence {
    SpotlightSequence(id: "workspace.introduction.v1") {
        SpotlightStep(target: WorkspaceTarget.search, message: "Find an idea.")
        if includesFavorites {
            SpotlightStep(target: WorkspaceTarget.favorites, message: "Keep the best ones close.")
        }
        SpotlightStep(target: WorkspaceTarget.notes, message: "Capture something new.")
    }
}
```

The result builder accepts `if`, `if/else`, loops, and arrays of steps. Steps can explain the same target several times in declaration order:

```swift
SpotlightSequence(id: "search.details.v1") {
    SpotlightStep(id: "search.keyword", target: WorkspaceTarget.search, message: "Start with a keyword.")
    SpotlightStep(id: "search.filters", target: WorkspaceTarget.search, message: "You can also combine filters.")
}
```

Whole-sequence mode disambiguates repeated targets in declaration order. For saved step progress, use distinct stable IDs. An explicit step ID overrides the target’s ID and keeps the same view marked for both tips. An empty sequence or duplicate explicit IDs are rejected by `start`. Targets need not be consecutive integers. Multiple views with one target are grouped into a bounding rectangle; empty gaps between them are included in that rectangle. Conflicting group-member style settings should be avoided; set an override on the step when a group needs one consistent style.

## Presentation

Mark a view with `.spotlightTarget(...)`, then attach `.spotlight(controller)` to a suitable common ancestor. The host owns presentation, geometry, and automatic scrolling to targets in SwiftUI scroll views and UIKit scroll views.

Configuration precedence is **step → target → owner style**. Step and target overrides cover `shape` and `highlightPadding`. The owner's token includes dimming, tip placement, margins, reserved overlay space, and animation. Storage and behavior are separate from appearance:

```swift
@Spotlight private var standardOnboarding
@Spotlight(store: .ephemeral) private var previewOnboarding
@Spotlight(style: .onboarding, store: .userDefaults(namespace: "workspace"))
private var onboarding
```

`SpotlightStyleToken()` is a complete default token. Override only the values your app needs:

```swift
extension SpotlightStyleToken {
    static var onboarding: Self {
        .init(
            backdrop: .init(color: .black, opacity: 0.65),
            transition: .fade,
            motion: .init(duration: 0.25, tipDuration: 0.15, curve: .easeInOut),
            tip: .init(background: .white, foreground: .black, buttonForeground: .indigo)
        )
    }
}
```

| `SpotlightStyleToken` option | Default |
| --- | --- |
| `backdrop.color`, `backdrop.opacity` | Black, `0.7` |
| `shape`, `highlightPadding` | Capsule, `8` points per side |
| `tipPlacement` | Automatic |
| `tipSpacing` | `12` points from the padded cutout to the tip when there is room |
| `tipHorizontalMargin` | `16` points |
| `tipInsets` | Zero |
| `motion` | Ease in/out, `0.25` seconds per library-owned phase |
| `transition` | `.move` (`.fade` and `.scale` are also available) |
| `tip` | Semantic system background and primary text/buttons, body font, radius `16`, content insets `16`, spacing `12`, subtle shadow |

Motion supports `duration` for all library-owned phases, or individual `tipDuration`, `cutoutDuration`, and `scrollDuration` overrides. The shared `curve` is `.easeInOut`, `.easeIn`, `.easeOut`, or `.linear`. Durations are seconds per phase, not the total duration of a step change. Zero disables a phase; negative and non-finite values become zero. Opacity is clamped to `0...1` (non-finite values use `0.7`). UIKit's native full-screen cross dissolve keeps its system duration and curve; there is no `presentationDuration` override or custom presentation animator.

Presentation uses a full-screen cross dissolve. The tip appears only after presentation and cutout animations finish and its content has been measured. On Next, the tip fades out before scrolling begins; it fades back in after the new target is highlighted. Hidden or transitioning tips do not accept taps or accessibility focus.

Choose `transition: .move` to keep the cutout visible while scrolling and then move it to the new target, `.fade` to fade it out and back in, or `.scale` to close it and open it around the new target. All three use animation completions rather than timed layout guesses. The example's segmented picker lets you compare them with a wide card and a trailing 100×100 target.

Geometry updates within a step track the target without an additional animation. Set `motion: .none` (or all three durations to zero) to disable presentation, tip, cutout, and automatic-scroll animation; Reduce Motion also disables them. Custom target preparation remains app-owned.

Each successful `start` snapshots the owner's style through the end of dismissal. Assigning `onboarding.style` during a tour updates the next launch, preventing appearance changes halfway through a transition. Dynamic system and asset colors still resolve for the current appearance.

The `tip` token styles the built-in `DefaultSpotlightTip`: background, foreground, button foreground, font, corner radius, content insets, spacing, and shadow. Custom tip views own their visual appearance; the library still applies positioning and fade timing. The tip never travels visibly between targets.

The modal host forwards Dynamic Type, layout direction, locale, and color scheme. Pass app-specific dependencies explicitly to custom tips and overlay, or inject their environment values on those views.

Use the `overlay:` closure of `.spotlight(_:overlay:tip:)` to place extra controls inside the presentation’s safe area. Reserve space for controls in the owner's token with `SpotlightStyleToken(tipInsets: .init(top: 64, leading: 0, bottom: 8, trailing: 0))`.

`SpotlightTipContext` provides:

- `step`, one-based `stepNumber`, total `stepCount`, and zero-based `index`;
- `isFirstStep`, `isLastStep`, and `isSkippable`;
- `cutoutFrame` in local overlay coordinates and `containerSize`;
- `advance` for both Next and Done, `skip` to skip, and `finish` for deliberate early completion.

The standard tip displays Next, Done and Skip in English. Supply a custom tip to control wording, localization, colors, typography, or control placement. Step messages are strings supplied by the application; resolve them through your localization system.

## Behavior

```swift
@Spotlight(
    store: .userDefaults(namespace: "workspace.help"),
    behavior: .init(
        scrollsToTarget: true,
        advancesOnBackgroundTap: false,
        skipScope: .sequence,
        missingTarget: .cancel,
        targetTimeout: .seconds(5)
    )
) var onboarding
```

| Option | Default | Meaning |
| --- | --- | --- |
| `scrollsToTarget` | `true` | Attempt ordinary SwiftUI target scrolling. |
| `advancesOnBackgroundTap` | `true` | Advance when the dimmed background is tapped. |
| `skipScope` | `.sequence` | Skip only this sequence; `.allSequences` also records global opt-out in its store. |
| `missingTarget` | `.cancel` | Finish with `targetUnavailable`; `.skipStep` attempts the following step. |
| `targetTimeout` | Five seconds | Deadline for a missing target, not an artificial layout delay. |

When a target is not available, the controller waits for valid geometry. It does not treat a zero-sized or missing frame as the entire screen. Obsolete geometry and timeout results from a previous step are ignored.

A custom target `prepare` closure is an explicit preparation hook; it is not suppressed by `scrollsToTarget: false`. That setting controls the built-in automatic scrolling.

## Lifecycle and navigation

Give a step an optional `onAdvance` action when the next target requires app navigation. For example, a tab step can open the corresponding screen:

```swift
SpotlightStep(
    target: SpotlightTabItem(id: "lessons", titled: lessonsTitle),
    message: "Explore your lessons here.",
    onAdvance: openLessons
)
```

The action runs on the main actor after advancing to the next step. Skipping, cancellation, an unavailable target, and finishing the last step bypass it. Use `onEvent` to observe the tour: `opened` means the tip is ready for interaction, and `leaving` reports the step being exited and the reason.

Call controller actions on the main actor:

```swift
let sequence = SpotlightSequence(id: "workspace.v1") {
    SpotlightStep(target: WorkspaceTarget.notes, message: "Capture a new idea.")
}

let didStart = onboarding.start(sequence, onEvent: { event in
    switch event {
    case .opened(let step):
        print("Opened:", step.id)
    case .leaving(let step, let reason):
        print("Leaving:", step.id, reason)
    }
}, onFinish: { reason in
    if reason == .completed {
        // Navigate or present the next screen here, after overlay dismissal.
    }
})
```

`start` returns `false` for a completed/skipped/disabled scenario, an invalid sequence, or a controller that is already active or dismissing. A rejected start does not call the supplied callbacks.

`opened` is emitted once per step when its tip is ready for interaction. `leaving` is emitted when leaving a step, including a step that never became visible. It is independent of whether an action came from the tip or directly from the controller.

Each `.leaving(step, reason)` event describes the action or condition that ended that step. `onFinish` reports the outcome of the whole sequence once.

| Action or condition | Step exit | Sequence outcome |
| --- | --- | --- |
| `advance()` with another step available | `.advanced` | Continues |
| `advance()` on the last step | `.advanced` | `.completed` |
| Explicit `finish()` on any step | `.finishRequested` | `.completed` |
| Accepted `skip()` | `.skipped` | `.skipped` |
| Explicit or system cancellation | `.cancelled` | `.cancelled` |
| Target times out with `missingTarget: .cancel` (default) | `.targetUnavailable` | `.targetUnavailable` |
| Target times out with `.skipStep` | `.targetUnavailable` | Continues if another step exists, otherwise `.targetUnavailable` |

Both the default Next and Done buttons call `advance()`. The optional step action `onAdvance` runs only when advancing to another step. The store records a completed or skipped sequence. A target timeout leaves it eligible for a later run.

A presented overlay is dismissed before `onFinish` runs. If nothing was presented, completion can be immediate. Use `[weak self]` when callbacks capture an owner that retains the controller. `cancel()` never records completion. `isSkippable: false` prevents `skip()`, but does not prevent cancellation.

## Custom scrolling and hosting boundaries

For a custom scroll container, provide a preparation closure on the target:

```swift
Text("Quick notes")
    .spotlightTarget(WorkspaceTarget.notes, prepare: {
        // Ask your own scroll container to reveal this target.
    })
```

Preparation must make the target's geometry available. For a lazy or custom container whose target does not exist yet, prepare the container before starting the sequence. For example, to highlight the last row in a `UITableView`, resolve the item’s current index path from your data source and call `tableView.scrollToRow(at: indexPath, at: .middle, animated: false)` before `start`, or in the preceding step’s `onAdvance`. In `cellForRowAt`, mark the cell with `cell.spotlightTarget(item)` each time you configure it, using an item that conforms to `SpotlightTarget`. A `prepare` closure registered on a cell becomes available only after the cell exists. Nested independent scroll containers also need an explicit bridge.

SwiftUI preferences do not cross independent `UIHostingController` trees. When a SwiftUI cell is hosted separately inside UIKit, use the controller-taking overload:

```swift
Text("Quick notes")
    .spotlightTarget(
        WorkspaceTarget.notes,
        in: onboarding,
        shape: .roundedRectangle(cornerRadius: 16),
        prepare: {
            // Reveal the corresponding item in your UIKit container.
        }
    )
```

The library registers the view in the host's window. Several such cells can form a group, including a group that also contains ordinary SwiftUI targets.

## UIKit targets

For a native labeled tab in a SwiftUI `TabView` or UIKit `UITabBar`, use `SpotlightTabItem(id:titled:)` as the step target. It resolves the button in the presentation window when the step is displayed. Use a stable ID for persistence and the same localized title as the tab for lookup. Icon-only tabs, missing or ambiguous captions, and layouts without a recognizable tab button use the configured missing-target behavior. The application still controls tab selection.

Install `spotlight(onboarding)` once in the owning view controller’s `viewDidLoad`. A `UITabBarController` can own a sequence across tabs. A screen controller can own a local sequence. To customize the content, use `spotlight(onboarding, tip: { MyTip(context: $0) })` or the overload with `overlay:` and `tip:`. Start the sequence on that same controller with `onboarding.start(sequence)`.

Mark a native view directly. The method returns the same view and tracks it as it attaches to or leaves the host window:

```swift
searchView.spotlightTarget(WorkspaceTarget.search, highlightPadding: .init(horizontal: 6, vertical: 3))
```

A marked view finds the nearest host in its view hierarchy. Use `spotlightTarget(_:in:)` to specify another owner explicitly in the same window. Several marked views can share one target to form a single highlight. Marking the same UIKit view again updates its target and options. When supplying a `prepare` closure that references the view or its owner, capture it weakly.

Use `setExternalTarget` when you supply custom geometry, for example for a whole navigation bar:

```swift
onboarding.setExternalTarget(WorkspaceTarget.navigationBar) { window in
    SpotlightUIKit.navigationBarFrame(in: window)
}
```

The provider receives the window that owns this presentation host and returns a frame in that window's coordinates. `SpotlightUIKit.frame(of:in:)` rejects another window and hidden/transparent ancestor chains. Whole-bar helpers are available as `tabBarFrame(in:)` and `navigationBarFrame(in:)`.

Registration and removal are observed. SwiftUI target registrations take priority over an external provider for the same target. External providers are reevaluated when the host/layout or registration changes; register again when UIKit geometry changes without causing a SwiftUI update. Avoid strong captures of target views.

## Persistence and account scope

`SpotlightStore.userDefaults()` uses namespace `spotlight`. Configure another namespace or a defaults container when needed:

```swift
let store = SpotlightStore.userDefaults(namespace: "workspace.help")
let controller = SpotlightController(store: store)
```

With the default `.wholeSequence` mode, the built-in store records completion or skip for the entire `SpotlightSequence.id`. Starting a sequence, opening a step and advancing between steps do not write a checkpoint. Cancellation and a sequence ending with `.targetUnavailable` leave the stored outcome unchanged. An interrupted sequence starts at index zero on its next accepted run.

Use `progress: .onStepOpened` or `.onStepAdvanced` on a flat sequence or a sequence of screen stages. Staged sequences default to `.onStepAdvanced` and require a step-based progress mode. Both forms require nonempty, unique resolved step IDs. A target’s stable ID is sufficient when it identifies a single step. A stage needs a unique nonempty ID and at least one step. Invalid declarations return `false` from `start`. The built-in UserDefaults store records the stable step ID at the selected point. In `.onStepOpened`, the checkpoint is written just before the opened event, when the tip has finished appearing. Closing the app with the final tip visible leaves no pending step. In `.onStepAdvanced`, an accepted advance saves progress before navigation. Cancellation while the tip is open leaves it eligible for another visit. If that ID is absent in a revised sequence, the next run begins at the first step.

Each host starts its own stage and uses the same store namespace. A stage accepts only the next pending step in the shared order. Progress in the tip is relative to the entire sequence. At a stage boundary the overlay closes and `onComplete` runs after dismissal. The app supplies the navigation and waits for destination data. Cancel or target timeout preserves the last checkpoint. In per-step mode a missing target ends the presentation even with `.skipStep`, so an unavailable step can be retried. Explicit `finish()` completes the whole sequence. Neither explicit finish nor skip triggers stage navigation.

A namespace isolates all stored progress and global opt-out. Reusing it intentionally shares progress between controllers. Internal key names are not part of the public API.

An `.ephemeral` store keeps step checkpoints in memory for the lifetime of that store. Pass the same instance to all controllers in a staged preview. Completing or skipping clears the checkpoint and allows replay after dismissal. Creating a fresh ephemeral store also starts progress from the beginning.

A custom `SpotlightStore` can bridge already-loaded account flags. For per-step support, supply a `SpotlightCheckpointStore` in the `checkpoints:` parameter. A custom store without checkpoints accepts whole-sequence progress only. Its hooks are synchronous `@MainActor @Sendable` closures. Perform network loading outside those hooks; create a new owner with the desired store after an account change.

Local persistence does not guarantee progress across reinstalls, cleared app data, devices, or accounts unless the application provides those semantics.
