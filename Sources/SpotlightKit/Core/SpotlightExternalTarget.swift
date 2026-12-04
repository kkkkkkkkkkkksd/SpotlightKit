import UIKit

struct SpotlightExternalTarget {
    let shape: SpotlightHighlightShape?
    let highlightPadding: SpotlightHighlightPadding?
    /// Coordinates of the supplied window, never a process-global window.
    let frameProvider: (UIWindow) -> CGRect?
}

struct SpotlightResolvedTarget: Equatable {
    let frame: CGRect
    let cornerRadius: CGFloat
}
