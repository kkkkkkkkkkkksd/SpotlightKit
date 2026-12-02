import CoreGraphics

/// Presentation data and controller actions for application-owned content.
public struct SpotlightTipContext {
    public let step: SpotlightStep
    public let index: Int
    public let stepCount: Int
    /// The displayed step number, starting at one.
    public var stepNumber: Int { index + 1 }
    public var isFirstStep: Bool { index == 0 }
    public var isLastStep: Bool { stepNumber == stepCount }
    public let isSkippable: Bool
    /// Coordinates local to the overlay.
    public let cutoutFrame: CGRect
    public let containerSize: CGSize
    /// Shows the next step or completes the sequence on its last step.
    public let advance: () -> Void
    public let skip: () -> Void
    public let finish: () -> Void
}
