import AppKit

/// Claude Desktop only receives its sign-in link (claude://...) through macOS, which hands it to
/// one Claude process. While an account signs in, this app becomes the claude:// handler, sends
/// the link to that account's process, and gives the scheme back to Claude.app.
@MainActor
final class LinkCatcher {
    static let claudeApp = URL(fileURLWithPath: "/Applications/Claude.app")
    var onLink: ((String) -> Void)?

    func install() {
        NSAppleEventManager.shared().setEventHandler(
            self, andSelector: #selector(handle(_:reply:)),
            forEventClass: AEEventClass(kInternetEventClass), andEventID: AEEventID(kAEGetURL))
    }

    @objc private func handle(_ event: NSAppleEventDescriptor, reply: NSAppleEventDescriptor) {
        guard let url = event.paramDescriptor(forKeyword: keyDirectObject)?.stringValue else { return }
        onLink?(url)
    }

    /// Makes this app (true) or Claude.app (false) the default handler for claude:// links.
    func catchLinks(_ on: Bool, done: (@Sendable (Error?) -> Void)? = nil) {
        let app = on ? Bundle.main.bundleURL : Self.claudeApp
        NSWorkspace.shared.setDefaultApplication(at: app, toOpenURLsWithScheme: "claude") { error in
            done?(error)
        }
    }

    /// Delivers the link to one process, exactly as macOS would deliver it to the app.
    static func send(_ url: String, to pid: Int32) -> Bool {
        let event = NSAppleEventDescriptor(
            eventClass: AEEventClass(kInternetEventClass), eventID: AEEventID(kAEGetURL),
            targetDescriptor: NSAppleEventDescriptor(processIdentifier: pid),
            returnID: AEReturnID(kAutoGenerateReturnID), transactionID: AETransactionID(kAnyTransactionID))
        event.setParam(NSAppleEventDescriptor(string: url), forKeyword: keyDirectObject)
        do {
            _ = try event.sendEvent(options: .noReply, timeout: 5)
            NSRunningApplication(processIdentifier: pid)?.activate()
            return true
        } catch {
            return false
        }
    }
}
