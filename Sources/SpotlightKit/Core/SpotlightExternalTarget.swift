import UIKit

struct SpotlightExternalTarget {
    let shape: SpotlightHighlightShape?
    let inset: CGFloat?
    /// Coordinates of the supplied window, never a process-global window.
    let frameProvider: (UIWindow) -> CGRect?
}

struct SpotlightResolvedTarget: Equatable {
    let frame: CGRect
    let cornerRadius: CGFloat
}
