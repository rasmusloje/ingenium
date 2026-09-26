---
name: setup
description: >-
  First-run setup for foundry — interview the user, write foundry.config, prepare the
  team's Linear taxonomy (type group, work-kind labels, state mapping). Use when the
  user says "set up foundry", "configure foundry", "foundry first run". Danish: "sæt
  foundry op", "konfigurer foundry". Offer it automatically whenever foundry.config is
  missing or still holds <placeholders> — nothing else works until it's filled.
---

# foundry · setup

Write `foundry.config` at the product-repo root and prepare your team's Linear
taxonomy. Run first, once per repo (the config is gitignored; your data lives in Linear).

## 0. Prereqs — the enrich toolchain
Recommended, not required: mattpocock-skills (grilling, domain-modeling) sharpen
enrich's interview, and ponytail keeps enrich's trim and fire's builds lean. foundry
works without them — enrich §3 spells out the method — so if they're missing, mention
`/plugin install` once and carry on. Required: `git`, `gh` (logged in: `gh auth status`),
`python3` (check it runs — `python3 -c 1` — Windows' Store stub exists but doesn't) and
the Linear MCP; stop and say which is missing.

## 1. Team
`list_teams`. One → use it; several → ask which team foundry captures into. Store
`LINEAR_TEAM_ID`.

## 2. Your Linear identity (self-assign)
Ask for the Linear login — email or name; it may differ from the agent-harness login,
so don't assume. `list_users`, confirm the match. Store `LINEAR_USER` and the resolved
`LINEAR_USER_ID`. Every foundry issue is assigned to this id.

## 3. Auto-labels (ownership)
Ask which labels to stamp on ALL foundry issues — usually one personal tag (e.g.
`@rasmus`); "none" is allowed. Resolve each via `list_issue_labels`; create missing
ones (`create_issue_label`, team scope) after confirming. Store `AUTO_LABELS`.

## 4. Foundry Type group — what a thought IS
Offer a mutually-exclusive input-type group. Default members: `Idea`, `Observation`,
`Feedback`. Create idempotently:
- group: `create_issue_label(name="Foundry Type", isGroup=true, teamId=…)` if absent;
- members: `create_issue_label(name=<t>, parent="Foundry Type", teamId=…, color=…)`.
Store the members in `TYPES`.

## 5. Work kinds — what it turns INTO
What an item becomes at enrich. Reuse existing team labels — default `Bug`, `Feature`,
`Improvement` (check `list_issue_labels` first; create only what's missing, with
confirmation). Store `WORK_KINDS`.

## 6. State mapping — the pipeline stages
`list_issue_statuses` for the team. Show them; confirm which state means each stage,
and store each by name:
- `STATE_CAPTURED` — capture lands here (e.g. Backlog)
- `STATE_READY`    — enriched & fireable (e.g. Todo)
- `STATE_FIRING`   — session launched (e.g. In Progress)
- `STATE_REVIEW`   — PR open (e.g. In Review)
- `STATE_DONE`     — merged (e.g. Done)

## 7. Language
Ask the reply `LANGUAGE`. No product-repo path is needed — foundry runs inside the
repo, and the launcher derives it from git.

## 8. Autopilot — an explicit opt-in
Ask: may `morning` enrich **and fire** no-think captures on its own, and how many per
morning? Explain it in two lines: only issues with no UI / data-model / security /
system-design question qualify, the PR is still the user's gate, and each miss shrinks
the budget for 14 days. Recommend `0` (off) for a new repo and raising it once the
user trusts the reviews. Store `AUTOPILOT_MAX`; `DUE_SOON_DAYS` stays at its default (3)
unless they ask.

Then one line: `morning`'s checks can be tuned per repo in `.claude/foundry-morning.md`
(`## Verify with` / `## Also check` / `## Skip`) — offer to write it now if the user
names where errors and data live (error tracker, read-only DB, CI).

## 9. Write it
Write `foundry.config` at the repo root (`KEY = value`); add `foundry.config`, `.fire/`
and `.claude/worktrees/` to the repo's `.gitignore` so they stay private and fired
worktrees never show up as untracked files. Read the values back to
confirm. Now they're ready: "capture a thought" creates the first issue.

Setup only configures — don't create issues here.
