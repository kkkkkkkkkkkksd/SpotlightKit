import UIKit

final class ExampleTabBarController: UITabBarController {
    private let style = OnboardingStyle()
    private let close: () -> Void
    init(close: @escaping () -> Void) {
        self.close = close
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupAppearance()
        setupTabs()
    }

    private func setupTabs() {
        let home = HomeViewController(style: style) { [weak self] in
            self?.selectedIndex = ExampleTab.settings.rawValue
        }
        let returnAction = UIAction(title: L10n.backToExamples) { [close] _ in close() }
        home.setupReturnButton(action: returnAction)

        let settings = SettingsViewController(style: style)
        settings.navigationItem.rightBarButtonItem = UIBarButtonItem(primaryAction: returnAction)

        viewControllers = [
            navigationController(for: .home, root: home),
            navigationController(for: .settings, root: settings)
        ]
    }

    private func navigationController(for tab: ExampleTab, root: UIViewController) -> UINavigationController {
        root.title = tab.title
        let navigation = UINavigationController(rootViewController: root)
        navigation.navigationBar.prefersLargeTitles = true
        navigation.tabBarItem = UITabBarItem(title: tab.title, image: UIImage(systemName: tab.symbol), tag: tab.rawValue)
        return navigation
    }

    private func setupAppearance() {
        view.tintColor = UIColor(exampleAccent)
        if #unavailable(iOS 26) {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = .systemBackground
            tabBar.standardAppearance = appearance
            tabBar.scrollEdgeAppearance = appearance
        }
    }
}
