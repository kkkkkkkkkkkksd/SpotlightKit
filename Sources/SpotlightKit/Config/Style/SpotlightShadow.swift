import SwiftUI

public struct SpotlightShadow: Equatable, Sendable {
    public var color: Color
    public var radius: CGFloat
    public var x: CGFloat
    public var y: CGFloat

    public init(color: Color = .black.opacity(0.12), radius: CGFloat = 12, x: CGFloat = 0, y: CGFloat = 4) {
        self.color = color
        self.radius = radius
        self.x = x
        self.y = y
    }
}
