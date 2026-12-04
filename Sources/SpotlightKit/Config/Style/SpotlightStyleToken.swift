import SwiftUI

/// Shared appearance of a whole tour. Every option has a default; app factories can override only what they need.
public struct SpotlightStyleToken: Equatable, Sendable {
    public var backdrop: SpotlightBackdrop
    public var transition: SpotlightCutoutTransition
    public var motion: SpotlightMotion
    /// Applies to DefaultSpotlightTip. Custom tip views own their appearance.
    public var tip: SpotlightTipStyle
    public var shape: SpotlightHighlightShape
    public var highlightPadding: SpotlightHighlightPadding
    public var tipPlacement: SpotlightTipPlacement
    public var tipSpacing: CGFloat
    public var tipHorizontalMargin: CGFloat
    /// Space reserved for application overlay inside the safe area.
    public var tipInsets: EdgeInsets

    public init(
        backdrop: SpotlightBackdrop = .init(),
        transition: SpotlightCutoutTransition = .move,
        motion: SpotlightMotion = .init(),
        tip: SpotlightTipStyle = .init(),
        shape: SpotlightHighlightShape = .capsule,
        highlightPadding: SpotlightHighlightPadding = 8,
        tipPlacement: SpotlightTipPlacement = .automatic,
        tipSpacing: CGFloat = 12,
        tipHorizontalMargin: CGFloat = 16,
        tipInsets: EdgeInsets = .init()
    ) {
        self.backdrop = backdrop
        self.transition = transition
        self.motion = motion
        self.tip = tip
        self.shape = shape
        self.highlightPadding = highlightPadding
        self.tipPlacement = tipPlacement
        self.tipSpacing = tipSpacing
        self.tipHorizontalMargin = tipHorizontalMargin
        self.tipInsets = tipInsets
    }

    public static var `default`: Self { .init() }
}

// Retain the qualified spellings used by existing clients.
public extension SpotlightStyleToken {
    typealias Motion = SpotlightMotion
    typealias Tip = SpotlightTipStyle
    typealias Backdrop = SpotlightBackdrop
    typealias CutoutTransition = SpotlightCutoutTransition
}
