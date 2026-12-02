import SwiftUI

struct HomeView: View {
    let result: String
    let startTour: () -> Void

    var body: some View {
        ExampleScrollContent(result: result) {
            Label(L10n.homePrompt, systemImage: "books.vertical")
                .font(.headline)
                .examplePanel()
            Button(L10n.startTour, action: startTour)
                .buttonStyle(.borderedProminent)
        }
    }
}
