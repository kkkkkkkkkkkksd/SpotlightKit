import UIKit

/// A native tab button identified by its unique, visible, localized title in the host window.
public struct SpotlightTabItem: SpotlightTarget, Sendable {
    public let spotlightID: String
    private let title: String

    /// The ID stays the same when the visible tab title is translated.
    public init(id: String, titled title: String) {
        spotlightID = id
        self.title = title
    }

    @MainActor
    func frame(in window: UIWindow) -> CGRect? {
        guard !title.isEmpty else { return nil }
        var matches: [CGRect] = []
        window.visitVisibleViews(of: UITabBar.self) { bar in
            let visibleBounds = bar.convert(bar.bounds, to: window).intersection(window.bounds)
            var buttonFrames: [CGRect] = []
            bar.visitVisibleViews(of: UILabel.self) { label in
                guard label.text == title,
                      visibleBounds.intersects(label.convert(label.bounds, to: window)),
                      let button = label.enclosingControl(in: bar),
                      let frame = SpotlightUIKit.frame(of: button, in: window) else { return }
                // A glass tab can have multiple controls occupying the same item frame.
                if !buttonFrames.contains(frame) { buttonFrames.append(frame) }
            }
            matches.append(contentsOf: buttonFrames)
        }
        return matches.count == 1 ? matches.first : nil
    }
}

private extension UIView {
    func visitVisibleViews<T: UIView>(of type: T.Type, _ visit: (T) -> Void) {
        guard !isHidden, alpha > 0 else { return }
        if let match = self as? T {
            visit(match)
            return
        }
        for child in subviews {
            child.visitVisibleViews(of: type, visit)
        }
    }

    func enclosingControl(in bar: UITabBar) -> UIControl? {
        var ancestor = superview
        while let view = ancestor, view !== bar {
            if let control = view as? UIControl { return control }
            ancestor = view.superview
        }
        return nil
    }
}
