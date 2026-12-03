import SwiftUI
import SpotlightKit

struct SettingsView: View {
    @ObservedObject var style: OnboardingStyle

    let close: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                Picker(L10n.transition, selection: $style.transition) {
                    ForEach(SpotlightCutoutTransition.allCases, id: \.self) { transition in
                        Text(transition.displayTitle).tag(transition)
                    }
                }
                .pickerStyle(.segmented)

                Slider(value: $style.duration, in: 0...0.75, step: 0.05) {
                    Text(L10n.duration)
                }
                Text(L10n.durationValue(style.duration))
                ColorPicker(L10n.backdrop, selection: $style.backdrop, supportsOpacity: false)
            }
            .scrollContentBackground(.hidden)
            .background(Color(exampleBackground))
            .navigationTitle(ExampleTab.settings.title)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L10n.backToExamples, action: close)
                }
            }
        }
        .exampleTabBarBackground()
    }
}
