import SwiftUI

struct SwiftUIExampleView: View {
    @StateObject private var style = OnboardingStyle()
    @State private var selectedTab = ExampleTab.home
    let close: () -> Void

    var body: some View {
        TabView(selection: $selectedTab) {
            ForEach(ExampleTab.allCases, id: \.self) { tab in
                Group {
                    switch tab {
                    case .home:
                        HomeView(style: style, close: close) { selectedTab = .settings }
                    case .settings:
                        SettingsView(style: style, close: close)
                    }
                }
                .tabItem { Label(tab.title, systemImage: tab.symbol) }
                .tag(tab)
            }
        }
        .tint(exampleAccent)
    }
}
