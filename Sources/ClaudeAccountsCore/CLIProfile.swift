import Foundation

/// Parts of ~/.claude that every terminal profile shares through a symlink.
let sharedEntries = ["skills", "agents", "commands", "plugins", "settings.json", "CLAUDE.md"]

public func slug(_ name: String) -> String {
    let mapped = name.lowercased().map { c -> Character in
        (c.isASCII && (c.isLetter || c.isNumber)) ? c : "-"
    }
    var s = String(mapped)
    while s.hasSuffix("-") { s.removeLast() }
    return s
}

public func cliCommand(name: String) -> String {
    #"CLAUDE_CONFIG_DIR="$HOME/.claude-\#(slug(name))" claude"#
}

/// Creates ~/.claude-<slug> with links to the shared parts of ~/.claude. Safe to run again.
@discardableResult
public func ensureCLIProfile(name: String, home: URL) throws -> URL {
    let fm = FileManager.default
    let shared = home.appendingPathComponent(".claude")
    let dir = home.appendingPathComponent(".claude-\(slug(name))")
    try fm.createDirectory(at: dir, withIntermediateDirectories: true)
    for entry in sharedEntries {
        let source = shared.appendingPathComponent(entry)
        let link = dir.appendingPathComponent(entry)
        guard fm.fileExists(atPath: source.path) else { continue }
        if (try? fm.destinationOfSymbolicLink(atPath: link.path)) != nil || fm.fileExists(atPath: link.path) { continue }
        try fm.createSymbolicLink(at: link, withDestinationURL: source)
    }
    return dir
}
