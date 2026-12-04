# Changelog

## 0.0.1 — 2026-12-04

First release of SpotlightKit for iOS 16 and later.

- Build ordered onboarding sequences with typed targets, per-step messages, actions and progress.
- Mark SwiftUI targets or install a UIKit host with `spotlight(_:)` and mark descendant views with `spotlightTarget(_:)`. Highlight individual native tab items, including across tab changes.
- Use the built-in tip or provide custom tip content and overlay controls. Configure the backdrop, highlight padding, placement and move, fade or scale transitions through `SpotlightStyleToken`.
- Set uniform, axis-specific or individual edge padding for the cutout.
- Configure a start delay and check screen visibility when the delay expires.
- Track completion and skipping with namespaced UserDefaults or an ephemeral store. Observe step events with `opened` and `leaving`.
- Explore the SwiftUI and UIKit examples in English or Russian. Unit, hosting, UI and snapshot tests cover iOS 16.1, 17.5 and 26.5.
