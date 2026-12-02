import SwiftUI
import SpotlightKit

struct LessonView: View {
    let result: String

    var body: some View {
        ExampleScrollContent(result: result) {
            VStack(alignment: .leading, spacing: 12) {
                Label(L10n.grade, systemImage: "graduationcap")
                Divider()
                Label(L10n.subject, systemImage: "book")
            }
            .examplePanel()
            .spotlightTarget(AppOnboarding.LessonTarget.filters)

            Text(L10n.topics).font(.title2.bold())

            Label(L10n.numberTopic, systemImage: "star")
                .examplePanel()
                .spotlightTarget(AppOnboarding.LessonTarget.topic)
            Label(L10n.savedLessons, systemImage: "bookmark")
                .examplePanel()
                .spotlightTarget(AppOnboarding.LessonTarget.saved)
        }
    }
}
