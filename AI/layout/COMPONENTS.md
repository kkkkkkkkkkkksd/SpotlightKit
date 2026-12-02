# Components

| Entry | Responsibility and example |
| --- | --- |
| DefaultSpotlightTip | Shows the optional message, skip when available, and advance or finish. Uses native buttons with accessibility identifiers. Colors, typography, padding, spacing, corners and shadow come from the tip style. The default spotlight modifier supplies it. |
| spotlightTarget | Registers bounds and optional shape, highlightPadding and preparation on an existing view. Used on the demo card and quick note. |
| spotlight | Installs one presentation host. Overloads accept custom tip and overlay builders using SpotlightTipContext. The host manages geometry, hit testing and accessibility during step transitions. |

See the [public API and examples](../../README.md) and [view implementations](../../Sources/SpotlightKit/View).
