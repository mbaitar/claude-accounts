/// Decides which Claude process gets a claude:// link this app caught:
/// the Claude window you used last (that is where you clicked "Log in"), else Standaard.
public struct LinkRoute: Equatable, Sendable {
    public var lastUsedPID: Int32?
    public var standardPID: Int32?

    public init(lastUsedPID: Int32?, standardPID: Int32?) {
        self.lastUsedPID = lastUsedPID
        self.standardPID = standardPID
    }

    public func target(for url: String) -> Int32? {
        guard url.lowercased().hasPrefix("claude:") else { return nil }
        return lastUsedPID ?? standardPID
    }
}
