import SwiftUI
import SpotlightKit

struct HomeView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    let style: OnboardingStyle
    let close: () -> Void
    let openSettings: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Label(L10n.workspace, systemImage: "square.grid.2x2")
                        .font(.headline)
                        .examplePanel()
                        .spotlightTarget(AppOnboarding.HomeTarget.workspace)
                    Button(L10n.startOnboarding, action: start)
                        .buttonStyle(.borderedProminent)
                    Text(L10n.recentIdeas).font(.headline)
                    ForEach(1...20, id: \.self) { number in
                        Label(L10n.ideaNumber(number), systemImage: "lightbulb")
                            .examplePanel()
                    }
                    Label(L10n.quickNote, systemImage: "square.and.pencil")
                        .examplePanel()
                        .spotlightTarget(AppOnboarding.HomeTarget.quickNote)
                    if !viewModel.result.isEmpty {
                        Text(viewModel.result)
                    }
                }
                .padding(16)
            }
            .background(Color(exampleBackground))
            .navigationTitle(ExampleTab.home.title)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L10n.backToExamples, action: close)
                        .spotlightTarget(AppOnboarding.HomeTarget.returnToExamples, shape: .capsule, highlightPadding: 3)
                }
            }
        }
        .exampleTabBarBackground()
        .spotlight(viewModel.onboarding, tip: { OnboardingTip(context: $0) })
    }

    private func start() {
        viewModel.start(style: style, onCompleted: openSettings)
    }
}

private extension View {
    func examplePanel() -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(.background, in: RoundedRectangle(cornerRadius: 16))
    }
}
