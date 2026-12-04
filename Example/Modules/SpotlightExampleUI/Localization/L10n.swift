import Foundation

/// Localized copy shared by the example screens.
enum L10n {
    /// «Главная» / «Home»
    static let home = String(localized: "home")

    /// «Настройки» / «Settings»
    static let settings = String(localized: "settings")

    /// «К примерам» / «Back to examples»
    static let backToExamples = String(localized: "backToExamples")

    /// «SwiftUI»
    static let swiftUI = String(localized: "swiftUI")

    /// «UIKit»
    static let uiKit = String(localized: "uiKit")

    /// «SpotlightKit»
    static let appTitle = String(localized: "appTitle")

    /// «Сбросить прогресс подсказок» / «Reset onboarding progress»
    static let resetProgress = String(localized: "resetProgress")

    /// «Начать обзор» / «Start tour»
    static let startOnboarding = String(localized: "startOnboarding")

    /// «Переход» / «Cutout transition»
    static let transition = String(localized: "transition")

    /// «Движение» / «Move»
    static let move = String(localized: "move")

    /// «Затухание» / «Fade»
    static let fade = String(localized: "fade")

    /// «Масштаб» / «Shrink»
    static let scale = String(localized: "scale")

    /// «Длительность» / «Duration»
    static let duration = String(localized: "duration")

    /// «Цвет затемнения» / «Backdrop color»
    static let backdrop = String(localized: "backdrop")

    /// «Пропустить» / «Skip»
    static let skip = String(localized: "skip")

    /// «Готово» / «Done»
    static let done = String(localized: "done")

    /// «Далее» / «Next»
    static let next = String(localized: "next")

    /// «Обзор завершён» / «Tour completed»
    static let completed = String(localized: "completed")

    /// «Обзор пропущен» / «Tour skipped»
    static let skipped = String(localized: "skipped")

    /// «Обзор прерван» / «Tour interrupted»
    static let interrupted = String(localized: "interrupted")

    /// «Элемент недоступен» / «Target unavailable»
    static let unavailable = String(localized: "unavailable")

    /// «После обзора здесь можно вернуться к выбору примера.» / «After the tour, return here to choose another example.»
    static let returnHint = String(localized: "returnHint")

    /// «Все идеи в одном месте. Начните с рабочего пространства.» / «All your ideas, in one place. Start with your workspace.»
    static let workspaceHint = String(localized: "workspaceHint")

    /// «Здесь можно сохранить заметку. SpotlightKit сам прокрутит экран до неё.» / «Save a quick note here. SpotlightKit scrolls to the right place for you.»
    static let notesHint = String(localized: "notesHint")

    /// «Ваше рабочее пространство» / «Your workspace»
    static let workspace = String(localized: "workspace")

    /// «НЕДАВНИЕ ИДЕИ» / «RECENT IDEAS»
    static let recentIdeas = String(localized: "recentIdeas")

    /// «Быстрая заметка» / «Quick note»
    static let quickNote = String(localized: "quickNote")

    /// «Здесь можно изменить анимацию и цвет подсветки.» / «Change the animation and backdrop color here.»
    static let settingsHint = String(localized: "settingsHint")

    /// Например, «2 из 4» / «2 of 4»
    static func stepProgress(_ number: Int, _ total: Int) -> String {
        String.localizedStringWithFormat(String(localized: "stepProgress"), number, total)
    }

    /// Например, «Идея 3» / «Idea 3»
    static func ideaNumber(_ number: Int) -> String {
        String.localizedStringWithFormat(String(localized: "ideaNumber"), number)
    }

    /// Например, «Длительность: 0,25 с» / «Duration: 0.25 s»
    static func durationValue(_ duration: Double) -> String {
        String.localizedStringWithFormat(String(localized: "durationValue"), duration)
    }
}
