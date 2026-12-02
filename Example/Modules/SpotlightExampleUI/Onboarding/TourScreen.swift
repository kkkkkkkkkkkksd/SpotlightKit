import SwiftUI
import SpotlightKit

@MainActor
struct TourScreen<Content: View>: View {
    @StateObject private var session = TourSession()
    @ViewBuilder let content: (TourSession) -> Content

    var body: some View {
        content(session)
            .spotlight(
                session.tour,
                callout: { context in TourCallout(context: context) }
            )
    }
}
