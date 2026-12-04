<p align="center">
  <img src="Documentation/Images/mark.svg" width="88" height="88" alt="SpotlightKit">
</p>

<h1 align="center">SpotlightKit</h1>
<p align="center"><a href="README.md">English</a> · <strong>Русский</strong></p>
<p align="center"><strong>Контекстные подсказки для SwiftUI и UIKit</strong><br>Покажите пользователю, где нажать и что сделать дальше. Приложение задаёт шаги и текст, а SpotlightKit подсвечивает элементы и размещает подсказки.</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-16%2B-111827" alt="iOS 16 и новее">
  <img src="https://img.shields.io/badge/Swift_tools-5.9%2B-F05138" alt="Swift tools 5.9 и новее">
  <img src="https://img.shields.io/badge/Swift_Package_Manager-supported-6366F1" alt="Поддерживается Swift Package Manager">
  <img src="https://img.shields.io/badge/dependencies-0-059669" alt="Без сторонних зависимостей">
</p>

<p align="center">
  <a href="#установка">Установка</a> ·
  <a href="#быстрый-старт">Быстрый старт</a> ·
  <a href="#настройка">Настройка</a> ·
  <a href="Documentation/Guide.md">Руководство (EN)</a> ·
  <a href="Documentation/Releasing.md">Релизы (EN)</a>
</p>

## Как это выглядит

<table>
  <tr>
    <td align="center"><img src="Documentation/Images/back-to-examples.png" width="270" alt="Шаг 1 · Кнопка «К примерам»"></td>
    <td align="center"><img src="Documentation/Images/settings-tab.png" width="270" alt="Шаг 4 · Вкладка «Настройки»"></td>
  </tr>
  <tr>
    <td align="center"><strong>Шаг 1 · Кнопка «К примерам»</strong></td>
    <td align="center"><strong>Шаг 4 · Вкладка «Настройки»</strong></td>
  </tr>
</table>

SwiftUI-пример на iPhone 17e с iOS 26.5. По кнопке «Готово» открываются Настройки. [Код сценария](Example/Modules/SpotlightExampleUI/Onboarding/AppOnboarding.swift)

## Что умеет SpotlightKit

- Обёртка `@Spotlight` создаёт контроллер. Модификатор `.spotlightTarget(...)` отмечает элементы, а `.spotlight(...)` подключает показ ко всему экрану.
- Приложение задаёт сценарий, условия и тексты. Стандартную подсказку можно заменить своей SwiftUI-вью.
- Контроллер различает завершение, пропуск, отмену и недоступную цель. После закрытия онбординга приложение может перейти на другой экран.
- Подсказка учитывает доступное место и Dynamic Type. Длинный текст прокручивается, а анимации учитывают системную настройку «Уменьшение движения».
- Цели можно обозначать значениями `enum`, объединять несколько элементов в одну область и привязывать несколько шагов к одной цели.
- Библиотека запоминает пройденные и пропущенные сценарии. Пространства имён позволяют разделить прогресс, а для разработки можно включить повторный показ.
- Мост к UIKit находит элемент в окне приложения, в том числе когда элемент находится в другом `UIHostingController`.

## Требования

| Параметр | Значение |
| --- | --- |
| ОС | iOS 16+ / iPadOS 16+ |
| Манифест пакета | Swift tools 5.9+ |
| Фреймворки | SwiftUI, Combine, UIKit |
| Сторонние зависимости | Нет |

Тесты проверялись в Xcode 26.6 на симуляторах iOS 16.1, 17.5 и 26.5. Для запуска нужен iOS Simulator. Команда `swift test` с macOS в качестве целевой платформы не подходит.

## Установка

Подключите SpotlightKit 0.0.1 через Xcode или Swift Package Manager.

### Через Xcode

1. Выберите **File → Add Package Dependencies…**.
2. Введите `https://github.com/kkkkkkkkkkkksd/SpotlightKit.git`.
3. Выберите **Exact Version** и укажите `0.0.1`.
4. Добавьте продукт **SpotlightKit** в каждый таргет, который его импортирует.

### Через Package.swift

```swift
// Inside your package declaration:
dependencies: [
    .package(
        url: "https://github.com/kkkkkkkkkkkksd/SpotlightKit.git",
        exact: "0.0.1"
    )
],
targets: [
    .target(
        name: "YourFeature",
        dependencies: [.product(name: "SpotlightKit", package: "SpotlightKit")]
    )
]
```

