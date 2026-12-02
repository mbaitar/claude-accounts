import AppKit

/// Claude Desktop only receives its sign-in link (claude://...) through macOS, which hands it to
/// one Claude process. While an account signs in, this app becomes the claude:// handler, sends
/// the link to that account's process, and gives the scheme back to Claude.app.
@MainActor
final class LinkCatcher {
    static let claudeApp = URL(fileURLWithPath: "/Applications/Claude.app")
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
            Log.write("link sent to pid \(pid)")
            NSRunningApplication(processIdentifier: pid)?.activate()
            return true
        } catch {
            Log.write("sending link to pid \(pid) failed: \(error)")
            return false
        }
    }
}

/// Small diagnostic log in ~/Library/Logs/ClaudeAccounts.log. Links are logged without their query.
enum Log {
    static func write(_ line: String) {
        let file = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Logs/ClaudeAccounts.log")
        let text = "\(ISO8601DateFormatter().string(from: Date())) \(line)\n"
        if let handle = try? FileHandle(forWritingTo: file) {
            handle.seekToEndOfFile()
            handle.write(Data(text.utf8))
            try? handle.close()
        } else {
            try? Data(text.utf8).write(to: file)
        }
    }

    static func redact(_ url: String) -> String {
        url.split(separator: "?").first.map(String.init) ?? url
    }
}
