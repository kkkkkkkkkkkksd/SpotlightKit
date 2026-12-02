import SwiftUI

struct SwiftUIExampleView: View {
    @ObservedObject var session: TourSession
    let close: () -> Void

    var body: some View {
        TabView(selection: $session.tab) {
            ForEach(ExampleTab.allCases, id: \.self) { tab in
                TabNavigation(tab: tab, close: close) {
                    switch tab {
                    case .home:
                        HomeView(result: session.result, startTour: session.start)
                    case .lesson:
                        LessonView(result: session.result)
                    case .settings:
                        SettingsView(settings: session.settings)
                    }
                }
                .tabItem { Label(tab.title, systemImage: tab.symbol) }
                .tag(tab)
            }
        }
        .tint(exampleAccent)
    }
}
