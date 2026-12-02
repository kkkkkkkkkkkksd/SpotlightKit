/// Preferred position of the tip relative to its highlighted element.
public enum SpotlightTipPlacement: Equatable, Sendable {
    case above
    case below
    /// Prefer below if the tip fits. Otherwise use the side with more room.
    case automatic
}
