# SpotlightKit project bindings

Survey of the working tree on 2026-12-02. Counts below describe first-party code and do not rank conventions by Git history.

## DOC_MAP

| Role | Owner |
| --- | --- |
| bindings | [Bindings](PROJECT.md) |
| project-notes | [Editable conventions](CUSTOM-RULES.md) |
| code-style | [Swift style](CODE_STYLE.md) |
| architecture | [Targets](architecture/ARCHITECTURE.md) |
| data-layer | [State and storage](architecture/DATA_LAYER.md) |
| imports | [Module ownership](architecture/IMPORTS.md) |
| screen-module | [Example screen](layout/SCREEN_MODULE.md) |
| navigation | [Presentation](layout/NAVIGATION.md) |
| components | [Components](layout/COMPONENTS.md) |
| design-system | [Appearance](layout/DESIGN_SYSTEM.md) |
| testing | [Test policy and fixtures](testing/TESTING.md) |
| build | [Generation and build](tooling/BUILD.md) |

## CONVENTION_CENSUS and bindings

| Keys | Value and evidence |
| --- | --- |
| DOCS_ROOT | AI |
| PLATFORM, APP_TARGETS, SCREEN_TARGET, FRAMEWORK_TARGETS, SHARED_UI_TARGET | iOS 16+. Swift tools 5.9, example SWIFT_VERSION 5.0. SpotlightExample → SpotlightExampleUI → SpotlightKit. See Package.swift and Example/project.yml. |
| SCREEN_ROOT, SCREEN_SHAPES, SCREEN_FILE_SET, SCREEN_BASE, SCREEN_STATE_SURFACE | Example/Modules/SpotlightExampleUI. ExampleLauncher selects native SwiftUI and UIKit lesson demos with a shared tour owner, or the scrolling playground. |
| SCREEN_FACTORY, NAV_WIRING, NAV_LAYER, NAV_MARKERS, TOP_BAR | WindowGroup constructs ExampleLauncher. See navigation for the native tab and navigation containers. |
| INPUT_ENTRY, OUTPUT_CHANNEL, CONTROLLER_CHANNEL | One button starts the demo onboarding. The controller accepts start, advance, finish, skip and cancel. Optional onEvent and onFinish callbacks deliver results. The screen displays its finish result through @State. |
| MODAL_OWNER, SUBVIEW_LEVELS, COMPONENT_SOURCES | SpotlightPresentation owns the cover. Look in the screen, then Sources/SpotlightKit/View, then platform controls. See components. |
| TOKENS_DIR, STYLE_TOKEN_TYPE, CONFIG_SUFFIX, THEME_ENTRY | Sources/SpotlightKit/Config. SpotlightStyleToken configures appearance. The example uses its own .onboarding preset. |
| COLOR_ENTRY, FONT_ENTRY, RAW_COLOR_CTORS, MODIFIER_VOCABULARY | SwiftUI Color and Font, system background via UIColor. No project color constructor. View.spotlight and spotlightTarget supply tour integration; system styling modifiers supply text and foreground styles. |
| STRINGS_SRC, STRING_KEY_STYLE, STRING_LITERAL_EXCEPTIONS, LOCALES, ASSETS_SRC | English and Russian. Example/App/Localizable.xcstrings contains example UI copy. Default library controls use English literals. Apps supply their step messages. Example console diagnostics are in Russian. |
| CODE_SHAPE_CONVENTIONS, CONSTANTS, SAME_FILE_TYPES, TYPE_NAME_PATTERNS | See code-style and project-notes. Spotlight prefix on shared types. Scoped private view helpers and type-level presets occur in the UI and configuration files. |
| DATA_LAYER, STORAGE, SHARED_LIB_SOURCES | Core/SpotlightStore.swift under Sources/SpotlightKit. UserDefaults or closure injection. All shared runtime sources under Sources/SpotlightKit. |
| MAIN_ACTOR_ADOPTION, MAIN_HOP | Partial, concentrated on controller, store callbacks and UI. In package sources, six explicit Task main-actor hops and zero DispatchQueue.main references at survey. |
| TEST_PRESENCE, TEST_TARGETS, TEST_STACK | XCTest unit, hosting and UI bundles. Two UI cases use SnapshotTesting. See testing. |
| TEST_COMMANDS, TEST_SUPPORT, TEST_ISOLATION, TEST_ASYNC, UI_TEST_SETUP, UI_TEST_SELECTORS | See testing and README runner commands. Local ephemeral stores or isolated defaults suites, UIWindow fixtures, main-actor callbacks and bounded waits. Example and UI tests share example.* and spotlight.* identifiers. |
| SNAPSHOT_ENVIRONMENT, SNAPSHOT_BASELINES, PERFORMANCE_ENVIRONMENT, PERFORMANCE_BASELINES | See the SwiftUI snapshot matrix and recording instructions in [testing](testing/TESTING.md#swiftui-snapshots). No measured performance suite. |
| DEP_MANAGER, PROJECT_GENERATOR, REGEN_CMDS, GENERATED_DIRS | SwiftPM and XcodeGen. See build for the regeneration command and generated paths. |
| REVIEW_RULES, PROJECT_SKILLS, LEGACY_DIRS, TOOL_MANAGER, LINT_CMD, LINT_CONFIGS, FILE_LINE_LIMIT, EXTRA_CI_GATES | n/a — no separate repository review rules, local skills, declared legacy area, version manager, lint config, enforced size threshold or CI workflow found. External required jobs are an open question. |
| DI_REGISTRY, DI_ACCESSOR, ABSTRACTION_SUFFIX, SUBSCRIPTION_STORE, SESSION, CACHE_LAYER, LOGGER, ANALYTICS, PAGINATION, RETRY | n/a — dependencies enter through initializers and closures; no such application services in the package. |
| PAGE_STATE, CONTENT_STATE_SHAPE, ERROR_ENTRY, INLINE_ERROR_ENTRY, ERROR_PRESETS | n/a — the example has no remote loading/error page model. The walkthrough reports a missing target through its own lifecycle. |
| BAN_COUNT | No local lint suppressions or project-specific ban list found. |
| SIZE_LIMITS | Descriptive p90 in the surveyed source: 25 lines per function, 4 lexical brace levels across lines, 135 lines per view-layer file. Based on 31 library and demo-module Swift files, excluding tests. No screen setup-method convention or enforced threshold. |
