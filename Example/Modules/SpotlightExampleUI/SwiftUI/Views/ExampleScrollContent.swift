import SwiftUI

struct ExampleScrollContent<Content: View>: View {
    let result: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                content()
                if !result.isEmpty { Text(result) }
            }
            .padding(16)
        }
        .background(Color(exampleBackground))
    }
}

extension View {
    func examplePanel() -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(.background, in: RoundedRectangle(cornerRadius: 16))
    }
}
