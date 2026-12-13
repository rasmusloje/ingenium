---
name: frontdesk
description: >-
  ingenium's front desk — the user talks to ingenium in their own words and it routes to
  the right ingenium skill, or chains several for a combined request. Use when the user
  addresses ingenium directly ("ingenium, …", "ask ingenium to …", "/ingenium:frontdesk"), when a
  request spans several ingenium steps ("capture this and get it ready", "do the
  morning brief, then batch the easy ones"), or when it's unclear which ingenium skill
  fits. Danish: "ingenium, …", "bed ingenium om …", "hvad kan ingenium".
---

# ingenium · frontdesk

Understand what the user wants, pick the skill(s), run them. English first; Danish is
understood the same way. Reply in the user's language.

## Route
| The user wants to… | Skill |
|---|---|
| file a thought, idea, observation, feedback | `capture` |
| find out why something happens / the root cause of something seen | `investigate` |
| see how something should look / compare approaches, before planning | `explore` |
| a short pitch — what to do about it, and is it worth it — before planning | `propose` |
| make ONE issue ready (plan, spec, scope) | `enrich` |
| make SEVERAL ready in one sitting, then fire them | `batch` |
| start building ONE ready issue (add "here" to build it in this tab) | `fire` |
| keep an eye on everything in flight, from one tab | `watch` |
| turn changes already made (on main, exploring) into a PR | `cast` |
| drive a big multi-part task to the end with subagents (not one issue → one PR) | `orchestrator` |
| know what to do right now / what's in flight / blocked | `next` |
| start the day: what shipped, what's broken, what's due, autopilot | `morning` |
| find the issues about a topic, and how ready each is | `find` |
| see everything / the backlog | `list` |
| configure ingenium | `setup` |
| know the installed version | `version` |

## Rules
- **One clear match → invoke it now.** Don't announce the routing, don't ask for a yes.
- **Combined request → chain** in the order the user said it, passing results along
  (the identifier `capture` just created goes into `enrich`). One line saying the chain
  up front, e.g. "capture → enrich".
- **A step that didn't deliver stops the chain.** `capture` linked to an existing issue
  instead of creating one (someone else's, or already in flight) → stop, show what it
  linked to, ask. `enrich` split the work into sub-issues → the chain continues with the
  sub-issues, never the parent. A step that stopped for a question → the chain waits.
- `ingenium.config` missing or holding `<placeholders>` → route to `setup` first,
  whatever was asked, then pick up the request.
- **Genuinely ambiguous** (two skills fit and they'd do different things) → one short
  question with the two options, recommended one first. Never guess between a skill
  that only reads and one that changes things.
- **`fire` keeps its gate.** Routing never counts as the go: fire only launches on an
  explicit "fire / launch / start / build" for a specific issue — the only exceptions
  are the ones fire itself names (morning / batch autopilot and batch sign-off). A chain
  ending in fire stops before it and asks unless the user said so outright.
- No ingenium skill fits → say so in one line and just help normally.
- `/ingenium:frontdesk` with nothing else → print the route table as a short menu, in the user's
  language, and stop.
