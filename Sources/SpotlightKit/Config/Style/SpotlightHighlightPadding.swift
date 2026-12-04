import CoreGraphics

/// Outward distances from the measured target, in points. Negative values shrink the cutout.
public struct SpotlightHighlightPadding: Equatable, Sendable, ExpressibleByIntegerLiteral, ExpressibleByFloatLiteral {
    public var top: CGFloat
    public var leading: CGFloat
    public var bottom: CGFloat
    public var trailing: CGFloat

    public init(top: CGFloat = 0, leading: CGFloat = 0, bottom: CGFloat = 0, trailing: CGFloat = 0) {
        self.top = top
        self.leading = leading
        self.bottom = bottom
        self.trailing = trailing
    }

    public init(horizontal: CGFloat, vertical: CGFloat = 0) {
        self.init(top: vertical, leading: horizontal, bottom: vertical, trailing: horizontal)
    }

    public init(vertical: CGFloat) {
        self.init(horizontal: 0, vertical: vertical)
    }

    public init(_ all: CGFloat) {
        self.init(horizontal: all, vertical: all)
    }

    public init(integerLiteral value: Int) {
        self.init(CGFloat(value))
    }

    public init(floatLiteral value: Double) {
        self.init(CGFloat(value))
    }
}
