---
name: cast
description: >-
  Pour loose work into a PR — take this session's changes (made straight on main,
  exploring), move them into a fresh worktree off origin, run fire's full QA gate,
  commit, push and open a PR; anything else dirty on local main stays put. Git only, no
  Linear. Use when the user says "cast this", "ship these changes", "make a PR of this",
  "move this to a branch", "I did it on main". Danish: "lav en PR af det her", "flyt det
  til en branch", "jeg lavede det på main". Planned work from Linear → fire.
---

# ingenium · cast

Loose changes on main → a worktree off `origin/<base>` → the QA gate → a PR.
`fire` is work that's planned; `cast` is work that already happened. Reply in the user's
language (fall back to `LANGUAGE` in `ingenium.config`, else English).

## 1. Pick the changes
`git status --porcelain` + the session's own history of edits. Sort every dirty path:
- **session's** — this session created, edited or deleted it → goes.
- **not the session's** — the user's own edits, other tools → stays on local main.
- **both** (the session edited a file the user had already changed) → ask once, per
  file: whole file goes or stays. Never split hunks.
Also check `git log origin/<base>..HEAD`: commits this session made on local main → they
go too (cherry-picked in §3); the user's own local commits stay.
Nothing of the session's → say so and stop. Show the two lists (goes / stays) in one
short message and carry on — no yes needed unless something was ambiguous.

## 2. Name it
A 2–4 word kebab slug from what the diff does (`launch-watch-flag`). Taken already
(`.claude/worktrees/<slug>` exists, or `git ls-remote --heads origin worktree-<slug>`
answers) → add `-2`. Same layout as fire — worktree `.claude/worktrees/<slug>`, branch
`worktree-<slug>` — so `next` and `morning` pick it up, and morning cleans it up after
merge.

## 3. Move them
`<base>` = the default branch (`git symbolic-ref --short refs/remotes/origin/HEAD`).
```
git fetch origin <base>
git stash push -u -m "cast <slug>" -- <session paths>
git worktree add -b worktree-<slug> .claude/worktrees/<slug> origin/<base>
git -C .claude/worktrees/<slug> stash pop
```
The stash is shared between worktrees, so the pop lands the changes in the new one;
local main keeps everything that isn't the session's. Session commits from §1 →
`git -C .claude/worktrees/<slug> cherry-pick <shas>` before the pop; they stay on local
main too — say so and offer `git reset` of just those commits, never do it unasked.
**Pop conflicts** → the changes were built on something `origin/<base>` doesn't have
(unpushed commits, or the user's local edits). The stash is kept, nothing is lost:
resolve if the conflict is mechanical; if the change depends on the local-only work, stop
and ask — cast that work too, or rebuild the change without it.
From here on, work only inside `.claude/worktrees/<slug>` (absolute paths, `git -C`).

## 4. QA gate + PR
Run fire §2 steps 5–7 in this session, against the worktree — the full gate, nothing
skipped: affected tests + lint/typecheck (the full suite per `FULL_SUITE`, resolved as in
fire §1), `/code-review high --fix` (two rounds max),
`/security-review` when relevant, `/run` + screenshots for UI (then stop the app), **tests have teeth**,
update against base. Exploratory work usually has no tests yet → write them now, one per
behaviour the change adds, before the teeth check. No test runner → fire's manual proof.
Commit in small logical commits (message says what + why), `git push -u origin
worktree-<slug>`, `gh pr create` with fire's body — risk line first, `## Proof`,
`## Review`, `## How to try it` (`## Deviations` doesn't apply: there was no plan) — and
the risk label. Then fire §2 step 9: wait for PR CI and fix it if it goes red.
Last, write `.fire/<slug>.txt` (gitignored): the PR url, what the change does, the
resolved `FULL_SUITE`, and "follow fire §2 steps 5–7 for any fix". It's the brief `morning` / `next` relaunch from if
the PR comes back with findings.

## 5. Report
The PR link, its risk label, what stayed on local main, and the worktree path. Then run
fire §5's **independent review** on the PR (the issue part doesn't apply — the reviewer
gets the PR body, `gh pr diff` and the worktree's path) and give the verdict.
