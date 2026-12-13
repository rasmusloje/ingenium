---
name: find
description: >-
  Search Linear for the issues about a topic — free text, team-wide, related ones too —
  and say where each one stands: fireable, blocked, needs enrich / explore /
  investigate, in flight, done. Read-only: shows and stops. Use when the user says "find
  the issue about X", "find issues related to X", "is there an issue for X", "look up
  ISSUE", "where's that issue about X", "what do we have on X". Danish: "find issuet om
  X", "fremsøg X", "søg efter issues om X", "har vi et issue om X", "slå ISSUE op", "hvad
  har vi på X". Everything → list; runnable now → next.
---

# ingenium · find

Search, judge, stop. `list` shows the whole set and `next` what's runnable; `find`
answers "what do we have on **X**, and how ready is it". Read-only — never create,
enrich, move, comment on or fire anything here, and never start working on a hit: the
user decides what happens next.

## 1. Load config
Read `ingenium.config` (repo root): `LINEAR_TEAM_ID`, `LINEAR_USER_ID`, `AUTO_LABELS`,
`STATE_CAPTURED`, `STATE_READY`, `STATE_FIRING`, `STATE_REVIEW`, `STATE_DONE`, `LANGUAGE`.
Missing or holding `<placeholders>` → `/ingenium:setup` first, and stop. Reply in the
user's language (fall back to `LANGUAGE`).

## 2. Search — team-wide, by meaning
An identifier (`HIS-123`) → `get_issue` it, and go to §3 with that one.

Otherwise the topic is a meaning, not a string. Expand it into the terms issues would
actually use — synonyms, both languages, and the code's own names for it (a quick Grep
of the repo for the topic turns up the config keys, modules and product words people
write in titles). "AI models used in the system" → model, LLM, Claude, Opus, Sonnet,
Haiku, `GATHER_MODEL`, … Then one `list_issues` per term with `query` and
`team=LINEAR_TEAM_ID` — the **whole team**, as capture's dedup does, not only your ingenium
set; Canceled and archived stay out unless the user asks.

De-dupe by identifier and **rank by relevance** — read the titles and descriptions, and
drop hits that only share a word. Close the gap one hop: a strong hit's `blocked-by`,
parent and sub-issues come along when they're about the topic too. Keep it to the ~10
that matter; say how many more matched loosely.

## 3. Judge each hit
Where it stands and the one move it implies — list §3a's stage moves, with next's gate on
top:
- **Captured** → `enrich`; `explore` first if UI/UX or the approach is open (no
  `**Design:**` link), `investigate` first if something's broken and the cause is
  unknown (no `**Root cause:**` line), `propose` first if the value or what to do is
  unclear (`**Value:** open`, no `**Proposal:**`).
- **Ready** → **fireable** only if next §2 would offer it: no open `blocked-by` whose
  blocker isn't `STATE_DONE`, not a split parent, `Touches:` clashing with nothing in
  flight. Otherwise say what stops it — "blocked by HIS-x", "split — fire its
  sub-issues", "clashes with HIS-y in flight".
- **Firing / Review** → in flight; its PR if it has one. For live session state →
  `/ingenium:next`.
- **Done** → done (with its PR), so the user knows it's already shipped.
- **Not in your ingenium set** (no `AUTO_LABELS`) → whose it is; the move is `enrich` to
  adopt — only if it's unassigned or yours.

## 4. Report
Most relevant first. Per hit: identifier · title · state · verdict (**fireable** /
**blocked by X** / **enrich** / **explore → enrich** / **investigate → enrich** /
**propose → enrich** / **in flight** / **done**) · one line on why it matched when the title doesn't say. Nothing
relevant → say so, and offer `/ingenium:capture` for it.

Then **stop.** End with the obvious next step as an offer ("fire HIS-12?", "enrich
HIS-40?"), and wait — the hand-off to `/ingenium:fire`, `/ingenium:enrich`,
`/ingenium:explore` or `/ingenium:investigate` happens only on the user's go, and fire still
needs its own explicit go.

## Style
A tight ranked table, verdict per row. No summaries of the issues beyond the match
reason.
