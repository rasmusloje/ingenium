---
name: capture
description: >-
  Capture a raw thought — an idea, observation, or piece of feedback — straight into
  Linear as an issue assigned to you, tagged with your auto-labels + one input type.
  Use whenever the user dumps a thought: "I have an idea", "an observation", "got some
  feedback", "capture this", "log this", "note this", "put this in Linear", "add to my
  backlog", or pastes something to file. Danish: "jeg har en idé", "log lige det her",
  "skriv det ned", "læg det i Linear", "noter det". Only files — shaping it is enrich.
  ingenium's front door.
---

# ingenium · capture

Turn a dumped thought into a Linear issue — assigned to you, tagged with your
auto-labels and one input type — so your whole brain is one Linear filter.

## 1. Load config
Read `ingenium.config` from the product-repo root (written by setup): `LINEAR_TEAM_ID`,
`LINEAR_USER_ID`, `AUTO_LABELS`, `TYPES`, `STATE_CAPTURED`, `LANGUAGE`. If missing or holding `<placeholders>`, run
`/ingenium:setup` first. Reply in the user's language (fall back to `LANGUAGE`); keep
captured content in its own language.

## 2. Split & classify
Split multi-thought dumps. Classify each into exactly one of `TYPES`:
- **Idea** — a direction, or a thing to build/change.
- **Observation** — a fact / something noticed; no action implied yet.
- **Feedback** — someone else's want (a meeting, a user, a call).
When unsure, default to the least-committed type (Observation). Propose; don't make the
user adjudicate.

## 3. Source
Record where the thought came from when it isn't your own in-the-moment note. For
**Feedback** a source is **required** — if you can't deduce it (who / where / when),
**ask**. Store it as a `**Source:** …` line at the top of the description (e.g. "sales
call w/ Acme, 2026-07-15").

## 4. Value
Who gains what if this gets built — the line every later step checks. For an **Idea** or
**Feedback**, write `**Value:** <who> — <before> → <after>` under the `Source:` line. Who
is the **end user** or the **admin** (you); maintainer-only work (refactor, tooling, tech
debt) counts only through an effect you'd notice ("changing X touches one file, not
five"). Infer it from the thought; unsure → ask once ("who gains what?") with your guess
as the recommended answer. The user can skip it → `**Value:** open`; enrich won't plan
it until it's settled. An **Observation** has no action implied yet → no Value line.

## 5. Dedup — team-wide (the killer step)
Check the **whole team**, not only your issues: `search` / `list_issues` on the summary.
Three verdicts:
- **new** → create.
- **overlaps an existing item** (yours OR the team's) → surface it, add the new angle as
  a comment / relation, don't duplicate.
- **already covered by a bigger planned item** → link to it, don't duplicate — this
  surfacing ("we've already got this coming") is a main payoff.
When unsure, show the candidate and let the user choose.

## 6. Ensure labels (idempotent)
Resolve by NAME via `list_issue_labels`; create missing via `create_issue_label` (team
`LINEAR_TEAM_ID`): every `AUTO_LABELS`, and the one `TYPES` value (an "Ingenium Type"-group member
— exclusive). Setup usually made these already.

## 7. Create the issue
`save_issue` with:
- `team`        = `LINEAR_TEAM_ID`
- `title`       = one tight line — the summary (if you can't, it's two issues).
- `description` = the raw thought (+ the `Source:` and `Value:` lines), in its language.
- `assignee`    = `LINEAR_USER_ID` — **always you**.
- `labels`      = [every `AUTO_LABELS` id, + the one type id].
- `state`       = `STATE_CAPTURED` (Backlog).

## 8. Report
Identifier + url, type, labels, source, value. If you deduped, say what you linked to. Nudge:
UI/UX or the approach still open → optionally explore it first (`/ingenium:explore`);
something's wrong and the cause is unknown → `/ingenium:investigate` first; the value or
what to do about it still unclear → `/ingenium:propose` first; enrich it
(`/ingenium:enrich`) when it's ready to become real.

## Style
Concise, high-density. Propose the type + one-line title yourself. Confirm before
writing unless the user said "just file it".
