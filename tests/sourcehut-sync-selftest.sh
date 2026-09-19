#!/bin/bash
# sourcehut-sync-selftest.sh — exercises every branch of scripts/sync-sourcehut.sh
# and both close-out readers of its output (prop-2026-08-12-004 / -005, s905):
#   - superend-session.sh Phase E: the sync pipeline, SRHT_ERR, the E_srht
#     mark_phase and the rendered ledger row (`printf ... | head -c 62`);
#   - end-session.sh: the "SourceHut: ..." report line.
# The superend/end-session code is sed-extracted from the files under test,
# never retyped. The sync script is the shipped one, run by path inside a
# throwaway repo whose `sourcehut` remote points at local bare repos. Never
# touches the real repo's refs or any network remote.
#
#   bash tests/sourcehut-sync-selftest.sh      # exit 0 = all cases pass
#
# Fixture: work repo main = c1 <- c2 <- c3; S = side commit on c2 (not in
# main). Bare A carries decoy branches that the ls-remote pattern `main`
# (and even `refs/heads/main`) suffix-matches: refs/heads/lean-quantuminfo/main
# and refs/heads/a/refs/heads/main, both sorting BEFORE refs/heads/main, so a
# `head -1` / `awk '{print $1}'` / `cut -f1` reading of ls-remote turns the
# success cases red, and case 10 (decoys AT the local sha, no main) turns
# such a reading into a silent false "verified".
set -uo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
SYNC="$REPO/scripts/sync-sourcehut.sh"
SUPEREND="$REPO/scripts/superend-session.sh"
ENDSESS="$REPO/scripts/end-session.sh"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT

# Isolate from the invoking user's git config (a global core.hooksPath,
# commit.gpgsign or url.insteadOf would change what the fixture measures).
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY FORCE_MIRROR
export GIT_CONFIG_GLOBAL="$T/gitconfig" GIT_CONFIG_NOSYSTEM=1 GIT_TERMINAL_PROMPT=0
git config --file "$GIT_CONFIG_GLOBAL" user.name selftest
git config --file "$GIT_CONFIG_GLOBAL" user.email selftest@invalid
git config --file "$GIT_CONFIG_GLOBAL" advice.detachedHead false
export GIT_AUTHOR_DATE="2026-01-01T00:00:00Z" GIT_COMMITTER_DATE="2026-01-01T00:00:00Z"

FAILS=0
check() { if eval "$1"; then echo "  ok   $2"; else echo "  FAIL $2  ($1)"; FAILS=$((FAILS+1)); fi; }

# ── Extract the readers from the files under test ────────────────────────────
SE_MARKFN=$(sed -n '/^mark_phase() {$/,/^}$/p' "$SUPEREND")
SE_SYNC=$(sed -n '/^PUSH_SRHT_OK=false$/,/^fi$/p' "$SUPEREND")
SE_MARK=$(sed -n '/^if \[ "\$PUSH_SRHT_OK" = true \]; then$/,/^fi$/p' "$SUPEREND")
SE_ROW=$(grep -m1 -F '| head -c 62' "$SUPEREND")
SE_LABEL=$(grep -m1 -o '"E_srht:[^"]*"' "$SUPEREND" | sed 's/^"E_srht://; s/"$//')
ES_REPORT=$(sed -n '/^SRHT_OUTPUT=\$(cat "\$TMPDIR_END\/sourcehut-sync"/,/^fi$/p' "$ENDSESS")
export SE_MARKFN SE_SYNC SE_MARK SE_ROW SE_LABEL ES_REPORT

echo "instrument: extracted readers"
check '[[ "$SE_MARKFN" == *CHECKLIST_DETAIL* ]]' "superend mark_phase() extracted"
check '[[ "$SE_SYNC" == *"bash scripts/sync-sourcehut.sh"* && "$SE_SYNC" == *SRHT_ERR* ]]' "superend sync block extracted"
check '[[ "$SE_MARK" == *E_srht* ]]' "superend E_srht marking extracted"
check '[[ "$SE_ROW" == *printf* && -n "$SE_LABEL" ]]' "superend ledger row + E_srht label extracted"
check '[[ "$ES_REPORT" == *"SourceHut:"* ]]' "end-session report block extracted"
if [ "$FAILS" -gt 0 ]; then echo "extraction failed; cannot measure"; exit 1; fi

