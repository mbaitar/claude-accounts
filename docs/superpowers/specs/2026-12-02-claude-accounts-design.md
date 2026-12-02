# Claude Accounts — design (2026-12-02)

## Intent
The user works for several clients, each with its own Claude account. Claude Desktop holds one
sign-in at a time, so they keep logging out and in. They want one Mac app that keeps a Claude
Desktop window open per account, all at the same time. Claude Code in the terminal per account
is a side feature.

## Goals
- Menu bar app listing accounts; per account: open/closed state, Open, Quit.
- Add an account (name + colour); first open → sign in once in that window, stays signed in.
- Existing account stays "Standaard" on its normal data folder.
- Quit all (needed before a Claude Desktop update).
- Per account: copy a terminal command that runs Claude Code under that account.

## Non-goals (v1)
Usage meters, cross-account session messaging UI, per-account Dock launchers/icons,
deleting account data from the app, Windows/Linux.

## Anti-goals
- Never modify, copy or re-sign Claude.app.
- Never touch the default account's data.

## Constraints
- Sharing Claude Code setup (skills, CLAUDE.md, memory, MCP) across accounts is fine (decided).
- macOS 14+, Apple Silicon, Swift 6 toolchain, no dependencies.

## Approaches
1. **Native Swift menu bar app (picked).** SwiftPM plus a small build-app.sh.
2. Shell script + SwiftBar plugin: fastest, but a plugin, not an app.
3. Electron/Tauri: heavy for a list of buttons.

## How it works
- Desktop account `Name` → data folder `~/Library/Application Support/Claude-<Name>`
  Open = `open -n -a /Applications/Claude.app --args --user-data-dir=<folder>`.
- Default account → `open -n -a /Applications/Claude.app` with no args (folder `.../Claude`).
- Open/closed: parse `ps -axo pid=,command=`, main `Claude` process only (skip Helper / `--type=`),
  match on `--user-data-dir=<folder>`; no flag = default. Refresh when the panel opens + every 3 s while open.
- Quit: SIGTERM via `NSRunningApplication(processIdentifier:).terminate()`.
- Account list stored in `~/Library/Application Support/ClaudeAccounts/accounts.json`.
- Names: 1–30 chars, letters/digits/space/-/_, not ending in `3p` (Claude creates `Claude-3p`).
- Terminal command: `CLAUDE_CONFIG_DIR=~/.claude-<slug> claude`. On first copy the app creates
  `~/.claude-<slug>` with symlinks to `~/.claude/{skills,agents,commands,plugins,settings.json,CLAUDE.md}`
  (only those that exist). Login for the CLI happens once in that terminal.
- Remove account: removes it from the list only; data folder stays (message says where).

## Calls made by Claude (check these)
- UI: plain macOS system style (SwiftUI MenuBarExtra, window style), no custom design direction,
  so no DESIGN.md step for this utility.
- No Task Master for this small personal app; plan lives in docs/superpowers/plans.
- Ad-hoc signing (local use only).

## Testing
Swift Testing on the pure parts: name validation, folder/command building, ps parsing, store
round-trip, symlink setup. Manual check: two accounts open side by side.
