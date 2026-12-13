#!/usr/bin/env bash
# Self-check for `ingenium-launch -Here`: the worktree + marker of a foreground build.
# Fakes `gh` and `claude` on PATH; a bare repo stands in for origin.
#   bash tests/here.sh           -> prints one line per case, exits 1 on any failure
set -u
L="$(cd "$(dirname "$0")/.." && pwd)/bin/ingenium-launch"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin"
printf '#!/usr/bin/env bash\ncat "%s/pr"\n' "$T" > "$T/bin/gh"
printf '#!/usr/bin/env bash\n[ "$1" = agents ] && echo "[]"\n' > "$T/bin/claude"
chmod +x "$T/bin/"*; export PATH="$T/bin:$PATH"
git init -q --bare -b main "$T/origin.git"
git init -q -b main "$T/r"; git -C "$T/r" commit -q --allow-empty -m init
git -C "$T/r" remote add origin "$T/origin.git"
# origin/main ends up one commit ahead of the local checkout, as after a sibling's merge.
git -C "$T/r" commit -q --allow-empty -m ahead; git -C "$T/r" push -q origin main
git -C "$T/r" remote set-head origin main; git -C "$T/r" reset -q --hard HEAD~1
wt="$T/r/.claude/worktrees/his-1"; marker="$T/r/.fire/his-1.here"
fail=0
ok() { if [ "$2" = 0 ]; then echo "ok   $1"; else echo "FAIL $1 ($3)"; fail=1; fi; }
here() { out="$(cd "$T/r" && bash "$L" -Name his-1 -Here 2>&1)"; rc=$?; path="$(printf '%s\n' "$out" | tail -n 1)"; }

here
[ "$rc" = 0 ] && [ "$(git -C "$wt" branch --show-current)" = worktree-his-1 ] \
  && [ "$(git -C "$wt" rev-parse HEAD)" = "$(git -C "$T/origin.git" rev-parse main)" ] \
  && [ "$(cd "$path" && pwd -P)" = "$(cd "$wt" && pwd -P)" ]
ok "-Here creates the worktree on worktree-<name> from origin base" $? "rc=$rc out=$out"
[ -f "$marker" ]; ok "-Here writes the marker" $? "no $marker"

git -C "$wt" commit -q --allow-empty -m work; tip="$(git -C "$wt" rev-parse HEAD)"
here
[ "$rc" = 0 ] && [ "$(git -C "$wt" rev-parse HEAD)" = "$tip" ] \
  && [ "$(git -C "$T/r" worktree list | wc -l | tr -d ' ')" = 2 ] && [ "$(cd "$path" && pwd -P)" = "$(cd "$wt" && pwd -P)" ]
ok "-Here twice is a no-op" $? "rc=$rc out=$out"

# The foreground session lives in the worktree: a launcher call from there must still
# mean the main checkout, not a repo nested inside the worktree.
out="$(cd "$wt" && bash "$L" -Name his-1 -Here 2>&1)"; rc=$?
[ "$rc" = 0 ] && [ ! -e "$wt/.fire" ] && [ ! -e "$wt/.claude" ] \
  && [ "$(git -C "$T/r" worktree list | wc -l | tr -d ' ')" = 2 ]
ok "-Here from inside the worktree resolves the main checkout" $? "rc=$rc out=$out"

mkdir -p "$T/r/.claude/worktrees/his-2"; : > "$T/r/.claude/worktrees/his-2/leftover"
(cd "$T/r" && bash "$L" -Name his-2 -Here >/dev/null 2>&1); rc=$?
[ "$rc" != 0 ] && [ ! -e "$T/r/.fire/his-2.here" ]; ok "-Here refuses a leftover folder that is no worktree" $? "rc=$rc"

echo brief > "$T/brief.txt"   # the fake claude starts nothing: only the launcher's own steps count
(cd "$T/r" && bash "$L" -Name his-1 -SeedFile "$T/brief.txt" >/dev/null 2>&1)
[ ! -e "$marker" ] && [ -f "$T/r/.fire/seed-his-1.txt" ]; ok "a background launch clears the marker" $? "marker still there"

echo "MERGED 7 $tip" > "$T/pr"; mkdir -p "$T/r/.fire"; : > "$marker"
(cd "$T/r" && bash "$L" -Name his-1 -Cleanup >/dev/null 2>&1); rc=$?
[ "$rc" = 0 ] && [ ! -e "$marker" ] && [ ! -d "$wt" ]; ok "-Cleanup removes the marker" $? "rc=$rc"
exit $fail
