---
name: batch
description: >-
  Enrich SEVERAL Linear issues in one sitting and fire them in parallel — ingenium
  researches and drafts every plan itself, asks only the human-gated questions for all
  of them in one round, one visual page to sign off, then fires the approved,
  conflict-free set. Use when the user says "batch enrich", "enrich these 5", "bundle",
  "prepare a batch", "enrich N easy ones", "planning session". Danish: "tag en batch",
  "gør 5 klar", "berig flere på én gang", "planlægningssession". One issue → enrich.
---

# ingenium · batch

Many issues → prepared in one sitting → fired in parallel. The user's time goes only to
decisions; everything else happens without them.

## 1. Pick the issues
`ingenium.config` missing or holding `<placeholders>` → `/ingenium:setup` first, and stop.
Reply in the user's language (fall back to `LANGUAGE`).
Explicit identifiers → those. A number ("batch 5") → the N easiest `STATE_CAPTURED`
issues in your ingenium set (carrying every `AUTO_LABELS`; none configured → assigned to
`LINEAR_USER_ID`; smallest, clearest intent — same read as `morning` §6). Captures with an unanswered `ingenium question:` belong here:
the round is where they get answered. Default 5. Show the picked list in one line and
go — don't wait for a yes.

## 2. Research + draft — autonomous, in parallel
One subagent per issue, all at once. Each runs `/ingenium:enrich` steps 1–5 for its issue
(load, work kind, read code + data, decide everything non-gated, draft the plan, trim,
cross-check). A subagent can't talk to the user, so it **never asks and never writes to
Linear** — anything enrich would stop for comes back as a question instead:
- the draft plan (`### Task N`, **Decided** list, acceptance criteria, `Touches:`, Docs);
- its **human-gated questions** (UI, data model, security, system design, no test
  runner), each with a recommended answer — or none;
- **needs-you items**, each with a recommendation: take over an issue that's someone
  else's (enrich §1); UI or approach still open with no design → explore first, or
  decide it here; a Bug whose cause isn't proven → investigate first, or plan on the
  assumed cause (enrich §3); the spec too uncertain to draft → `/grilling` or
  `/domain-modeling` first (enrich §3); genuinely two issues → the split; no value
  anyone can state → drop (enrich §3).

## 3. One grilling round for all
All the gated questions and needs-you items in one message, grouped by issue, numbered
`HIS-12.1`, `HIS-12.2` … so the user can answer tersely ("all recommended except 12.2 →
…"). An issue sent to explore, investigate or a grilling round leaves the batch for
now; say so.
Issues with **no** questions skip this and follow enrich's autopilot path. Follow-ups
only where an answer opens a new gated question.

## 4. One visual page
One Artifact for the batch: a section per issue, built as enrich §6 (mockups,
implementation, **Decided** table), with a sign-off line per section. Autopilot issues
appear as a compact row ("no decisions needed — firing"). Revise from comments,
republish to the same URL, until each issue is signed off or dropped.

## 5. Save + fire
An approved split → create the sub-issues first (enrich §2 — the subagents didn't
write), each with its share of the plan. Then save **every signed-off issue and every
no-question issue** with enrich §7 (plan to Linear, labels, `STATE_READY`); the
no-question ones also get enrich §Autopilot's `**Autopilot:**` line — without it they'd
never reach Ready and fire would refuse them.
Then fire — **signing off in a batch is the go**, no second confirmation. Walk the
saved issues smallest first:
- its `Touches:` clashes with nothing in flight (fire §1) and nothing fired earlier in
  this walk → `/ingenium:fire`, one launch after another (fire §Parallel);
- it clashes → don't fire it; set it `blocked-by` the one issue it clashes with that is
  already in flight or was fired in this walk — always an earlier one, so two issues
  never block each other. `next` and `morning` offer it once that one is Done.

## 6. Report
One table: issue · work kind · fired / blocked by X / explore first / investigate first / grill first / dropped. No
watch runs here: the control tab (`/ingenium:watch`) follows the fired ones — none open →
`next` shows them.
