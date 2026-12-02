/// Preferred position of the callout relative to its highlighted element.
public enum SpotlightCalloutPlacement: Equatable, Sendable {
    case above
    case below
    /// Prefer below if the callout fits. Otherwise use the side with more room.
    case automatic
}
