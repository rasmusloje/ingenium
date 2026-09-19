---
name: enrich
description: >-
  Turn a Linear issue into a fireable spec — a foundry capture (Idea/Observation/
  Feedback) OR any existing issue you point it at, even one you didn't capture — decide
  what it becomes (Feature/Bug/Improvement), grill out the decisions, plan it with
  superpowers, trim it with ponytail, cross-check it, review it as a visual HTML plan
  (mockups + implementation), save the plan back to Linear, then move it to Ready. Use when the user says "enrich ISSUE", "spec this", "plan this out",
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

## 3. Grill → plan  (grilling · domain-modeling · superpowers)
Read what shapes the answers first: the code it touches, and `CONTEXT.md` (or
`CONTEXT-MAP.md`) and `docs/adr/` if they exist. A `**Design:**` link in the description →
read that canvas too (Artifact `read`); its chosen journeys, screens and approach are
settled, so grill only what's left. UI/UX or the approach still open and no design yet →
mention `/foundry:explore` once as an option; it's optional, so never block on it.
1. **grilling** + **domain-modeling**, together. Rounds: every question you can ask now,
   numbered, each with your recommended answer; facts come from the repo via subagents,
   never from the user; fuzzy terms get challenged against the glossary and the code.
   Done when nothing's left open. Out come the decisions + testable **acceptance
   criteria**. (Those skills not installed → this paragraph is the method.)
   enrich runs on the main checkout, so domain-modeling's files go into a **Docs** block
   instead of the repo: each resolved term as `**Term**: 1–2 sentence definition` +
   `_Avoid_: synonyms`, and each ADR — only for a decision that's hard to reverse,
   surprising without context and a real trade-off — as a title + 1–3 sentences
   (context, decision, why), unnumbered. `fire` writes them in the PR.
2. **writing-plans** on the settled decisions — tasks (red/green TDD, YAGNI, DRY),
   grounded in the actual repo code. The plan's home is Linear (step 7): skip its save to
   `docs/superpowers/`, its commit and its execution handoff.

## 4. Trim  (ponytail)
Cut speculative scope; prefer stdlib / native / an already-installed dep over new code;
collapse to the laziest version that still meets the intent. Trim BEFORE the human
review, so no annotation is spent on scope that's about to be cut.

## 5. Cross-check  (speckit's /analyze, inline)
Fix the trimmed plan in place before anyone reviews it:
- Every acceptance criterion → at least one task and one named test. Every task → a
  criterion; a task serving none is scope creep, cut it.
- Derive `Touches:` from every task's **Files:**; add `CONTEXT.md` / `docs/adr/` when
  the Docs block is non-empty, so `next` never batches two doc edits in parallel.
- Nothing contradicts an existing ADR or a hard rule in `CLAUDE.md`. A real conflict →
  an open question on the visual plan, or a superseding ADR in the Docs block.

## 6. Visual plan  (HTML artifact)
The human gate before any code runs. Don't render the plan's text — **draw what gets
built**, so the user sees the design, the flow and the implementation before signing off.
Build one page from the trimmed plan + the code you read:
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
   cards with `file:line`; the Docs block's new terms and ADRs as cards too.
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
  the local fallback). `fire` hands it to the coding session as its design reference.
- Flatten the signed-off plan to **markdown** and write it into the issue (description,
  or a linked Linear document; keep mermaid as fenced blocks). Keep writing-plans'
  `### Task N` headings — `fire`'s session runs subagent-driven-development off them.
- Add acceptance criteria; for a fan-out, each sub-issue's **scope boundary** (owns /
  doesn't / shared contract: DTOs, endpoints, tables).
- The **Docs** block, if any, as a `## Docs` section: the exact `CONTEXT.md` entries and
  ADRs (title + body, unnumbered) for `fire` to write. For a fan-out, each entry goes on
  the sub-issue that introduces it.
- Record the `**Touches:** <repo-relative paths/dirs>` line from step 5 — this is what
  `next` uses to build conflict-free parallel batches.
- Set the Linear **estimate** (effort) if the team uses it.
- Apply the `WORK_KINDS` label(s); keep the input `Foundry Type` if it had one; move to
  `STATE_READY` (Todo) — from wherever it is, but **don't drag it backward** if it's already
  past Ready. For an adopted issue, confirm it's assigned to you + carries `AUTO_LABELS`.

## 8. Report
Ready to fire, its work kind, estimate, footprint, the docs it will add, and (if split)
the sub-issues + their order. Do **not** launch — that's `/foundry:fire`, and only on an
explicit go.
