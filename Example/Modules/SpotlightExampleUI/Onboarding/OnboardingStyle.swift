import SwiftUI
import SpotlightKit

extension SpotlightCutoutTransition {
    var displayTitle: String {
        switch self {
        case .move: L10n.move
        case .fade: L10n.fade
        case .scale: L10n.scale
        }
    }
}

@MainActor
final class OnboardingStyle: ObservableObject {
    @Published var transition = SpotlightCutoutTransition.fade
    @Published var duration = 0.25
    @Published var backdrop = Color.black

    var token: SpotlightStyleToken {
        SpotlightStyleToken(
            backdrop: .init(color: backdrop),
            transition: transition,
            motion: .init(duration: duration),
            shape: .roundedRectangle(cornerRadius: 16),
            highlightPadding: 0,
            tipSpacing: 16
        )
    }
}
