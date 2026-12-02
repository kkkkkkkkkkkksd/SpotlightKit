import Foundation

public struct SpotlightBehavior: Sendable {
    public enum SkipScope: Sendable { case sequence, allSequences }
    public enum MissingTarget: Sendable { case cancel, skipStep }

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
        targetTimeout: Duration = .seconds(5)
    ) {
        self.scrollsToTarget = scrollsToTarget
        self.advancesOnBackgroundTap = advancesOnBackgroundTap
        self.skipScope = skipScope
        self.missingTarget = missingTarget
        self.targetTimeout = targetTimeout
    }
}

public enum SpotlightExitReason: Equatable {
    case advanced, completed, skipped, cancelled, targetUnavailable
}

public enum SpotlightEvent: Equatable {
    /// The callout has appeared and is ready for interaction.
    case opened(SpotlightStep)
    /// The step being exited and the reason. On advance, the controller already points to the next step.
    case leaving(SpotlightStep, SpotlightExitReason)
}
