/// Last saved step ID for each sequence. Writing nil clears the checkpoint.
public struct SpotlightCheckpointStore: Sendable {
    public let read: @MainActor @Sendable (String) -> String?
    public let write: @MainActor @Sendable (String, String?) -> Void

    public init(
        read: @escaping @MainActor @Sendable (String) -> String?,
        write: @escaping @MainActor @Sendable (String, String?) -> Void
    ) {
        self.read = read
        self.write = write
    }
}

final class MemoryCheckpoints: Sendable {
    @MainActor var steps: [String: String] = [:]
}
