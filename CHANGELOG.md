# Changelog

## 0.0.2 — 2026-12-07

- Resume a sequence across screens with `SpotlightStage`.
- Choose when to save progress. Use `.wholeSequence` for the whole flow, `.onStepOpened` when a tip appears, or `.onStepAdvanced` when the user taps Next or Done.
- Adopt `SpotlightTarget` on your target types. String-backed enums provide stable step IDs through their raw values. Give each step an explicit ID when reusing one target in a resumable sequence.

## 0.0.1 — 2026-12-04

First release of SpotlightKit for iOS 16 and later.

- Build ordered onboarding sequences with typed targets, per-step messages, actions and progress.
- Mark SwiftUI targets or install a UIKit host with `spotlight(_:)` and mark descendant views with `spotlightTarget(_:)`. Highlight individual native tab items, including across tab changes.
- Use the built-in tip or provide custom tip content and overlay controls. Configure the backdrop, highlight padding, placement and move, fade or scale transitions through `SpotlightStyleToken`.
- Set uniform, axis-specific or individual edge padding for the cutout.
- Configure a start delay and check screen visibility when the delay expires.
- Track completion and skipping with namespaced UserDefaults or an ephemeral store. Observe step events with `opened` and `leaving`.
- Explore the SwiftUI and UIKit examples in English or Russian. Unit, hosting, UI and snapshot tests cover iOS 16.1, 17.5 and 26.5.
