---
name: enrich
description: >-
  Turn ONE Linear issue into a fireable spec — an ingenium capture or any existing issue —
  pin who gains what (no value → drop, not a plan), decide what it becomes
  (Feature/Bug/Improvement), grill only the human-gated decisions
  (UI, data model, security, system design), plan it, trim it, cross-check it, review it
  as a visual HTML plan, save it to Linear, move it to Ready. Use when the user says
  "enrich ISSUE", "spec this", "plan this out", "scope ISSUE", "get ISSUE ready to
  fire". Danish: "berig ISSUE", "lav en plan for ISSUE", "gør den klar", "spec den".
  Several issues at once → batch.
---

# ingenium · enrich

A raw captured issue → a signed-off spec → moved to Ready, so `fire` can run it. This
is where a thought **turns into** a Feature / Bug / Improvement.

## 1. Load config & the issue
`ingenium.config` (at the repo root): `LINEAR_USER_ID`, `AUTO_LABELS`, `WORK_KINDS`, `STATE_CAPTURED`,
`STATE_READY`, `LANGUAGE`; optional `GATHER_MODEL`. Missing or holding `<placeholders>` →
`/ingenium:setup` first, and stop. Reply in the user's language (fall back to `LANGUAGE`). `get_issue`. Two entry
paths — detect which:
- **An ingenium capture** — in `STATE_CAPTURED` with an input `Ingenium Type`. **Keep the Ingenium
  Type** — it's the origin (a shipped Bug still shows it came from an Observation you made).
- **An existing issue you didn't capture** (any state, no Ingenium Type) — **adopt** it: don't
  force an Ingenium Type (it has no ingenium origin — leave it blank); reassign to `LINEAR_USER_ID`
  and stamp `AUTO_LABELS` (this is what folds it into your ingenium set, so `list`/`next` see it) —
  confirm the reassign first if it's currently someone else's.

ingenium runs INSIDE the product repo, so read the relevant code **directly** — no `--add-dir`,
no guessing.

## 2. Decide what it turns into (work kind)
One of `WORK_KINDS`. If it genuinely splits, fan out: keep this issue as the **parent**
(Ingenium Type preserved), create linked **sub-issues** (`save_issue` with a parent), each with
its own work kind, and set **blocked-by** relations for real ordering. Default: a single
issue that evolves — split only when it's real.

