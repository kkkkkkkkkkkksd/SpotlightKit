public enum SpotlightProgressMode: Sendable {
    case wholeSequence
    /// Save a step when its tip becomes visible and interactive.
    case onStepOpened
    /// Save a step when advance() is accepted, including Done on the final step.
    case onStepAdvanced
}

/// An ordered tour. Its stable ID is the persistence key for completion and skipping.
public struct SpotlightSequence: Identifiable, Equatable {

    public let id: String
    public let steps: [SpotlightStep]

    public let progress: SpotlightProgressMode
    public private(set) var stages: [SpotlightStage] = []

    /// Enables the skip action for this tour.
    public let isSkippable: Bool

    public init(
        id: String,
        isSkippable: Bool = true,
        progress: SpotlightProgressMode = .wholeSequence,
        steps: [SpotlightStep]
    ) {
        self.progress = progress
        self.id = id
        self.isSkippable = isSkippable
        // Reserve application-supplied IDs even when their steps appear later.
        var usedIDs = Set(steps.filter(\.hasExplicitID).map(\.id))
        self.steps = steps.enumerated().map { index, step in
            guard !step.hasExplicitID else { return step }
            var resolved = step
            while !usedIDs.insert(resolved.id).inserted {
                resolved.id = AnyHashable(RepeatedTargetID(target: resolved.id, index: index))
            }
            return resolved
        }
    }

    /// Builds the steps in declaration order.
    /// ```swift
    /// SpotlightSequence(id: "home") {
    ///     SpotlightStep(target: HomeTarget.calendar, message: "…")
    ///     if showInvite { SpotlightStep(target: HomeTarget.invite, message: "…") }
    /// }
    /// ```
    public init(
        id: String,
        isSkippable: Bool = true,
        progress: SpotlightProgressMode = .wholeSequence,
        @SpotlightStepBuilder _ steps: () -> [SpotlightStep]
    ) {
        self.init(id: id, isSkippable: isSkippable, progress: progress, steps: steps())
    }

    /// Screen stages share one per-step checkpoint and one completion or skip outcome.
    public init(
        id: String,
        isSkippable: Bool = true,
        progress: SpotlightProgressMode = .onStepAdvanced,
        @SpotlightStageBuilder stages: () -> [SpotlightStage]
    ) {
        let stages = stages()
        self.init(id: id, isSkippable: isSkippable, progress: progress, steps: stages.flatMap(\.steps))
        self.stages = stages
    }

    var hasValidIDs: Bool {
        guard Set(steps.map(\.id)).count == steps.count else { return false }
        guard progress != .wholeSequence else { return stages.isEmpty }
        return steps.allSatisfy { $0.checkpointID?.isEmpty == false }
            && stages.allSatisfy { !$0.id.isEmpty && !$0.steps.isEmpty }
            && Set(stages.map(\.id)).count == stages.count
    }

    func nextIndex(after checkpoint: String?) -> Int {
        guard let checkpoint, let index = steps.firstIndex(where: { $0.checkpointID == checkpoint }) else { return 0 }
        return index + 1
    }

    func remainingSteps(in stageID: String?, after checkpoint: String?) -> Range<Int>? {
        let start = nextIndex(after: checkpoint)
        guard steps.indices.contains(start) else { return nil }
        guard let stageID else { return stages.isEmpty ? start..<steps.count : nil }
        guard let stage = stages.first(where: { $0.id == stageID }),
              let first = stage.steps.first, let lower = steps.firstIndex(where: { $0.id == first.id }) else { return nil }
        let end = lower + stage.steps.count
        return (lower..<end).contains(start) ? start..<end : nil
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
