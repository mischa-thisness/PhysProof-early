#!/bin/bash
# Proves the P2 ordering guard of scripts/push-dashboard.sh on fake live
# revisions. Sources the exact shipped block (# BEGIN/END revision-guard).
# No network: curl is a shim; the only remote is a local bare repo.
set -u
REAL=/home/mischa/projects/PhysProof
T=$(mktemp -d "${TMPDIR:-/tmp}/p2-XXXXXX"); trap 'rm -rf "$T"' EXIT
sed -n '/^# BEGIN revision-guard/,/^# END revision-guard/p' "${PUSH_SCRIPT:-$REAL/scripts/push-dashboard.sh}" > "$T/guard.sh"
[ -s "$T/guard.sh" ] || { echo "FAIL: guard block not found"; exit 1; }
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
cd "$T"; git init -q -b main r; cd r; git config core.hooksPath /dev/null
c() { echo "$1" > f; git add f; git commit -q -m "$1"; git rev-parse HEAD; }
A=$(c A); B=$(c B)
git checkout -q -b side "$A"; C=$(c C)
git checkout -q -b ahead "$B"; D=$(c D)
git checkout -q --orphan orphan; git rm -q -rf . ; E=$(c E)
git checkout -q main
# Remote with a commit this checkout does not have (child of B): learnable only by fetch.
git clone -q --bare . "$T/remote.git"; git -C "$T/remote.git" config core.hooksPath /dev/null
git clone -q "$T/remote.git" "$T/other"; ( cd "$T/other" && git config core.hooksPath /dev/null && git checkout -q main && echo G > g && git add g && git commit -q -m G && git push -q origin main ); G=$(git -C "$T/other" rev-parse HEAD)
git remote add sourcehut "$T/remote.git"
git branch -q -D side ahead orphan   # C, D, E stay as objects but leave no refs
F=0123456789abcdef0123456789abcdef01234567
pass=0; fail=0
check() { # name expected_rc live [env...]
    local name="$1" want="$2" live="$3"; shift 3
    local out rc
    out=$(env "$@" bash -c 'source "$1"; revision_guard "$2"' _ "$T/guard.sh" "$live" 2>&1); rc=$?
    if [ "$rc" = "$want" ]; then pass=$((pass+1)); printf 'ok   %-34s rc=%s  %s\n' "$name" "$rc" "$(echo "$out" | tail -1 | cut -c1-150)";
    else fail=$((fail+1)); printf 'FAIL %-34s rc=%s want=%s\n%s\n' "$name" "$rc" "$want" "$out"; fi
}
git cat-file -e "$G^{commit}" 2>/dev/null && { echo "FAIL: G already known before fetch"; exit 1; }
check "equal (full hash)"            0 "$B"
check "equal (short hash)"           0 "${B:0:9}"
check "ancestor"                     0 "$A"
check "ancestor (short)"             0 "${A:0:9}"
check "diverged"                     1 "$C"
check "behind (HEAD ancestor of it)" 1 "$D"
check "unrelated history"            1 "$E"
check "unknown everywhere"           1 "$F"
check "unknown here, fetch->behind"  1 "$G"
check "empty live history"           0 ""
check "non-commit live value"        0 "unknown"
check "diverged + override"          0 "$C" ALLOW_REVISION_REGRESS=1
check "unrelated + override"         0 "$E" ALLOW_REVISION_REGRESS=1
check "override=0 is not override"   1 "$C" ALLOW_REVISION_REGRESS=0
git cat-file -e "$G^{commit}" 2>/dev/null && echo "     (G learned by the guard's fetch, as designed)"
# Own rewritten publish (review D1): this checkout published P, then amended
# it to P2. Allowed only when the record names P with the live row's worker
# timestamp, the seat is this host, and P is on no local branch.
HOST=$(python3 -c 'import socket; print(socket.gethostname())')
own() { # record_commit record_ts record_seat
    printf '{"nonce":"n","response_timestamp":"%s","git_hash":"%s","git_hash_full":"%s","seat":"%s"}' "$2" "${1:0:9}" "$1" "$3" > .dashboard-last-sync.json
}
git checkout -q main
P=$(c P); git commit -q --amend -m P2; P2=$(git rev-parse HEAD)
TS=2026-10-07T01:02:03.456Z
own "$P" "$TS" "$HOST"
check "own publish amended (full)"          0 "$P"          LIVE_SYNCED_AT=$TS
check "own publish amended (short)"         0 "${P:0:9}"    LIVE_SYNCED_AT=$TS
check "amended, live ts differs"            1 "$P"          LIVE_SYNCED_AT=2026-10-07T09:09:09.000Z
check "amended, live ts unknown"            1 "$P"          LIVE_SYNCED_AT=
own "$P" "$TS" "some-other-seat"
check "amended, record from another seat"   1 "$P"          LIVE_SYNCED_AT=$TS
own "$C" "$TS" "$HOST"
check "record names another commit"         1 "$P"          LIVE_SYNCED_AT=$TS
rm -f .dashboard-last-sync.json
check "amended, no record"                  1 "$P"          LIVE_SYNCED_AT=$TS
own "$P" "$TS" "$HOST"; git branch -q keep "$P"
check "own publish still on a branch"       1 "$P"          LIVE_SYNCED_AT=$TS
git branch -q -D keep
# own publish, then reset back: HEAD is behind the published commit
Q=$(c Q); git reset -q --hard HEAD~1
own "$Q" "$TS" "$HOST"
check "own publish reset away (behind)"     0 "$Q"          LIVE_SYNCED_AT=$TS
rm -f .dashboard-last-sync.json
check "reset away, no record -> refused"    1 "$Q"          LIVE_SYNCED_AT=$TS
out=$(bash -c 'source "$1"; revision_guard "$2"' _ "$T/guard.sh" "$C" 2>&1)
case "$out" in *"merge or rebase onto it"*) pass=$((pass+1)); echo "ok   diverged remedy names merge/rebase";; *) fail=$((fail+1)); echo "FAIL diverged remedy: $out";; esac
out=$(bash -c 'source "$1"; revision_guard "$2"' _ "$T/guard.sh" "$F" 2>&1)
case "$out" in *"fetch and merge"*) pass=$((pass+1)); echo "ok   unknown remedy names fetch/merge";; *) fail=$((fail+1)); echo "FAIL unknown remedy: $out";; esac
# read_live_revision with a curl shim (no network).
mkdir -p "$T/bin"; cat > "$T/bin/curl" <<'SH'
#!/bin/bash
printf '%s' "$FAKE_BODY"; printf '\n%s' "${FAKE_CODE:-200}"
SH
chmod +x "$T/bin/curl"
rl() { # name expected_rc expected_value body code
    local out rc
    out=$(PATH="$T/bin:$PATH" FAKE_BODY="$4" FAKE_CODE="$5" DASH_URL=https://example.invalid bash -c 'source "$1"; read_live_revision; rc=$?; printf "%s" "$LIVE_REVISION"; exit $rc' _ "$T/guard.sh" 2>/dev/null); rc=$?
    if [ "$rc" = "$2" ] && [ "$out" = "$3" ]; then pass=$((pass+1)); printf 'ok   %-34s rc=%s live=%s\n' "$1" "$rc" "$out";
    else fail=$((fail+1)); printf 'FAIL %-34s rc=%s live=%s (want rc=%s live=%s)\n' "$1" "$rc" "$out" "$2" "$3"; fi
}
rl "history: newest row wins"   0 "$B" "[{\"git_hash\":\"$A\"},{\"git_hash\":\"$B\"}]" 200
out=$(PATH="$T/bin:$PATH" FAKE_BODY="[{\"git_hash\":\"$A\",\"timestamp\":\"t1\"},{\"git_hash\":\"$B\",\"timestamp\":\"2026-10-07T01:02:03.456Z\"}]" FAKE_CODE=200 DASH_URL=https://example.invalid bash -c 'source "$1"; read_live_revision; printf "%s|%s" "$LIVE_REVISION" "$LIVE_SYNCED_AT"' _ "$T/guard.sh" 2>/dev/null)
if [ "$out" = "$B|2026-10-07T01:02:03.456Z" ]; then pass=$((pass+1)); echo "ok   history: newest row timestamp read"; else fail=$((fail+1)); echo "FAIL history timestamp: $out"; fi
rl "history: empty list"        0 ""   "[]" 200
rl "history: last row no hash"  0 ""   "[{\"git_hash\":\"$A\"},{}]" 200
rl "history: HTTP 500"          1 ""   "oops" 500
rl "history: not JSON"          1 ""   "<html>" 200
rl "history: not a list"        1 ""   "{\"a\":1}" 200
rl "history: unreachable (000)" 1 ""   "" 000
echo "P2 guard: $pass passed, $fail failed"
[ "$fail" = 0 ]
