import SwiftUI

/// Owns a controller in a view model, or in SwiftUI state when installed in a View.
/// Store and behavior are fixed for the owner's lifetime. Change controller.style before starting a tour.
@propertyWrapper
public struct Spotlight: DynamicProperty {
    @StateObject private var viewController: SpotlightController
    private let ownerController: SpotlightController
    private var isInstalled = false

    public init(
        style: SpotlightStyleToken = .default,
        store: SpotlightStore = .userDefaults(),
        behavior: SpotlightBehavior = .init()
    ) {
        let controller = SpotlightController(style: style, store: store, behavior: behavior)
        ownerController = controller
        _viewController = StateObject(wrappedValue: controller)
    }

    public var wrappedValue: SpotlightController {
        // Reading State outside an installed View is unsupported. View models use their own box.
        isInstalled ? viewController : ownerController
    }

    public mutating func update() {
        isInstalled = true
    }
}
