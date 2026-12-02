import CoreGraphics

/// Shape of the cutout around a target.
public enum SpotlightHighlightShape: Equatable, Sendable {
    /// Encloses every corner of the target.
    case circle
    /// Rounds the target by half its shorter side.
    case capsule
    case roundedRectangle(cornerRadius: CGFloat)
}
