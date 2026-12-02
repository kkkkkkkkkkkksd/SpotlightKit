import SwiftUI

public struct ExampleLauncher: View {
    private enum Flow { case swiftUI, uiKit, playground }
    @State private var flow: Flow?

    public init() {}

    public var body: some View {
        switch flow {
        case .swiftUI:
            TourScreen { session in
                SwiftUIExampleView(session: session) { flow = nil }
            }
        case .uiKit:
            TourScreen { session in
                UIKitExampleView(session: session) { flow = nil }
                    .ignoresSafeArea()
            }
        case .playground:
            VStack(spacing: 0) {
                Button(L10n.backToExamples) { flow = nil }
                SpotlightExampleView()
            }
        case nil:
            NavigationStack {
                List {
                    Section(L10n.lessonTour) {
                        Button(L10n.swiftUI) { flow = .swiftUI }
                        Button(L10n.uiKit) { flow = .uiKit }
                    }
                    Section {
                        Button(L10n.playground) { flow = .playground }
                            .accessibilityIdentifier("example.playground")
                    }
                }
                .navigationTitle(L10n.appTitle)
            }
        }
    }
}
