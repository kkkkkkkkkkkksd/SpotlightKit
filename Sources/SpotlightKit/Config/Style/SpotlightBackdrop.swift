import SwiftUI

public struct SpotlightBackdrop: Equatable, Sendable {
    public var color: Color
    private var storedOpacity = 0.7

    public var opacity: Double {
        get { storedOpacity }
        set { storedOpacity = newValue.isFinite ? min(1, max(0, newValue)) : 0.7 }
    }

    public init(color: Color = .black, opacity: Double = 0.7) {
        self.color = color
        self.opacity = opacity
    }
}
