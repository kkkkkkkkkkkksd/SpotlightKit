import Foundation
import SpotlightKit

enum ExampleOnboardingStore {
    private static let defaultsSuite = "com.example.SpotlightKit.onboarding"

    static var store: SpotlightStore {
        guard !ProcessInfo.processInfo.arguments.contains("-ephemeralOnboarding"),
              let defaults = UserDefaults(suiteName: defaultsSuite) else { return .ephemeral }
        return .userDefaults(defaults)
    }

    static func resetProgress() {
        UserDefaults.standard.removePersistentDomain(forName: defaultsSuite)
    }
}
