import SwiftUI
import SpotlightKit

@MainActor
final class OnboardingViewModel: ObservableObject {
    @Spotlight(store: ExampleOnboardingStore.store, behavior: .init(requiresVisibleScreen: true)) var onboarding

    @Published private(set) var result = ""

    func start(
        style: OnboardingStyle,
        onCompleted: @escaping () -> Void
    ) {
        result = ""
        onboarding.style = style.token
        let sequence = AppOnboarding.home
        let analytics = AppAnalytics.shared
        let started = onboarding.start(
            sequence,
            delay: 0.5,
            onEvent: { event in
                switch event {
                case .opened(let step):
                    let description = analytics.describe(step, in: sequence)
                    analytics.log("Показана подсказка: \(description).")

                case .leaving(let step, let reason):
                    let description = analytics.describe(step, in: sequence)
                    switch reason {
                    case .advanced:
                        analytics.log("Подтверждён \(description).")
                    case .skipped:
                        analytics.log("Пользователь выбрал «Пропустить»: \(description).")
                    case .cancelled:
                        analytics.log("Показ прерван: \(description).")
                    case .targetUnavailable:
                        analytics.log("Не удалось подсветить элемент: \(description).")
                    case .finishRequested:
                        analytics.log("Приложение вызвало finish() на шаге: \(description).")
                    }
                }
            },
            onFinish: { [weak self] reason in
                switch reason {
                case .completed:
                    self?.result = L10n.completed
                    analytics.log("Пользователь завершил обзор Главной.")
                    onCompleted()
                case .skipped:
                    self?.result = L10n.skipped
                    analytics.log("Пользователь пропустил обзор Главной.")
                case .cancelled:
                    self?.result = L10n.interrupted
                    analytics.log("Обзор Главной отменён.")
                case .targetUnavailable:
                    self?.result = L10n.unavailable
                    analytics.log("Обзор Главной остановлен: элемент для подсветки недоступен.")
                }
            }
        )
        analytics.log(started ? "Обзор начат." : "Обзор не запустился.")
    }
}
