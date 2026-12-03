import SpotlightKit

enum AppOnboarding {
    enum HomeTarget: Hashable {
        case returnToExamples, workspace, quickNote
    }

    static let home = SpotlightSequence(id: "example.home") {
        SpotlightStep(target: HomeTarget.returnToExamples, message: L10n.returnHint)
        SpotlightStep(target: HomeTarget.workspace, message: L10n.workspaceHint)
        SpotlightStep(target: HomeTarget.quickNote, message: L10n.notesHint)
        SpotlightStep(
            target: SpotlightTabItem(titled: ExampleTab.settings.title),
            message: L10n.settingsHint,
            shape: .capsule
        )
    }
}
