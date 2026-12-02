import Foundation

/// Synchronous persistence hooks, invoked by the controller on the main actor.
public struct SpotlightStore: Sendable {
    public let isCompleted: @MainActor @Sendable (String) -> Bool
    public let markCompleted: @MainActor @Sendable (String) -> Void
    public let isSkipped: @MainActor @Sendable (String) -> Bool
    public let markSkipped: @MainActor @Sendable (String) -> Void
    public let isDisabled: @MainActor @Sendable () -> Bool
    public let disable: @MainActor @Sendable () -> Void

    public init(
        isCompleted: @escaping @MainActor @Sendable (String) -> Bool,
        markCompleted: @escaping @MainActor @Sendable (String) -> Void,
        isSkipped: @escaping @MainActor @Sendable (String) -> Bool,
        markSkipped: @escaping @MainActor @Sendable (String) -> Void,
        isDisabled: @escaping @MainActor @Sendable () -> Bool = { false },
        disable: @escaping @MainActor @Sendable () -> Void = {}
    ) {
        self.isCompleted = isCompleted
        self.markCompleted = markCompleted
        self.isSkipped = isSkipped
        self.markSkipped = markSkipped
        self.isDisabled = isDisabled
        self.disable = disable
    }

    public static func userDefaults(
        _ defaults: UserDefaults = .standard,
        namespace: String = "spotlight"
    ) -> SpotlightStore {
        let container = DefaultsContainer(value: defaults)
        let completedKey = namespace + ".completed"
        let skippedKey = namespace + ".skipped"
        let disabledKey = namespace + ".disabled"
        let contains: @MainActor @Sendable (String, String) -> Bool = { id, key in
            container.value.stringArray(forKey: key)?.contains(id) ?? false
        }
        let insert: @MainActor @Sendable (String, String) -> Void = { id, key in
            var ids = Set(container.value.stringArray(forKey: key) ?? [])
            ids.insert(id)
            container.value.set(ids.sorted(), forKey: key)
        }
        return SpotlightStore(
            isCompleted: { contains($0, completedKey) },
            markCompleted: { insert($0, completedKey) },
            isSkipped: { contains($0, skippedKey) },
            markSkipped: { insert($0, skippedKey) },
            isDisabled: { container.value.bool(forKey: disabledKey) },
            disable: { container.value.set(true, forKey: disabledKey) }
        )
    }

    /// No persistence, useful for previews and QA.
    public static var ephemeral: SpotlightStore {
        SpotlightStore(isCompleted: { _ in false }, markCompleted: { _ in },
                       isSkipped: { _ in false }, markSkipped: { _ in })
    }
}

// Foundation documents UserDefaults as thread-safe, but this SDK does not mark it Sendable.
// All compound read/modify/write operations above are additionally serialized on MainActor.
private struct DefaultsContainer: @unchecked Sendable {
    let value: UserDefaults
}
