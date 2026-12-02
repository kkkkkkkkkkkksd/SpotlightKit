import SwiftUI

struct SwiftUIExampleView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    let close: () -> Void

    var body: some View {
        TabView(selection: $viewModel.tab) {
            ForEach(ExampleTab.allCases, id: \.self) { tab in
                TabNavigation(tab: tab, close: close) {
                    switch tab {
                    case .home:
                        HomeView(result: viewModel.result, startTour: viewModel.start)
                    case .lesson:
                        LessonView(result: viewModel.result)
                    case .settings:
                        SettingsView(style: viewModel.style)
                    }
                }
                .tabItem { Label(tab.title, systemImage: tab.symbol) }
                .tag(tab)
            }
        }
        .tint(exampleAccent)
    }
}
