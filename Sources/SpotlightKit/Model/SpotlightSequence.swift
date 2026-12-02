/// An ordered tour. Its stable ID is the persistence key for completion and skipping.
public struct SpotlightSequence: Identifiable, Equatable {

    public let id: String
    public let steps: [SpotlightStep]

    /// Enables the skip action for this tour.
    public let isSkippable: Bool

    public init(
        id: String,
        isSkippable: Bool = true,
        steps: [SpotlightStep]
    ) {
        self.id = id
        self.isSkippable = isSkippable
        self.steps = steps
    }

    /// Builds the steps in declaration order.
    /// ```swift
    /// SpotlightSequence(id: "home") {
    ///     SpotlightStep(target: "calendar", message: "…")
    ///     if showInvite { SpotlightStep(target: "invite", message: "…") }
    /// }
    /// ```
    public init(
        id: String,
        isSkippable: Bool = true,
        @SpotlightStepBuilder _ steps: () -> [SpotlightStep]
    ) {
        self.init(id: id, isSkippable: isSkippable, steps: steps())
    }
}

@resultBuilder
public enum SpotlightStepBuilder {
    public static func buildBlock(_ components: [SpotlightStep]...) -> [SpotlightStep] {
        components.flatMap { $0 }
    }
    public static func buildExpression(_ expression: SpotlightStep) -> [SpotlightStep] {
        [expression]
    }
    public static func buildExpression(_ expression: [SpotlightStep]) -> [SpotlightStep] {
        expression
    }
    public static func buildOptional(_ component: [SpotlightStep]?) -> [SpotlightStep] {
        component ?? []
    }
    public static func buildEither(first component: [SpotlightStep]) -> [SpotlightStep] {
        component
    }
    public static func buildEither(second component: [SpotlightStep]) -> [SpotlightStep] {
        component
    }
    public static func buildArray(_ components: [[SpotlightStep]]) -> [SpotlightStep] {
        components.flatMap { $0 }
    }
}
