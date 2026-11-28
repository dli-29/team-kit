---
name: interview
description: Interview the user with AskUserQuestion until a project idea has no open questions, then write SPEC.md. Use at the start of a hackathon or new project, or when the user says "interview me", "grill me", "spec this", or "/interview".
---

# Interview

Goal: one shared, written picture of what to build before any code is written. Do not write code in this skill.

## 1. Get the seed

- Read `SPEC.md` in the project root if it exists, or use the idea passed as arguments.
- If there is no idea, ask for a 1-paragraph description and stop until it arrives.
- If this is a hackathon, ask for the rules URL, judging criteria, sponsor tracks, deadline, and team size. Read the rules page if a URL is given.

## 2. Ask in rounds

- Use AskUserQuestion. At most 4 questions per round, 2 to 4 options each, recommended option first with "(Recommended)".
- Ask only non-obvious questions. Do not ask what the code, the rules, or a normal default already settles.
- Each round, ask about the biggest open gap first. Cover these areas, in roughly this order:
  1. User and problem: who has the pain, how they handle it today.
  2. Winning demo: the 60-second moment that makes a judge say "wow".
  3. Core feature: the one loop that must work. Everything else is a bonus.
  4. Cut list: what we will not build.
  5. Stack: languages, frameworks, hosting, database. Prefer what the team already knows.
  6. Data and APIs: sources, sponsor APIs, rate limits, keys needed.
  7. Screens: each screen and its main action.
  8. Done criteria: how each feature is checked (command, test, or visible result).
  9. Risks: the parts most likely to fail, and the fallback for each.
  10. Judging fit: how the project scores on each judging criterion.
- After each round, show a short list of decisions made so far.
- Push back when an answer conflicts with an earlier one or with the deadline.

## 3. Score ambiguity after each round

The interviewer does not grade itself. After each round, spawn a separate subagent (model: haiku) with the seed idea plus all decisions so far, and this prompt:

> Score how clear these requirements are. For each dimension give a clarity from 0.0 (unclear) to 1.0 (fully clear) and one line naming the biggest gap.
> - goal: Is the goal specific and well-defined?
> - constraints: Are constraints and limitations specified (deadline, stack, APIs, team, rules)?
> - success: Are success criteria measurable (each feature has a check)?
> Reply with JSON only: {"goal":{"clarity":0.0,"gap":""},"constraints":{...},"success":{...}}

Compute: `ambiguity = 1 - (0.40 * goal + 0.30 * constraints + 0.30 * success)`.

Show one line after each round: `Ambiguity: 0.34 (goal 0.80, constraints 0.55, success 0.60). Biggest gap: <gap>`.

Ask the next round about the dimension with the lowest clarity first, using its gap line.

## 4. Stop

Stop only when both are true for 2 rounds in a row:
- ambiguity is 0.20 or lower, and
- goal is at least 0.75, constraints at least 0.65, success at least 0.70.

The user can stop early. If so, write the spec and list the low dimensions under "Open questions".

## 5. Write SPEC.md

Write `SPEC.md` in the project root with these sections:

```
# <Project name>
## Problem
## User
## Winning demo (60 s)
## Core feature
## Cut list
## Stack
## Data and APIs
## Screens
## Done criteria
## Risks and fallbacks
## Judging fit
## Open questions
```

Put the final ambiguity line at the top, under the title. Keep it under 150 lines. Then show a 5-line summary and suggest the next step: plan the build, or run `/long-running-agent` for a multi-session build.
