---
name: explore
description: >-
  Explore ONE idea on a Claude Design canvas before it's planned — a Linear issue, or
  just a thought with no issue yet — mainly UI/UX (journeys, screens, flows in the
  product's look), also technical approaches side by side — until the user picks a
  direction or drops it; the canvas link is saved on the issue when there is one. Use
  when the user says "explore ISSUE", "explore this idea", "design this", "UX for
  ISSUE", "sketch the screens", "explore the options". Danish: "udforsk ISSUE",
  "udforsk den her idé", "design det", "hvordan skal det se ud", "tegn skærmene", "vis
  mulighederne". Optional, between capture and enrich; why something is broken →
  investigate; for the plan itself → enrich.
---

# ingenium · explore

Capture → **explore** (optional) → enrich → fire. Settle how it looks, flows and works *before*
anyone writes a plan — enrich then plans the chosen direction, not a guess.

## 1. Load config & the idea
`ingenium.config` (repo root): `LANGUAGE`; reply in the user's language (fall back to
`LANGUAGE`). Two ways to call it:
- **An issue, optionally + text** — `get_issue`. Explore works on any issue and changes
  no state or labels — enrich adopts and moves it later. The text is the angle: what to
  explore about the issue, or a direction to try — it steers, the issue is the context.
- **Text only** — a loose idea, no issue, and none is created up front: it's only filed
  if the direction survives the review (§5). Dropping it costs nothing.

## 2. What's open?
Mostly UI and UX — how it looks, and how the user moves through it (even with no new
screen: a changed flow, a new step, a different outcome). Sometimes a technical idea —
two or three ways to build it. Nothing genuinely open (one obvious answer)? Say so in one
line and hand to `/ingenium:enrich` (a loose idea → `/ingenium:capture` first). Otherwise read what it touches in the repo — screens,
components, CSS, copy; for a technical idea the code paths — so everything starts from
the product as it is. Ask only what changes the direction (who uses it, where they come
from, what must not break) — at most 3 questions.

## 3. Canvas  (Claude Design)
Artifact `quickstart` with intent `design`; create one canvas from the Design type it
names, titled `<ID> <short title>` (no issue → just the short title), and follow the instructions the create result carries
for its files. On it:
- **User journeys** — one row per journey: the happy path first, then the alternates and
  errors that matter. One artboard per step in the product's real look (its colours,
  type, components — the repo is the design system unless one is set), a title note
  naming the journey, prototype links so Play clicks through it.
- **Options** — where the direction is genuinely open, 2–3 variants of the key screen
  side by side in their own row, named A/B/C. One obvious answer → no options.
- **Technical ideas** — one row per approach (A/B/C): the path through the system as a
  diagram with the real components and files, what changes, and what it costs or risks.
  Same canvas, next to the journeys it serves.
- **Tweaks** — on each key screen, the unknowns the direction depends on become Tweaks
  (`data-props` controls on the artboard), so the user tries them instead of prompting:
  - An open question that a value answers ("what if the site has 200 templates?") is a
    control, not a sticky note.
  - Then check these, keeping only those that change this screen: data state (normal /
    loading / empty / error), data volume (min to max, from what real customers have),
    role (customer / staff), device, and the A/B/C variant where there are options.
  - Nothing cosmetic (colour, type size, density) unless the issue is about the look.
  - At most 6–8 per artboard, grouped with `section`; more means the screen tries to
    answer too much. Sample data reacts to every control and is marked as sample.
- Open questions that no control answers as sticky notes on the artboard they concern.
  No prose on the canvas; rationale goes in the chat reply.

## 4. Review
Give the link, and name the Tweaks per key screen in one line each. The user comments on
the canvas, edits it live or tries the Tweaks; a setting they settle on is a decision. Read comments with
`ArtifactComments`, re-read the artboards before revising (they may have changed them),
republish to the same canvas. Loop until the user picks a direction and the journeys
hold — or drops the idea.

## 5. Save to Linear
**On an issue** — at the top of the description: `**Design:** <canvas url>`, then the
chosen option, one line per journey (`Journey: step → step → step`) and the decisions
made in review. Keep state and labels as they are.

**No issue** — a direction was picked → offer to file it: one yes runs `/ingenium:capture`
(Idea), then saves as above on the new issue. Dropped → nothing is filed; the canvas
stays a private link unless the user asks to delete it.

## 6. Report
The link, the chosen direction (or that it was dropped), what's still open. Next is
`/ingenium:enrich` (or `/ingenium:propose` first, if what it's worth is still open), which
plans on this design — don't start it without a go.
