# Claude Accounts Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:executing-plans (native). Steps use `- [ ]`.

**Goal:** Menu bar app that opens one Claude Desktop window per account, side by side.
**Architecture:** `ClaudeAccountsCore` (pure logic: names, paths, commands, ps parsing, store, CLI profile)
+ `ClaudeAccounts` executable (SwiftUI MenuBarExtra, window style). Shell-outs go through `Process`.
**Tech Stack:** Swift 6 toolchain, SwiftPM, Swift Testing, macOS 14+.
**Spec:** `docs/superpowers/specs/2026-12-02-claude-accounts-design.md`

## Global Constraints
- Never modify/copy/re-sign Claude.app; never write into `~/Library/Application Support/Claude`.
- Data folder for account N: `~/Library/Application Support/Claude-<N>`.
- Name rule: `^[A-Za-z0-9][A-Za-z0-9 _-]{0,29}$`, not ending in space, not ending in `3p`/`3P`.
- Store: `~/Library/Application Support/ClaudeAccounts/accounts.json`.
- CLI profile: `~/.claude-<slug>`, slug = lowercase, non `[a-z0-9]` → `-`, trailing `-` trimmed.

## Review Focus
1. Name with a space ("Klant A") → folder with space must be passed as one argument (no shell quoting bugs) → test `launchArguments` keeps it one element.
2. Duplicate name (case-insensitive) → rejected → test in Store.
3. Default Claude opened by hand (no flag) → shows as open on "Standaard" only → ps parse test.
4. A `--user-data-dir=/x/Claude-Ab` must not match account `A`'s `/x/Claude-A` → ps parse test.
5. CLI profile when `~/.claude/skills` missing or link already exists → skip, no crash → profile test.

---

### Task 1: Core model + launch + ps parsing
**Files:** `Package.swift`, `Sources/ClaudeAccountsCore/Account.swift`, `Sources/ClaudeAccountsCore/ProcessScan.swift`, `Tests/ClaudeAccountsCoreTests/AccountTests.swift`, `ProcessScanTests.swift`
**Produces:**
- `struct Account: Codable, Hashable, Identifiable { name: String; colorHex: String; isDefault: Bool }`, `id = name`
- `enum NameRule { static func validate(_:) -> String? }` (nil = ok, else Dutch error)
- `func dataFolder(for: Account, support: URL) -> URL`
- `func launchArguments(for: Account, claudeApp: String, support: URL) -> [String]` → args for `/usr/bin/open`: `["-n","-a",app]` + (non-default) `["--args","--user-data-dir=<path>"]`
- `func openFolders(psOutput: String, support: URL) -> [String: Int32]` map data-folder path → pid
- [ ] Tests for review focus 1, 3, 4 + name rule (ok "Klant A", reject "", "Work3p", 31 chars, "-x") → fail → implement → pass → commit.

### Task 2: Store + CLI profile
**Files:** `Sources/ClaudeAccountsCore/AccountStore.swift`, `CLIProfile.swift`, tests.
**Produces:**
- `final class AccountStore { init(file: URL); func load() -> [Account]; func add(_:) throws; func remove(name:) throws }` — load always prepends default "Standaard" (not stored); add rejects invalid/duplicate (case-insensitive) with `StoreError.message(String)`.
- `func slug(_:) -> String`; `func ensureCLIProfile(name:, home: URL) throws -> URL` creating `~/.claude-<slug>` + symlinks for existing `skills, agents, commands, plugins, settings.json, CLAUDE.md`; `func cliCommand(name:) -> String` = `CLAUDE_CONFIG_DIR="$HOME/.claude-<slug>" claude`.
- [ ] Tests for review focus 2, 5, round-trip → fail → implement → pass → commit.

### Task 3: Menu bar app + bundle
**Files:** `Sources/ClaudeAccounts/App.swift`, `AccountsModel.swift`, `PanelView.swift`, `Resources/Info.plist` (LSUIElement), `scripts/build-app.sh` (copy of catch's, ad-hoc sign).
- Panel: row per account (colour dot, name, "open"/"dicht", Open, Sluit, menu: kopieer terminalcommando / verwijder), add form (name + 8-colour palette), "Sluit alle", "Stop app".
- Model refreshes via `ps` on appear + 3 s timer; Sluit = `NSRunningApplication(processIdentifier:)?.terminate()`.
- [ ] `swift build`, `scripts/build-app.sh`, launch, manual check two accounts → commit.