## 3. Grill → plan
**Value first.** A `**Value:**` line (capture §4) settles who gains what. Missing →
infer it: unmistakable (a reproduced bug: broken → works, for whoever hits it) → write
it yourself as a **Decided** entry; anything less, or `open` → it is the first gated
question, before any other, with your inference recommended. Nobody can state a value →
recommend **drop** instead of a plan; on a yes, comment `ingenium: dropped — no value
<date>` and move it to the team's canceled state; stop. Maintainer-only work counts only
through an effect the user would notice.
Read what shapes the answers first: the code it touches, and `CONTEXT.md` (or
`CONTEXT-MAP.md`) and `docs/adr/` if they exist. A `**Design:**` link in the description →
read that canvas too (Artifact `read`); its chosen journeys, screens and approach are
settled, so grill only what's left. UI/UX or the approach still open and no design yet →
mention `/ingenium:explore` once as an option; it's optional, so never block on it.
A `**Root cause:**` line → read its `## Investigation`; the cause is settled — plan the
fix for that cause, and its repro becomes the first task's failing test. A
`**Proposal:**` line → read its `## Proposal`; its problem, value and approach are
settled — plan that approach, within its appetite. A **Bug** with no `**Root cause:**`
whose cause the code you read doesn't prove → that is a gated question:
`/ingenium:investigate` first — recommended — or plan on the stated guess, recorded as
`**Assumed cause:**` in the plan.
Check how the repo proves things: its test runner and how tests are run. **None** → that
is a gated question (a new dev dependency): add the stack's standard runner — recommended;
it becomes `### Task 1` with one smoke test — or **manual proof**, where every acceptance
criterion gets a concrete manual check (command or clicks + expected output) and the plan
says `**Proof:** manual`, which `fire` honours.
1. **Grill and model the domain**, together — but only on **human-gated** decisions.
   Split every open decision in two:
   - **Human-gated — ask:** anything that changes the **UI** (what the user sees or does),
     the **data model** (schema, persisted fields, DTOs/contracts others depend on),
     **security** (auth, permissions, secrets, trust boundaries, PII), or **system
     design** (a new service/component or where logic lives, integrations, sync vs async,
     new dependencies or infrastructure — anything hard to reverse). Rounds: numbered
     questions, each with your recommended answer.
   - **Everything else — decide yourself.** Naming inside a module, internal structure,
     libraries already in the repo, test layout: pick the obvious option and list it as a
     one-line **Decided** entry (decision · why) so the user can overrule it at review.
   None of the gated kind open → ask nothing, go straight to the plan. Facts come from the
   repo via subagents (already running as one, e.g. inside `batch`? read it directly) —
   on `GATHER_MODEL` (the Agent tool's `model`; empty or absent → this session's) —
   never from the user; fuzzy terms get challenged against the
   glossary and the code. **Data beats opinion:** when a question can be settled by real
   data (does this value occur, how many rows, which shape is actually stored), look for
   a way to query it — an installed skill, a DB MCP, a CLI or connection the repo already
   uses — and prove it instead of asking. **Read-only**: SELECT/describe only, never a
   write, migration or DDL; prefer a replica/non-prod if there's a choice; only
   aggregates or shapes go into Linear or the visual plan, never personal data. No access
   → say which query would settle it and ask. Out come the decisions + testable **acceptance criteria**.
   This paragraph is the method — ingenium never invokes the `grilling` or
   `domain-modeling` skills itself. **The spec stays uncertain** → suggest the one that
   fits, once, in one line; the user runs it, and enrich carries on from what it settles:
   - `/grilling` — the intent itself is unclear (what is wanted, for whom, what done
     looks like), or a round of answers keeps opening new gated questions;
   - `/domain-modeling` — a term means two things, clashes with `CONTEXT.md` or the
     code, or the area has no glossary at all.
   Not in this session's skill list → don't mention it. The user says no → carry on with
   the rounds above.
   enrich runs on the main checkout, so the glossary and ADRs — also the ones a
   `/domain-modeling` run settles — go into a **Docs** block instead of the repo: each
   resolved term as `**Term**: 1–2 sentence definition` +
   `_Avoid_: synonyms`, and each ADR — only for a decision that's hard to reverse,
   surprising without context and a real trade-off — as a title + 1–3 sentences
   (context, decision, why), unnumbered. `fire` writes them in the PR.
2. **Write the plan** on the settled decisions — `### Task N` sections, each with
   **Files:**, what changes, and the test(s) that prove it (red/green TDD, YAGNI, DRY),
   grounded in the actual repo code. The plan's home is Linear (step 7), not a repo file.

## 4. Trim  (fire §Small and plain)
The plan is held to the rule the build is held to. Walk every task down its ladder: cut
what nobody asked for; what the repo, the standard library, the platform or an installed
dependency already does replaces new code; what's left is the smallest version that
still meets the intent — never at the cost of its **Never cut** line. A `## Proposal`
sets the ceiling: a plan grown past its appetite is cut back, or the overrun becomes an
open question on the visual plan. Trim BEFORE the human review, so no annotation is
spent on scope that's about to be cut.

## 5. Cross-check  (speckit's /analyze, inline)
Fix the trimmed plan in place before anyone reviews it:
- The **Value** → every acceptance criterion serves it; a criterion that doesn't is scope
  creep, cut it and its tasks.
- Every acceptance criterion → at least one task and one named test. Every task → a
  criterion; a task serving none is scope creep, cut it.
- Derive `Touches:` from every task's **Files:**; add `CONTEXT.md` when the Docs block
  has terms and `docs/adr/` when it has ADRs, so two doc edits never run in parallel
  (and two ADRs never race for the same number) — without clashing on docs it won't touch.
- Nothing contradicts an existing ADR or a hard rule in `CLAUDE.md`. A real conflict →
  an open question on the visual plan, or a superseding ADR in the Docs block.

