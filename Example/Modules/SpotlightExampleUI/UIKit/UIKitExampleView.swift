import SwiftUI

/// Embeds the standalone UIKit example in the SwiftUI launcher.
struct UIKitExampleView: UIViewControllerRepresentable {
    let close: () -> Void

    func makeUIViewController(context: Context) -> ExampleTabBarController {
        ExampleTabBarController(close: close)
    }

    func updateUIViewController(_ controller: ExampleTabBarController, context: Context) {}
}
