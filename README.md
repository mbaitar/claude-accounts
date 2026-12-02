# Claude Accounts

A small macOS menu bar app that runs several Claude Desktop accounts at the same time, each in its own window with its own sign-in. It is useful if you work for several clients, or keep work and personal accounts apart, and don't want to keep signing out and in.

> Unofficial. Not affiliated with or endorsed by Anthropic. It does not modify, copy or re-sign Claude.app. Use it only with accounts you are entitled to use, and not to get around usage limits.

## What it does

- **One window per account, side by side.** Every account opens the same `/Applications/Claude.app` with its own data folder, so sign-in, chats and settings stay separate.
- **Menu bar panel.** It lists your accounts, shows which ones are open, and has **Open**, **Toon** (show), **Sluit** (quit) and **Sluit alle accounts** (quit all) buttons.
- **Google sign-in lands in the right window.** See [How sign-in works](#how-sign-in-works).
- **Claude Code in the terminal per account.** **… → Kopieer terminalcommando** copies a command that runs `claude` with that account's own config folder. Your skills, agents, commands, plugins, `settings.json` and `CLAUDE.md` are shared through symlinks.
- **Starts at login.** This is on by default, and a checkbox in the panel turns it off.

The interface is in Dutch.

## Requirements

- macOS 14 or later on Apple Silicon
- Claude Desktop in `/Applications/Claude.app`
- Xcode command line tools (Swift 6 toolchain) to build

## Install

```bash
git clone https://github.com/mbaitar/claude-accounts.git
cd claude-accounts
./scripts/build-app.sh
```

The script builds a release version and signs it ad hoc for your own Mac. It then installs it to `~/Applications/Claude Accounts.app` and (re)starts it. Run the same command after every change.

## Use

1. Click the menu bar icon (two people), choose **Account toevoegen** (add account), type a name and pick a colour.
2. Click **Open** next to the new account. A new Claude window appears.
3. Sign in to that window once, with Google or email. After that it stays signed in across restarts and Claude updates.
4. Before you update Claude Desktop, click **Sluit alle accounts** so the update can install.

Your existing account shows up as **Standaard** and keeps using Claude's normal data folder.

**… → Verwijder uit lijst** (remove from list) only hides an account. Its sign-in and chats stay in its data folder, and adding the same name again brings them back.

## How it works

| What | Where |
|---|---|
| Account list | `~/Library/Application Support/ClaudeAccounts/accounts.json` |
| Desktop data for account `Name` | `~/Library/Application Support/Claude-Name` |
| Desktop data for Standaard | `~/Library/Application Support/Claude` (untouched) |
| Terminal profile for account `Name` | `~/.claude-name` (`CLAUDE_CONFIG_DIR`) |
| Diagnostic log | `~/Library/Logs/ClaudeAccounts.log` (links are logged without their query string) |

- **Opening an account** runs `open -n -a /Applications/Claude.app --args --user-data-dir=<folder>`.
- **Open/closed state** comes from the running `Claude` processes and their `--user-data-dir` flag.

### How sign-in works

When you sign in with Google, the browser finishes with a `claude://` link that hands the session back to the desktop app. macOS delivers that link to one Claude process only: the first one. Claude does not pass it on to other instances, so without help the sign-in for a second account goes nowhere.

While Claude Accounts runs, it is the handler for `claude://` links. It sends each link, as the same Apple Event macOS would send, to the Claude window you used last, which is the one where you clicked **Log in**. If none is known, the link goes to Standaard. When the app quits, Claude.app gets the `claude://` scheme back.

## Development

```bash
swift test               # unit tests (account rules, folders, launch arguments, process scan, store, link routing)
./scripts/build-app.sh   # build, install to ~/Applications and restart
```

- `Sources/ClaudeAccountsCore` holds the logic that has no UI. It is tested.
- `Sources/ClaudeAccounts` holds the SwiftUI menu bar app.
- `docs/superpowers/` holds the original design and plan.

## License

[MIT](LICENSE)
