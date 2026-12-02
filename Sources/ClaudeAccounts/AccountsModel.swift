import AppKit
import ClaudeAccountsCore

@MainActor
final class AccountsModel: ObservableObject {
    @Published private(set) var accounts: [Account] = []
    @Published private(set) var openPIDs: [String: Int32] = [:]
    @Published var message: String?

    let palette = ["3B6FD8", "2E9D6A", "7A5AE0", "1F9AA8", "D2504B", "C98A12", "C8508A", "5C6470"]
    private let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
    private let claudeApp = "/Applications/Claude.app"
    private lazy var store = AccountStore(file: support.appendingPathComponent("ClaudeAccounts/accounts.json"))
    private var timer: Timer?
    private let catcher = LinkCatcher()
    /// The Claude window you used last; claude:// links (like the sign-in link) go there.
    private var lastClaudePID: Int32?

    init() {
        accounts = store.load()
        catcher.catchLinks(true) { error in
            if let error { Log.write("taking over claude:// failed: \(error)") }
        }
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
        ) { [weak self] note in
            guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
                  app.bundleIdentifier == LinkCatcher.claudeBundleID else { return }
            let pid = app.processIdentifier
            Task { @MainActor in self?.lastClaudePID = pid }
        }
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
    }

    var claudeInstalled: Bool { FileManager.default.fileExists(atPath: claudeApp) }

    func pid(of account: Account) -> Int32? {
        openPIDs[dataFolder(for: account, support: support).path]
    }

    func refresh() {
        openPIDs = openFolders(psOutput: run("/bin/ps", ["-axo", "pid=,command="]), support: support)
    }

    func open(_ account: Account) {
        guard pid(of: account) == nil else { return activate(account) }
        _ = run("/usr/bin/open", launchArguments(for: account, claudeApp: claudeApp, support: support))
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in self?.refresh() }
    }

    /// Sends a claude:// link to the Claude window you used last, else to Standaard.
    func route(_ url: String) {
        refresh()
        let running = Set(openPIDs.values)
        let lastUsed = lastClaudePID.flatMap { running.contains($0) ? $0 : nil }
        let target = LinkRoute(lastUsedPID: lastUsed, standardPID: pid(of: .standard)).target(for: url)
        Log.write("routing \(Log.redact(url)) to pid \(target.map(String.init) ?? "none")")
        if let target, LinkCatcher.send(url, to: target) {
            let name = accounts.first { pid(of: $0) == target }?.name ?? "Claude"
            message = "Link doorgestuurd naar \(name)."
        } else if let link = URL(string: url) {
            // Nothing to route to: let Claude.app handle it the normal way.
            NSWorkspace.shared.open([link], withApplicationAt: LinkCatcher.claudeApp, configuration: NSWorkspace.OpenConfiguration())
        }
    }

    func restoreLinkHandler() {
        catcher.catchLinks(false)
    }

    func activate(_ account: Account) {
        guard let pid = pid(of: account) else { return }
        NSRunningApplication(processIdentifier: pid)?.activate()
    }

    func quit(_ account: Account) {
        guard let pid = pid(of: account) else { return }
        NSRunningApplication(processIdentifier: pid)?.terminate()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in self?.refresh() }
    }

    func quitAll() {
        accounts.forEach(quit)
    }

    func add(name: String, colorHex: String) -> Bool {
        do {
            try store.add(Account(name: name.trimmingCharacters(in: .whitespaces), colorHex: colorHex))
            accounts = store.load()
            message = nil
            return true
        } catch StoreError.message(let text) {
            message = text
        } catch {
            message = error.localizedDescription
        }
        return false
    }

    func remove(_ account: Account) {
        try? store.remove(name: account.name)
        accounts = store.load()
        message = "\(account.name) verwijderd. De login blijft bewaard in \(dataFolder(for: account, support: support).path)."
    }

    func copyTerminalCommand(_ account: Account) {
        do {
            if !account.isDefault {
                try ensureCLIProfile(name: account.name, home: FileManager.default.homeDirectoryForCurrentUser)
            }
            let command = account.isDefault ? "claude" : cliCommand(name: account.name)
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(command, forType: .string)
            message = "Gekopieerd: \(command)"
        } catch {
            message = "Terminalprofiel maken lukte niet: \(error.localizedDescription)"
        }
    }

    @discardableResult
    private func run(_ path: String, _ args: [String]) -> String {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: path)
        p.arguments = args
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = FileHandle.nullDevice
        do { try p.run() } catch { return "" }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        p.waitUntilExit()
        return String(decoding: data, as: UTF8.self)
    }
}
