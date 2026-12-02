# Swift review conventions

The [team instructions](CUSTOM-RULES.md) define preferences for new work. In the 2026-12-02 checkout the overlay and source modifier both put rendering or resolution helpers in private extensions. Use the same access boundary when a view grows. Small views such as DefaultSpotlightCallout keep the body next to their inputs.

Keep pure geometry in SpotlightLayout or a geometry extension. Keep UIKit presentation, cancellation and completion on the main actor. Review closure ordering and re-entry when moving a guard across an event callback. Tests exercise dismissal and immediate restart. Keep style construction available through initializers with independent defaults. Protocol witnesses such as PreferenceKey.reduce and result-builder operations require static dispatch.

The checkout has no SwiftLint or formatter configuration. Use the project's build and tests to validate edits.
