#!/usr/bin/env bash
# Self-check for a background launch: which flags reach `claude`.
# Fakes `claude` on PATH (it records its arguments); a bare repo stands in for origin.
#   bash tests/launch.sh         -> prints one line per case, exits 1 on any failure
set -u
L="$(cd "$(dirname "$0")/.." && pwd)/bin/ingenium-launch"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin"
printf '#!/usr/bin/env bash\nprintf "%%s\\n" "$@" > "%s/args"\n' "$T" > "$T/bin/claude"
chmod +x "$T/bin/"*; export PATH="$T/bin:$PATH"
git init -q --bare -b main "$T/origin.git"
git init -q -b main "$T/r"; git -C "$T/r" commit -q --allow-empty -m init
git -C "$T/r" remote add origin "$T/origin.git"
git -C "$T/r" push -q origin main; git -C "$T/r" remote set-head origin main
echo brief > "$T/brief.txt"
fail=0
ok() { if [ "$2" = 0 ]; then echo "ok   $1"; else echo "FAIL $1 ($3)"; fail=1; fi; }
# One argument per line in $T/args -> " a b c " so a flag and its value match as a pair.
launch() { rm -f "$T/args"; (cd "$T/r" && bash "$L" -Name his-1 -SeedFile "$T/brief.txt" "$@" >/dev/null 2>&1); rc=$?; args=" $(tr '\n' ' ' 2>/dev/null < "$T/args")"; }

launch
[ "$rc" = 0 ] && case "$args" in *" --model "*|*" --effort "*) false ;; *" -w his-1 "*" --bg "*) true ;; *) false ;; esac
ok "no -Model / -Effort: neither flag reaches claude" $? "rc=$rc args=$args"

launch -Model sonnet -Effort medium
[ "$rc" = 0 ] && case "$args" in *" --model sonnet --effort medium "*" -- "*) true ;; *) false ;; esac
ok "-Model and -Effort are passed on, before the brief" $? "rc=$rc args=$args"

launch -Model opus
[ "$rc" = 0 ] && case "$args" in *" --effort "*) false ;; *" --model opus "*) true ;; *) false ;; esac
ok "-Model alone sets only the model" $? "rc=$rc args=$args"

launch -Model
[ "$rc" != 0 ] && [ ! -e "$T/args" ]; ok "-Model without a value starts nothing" $? "rc=$rc args=$args"
exit $fail
