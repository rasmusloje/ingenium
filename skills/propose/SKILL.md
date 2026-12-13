---
name: propose
description: >-
  Pitch ONE way to deal with something — a Linear issue, or just a thought with no issue
  yet — as a short proposal: the problem, who gains what, how much it's worth, the
  approach in a few lines, what's out — so the user can back it or kill it before anyone
  plans it; no canvas, no plan. Use when the user says "propose ISSUE", "pitch ISSUE",
  "what would you do about X", "suggest a solution", "is ISSUE worth doing". Danish:
  "foreslå en løsning", "lav et forslag til ISSUE", "hvad vil du gøre ved X", "er ISSUE
  værd at lave". Optional, between capture (or investigate / explore) and enrich; how it
  should look → explore; why it's broken → investigate; the plan → enrich.
---

# ingenium · propose

Capture → investigate / explore (optional) → **propose** (optional) → enrich → fire. One
short pitch — is it worth doing, and roughly how — settled before enrich spends a plan on
it. Investigate says why, explore shows how it looks; propose says what to do about it
and whether it's worth it.

## 1. Load config & the subject
`ingenium.config` (repo root): `LANGUAGE`, optional `GATHER_MODEL`; reply in the user's
language (fall back to `LANGUAGE`). Two ways to call it:
- **An issue, optionally + text** — `get_issue`. Works on any issue and changes no state
  or labels. The text is the angle: a direction to pitch, a constraint — it steers, the
  issue is the context. A `**Root cause:**` / `## Investigation` or a `**Design:**` link
  is settled input — build on it, don't redo it.
- **Text only** — a loose idea, no issue, and none is created up front: it's only filed
  if the proposal is backed (§4).

Read what it touches in the repo — enough to know the approach is real, not a plan.
Broad reading → subagents on `GATHER_MODEL` (the Agent tool's `model`; empty or absent →
this session's). Change nothing in the repo.

## 2. Write the proposal
At most ~10 lines, in the user's language:
- **Problem** — one line; the root cause if one is recorded.
- **Value** — `<who> — <before> → <after>` (capture §4). Can't be stated → that is
  the proposal: recommend **drop**, and stop here.
- **Appetite** — S (an hour or two) · M (a day) · L (a few days): what it's worth, not
  an estimate. Bigger than L → it's several issues; say so.
- **Approach** — 3–5 lines: what changes, where (real files/components), in plain words.
  Two approaches genuinely open → one line each + your pick; more than that, or it's
  about how it looks → `/ingenium:explore` instead.
- **Out** — what this deliberately doesn't do.
- **Risks** — the one or two things most likely to blow the appetite.

Ask only what changes the pitch — at most 2 questions, each with your recommended answer.

## 3. Back it or kill it
Show the proposal in the chat. The user backs it (with edits), sends it back with a
different angle, or kills it. Revise until backed or killed — no other review surface.

## 4. Save to Linear
**On an issue** — backed → at the top of the description `**Proposal:** backed <date>`,
the `**Value:**` line (replace an `open` one), and a `## Proposal` section with the six
fields. Keep state and labels. Killed → comment `ingenium proposal killed: <why> — <date>`
and offer to move it to the team's canceled state; only on a yes.

**No issue** — backed → offer to file it: one yes runs `/ingenium:capture` (Idea, the
Value line already settled), then saves as above on the new issue. Killed → nothing is
filed.

## 5. Report
Backed or killed, the value and appetite in one line each. Next is `/ingenium:enrich`,
which plans this proposal and holds the plan to its appetite — don't start it without a
go.
