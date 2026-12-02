# Appearance

SpotlightStyleToken defines flow defaults for the backdrop, cutout transition, motion, callout and layout. Shape and inset resolve from step, then target, then flow default. Standard callout colors use system semantics. Reduce Motion is read from the SwiftUI environment. Full-screen dissolve timing belongs to UIKit. Custom callouts own their content styling.

See the [guide's style settings](../../Documentation/Guide.md) and [example preset](../../Example/Modules/SpotlightExampleUI/SpotlightExampleView.swift). The default callout uses English button labels. The example uses its app string catalog for both UI frameworks. Consumers supply messages and can provide localized custom callouts.
