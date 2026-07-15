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
`list_issues` assignee=`LINEAR_USER_ID`, state=`STATE_FIRING`. Each has a worktree
(branch `worktree-<slug>`) — offer to resume (`fire -Resume`) or check its PR.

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
