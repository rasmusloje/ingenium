---
name: investigate
description: >-
  Find the root cause of something the user sees — a bug, odd behaviour, wrong data, a
  failing or slow path — before anything is planned: reproduce, narrow, prove the cause
  with evidence; changes no code. Works on a Linear issue or on a raw symptom with no
  issue (one is filed only if there's something to fix). Use when the user says
  "investigate ISSUE", "why does X happen", "find the root cause", "what's causing
  this", "look into this", "debug this". Danish: "undersøg ISSUE", "hvorfor sker det
  her", "find årsagen", "hvad er galt med X", "kig lige på det her". Optional, between
  capture and enrich; how it should look or be built → explore; the fix plan → enrich.
---

# ingenium · investigate

Capture → **investigate** (optional) → enrich → fire. Find out *why* before anyone plans a
fix — enrich then plans against the cause, not the symptom. Explore looks forward (how
should it be); investigate looks back (why is it like this).

## 1. Load config & the subject
`ingenium.config` (repo root): `LANGUAGE`, optional `GATHER_MODEL`; reply in the user's
language (fall back to `LANGUAGE`). Two ways to call it:
- **An issue, optionally + text** — `get_issue`. Works on any issue and changes no state
  or labels. The text is the angle: what was just seen, a suspicion to check, where to
  look — it steers, the issue is the context.
- **Text only** — a raw symptom, no issue, and none is created up front: the outcome
  decides whether there's anything to file (§6).

ingenium runs INSIDE the product repo, so read the code **directly**. **Change nothing in
it** — no fix, no test file, no commit; a throwaway script lives outside the repo. The
fix is `fire`'s job.

## 2. Pin the symptom
One line each: what's seen · what was expected · where (screen, endpoint, job, data) ·
since when / how often. Take it from the issue, the repo and the data first; ask only
what can't be read — at most 3 questions.

## 3. Reproduce
The cheapest way that shows it: an existing test, a command, `/run` the app, a read-only
query, the logs. Data rules are enrich's: SELECT/describe only, a replica/non-prod if
there's a choice, only aggregates or shapes in Linear and the chat — never personal data.
Write the repro down as exact steps + the observed output. Can't reproduce → say what was
tried and carry on from the evidence, but the verdict can't be `proven`.

## 4. Narrow to the cause
Hypotheses, cheapest check first — each confirmed or ruled out by evidence, never by
plausibility:
- **what changed** — `git log` on the files in the path, the PRs of recently Done issues;
  it used to work → the commit that changed it;
- **the code path** — from where the symptom shows, back to where the wrong value or
  state is created;
- **the data** — does the bad shape actually occur, how often, since when.

Keep asking why until the answer is something a change would fix — where it shows is
rarely where it starts. The cause must explain **every** part of the symptom (why only
sometimes, why only these rows); a part left unexplained → still narrowing. Broad
reading → subagents, on `GATHER_MODEL` (the Agent tool's `model`; empty or absent → this
session's) — they fetch, the narrowing stays here. Stop when it's proven or the cheap
checks are spent: `unknown` is a valid result — name the one check that would settle it.

## 5. Verdict
- **Defect** — the root cause with `file:line` and the evidence. Confidence: `proven`
  (reproduced, and the cause accounts for it) · `likely` (the evidence fits; not
  reproduced, or an alternative isn't ruled out — name it).
- **Not a defect** — works as designed; if what the user wants is a change, say so (it's
  an Idea).
- **Already fixed** — the commit / PR, and whether it's deployed.
- **Unknown** — what was ruled out, what would settle it.

More than one thing going on → a verdict for each.

## 6. Save
**On an issue** — at the top of the description `**Root cause:** <one line> (<confidence>)`,
and a `## Investigation` section: symptom · repro steps · cause with `file:line` ·
evidence · ruled out · fix direction in one line (a direction, not a plan — `propose`
pitches it, `enrich` plans it). Any other verdict → the same section with that verdict and no `**Root cause:**`
line. Keep state and labels; never close or move the issue without a go.

**No issue** — the findings go in the chat. A defect (or a change worth making) → offer
to file it: one yes runs `/ingenium:capture` (Observation, `**Source:** ingenium
investigate`), then saves as above on the new issue. Nothing to fix → nothing is filed.

Several things → one issue each.

## 7. Report
Verdict, cause, confidence and evidence, one line each; what's still open. Next is
`/ingenium:enrich` (or `/ingenium:propose` first, to pitch the fix and weigh it), which
plans the fix on this cause — don't start it without a go.
