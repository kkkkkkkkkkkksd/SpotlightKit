import CoreGraphics

/// Presentation data and controller actions for application-owned content.
public struct SpotlightCalloutContext {
    public let step: SpotlightStep
    public let index: Int
    public let count: Int
    public let isFirst: Bool
    public let isLast: Bool
    public let isSkippable: Bool
    /// Coordinates local to the overlay.
    public let cutoutFrame: CGRect
    public let containerSize: CGSize
    public let advance: () -> Void
    public let skip: () -> Void
    public let finish: () -> Void
}
