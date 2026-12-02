public enum SpotlightCutoutTransition: String, CaseIterable, Sendable {
    /// Keep the cutout visible during scrolling, then move and resize it to the next target.
    case move
    /// Fade out before scrolling and fade in at the next target.
    case fade
    /// Shrink closed before scrolling, then expand around the next target.
    case scale
}
