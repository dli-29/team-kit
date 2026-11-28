# Team Kit

Our shared Claude Code setup for hackathons. One script installs the same tools, plugins, skills and settings on each teammate's Mac.

New teammate: follow [TEAMMATE-SETUP.md](TEAMMATE-SETUP.md).

- `setup.sh`: installs everything. `--check` only reports what is missing. `--config-only` skips Homebrew and the apps. `--api-key` saves the Claude API key from Dylan in the Mac Keychain.
- `skills/`: `/interview`, `/long-running-agent`, `/new-hackathon` and `/motion-design`. `setup.sh` links them into `~/.claude/skills`, and Claude pulls this repo each time it starts, so an edit pushed here reaches the whole team.
- `templates/`: the user `settings.json`, `CLAUDE.md` and status line.
- `bin/claude-to-vault`: saves each Claude session in a team project to `~/Documents/Team Vault/Claude/<you>/`.

`skills/motion-design` is by LottieFiles under the MIT license.
