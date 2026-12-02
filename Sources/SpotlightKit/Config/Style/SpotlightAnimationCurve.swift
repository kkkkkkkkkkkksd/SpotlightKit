import SwiftUI

public enum SpotlightAnimationCurve: String, CaseIterable, Sendable {
    case easeInOut, easeIn, easeOut, linear

    func animation(duration: TimeInterval) -> Animation? {
        guard duration > 0 else { return nil }
        switch self {
        case .easeInOut: return .easeInOut(duration: duration)
        case .easeIn: return .easeIn(duration: duration)
        case .easeOut: return .easeOut(duration: duration)
        case .linear: return .linear(duration: duration)
        }
    }

    var uiCurve: UIView.AnimationCurve {
        switch self {
        case .easeInOut: .easeInOut
        case .easeIn: .easeIn
        case .easeOut: .easeOut
        case .linear: .linear
        }
    }
}
