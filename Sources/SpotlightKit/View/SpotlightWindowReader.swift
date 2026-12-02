import SwiftUI

/// Discovers the window that actually owns this host, including multi-scene apps.
@MainActor
struct SpotlightWindowReader: UIViewRepresentable {
    let onChange: (UIWindow?) -> Void

    func makeUIView(context: Context) -> WindowProbe {
        let view = WindowProbe()
        view.onChange = onChange
        return view
    }

    func updateUIView(_ view: WindowProbe, context: Context) { view.onChange = onChange }

    final class WindowProbe: UIView {
        var onChange: ((UIWindow?) -> Void)?
        override func didMoveToWindow() {
            super.didMoveToWindow()
            // Bridge the UIKit attachment event outside the current SwiftUI update.
            Task { @MainActor [weak self] in
                guard let self else { return }
                onChange?(window)
            }
        }
    }
}
