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
        // Reserve application-supplied IDs even when their steps appear later.
        var usedIDs = Set(steps.filter(\.hasExplicitID).map(\.id))
        self.steps = steps.enumerated().map { index, step in
            guard !step.hasExplicitID else { return step }
            var resolved = step
            resolved.id = step.target
            while !usedIDs.insert(resolved.id).inserted {
                resolved.id = AnyHashable(RepeatedTargetID(target: resolved.id, index: index))
            }
            return resolved
        }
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

private struct RepeatedTargetID: Hashable {
    let target: AnyHashable
    let index: Int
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
