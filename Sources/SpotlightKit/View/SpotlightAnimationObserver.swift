import SwiftUI

/// iOS 16 has no SwiftUI animation completion. Animate a marker in the same transaction.
struct SpotlightAnimationObserver: AnimatableModifier {
    let phase: Double
    let completion: (Double) -> Void
    var animatableData: Double {
        didSet {
            guard animatableData == phase else { return }
            let finished = phase
            let notify = completion
            Task { @MainActor in notify(finished) }
        }
    }

    init(phase: Double, completion: @escaping (Double) -> Void) {
        self.phase = phase
        self.completion = completion
        animatableData = phase
    }

    func body(content: Content) -> some View { content }
}
