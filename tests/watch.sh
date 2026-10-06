#!/usr/bin/env bash
# Self-check for `foundry-launch -Watch`: which session changes wake the control tab.
# Fakes `gh` and `claude` on PATH; a throwaway git repo stands in for the product repo.
#   bash tests/watch.sh          -> prints one line per case, exits 1 on any failure
set -u
L="$(cd "$(dirname "$0")/.." && pwd)/bin/foundry-launch"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
win() { if command -v cygpath >/dev/null; then cygpath -w "$1"; else echo "$1"; fi; }
mkdir -p "$T/bin" "$T/other"
printf '#!/usr/bin/env bash\necho https://pr/7\n' > "$T/bin/gh"
printf '#!/usr/bin/env bash\n[ "$1" = agents ] && cat "%s/agents.json"\n' "$T" > "$T/bin/claude"
chmod +x "$T/bin/"*; export PATH="$T/bin:$PATH"
export FOUNDRY_WATCH_INTERVAL=0.2
git init -q -b main "$T/r"; git -C "$T/r" commit -q --allow-empty -m init
mkdir -p "$T/r/.fire"; : > "$T/r/.fire/seed-his-1.txt"

agents() {  # agents id:worktree:state ...  ("@his-1" = a worktree of some other repo,
            # "~his-1" = named his-1 but still sitting at the repo root)
  python3 - "$(win "$T/agents.json")" "$(win "$T/r")" "$(win "$T/other")" "$@" <<'PY'
import json, os, sys
out, repo, other, specs = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]
rows = []
for s in specs:
    i, wt, st = s.split(':')
    root, name = (other if wt.startswith('@') else repo), wt.lstrip('@~')
    rows.append({'id': i, 'kind': 'background', 'state': st, 'name': name,
                 'cwd': root if wt.startswith('~') else os.path.join(root, '.claude', 'worktrees', name)})
json.dump(rows, open(out, 'w'))
PY
}
forget() { rm -f "$T/r/.fire/watch.state"; }
run() {  # run <launcher args>: sets $out and $rc; a watch still going after 4 s (TRIES half-seconds) is killed, rc=running
  (cd "$T/r" && exec bash "$L" "$@" > "$T/out" 2>&1) & pid=$!
  for _ in $(seq "${TRIES:-8}"); do kill -0 "$pid" 2>/dev/null || break; sleep 0.5; done
  if kill -0 "$pid" 2>/dev/null; then kill "$pid"; wait "$pid" 2>/dev/null; rc=running
  else wait "$pid"; rc=$?; fi
  out="$(cat "$T/out")"
}
fail=0
says() {  # says <name> <the lines the watch must exit with>
  run -Watch
  if [ "$rc" = 0 ] && [ "$out" = "$2" ]; then echo "ok   $1"; else echo "FAIL $1 (rc=$rc out=$out)"; fail=1; fi
}
quiet() {  # quiet <name>: the watch must keep running and print nothing
  run -Watch
  if [ "$rc" = running ] && [ -z "$out" ]; then echo "ok   $1"; else echo "FAIL $1 (rc=$rc out=$out)"; fail=1; fi
}

agents a1:his-1:working;  says  "new session reported"             "foundry-watch his-1: working"
agents a1:his-1:done;     says  "working to done reported"         "foundry-watch his-1: done · PR https://pr/7"
                          quiet "unchanged state stays quiet"
agents a1:his-1:working;  quiet "back to working stays quiet"
agents a1:his-1:done;     says  "done-working-done reported again" "foundry-watch his-1: done · PR https://pr/7"
agents a1:his-1:blocked;  says  "blocked reported"                 "foundry-watch his-1: blocked"
agents a1:his-1:failed;   says  "failed reported"                  "foundry-watch his-1: failed"
agents;                   says  "vanished session reported gone"   "foundry-watch his-1: gone"

forget; agents a1:his-1:working; run -Watch   # the control tab saw it working, then was busy
agents a1:his-1:blocked;  says  "change while no watch ran is reported on next arm" "foundry-watch his-1: blocked"

agents a1:his-1:done;     FOUNDRY_WATCH_INTERVAL=30 \
                          says  "a change is reported before the first sleep" "foundry-watch his-1: done · PR https://pr/7"

forget; agents a1:his-1:working a2:his-1:blocked; run -Watch   # keyed by worktree, a2 would hide a1's change
agents a1:his-1:done a2:his-1:blocked
                          says  "two sessions in one worktree both tracked" "foundry-watch his-1: done · PR https://pr/7"
forget; agents e1:~his-1:blocked
                          says  "session still at the repo root is matched by name" "foundry-watch his-1: blocked"
: > "$T/r/.fire/seed-his-3.txt"   # several lines in one round: none may lose its PR (CRLF from Windows python)
forget; agents a1:his-1:done d1:his-3:done
                          says  "two sessions done in one round both carry their PR" \
                                "foundry-watch his-1: done · PR https://pr/7
foundry-watch his-3: done · PR https://pr/7"
forget; agents b1:his-2:blocked;  quiet "worktree without a seed ignored"
forget; agents c1:@his-1:blocked; quiet "other repo's session ignored"

forget; rm -f "$T/agents.json"; TRIES=40 FOUNDRY_WATCH_INTERVAL=0 run -Watch   # five failing rounds: give it time
if [ "$rc" = 1 ] && [ "$out" = "foundry-watch: error - can't read claude agents --json (python3 missing?)" ]
then echo "ok   unreadable agent view errors out"; else echo "FAIL unreadable agent view errors out (rc=$rc out=$out)"; fail=1; fi
agents; run -Name his-1 -Watch
case "$rc:$out" in 1:*"-Watch takes no -Name"*) echo "ok   -Watch with -Name refused" ;;
  *) echo "FAIL -Watch with -Name refused (rc=$rc out=$out)"; fail=1 ;; esac
exit $fail
