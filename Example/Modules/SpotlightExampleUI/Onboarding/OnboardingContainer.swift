import SwiftUI
import SpotlightKit

@MainActor
struct OnboardingContainer<Content: View>: View {
    @StateObject private var viewModel = OnboardingViewModel()
    @ViewBuilder let content: (OnboardingViewModel) -> Content

    var body: some View {
        content(viewModel)
            .spotlight(
                viewModel.onboarding,
                tip: { context in OnboardingTip(context: context) }
            )
    }
}
