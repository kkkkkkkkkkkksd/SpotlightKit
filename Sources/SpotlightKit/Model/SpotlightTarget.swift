/// A view that can be highlighted. Its stable ID is also the default step ID.
public protocol SpotlightTarget: Hashable {
    var spotlightID: String { get }
}

public extension SpotlightTarget where Self: RawRepresentable, RawValue == String {
    var spotlightID: String { rawValue }
}

extension SpotlightTarget {
    var targetKey: AnyHashable { AnyHashable(self) }
}
