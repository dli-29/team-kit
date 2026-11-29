# Teammate setup

This guide puts your Mac on the same Claude Code setup as the rest of the team. It takes about 45 minutes. Do it on a call with Dylan so he can help when something breaks. On a Windows PC, use [TEAMMATE-SETUP-WINDOWS.md](TEAMMATE-SETUP-WINDOWS.md) instead.

## Before you start

- You do not need a Claude plan. Dylan sends you a Claude API key in a private message. The key bills Dylan for each use. Never share it, and never put it in code, in the vault or in a chat with Claude.
- Make a free GitHub account at github.com and send Dylan your username.
- Make an Obsidian account at obsidian.md, buy Obsidian Sync ($4 USD a month, billed yearly), and send Dylan the email for that account.
- Wait for Dylan's GitHub and Obsidian invites. Accept the GitHub ones at github.com/notifications.

## 1. Install Homebrew

Open the Terminal app (press Cmd+Space, type Terminal, press Return). Paste this and press Return:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Type your Mac password when it asks. Nothing shows while you type. When it finishes, run the "Next steps" lines it prints.

## 2. Log in to GitHub

```bash
brew install gh
gh auth login
```

Pick GitHub.com, then HTTPS, then Yes, then "Login with a web browser".

## 3. Get the Team Kit and run it

```bash
mkdir -p ~/Claude
gh repo clone dli-29/team-kit ~/Claude/"Team Kit"
bash ~/Claude/"Team Kit"/setup.sh
```

The script installs the tools (git, Node, Claude Code, RTK, Graphify, the Supabase and Vercel CLIs), the apps (cmux, Obsidian, Raycast, Claude Desktop, Quill), our plugins, our skills, our settings and the phone alerts. It skips anything you already have, so it is safe to run again. It takes 10 to 20 minutes.

Near the end it asks for your API key. Paste it, press Return, and paste it again. The key goes into your Mac Keychain, so it is never in a file.

At the end it prints a check list. Some lines say MISS until you finish steps 4 to 6.

## 4. Start Claude Code

Open cmux. Paste:

```bash
cd ~/Claude && claude
```

Claude uses your API key, so you do not log in. If it asks setup questions (theme, trust this folder), pick the first option. Then type this to Claude, with your own details:

> Fill in the "About me" part of my CLAUDE.md. I am <name>, in grade <grade> at <school>. I am good at <skills>.

## 5. Connect your apps

Optional: Claude Desktop needs a free account at claude.ai. Connectors (Gmail, Google Drive, Canva) work there. Claude Code does not get connectors when it uses an API key.

Open Quill, our free dictation app. Paste your Claude API key (the same key Claude Code uses). Allow Microphone and Accessibility when your Mac asks. Quill then downloads its speech model once (about 600 MB, a few minutes). After that, hold Fn in any app, talk, and let go to type. If Fn opens the emoji picker, go to System Settings > Keyboard and set "Press 🌐 key to" to Do Nothing.

Open Raycast once and follow its short setup.

## 6. Join the Team Vault

1. Open Obsidian. Click "Open folder as vault" and pick `Team Vault` in your home folder (in the file window, press Cmd+Shift+H to go to your home folder). The setup script made this folder.
2. Open Settings, then Sync. Log in if it asks.
3. Next to "Remote vault", click **Choose**. Find "Team Vault" (it shows after Dylan invites you) and click **Connect**. Then start syncing.
4. Wait until the notes appear. Claude now reads the same notes as the rest of the team.

## 7. Get alerts on your phone

When your Mac lid is closed, your iPhone tells you when Claude finishes or needs you. The setup script made a secret topic for you, so your alerts go only to your phone.

1. Install **ntfy** from the App Store. Allow notifications when it asks.
2. Show your topic:
   ```bash
   cat ~/.claude-alerts/topic
   ```
3. In ntfy, tap **+**, paste the topic, keep the server `ntfy.sh`, and tap **Subscribe**.
4. Send a test alert:
   ```bash
   bash ~/Claude/"Team Kit"/setup.sh --alerts
   ```

| What happens | Lid open | Lid closed |
|---|---|---|
| Claude finishes | No alert | Alert with the start of Claude's last message |
| Claude asks permission | No alert | Alert |
| No Claude session is working | No alert | Up to 5 alerts, 2 minutes apart |

To stop the repeat alerts, press and hold one and tap **Stop alerts**. They start again after you open and close the lid. Keep your topic private, because anyone who has it can read your alerts. A Mac without a lid (iMac, Mac mini) does not send alerts.

Replying to Claude from your phone needs a Claude plan (Remote Control). Our API keys do not support it.

## 8. Check your setup

```bash
bash ~/Claude/"Team Kit"/setup.sh --check
```

Every line must say OK. If a line says MISS, it also says what to do. Fix it and run the check again.

If Claude says your key is wrong or stopped working, ask Dylan for a new key and run `bash ~/Claude/"Team Kit"/setup.sh --api-key`.

## 9. Join the project

When the project repo exists, open cmux and run `cd ~/Claude && claude`. Then type:

```
/new-hackathon <Project Name>
```

Claude clones the team repo, installs it and checks that it builds. Ask the teammate who owns the Supabase project for the `.env.local` values in a private message. Never put them on GitHub or in the vault.

## How the team stays in sync

| What | Where it lives | How it syncs |
|---|---|---|
| Code | GitHub repo for the project | Claude pulls before work and pushes after each working feature |
| Skills and settings | `~/Claude/Team Kit` (GitHub `dli-29/team-kit`) | Claude pulls it each time it starts |
| Notes, specs, research | `~/Team Vault` | Obsidian Sync, all the time |
| Claude session logs | `Team Vault/Claude/<you>/` | Written when a Claude session in the project ends |
| Database and logins | Supabase project | Dylan invites you to the Supabase organization |
| Live website | Vercel | Each push to GitHub deploys it (when the repo is public) |
| Keys and passwords | `.env.local` on your Mac | Private message only |

The session logs hold your prompts to Claude. Many hackathons ask teams to explain how they used AI, and these logs are the record.
