---
name: setup
description: >-
  First-run setup for ingenium — interview the user, write ingenium.config, prepare the
  team's Linear taxonomy (type group, work-kind labels, state mapping). Use when the
  user says "set up ingenium", "configure ingenium", "ingenium first run". Danish: "sæt
  ingenium op", "konfigurer ingenium". Offer it automatically whenever ingenium.config is
  missing or still holds <placeholders> — nothing else works until it's filled.
---

# ingenium · setup

Write `ingenium.config` at the product-repo root and prepare your team's Linear
taxonomy. Run first, once per repo (the config is gitignored; your data lives in Linear).

## 0. Prereqs — the enrich toolchain
Recommended, not required: mattpocock-skills (`grilling`, `domain-modeling`). ingenium
never invokes them — enrich §3 spells out its own method — but enrich suggests one when
a spec stays uncertain, so if they're missing, mention them once and carry on. Required: `git`, `gh` (logged in: `gh auth status`),
`python3` (check it runs — `python3 -c 1` — Windows' Store stub exists but doesn't) and
the Linear MCP; stop and say which is missing.

## 1. Team
`list_teams`. One → use it; several → ask which team ingenium captures into. Store
`LINEAR_TEAM_ID`.

## 2. Your Linear identity (self-assign)
Ask for the Linear login — email or name; it may differ from the agent-harness login,
so don't assume. `list_users`, confirm the match. Store `LINEAR_USER` and the resolved
`LINEAR_USER_ID`. Every ingenium issue is assigned to this id.

## 3. Auto-labels (ownership)
Ask which labels to stamp on ALL ingenium issues — usually one personal tag (e.g.
`@rasmus`); "none" is allowed. Resolve each via `list_issue_labels`; create missing
ones (`create_issue_label`, team scope) after confirming. Store `AUTO_LABELS`.

## 4. Ingenium Type group — what a thought IS
Offer a mutually-exclusive input-type group. Default members: `Idea`, `Observation`,
`Feedback`. Create idempotently:
- group: `create_issue_label(name="Ingenium Type", isGroup=true, teamId=…)` if absent;
- members: `create_issue_label(name=<t>, parent="Ingenium Type", teamId=…, color=…)`.
Store the members in `TYPES`.

## 5. Work kinds — what it turns INTO
What an item becomes at enrich. Reuse existing team labels — default `Bug`, `Feature`,
`Improvement` (check `list_issue_labels` first; create only what's missing, with
confirmation). Store `WORK_KINDS`.

## 6. State mapping — the pipeline stages
`list_issue_statuses` for the team. Show them; confirm which state means each stage,
and store each by name:
- `STATE_CAPTURED` — capture lands here (e.g. Backlog)
- `STATE_READY`    — enriched & fireable (e.g. Todo)
- `STATE_FIRING`   — session launched (e.g. In Progress)
- `STATE_REVIEW`   — PR open (e.g. In Review)
- `STATE_DONE`     — merged (e.g. Done)

## 7. Language
Ask the reply `LANGUAGE`. No product-repo path is needed — ingenium runs inside the
repo, and the launcher derives it from git.

## 8. Autopilot — an explicit opt-in
Ask: may `morning` enrich **and fire** no-think captures on its own, and how many per
morning? Explain it in two lines: only issues with no UI / data-model / security /
system-design question qualify, the PR is still the user's gate, and each miss shrinks
the budget for 14 days. Recommend `0` (off) for a new repo and raising it once the
user trusts the reviews. Store `AUTOPILOT_MAX`; `DUE_SOON_DAYS` stays at its default (3)
unless they ask.

Then one line: `morning`'s checks can be tuned per repo in `.claude/ingenium-morning.md`
(`## Verify with` / `## Also check` / `## Skip`) — offer to write it now if the user
names where errors and data live (error tracker, read-only DB, CI).

## 9. Full test suite — CI or local
A fired session runs only the affected tests; who runs the full suite differs per repo,
so ask once instead of guessing every fire. Look first, on `origin/<default branch>`
after a `git fetch` — not the local checkout, which may be behind (`git ls-tree` /
`git show origin/<base>:<path>`): `.github/workflows/*.yml` (and other CI configs —
`azure-pipelines.yml`, `.circleci/`, `.gitlab-ci.yml`, `Jenkinsfile`, `.buildkite/`). It counts as PR CI only when it runs on an ordinary PR against the
default branch (a `pull_request` trigger whose `branches` / `paths` filters don't leave
most PRs out) **and** runs the test suite itself — not just lint or build.
Propose the answer, naming what you found ("`ci.yml` runs `npm test` on PRs to main →
CI runs the full suite?"), and let the user correct it — integration tests only nightly,
tests that need secrets PRs don't get, CI too slow to wait on → `local`. Store
`FULL_SUITE` = `ci` | `local`; nothing found → `local`.

## 10. Write it
Write `ingenium.config` at the repo root (`KEY = value`); add `ingenium.config`, `.fire/`
and `.claude/worktrees/` to the repo's `.gitignore` so they stay private and fired
worktrees never show up as untracked files. Read the values back to
confirm. Now they're ready: "capture a thought" creates the first issue.

Setup only configures — don't create issues here.