# ── Fixture ──────────────────────────────────────────────────────────────────
FX="$T/fx"
fresh() {  # new work repo W (main = c1<-c2<-c3) + empty bare A, B; NX never exists
    rm -rf "$FX"; mkdir -p "$FX"
    W="$FX/work"; A="$FX/A.git"; B="$FX/B.git"; NX="$FX/nonexistent.git"
    git init -q -b main "$W"
    local i; for i in 1 2 3; do
        echo "$i" > "$W/f"; git -C "$W" add f; git -C "$W" commit -q -m "c$i"
    done
    C1=$(git -C "$W" rev-parse HEAD~2); C2=$(git -C "$W" rev-parse HEAD~1); C3=$(git -C "$W" rev-parse HEAD)
    S=$(git -C "$W" commit-tree -p "$C2" -m side "$C3^{tree}")
    git init -q --bare -b main "$A"; git init -q --bare -b main "$B"
    mkdir -p "$W/scripts"; ln -s "$SYNC" "$W/scripts/sync-sourcehut.sh"  # superend runs it by relative path
    echo scripts/ >> "$W/.git/info/exclude"
}
put() { git -C "$W" push -q -f "$1" "$2:refs/heads/$3"; }            # put <bare> <sha> <branch>
decoys() { put "$1" "$2" lean-quantuminfo/main; put "$1" "$2" a/refs/heads/main; }
remote() { git -C "$W" remote add sourcehut "$1"; if [ -n "${2:-}" ]; then git -C "$W" remote set-url --push sourcehut "$2"; fi; }
track() { git -C "$W" update-ref refs/remotes/sourcehut/main "$1"; }  # a cached remote-tracking ref
head_of() { git -C "$1" rev-parse --verify -q refs/heads/main || echo none; }

# setup_<case> builds the pre-state; each case builds it twice (direct run,
# then the superend run) so both readers see the same deterministic state.
setup_no_remote()     { fresh; }
setup_synced()        { fresh; put "$A" "$C2" main; decoys "$A" "$C1"; remote "$A"; }
setup_uptodate()      { fresh; put "$A" "$C3" main; decoys "$A" "$C1"; remote "$A"; }
setup_rewind()        { fresh; put "$A" "$S" main; decoys "$A" "$C1"; remote "$A"; }
setup_push_fail()     { fresh; remote "$NX"; }
setup_lease()         { fresh; put "$A" "$S" main; remote "$NX" "$A"; track "$C1"; }
setup_mismatch()      { fresh; put "$A" "$C2" main; put "$B" "$C2" main; remote "$B" "$A"; }
setup_mismatch_noop() { fresh; put "$A" "$C3" main; put "$B" "$C2" main; remote "$B" "$A"; }
setup_mismatch_none() { fresh; decoys "$B" "$C3"; remote "$B" "$A"; }
setup_unreachable()   { fresh; put "$A" "$C2" main; remote "$NX" "$A"; track "$C2"; }
setup_concurrent()    { fresh; put "$A" "$C2" main; decoys "$A" "$C1"; remote "$A"
    # A commit lands on main while the push is in flight (pre-push fires after
    # the pushed sha is resolved, before the remote is updated).
    cat > "$W/.git/hooks/pre-push" <<'EOF'
#!/bin/sh
c=$(git commit-tree -p refs/heads/main -m concurrent "$(git rev-parse 'refs/heads/main^{tree}')")
git update-ref refs/heads/main "$c"
EOF
    chmod +x "$W/.git/hooks/pre-push"; }

