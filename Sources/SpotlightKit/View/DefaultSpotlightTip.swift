import SwiftUI

/// A ready-to-use tip configured by the owner's style token.
/// For arbitrary content, supply your own view to `.spotlight(_:tip:)`.
public struct DefaultSpotlightTip: View {

    private let context: SpotlightTipContext
    private let style: SpotlightTipStyle

    public init(
        _ context: SpotlightTipContext,
        style: SpotlightTipStyle = .init()
    ) {
        self.context = context
        self.style = style
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: style.spacing) {
            if let message = context.step.message {
                Text(message)
                    .foregroundColor(style.foreground)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack {
                if context.isSkippable, !context.isLastStep {
                    Button(action: context.skip) {
                        Text(verbatim: "Skip")
                            .foregroundColor(style.buttonForeground.opacity(0.6))
                    }
                    .accessibilityIdentifier("spotlight.skip")
                }
                Spacer()
                Button(action: context.advance) {
                    Text(verbatim: context.isLastStep ? "Done" : "Next")
                        .font(style.primaryActionFont)
                        .foregroundColor(style.buttonForeground)
                }
                .accessibilityIdentifier("spotlight.next")
            }
        }
        .font(style.font)
        .padding(style.contentInsets)
        .background(style.background)
        .cornerRadius(style.cornerRadius)
        .shadow(color: style.shadow.color, radius: style.shadow.radius, x: style.shadow.x, y: style.shadow.y)
    }
}
