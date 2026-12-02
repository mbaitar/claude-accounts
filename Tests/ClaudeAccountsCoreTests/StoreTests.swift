import Testing
import Foundation
@testable import ClaudeAccountsCore

func tempDir() -> URL {
    let d = FileManager.default.temporaryDirectory.appendingPathComponent("ca-tests-\(UUID().uuidString)")
    try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
    return d
}

@Test func storeStartsWithStandardAndRoundTrips() throws {
    let file = tempDir().appendingPathComponent("sub/accounts.json")
    let store = AccountStore(file: file)
    #expect(store.load() == [.standard])
    try store.add(Account(name: "Klant A", colorHex: "2E9D6A"))
    #expect(AccountStore(file: file).load().map(\.name) == ["Standaard", "Klant A"])
    try store.remove(name: "Klant A")
    #expect(store.load() == [.standard])
}

@Test func storeRejectsDuplicateAndInvalid() throws {
    let store = AccountStore(file: tempDir().appendingPathComponent("accounts.json"))
    try store.add(Account(name: "Acme", colorHex: "2E9D6A"))
    #expect(throws: StoreError.self) { try store.add(Account(name: "acme", colorHex: "3B6FD8")) }
    #expect(throws: StoreError.self) { try store.add(Account(name: "standaard", colorHex: "3B6FD8")) }
    #expect(throws: StoreError.self) { try store.add(Account(name: "Bad3p", colorHex: "3B6FD8")) }
}

@Test func slugAndCommand() {
    #expect(slug("Klant A") == "klant-a")
    #expect(slug("Acme_2-") == "acme-2")
    #expect(cliCommand(name: "Klant A") == #"CLAUDE_CONFIG_DIR="$HOME/.claude-klant-a" claude"#)
}

@Test func cliProfileLinksOnlyExistingAndIsRepeatable() throws {
    let home = tempDir()
    let shared = home.appendingPathComponent(".claude")
    try FileManager.default.createDirectory(at: shared.appendingPathComponent("agents"), withIntermediateDirectories: true)
    try "x".write(to: shared.appendingPathComponent("CLAUDE.md"), atomically: true, encoding: .utf8)
    let dir = try ensureCLIProfile(name: "Klant A", home: home)
    _ = try ensureCLIProfile(name: "Klant A", home: home) // second run: no crash
    #expect(dir.lastPathComponent == ".claude-klant-a")
    let fm = FileManager.default
    #expect(try fm.destinationOfSymbolicLink(atPath: dir.appendingPathComponent("CLAUDE.md").path) == shared.appendingPathComponent("CLAUDE.md").path)
    #expect(try fm.destinationOfSymbolicLink(atPath: dir.appendingPathComponent("agents").path) == shared.appendingPathComponent("agents").path)
    #expect(!fm.fileExists(atPath: dir.appendingPathComponent("skills").path))
}

@Test func storeRejectsNamesThatShareATerminalProfile() throws {
    let store = AccountStore(file: tempDir().appendingPathComponent("accounts.json"))
    try store.add(Account(name: "Klant A", colorHex: "2E9D6A"))
    #expect(throws: StoreError.self) { try store.add(Account(name: "Klant-A", colorHex: "3B6FD8")) }
}
