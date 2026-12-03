import Combine
import SpotlightKit
import UIKit

final class HomeViewController: UIViewController {
    private let viewModel = OnboardingViewModel()
    private let style: OnboardingStyle
    private let openSettings: () -> Void
    private var resultSubscription: AnyCancellable?
    private let resultLabel = UILabel()

    init(style: OnboardingStyle, openSettings: @escaping () -> Void) {
        self.style = style
        self.openSettings = openSettings
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        spotlight(viewModel.onboarding, tip: { OnboardingTip(context: $0) })
        setupBindings()
    }

    private func setupBindings() {
        resultSubscription = viewModel.$result.sink { [weak self] result in
            self?.resultLabel.text = result
            self?.resultLabel.isHidden = result.isEmpty
        }
    }

    private func start() {
        viewModel.start(style: style, onCompleted: openSettings)
    }

    override func loadView() {
        let content = ExampleContentView()
        content.addPanel((L10n.workspace, "square.grid.2x2"))
            .spotlightTarget(AppOnboarding.HomeTarget.workspace)

        var configuration = UIButton.Configuration.filled()
        configuration.title = L10n.startOnboarding
        let action = UIAction { [weak self] _ in self?.start() }
        content.stack.addArrangedSubview(UIButton(configuration: configuration, primaryAction: action))
        let heading = UILabel()
        heading.font = .preferredFont(forTextStyle: .headline)
        heading.text = L10n.recentIdeas
        content.stack.addArrangedSubview(heading)
        for number in 1...20 {
            content.addPanel((L10n.ideaNumber(number), "lightbulb"))
        }
        content.addPanel((L10n.quickNote, "square.and.pencil"))
            .spotlightTarget(AppOnboarding.HomeTarget.quickNote)
        content.stack.addArrangedSubview(resultLabel)
        view = content
    }

    func setupReturnButton(action: UIAction) {
        let button = UIButton(type: .system, primaryAction: action)
            .spotlightTarget(AppOnboarding.HomeTarget.returnToExamples, in: viewModel.onboarding, shape: .capsule)
        if #available(iOS 26, *) {
            button.configuration = .glass()
        } else {
            button.configuration = .plain()
        }
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: button)
    }
}
