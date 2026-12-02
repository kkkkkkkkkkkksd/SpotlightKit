import SwiftUI

/// Shared appearance of a whole tour. Every option has a default; app factories can override only what they need.
public struct SpotlightStyleToken: Equatable, Sendable {
    public var backdrop: SpotlightBackdrop
    public var transition: SpotlightCutoutTransition
    public var motion: SpotlightMotion
    /// Applies to DefaultSpotlightCallout. Custom callout views own their appearance.
    public var callout: SpotlightCalloutStyle
    public var shape: SpotlightHighlightShape
    public var inset: CGFloat
    public var calloutPlacement: SpotlightCalloutPlacement
    public var calloutSpacing: CGFloat
    public var calloutHorizontalMargin: CGFloat
    /// Space reserved for application chrome inside the safe area.
    public var calloutInsets: EdgeInsets

    public init(
        backdrop: SpotlightBackdrop = .init(),
        transition: SpotlightCutoutTransition = .move,
        motion: SpotlightMotion = .init(),
        callout: SpotlightCalloutStyle = .init(),
        shape: SpotlightHighlightShape = .capsule,
        inset: CGFloat = 8,
        calloutPlacement: SpotlightCalloutPlacement = .automatic,
        calloutSpacing: CGFloat = 12,
        calloutHorizontalMargin: CGFloat = 16,
        calloutInsets: EdgeInsets = .init()
    ) {
        self.backdrop = backdrop
        self.transition = transition
        self.motion = motion
        self.callout = callout
        self.shape = shape
        self.inset = inset
        self.calloutPlacement = calloutPlacement
        self.calloutSpacing = calloutSpacing
        self.calloutHorizontalMargin = calloutHorizontalMargin
        self.calloutInsets = calloutInsets
    }

    public static var `default`: Self { .init() }
}

// Retain the qualified spellings used by existing clients.
public extension SpotlightStyleToken {
    typealias Motion = SpotlightMotion
    typealias Callout = SpotlightCalloutStyle
    typealias Backdrop = SpotlightBackdrop
    typealias CutoutTransition = SpotlightCutoutTransition
}
