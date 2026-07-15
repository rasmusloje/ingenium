# launch-session.ps1 — foundry's launcher.
# Opens a NEW window running Claude Code in its own git worktree off the product
# repo, seeded with a task brief (composed by the /foundry:fire skill from a Linear
# issue + its approved Lavish plan). The launched session builds, then opens a PR.
#
# Ported from pre-prompt: the worktree / seed / pre-trust machinery is battle-tested.
#
# By hand:
#   powershell -File scripts\launch-session.ps1 -Name his-123 `
#     -SeedFile "<foundry>\.fire\his-123.txt"
# Resume:
#   powershell -File scripts\launch-session.ps1 -Name his-123 -Resume
#
# One-time first: run `claude` once in PRODUCT_REPO and accept the trust dialog,
# or --worktree/worktrees will refuse to run.

[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$Name,   # worktree name -> branch worktree-<Name>
    [string]$SeedFile,                       # required for a fresh launch (the task brief)
    [switch]$Resume,                         # resume an existing worktree session instead
    [string]$SessionId,                      # optional precise session id for resume
    [string]$Repo,
    [string]$FoundryRoot
)

$cfgRoot = if ($FoundryRoot) { $FoundryRoot } else { Split-Path -Parent $PSScriptRoot }
. (Join-Path $PSScriptRoot "read-config.ps1")
$cfg = Get-FoundryConfig -Root $cfgRoot
# foundry runs inside the product repo — derive it from git (cwd). Config PRODUCT_REPO,
# if present, is an optional override.
if (-not $Repo) { $Repo = (git rev-parse --show-toplevel 2>$null) }
if (-not $Repo) { $Repo = $cfg["PRODUCT_REPO"] }

$ErrorActionPreference = "Stop"
if (-not $Repo -or -not (Test-Path $Repo)) { throw "Product repo not found — run inside the git repo, or set PRODUCT_REPO." }

if ($Resume) {
    $wt = Join-Path $Repo ".claude\worktrees\$Name"
    if (-not (Test-Path $wt)) { throw "Worktree not found: $wt" }
    $cmd = if ($SessionId) { "claude --resume '$SessionId'" } else { "claude --continue" }
    Start-Process powershell -ArgumentList '-NoExit','-NoProfile','-Command', "Set-Location '$wt'; $cmd"
    Write-Host "Resumed Claude Code in worktree '$Name'."
    return
}

if (-not $SeedFile -or -not (Test-Path $SeedFile)) {
    throw "SeedFile required for a fresh launch (or pass -Resume): $SeedFile"
}
# Resolve to ABSOLUTE now: the launcher Set-Locations into the worktree before the seed
# is read, so a relative path would resolve against the worktree (where it isn't).
$SeedFile = (Resolve-Path $SeedFile).Path

# Pull latest on the base branch so the worktree starts from fresh code. A stale base is
# the bug this guards (worktree built without already-merged deps), so a failed pull
# ABORTS rather than silently branching from old code.
Write-Host "Pulling latest on base branch..."
$prevEAP = $ErrorActionPreference
$ErrorActionPreference = "Continue"
# Pull the current branch EXPLICITLY (origin <branch>): a bare `git pull --ff-only`
# occasionally fails with "Cannot fast-forward to multiple branches".
$baseBranch = (git -C $Repo rev-parse --abbrev-ref HEAD).Trim()
git -C $Repo pull --ff-only origin $baseBranch
$pullOk = $?
$ErrorActionPreference = $prevEAP
if (-not $pullOk) {
    throw "git pull failed (auth/network?). Launch aborted so the worktree isn't branched from stale base. Authenticate, run 'git -C $Repo pull --ff-only origin $baseBranch', then relaunch."
}

# Ensure the worktree exists.
$wtPath = Join-Path $Repo ".claude\worktrees\$Name"
if (-not (Test-Path $wtPath)) {
    git -C $Repo worktree add $wtPath -b "worktree-$Name"
}

# Pre-trust the worktree path in ~/.claude.json so the new window does NOT stall on the
# "Do you trust this folder?" prompt (a fresh worktree path is untrusted). Best-effort:
# never fail launch.
$trustPy = @'
import json, os, sys
p = os.path.expanduser("~/.claude.json")
repo, name = sys.argv[1], sys.argv[2]
try:
    d = json.load(open(p, encoding="utf-8"))
except Exception:
    sys.exit(0)
proj = d.setdefault("projects", {})
base = os.path.join(repo, ".claude", "worktrees", name)
for k in {base, base.replace("\\", "/"), base.lower(), base.lower().replace("\\", "/")}:
    proj.setdefault(k, {"allowedTools": [], "mcpServers": {}, "enabledMcpjsonServers": [],
        "disabledMcpjsonServers": [], "hasTrustDialogAccepted": True,
        "projectOnboardingSeenCount": 0, "hasCompletedProjectOnboarding": True})
    proj[k]["hasTrustDialogAccepted"] = True
tmp = p + ".tmp"
json.dump(d, open(tmp, "w", encoding="utf-8"), indent=2)
os.replace(tmp, p)
'@
try {
    $trustPy | python - $Repo $Name
    Write-Host "Pre-trusted worktree path in ~/.claude.json"
} catch {
    Write-Host "WARN: could not pre-trust worktree (continuing): $_"
}

# Compose the FULL seed: worktree-context header (fixes the real bug where a long/multiline
# prompt passed as a CLI arg gets truncated at the first quote on Windows PowerShell, and
# where subagents return main-repo paths) + the task brief. Claude is told to READ the file,
# so its content never touches the command line.
$header = @"
CRITICAL - WORKTREE CONTEXT
You are working in a git worktree, NOT the main repo.
  Worktree:  $wtPath
  Branch:    worktree-$Name
  Main repo: $Repo

ALL file reads, edits, greps, and globs MUST use paths under the worktree root above.
When subagents (Explore, etc.) return paths rooted at $Repo, rewrite them to
$wtPath before using them.

WHEN DONE: commit on branch worktree-$Name and open a PR (`gh pr create`), then
report the PR url. Move the Linear issue named in the brief to its Review state when
the PR is open, and to Done when it merges — the brief gives the exact state names.

"@
$brief = (Get-Content -Raw $SeedFile).Trim()
$fireDir = Join-Path $cfgRoot ".fire"
if (-not (Test-Path $fireDir)) { New-Item -ItemType Directory -Force $fireDir | Out-Null }
$seedComposed = Join-Path $fireDir "seed-$Name.txt"
($header + $brief) | Set-Content -Path $seedComposed -Encoding utf8

# Tiny launcher: start Claude with a SHORT instruction to read the seed file (no quotes /
# newlines / special chars in the arg, so it cannot be truncated at the native handoff).
$bootstrap = "Your complete task brief is in the file $seedComposed - read that ENTIRE file now (it is your first message and your full brief), then get started. Do not ask me to paste it."
$launcher = Join-Path $fireDir "run-$Name.ps1"
@"
Set-Location '$wtPath'
& claude --name '$Name' -- '$bootstrap'
"@ | Set-Content -Path $launcher -Encoding utf8

Start-Process powershell -ArgumentList '-NoExit','-NoProfile','-File', $launcher
Write-Host "Launched foundry worktree '$Name' (branch worktree-$Name) in a new window."
