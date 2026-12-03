import SwiftUI

public extension UIViewController {
    /// Installs onboarding on this controller. Descendant views can use `spotlightTarget(_:)`.
    func spotlight(_ controller: SpotlightController) {
        installSpotlight(controller, content: Color.clear.spotlight(controller))
    }

    func spotlight<Tip: View>(
        _ controller: SpotlightController,
        @ViewBuilder tip: @escaping (SpotlightTipContext) -> Tip
    ) {
        installSpotlight(controller, content: Color.clear.spotlight(controller, tip: tip))
    }

    func spotlight<Tip: View, Overlay: View>(
        _ controller: SpotlightController,
        @ViewBuilder overlay: @escaping (SpotlightTipContext) -> Overlay,
        @ViewBuilder tip: @escaping (SpotlightTipContext) -> Tip
    ) {
        installSpotlight(controller, content: Color.clear.spotlight(controller, overlay: overlay, tip: tip))
    }

    private func installSpotlight(_ controller: SpotlightController, content: some View) {
        if let host = spotlightHost {
            if host.onboarding === controller {
                host.rootView = AnyView(content)
                return
            }
            host.onboarding.cancel()
            host.willMove(toParent: nil)
            host.view.removeFromSuperview()
            host.removeFromParent()
        }
        let host = SpotlightUIKitHost(onboarding: controller, content: AnyView(content))
        addChild(host)
        host.view.frame = view.bounds
        host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        host.view.backgroundColor = .clear
        host.view.isUserInteractionEnabled = false
        view.insertSubview(host.view, at: 0)
        host.didMove(toParent: self)
        if view.window != nil {
            refreshInheritedTargets(in: view)
        }
    }
}

private extension UIViewController {
    // Already attached targets can predate the installation of this host.
    func refreshInheritedTargets(in view: UIView) {
        if let probe = view as? UIKitTargetProbe {
            if probe.usesNearestSpotlightController { probe.publishAfterLayout() }
            return
        }
        for subview in view.subviews {
            refreshInheritedTargets(in: subview)
        }
    }

    var spotlightHost: SpotlightUIKitHost? {
        children.lazy.compactMap { $0 as? SpotlightUIKitHost }.first
    }
}

extension UIView {
    var nearestSpotlightController: SpotlightController? {
        var ancestor: UIView? = self
        while let view = ancestor {
            if let owner = view.next as? UIViewController, owner.viewIfLoaded === view,
               let host = owner.spotlightHost {
                return host.onboarding
            }
            ancestor = view.superview
        }
        return nil
    }
}

private final class SpotlightUIKitHost: UIHostingController<AnyView> {
    let onboarding: SpotlightController

    init(onboarding: SpotlightController, content: AnyView) {
        self.onboarding = onboarding
        super.init(rootView: content)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }
}
