---
name: list
description: >-
  The wide read of your Linear, in foundry's vocabulary — two scopes. `foundry` (default):
  your whole foundry set (issues carrying your auto-labels), grouped by pipeline stage.
  `backlog`: the raw Linear backlog — issues assigned to you or unassigned — a discovery
  surface to adopt into foundry via enrich. Use when the user says "list my foundry issues",
  "show the foundry backlog", "what's in my foundry", "show everything", "what's captured",
  or "list the backlog" / "what's unassigned". The overview `next` deliberately doesn't give.
---

# foundry · list

The wide read. `next` answers "what can I run **now**" (narrow, runnable-only); `list` shows
the whole set. Read-only — never create, enrich, or move issues here; just show + suggest.

## 1. Load config
Read `foundry.config` (repo root): `LINEAR_USER_ID`, `AUTO_LABELS`, `STATE_CAPTURED`,
`STATE_READY`, `STATE_FIRING`, `STATE_REVIEW`, `STATE_DONE`, `LANGUAGE`.

## 2. Pick scope
From the user's words; default **`foundry`**.
- **`foundry`** — your foundry set, grouped by stage.
- **`backlog`** — the raw Linear backlog to pull from.

## 3a. Scope `foundry` — inventory by stage
`list_issues` filtered to your foundry set: **issues carrying every `AUTO_LABELS`** (if
`AUTO_LABELS` is empty, fall back to `assignee=LINEAR_USER_ID`). Group by pipeline stage in
order — **Captured / Ready / Firing / Review / Done** — count per group; within a group sort by
estimate (smallest first). Per issue: identifier · title · Foundry Type (if any) · work kind
(if any) · estimate. The move each stage implies:
- **Captured** → `enrich` it.
- **Ready** → `fire` it (or ask `next` for the best one).
- **Firing** → resume / check its PR.
- **Review / Done** → informational.

## 3b. Scope `backlog` — discovery to adopt
`list_issues` where `assignee=LINEAR_USER_ID` **or** unassigned, **excluding** anything already
in your foundry set (already carries `AUTO_LABELS`) — those are the candidates to pull in. Group
**assigned to me** vs **unassigned**; per issue: identifier · title · state. The move for any of
them → **`enrich` to adopt** (enrich reassigns to you + stamps your labels).

## 4. Report
The grouped list, tight, with per-group counts. End with the single obvious next action given
what's on top (usually "enrich X" or "fire Y"). Don't act — hand to `/foundry:enrich`,
`/foundry:fire`, or `/foundry:next` on the user's go.

## Style
Dense, scannable, grouped. Counts per group. No prose padding.
