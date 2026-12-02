# Presentation

SpotlightExampleApp creates SpotlightExampleView in its WindowGroup. The screen uses a NavigationStack. Each application host attaches its own spotlight modifier. SpotlightPresentation presents a hosting controller over the current window with UIKit's cross dissolve. Keep dismissal completion and its callbacks tied to that presenter. Targets in separate hosting trees can use the bridge described in the [guide](../../Documentation/Guide.md).
