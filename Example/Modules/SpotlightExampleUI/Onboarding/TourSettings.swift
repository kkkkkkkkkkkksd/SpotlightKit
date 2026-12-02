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

@Observable @MainActor
final class TourSettings {
    var transition = SpotlightCutoutTransition.fade
    var duration = 0.25
    var backdrop = Color.black

    var style: SpotlightStyleToken {
        SpotlightStyleToken(
            backdrop: .init(color: backdrop),
            transition: transition,
            motion: .init(duration: duration),
            shape: .roundedRectangle(cornerRadius: 16),
            inset: 0,
            calloutSpacing: 16
        )
    }
}
