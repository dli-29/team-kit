---
name: new-hackathon
description: Start or join a team hackathon project made from the dli-29/hackathon-starter template (Next.js, Supabase, Vercel, Agentation). Use when the user says "new hackathon", "start a hackathon project", "join our hackathon project", "set up for <event>", or "/new-hackathon <name>".
---

# New or joined hackathon project

The user is new to the terminal. Run every command yourself.

## Pick the mode
Get the project name from the arguments. If there is none, ask for it in one short question. The repo name is the kebab-case name, and the folder is `~/Claude/<Name>/`.

Check whether the team repo exists: `gh repo view <owner>/<repo> --json name`. The owner is `dli-29` unless the user names another one.
- The repo exists: use "join" mode.
- The repo does not exist: use "new" mode. Only one person on the team does this.

If `~/Claude/<Name>/` already exists, stop and ask.

## New mode
1. Ask before this outward step: "Create the GitHub repo <owner>/<repo> from the team starter?"
2. `cd ~/Claude && gh repo create <owner>/<repo> --template dli-29/hackathon-starter --private --clone && mv <repo> "<Name>"`
3. In the new folder:
   - Set `"name"` in `package.json` to the repo name.
   - `npm install`
   - `npm run build` must pass.
   - Commit and push: `git add -A && git commit -qm "Start <Name> from hackathon starter" && git push -q`
4. Make the team note `~/Team Vault/Projects/<Name>/<Name>.md` with: event name, dates, team members, rules link and judging criteria. Ask for any that are unknown, in one AskUserQuestion round.
5. Print the invite commands for the teammates' GitHub usernames:
   `gh api -X PUT repos/<owner>/<repo>/collaborators/<username> -f permission=push`

## Join mode
1. `cd ~/Claude && gh repo clone <owner>/<repo> "<Name>"`
2. `cd "<Name>" && npm install && npm run build`
3. Ask the teammate who made the Supabase project for the values of `.env.local`. They send them in a private message. They never go on GitHub or in the vault.

## At the end
Tell the user to open a new terminal tab (cmux on a Mac, Git Bash in Windows Terminal on Windows) and paste: `cd ~/Claude/<Name> && claude`. In "new" mode the next step is `/interview` there.

Event checklist (show it short):
- Read the judging criteria and sponsor prizes.
- `/interview`, then plan.
- Call each sponsor API with real input in the first hour.
- Last 8 hours: demo polish, one wow feature, test inputs ready.
- Submit before the deadline.

Full playbook: `~/Team Vault/Notes/Hackathon playbook.md`.
