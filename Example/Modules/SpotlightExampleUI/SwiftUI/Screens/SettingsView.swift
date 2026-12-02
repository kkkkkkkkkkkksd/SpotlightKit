import SwiftUI
import SpotlightKit

struct SettingsView: View {
    @ObservedObject var settings: TourSettings

    var body: some View {
        Form {
            Picker(L10n.transition, selection: $settings.transition) {
                ForEach(SpotlightCutoutTransition.allCases, id: \.self) { transition in
                    Text(transition.displayTitle).tag(transition)
                }
            }
            .pickerStyle(.segmented)

            Slider(value: $settings.duration, in: 0...0.75, step: 0.05) {
                Text(L10n.duration)
            }
            Text(L10n.durationValue(settings.duration))
            ColorPicker(L10n.backdrop, selection: $settings.backdrop, supportsOpacity: false)
        }
        .scrollContentBackground(.hidden)
        .background(Color(exampleBackground))
    }
}
