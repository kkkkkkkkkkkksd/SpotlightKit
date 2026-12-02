# Presentation

SpotlightExampleApp creates ExampleLauncher in its WindowGroup. The two lesson demos present Home, Lessons and Settings in a TabView with NavigationStack or a UITabBarController with UINavigationController. Advancing from the first step selects Lessons. The playground uses its own NavigationStack. Each application host attaches its own spotlight modifier. SpotlightPresentation presents a hosting controller over the current window with UIKit's cross dissolve. Keep dismissal completion and its callbacks tied to that presenter. Targets in separate hosting trees can use the bridge described in the [guide](../../Documentation/Guide.md).

In the iPhone lesson onboarding, the first step measures the native tab control containing the visible Lessons caption. The last step registers the return button directly through a SwiftUI target or a UIKit view provider. The whole-bar helpers remain available for tours that explain an entire bar.
