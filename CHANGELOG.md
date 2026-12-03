# Changelog

## Unreleased

- Replace `SpotlightExitReason` with `SpotlightStepExitReason` for step events and `SpotlightFinishReason` for sequence completion. In step-event switches, handle `.advanced` for every accepted advance and `.finishRequested` for an explicit finish. Handle `.completed` only in `onFinish`.

- Install onboarding in a UIKit view controller with `spotlight(_:)`. Descendant views use `spotlightTarget(_:)` to register with their nearest host.

- Mark native UIKit views with `spotlightTarget(_:in:shape:highlightPadding:prepare:)` and chain further setup on the original view.

## 0.0.1 — 2026-12-02

First release of SpotlightKit for iOS 16 and later.

- Build ordered onboarding sequences with typed targets, per-step messages, actions and progress.
- Mark targets in SwiftUI or provide window-relative frames from UIKit. Highlight individual native tab items, including across tab changes.
- Use the built-in tip or provide custom tip content and overlay controls. Configure the backdrop, highlight padding, placement and move, fade or scale transitions through `SpotlightStyleToken`.
- Track completion and skipping with namespaced UserDefaults or an ephemeral store. Observe step events with `opened` and `leaving`.
- Explore the SwiftUI and UIKit examples in English or Russian. Unit, hosting, UI and snapshot tests cover iOS 16.1, 17.5 and 26.5.
