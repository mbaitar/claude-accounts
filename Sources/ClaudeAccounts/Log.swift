import Foundation

/// Small diagnostic log in ~/Library/Logs/ClaudeAccounts.log. Links are logged without their query.
enum Log {
    private static let file = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Logs/ClaudeAccounts.log")
    private static let stamp = ISO8601DateFormatter()

    static func write(_ line: String) {
        let data = Data("\(stamp.string(from: Date())) \(line)\n".utf8)
        if let handle = try? FileHandle(forWritingTo: file) {
            handle.seekToEndOfFile()
            handle.write(data)
            try? handle.close()
        } else {
            try? data.write(to: file)
        }
    }

    static func redact(_ url: String) -> String {
        url.split(separator: "?").first.map(String.init) ?? url
    }
}
