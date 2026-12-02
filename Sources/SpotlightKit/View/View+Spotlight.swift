import SwiftUI

public extension View {
    /// Registers directly with the presenting controller across independent SwiftUI trees in the same window.
    /// For example, use this for a UIKit cell with its own UIHostingController.
    @MainActor
    func spotlightTarget<Target: Hashable>(
        _ target: Target,
        in controller: SpotlightController,
        shape: SpotlightHighlightShape? = nil,
        highlightPadding: CGFloat? = nil,
        prepare: (() -> Void)? = nil
    ) -> some View {
        background(SpotlightTargetBridge(
            target: AnyHashable(target), controller: controller, shape: shape, highlightPadding: highlightPadding, prepare: prepare
        ).allowsHitTesting(false))
    }

    /// Marks a view for an ancestor with `.spotlight(...)`. Use this overload for ordinary SwiftUI targets.
    /// Several views with the same target are combined into a single cutout.
    @MainActor
    func spotlightTarget<Target: Hashable>(
        _ target: Target,
        shape: SpotlightHighlightShape? = nil,
        highlightPadding: CGFloat? = nil,
        prepare: (() -> Void)? = nil
    ) -> some View {
        modifier(SpotlightTargetModifier(target: AnyHashable(target), shape: shape, highlightPadding: highlightPadding, prepare: prepare))
    }

    @MainActor
    func spotlight<Tip: View>(
        _ controller: SpotlightController,
        @ViewBuilder tip: @escaping (SpotlightTipContext) -> Tip
    ) -> some View {
        spotlight(controller, overlay: { _ in EmptyView() }, tip: tip)
    }

    /// Places additional controls in the presentation safe area and the tip beside the highlighted target.
    @MainActor
    func spotlight<Tip: View, Overlay: View>(
        _ controller: SpotlightController,
        @ViewBuilder overlay: @escaping (SpotlightTipContext) -> Overlay,
        @ViewBuilder tip: @escaping (SpotlightTipContext) -> Tip
    ) -> some View {
        modifier(SpotlightModifier(controller: controller, overlayContent: overlay, tip: tip))
    }

    @MainActor
    func spotlight(_ controller: SpotlightController) -> some View {
        spotlight(controller) { DefaultSpotlightTip($0, style: controller.presentationStyle.tip) }
    }
}
