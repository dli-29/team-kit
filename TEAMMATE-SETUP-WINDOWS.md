# Teammate setup (Windows 11)

This guide puts a Windows 11 PC on the same Claude Code setup as the rest of the team. It takes about 45 minutes. Do it on a call with Dylan so he can help when something breaks. A Mac uses `TEAMMATE-SETUP.md` instead.

## How Windows differs from the Mac setup

| Mac | Windows |
|---|---|
| cmux | Windows Terminal with a Git Bash tab |
| Quill dictation | Windows voice typing: press Win+H in any app |
| Raycast | The Start menu search |
| Phone alerts | No alerts. They work only on a Mac |
| Supabase CLI | `npx supabase` inside the project |
| API key in the Mac Keychain | API key in an encrypted file that only your Windows account can read |

Everything else is the same: Claude Code, our plugins, our skills, our settings, Obsidian and the Team Vault.

## Before you start

- You do not need a Claude plan. Dylan sends you a Claude API key in a private message. The key bills Dylan for each use. Never share it, and never put it in code, in the vault or in a chat with Claude.
- Make a free GitHub account at github.com and send Dylan your username.
- Make an Obsidian account at obsidian.md, buy Obsidian Sync ($4 USD a month, billed yearly), and send Dylan the email for that account.
- Wait for Dylan's GitHub and Obsidian invites. Accept the GitHub ones at github.com/notifications.

## 1. Install Git and GitHub CLI

Open Windows Terminal (press the Windows key, type Terminal, press Enter). Paste this and press Enter:

```powershell
winget install --id Git.Git -e; winget install --id GitHub.cli -e
```

Click **Yes** when Windows asks if the app can make changes. Then close Windows Terminal and open it again.

## 2. Open a Git Bash tab

In Windows Terminal, click the down arrow next to the tab and pick **Git Bash**. Use a Git Bash tab for every command below and every time you start Claude.

To make Git Bash the default: open Settings (Ctrl+,), set **Default profile** to Git Bash, and click **Save**.

## 3. Log in to GitHub

```bash
gh auth login
```

Pick GitHub.com, then HTTPS, then Yes, then "Login with a web browser".

## 4. Get the Team Kit and run it

```bash
mkdir -p ~/Claude
gh repo clone dli-29/team-kit ~/Claude/"Team Kit"
bash ~/Claude/"Team Kit"/setup.sh
```

The script uses winget to install Node, Python, uv, jq, Obsidian and Claude Desktop. Then it installs Claude Code, RTK, Graphify, the Vercel CLI, our plugins, our skills and our settings. Click **Yes** each time Windows asks. It skips anything you already have, so it is safe to run again. It takes 10 to 20 minutes.

Near the end it asks for your API key. Paste it with a right-click or Ctrl+Shift+V, then press Enter. Nothing shows while you paste.

At the end it prints a check list. Some lines say MISS until you finish steps 5 and 6. If many lines say MISS, close Windows Terminal, open a new Git Bash tab and run the script again.

## 5. Start Claude Code

In a Git Bash tab, paste:

```bash
cd ~/Claude && claude
```

Claude uses your API key, so you do not log in. If it asks setup questions (theme, trust this folder), pick the first option. Then type this to Claude, with your own details:

> Fill in the "About me" part of my CLAUDE.md. I am <name>, in grade <grade> at <school>. I am good at <skills>.

Optional: Claude Desktop needs a free account at claude.ai. Connectors (Gmail, Google Drive, Canva) work there. Claude Code does not get connectors when it uses an API key.

## 6. Join the Team Vault

1. Open Obsidian. Click "Open folder as vault" and pick `C:\Users\<your name>\Team Vault`. The setup script made this folder.
2. Open Settings, then Sync. Log in if it asks.
3. Next to "Remote vault", click **Choose**. Find "Team Vault" (it shows after Dylan invites you) and click **Connect**. Then start syncing.
4. Wait until the notes appear. Claude now reads the same notes as the rest of the team.

Do not put the Team Vault in OneDrive. Two sync services on one vault make conflict copies.

## 7. Check your setup

```bash
bash ~/Claude/"Team Kit"/setup.sh --check
```

Every line must say OK. The phone alerts line says NOTE on Windows, and that is fine. If a line says MISS, it also says what to do. Fix it and run the check again.

If Claude says your key is wrong or stopped working, ask Dylan for a new key and run `bash ~/Claude/"Team Kit"/setup.sh --api-key`.

## 8. Join the project

When the project repo exists, open a Git Bash tab and run `cd ~/Claude && claude`. Then type:

```
/new-hackathon <Project Name>
```

Claude clones the team repo, installs it and checks that it builds. Ask the teammate who owns the Supabase project for the `.env.local` values in a private message. Never put them on GitHub or in the vault.

The rest of the team workflow is the same as on a Mac. See "How the team stays in sync" in `TEAMMATE-SETUP.md`.
