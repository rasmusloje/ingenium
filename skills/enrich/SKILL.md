---
name: enrich
description: >-
  Turn a Linear issue into a fireable spec — a foundry capture (Idea/Observation/
  Feedback) OR any existing issue you point it at, even one you didn't capture — decide
  what it becomes (Feature/Bug/Improvement), build the plan with superpowers, trim it
  with ponytail, review it visually with Lavish, save the plan back to Linear, then move
  it to Ready. Use when the user says "enrich ISSUE", "spec this", "plan this out",
  "scope ISSUE", "make the plan for ISSUE", or "get ISSUE ready to fire".
---

# foundry · enrich

A raw captured issue → a signed-off spec → moved to Ready, so `fire` can run it. This
is where a thought **turns into** a Feature / Bug / Improvement.

## 1. Load config & the issue
`foundry.config` (at the repo root): `LINEAR_USER_ID`, `AUTO_LABELS`, `WORK_KINDS`, `STATE_CAPTURED`,
`STATE_READY`, `LANGUAGE`. `get_issue`. Two entry paths — detect which:
- **A foundry capture** — in `STATE_CAPTURED` with an input `Foundry Type`. **Keep the Foundry
  Type** — it's the origin (a shipped Bug still shows it came from an Observation you made).
- **An existing issue you didn't capture** (any state, no Foundry Type) — **adopt** it: don't
  force a Foundry Type (it has no foundry origin — leave it blank); reassign to `LINEAR_USER_ID`
  and stamp `AUTO_LABELS` (this is what folds it into your foundry set, so `list`/`next` see it) —
  confirm the reassign first if it's currently someone else's.

foundry runs INSIDE the product repo, so read the relevant code **directly** — no `--add-dir`,
no guessing.

## 2. Decide what it turns into (work kind)
One of `WORK_KINDS`. If it genuinely splits, fan out: keep this issue as the **parent**
(Foundry Type preserved), create linked **sub-issues** (`save_issue` with a parent), each with
its own work kind, and set **blocked-by** relations for real ordering. Default: a single
issue that evolves — split only when it's real.

## 3. Brainstorm → plan  (superpowers)
**brainstorming** to pin intent/requirements, then **writing-plans** for a real plan
(red/green TDD, YAGNI, DRY), grounded in the actual repo code.

## 4. Trim  (ponytail)
Cut speculative scope; prefer stdlib / native / an already-installed dep over new code;
collapse to the laziest version that still meets the intent. Trim BEFORE the human
review, so no annotation is spent on scope that's about to be cut.

## 5. Review & annotate  (Lavish)
Render the trimmed plan as an HTML artifact and open it with `npx -y lavish-axi
<plan.html>`; the user pinpoint-annotates and sends feedback. Loop until sign-off. The
human gate before any code runs.

## 6. Save the result to Linear (not just the local HTML)
The Lavish HTML is local/transient — the **source of truth lives in Linear**:
- Flatten the signed-off plan to **markdown** and write it into the issue (description,
  or a linked Linear document; keep mermaid as fenced blocks).
- Add acceptance criteria; for a fan-out, each sub-issue's **scope boundary** (owns /
  doesn't / shared contract: DTOs, endpoints, tables).
- Record a `**Touches:** <repo-relative paths/dirs>` line from the code you read — this
  is what `next` uses to build conflict-free parallel batches.
- Set the Linear **estimate** (effort) if the team uses it.
- Apply the `WORK_KINDS` label(s); keep the input `Foundry Type` if it had one; move to
  `STATE_READY` (Todo) — from wherever it is, but **don't drag it backward** if it's already
  past Ready. For an adopted issue, confirm it's assigned to you + carries `AUTO_LABELS`.

## 7. Report
Ready to fire, its work kind, estimate, footprint, and (if split) the sub-issues + their
order. Do **not** launch — that's `/foundry:fire`, and only on an explicit go.
