import Foundation

/// Localized copy shared by the example screens.
enum L10n {
    /// «Главная» / «Home»
    static let home = String(localized: "home")

    /// «Уроки» / «Lessons»
    static let lessons = String(localized: "lessons")

    /// «Настройки» / «Settings»
    static let settings = String(localized: "settings")

    /// «К примерам» / «Back to examples»
    static let backToExamples = String(localized: "backToExamples")

    /// «Обзор уроков» / «Lesson tour»
    static let lessonTour = String(localized: "lessonTour")

    /// «Песочница анимаций» / «Animation playground»
    static let playground = String(localized: "playground")

    /// «SwiftUI»
    static let swiftUI = String(localized: "swiftUI")

    /// «UIKit»
    static let uiKit = String(localized: "uiKit")

    /// «SpotlightKit»
    static let appTitle = String(localized: "appTitle")

    /// «Начать обзор» / «Start tour»
    static let startTour = String(localized: "startTour")

    /// «Что изучим сегодня?» / «What will we learn today?»
    static let homePrompt = String(localized: "homePrompt")

    /// «Класс» / «Grade»
    static let grade = String(localized: "grade")

    /// «Предмет» / «Subject»
    static let subject = String(localized: "subject")

    /// «Темы» / «Topics»
    static let topics = String(localized: "topics")

    /// «Подготовка к изучению чисел» / «Getting ready to learn numbers»
    static let numberTopic = String(localized: "numberTopic")

    /// «Сохранённые уроки» / «Saved lessons»
    static let savedLessons = String(localized: "savedLessons")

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

    /// «Готово к запуску» / «Ready»
    static let ready = String(localized: "ready")

    /// «Здесь собраны короткие видеоуроки с заданиями для практики.» / «Find short video lessons and practice exercises here.»
    static let lessonTabHint = String(localized: "lessonTabHint")

    /// «Темы можно отфильтровать по классу и предмету.» / «Filter topics by grade and subject.»
    static let filtersHint = String(localized: "filtersHint")

    /// «Откройте тему, чтобы увидеть список уроков.» / «Open a topic to see its lessons.»
    static let topicHint = String(localized: "topicHint")

    /// «Сохраняйте уроки, к которым хотите вернуться.» / «Save lessons you want to revisit.»
    static let savedHint = String(localized: "savedHint")

    /// «После обзора здесь можно вернуться к выбору примера.» / «After the tour, return here to choose another example.»
    static let returnHint = String(localized: "returnHint")

    /// «Все идеи в одном месте. Начните с рабочего пространства.» / «All your ideas, in one place. Start with your workspace.»
    static let workspaceHint = String(localized: "workspaceHint")

    /// «Здесь можно сохранить заметку. SpotlightKit сам прокрутит экран до неё.» / «Save a quick note here. SpotlightKit scrolls to the right place for you.»
    static let notesHint = String(localized: "notesHint")

    /// «Небольшая подсказка. Уверенный шаг вперёд.» / «A little guidance. A confident next step.»
    static let playgroundTitle = String(localized: "playgroundTitle")

    /// «Изучите рабочее пространство с помощью подсказок.» / «Explore a simple workspace with contextual tips.»
    static let playgroundIntro = String(localized: "playgroundIntro")

    /// «Длительность анимации шага» / «Step animation duration»
    static let stepDuration = String(localized: "stepDuration")

    /// «с» / «s»
    static let secondsUnit = String(localized: "secondsUnit")

    /// «Длительность анимации» / «Animation duration»
    static let animationDuration = String(localized: "animationDuration")

    /// «Ваше рабочее пространство» / «Your workspace»
    static let workspace = String(localized: "workspace")

    /// «Соберите идеи в одном месте.» / «Keep your ideas together.»
    static let workspaceSubtitle = String(localized: "workspaceSubtitle")

    /// «НЕДАВНИЕ ИДЕИ» / «RECENT IDEAS»
    static let recentIdeas = String(localized: "recentIdeas")

    /// «Найдите место для новой идеи.» / «Make room for something new.»
    static let ideaSubtitle = String(localized: "ideaSubtitle")

    /// «Быстрая заметка» / «Quick note»
    static let quickNote = String(localized: "quickNote")

    /// «Вырез остаётся видимым и перемещается к следующему элементу.» / «The cutout stays visible and moves to the next target.»
    static let moveHint = String(localized: "moveHint")

    /// «Вырез плавно исчезает и появляется у следующего элемента.» / «The cutout fades out, then fades in at the next target.»
    static let fadeHint = String(localized: "fadeHint")

    /// «Вырез сжимается и раскрывается вокруг следующего элемента.» / «The cutout closes, then opens around the next target.»
    static let scaleHint = String(localized: "scaleHint")

    /// Например, «2 из 5» / «2 of 5»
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
