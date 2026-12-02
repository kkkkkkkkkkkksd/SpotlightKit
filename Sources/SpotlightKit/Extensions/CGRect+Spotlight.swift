import SwiftUI

extension CGRect {
    /// Apply SwiftUI insets to a rectangle in the overlay coordinate space.
    func inset(by insets: EdgeInsets) -> CGRect {
        inset(by: UIEdgeInsets(
            top: insets.top,
            left: insets.leading,
            bottom: insets.bottom,
            right: insets.trailing
        ))
    }

    /// Bounds of the circle that encloses all four corners.
    func boundingCircle() -> CGRect {
        let diagonal = (width * width + height * height).squareRoot()
        let dx = -(diagonal - width) / 2
        let dy = -(diagonal - height) / 2
        return insetBy(dx: dx, dy: dy)
    }
}
