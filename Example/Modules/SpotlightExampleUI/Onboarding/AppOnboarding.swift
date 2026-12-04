import SpotlightKit

enum AppOnboarding {
    enum HomeTarget: String, SpotlightTarget {
        case returnToExamples, workspace, quickNote
    }

    static let home = SpotlightSequence(id: "example.home", progress: .onStepAdvanced) {
        SpotlightStep(target: HomeTarget.returnToExamples, message: L10n.returnHint)
        SpotlightStep(target: HomeTarget.workspace, message: L10n.workspaceHint)
        SpotlightStep(target: HomeTarget.quickNote, message: L10n.notesHint)
        SpotlightStep(
            target: SpotlightTabItem(id: "settingsTab", titled: ExampleTab.settings.title),
            message: L10n.settingsHint,
            shape: .capsule
        )
    }
}
