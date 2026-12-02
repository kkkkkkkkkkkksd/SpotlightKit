enum ExampleTab: Int, CaseIterable {
    case home, lesson, settings

    var title: String {
        switch self {
        case .home: L10n.home
        case .settings: L10n.settings
        case .lesson: L10n.lessons
        }
    }

    var symbol: String {
        switch self {
        case .home: "house"
        case .settings: "slider.horizontal.3"
        case .lesson: "play.circle"
        }
    }
}