XENV=()
run_direct() {  # the shipped script, run in W; sets OUT RC LAST
    OUT=$(cd "$W" && env "${XENV[@]}" bash "$SYNC" 2>&1) && RC=0 || RC=$?
    LAST=$(tail -n 1 <<< "$OUT")
}
run_superend() {  # superend's Phase-E sr.ht block + E_srht row; sets SE_* from files
    local d="$FX/se"; mkdir -p "$d"
    (cd "$W" && env "${XENV[@]}" TMPDIR_END="$d" bash -c '
        set -uo pipefail
        declare -A CHECKLIST_STATUS CHECKLIST_DETAIL
        eval "$SE_MARKFN"
        eval "$SE_SYNC" > "$TMPDIR_END/console" 2>&1
        eval "$SE_MARK"
        printf "%s" "${CHECKLIST_STATUS[E_srht]:-}" > "$TMPDIR_END/status"
        printf "%s" "${CHECKLIST_DETAIL[E_srht]:-}" > "$TMPDIR_END/detail"
        icon="[${CHECKLIST_STATUS[E_srht]:-}]"; label="$SE_LABEL"; detail="${CHECKLIST_DETAIL[E_srht]:-}"
        eval "$SE_ROW" > "$TMPDIR_END/row"
    ')
    SE_STATUS=$(cat "$d/status"); SE_DETAIL=$(cat "$d/detail"); SE_ROWTXT=$(cat "$d/row")
    SE_CONSOLE=$(cat "$d/console"); SE_TEE=$(cat "$d/sourcehut-sync" 2>/dev/null)
}
run_endsession() {  # end-session's report line, over the direct run's output
    local d="$FX/es"; mkdir -p "$d"; printf '%s\n' "$OUT" > "$d/sourcehut-sync"
    ES_LINE=$(TMPDIR_END="$d" bash -c 'set -uo pipefail; eval "$ES_REPORT"')
}

# run_case <setup> <expected-last-line (glob)> <ok|fail>
run_case() {
    local setup="$1" want="$2" kind="$3"
    "$setup"; run_direct; run_endsession
    check '[[ "$LAST" == $want ]]' "last line is '$want'  (got: $LAST)"
    if [ "$kind" = ok ]; then
        check '[ "$RC" -eq 0 ]' "exit 0"
        check '! grep -q "^SRHT_FAIL" <<< "$OUT"' "no SRHT_FAIL line on success"
        check '[ "$ES_LINE" = "  SourceHut: synced" ]' "end-session reports synced"
    else
        check '[ "$RC" -eq 1 ]' "exit 1 (got $RC)"
        check '[ "$(grep -c "^SRHT_FAIL: " <<< "$OUT")" -eq 1 ]' "exactly one SRHT_FAIL line"
        check '! grep -qi "synced\|up to date" <<< "$OUT"' "failure output never says synced / up to date"
        check '[ "$ES_LINE" = "  SourceHut: $LAST" ]' "end-session prints the cause tag  (got: $ES_LINE)"
    fi
    local direct_out="$OUT"
    "$setup"; run_superend
    if [ "$kind" = ok ]; then
        check '[ "$SE_STATUS" = PASS ] && [ "$SE_DETAIL" = synced ]' "E_srht PASS / synced  (got: $SE_STATUS / $SE_DETAIL)"
        check '[ "$SE_TEE" = "$direct_out" ]' "superend tee log is complete (nothing after the success line)"
    else
        check '[ "$SE_STATUS" = WARN ]' "E_srht WARN  (got: $SE_STATUS)"
        check '[ "$SE_DETAIL" = "${LAST#SRHT_FAIL: }" ]' "E_srht detail is the cause key  (got: $SE_DETAIL)"
        # First 15 bytes of the cause (prefix stripped) must be visible in the
        # 62-byte row; an unstripped "SRHT_FAIL: " leaves only 14 of them.
        local key="${LAST#SRHT_FAIL: }"
        check '[[ "$SE_ROWTXT" == *"${key:0:15}"* ]]' "ledger row shows the cause key '${key:0:15}'  (row: $SE_ROWTXT)"
        check '[[ "$SE_ROWTXT" != *SSH* ]]' "ledger row asserts no SSH cause"
        check '[[ "$SE_CONSOLE" == *"SourceHut: failed ($LAST)"* ]]' "superend console names the tag"
    fi
}

echo "case 1: remote not configured"
run_case setup_no_remote "SRHT_FAIL: remote-not-configured" fail

echo "case 2: push lands, mirror verified (decoys present)"
run_case setup_synced "SourceHut synced (verified ${C3:0:9})" ok
check '[ "$(head_of "$A")" = "$C3" ]' "A main == c3"

echo "case 3: already up to date, still verified"
run_case setup_uptodate "SourceHut already up to date (verified ${C3:0:9})" ok

echo "case 4: rewind guard refuses a diverged mirror"
run_case setup_rewind "SRHT_FAIL: rewind-guard-refused (sourcehut/main not ancestor of main)" fail
check '[ "$(head_of "$A")" = "$S" ]' "A main untouched (still the side commit)"
check '[[ "$SE_ROWTXT" == *rewind-guard-refused* ]]' "ledger row says rewind-guard-refused"

echo "case 5: FORCE_MIRROR=1 overrides the guard"
XENV=(FORCE_MIRROR=1)
run_case setup_rewind "SourceHut synced (verified ${C3:0:9})" ok
check '[ "$(head_of "$A")" = "$C3" ]' "A main rewound to c3"
XENV=()

echo "case 6: push fails (unreachable remote)"
run_case setup_push_fail "SRHT_FAIL: push rc=128: fatal: *" fail
check 'grep -q "hint: SSH keys" <<< "$OUT"' "SSH-key hint kept as a hint line"
check 'grep -q "fetch from sourcehut failed" <<< "$OUT"' "fetch failure is reported, not swallowed"

echo "case 7: lease rejected (guard used a stale cached ref)"
run_case setup_lease "SRHT_FAIL: push rc=1: ! \[rejected\]* \(stale info\)" fail
check '[ "$(head_of "$A")" = "$S" ]' "A main untouched"

echo "case 8: push reports success but the mirror does not match"
run_case setup_mismatch "SRHT_FAIL: mirror-mismatch remote=$C2 local=${C3:0:9}" fail
check '[ "$(head_of "$A")" = "$C3" ]' "the push itself landed (A main == c3)"

echo "case 9: no-op push is verified too"
run_case setup_mismatch_noop "SRHT_FAIL: mirror-mismatch remote=$C2 local=${C3:0:9}" fail

echo "case 10: no refs/heads/main on the mirror, decoys AT the local sha"
run_case setup_mismatch_none "SRHT_FAIL: mirror-mismatch remote=none local=${C3:0:9}" fail

echo "case 11: verification unreachable"
run_case setup_unreachable "SRHT_FAIL: verify-unreachable" fail
check '[ "$(head_of "$A")" = "$C3" ]' "the push itself landed"

echo "case 12: a commit lands on main during the push"
run_case setup_concurrent "SourceHut synced (verified ${C3:0:9})" ok
check '[ "$(head_of "$W")" != "$C3" ]' "instrument: the concurrent commit really moved local main"
check '[ "$(head_of "$A")" = "$C3" ]' "A main == the sha that was pushed and verified"

echo "case 13: superend reads the tag even if a line follows it"
fresh; rm "$W/scripts/sync-sourcehut.sh"
printf '#!/bin/bash\necho "SRHT_FAIL: stub-cause"\necho "trailing noise"\nexit 1\n' > "$W/scripts/sync-sourcehut.sh"
run_superend
check '[ "$SE_STATUS" = WARN ] && [ "$SE_DETAIL" = stub-cause ]' "E_srht WARN / stub-cause  (got: $SE_STATUS / $SE_DETAIL)"

echo
if [ "$FAILS" -eq 0 ]; then echo "sourcehut-sync-selftest: all checks pass"; exit 0; fi
echo "sourcehut-sync-selftest: $FAILS check(s) FAILED"; exit 1
