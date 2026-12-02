import SwiftUI
import SpotlightKit

struct OnboardingTip: View {
    let context: SpotlightTipContext

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 10) {
                ProgressView(value: Double(context.stepNumber), total: Double(context.stepCount))
                    .progressViewStyle(.linear)
                    .tint(exampleAccent)
                    .accessibilityHidden(true)
                Text(L10n.stepProgress(context.stepNumber, context.stepCount))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            if let message = context.step.message {
                Text(message)
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 8) {
                if context.isSkippable {
                    action(L10n.skip, fill: Color(.systemGray5), color: .primary, perform: context.skip)
                }
                action(context.isLastStep ? L10n.done : L10n.next, fill: exampleAccent.opacity(0.20),
                       color: Color(red: 0.35, green: 0.22, blue: 0.81),
                       perform: context.advance)
            }
        }
        .padding(16)
        .background(.background, in: RoundedRectangle(cornerRadius: 22))
    }

    private func action(_ title: String, fill: Color, color: Color, perform: @escaping () -> Void) -> some View {
        Button(action: perform) {
            Text(title)
                .font(.subheadline)
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(color)
                .background(fill, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}
