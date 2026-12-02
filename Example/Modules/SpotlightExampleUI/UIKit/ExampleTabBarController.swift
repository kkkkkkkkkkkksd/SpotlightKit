import UIKit

final class ExampleTabBarController: UITabBarController, UITabBarControllerDelegate {
    private let viewModel: OnboardingViewModel
    private let close: () -> Void
    private let home: HomeViewController
    private let lessons: LessonViewController

    init(viewModel: OnboardingViewModel, close: @escaping () -> Void) {
        self.viewModel = viewModel
        self.close = close
        home = HomeViewController(startTour: viewModel.start)
        lessons = LessonViewController(onboarding: viewModel.onboarding)
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupAppearance()
        setupTabs()
        delegate = self
    }

    func display(tab: ExampleTab, result: String) {
        loadViewIfNeeded()
        if selectedIndex != tab.rawValue { selectedIndex = tab.rawValue }
        for label in [home.resultLabel, lessons.resultLabel] {
            label.text = result
            label.isHidden = result.isEmpty
        }
    }

    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        guard let tab = ExampleTab(rawValue: selectedIndex) else { return }
        viewModel.tab = tab
    }

    private func setupTabs() {
        let settings = SettingsViewController(style: viewModel.style)
        let returnAction = UIAction(title: L10n.backToExamples) { [close] _ in close() }
        home.navigationItem.rightBarButtonItem = UIBarButtonItem(primaryAction: returnAction)
        lessons.setupReturnButton(action: returnAction)
        settings.navigationItem.rightBarButtonItem = UIBarButtonItem(primaryAction: returnAction)

        viewControllers = ExampleTab.allCases.map { tab in
            let root: UIViewController
            switch tab {
            case .home: root = home
            case .lesson: root = lessons
            case .settings: root = settings
            }
            return navigationController(for: tab, root: root)
        }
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
