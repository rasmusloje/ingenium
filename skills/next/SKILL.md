---
name: next
description: >-
  Answer "what can I do right now?" — your ready, unblocked issues (quick first), what's
  mid-flight and resumable, what's blocked and why, and a conflict-free parallel batch.
  Use when the user asks "what now?", "what can I finish in 30 minutes?", "what's
  ready?", "what am I mid-way through?", "give me N I can run at once", "what's
  blocked?". Danish: "hvad nu?", "hvad kan jeg lave nu", "hvad er klar", "hvad er i
  gang", "hvad er blokeret". The start-of-day overview → morning; everything → list.
---

# ingenium · next

Only offer work that's actually runnable — ready **and** unblocked. This is act, not
capture; don't create issues here.

## 1. Load config
Read `ingenium.config` (repo root): `LINEAR_USER_ID`, `AUTO_LABELS`, `STATE_READY`,
`STATE_FIRING`, `STATE_REVIEW`, `STATE_DONE`, `LANGUAGE`. Missing or holding
`<placeholders>` → `/ingenium:setup` first, and stop. Reply in the user's language (fall
back to `LANGUAGE`).
**Your ingenium set** = issues carrying every `AUTO_LABELS` (none configured → assigned to
`LINEAR_USER_ID`) — the same set `list` shows.

## 2. Runnable now
Your ingenium set in `STATE_READY`. **Drop any with an open `blocked-by` relation whose
blocker isn't `STATE_DONE`** — blocked work is never offered — and any split parent (its
sub-issues are the work). One whose `Touches:` clashes with work in flight (fire §1) →
offer it as "clashes with HIS-x — wait, or fire anyway?". Sort by Linear estimate
(smallest first).
- Time budget ("30 min") → keep only the smallest.
Offer the single best next step; on the user's go, hand to `/ingenium:fire`.

## 3. Mid-flight (resumable)
Your ingenium set in `STATE_FIRING` / `STATE_REVIEW`. Linear only knows it was fired — the
session and its PR are the truth. Read it:

```
claude agents --json
```

Machine-wide, so match as fire §Send it work does: `kind` = `background` and `cwd`
ending in this repo's `.claude/worktrees/<slug>` (`HIS-123` → `his-123`) — or, for a
session that blocked or died before it reached its worktree, `cwd` = the repo root and
`name` = `<slug>`. That one has a row: it is blocked or failed, not gone.
`.fire/<slug>.here` exists → a **foreground build** in the user's own tab (fire §Here):
report it as "foreground (own tab)", with its PR if it has one — never message or
relaunch it. Otherwise the PR comes first (never a fork's, and only the user's own
verdicts count: fire §5, *Whose words count*): open, with no `ingenium review:` verdict for
its current head → run fire §5's *Independent review* now, whatever the session's state;
latest verdict `pass` for the current head and CI green → report it ready to merge, also
when the session is `blocked` or `done`. Then each issue by its row's `state`:
- `working` — still building. Leave it.
- `blocked` — **waiting on your input.** Lead with these; they are the ones costing time.
- `done` — finished. Check its PR:
  - open → run fire §5's *Fix loop* first (the verdicts on the PR decide); behind
    base or `DIRTY` → send fire's *Update against base*. Then report the link, `risk:`
    label and latest verdict.
  - merged → `morning` closes it, or do it now: issue to `STATE_DONE` +
    `ingenium-launch -Name <slug> -Cleanup` (Bash tool, never PowerShell).
  - closed, not merged → the user's call (fire §Relaunch 3).
  - no PR → it stopped short: fire §5's *done without a PR*.
- **no row**, or `failed` — the session is gone (reboot, stopped, crashed) but the
  worktree isn't → fire §Relaunch, on the user's go.

To attach: `←` on an empty prompt for agent view, or `claude attach <id>`. Don't read
`claude logs <id>` — raw ANSI screen capture, huge. `/ingenium:watch` in a second tab
runs this sweep continuously and keeps one board of it.

`STATE_FIRING` with no session, no worktree and no PR = stalled. Say so plainly and offer
fire §Relaunch 2 — unless `.fire/<slug>.stack` exists: then it is **queued** stacked
(fire §Stacked) — report "queued on <PARENT-ID>", and launch it if its parent's PR is open.
An issue in a stack (fire §Stacked: its own marker, or one naming it as `parent=`) → fire
§Stacked's *Keeping it current*, not the behind-base check.

## 4. Blocked (why)
`STATE_READY` issues that DO have open blockers → show what each waits on, so nothing
looks stuck for no reason. Exactly one open blocker, already in flight, with no stacked
child yet → offer "fire it stacked on <PARENT-ID>?" (fire §Stacked) — on the go, fire it.

## 5. Parallel batch (on request)
"give me N at once": from the runnable set, greedily pick issues whose `Touches:`
footprints (written by enrich) are mutually **disjoint** and clash with nothing in
flight; quick-first; up to N. Hold back overlaps ("footprint clashes with X") and
unknown-footprint ones (offer to enrich them to earn a footprint). On the go, fire them
one launch after another (fire §Parallel) — separate worktrees, clean merges.

## Style
Tight. One best step, or the batch. Apply the dependency gate everywhere.
