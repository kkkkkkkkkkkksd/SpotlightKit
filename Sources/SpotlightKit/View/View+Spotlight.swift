import SwiftUI

public extension View {
    /// Registers directly with the presenting controller across independent SwiftUI trees in the same window.
    /// For example, use this for a UIKit cell with its own UIHostingController.
    @MainActor
    func spotlightTarget<Target: Hashable>(
        _ target: Target,
        in controller: SpotlightController,
        shape: SpotlightHighlightShape? = nil,
        inset: CGFloat? = nil,
        prepare: (() -> Void)? = nil
    ) -> some View {
        background(SpotlightTargetBridge(
            target: AnyHashable(target), controller: controller, shape: shape, inset: inset, prepare: prepare
        ).allowsHitTesting(false))
    }

    /// Marks a view for an ancestor with `.spotlight(...)`. Use this overload for ordinary SwiftUI targets.
    /// Several views with the same target are combined into a single cutout.
    @MainActor
    func spotlightTarget<Target: Hashable>(
        _ target: Target,
        shape: SpotlightHighlightShape? = nil,
        inset: CGFloat? = nil,
        prepare: (() -> Void)? = nil
    ) -> some View {
        modifier(SpotlightTargetModifier(target: AnyHashable(target), shape: shape, inset: inset, prepare: prepare))
    }

    @MainActor
    func spotlight<Callout: View>(
        _ controller: SpotlightController,
        @ViewBuilder callout: @escaping (SpotlightCalloutContext) -> Callout
    ) -> some View {
        spotlight(controller, chrome: { _ in EmptyView() }, callout: callout)
    }

    @MainActor
    func spotlight<Callout: View, Chrome: View>(
        _ controller: SpotlightController,
        @ViewBuilder chrome: @escaping (SpotlightCalloutContext) -> Chrome,
        @ViewBuilder callout: @escaping (SpotlightCalloutContext) -> Callout
    ) -> some View {
        modifier(SpotlightModifier(controller: controller, chrome: chrome, callout: callout))
    }

    @MainActor
    func spotlight(_ controller: SpotlightController) -> some View {
        spotlight(controller) { DefaultSpotlightCallout($0, style: controller.presentationStyle.callout) }
    }
}
