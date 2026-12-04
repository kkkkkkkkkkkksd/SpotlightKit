/// The contiguous steps presented by one screen of a resumable sequence.
public struct SpotlightStage: Identifiable, Equatable {
    public let id: String
    public let steps: [SpotlightStep]

    public init(id: String, @SpotlightStepBuilder steps: () -> [SpotlightStep]) {
        self.id = id
        self.steps = steps()
    }
}

@resultBuilder
public enum SpotlightStageBuilder {
    public static func buildBlock(_ first: SpotlightStage, _ rest: SpotlightStage...) -> [SpotlightStage] {
        [first] + rest
    }
}
