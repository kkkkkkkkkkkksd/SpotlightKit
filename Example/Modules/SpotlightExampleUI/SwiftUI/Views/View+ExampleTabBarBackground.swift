import SwiftUI

extension View {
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
