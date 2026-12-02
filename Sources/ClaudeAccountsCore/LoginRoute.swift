/// Decides which Claude process gets a claude:// link this app caught.
/// While an account waits for its sign-in, every link goes to that account; otherwise to Standaard.
public struct LoginRoute: Equatable, Sendable {
    public var armedPID: Int32?
    public var standardPID: Int32?

    public init(armedPID: Int32?, standardPID: Int32?) {
        self.armedPID = armedPID
        self.standardPID = standardPID
    }

    public func target(for url: String) -> Int32? {
        guard url.lowercased().hasPrefix("claude:") else { return nil }
        return armedPID ?? standardPID
    }
}
