# Module boundaries

Application code imports SpotlightKit to mark targets, own a controller or customize a token. SwiftUI supplies views, colors, fonts and environment values. UIKit owns windows, controllers and scroll views. Combine supplies ObservableObject and Published for the controller. Foundation and CoreGraphics supply storage and geometry types.

The example entry point imports SpotlightExampleUI. Unit and hosting tests use XCTest with testable access to SpotlightKit. UI tests drive the example with XCTest's application proxy.
