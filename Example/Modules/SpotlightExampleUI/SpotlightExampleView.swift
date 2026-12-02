import SwiftUI
import SpotlightKit

@MainActor
public struct SpotlightExampleView: View {
    enum Target: Hashable { case workspace, notes }
    @Spotlight(style: .onboarding, store: .ephemeral) private var onboarding
    @State private var result = "Ready"
    @State private var transition: SpotlightCutoutTransition = .move
    @State private var duration = 0.25
    @State private var backdropColor = Color.black

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("A little guidance.\nA confident next step.")
                            .font(.largeTitle.bold())
                        Text("Explore a simple workspace with contextual tips.")
                            .foregroundStyle(.secondary)
                        Picker("Cutout transition", selection: $transition) {
                            Text("Move").tag(SpotlightCutoutTransition.move)
                            Text("Fade").tag(SpotlightCutoutTransition.fade)
                            Text("Shrink").tag(SpotlightCutoutTransition.scale)
                        }
                        .pickerStyle(.segmented)
                        .accessibilityIdentifier("example.transition")
                        Text(transitionDescription)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        HStack {
                            Text("Step animation duration")
                            Spacer()
                            Text(duration, format: .number.precision(.fractionLength(2)))
                                .monospacedDigit()
                            Text("s")
                        }
                        .font(.caption)
                        Slider(value: $duration, in: 0...0.75, step: 0.05) {
                            Text("Animation duration")
                        }
                        .accessibilityIdentifier("example.duration")
                        ColorPicker("Backdrop color", selection: $backdropColor, supportsOpacity: false)
                            .font(.caption)
                            .accessibilityIdentifier("example.backdrop")
                        Button("Start tour") { start() }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.large)
                            .accessibilityIdentifier("example.start")
                    }
                    featureCard("Your workspace", subtitle: "Keep your ideas together.", icon: "square.grid.2x2.fill", color: .indigo)
                        .spotlightTarget(Target.workspace, shape: .roundedRectangle(cornerRadius: 24))
                    Text("RECENT IDEAS")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    ForEach(0..<6) { index in
                        HStack(spacing: 16) {
                            Image(systemName: "doc.text")
                                .foregroundStyle(.indigo)
                                .frame(width: 42, height: 42)
                                .background(.indigo.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Idea \(index + 1)").font(.headline)
                                Text("Make room for something new.").font(.subheadline).foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                        .padding(.vertical, 12)
                    }
                    HStack {
                        Spacer()
                        VStack(spacing: 8) {
                            Image(systemName: "square.and.pencil").font(.title2)
                            Text("Quick note").font(.caption)
                        }
                        .frame(width: 100, height: 100)
                        .background(.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier("example.notes")
                        .spotlightTarget(Target.notes, shape: .roundedRectangle(cornerRadius: 16), inset: 0)
                    }
                    Text(result)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("example.result")
                }
                .padding(20)
            }
            .navigationTitle("SpotlightKit")
            .navigationBarTitleDisplayMode(.inline)
        }
        .tint(.indigo)
        .spotlight(onboarding)
    }
}

private extension SpotlightExampleView {
    var transitionDescription: String {
        switch transition {
        case .move: "The cutout stays visible and moves to the next target."
        case .fade: "The cutout fades out, then fades in at the next target."
        case .scale: "The cutout closes, then opens around the next target."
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
        onboarding.start(SpotlightSequence(id: "example") {
            SpotlightStep(target: Target.workspace, message: "All your ideas, in one place. Start with your workspace.")
            SpotlightStep(target: Target.notes, message: "Save a quick note here. SpotlightKit scrolls to the right place for you.")
        }, onFinish: { reason in result = String(describing: reason) })
    }
}

private extension SpotlightStyleToken {
    static var onboarding: Self {
        .init(callout: .init(buttonForeground: .indigo))
    }
}
