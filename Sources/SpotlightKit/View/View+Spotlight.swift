import SwiftUI

public extension View {
    /// Pass `in: onboarding` when a view belongs to the screen visually but its anchor
    /// cannot reach the screen’s `spotlight` modifier, for example in a UIKit cell hosted
    /// by a separate `UIHostingController` in the same window.
    /// Use `spotlightTarget(_:)` when the host already receives the anchor, as it does
    /// for the example’s toolbar button with `spotlight` on the enclosing `NavigationStack`.
    @MainActor
    func spotlightTarget<Target: SpotlightTarget>(
        _ target: Target,
        in controller: SpotlightController,
        shape: SpotlightHighlightShape? = nil,
        highlightPadding: SpotlightHighlightPadding? = nil,
        prepare: (() -> Void)? = nil
    ) -> some View {
        background(SpotlightTargetBridge(
            target: AnyHashable(target), controller: controller, shape: shape, highlightPadding: highlightPadding, prepare: prepare
        ).allowsHitTesting(false))
    }

    /// Marks a view for an ancestor with `.spotlight(...)`. Use this overload for ordinary SwiftUI targets.
    /// Several views with the same target are combined into a single cutout.
    @MainActor
    func spotlightTarget<Target: SpotlightTarget>(
        _ target: Target,
        shape: SpotlightHighlightShape? = nil,
        highlightPadding: SpotlightHighlightPadding? = nil,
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
