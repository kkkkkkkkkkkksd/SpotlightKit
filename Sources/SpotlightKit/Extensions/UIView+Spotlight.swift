import UIKit

public extension UIView {
    /// Pass `in: onboarding` when a view belongs to the screen visually but lives outside
    /// the view hierarchy where you installed `spotlight(_:)`, in the same window.
    /// For example, a navigation controller places a bar button’s custom view in its navigation bar.
    /// The button cannot find the screen’s onboarding by walking up its superviews.
    /// Returns the same view so further configuration can be chained.
    /// Calling it again updates the registration, for example when configuring a reusable cell.
    @discardableResult
    func spotlightTarget<Target: SpotlightTarget>(
        _ target: Target,
        in controller: SpotlightController,
        shape: SpotlightHighlightShape? = nil,
        highlightPadding: SpotlightHighlightPadding? = nil,
        prepare: (() -> Void)? = nil
    ) -> Self {
        markSpotlightTarget(target, controller: controller, shape: shape, highlightPadding: highlightPadding, prepare: prepare)
    }

    /// Uses the nearest ancestor view controller with an installed spotlight.
    @discardableResult
    func spotlightTarget<Target: SpotlightTarget>(
        _ target: Target,
        shape: SpotlightHighlightShape? = nil,
        highlightPadding: SpotlightHighlightPadding? = nil,
        prepare: (() -> Void)? = nil
    ) -> Self {
        markSpotlightTarget(target, controller: nil, shape: shape, highlightPadding: highlightPadding, prepare: prepare)
    }

    private func markSpotlightTarget<Target: SpotlightTarget>(
        _ target: Target, controller: SpotlightController?, shape: SpotlightHighlightShape?,
        highlightPadding: SpotlightHighlightPadding?, prepare: (() -> Void)?
    ) -> Self {
        let probe: UIKitTargetProbe
        if let existing = subviews.first(where: { $0 is UIKitTargetProbe }) as? UIKitTargetProbe {
            probe = existing
        } else {
            probe = UIKitTargetProbe(frame: bounds)
            probe.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            probe.isUserInteractionEnabled = false
            probe.accessibilityElementsHidden = true
            insertSubview(probe, at: 0)
        }
        probe.usesNearestSpotlightController = controller == nil
        probe.configure(target: AnyHashable(target), controller: controller, shape: shape,
                        highlightPadding: highlightPadding, prepare: prepare)
        return self
    }
}

final class UIKitTargetProbe: SpotlightTargetProbe {
    var usesNearestSpotlightController = false

    override var registrationController: SpotlightController? {
        usesNearestSpotlightController ? nearestSpotlightController : super.registrationController
    }

    override var measuredView: UIView? { superview }

    // A native control can live outside the SwiftUI host, for example in a navigation bar.
    override func visibleFrame(in window: UIWindow, hostFrame: CGRect) -> CGRect? {
        guard let superview else { return nil }
        return SpotlightUIKit.frame(of: superview, in: window)?.intersection(window.bounds)
    }
}
