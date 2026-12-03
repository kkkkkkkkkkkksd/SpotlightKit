# Appearance

SpotlightStyleToken defines flow defaults for the backdrop, cutout transition, motion, tip and layout. Shape and highlightPadding resolve from step, then target, then flow default. Standard tip colors use system semantics. Reduce Motion is read from the SwiftUI environment. Full-screen dissolve timing belongs to UIKit. Custom tips own their content styling.

See the [guide's style settings](../../Documentation/Guide.md) and [example preset](../../Example/Modules/SpotlightExampleUI/Onboarding/OnboardingStyle.swift). The default tip uses English button labels. The example uses its app string catalog for both UI frameworks. Consumers supply messages and can provide localized custom tips.
