import Testing
import Foundation
@testable import ClaudeAccountsCore

let support = URL(fileURLWithPath: "/Users/x/Library/Application Support")
let app = "/Applications/Claude.app"

@Test func nameRule() {
    #expect(NameRule.validate("Klant A") == nil)
    #expect(NameRule.validate("acme_2-b") == nil)
    #expect(NameRule.validate("") != nil)
    #expect(NameRule.validate("-x") != nil)
    #expect(NameRule.validate("Work3p") != nil)
    #expect(NameRule.validate("Work 3P") != nil)
    #expect(NameRule.validate("Klant ") != nil)
    #expect(NameRule.validate(String(repeating: "a", count: 31)) != nil)
    #expect(NameRule.validate("Klant/A") != nil)
}

@Test func dataFolders() {
    #expect(dataFolder(for: .standard, support: support).path == "/Users/x/Library/Application Support/Claude")
    let a = Account(name: "Klant A", colorHex: "3B6FD8")
    #expect(dataFolder(for: a, support: support).path == "/Users/x/Library/Application Support/Claude-Klant A")
}

@Test func launchArgsKeepSpacedFolderAsOneArgument() {
    let a = Account(name: "Klant A", colorHex: "3B6FD8")
    #expect(launchArguments(for: a, claudeApp: app, support: support) ==
        ["-n", "-a", app, "--args", "--user-data-dir=/Users/x/Library/Application Support/Claude-Klant A"])
}

@Test func launchArgsDefaultHasNoFlag() {
    #expect(launchArguments(for: .standard, claudeApp: app, support: support) == ["-n", "-a", app])
}
