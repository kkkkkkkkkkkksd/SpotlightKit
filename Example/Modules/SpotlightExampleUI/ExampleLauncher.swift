import SwiftUI

public struct ExampleLauncher: View {
    private enum Screen { case exampleList, swiftUI, uiKit }
    @State private var screen: Screen = .exampleList

    public init() {}

    public var body: some View {
        switch screen {
        case .exampleList:
            NavigationStack {
                List {
                    Button(L10n.swiftUI) { screen = .swiftUI }
                    Button(L10n.uiKit) { screen = .uiKit }
                    Button(L10n.resetProgress, action: ExampleOnboardingStore.resetProgress)
                }
                .navigationTitle(L10n.appTitle)
            }
        case .swiftUI:
            SwiftUIExampleView { screen = .exampleList }
        case .uiKit:
            UIKitExampleView { screen = .exampleList }
                .ignoresSafeArea()
        }
    }
}
