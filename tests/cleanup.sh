#!/usr/bin/env bash
# Self-check for `ingenium-launch -Cleanup`, the one destructive path in the launcher.
# Fakes `gh` and `claude` on PATH; a throwaway git repo stands in for the product repo.
#   bash tests/cleanup.sh        -> prints one line per case, exits 1 on any failure
set -u
L="$(cd "$(dirname "$0")/.." && pwd)/bin/ingenium-launch"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
win() { if command -v cygpath >/dev/null; then cygpath -w "$1"; else echo "$1"; fi; }
mkdir -p "$T/bin"
printf '#!/usr/bin/env bash\ncat "%s/pr"\n' "$T" > "$T/bin/gh"
printf '#!/usr/bin/env bash\nif [ "$1" = agents ]; then cat "%s/agents.json"; else echo "$*" >> "%s/claude.log"; fi\n' "$T" "$T" > "$T/bin/claude"
chmod +x "$T/bin/"*; export PATH="$T/bin:$PATH"

agents() {  # agents kind:state:id ...  (interactive rows: no state, and a pid for an id)
  python3 - "$(win "$T/agents.json")" "$(win "$T/r/.claude/worktrees/his-1")" "$@" <<'PY'
import json, sys
out, wt, specs = sys.argv[1], sys.argv[2], sys.argv[3:]
rows = []
for s in specs:
    kind, state, i = s.split(':')
    if kind == 'interactive': rows.append({'kind': kind, 'pid': i, 'status': 'idle', 'cwd': wt})
    else: rows.append({'kind': kind, 'state': None if state == '-' else state, 'id': i, 'cwd': wt})
json.dump(rows, open(out, 'w'))
PY
}
fresh() {
  rm -rf "$T/r" "$T/claude.log"; git init -q -b main "$T/r"
  git -C "$T/r" commit -q --allow-empty -m init
  git -C "$T/r" worktree add -q .claude/worktrees/his-1 -b worktree-his-1
  agents background:done:bg1
}
pr() { echo "$1 7 ${2:-$(git -C "$T/r" rev-parse worktree-his-1)}" > "$T/pr"; }
fail=0
check() {  # check <name> <want rc> <want worktrees left> [flag]
  (cd "$T/r" && bash "$L" -Name his-1 -Cleanup ${4:-} >/dev/null 2>&1); rc=$?
  left=$(git -C "$T/r" worktree list | wc -l | tr -d ' ')
  if [ "$rc" = "$2" ] && [ "$left" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1 (rc=$rc worktrees=$left)"; fail=1; fi
}

fresh; pr OPEN;                                             check "open PR refused" 1 2
fresh; pr MERGED; agents interactive:-:4242 background:done:bg1; check "interactive session inside refused" 1 2
fresh; pr MERGED; agents background:working:bg1;            check "working session refused" 1 2
fresh; pr MERGED; touch "$T/r/.claude/worktrees/his-1/x";   check "uncommitted work refused" 1 2
fresh; pr MERGED; git -C "$T/r/.claude/worktrees/his-1" commit -q --allow-empty -m extra
                                                            check "commit the PR never had refused" 1 2
fresh; git -C "$T/r" checkout -q -b upd worktree-his-1; git -C "$T/r" commit -q --allow-empty -m "Update branch"
pr MERGED "$(git -C "$T/r" rev-parse upd)"; git -C "$T/r" checkout -q main
                                                            check "GitHub 'Update branch' accepted" 0 1
fresh; pr MERGED; touch "$T/r/.claude/worktrees/his-1/x";   check "-Discard drops leftovers" 0 1 -Discard
fresh; pr CLOSED;                                           check "closed PR refused" 1 2
fresh; pr CLOSED;                                           check "closed PR + -Discard removed" 0 1 -Discard
fresh; pr MERGED;                                           check "merged + clean removed" 0 1
[ "$(cat "$T/claude.log")" = "rm bg1" ] && echo "ok   only the background session removed" \
  || { echo "FAIL claude calls: $(cat "$T/claude.log")"; fail=1; }
exit $fail
