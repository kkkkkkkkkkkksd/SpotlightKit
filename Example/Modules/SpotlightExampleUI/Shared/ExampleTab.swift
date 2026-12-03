enum ExampleTab: Int, CaseIterable {
    case home, settings

    var title: String {
        switch self {
        case .home: L10n.home
        case .settings: L10n.settings
        }
    }

    var symbol: String {
        switch self {
        case .home: "house"
        case .settings: "slider.horizontal.3"
        }
    }
}
