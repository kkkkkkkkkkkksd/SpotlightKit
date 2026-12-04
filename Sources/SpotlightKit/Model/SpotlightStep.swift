import CoreGraphics

/// A step has its own identity; several steps may explain the same target.
public struct SpotlightStep: Identifiable, Equatable {
    /// The sequence preserves explicit IDs and disambiguates repeated targets in declaration order.
    public internal(set) var id: AnyHashable
    let hasExplicitID: Bool
    public let target: AnyHashable
    public let message: String?
    public let shape: SpotlightHighlightShape?
    public let highlightPadding: SpotlightHighlightPadding?

    private let advanceAction: AdvanceAction?
    var onAdvance: (@MainActor () -> Void)? { advanceAction?.perform }

    /// The action runs when advancing from this step to another step in the same sequence.
    public init<Target: Hashable>(
        id: String? = nil,
        target: Target,
        message: String? = nil,
        shape: SpotlightHighlightShape? = nil,
        highlightPadding: SpotlightHighlightPadding? = nil,
        onAdvance: (@MainActor () -> Void)? = nil
    ) {
        hasExplicitID = id != nil
        self.id = id.map(AnyHashable.init) ?? AnyHashable(target)
        self.target = AnyHashable(target)
        self.message = message
        self.shape = shape
        self.highlightPadding = highlightPadding
        advanceAction = onAdvance.map(AdvanceAction.init)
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
