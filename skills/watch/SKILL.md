---
name: watch
description: >-
  The control tab — one board for everything ingenium has in flight in this repo, kept
  current: it runs the reviews and fix rounds for the fired sessions and notifies you
  only when one needs you. Run it once in a second terminal tab and leave it open. Use
  when the user says "ingenium watch", "control tab", "watch what's in flight", "keep an
  eye on the fired sessions". Danish: "kontrolfane", "hold øje med det der kører",
  "overvåg sessionerne". A one-off "what's in flight?" → next.
---

# ingenium · watch

Fired sessions report here, not to the window they were fired from — so that window
stays one conversation. This tab does the legwork (reviews, fix rounds, updates against
base) and shows one board; the user looks when they want to, or when it notifies them.
One control tab per repo: agent view is machine-wide, but config, Linear states and `gh`
are per repo.

## 1. Load config
As `next` §1 — the same keys and the same ingenium set. Missing or holding
`<placeholders>` → `/ingenium:setup` first, and stop. Reply in the user's language (fall
back to `LANGUAGE`).

## 2. Sweep
Every issue of your ingenium set in `STATE_FIRING` / `STATE_REVIEW`, and every open PR
whose head is a `worktree-<slug>` branch — not only the ones the watch just reported.
One call reads all the PRs:
```
gh pr list --state open --json number,headRefName,headRefOid,mergeStateStatus,statusCheckRollup,isCrossRepository
```
Skip the ones from a fork, and count only the user's own verdicts and comments (fire §5,
*Whose words count*).
Read each as `next` §3 does, and **do** what `next` §3 would offer instead of reporting
it. The procedures are fire §5's:
- PR open, no verdict for its current head → its *Independent review* now, whatever
  the session's state; one already running for that head → leave it;
- session `done`, PR open → the *Fix loop* (the verdicts on the PR decide); behind base
  or `DIRTY` → send fire's *Update against base*;
- session `done`, no PR → fire §5's *done without a PR* (one nudge, once);
- `working`, `blocked`, merged, closed → nothing sent;
- in a stack (fire §Stacked: its own `.fire/<slug>.stack`, or one naming it as
  `parent=`) → fire §Stacked's *Keeping it current* instead of the behind-base check —
  this tab launches a queued one when its parent's PR opens, and sends restacks. A
  queued issue has no session on purpose: never "gone".

Findings go to a session **once per verdict** — never send the same ones again. Sent,
and no newer commit yet: if the session hasn't answered and no later watch has reported
it `done`, it hasn't picked them up — wait. If it has answered, or a later watch reports
it `done`, the round ended without a commit (findings about the PR text or the risk
label, or ones it disputes): re-review per fire §5 instead of waiting.

Two things this tab never does on its own:
- **relaunch a dead session** (no row, or `failed`) — it sits under *needs you* until
  the user says "relaunch <ISSUE>" (fire §Relaunch);
- **touch a foreground build** (`.fire/<slug>.here` exists, fire §Here) — listed, never
  messaged, never relaunched.

Merged work is `morning`'s to close (morning §2) — leave it.

## 3. The board
After every sweep, print one board. It is all this tab says, plus at most one line per
action it took ("PRO-205: review fail — 2 findings sent"). Groups in this order, empty
ones left out, one line per issue:

```
needs you
  PRO-210  Checkout total ignores the voucher     blocked · waiting on your answer   claude attach <id>
  PRO-205  Export orders as CSV                   PR #88 · risk:high · review fail   fix round 1 of 2 running
  PRO-212  Nightly sync retries on 429            session gone                       say "relaunch PRO-212"
running
  PRO-211  Search: typo-tolerant product names    working
  PRO-208  Settings page loads user prefs once…   fix round 1 of 2
ready to merge
  PRO-204  Login link expires after 15 minutes    PR #87 · risk:low · review pass
foreground (own tab)
  PRO-199  Onboarding checklist on the dashboard
```

- Every line: the identifier, then its Linear title (cut to 40 characters, `…` when
  cut, padded so the columns line up), then the rest.
- The PR's latest verdict decides before the session's state: `pass` for the current
  head with green CI is **ready to merge**, also when the session is `blocked` or `done`.
- **needs you** — session `blocked` (unless ready to merge); latest verdict `fail`
  (also while its fix round runs — the line says so); fix loop exhausted; session gone
  or `failed`; done without a PR after the one nudge; PR closed without merging; a
  message held for approval in the fired session. Each line ends with the one thing to
  do.
- **running** — `working`; a review in progress; a `concerns` fix round in progress;
  updating against base; `queued on <PARENT-ID>` (stacked, waiting for its parent's PR).
- A stacked issue's line adds `stacked on <PARENT-ID>`.
- **ready to merge** — PR open, latest verdict `pass` for its current head, CI green;
  show its `risk:` label, `not run` when the verdict says the reviewer couldn't run it,
  `· N nits` / `· N pre-existing` when the verdict has any, and `· session blocked`
  when it is.
- **foreground (own tab)** — the marker exists; add its PR once it has one.

Merged PRs are not on the board: one trailing line, "N merged — `morning` closes them".
Nothing in flight → `nothing in flight`.

## 4. Notify
When an issue **enters** *needs you* — it wasn't there on the previous board — send one
desktop notification with the PushNotification tool: one line, what to act on first
(`PRO-210 blocked · waiting on your answer`). Once per issue per entry; nothing else
notifies — not a pass, not a finished session, not a fix round. No such tool in this
session → the board is the only signal; say so once.

## 5. Sleep
First, one more look at agent view for every session this sweep sent work to: `done`
again with commits newer than its latest verdict → its round finished while the sweep
ran. The watch reports changes from what it saw last (`done`), so it would stay silent —
sweep that issue again (§2) before sleeping.

Run `ingenium-launch -Watch` with Bash `run_in_background: true` — one watch for every
fired session in the repo; never start a second while one runs. It polls every 20 s
(`INGENIUM_WATCH_INTERVAL` overrides) and exits with an `ingenium-watch <name>: <state>`
line per session that is new, `done`, `blocked`, `failed` or `gone`, and a line per
event on a fired branch's PR: `pr #88 opened`, `pr #88 head 1a2b3c4`,
`pr #88 checks success|failure`, `pr #88 merged|closed`. When it returns → §2 again.
`ingenium-watch: error` → agent view or `gh` can't be read: say so and stop looping.

The user can type here at any time ("relaunch <ISSUE>", "fix the comments on <ISSUE>"):
do it with fire's procedures, then print the board again.

Closing this tab loses nothing: review and fix-loop state live on the PR, so `next`,
`morning` or the next `/ingenium:watch` carry on from there.
