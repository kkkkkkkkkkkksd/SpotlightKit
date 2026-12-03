# Presentation

ExampleLauncher offers SwiftUI and UIKit. Each demo has Home and Settings tabs with native navigation. Home installs the spotlight on its own screen. The first target is its return button. Automatic scrolling reveals the quick note. The final target is the Settings tab item. Only a completed sequence selects Settings.

SpotlightPresentation presents a hosting controller over the current window with UIKit’s cross dissolve. Keep dismissal completion and its callbacks tied to that presenter. Targets in separate hosting trees can use the bridge described in the [guide](../../Documentation/Guide.md).
