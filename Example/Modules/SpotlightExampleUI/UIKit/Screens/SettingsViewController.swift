import SwiftUI
import SpotlightKit

final class SettingsViewController: UIViewController {
    private let settings: TourSettings

    init(settings: TourSettings) {
        self.settings = settings
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func loadView() {
        let content = ExampleContentView()
        content.stack.addArrangedSubview(makeTransitionPicker())
        addDurationControls(to: content.stack)
        content.stack.addArrangedSubview(makeBackdropPicker())
        view = content
    }

    private func makeTransitionPicker() -> UISegmentedControl {
        let modes = SpotlightCutoutTransition.allCases
        let picker = UISegmentedControl(items: modes.map(\.displayTitle))
        picker.selectedSegmentIndex = modes.firstIndex(of: settings.transition) ?? 0
        picker.addAction(UIAction { [settings, weak picker] _ in
            guard let index = picker?.selectedSegmentIndex, modes.indices.contains(index) else { return }
            settings.transition = modes[index]
        }, for: .valueChanged)
        return picker
    }

    private func addDurationControls(to stack: UIStackView) {
        let slider = UISlider()
        slider.maximumValue = 0.75
        slider.value = Float(settings.duration)
        slider.accessibilityLabel = L10n.duration
        let label = UILabel()
        label.text = L10n.durationValue(settings.duration)
        slider.addAction(UIAction { [settings, weak slider] _ in
            guard let slider else { return }
            settings.duration = Double(slider.value)
            label.text = L10n.durationValue(settings.duration)
        }, for: .valueChanged)
        stack.addArrangedSubview(label)
        stack.addArrangedSubview(slider)
    }

    private func makeBackdropPicker() -> UIView {
        let color = UIColorWell()
        color.title = L10n.backdrop
        color.supportsAlpha = false
        color.selectedColor = UIColor(settings.backdrop)
        color.addAction(UIAction { [settings, weak color] _ in
            guard let selected = color?.selectedColor else { return }
            settings.backdrop = Color(selected)
        }, for: .valueChanged)
        let label = UILabel()
        label.text = color.title
        return UIStackView(arrangedSubviews: [label, color])
    }
}
