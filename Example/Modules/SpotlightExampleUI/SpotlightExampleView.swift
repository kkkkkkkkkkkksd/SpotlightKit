import SwiftUI
import SpotlightKit

@MainActor
public struct SpotlightExampleView: View {
    @Spotlight(style: .onboarding, store: .ephemeral) private var onboarding
    @State private var result = L10n.ready
    @State private var transition: SpotlightCutoutTransition = .move
    @State private var duration = 0.25
    @State private var backdropColor = Color.black

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(L10n.playgroundTitle)
                            .font(.largeTitle.bold())
                        Text(L10n.playgroundIntro)
                            .foregroundStyle(.secondary)
                        Picker(L10n.transition, selection: $transition) {
                            Text(L10n.move).tag(SpotlightCutoutTransition.move)
                            Text(L10n.fade).tag(SpotlightCutoutTransition.fade)
                            Text(L10n.scale).tag(SpotlightCutoutTransition.scale)
                        }
                        .pickerStyle(.segmented)
                        .accessibilityIdentifier("example.transition")
                        Text(transitionDescription)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        HStack {
                            Text(L10n.stepDuration)
                            Spacer()
                            Text(duration, format: .number.precision(.fractionLength(2)))
                                .monospacedDigit()
                            Text(L10n.secondsUnit)
                        }
                        .font(.caption)
                        Slider(value: $duration, in: 0...0.75, step: 0.05) {
                            Text(L10n.animationDuration)
                        }
                        .accessibilityIdentifier("example.duration")
                        ColorPicker(L10n.backdrop, selection: $backdropColor, supportsOpacity: false)
                            .font(.caption)
                            .accessibilityIdentifier("example.backdrop")
                        Button(L10n.startTour) { start() }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.large)
                            .accessibilityIdentifier("example.start")
                    }
                    featureCard(L10n.workspace, subtitle: L10n.workspaceSubtitle, icon: "square.grid.2x2.fill", color: .indigo)
                        .spotlightTarget(AppOnboarding.WorkspaceTarget.workspace, shape: .roundedRectangle(cornerRadius: 24))
                    Text(L10n.recentIdeas)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    ForEach(0..<6) { index in
                        HStack(spacing: 16) {
                            Image(systemName: "doc.text")
                                .foregroundStyle(.indigo)
                                .frame(width: 42, height: 42)
                                .background(.indigo.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                            VStack(alignment: .leading, spacing: 4) {
                                Text(L10n.ideaNumber(index + 1)).font(.headline)
                                Text(L10n.ideaSubtitle).font(.subheadline).foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                        .padding(.vertical, 12)
                    }
                    HStack {
                        Spacer()
                        VStack(spacing: 8) {
                            Image(systemName: "square.and.pencil").font(.title2)
                            Text(L10n.quickNote).font(.caption)
                        }
                        .frame(width: 100, height: 100)
                        .background(.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier("example.notes")
                        .spotlightTarget(AppOnboarding.WorkspaceTarget.notes, shape: .roundedRectangle(cornerRadius: 16), highlightPadding: 0)
                    }
                    Text(result)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("example.result")
                }
                .padding(20)
            }
            .navigationTitle(L10n.appTitle)
            .navigationBarTitleDisplayMode(.inline)
        }
        .tint(.indigo)
        .spotlight(onboarding)
    }
}

private extension SpotlightExampleView {
    var transitionDescription: String {
        switch transition {
        case .move: L10n.moveHint
        case .fade: L10n.fadeHint
        case .scale: L10n.scaleHint
        }
    }

    func featureCard(_ title: String, subtitle: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon).font(.title2)
            Text(title).font(.title2.bold())
            Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background(color.opacity(0.1), in: RoundedRectangle(cornerRadius: 24))
    }

    func start() {
        onboarding.style.transition = transition
        onboarding.style.motion = .init(duration: duration)
        onboarding.style.backdrop.color = backdropColor
        onboarding.start(AppOnboarding.workspace, onFinish: { reason in
            result = reason.exampleResult
        })
    }
}

private extension SpotlightStyleToken {
    static var onboarding: Self {
        .init(tip: .init(buttonForeground: .indigo))
    }
}
