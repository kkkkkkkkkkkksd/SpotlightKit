import CoreGraphics

/// A step has its own identity; several steps may explain the same target.
public struct SpotlightStep: Identifiable, Equatable {
    public let id: AnyHashable
    public let target: AnyHashable
    public let message: String?
    public let shape: SpotlightHighlightShape?
    public let inset: CGFloat?

    public init<Target: Hashable>(
        id: String? = nil,
        target: Target,
        message: String? = nil,
        shape: SpotlightHighlightShape? = nil,
        inset: CGFloat? = nil
    ) {
        self.id = id.map(AnyHashable.init) ?? AnyHashable(target)
        self.target = AnyHashable(target)
        self.message = message
        self.shape = shape
        self.inset = inset
    }
}
