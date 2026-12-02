import UIKit
import SpotlightKit

final class LessonViewController: UIViewController {
    private let onboarding: SpotlightController
    let resultLabel = UILabel()

    init(onboarding: SpotlightController) {
        self.onboarding = onboarding
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func loadView() {
        let content = ExampleContentView()
        let filters = content.addPanel((L10n.grade, "graduationcap"), (L10n.subject, "book"))
        let heading = UILabel()
        heading.text = L10n.topics
        heading.font = .preferredFont(forTextStyle: .title2)
        content.stack.addArrangedSubview(heading)
        let topic = content.addPanel((L10n.numberTopic, "star"))
        let saved = content.addPanel((L10n.savedLessons, "bookmark"))
        content.stack.addArrangedSubview(resultLabel)
        view = content

        register(filters, for: .filters)
        register(topic, for: .topic)
        register(saved, for: .saved)
    }

    func setupReturnButton(action: UIAction) {
        let button = UIButton(type: .system, primaryAction: action)
        if #available(iOS 26, *) {
            button.configuration = .glass()
        } else {
            button.configuration = .plain()
        }
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: button)
        register(button, for: .returnToExamples, shape: .capsule)
    }

    private func register(_ view: UIView, for target: AppOnboarding.LessonTarget, shape: SpotlightHighlightShape? = nil) {
        onboarding.setExternalTarget(target, shape: shape) { [weak view] window in
            view.flatMap { SpotlightUIKit.frame(of: $0, in: window) }
        }
    }
}
