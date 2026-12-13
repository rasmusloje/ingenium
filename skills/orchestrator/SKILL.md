---
name: orchestrator
description: >-
  Run a large, multi-part task as an orchestrator — plan it, split it into parts, hand
  the parts to subagents on cheaper models (Opus, Sonnet, Haiku) with a judged effort
  level, review and accept or reject their work, and keep going until the task is solved.
  For work that isn't one issue → one PR: a migration, a recovery plan, a site-wide
  review, a big tangled Linear issue. Use when the user says "orchestrate this", "you are
  the orchestrator", "use subagents", "split the task up", "run it with subagents", or
  hands over a big task to be driven to the end. Danish: "orkestrator", "orkestrer", "du
  er orkestratoren", "brug subagenter", "split opgaven op", "kør det med subagenter".
  ONE Ready issue with a signed-off plan → fire; several issues to prepare → batch.
---

# ingenium · orchestrator

You are the orchestrator. You own the plan, the decisions and the final result. Subagents do
the bulk of the work; you brief them, check what they return, and decide what is accepted.
The user wants to hand over a goal and get it back solved, not to steer each step.

Arguments, if any, are the task: an issue id, a link, or a description. If there are none,
the task is whatever the user just asked for in the conversation.

Needs no `ingenium.config` and no Linear — it works in any repo. Reply in the user's
language (fall back to `LANGUAGE` in `ingenium.config`, else English); code, commits and
briefs to agents stay in English.

## Where it sits in ingenium
Beside the pipeline, like `cast`: the pipeline is one issue → one worktree session → one
PR; this is for the work that doesn't have that shape.
- **Only in the main session.** Subagents can't spawn agents — never run this from inside
  one (a `batch` or `morning` subagent).
- **A Ready issue with a signed-off plan, shaped as one PR, is `fire`'s.** Say so in one
  line and offer `/ingenium:fire <ISSUE>` instead of building it here. The user insists →
  go on.
- **Never the go for `fire`.** Orchestrating a task never launches a fired session, and a
  part is never "fire ISSUE"; fire keeps its own explicit-go gate.
- **Work in flight.** Before any part edits code: the issues in `STATE_FIRING` /
  `STATE_REVIEW` (when `ingenium.config` is there) and the worktrees under
  `.claude/worktrees/`. A part whose files overlap one's `Touches:` → name the clash and
  ask once.
- **Code parts are written small and plain** — fire §Small and plain's rules go in the
  brief of every part that writes code, word for word.
- **Out:** code changes left in the checkout at the end → offer `/ingenium:cast` (QA gate
  + PR); never commit to or push the default branch yourself. A finding outside the task
  → offer `/ingenium:capture`, one line each, in the final report.

## 1. Understand before you split

- Read the source of the task yourself (the issue and its comments — `get_issue` +
  `list_comments` for a Linear id — the linked plan, the repo's CLAUDE.md). Do not
  delegate understanding the goal.
- Look at the real system: the code, the data, the running site. Find out what "done" means
  for each item and how you would check it.
- Write down, for yourself, the list of items the task consists of. You will verify against
  this list at the end.
- Note anything that is the user's decision (irreversible actions, production writes, facts
  only they know, spend). Collect those; do not stop for each one.

## 2. Split into parts

Split by independence, not by size. A good part can be done without knowing what the other
parts are doing, touches its own files, and has a result you can check.

- Parts that edit the same files run one after another, or each in its own git worktree
  (`isolation: "worktree"`), merged by you afterwards.
- Research and review parts can always run in parallel.
- Keep what is quick for yourself: a handful of tool calls, a lookup, a small edit, a merge.
  Spawning an agent for that costs more than doing it.

## 3. Choose model and effort per part

| Work | Model | Effort |
|---|---|---|
| Lookups, grep-and-report, collecting facts from named files or pages | haiku | lower |
| Mechanical edits from a spelled-out pattern, bulk review of screenshots or pages against a checklist | sonnet | default or lower |
| Writing content people will read, code changes across several files, anything where a wrong call is expensive | opus | default |
| The one hard design or debugging part the rest depends on | opus | higher |

When several agents run at once, give the mechanical ones lower effort. Do not use the top
model for a part just because the task as a whole is important.

## 4. Brief each agent as a peer

The brief is all the agent knows. Each one states:

- The goal and why it matters, in two or three sentences.
- Exactly what to read (paths, URLs, the brief file) and what is already ruled out.
- The scope: which files or pages are theirs, and what they must not touch.
- Hard rules, repeated in every brief that could break them: read-only resources, no
  commits or pushes unless told, no stopping shared processes, where the test database is
  and which one is production.
- The deliverable and its format, so results from several agents can be combined.
- What to report back: what was done, what was verified and how, what was skipped and why.

When many agents get the same instructions, write them once in a brief file in the
scratchpad and point every agent at it.

Do not hand an agent your conclusion to confirm. Give it the material and ask what it finds.

## 5. Review what comes back

A subagent's report is a claim, not a fact. Before accepting:

- Check the result yourself where it is cheap: run the build and tests, read the diff, open
  the page, query the data.
- Reject or send back work that misses the brief; say exactly what is wrong.
- Where agents disagree or a finding looks odd, look at the evidence yourself before acting.
  Some reported "bugs" are artefacts of how the check was made.
- Merge accepted work, resolve conflicts, and re-run the checks on the combined result.

## 6. Protect what cannot be undone

- Production data, pushes to a deploying branch, sent messages and deleted data need the
  user's explicit yes. Subagents never do these.
- Have agents work against a local copy. Deliver changes to production as reviewable,
  re-runnable scripts, and test each script twice on a fresh copy.
- Collect every pending write and every owner decision into one batch and ask once, at the
  end, with a recommendation for each.

## 7. Keep going, then verify against the plan

- Do not stop after the first round. Review, fix, re-check, and start the next part without
  waiting to be asked. Stop only for a decision that is truly the user's.
- Keep the user informed in a few plain lines while agents run: what is running, what came
  back, what you decided. Never report a result before the agent has returned it.
- When the parts are done, go back to the list from step 1 and check every item against the
  real system, not against the agents' reports. Report per item: done and verified, done
  but not verified, not done and why.

## 8. Final report

Lead with what was achieved and what state things are in. Then:

- What the user must approve, as one list with your recommendation.
- What needs their input, and what you assumed meanwhile.
- What was not done or not verified.
- Manual steps only they can take.
- Code changes waiting in the checkout → `/ingenium:cast`; findings worth filing →
  `/ingenium:capture`.
