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

$ErrorActionPreference = "Stop"
# foundry runs inside the product repo — derive it from git (the current dir is in it).
if (-not $Repo) { $Repo = (git rev-parse --show-toplevel 2>$null) }
if (-not $Repo -or -not (Test-Path $Repo)) { throw "Product repo not found - run this inside the git repo." }
$cfgRoot = if ($FoundryRoot) { $FoundryRoot } else { $Repo }

# This launcher is normally invoked from INSIDE a Claude Code session (the `fire` skill runs
# it through a tool subprocess), and Claude Code exports CLAUDE_CODE_CHILD_SESSION=1 into
# those subprocesses. Start-Process inherits the environment, so without this the new window
# boots believing it is a nested child session and silently turns transcript saving OFF —
# which then breaks `claude --continue` and /resume for the very session we just launched.
# Scrub the marker and force persistence in the spawned shell, before claude starts.
$script:ClearChildMarker =
    "Remove-Item Env:CLAUDE_CODE_CHILD_SESSION -ErrorAction SilentlyContinue; " +
    "`$env:CLAUDE_CODE_FORCE_SESSION_PERSISTENCE = '1'"

if ($Resume) {
    $wt = Join-Path $Repo ".claude\worktrees\$Name"
    if (-not (Test-Path $wt)) { throw "Worktree not found: $wt" }
    $cmd = if ($SessionId) { "claude --resume '$SessionId'" } else { "claude --continue" }
    Start-Process powershell -ArgumentList '-NoExit','-NoProfile','-Command', "$script:ClearChildMarker; Set-Location '$wt'; $cmd"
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
# "Do you trust this folder?" prompt (a fresh worktree path is untrusted). Pure PowerShell
# so it needs no external runtime and works under pwsh on macOS/Linux too. Best-effort:
# never fail launch.
try {
    $cfg = Join-Path $HOME ".claude.json"
    if (Test-Path $cfg) {
        # -AsHashTable: plain ConvertFrom-Json refuses JSON whose keys differ only in
        # casing (real-world claude.json: 'C:/projects/x' vs 'C:/Projects/x'). pwsh-only
        # parameter; on the 5.1 fallback this throws into the catch = same best-effort skip.
        $json = Get-Content -Raw $cfg | ConvertFrom-Json -AsHashTable
        if (-not $json.ContainsKey('projects')) { $json['projects'] = @{} }
        # claude.json can key the same Windows path several ways; on macOS it's just the one.
        $variants = @($wtPath, ($wtPath -replace '\\', '/'), $wtPath.ToLower(),
                      ($wtPath.ToLower() -replace '\\', '/')) | Select-Object -Unique
        foreach ($k in $variants) {
            if (-not $json.projects.ContainsKey($k)) {
                $json.projects[$k] = @{
                    allowedTools = @(); mcpServers = @{}; enabledMcpjsonServers = @()
                    disabledMcpjsonServers = @(); hasTrustDialogAccepted = $true
                    projectOnboardingSeenCount = 0; hasCompletedProjectOnboarding = $true
                }
            } else {
                $json.projects[$k]['hasTrustDialogAccepted'] = $true
            }
        }
        # -Depth 100: ConvertTo-Json defaults to 2 and would flatten the rest of the config.
        # UTF8Encoding($false): no BOM, which JSON parsers can choke on.
        $tmp = "$cfg.tmp"
        [System.IO.File]::WriteAllText($tmp, ($json | ConvertTo-Json -Depth 100),
            (New-Object System.Text.UTF8Encoding($false)))
        Move-Item -Force -LiteralPath $tmp -Destination $cfg
        Write-Host "Pre-trusted worktree path in ~/.claude.json"
    }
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
$script:ClearChildMarker
Set-Location '$wtPath'
& claude --name '$Name' -- '$bootstrap'
"@ | Set-Content -Path $launcher -Encoding utf8

Start-Process powershell -ArgumentList '-NoExit','-NoProfile','-File', $launcher
Write-Host "Launched foundry worktree '$Name' (branch worktree-$Name) in a new window."
