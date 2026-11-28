---
name: long-running-agent
description: Turn SPEC.md into a task list (claude-task.json) and work through it task by task across many hours or sessions, with a real check before each task is marked done. Use after /interview for a build longer than one session, or when the user says "set up the task list", "continue the task list", or "keep going until done".
---

# Long-running agent

Files in the project root:
- `SPEC.md`: what to build. Source of truth. Do not change it without asking.
- `claude-task.json`: the task list.
- `progress.md`: a log, newest entry at the bottom.

## Mode A: setup (no claude-task.json yet)

1. Read `SPEC.md`. If it is missing, tell the user to run `/interview` first and stop.
2. Split the work into phases, then into tasks of about 1 hour or less each.
3. Put demo-critical tasks first. Each task lists the tasks it depends on.
4. Give every task a `verify` field: a command to run or an exact visible result to check.
5. Write `claude-task.json` in this shape:

```json
{
  "project": "name",
  "phases": [
    {
      "id": "P1",
      "name": "Core loop",
      "tasks": [
        {
          "id": "P1.1",
          "title": "Upload a PDF and show its text",
          "steps": ["...", "..."],
          "dependsOn": [],
          "verify": "npm test -- upload && open http://localhost:3000 and see the extracted text",
          "passes": false,
          "attempts": 0,
          "notes": ""
        }
      ]
    }
  ]
}
```

6. Create `progress.md` with a one-line header. Show the task count per phase and ask the user to approve before Mode B.

## Mode B: run ("continue the task list")

Loop:
1. Read `claude-task.json`, the last 30 lines of `progress.md`, and the parts of `SPEC.md` the task needs.
2. Pick the first task with `"passes": false` whose dependencies all pass.
3. Build it.
4. Check it:
   - Run the `verify` command.
   - For UI tasks, give the check to a separate subagent with Playwright. The agent that built the task does not mark its own UI work as passed.
5. Only when the check passes: set `"passes": true`, commit with message `task <id>: <title>`.
6. If the check fails: add 1 to `attempts`, write the failure in `notes`, and try again. After 3 failed attempts, mark the task `"blocked": true` and move on.
7. Add 2 to 4 lines to `progress.md`: task id, what changed, check result, next task.

Stop and report when:
- all tasks pass, or
- a task needs a decision from the user, or
- context use is above about 60%. Write `progress.md` first, then tell the user to start a new session and say "continue the task list".

## Rules

- Never change a `verify` field to make a task pass.
- Never set `"passes": true` without running the check in this session.
- Do not add features that are not in `SPEC.md`. Put ideas in `progress.md` under "Ideas".
