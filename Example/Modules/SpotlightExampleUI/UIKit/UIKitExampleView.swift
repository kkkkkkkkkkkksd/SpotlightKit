import SwiftUI

struct UIKitExampleView: UIViewControllerRepresentable {
    @ObservedObject var session: TourSession
    let close: () -> Void

    func makeUIViewController(context: Context) -> ExampleTabBarController {
        ExampleTabBarController(session: session, close: close)
    }

    func updateUIViewController(_ controller: ExampleTabBarController, context: Context) {
        controller.display(tab: session.tab, result: session.result)
    }
}
