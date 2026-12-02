import SwiftUI
import SpotlightKit

@MainActor
final class OnboardingViewModel: ObservableObject {
    @Spotlight(store: .ephemeral) var onboarding

    let style = OnboardingStyle()
    @Published var tab = ExampleTab.home
    @Published private(set) var result = ""

    func start() {
        result = ""
        onboarding.style = style.token

        let sequence = AppOnboarding.lessons(openLessons: { [weak self] in
            self?.tab = .lesson
        })
        let analytics = AppAnalytics.shared
        let started = onboarding.start(
            sequence,
            onEvent: { event in
                switch event {
                case .opened(let step):
                    let description = analytics.describe(step, in: sequence)
                    analytics.log("Показана подсказка: \(description).")

                case .leaving(let step, let reason):
                    let description = analytics.describe(step, in: sequence)
                    switch reason {
                    case .advanced:
                        analytics.log("Переход дальше. Пройден \(description).")
                    case .skipped:
                        analytics.log("Пользователь выбрал «Пропустить»: \(description).")
                    case .cancelled:
                        analytics.log("Показ прерван: \(description).")
                    case .targetUnavailable:
                        analytics.log("Не удалось подсветить элемент: \(description).")
                    case .completed:
                        analytics.log("Обзор завершён: \(description).")
                    }
                }
            },
            onFinish: { [weak self] reason in
                if reason == .completed {
                    analytics.log("Итог воронки: обзор пройден.")
                } else {
                    analytics.log("Итог воронки: обзор закончился без завершения.")
                }
                self?.result = reason.exampleResult
            }
        )
        analytics.log(started ? "Обзор начат." : "Обзор не запустился.")
    }
}

extension SpotlightExitReason {
    var exampleResult: String {
        switch self {
        case .completed: L10n.completed
        case .skipped: L10n.skipped
        case .targetUnavailable: L10n.unavailable
        case .cancelled, .advanced: L10n.interrupted
        }
    }
}
