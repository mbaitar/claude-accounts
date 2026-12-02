import Foundation

/// Maps each running Claude Desktop data folder to the pid of its main process.
/// Input is the output of `ps -axo pid=,command=`. Helper processes are skipped.
public func openFolders(psOutput: String, support: URL) -> [String: Int32] {
    let exe = "/Contents/MacOS/Claude"
    let flag = "--user-data-dir="
    var result: [String: Int32] = [:]
    for raw in psOutput.split(separator: "\n") {
        let line = raw.trimmingCharacters(in: .whitespaces)
        guard let space = line.firstIndex(of: " "), let pid = Int32(line[..<space]) else { continue }
        let command = String(line[line.index(after: space)...])
        guard let exeRange = command.range(of: exe), !command.contains(" --type=") else { continue }
        let rest = command[exeRange.upperBound...]
        guard rest.isEmpty || rest.hasPrefix(" ") else { continue } // e.g. "Claude Helper"
        let folder: String
        if let f = rest.range(of: flag) {
            folder = rest[f.upperBound...].trimmingCharacters(in: .whitespaces)
        } else {
            folder = dataFolder(for: .standard, support: support).path
        }
        if result[folder] == nil { result[folder] = pid }
    }
    return result
}
