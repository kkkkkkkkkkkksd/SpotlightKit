# Changelog

Changes are recorded by release tag.

## Unreleased

- Rename the custom hint API from `Callout` to `Tip`. Use `.spotlight(_:overlay:tip:)`, `SpotlightTipContext` and the `tip…` style parameters.
- Rename cutout expansion from `inset` to `highlightPadding`. Read progress with `stepNumber`, `stepCount`, `isFirstStep` and `isLastStep`.

- Support iOS 16.0 in the library and example. SwiftUI owners use Combine observation across all supported systems.

- Rename the public step events `revealed` and `left` to `opened` and `leaving`. Their payloads and delivery timing are unchanged.
- Localize the example interface in English and Russian.

## Initial development snapshot — 2026-12-02

### Added

- `@Spotlight` ownership for SwiftUI views and view models.
- Typed targets, grouped targets, and declarative step sequences.
- Adaptive spotlight and callout rendering with configurable animation.
- Built-in and application-provided callouts and chrome.
- Window-scoped UIKit targets and independent hosting-controller bridges.
- Lifecycle events, dismissal-aware completion, and missing-target policies.
- Namespaced UserDefaults persistence and an explicit ephemeral mode.
- A self-contained example, controller/layout tests, hosted tests, and UI tests.
- Move, fade, and scale cutout transitions, with an interactive style picker in the example.
- Sequenced callout animations: hide before scrolling, reveal after the cutout reaches the target.
- `SpotlightStyleToken` with defaulted backdrop, motion, layout, and standard-callout appearance.
- `@Spotlight(style:store:behavior:)`: appearance and persistence are independent; a running tour keeps its style until dismissal.
- Per-phase callout/cutout/scroll durations and shared easing; native presentation timing remains system-owned.
- Duration and backdrop-color controls in the example, including an animation-free mode.

### Changed

- Style is configured on the owner instead of the presentation modifier; the unreleased `SpotlightStyle` API is replaced by `SpotlightStyleToken`.
- The built-in callout uses semantic colors and respects the configured horizontal margin without an extra inset.

### Fixed

- Custom chrome and callouts use the presentation's safe area, even when the source window is unavailable.
- Full-screen presentation and dismissal cross dissolve instead of sliding vertically.
- Step transitions preserve the previous cutout until automatic scrolling finishes, then move to the final target once.
- Live geometry updates no longer receive a second animation that trails the underlying scroll.
