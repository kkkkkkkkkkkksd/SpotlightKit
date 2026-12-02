import CoreGraphics

/// Presentation data and controller actions for application-owned content.
public struct SpotlightCalloutContext {
    public let step: SpotlightStep
    public let index: Int
    public let count: Int
    /// The displayed step number, starting at one.
    public var stepNumber: Int { index + 1 }
    public var isFirst: Bool { index == 0 }
    public var isLast: Bool { stepNumber == count }
    public let isSkippable: Bool
    /// Coordinates local to the overlay.
    public let cutoutFrame: CGRect
    public let containerSize: CGSize
    /// Shows the next step or completes the sequence on its last step.
    public let advance: () -> Void
    public let skip: () -> Void
    public let finish: () -> Void
}
