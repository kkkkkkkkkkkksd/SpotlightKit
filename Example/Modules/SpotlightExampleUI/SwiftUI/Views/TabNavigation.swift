import SwiftUI
import SpotlightKit

struct TabNavigation<Content: View>: View {
    let tab: ExampleTab
    let close: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        NavigationStack {
            content()
                .navigationTitle(tab.title)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        let button = Button(L10n.backToExamples, action: close)
                        if tab == .lesson {
                            button.spotlightTarget(AppOnboarding.LessonTarget.returnToExamples, shape: .capsule, highlightPadding: 3)
                        } else {
                            button
                        }
                    }
                }
        }
        .exampleTabBarBackground()
    }
}

private extension View {
    @ViewBuilder
    func exampleTabBarBackground() -> some View {
        if #available(iOS 26, *) {
            self
        } else {
            toolbarBackground(Color(uiColor: .systemBackground), for: .tabBar)
                .toolbarBackground(.visible, for: .tabBar)
        }
    }
}
