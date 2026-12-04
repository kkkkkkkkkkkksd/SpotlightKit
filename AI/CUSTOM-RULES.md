# Team instructions

Add frequently missed local conventions here. State where each applies, give a concrete example and explain the reason.

Use the [commit message rules](../Documentation/COMMITS.md) for commit subjects and bodies.

- Use `.spotlightTarget(id)` for SwiftUI targets under a common presentation host. Pass `in: onboarding` across independent hosting trees in the same window, for example a separately hosted UIKit cell.
- For a screen that loads data, follow [Start after loading screen data](../README.md#start-after-loading-screen-data). Use `requiresVisibleScreen` for screen-owned flows and reuse the screen’s existing data and appearance events. Mark the target and let SpotlightKit measure and scroll. Add a viewport check only when the product requires waiting for manual scrolling. Verify a concrete container limitation before adding custom geometry or a layout delay.
- For a new consumer flow, check the app’s existing scenarios, tip and style first, then compare the [example integration](../Example/Modules/SpotlightExampleUI/Onboarding). Derive eligibility and button behavior from the feature requirements.
- Keep flow appearance on the owner. Applications can declare their own preset in an extension of SpotlightStyleToken and pass it as `.onboarding`. Persistence is a separate choice.
- Prefer early exits for unmet preconditions and exhaustive switches for distinct alternatives. Keep a simple conditional when it expresses an optional action.
- Prefer shallow model declarations. Keep view helpers private and group related helpers in a same-file extension when it makes the rendering path easier to follow.
- Use static members when callers need a type-level preset, factory or protocol requirement. Avoid a static utility and a qualified Self call merely to validate an instance property.
- Extract coordinate operations where callers share the same semantics. Keep the coordinate space and window explicit at UIKit/SwiftUI boundaries.
- Before adding a public API, check the existing declarations and style options for the same behavior. When changing a public contract, update its usage guide, the relevant example and affected tests together. Library-internal usage alone cannot establish that an exported symbol is unused by clients.
- Use public platform APIs available at the iOS deployment minimum. Keep UIKit presentation and UI state mutations on the main actor. Resolve isolation issues at the owning boundary and avoid suppressing diagnostics with `nonisolated(unsafe)`.
- Name a file with one principal type after that type. Keep small related helpers and aliases together. For a file devoted to extending one type, use `Type+Purpose.swift`, as in [View+Spotlight.swift](../Sources/SpotlightKit/View/View+Spotlight.swift).
