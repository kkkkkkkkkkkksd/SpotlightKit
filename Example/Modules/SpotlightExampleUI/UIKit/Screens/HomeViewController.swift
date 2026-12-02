import UIKit

final class HomeViewController: UIViewController {
    private let startTour: () -> Void
    let resultLabel = UILabel()

    init(startTour: @escaping () -> Void) {
        self.startTour = startTour
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func loadView() {
        let content = ExampleContentView()
        content.addPanel((L10n.homePrompt, "books.vertical"))

        var configuration = UIButton.Configuration.filled()
        configuration.title = L10n.startTour
        let action = UIAction { [startTour] _ in startTour() }
        content.stack.addArrangedSubview(UIButton(configuration: configuration, primaryAction: action))
        content.stack.addArrangedSubview(resultLabel)
        view = content
    }
}
