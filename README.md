# foundry

A Claude Code plugin for everything before and around a coding session — Linear-native,
and it **runs inside the product repo**. Capture a thought → (optionally) explore it → enrich it into a spec →
fire a worktree session that ships a PR. Your brain lives in Linear, tagged as yours;
nothing is locked to one machine, and there's no separate brain folder.

## Pipeline

| Skill | What it does | Linear state | Built on |
|---|---|---|---|
| **capture** | thought → issue (one input type + your auto-labels, assigned to you; team-wide dedup; records a source) | → Backlog | Linear MCP |
| **explore** *(optional)* | mainly UI/UX — user journeys + screens in the product's look — but also technical approaches side by side, on a design canvas until you pick a direction; canvas link saved on the issue | stays Backlog | Claude Design canvas |
| **enrich** | pick the work-kind it turns into, grill out the decisions, plan it (grounded in the repo), trim it, cross-check it, review it as a visual HTML plan (mockups + implementation); plan + glossary/ADR additions saved back to Linear | Backlog → Todo | grilling · domain-modeling · superpowers · ponytail · Artifacts |
| **next** | the narrow read — what's ready & unblocked / finishable now / mid-flight / a conflict-free parallel batch | reads Todo · In Progress | Linear MCP |
| **list** | the wide read — your whole foundry set grouped by stage, or the raw backlog (mine + unassigned) to adopt | reads all states | Linear MCP |
| **fire** | worktree → TDD build → PR (refuses blocked issues) | Todo → In Progress → In Review → Done | launcher · superpowers · ponytail |

Three label axes keep it clean: **input type** (`Foundry Type` group: Idea/Observation/Feedback
— the origin), **work kind** (`Bug`/`Feature`/`Improvement` — what it turns into),
**ownership** (your auto-labels). Dependencies use Linear's native **blocked-by**
relations — foundry never offers blocked work. **No goals/projects** — that mapping was
redundant.

## What foundry actually is

A thin **spine** that runs in your product repo. It owns the two integrations nobody
else does — capturing into Linear and firing a seeded worktree — and **borrows
everything smart**: grilling + domain-modeling for the interview and the glossary/ADRs,
superpowers for plans and TDD, ponytail for restraint, an HTML artifact for human
review, Linear for the store. foundry just sequences them against an issue.

## Prerequisites

- **Linear MCP** — the store (declared in `.mcp.json`; one-time login). Available to
  fired worktree sessions too, so they can move states + comment the PR.
- **[superpowers](https://github.com/obra/superpowers)** — plan → TDD execution.
- **[mattpocock-skills](https://github.com/mattpocock/skills)** — `grilling` + `domain-modeling`:
  enrich's interview, and the `CONTEXT.md` glossary + ADRs it proposes.
- **[ponytail](https://github.com/DietrichGebert/ponytail)** — the laziness counterweight.
- **Claude Code's Artifact tool** — explore puts the design canvas there, enrich the visual
  plan (private links, comments come back to the session). Without it, explore can't run
  and enrich opens a local HTML file instead.
- **git + `claude`** — the launcher is one bash script (git-bash on Windows); it derives
  the repo from git and fires a background session you watch in agent view; the firing
  session also waits on it (`-Watch`) and reports back when it finishes or gets stuck.

## Install — private, one repo

foundry installs **just for you, in one repo**, via Local scope (gitignored, never
shared). In that repo's `.claude/settings.local.json`:

```json
{
  "extraKnownMarketplaces": {
    "foundry": { "source": { "source": "github", "repo": "rasmusloje/foundry" } }
  },
  "enabledPlugins": { "foundry@foundry": true }
}
```

…or interactively: `/plugin marketplace add rasmusloje/foundry` then
`/plugin install foundry@foundry`.

Then run **`/foundry:setup`** once — Linear team, your Linear login (→ user id for
self-assign), auto-labels, the `Foundry Type` group, work-kind labels, and the state mapping.
It writes `foundry.config` at the repo root. `foundry.config` and `.fire/` are the only
local files, both gitignored; your data lives in Linear. States map onto your team's
workflow.
