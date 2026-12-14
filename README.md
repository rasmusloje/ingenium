<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.svg">
    <img src="assets/logo-light.svg" width="420" alt="ingenium">
  </picture>
</p>

<h1 align="center">From a loose thought to a reviewed PR</h1>

<p align="center">
  <em>Latin for ingenuity, the root of "engineer".<br>
  Understand the problem, design the solution, build it, prove it works.</em>
</p>

<p align="center">
  <a href=".claude-plugin/plugin.json"><img src="https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fraw.githubusercontent.com%2Frasmusloje%2Fingenium%2Fmain%2F.claude-plugin%2Fplugin.json&query=%24.version&label=version&prefix=v&style=flat-square&labelColor=24211E&color=C2470A" alt="Plugin version"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-C2470A?style=flat-square&labelColor=24211E" alt="MIT license"></a>
</p>

A Claude Code plugin for everything before and around a coding session. You drop a thought,
ingenium turns it into a plan you sign off, and a background session ships it as a reviewed
PR. It runs inside the product repo, and your brain lives in Linear: nothing is locked to one
machine, and there's no separate brain folder.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/pipeline-dark.png">
    <img src="assets/pipeline-light.png" width="880" alt="The pipeline, with the Linear state of each stage. Capture (Backlog): a loose thought becomes a Linear issue; you say it. Optionally investigate, explore or propose first. Enrich (Todo): reads the repo and writes the plan; you sign it off. Fire (In Progress): a background session in its own worktree builds it and opens a PR with proof; you say go. Review (In Review): a fresh agent runs the branch and judges every acceptance criterion, sending findings back for at most 2 rounds; you step in only if it gets stuck. Merge (Done): you merge, and the morning brief closes the issue, cleans up, and a week later checks if it paid off.">
  </picture>
</p>

This is a personal project, built for the way I work.

## In use

Talk to it in plain words (English or Danish) and it picks the skill:

```text
I have an idea: login links should expire after 15 minutes
enrich PRO-204
fire PRO-204
```

Fired sessions stay out of your way. One control tab (`/ingenium:watch`) runs their reviews
and fix rounds, and notifies you only when an issue needs you. Its board looks like this:

```text
needs you
  PRO-210  Checkout total ignores the voucher     blocked · waiting on your answer   claude attach <id>
running
  PRO-211  Search: typo-tolerant product names    working
  PRO-208  Settings page loads user prefs once…   fix round 1 of 2
ready to merge
  PRO-204  Login link expires after 15 minutes    PR #87 · risk:low · review pass
```

## The ideas behind it

- **Value before plan.** Every issue has to say who gains what. If nobody can, the
  recommendation is to drop it, not to plan it.
- **Ask only what a human should decide.** UI, data model, security and system design come
  to you. Everything else it looks up in the repo or decides itself, and writes down.
- **The author doesn't grade its own work.** The reviewer gets the issue, the PR and the
  worktree, never the build session's history. It runs the code before it reads the claims.
- **Tests need teeth.** Before the PR opens, the production change is taken away and the new
  tests must fail. A test that passes without the change proves nothing.
- **State lives on the PR and in Linear, not in a session.** Close the laptop mid-review, and
  the next session picks up where the last one stopped.
- **Autonomy is earned.** Autopilot is off by default, has a budget per run, and loses one
  slot for every miss in the last 14 days.

## Skills

<details>
<summary><strong>Every skill, what it does and which Linear state it moves</strong></summary>

