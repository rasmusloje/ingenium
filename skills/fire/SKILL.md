---
name: fire
description: >-
  Launch a real Claude Code coding session for a Ready, unblocked Linear issue — spins
  a git worktree off the repo, seeds it with the issue + its signed-off plan, and the
  session builds and opens a PR. Use when the user says "fire ISSUE", "launch ISSUE",
  "start work on ISSUE", "kick off ISSUE", "open a worktree for this", or "let's build
  this now". foundry's execution end.
---

# foundry · fire

A Ready, unblocked Linear issue → a live coding session in its own worktree → a PR.

## Standing rule — explicit go only
NEVER launch without an explicit "fire / launch / kick off / start work" for a
**specific** issue. Anything vaguer means PREPARE (read it, show the seed, confirm),
then ASK. If intent is at all ambiguous, stop and confirm.

## 1. Load config & the issue — the gate
Read `foundry.config` from the repo root (`STATE_READY`, `STATE_FIRING`, `STATE_REVIEW`, `STATE_DONE`).
`get_issue`. **Refuse unless BOTH hold:**
- state == `STATE_READY` (Todo) with a signed-off plan. Still Backlog → not enriched;
  offer `/foundry:enrich`.
- **no open blockers** — check its `blocked-by` relations; if any blocker isn't
  `STATE_DONE`, refuse and name what it waits on. Blocked work never fires.

## 2. Compose the seed (self-contained brief)
Write the brief to `<repo>/.fire/<name>.txt` (`<name>` = slug of the identifier,
HIS-123 → `his-123`; `.fire/` is gitignored). Include:
- identifier + title
- the description as enrich left it (signed-off plan, acceptance criteria, `## Docs`,
  `Touches:`), plus the linked Linear document if the plan lives there instead — the plan
  **once**, `### Task N` headings intact; for a sub-issue, its scope boundary (owns /
  doesn't / shared contract)
- the `**Design:**` and `**Visual plan:**` links, if the description has them — they are
  the design reference; read them with the Artifact tool
- say it outright: **the plan is already approved by the user** — that sign-off is
  brainstorming's gate, so go straight to execution with
  **superpowers:subagent-driven-development** — this brief file is its `PLAN_FILE` (TDD,
  review between tasks) — + **ponytail** (laziest thing that works). No brainstorming,
  no new plan.
- the plan's `## Docs` section, if any: write those `CONTEXT.md` entries and ADRs (next
  free number in `docs/adr/`) in the same PR
- when the PR is open, move `<identifier>` to `STATE_REVIEW`; on merge, `STATE_DONE`
The session stands alone, but it CAN use the Linear MCP (available in the repo) with the
identifier above.

## 3. Launch
```
foundry-launch -Name <name> -SeedFile .fire/<name>.txt
```
`foundry-launch` is on PATH when the plugin is enabled (so the skill needn't know the
plugin's install path). It derives the repo from git, pulls the base branch, composes
the seed, and starts a **background** session in its own worktree
(`.claude/worktrees/<name>`, branch `worktree-<name>`, created and trusted by
`claude -w`). It prints a session id and returns at once — no window opens.
The session builds and opens a PR.

Then tell the user how to watch it: press `←` on an empty prompt (or run `claude agents`)
for agent view — `Space` peeks at a row, `Enter` attaches, `←` comes back.

## 4. Mark it firing
Move the issue `STATE_READY` → `STATE_FIRING` (Todo → In Progress) and comment the
worktree + branch (`worktree-<name>`).

## 5. Watch it
Right after marking it firing, arm a watch in THIS session, so the user doesn't have to
poll: run `foundry-launch -Name <name> -Watch` with Bash `run_in_background: true`
(one per fired issue). It checks agent view every minute and exits with one line
the moment the session needs a human: `foundry-watch <name>: done|blocked|gone`, plus
the PR url once one exists. When it returns, tell the user:
- **done** → the PR link, and whether the issue reached `STATE_REVIEW` (move it there
  if the session didn't).
- **blocked** → it's waiting on input: attach from agent view. Re-arm the watch once
  the user says it's moving again.
- **gone** → the session stopped without finishing; offer to relaunch.

The watch lives as long as this session does; if the user closes it, they check in
agent view instead.

## Check on it
Fired sessions stay alive in the background, so there is nothing to relaunch — attach
from agent view. To report on them WITHOUT attaching, read `claude agents --json`: every
session on the machine, with `name`, `cwd`, `status` (idle/busy) and `state` (`working`,
`done`, `blocked` = waiting on input). Filter `cwd` to this repo's worktrees and match
`name` to the issue slug. Don't read `claude logs <id>` — raw ANSI screen capture, huge.

`foundry-launch -Name <name> -Resume` just prints those instructions. `next` lists
what's mid-flight.

## Parallel
Fire a conflict-free batch from `next` (disjoint `Touches:` footprints) into separate
worktrees at once; they merge back cleanly. They queue up as rows in agent view. Prefer
small tasks; large ones solo.
