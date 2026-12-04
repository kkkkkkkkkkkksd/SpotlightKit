import CoreGraphics

/// A step has its own identity; several steps may explain the same target.
public struct SpotlightStep: Identifiable, Equatable {
    /// The sequence preserves explicit IDs and disambiguates repeated targets in declaration order.
    public internal(set) var id: AnyHashable
    let hasExplicitID: Bool
    var checkpointID: String? { id.base as? String }
    public let target: any SpotlightTarget
    public let message: String?
    public let shape: SpotlightHighlightShape?
    public let highlightPadding: SpotlightHighlightPadding?

    private let advanceAction: AdvanceAction?
    var onAdvance: (@MainActor () -> Void)? { advanceAction?.perform }

    /// The action runs when advancing from this step to another step in the same sequence.
    public init<Target: SpotlightTarget>(
        id: String? = nil,
        target: Target,
        message: String? = nil,
        shape: SpotlightHighlightShape? = nil,
        highlightPadding: SpotlightHighlightPadding? = nil,
        onAdvance: (@MainActor () -> Void)? = nil
    ) {
        hasExplicitID = id != nil
        self.id = AnyHashable(id ?? target.spotlightID)
        self.target = target
        self.message = message
        self.shape = shape
        self.highlightPadding = highlightPadding
        advanceAction = onAdvance.map(AdvanceAction.init)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.id == rhs.id && lhs.hasExplicitID == rhs.hasExplicitID
            && lhs.target.targetKey == rhs.target.targetKey && lhs.message == rhs.message
            && lhs.shape == rhs.shape && lhs.highlightPadding == rhs.highlightPadding
            && lhs.advanceAction == rhs.advanceAction
    }
}

/// Copies of a step share the same action identity for Equatable.
private final class AdvanceAction: Equatable {
    let perform: @MainActor () -> Void

    init(_ perform: @escaping @MainActor () -> Void) {
        self.perform = perform
    }

    static func == (lhs: AdvanceAction, rhs: AdvanceAction) -> Bool { lhs === rhs }
}