Для локальной копии используйте `.package(path: "../SpotlightKit")` или **Add Local…** в Xcode. Дополнительная генерация кода, адаптер приложения и плагины компилятора не требуются.

[Подключение пакетов в Xcode (EN)](https://developer.apple.com/documentation/xcode/adding-package-dependencies-to-your-app) · [Правила выбора версии в SwiftPM (EN)](https://docs.swift.org/swiftpm/documentation/packagemanagerdocs/addingdependencies/)

## Быстрый старт

В этом примере кнопка запускает сценарий из двух шагов. Сначала подсвечивается рабочее пространство, затем заметки.

```swift
import SwiftUI
import SpotlightKit

@MainActor
struct WorkspaceView: View {
    enum Target: String, SpotlightTarget { case workspace, notes }

    @Spotlight private var onboarding

    private var introduction: SpotlightSequence {
        SpotlightSequence(id: "workspace.introduction.v1") {
            SpotlightStep(target: Target.workspace, message: "Keep your ideas together.")
            SpotlightStep(target: Target.notes, message: "Capture a thought while it is fresh.")
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Button("Show me around") { onboarding.start(introduction) }

                Text("Your workspace")
                    .frame(maxWidth: .infinity, minHeight: 120)
                    .background(.indigo.opacity(0.1))
                    .spotlightTarget(Target.workspace)

                Text("Quick notes")
                    .frame(maxWidth: .infinity, minHeight: 120)
                    .background(.orange.opacity(0.1))
                    .spotlightTarget(Target.notes)
            }
            .padding()
        }
        .spotlight(onboarding)
    }
}
```

Экрану достаточно одного контроллера и одного `.spotlight(onboarding)` на общем родительском представлении. Метод `start` возвращает `false`, если сценарий уже пройден или пропущен, показ отключён, сценарий некорректен или контроллер занят. Чтобы повторять сценарий при разработке, используйте `.ephemeral`.

Шаги показываются в порядке объявления. Чтобы дважды подсветить элемент, укажите один и тот же `target` в обоих шагах. Явный `id` шага пригодится, когда приложению нужно стабильное имя, например для аналитики.

### Запуск после загрузки данных

Установите `.spotlight(onboarding)` на экран, которому принадлежит сценарий. С параметром `requiresVisibleScreen` библиотека проверяет видимость экрана по окончании задержки, а при нулевой задержке — сразу. Вызывайте метод показа после обновления данных и при появлении экрана с уже загруженными данными. При возвращении нужен новый вызов. В SwiftUI ставьте `.onAppear` после `.spotlight(onboarding)`, в UIKit вызывайте метод из `viewDidAppear`.

Параметр `SpotlightBehavior(startDelay: 0.5)` задаёт паузу в полсекунды перед первым шагом каждого сценария. По умолчанию в библиотеке задержка равна нулю. Вызов `start(sequence, delay: 0)` отключает паузу для одного запуска. Для отложенного старта `true` означает, что запрос принят. Экран может появиться за время паузы. Если к её окончанию экран ещё скрыт и включён `requiresVisibleScreen`, придёт `.cancelled`. На видимом экране после паузы библиотека подготавливает и измеряет цель. Вызов `cancel()` или уход с экрана во время паузы завершает попытку с причиной `.cancelled` без записи прогресса.

```swift
@Spotlight(behavior: .init(requiresVisibleScreen: true)) var onboarding

private func startOnboardingIfNeeded() {
    guard content?.showsQuickNotes == true else { return }
    onboarding.start(AppOnboarding.home)
}
```

В этом примере `content?.showsQuickNotes` — условие доступности функции в приложении. На самом элементе достаточно `.spotlightTarget(...)`. В обычном SwiftUI ScrollView библиотека определит границы элемента и прокрутит до него, даже если он ниже экрана. Для нестандартной прокрутки или ещё не созданной ячейки может понадобиться [подготовка цели](Documentation/Guide.md#custom-scrolling-and-hosting-boundaries).

Если у нескольких экранов общее оформление, соберите сценарии в [AppOnboarding](Example/Modules/SpotlightExampleUI/Onboarding/AppOnboarding.swift) и переиспользуйте одну View подсказки и один стиль. Если по требованиям переходить дальше можно только кнопками, задайте `advancesOnBackgroundTap: false` в общем пресете поведения.

### Как отметить элемент в SwiftUI

На самой вью достаточно `.spotlightTarget(id)`. Владелец вызывает `onboarding.start(...)`, а модификатор `.spotlight(onboarding)` на общем родителе получает границы отмеченной вью. Так устроены и карточки, и кнопка навигации в примере с вкладками.

Форма `.spotlightTarget(id, in: onboarding)` нужна для отдельного дерева SwiftUI в том же окне. Например, если UIKit-ячейка создаёт свой `UIHostingController`, у её содержимого и экрана показа нет общего SwiftUI-родителя. Передайте тот же контроллер, который показывает обзор, и ячейка зарегистрирует в нём свои границы напрямую.

### Как отметить элемент в UIKit

Показ можно подключить к `UIViewController`. В примере контроллер Главной устанавливает его в `viewDidLoad()` после `super.viewDidLoad()`.

```swift
spotlight(viewModel.onboarding, tip: { OnboardingTip(context: $0) })
```

Карточка внутри Главной находит контроллер автоматически. Кнопку «К примерам» размещает `UINavigationBar`, поэтому для неё укажите `in: viewModel.onboarding`.

```swift
content.addPanel((L10n.workspace, "square.grid.2x2"))
    .spotlightTarget(AppOnboarding.HomeTarget.workspace)

let button = UIButton(type: .system, primaryAction: action)
    .spotlightTarget(AppOnboarding.HomeTarget.returnToExamples, in: viewModel.onboarding, shape: .capsule)
navigationItem.rightBarButtonItem = UIBarButtonItem(customView: button)
```

Чтобы подсветить кнопку вкладки в нативном таббаре SwiftUI или UIKit, передайте её видимую локализованную подпись прямо в шаг. Подпись должна однозначно определять кнопку в окне.

```swift
SpotlightStep(
    target: SpotlightTabItem(id: "settingsTab", titled: ExampleTab.settings.title),
    message: "Здесь можно настроить анимацию."
)
```

Чтобы «Далее» открыло экран следующего шага, укажите у текущего шага `onAdvance: openNextScreen`. Обработчик выполнится только при переходе к следующему шагу.

В событии `.leaving` вызов `advance()` даёт `.advanced` на любом шаге, в том числе по кнопке «Готово». Явный `finish()` даёт `.finishRequested`. В обоих случаях успешное завершение всего обзора приходит в `onFinish` как `.completed`.

## Настройка

### Хранение прогресса

Объявите контроллер в своей View или ViewModel. В первом случае ниже прогресс сохраняется между запусками, во втором сценарий можно повторять, а в третьем у раздела помощи отдельное хранилище прогресса.

```swift
@Spotlight var onboarding                                      // Persistent progress
@Spotlight(store: .ephemeral) var previewOnboarding             // Replay freely
@Spotlight(store: .userDefaults(namespace: "help")) var helpOnboarding
```

Для сценария без экранных этапов по умолчанию действует режим `.wholeSequence`. В этом режиме библиотека сохраняет итог всего сценария по `SpotlightSequence.id` при завершении или пропуске. Показанные шаги и текущий индекс остаются в памяти. Если закрыть приложение посреди сценария, при следующем успешном вызове `start()` он начнётся с первого шага.

В пределах одного пространства имён хранятся завершённые и пропущенные сценарии, а также общий отказ от показа. Если пространство имён и ID сценария прежние, обновление приложения сохраняет прогресс. Для повторного показа изменённого сценария задайте новый ID, например `workspace.introduction.v2`.

### Когда сохраняется шаг

По умолчанию шаг берёт `spotlightID` своей цели. У перечисления `String, SpotlightTarget` это его `rawValue`. Для сохранения прогресса нужны стабильные уникальные ID шагов. Если две подсказки относятся к одной вью, их можно различить через `SpotlightStep(id:target:)`.

- `.onStepOpened` сохраняет шаг, когда подсказка появилась и готова к взаимодействию. После перезапуска показ продолжится со следующего шага.
- `.onStepAdvanced` сохраняет шаг по «Далее» или «Готово». После перезапуска открытая подсказка появится снова.

Для нескольких экранов сгруппируйте шаги в `SpotlightStage`. По умолчанию этапы используют `.onStepAdvanced`. Для сохранения при показе передайте `progress: .onStepOpened`.

```swift
enum NotesTarget: String, SpotlightTarget { case filter, firstNote }

let intro = SpotlightSequence(id: "workspace.intro") {
    SpotlightStage(id: "home") {
        SpotlightStep(target: SpotlightTabItem(id: "notesTab", titled: "Notes"))
    }
    SpotlightStage(id: "notes") {
        SpotlightStep(target: NotesTarget.filter)
        SpotlightStep(target: NotesTarget.firstNote)
    }
}

// Home
homeOnboarding.start(intro, stage: "home", onComplete: openNotes)

// Notes
notesOnboarding.start(intro, stage: "notes")
```

Каждый экран вызывает `start`, когда загрузил данные. Этап запускается, только если следующий шаг принадлежит этому экрану. «Пропустить» закрывает весь сценарий. Этап вызывает `onComplete` после подтверждения последнего шага экрана и закрытия подсказки. Для общего прогресса используйте `context.stepNumber` и `context.stepCount`.

### Форма выреза и анимация

```swift
Text("Quick notes")
    .spotlightTarget(
        Target.notes,
        shape: .roundedRectangle(cornerRadius: 24),
        highlightPadding: 6
    )
```

Общий стиль удобно объявить в приложении через расширение `SpotlightStyleToken`. У всех параметров есть значения по умолчанию.

```swift
extension SpotlightStyleToken {
    static var onboarding: Self {
        .init(
            backdrop: .init(color: .black, opacity: 0.65),
            transition: .fade,
            motion: .init(duration: 0.25, tipDuration: 0.15),
            tip: .init(buttonForeground: .indigo),
            tipSpacing: 16
        )
    }
}

@Spotlight(style: .onboarding, store: .ephemeral)
private var onboarding

// The presentation host reads the owner's style.
ContentView()
    .spotlight(onboarding)
```

Можно объявить и просто `@Spotlight`. Параметры `style`, `store` и `behavior` независимы. По умолчанию прогресс сохраняется в UserDefaults с пространством имён. Для повторного показа в превью подходит `.ephemeral`.

Для перехода между целями доступны три режима: `.move` перемещает вырез, `.fade` плавно скрывает и показывает его, а `.scale` сжимает и раскрывает. В `motion` задаются длительности анимаций подсказки, выреза и прокрутки, а также общая кривая. Время плавного появления всего оверлея определяет UIKit. Параметр `motion: .none` отключает анимации. Системная настройка «Уменьшение движения» учитывается автоматически.

Доступны формы `.circle`, `.capsule` и `.roundedRectangle(cornerRadius:)`. Форма и отступ берутся сначала из настроек шага, затем из настроек цели, затем из общего стиля. Отступ можно задать числом для всех сторон (`highlightPadding: 9`), по осям (`.init(horizontal: 8, vertical: 4)`) или для одной стороны (`.init(bottom: 10)`). У пропущенных сторон отступ нулевой. Для переменной типа `CGFloat` используйте `.init(value)`. Задайте `onboarding.style` до запуска: активный сценарий сохраняет свой стиль до закрытия.

### Своя подсказка

Для прогресса используйте `stepNumber` и `stepCount`. Обе кнопки, «Далее» и «Готово», вызывают `advance()`. На последнем шаге он завершает обзор.

```swift
.spotlight(onboarding, tip: { context in
    VStack(alignment: .leading, spacing: 16) {
        Text("\(context.stepNumber) из \(context.stepCount)")
            .font(.caption)
            .foregroundStyle(.secondary)

        if let message = context.step.message {
            Text(message)
        }

        HStack {
            if context.isSkippable {
                Button("Skip", action: context.skip)
            }
            Spacer()
            Button(context.isLastStep ? "Готово" : "Далее", action: context.advance)
                .buttonStyle(.borderedProminent)
        }
    }
    .padding(20)
    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24))
})
```

SpotlightKit измеряет подсказку и размещает её в доступной области. Длинное содержимое можно прокручивать. Через перегрузку с `overlay:tip:` можно добавить отдельные элементы управления, например кнопку пропуска вверху экрана. Зарезервируйте для них место с помощью `tipInsets`.

## Подробное руководство

В [руководстве по интеграции (EN)](Documentation/Guide.md) разобраны:

- хранение контроллера во ViewModel и передача зависимостей;
- условные шаги, повторная подсветка одной цели и объединение нескольких элементов;
- события сценария и навигация после закрытия;
- недоступные цели, собственная прокрутка и отдельные деревья SwiftUI;
- элементы UIKit, пространства имён и смена аккаунта;
- параметры поведения и оформления по умолчанию.

## Ограничения

- Вырез визуально выделяет элемент. Касание не проходит сквозь модальный оверлей к кнопке под ним.
- Один контроллер управляет показом на одном экране. Если приложение уже показывает другую модальную панель, выберите подходящий момент для старта.
- Обычная прокрутка SwiftUI поддерживается автоматически. Для нестандартной прокрутки или ещё не созданного элемента ленивого списка может понадобиться подготовка со стороны приложения.
- Если места мало с обеих сторон, длинная подсказка может перекрывать цель. Текст остаётся доступен через прокрутку в безопасной области экрана.
- Для подсветки отдельной вкладки укажите её уникальную видимую подпись через `SpotlightTabItem(id:titled:)`. Для кнопки навигации отметьте её представление через `spotlightTarget`.
- Прогресс хранится локально. Синхронизацией между устройствами и выбором аккаунта управляет приложение.
- Произвольные фигуры `Shape`, переход к следующему шагу по нажатию на подсвеченный элемент и автоматическая навигация между экранами пока не поддерживаются.

## Запуск примера и тестов

Интерфейс примера использует выбранный для приложения язык — русский или английский. Тексты экранов и шагов находятся в [каталоге примера](Example/App/Localizable.xcstrings). Стандартная карточка библиотеки показывает кнопки Skip, Next и Done на английском.

Установите Xcode и [XcodeGen](https://github.com/yonaskolb/XcodeGen), затем из корня пакета выполните:

```sh
xcodegen generate -s Example/project.yml
open Example/SpotlightExample.xcodeproj
```

У Главной один [сценарий из четырёх шагов](Example/Modules/SpotlightExampleUI/Onboarding/AppOnboarding.swift). Подключение и разметку элементов можно сравнить в двух реализациях. [SwiftUI · HomeView](Example/Modules/SpotlightExampleUI/SwiftUI/Screens/HomeView.swift) · [UIKit · HomeViewController](Example/Modules/SpotlightExampleUI/UIKit/Screens/HomeViewController.swift)

Выберите **SwiftUI** или **UIKit** и нажмите «Начать обзор» на Главной. Четыре шага подсвечивают кнопку «К примерам», рабочее пространство, быструю заметку внизу списка и вкладку «Настройки». SpotlightKit сам прокручивает список до заметки. «Готово» открывает Настройки, а «Пропустить» оставляет на Главной.

Команда `bash Example/test-navigation.sh` проверяет оба варианта на установленных симуляторах iPhone трёх групп версий iOS (16.x, 17–25 и 26+). Для запуска нужен симулятор из каждой группы. Снимки каждого шага сохраняются во вложениях XCTest. Команда `bash Example/test-navigation.sh --all` запускает полный тест-план на тех же трёх группах.

```sh
# Pure controller, ownership, persistence, and layout tests
xcodebuild test -scheme SpotlightKit \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro,OS=17.5'

# All three suites in the SpotlightExample test plan
xcodebuild test -project Example/SpotlightExample.xcodeproj \
  -scheme SpotlightExample \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro,OS=17.5'
```

В Xcode выберите `SpotlightExample` и нажмите ⌘U, чтобы запустить все три набора из `Example/Tests`. Юнит-тесты проверяют пакет напрямую, интеграционные тесты размещают представления в окне приложения, а UI-тесты нажимают кнопки в демонстрационном сценарии. Для запуска одного набора из командной строки добавьте, например, `-only-testing:SpotlightHostingTests`.

В параметре `-destination` укажите установленный симулятор. Тесты проверяют переходы, отмену, изоляцию прогресса, владение контроллером во View и ViewModel, работу с разными hosting-контроллерами, закрытие оверлея и кнопки Next и Skip. Снепшот-тесты сравнивают первый и последний шаги SwiftUI со своими эталонами для iPhone 14 Pro (iOS 16.1), iPhone 15 Pro (iOS 17.5) и iPhone 17e (iOS 26.5). [Запуск и обновление эталонов (EN)](AI/testing/TESTING.md#swiftui-snapshots)

## Версии и релизы

При подготовке изменений сверяйтесь с [правилами оформления коммитов (EN)](Documentation/COMMITS.md).

Версию пакета обозначает семантический Git-тег, например `0.0.1`. У сценария свой ID, например `workspace.introduction.v1`, поэтому обновление версии библиотеки само по себе не запускает онбординг повторно.

Структура репозитория, команды для тегов и порядок выпуска описаны в [руководстве по релизам (EN)](Documentation/Releasing.md). Изменения по версиям перечислены в [CHANGELOG (EN)](CHANGELOG.md).

## Лицензия

Лицензия на распространение пакета пока не выбрана. Сам README не предоставляет лицензию.
