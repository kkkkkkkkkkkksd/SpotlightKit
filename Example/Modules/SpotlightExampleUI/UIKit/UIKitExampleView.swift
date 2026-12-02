import SwiftUI

struct UIKitExampleView: UIViewControllerRepresentable {
    @ObservedObject var viewModel: OnboardingViewModel
    let close: () -> Void

    func makeUIViewController(context: Context) -> ExampleTabBarController {
        ExampleTabBarController(viewModel: viewModel, close: close)
    }

    func updateUIViewController(_ controller: ExampleTabBarController, context: Context) {
        controller.display(tab: viewModel.tab, result: viewModel.result)
    }
}
