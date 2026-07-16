---
name: setup
description: >-
  First-run setup for foundry — interview the user and write foundry.config, and
  prepare the team's Linear taxonomy (type group, work-kind labels, state mapping).
  Use when the user says "set up foundry", "run foundry setup", "onboard foundry",
  "configure foundry", or "foundry first run"; and offer it automatically whenever
  foundry.config is missing or still holds <placeholders> — nothing else works until
  it's filled.
---

# foundry · setup

Write `foundry.config` at the product-repo root and prepare your team's Linear
taxonomy. Run first, once per repo (the config is gitignored; your data lives in Linear).

## 0. Prereqs — the enrich toolchain
`enrich` renders plans with Lavish and follows superpowers + ponytail, so ensure they're
present before the Linear steps:
- **Node/npx** — `node --version`. enrich runs `npx -y lavish-axi`; without Node that
  half can't run, so flag it.
- **Lavish** — if `~/.claude/skills/lavish` is absent, install it:
  `npx -y skills add kunchenguid/lavish-axi --skill lavish -g` (adds `/lavish`; enrich
  invokes the CLI directly regardless). Takes effect after a session restart.
- **superpowers + ponytail** — Claude Code plugins; foundry can't auto-install plugins,
  so if they're missing tell the user to `/plugin install` them.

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

## 8. Write it
Write `foundry.config` at the repo root (`KEY = value`); add `foundry.config` and
`.fire/` to the repo's `.gitignore` so they stay private. Read the values back to
confirm. Now they're ready: "capture a thought" creates the first issue.

Setup only configures — don't create issues here.
