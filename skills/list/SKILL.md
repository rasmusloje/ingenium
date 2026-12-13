---
name: list
description: >-
  The wide read of your Linear in ingenium's vocabulary — `ingenium` (default): your whole
  ingenium set grouped by pipeline stage; `backlog`: the raw backlog (yours + unassigned)
  to adopt via enrich. Use when the user says "list my ingenium issues", "show
  everything", "what's captured", "list the backlog", "what's unassigned". Danish: "vis
  alt", "vis min backlog", "hvad har jeg liggende", "hvad er ikke tildelt". Only what's
  runnable now → next; the issues about one topic → find; the day's brief → morning.
---

# ingenium · list

The wide read. `next` answers "what can I run **now**" (narrow, runnable-only); `list` shows
the whole set. Read-only — never create, enrich, or move issues here; just show + suggest.

## 1. Load config
Read `ingenium.config` (repo root): `LINEAR_TEAM_ID`, `LINEAR_USER_ID`, `AUTO_LABELS`,
`STATE_CAPTURED`, `STATE_READY`, `STATE_FIRING`, `STATE_REVIEW`, `STATE_DONE`, `LANGUAGE`.
Missing or holding `<placeholders>` → `/ingenium:setup` first, and stop. Reply in the
user's language (fall back to `LANGUAGE`).

Optional, both default **false** when absent:
- `LIST_INCLUDE_ASSIGNED_TO_ME` — widen the main set to everything assigned to you.
- `LIST_CYCLE_UNASSIGNED_TABLE` — add the unclaimed-cycle-work table (§3c).

## 2. Pick scope
From the user's words; default **`ingenium`**.
- **`ingenium`** — your ingenium set, grouped by stage.
- **`backlog`** — the raw Linear backlog to pull from.

## 3a. Scope `ingenium` — inventory by stage
`list_issues` filtered to your ingenium set: **issues carrying every `AUTO_LABELS`** (if
`AUTO_LABELS` is empty, fall back to `assignee=LINEAR_USER_ID`). If
`LIST_INCLUDE_ASSIGNED_TO_ME` is true, run a second `list_issues` with
`assignee=LINEAR_USER_ID` and **union** it in, de-duped by identifier; mark rows that came in
only via assignment (no `AUTO_LABELS`) so it's obvious they're outside ingenium and `enrich`
would adopt them.

Group by pipeline stage in order — **Captured / Ready / Firing / Review / Done** — count per
group; within a group sort by estimate (smallest first). Per issue: identifier · title ·
Ingenium Type (if any) · work kind (if any) · estimate. The move each stage implies:
- **Captured** → `enrich` it — optionally `explore` it first if UI/UX or the approach is
  still open (no `**Design:**` link yet), `investigate` it first if something's broken
  and the cause is unknown (no `**Root cause:**` line yet), or `propose` it first if the
  value or what to do is unclear (`**Value:** open`, no `**Proposal:**` yet).
- **Ready** → `fire` it (or ask `next` for the best one).
- **Firing** → attach in agent view (`claude agents --json` for live state) / check its PR.
- **Review / Done** → informational. **Done** (and Canceled) are a **count only**, never a
  row list — with `LIST_INCLUDE_ASSIGNED_TO_ME` on, the closed set is years deep.

## 3b. Scope `backlog` — discovery to adopt
`list_issues` where `assignee=LINEAR_USER_ID` **or** unassigned, **excluding** anything already
in your ingenium set (already carries `AUTO_LABELS`) — those are the candidates to pull in. Group
**assigned to me** vs **unassigned**; per issue: identifier · title · state. The move for any of
them → **`enrich` to adopt** (enrich reassigns to you + stamps your labels).

## 3c. Unclaimed cycle work — only when `LIST_CYCLE_UNASSIGNED_TABLE` is true
Scope `ingenium` only, and **its own table below the stage groups** — never merged into them.
`list_cycles` (`team=LINEAR_TEAM_ID`) → the active cycle; then `list_issues` with that
`cycle` and `assignee=null`. Per issue: identifier · title · state · estimate. These are up for
grabs, not yours yet: the move is **claim + `enrich`**. Skip the table silently if the team has
no active cycle.

## 4. Report
The grouped list, tight, with per-group counts. End with the single obvious next action given
what's on top (usually "enrich X" or "fire Y"). Don't act — hand to `/ingenium:enrich`,
`/ingenium:fire`, or `/ingenium:next` on the user's go.

## Style
Dense, scannable, grouped. Counts per group. No prose padding.
