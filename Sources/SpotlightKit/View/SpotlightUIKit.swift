import UIKit

/// Public UIKit surfaces only. Item-level targets should supply their actual UIView.
@MainActor
public enum SpotlightUIKit {
    public static func frame(of view: UIView, in window: UIWindow) -> CGRect? {
        guard view.window === window else { return nil }
        var ancestor: UIView? = view
        while let current = ancestor {
            guard !current.isHidden, current.alpha > 0 else { return nil }
            ancestor = current.superview
        }
        return view.convert(view.bounds, to: window)
    }

    public static func tabBarFrame(in window: UIWindow) -> CGRect? {
        guard let root = window.rootViewController,
              let tab = visibleTabBar(in: root) else { return nil }
        return frame(of: tab, in: window)
    }

    public static func navigationBarFrame(in window: UIWindow) -> CGRect? {
        guard let root = window.rootViewController,
              let navigationBar = visibleNavigationBar(in: root) else { return nil }
        return frame(of: navigationBar, in: window)
    }

    private static func visibleTabBar(in controller: UIViewController) -> UITabBar? {
        // The spotlight cover belongs to the same host; inspect its presenting hierarchy.
        if let tab = controller as? UITabBarController { return tab.tabBar }
        if let nav = controller as? UINavigationController, let visible = nav.visibleViewController {
            return visibleTabBar(in: visible)
        }
        for child in controller.children where child.viewIfLoaded?.window != nil {
            if let bar = visibleTabBar(in: child) { return bar }
        }
        return nil
    }

    private static func visibleNavigationBar(in controller: UIViewController) -> UINavigationBar? {
        if let tab = controller as? UITabBarController, let selected = tab.selectedViewController {
            return visibleNavigationBar(in: selected)
        }
        if let nav = controller as? UINavigationController, !nav.isNavigationBarHidden { return nav.navigationBar }
        for child in controller.children where child.viewIfLoaded?.window != nil {
            if let bar = visibleNavigationBar(in: child) { return bar }
        }
        return nil
    }
}
