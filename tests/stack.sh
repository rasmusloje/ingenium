#!/usr/bin/env bash
# Self-check for stacked fires: `-Parent` (the worktree starts on the parent's branch)
# and `-Restack` (onto the parent's new tip, or onto base once the parent merged).
# Fakes `gh` and `claude` on PATH; a bare repo stands in for origin, a second clone
# plays the parent's session and GitHub.
#   bash tests/stack.sh          -> prints one line per case, exits 1 on any failure
set -u
L="$(cd "$(dirname "$0")/.." && pwd)/bin/ingenium-launch"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin"
# The parent's PR state comes from $T/pstate, the child's open PR from $T/mypr.
cat > "$T/bin/gh" <<EOF
#!/usr/bin/env bash
case "\$*" in
  "pr list --head worktree-his-1 "*) cat "$T/pstate" ;;
  "pr list --head worktree-his-2 "*) cat "$T/mypr" 2>/dev/null ;;
  "pr edit "*) echo "\$*" >> "$T/gh.log" ;;
esac
EOF
printf '#!/usr/bin/env bash\n[ "$1" != agents ] || echo "[]"\n' > "$T/bin/claude"
chmod +x "$T/bin/"*; export PATH="$T/bin:$PATH"
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=core.autocrlf GIT_CONFIG_VALUE_0=false
git init -q --bare -b main "$T/origin.git"
git init -q -b main "$T/r"; git -C "$T/r" commit -q --allow-empty -m init
git -C "$T/r" remote add origin "$T/origin.git"
git -C "$T/r" push -q origin main; git -C "$T/r" remote set-head origin main
git clone -q "$T/origin.git" "$T/p"
P() { git -C "$T/p" "$@"; }
commit() { echo "$3" > "$1/$2"; git -C "$1" add "$2"; git -C "$1" commit -q -m "$2: $3"; }
P checkout -q -b worktree-his-1; commit "$T/p" a.txt p1; P push -q origin worktree-his-1
echo OPEN > "$T/pstate"; echo brief > "$T/brief.txt"
wt="$T/r/.claude/worktrees/his-2"; mk="$T/r/.fire/his-2.stack"
fail=0
ok() { if [ "$2" = 0 ]; then echo "ok   $1"; else echo "FAIL $1 ($3)"; fail=1; fi; }
restack() { out="$(cd "$T/r" && bash "$L" -Name "${1:-his-2}" -Restack 2>&1)"; rc=$?; }
remote() { git -C "$T/origin.git" rev-parse "$1"; }
has() { git -C "$wt" merge-base --is-ancestor "$1" HEAD; }

(cd "$T/r" && bash "$L" -Name his-3 -SeedFile "$T/brief.txt" -Parent his-9 >/dev/null 2>&1); rc=$?
[ "$rc" != 0 ] && [ ! -e "$T/r/.claude/worktrees/his-3" ] && [ ! -e "$T/r/.fire/his-3.stack" ]
ok "-Parent without a pushed parent branch starts nothing" $? "rc=$rc"

(cd "$T/r" && bash "$L" -Name his-2 -SeedFile "$T/brief.txt" -Parent his-1 >/dev/null 2>&1); rc=$?
p1="$(remote worktree-his-1)"
[ "$rc" = 0 ] && [ "$(git -C "$wt" rev-parse HEAD)" = "$p1" ] \
  && [ "$(git -C "$wt" branch --show-current)" = worktree-his-2 ] \
  && grep -qx "parent=his-1" "$mk" && grep -qx "onto=$p1" "$mk"
ok "-Parent starts the worktree on the parent's branch and records it" $? "rc=$rc"
grep -q "STACKED on worktree-his-1" "$T/r/.fire/seed-his-2.txt" \
  && grep -q -- "--base worktree-his-1" "$T/r/.fire/seed-his-2.txt" \
  && grep -q -- "-Name his-2 -Restack" "$T/r/.fire/seed-his-2.txt"
ok "the seed says it is stacked, which base its PR takes, and how to restack" $? "header missing"

echo CLOSED > "$T/pstate"
out="$(cd "$T/r" && bash "$L" -Name his-1 -Cleanup -Discard 2>&1)"; rc=$?
[ "$rc" != 0 ] && printf '%s' "$out" | grep -q "his-2 is stacked on his-1"
ok "-Cleanup -Discard of a closed parent refused while a child is stacked on it" $? "rc=$rc out=$out"
echo OPEN > "$T/pstate"

commit "$wt" b.txt c1; git -C "$wt" push -q origin HEAD:worktree-his-2
git -C "$T/r" fetch -q origin worktree-his-2
commit "$T/p" a.txt p2; P push -q origin worktree-his-1; p2="$(remote worktree-his-1)"
restack
[ "$rc" = 0 ] && has "$p2" && [ "$(git -C "$wt" log --format=%s -1)" = "b.txt: c1" ] \
  && [ "$(remote worktree-his-2)" = "$(git -C "$wt" rev-parse HEAD)" ] && grep -qx "onto=$p2" "$mk"
ok "parent got a commit: rebased onto its tip and pushed" $? "rc=$rc out=$out"

P commit -q --amend -m "a.txt: p2 reworded"; P push -q -f origin worktree-his-1; p2b="$(remote worktree-his-1)"
restack
[ "$rc" = 0 ] && has "$p2b" && ! has "$p2" && [ "$(git -C "$wt" rev-list --count "$p2b"..HEAD)" = 1 ]
ok "parent rewritten: only the child's own commit is replayed" $? "rc=$rc out=$out"

restack; before="$(git -C "$wt" rev-parse HEAD)"; restack
[ "$rc" = 0 ] && [ "$(git -C "$wt" rev-parse HEAD)" = "$before" ]
ok "nothing new: restack is a no-op" $? "rc=$rc out=$out"

