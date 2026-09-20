---
name: next
description: >-
  Answer "what can I work on now?" honestly — surface your ready, unblocked Linear
  issues (quick first), what's mid-flight and resumable, what's blocked and why, and a
  conflict-free parallel batch. Use when the user asks "what now?", "what can I finish
  in 30 minutes?", "what's ready?", "what am I mid-way through?", "give me N I can run
  at once", or "what's blocked?". foundry's pull side.
---

# foundry · next

Only offer work that's actually runnable — ready **and** unblocked. This is act, not
capture; don't create issues here.

## 1. Load config
Read `foundry.config` (repo root): `LINEAR_USER_ID`, `STATE_READY`, `STATE_FIRING`, `STATE_DONE`, `LANGUAGE`.

## 2. Runnable now
`list_issues` assignee=`LINEAR_USER_ID`, state=`STATE_READY`. **Drop any with an open
`blocked-by` relation whose blocker isn't `STATE_DONE`** — blocked work is never
offered. Sort by Linear estimate (smallest first).
- Time budget ("30 min") → keep only the smallest.
Offer the single best next step; on the user's go, hand to `/foundry:fire`.

## 3. Mid-flight (resumable)
`list_issues` assignee=`LINEAR_USER_ID`, state=`STATE_FIRING`. Linear only knows it was
fired — the session is the truth. Read it:

```
claude agents --json
```

Machine-wide, so keep only rows whose `cwd` sits under this repo's `.claude/worktrees/`,
and match `name` to the slug fire launched it with (`HIS-123` → `his-123`). Report each
issue by its row's `state`:
- `working` — still building. Leave it.
- `blocked` — **waiting on your input.** Lead with these; they are the ones costing time.
- `done` — finished. Check the PR, move the issue on.
- **no row** — the session is gone (reboot, stopped) but the worktree is not. Recover:
  `cd <repo>/.claude/worktrees/<slug> && claude --continue`.

To attach: `←` on an empty prompt for agent view, or `claude attach <id>`. Don't read
`claude logs <id>` — raw ANSI screen capture, huge.

`STATE_FIRING` with no session and no PR = stalled. Say so plainly.

## 4. Blocked (why)
`STATE_READY` issues that DO have open blockers → show what each waits on, so nothing
looks stuck for no reason.

## 5. Parallel batch (on request)
"give me N at once": from the runnable set, greedily pick issues whose `Touches:`
footprints (written by enrich) are mutually **disjoint**; quick-first; up to N. Hold
back overlaps ("footprint clashes with X") and unknown-footprint ones (offer to enrich
them to earn a footprint). Disjoint footprints → fire into separate worktrees, merge
back cleanly.

## Style
Tight. One best step, or the batch. Apply the dependency gate everywhere.
