# Team Kit

Our shared Claude Code setup for hackathons. One script installs the same tools, plugins, skills and settings on each teammate's Mac or Windows 11 PC.

New teammate: follow [TEAMMATE-SETUP.md](TEAMMATE-SETUP.md) on a Mac, or [TEAMMATE-SETUP-WINDOWS.md](TEAMMATE-SETUP-WINDOWS.md) on Windows. On Windows, run every command in Git Bash.

- `setup.sh`: installs everything. `--check` only reports what is missing. `--config-only` skips Homebrew and the apps. `--api-key` saves the Claude API key from Dylan in the Mac Keychain, or in an encrypted file on Windows. On Windows it installs with winget and skips Quill, Raycast and the phone alerts.
- `skills/`: `/interview`, `/long-running-agent`, `/new-hackathon` and `/motion-design`. `setup.sh` links them into `~/.claude/skills`, and Claude pulls this repo each time it starts, so an edit pushed here reaches the whole team.
- `templates/`: the user `settings.json`, `CLAUDE.md` and status line.
- `bin/claude-to-vault`: saves each Claude session in a team project to `~/Team Vault/Claude/<you>/`.
- `alerts/`: phone alerts through the free ntfy app, sent only when the Mac lid is closed. Each person's topic is in `~/.claude-alerts/topic`, outside this repo. `setup.sh --alerts` sends a test alert. `alerts/test.sh` tests the scripts without the internet.

Set up before the phone alerts existed? Run `bash ~/Claude/"Team Kit"/setup.sh --config-only`, then follow step 7 in [TEAMMATE-SETUP.md](TEAMMATE-SETUP.md). Restart your Claude sessions after.

`skills/motion-design` is by LottieFiles under the MIT license.
