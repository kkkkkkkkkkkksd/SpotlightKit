import SpotlightKit

enum AppOnboarding {
    enum LessonTarget: Hashable {
        case filters, topic, saved, returnToExamples
    }

    static func lessons(openLessons: @escaping @MainActor () -> Void) -> SpotlightSequence {
        SpotlightSequence(id: "example.lessons") {
            SpotlightStep(
                target: SpotlightTabItem(titled: ExampleTab.lesson.title),
                message: L10n.lessonTabHint,
                shape: .capsule,
                onAdvance: openLessons
            )
            SpotlightStep(
                target: LessonTarget.filters,
                message: L10n.filtersHint
            )
            SpotlightStep(
                target: LessonTarget.topic,
                message: L10n.topicHint
            )
            SpotlightStep(
                target: LessonTarget.saved,
                message: L10n.savedHint
            )
            SpotlightStep(
                target: LessonTarget.returnToExamples,
                message: L10n.returnHint
            )
        }
    }


    enum WorkspaceTarget: Hashable {
        case workspace, notes
    }

    static var workspace: SpotlightSequence {
        SpotlightSequence(id: "example") {
            SpotlightStep(
                target: WorkspaceTarget.workspace,
                message: L10n.workspaceHint
            )
            SpotlightStep(
                target: WorkspaceTarget.notes,
                message: L10n.notesHint
            )
        }
    }
}