## 6. Visual plan  (HTML artifact)
The human gate before any code runs. Don't render the plan's text — **draw what gets
built**, so the user sees the design, the flow and the implementation before signing off.
Build one page from the trimmed plan + the code you read. Above everything, the **value
band** — who · before → after (+ the appetite, if proposed): the first thing the user
reads, and the reason everything under it exists.
1. **Mockups first** — the real screens in the product's own look (read its components/
   CSS and reuse their markup, classes, colours). One frame per state the user passes
   through, side by side; mark what's new (e.g. a dashed outline). Under each frame: a
   one-line caption + a one-line technical note (component, endpoint + payload, the method
   doing the work). Explored first? The frames are the canvas's chosen screens — same
   design, don't redesign — the implementation follows its chosen approach, and the
   canvas is linked at the top.
2. **Variants & open questions as mockups** — the deselected path, the other entry point,
   the undecided option drawn as it would look, captioned as the open question.
3. **Implementation, shown not told** — the data path through the layers with file names
   (mark the gates); the contract as a diff (new signatures, DTO fields, schema or "no
   schema change"); tasks as a table (what · files · new test names); pitfalls as small
   cards with `file:line`; the Docs block's new terms and ADRs as cards too; the
   **Decided** list as one compact table, so the user can overrule any line.
4. **No explanatory prose.** Captions are one line; text only where there's nothing to
   draw. Out of scope is one footer line.

No UI in the change (backend, bug)? Mock what the user *can* observe instead — request/
response, log or CLI output, before → after behaviour — and let the implementation half
carry more. Captions in the language the user speaks (else `LANGUAGE`); mockup UI text
as the product shows it.

Publish with the **Artifact** tool (private link). The user comments on the page; read
them with `ArtifactComments`, revise (a change to the tasks re-runs step 5), republish to
the same URL. Loop until sign-off. No Artifact tool in this session → write the same page to a local `.html` outside the repo
and open it in the browser; feedback comes in chat.

## 7. Save the result to Linear
The page is the review surface — the **source of truth lives in Linear**:
- Put the page's link at the top of the description: `**Visual plan:** <url>` (skip for
  the local fallback), with the settled `**Value:**` line under it. `fire` hands it to
  the coding session as its design reference.
- Flatten the signed-off plan to **markdown** and write it into the issue (description,
  or a linked Linear document; keep mermaid as fenced blocks). Keep the `### Task N`
  headings — `fire`'s session works through them in order — and the **Decided** list.
- Add acceptance criteria; for a fan-out, each sub-issue's **scope boundary** (owns /
  doesn't / shared contract: DTOs, endpoints, tables).
- The **Docs** block, if any, as a `## Docs` section: the exact `CONTEXT.md` entries and
  ADRs (title + body, unnumbered) for `fire` to write. For a fan-out, each entry goes on
  the sub-issue that introduces it.
- Record the `**Touches:** <repo-relative paths/dirs>` line from step 5 — this is what
  `next` uses to build conflict-free parallel batches.
- Set the Linear **estimate** (effort) if the team uses it.
- Apply the `WORK_KINDS` label(s); keep the input `Ingenium Type` if it had one; move to
  `STATE_READY` (Todo) — from wherever it is, but **don't drag it backward** if it's already
  past Ready. For an adopted issue, confirm it's assigned to you + carries `AUTO_LABELS`.

## 8. Report
Ready to fire, its value, work kind, estimate, footprint, the docs it will add, and (if
split) the sub-issues + their order. Do **not** launch — that's `/ingenium:fire`, and only
on an explicit go.

## Autopilot mode  (only when `morning` or `batch` invokes it)
For a **no-think** issue — the value is stated or unmistakable (step 3), step 3 found
**no** other human-gated decision, and the intent is unambiguous. Run steps 1–5 and 7 as usual,
but **skip step 6** (no visual plan, no sign-off loop — the PR is the human gate) and put
`**Autopilot:** no human-gated decisions — auto-approved <date>` at the top of the
description. Any gated question surfaces at any point → drop out of autopilot: leave
the issue in `STATE_CAPTURED`, comment `ingenium question: <the question> —
recommended: <answer>`, and report it. That comment keeps autopilot off the issue until
the user answers it (`morning` lists it under *Answer*; `batch` asks it in its round) —
so it's never re-researched or re-asked every morning.
