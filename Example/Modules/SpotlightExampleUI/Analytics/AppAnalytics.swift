import Foundation
import SpotlightKit

final class AppAnalytics {
    static let shared = AppAnalytics()
    private init() {}

    func describe(_ step: SpotlightStep, in sequence: SpotlightSequence) -> String {
        let message = step.message ?? String(describing: step.target)
        guard let index = sequence.steps.firstIndex(where: { $0.id == step.id }) else { return message }
        return "шаг \(index + 1) из \(sequence.steps.count) «\(message)»"
    }

    func log(_ message: String) {
        print("[\(Date.now.ISO8601Format())] Обзор уроков — \(message)")
    }
}