echo dirty > "$wt/b.txt"; restack
[ "$rc" != 0 ]; ok "uncommitted work refused" $? "rc=$rc"; git -C "$wt" checkout -q -- b.txt

commit "$T/p" b.txt clash; P push -q origin worktree-his-1
restack
[ "$rc" = 3 ] && printf '%s' "$out" | grep -q "b.txt"
ok "conflict: exit 3, the file named" $? "rc=$rc out=$out"
restack; [ "$rc" != 0 ]; ok "restack mid-rebase refused" $? "rc=$rc"
git -C "$wt" rebase --abort
P reset -q --hard HEAD~1; P push -q -f origin worktree-his-1
restack
[ "$rc" = 0 ] && has "$p2b" && [ "$(git -C "$wt" rev-list --count "$p2b"..HEAD)" = 1 ]
ok "after an aborted rebase the next restack still finds the child's own work" $? "rc=$rc out=$out"

# Someone commits on the pushed branch on GitHub, then a sweep's plain fetch sees it first.
P fetch -q origin worktree-his-2; P checkout -q -b s origin/worktree-his-2
commit "$T/p" s.txt suggestion; P push -q origin s:worktree-his-2; P checkout -q worktree-his-1
git -C "$T/r" fetch -q origin
restack
[ "$rc" = 0 ] && git -C "$T/origin.git" log --format=%s worktree-his-2 | grep -qx "s.txt: suggestion" \
  && [ "$(remote worktree-his-2)" = "$(git -C "$wt" rev-parse HEAD)" ]
ok "a commit made on GitHub survives a restack after a plain fetch" $? "rc=$rc out=$out"

(cd "$T/r" && git worktree add -q .claude/worktrees/his-1 -b worktree-his-1 origin/worktree-his-1)
restack his-1
[ "$rc" = 0 ] && printf '%s' "$out" | grep -q "restack next: his-2"
ok "restacking a parent names the child to restack next" $? "rc=$rc out=$out"
(cd "$T/r" && git worktree remove .claude/worktrees/his-1 && git branch -q -D worktree-his-1)

# The parent squash-merges: main gets one commit with its changes, and its branch goes.
git clone -q "$T/origin.git" "$T/m"; git -C "$T/m" merge -q --squash origin/worktree-his-1
git -C "$T/m" commit -q -m "his-1 (#7)"; git -C "$T/m" push -q origin main
git -C "$T/m" push -q origin --delete worktree-his-1
echo MERGED > "$T/pstate"; echo "8 worktree-his-1" > "$T/mypr"
restack
[ "$rc" = 0 ] && has "$(remote main)" && ! has "$p1" && [ "$(git -C "$wt" rev-list --count "$(remote main)"..HEAD)" = 2 ] \
  && [ ! -e "$mk" ] && grep -q "pr edit 8 --base main" "$T/gh.log" 2>/dev/null
ok "parent merged: onto base with only the child's commits, PR retargeted, no longer stacked" $? "rc=$rc out=$out"

# GitHub rebases the child's pushed branch itself (main moved): no local commits -> take it.
commit "$T/m" m.txt m1; git -C "$T/m" push -q origin main
git -C "$T/m" fetch -q origin worktree-his-2; git -C "$T/m" checkout -q -b gh origin/worktree-his-2
git -C "$T/m" rebase -q main; git -C "$T/m" push -q -f origin gh:worktree-his-2
echo "8 main" > "$T/mypr"; restack
[ "$rc" = 0 ] && [ "$(git -C "$wt" rev-parse HEAD)" = "$(remote worktree-his-2)" ] && has "$(remote main)"
ok "GitHub rebased the branch: taken as is" $? "rc=$rc out=$out"

commit "$T/m" m.txt m2; git -C "$T/m" push -q origin main; git -C "$T/m" rebase -q main
git -C "$T/m" push -q -f origin gh:worktree-his-2
commit "$wt" c.txt local
restack
[ "$rc" = 0 ] && [ "$(git -C "$wt" log --format=%s -1)" = "c.txt: local" ] \
  && has "$(git -C "$T/m" rev-parse gh)" && [ "$(remote worktree-his-2)" = "$(git -C "$wt" rev-parse HEAD)" ]
ok "GitHub rebased the branch under a local commit: the commit is replayed on it" $? "rc=$rc out=$out"

# A queued fire: the marker names the parent before the parent's branch is pushed; the
# sweep launches it with -Parent once it is.
P checkout -q -b worktree-his-4 origin/main; commit "$T/p" d.txt q1; P push -q origin worktree-his-4
printf 'parent=his-4\n' > "$T/r/.fire/his-5.stack"
(cd "$T/r" && bash "$L" -Name his-5 -SeedFile "$T/brief.txt" -Parent his-4 >/dev/null 2>&1); rc=$?
[ "$rc" = 0 ] && grep -qx "onto=$(remote worktree-his-4)" "$T/r/.fire/his-5.stack" \
  && grep -q "STACKED on worktree-his-4" "$T/r/.fire/seed-his-5.txt"
ok "a queued fire launches stacked once the parent's branch is there" $? "rc=$rc"

# A marker left by a dropped stacked fire: a plain fire must not stack on it.
printf 'parent=his-4\n' > "$T/r/.fire/his-6.stack"
(cd "$T/r" && bash "$L" -Name his-6 -SeedFile "$T/brief.txt" >/dev/null 2>&1); rc=$?
[ "$rc" = 0 ] && [ ! -e "$T/r/.fire/his-6.stack" ] && ! grep -q STACKED "$T/r/.fire/seed-his-6.txt"
ok "a plain fire ignores and removes a stale marker" $? "rc=$rc"
exit $fail
