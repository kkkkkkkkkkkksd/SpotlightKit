import SwiftUI

public struct SpotlightCalloutStyle: Equatable, Sendable {
    public typealias Shadow = SpotlightShadow

    public var background: Color
    public var foreground: Color
    public var buttonForeground: Color
    public var font: Font
    public var cornerRadius: CGFloat
    public var contentInsets: EdgeInsets
    public var spacing: CGFloat
    public var shadow: SpotlightShadow

    var primaryActionFont: Font { font.weight(.semibold) }

    public init(
        background: Color = Color(uiColor: .systemBackground),
        foreground: Color = .primary,
        buttonForeground: Color = .primary,
        font: Font = .body,
        cornerRadius: CGFloat = 16,
        contentInsets: EdgeInsets = .init(top: 16, leading: 16, bottom: 16, trailing: 16),
        spacing: CGFloat = 12,
        shadow: SpotlightShadow = .init()
    ) {
        self.background = background
        self.foreground = foreground
        self.buttonForeground = buttonForeground
        self.font = font
        self.cornerRadius = cornerRadius
        self.contentInsets = contentInsets
        self.spacing = spacing
        self.shadow = shadow
    }
}