| Skill | What it does | Linear state | Built on |
|---|---|---|---|
| **frontdesk** | the front desk — talk to ingenium in your own words (English, Danish also understood); it routes to the right skill or chains several; `/ingenium:frontdesk` alone shows the menu | — | the skills below |
| **capture** | thought → issue (one input type + your auto-labels, assigned to you; team-wide dedup; records a source and, for ideas and feedback, a `Value:` line — who gains what) | → Backlog | Linear MCP |
| **investigate** *(optional)* | find the root cause of something you see — reproduce, narrow, prove it with evidence; changes no code; root cause + investigation saved on the issue. Works on a raw symptom too — an issue is filed only if there's something to fix | stays Backlog (or no issue) | repo · read-only data/logs |
| **explore** *(optional)* | mainly UI/UX — user journeys + screens in the product's look — but also technical approaches side by side, on a design canvas until you pick a direction or drop it; canvas link saved on the issue. Works on a loose idea too — an issue is filed only if the direction survives | stays Backlog (or no issue) | Claude Design canvas |
| **propose** *(optional)* | a short pitch — problem · value · appetite (S/M/L) · approach in 3–5 lines · out · risks — that you back or kill before anything is planned; no canvas, no plan. Works on a loose idea too | stays Backlog (or no issue) | repo |
| **enrich** | settle the value first (none → drop, not a plan), pick the work-kind it turns into, grill out the human-gated decisions (UI · data model · security · system design), plan it (grounded in the repo), trim it (to the proposal's appetite), cross-check it (value → criteria → tasks → tests), review it as a visual HTML plan (value band, mockups, implementation); plan + glossary/ADR additions saved back to Linear | Backlog → Todo | Artifacts · suggests `/grilling` / `/domain-modeling` when a spec stays uncertain |
| **next** | the narrow read — what's ready & unblocked / finishable now / mid-flight / a conflict-free parallel batch | reads Todo · In Progress | Linear MCP |
| **find** | search Linear team-wide for the issues about a topic (by meaning, related ones too) and judge each — fireable · blocked by X · enrich / explore / investigate · in flight · done; shows and stops, never acts | reads all states | Linear MCP |
| **list** | the wide read — your whole ingenium set grouped by stage, or the raw backlog (mine + unassigned) to adopt | reads all states | Linear MCP |
| **morning** | daily brief — verifies yesterday's Done issues (PR · Linear · read-only data/logs), checks after a week whether the promised value was reached, what's due, what waits on you; closes merged work (→ Done, worktree cleaned up); opt-in autopilot enriches + fires up to `AUTOPILOT_MAX` no-think captures; per-repo checks in `.claude/ingenium-morning.md` | reads all · autopilot Backlog → In Progress | Linear MCP · gh · subagents |
| **batch** | enrich N issues in one sitting — autonomous research + drafts in parallel, one round of gated questions, one visual page, then fire the approved conflict-free set | Backlog → In Progress | enrich · fire · Artifacts |
| **fire** | worktree → TDD build → QA gate (tests · `/code-review --fix` · `/security-review` when relevant · screenshots) → PR with proof. Blocked issues are refused — except, on your explicit go, one whose single blocker is already in flight: it fires **stacked** on that blocker's branch (a GitHub stacked PR), queued until the blocker's PR opens. A background session by default; `fire … here` builds it in the tab you're in | Todo → In Progress → In Review (morning moves merged work → Done) | launcher · the *small and plain* build rule |
| **watch** | the control tab — run once in a second tab: reviews and fix rounds for every fired session, one board (needs you · running · ready to merge · foreground), a desktop notification only when an issue needs you | reads In Progress · In Review | launcher · gh · Linear MCP |
| **cast** | loose changes made on main → worktree off origin (the rest stays on local main) → fire's QA gate → PR | — (git only) | fire's gate · gh |
| **orchestrator** | a big multi-part task that isn't one issue → one PR (a migration, a recovery plan, a site-wide review) — split into parts, handed to subagents on a model and effort judged per part, each result checked before it's accepted, driven to the end; code it leaves behind goes out through `cast` | — (reads the issue when given one) | subagents · cast |
| **version** | prints the installed ingenium version (and, on request, whether a newer one is published) | — | launcher |

Three label axes keep it clean: **input type** (`Ingenium Type` group: Idea/Observation/Feedback
— the origin), **work kind** (`Bug`/`Feature`/`Improvement` — what it turns into),
**ownership** (your auto-labels). Dependencies use Linear's native **blocked-by**
relations — ingenium never offers blocked work. **No goals/projects** — that mapping was
redundant.

</details>

## What ingenium actually is

A thin **spine** that runs in your product repo. It owns the two integrations nobody
else does — capturing into Linear and firing a seeded worktree — and keeps the rest
small: its own interview for the human-gated decisions (a `/grilling` or
`/domain-modeling` round is suggested when a spec stays uncertain), one build rule every
fired session carries — **small and plain**: concise and plain over clever and
over-engineered — an HTML artifact for human review, Linear for the store.

## Install

Install ingenium per product repo, just for you, via Local scope (gitignored, so your
teammates aren't affected). In that repo's `.claude/settings.local.json`:

```json
{
  "extraKnownMarketplaces": {
    "ingenium": { "source": { "source": "github", "repo": "rasmusloje/ingenium" } }
  },
  "enabledPlugins": { "ingenium@ingenium": true }
}
```

…or interactively: `/plugin marketplace add rasmusloje/ingenium` then
`/plugin install ingenium@ingenium`.

Then run **`/ingenium:setup`** once — Linear team, your Linear login (→ user id for
self-assign), auto-labels, the `Ingenium Type` group, work-kind labels, the state mapping,
and who runs the full test suite (PR CI or the fired session).
It writes `ingenium.config` at the repo root. `ingenium.config` and `.fire/` are the only
local files, both gitignored; your data lives in Linear. States map onto your team's
workflow.

## Prerequisites

- **Linear MCP** — the store (connected in Claude Code, e.g. the claude.ai Linear connector; one-time login). Available to
  fired worktree sessions too, so they can move states + comment the PR.
- *(recommended)* **[mattpocock-skills](https://github.com/mattpocock/skills)** — `grilling` +
  `domain-modeling`: ingenium never invokes them; enrich suggests one when a spec stays
  uncertain, and you run it.
- **Claude Code's Artifact tool** — explore puts the design canvas there, enrich the visual
  plan (private links, comments come back to the session). Without it, explore can't run
  and enrich opens a local HTML file instead.
- **git + `claude` + `gh` + `python3`** — the launcher is one bash script (git-bash on Windows); it derives
  the repo from git and fires a background session you watch in agent view. The window you
  fire from stays quiet: the control tab (`/ingenium:watch`) waits on every fired session and its PR
  (`-Watch`) and runs their reviews.

## On a public repo

Fired sessions run unattended, and on a public repo anyone can comment on their PRs. So
ingenium ignores PRs from forks, trusts only review verdicts posted by your own `gh` login,
and never passes a stranger's comment on to a session. These rules are instructions to the
model, not a sandbox: read a PR before you merge it.

## Tests

Self-checks for the launcher: `bash tests/cleanup.sh` (worktree cleanup, its one
destructive path), `bash tests/watch.sh` (what wakes the control tab), `bash tests/here.sh`
(the worktree of a foreground build), `bash tests/stack.sh` (a stacked fire's branch and
its restacks), `bash tests/launch.sh` (the model and effort a fired session starts on).

## License

[MIT](LICENSE)

The "small and plain" build rule is adapted from [ponytail](https://github.com/DietrichGebert/ponytail) (MIT, © 2026 DietrichGebert).
