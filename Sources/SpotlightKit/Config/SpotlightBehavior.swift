import Foundation

public struct SpotlightBehavior: Sendable {
    public enum SkipScope: Sendable { case sequence, allSequences }
    public enum MissingTarget: Sendable { case cancel, skipStep }

    /// Require a visible host before preparing the first target, after any start delay.
    public var requiresVisibleScreen: Bool
    /// Default pause in seconds before the first step of each sequence.
    public var startDelay: Double
    public var scrollsToTarget: Bool
    public var advancesOnBackgroundTap: Bool
    public var skipScope: SkipScope
    public var missingTarget: MissingTarget
    /// A failure deadline, never a delay used to guess when layout is ready.
    public var targetTimeout: Duration

    public init(
        scrollsToTarget: Bool = true,
        advancesOnBackgroundTap: Bool = true,
        skipScope: SkipScope = .sequence,
        missingTarget: MissingTarget = .cancel,
        targetTimeout: Duration = .seconds(5),
        requiresVisibleScreen: Bool = false,
        startDelay: Double = 0
    ) {
        self.startDelay = startDelay
        self.requiresVisibleScreen = requiresVisibleScreen
        self.scrollsToTarget = scrollsToTarget
        self.advancesOnBackgroundTap = advancesOnBackgroundTap
        self.skipScope = skipScope
        self.missingTarget = missingTarget
        self.targetTimeout = targetTimeout
    }
}

/// The outcome delivered once for a sequence accepted by start.
public enum SpotlightFinishReason: Equatable {
    case completed
    /// An explicit skip() requested by the user or app. The store receives a skip record.
    case skipped
    /// The app cancelled or the presentation was dismissed. No skip record is written.
    case cancelled
    case targetUnavailable
}

/// Why the current step was left, including a transition to another step.
public enum SpotlightStepExitReason: Equatable {
    /// advance() was accepted on this step, including the last step.
    case advanced
    /// finish() was explicitly requested on this step.
    case finishRequested
    /// An explicit skip() requested by the user or app. The store receives a skip record.
    case skipped
    /// The app cancelled or the presentation was dismissed. No skip record is written.
    case cancelled
    case targetUnavailable

    var sequenceOutcome: SpotlightFinishReason {
        switch self {
        case .advanced, .finishRequested: .completed
        case .skipped: .skipped
        case .cancelled: .cancelled
        case .targetUnavailable: .targetUnavailable
        }
    }
}

public enum SpotlightEvent: Equatable {
    /// The tip has appeared and is ready for interaction.
    case opened(SpotlightStep)
    /// The step being exited and the reason. On an intermediate advance the controller already points to the next step.
    case leaving(SpotlightStep, SpotlightStepExitReason)
}
