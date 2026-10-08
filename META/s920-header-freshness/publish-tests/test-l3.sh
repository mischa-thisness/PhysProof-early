#!/bin/bash
# Drives the real Phase E segment of scripts/end-session.sh (from "# Wait for
# network operations" to "# Report journal push status separately") with fake
# jobs, a stub checker and a stub emit.sh, in a temp dir.
set -u
REAL=/home/mischa/projects/PhysProof
T=$(mktemp -d "${TMPDIR:-/tmp}/l3-XXXXXX"); trap 'rm -rf "$T"' EXIT
sed -n '/^# Wait for network operations$/,/^# Report journal push status separately/p' "${END_SESSION:-$REAL/scripts/end-session.sh}" | sed '$d' > "$T/segment.sh"
pass=0; fail=0
run() { # name shipped(0/1/2) push_rc checker(absent|rc) expect_regex [expect_emit(0/1)] [env_url(0/1)]
    # shipped: 0 no record; 1 this push recorded (nonce file == record nonce);
    # 2 a concurrent push's record landed (newer, other nonce) and this push wrote no nonce;
    # 3 this push wrote its nonce, then a concurrent push overwrote the record.
    local name=$1 shipped=$2 prc=$3 chk=$4 want=$5 want_emit=${6:-0} env_url=${7:-1}
    local D="$T/$name"; mkdir -p "$D/scripts" "$D/tmp"
    printf '#!/bin/bash\necho "$@" >> "%s/emit.calls"\n' "$D" > "$D/scripts/emit.sh"
    if [ "$env_url" = 1 ]; then
        printf 'PHYSPROOF_DASH_URL=https://dash.example # inline comment\nPHYSPROOF_SYNC_KEY=secret-not-used\n' > "$D/.env"
    else
        printf 'PHYSPROOF_SYNC_KEY=secret-not-used\n' > "$D/.env"
    fi
    if [ "$chk" != absent ]; then
        cat > "$D/scripts/check-dashboard-freshness.py" <<PY
import json, os, sys
open("args.txt", "w").write(" ".join(sys.argv[1:]) + " | env PHYSPROOF_DASH_URL=" + os.environ.get("PHYSPROOF_DASH_URL", "unset"))
print("stat  live  shipped  fresh  verdict")
print("rigor 35    35       40     STALE")
json.dump({"rows": [{"stat": "rigor", "verdict": "STALE"}, {"stat": "pillars", "verdict": "OK"}]}, open(".dashboard-freshness.json", "w"))
sys.exit($chk)
PY
    fi
    ( cd "$D" && TMPDIR_END="$D/tmp" CURRENT_SID=921 SHIPPED=$shipped PRC=$prc PHYSPROOF_DASH_URL=https://shell.example bash -c '
        set -euo pipefail
        ( case "$SHIPPED" in
            1) echo "{\"nonce\": \"mine\"}" > .dashboard-last-sync.json; echo mine > "$TMPDIR_END/dashboard-sync.nonce" ;;
            2) echo "{\"nonce\": \"autosync\"}" > .dashboard-last-sync.json ;;
            3) echo mine > "$TMPDIR_END/dashboard-sync.nonce"; echo "{\"nonce\": \"autosync\"}" > .dashboard-last-sync.json ;;
          esac
          echo "  ✅ Dashboard synced"; echo "  ❌ PUSHED BUT NOT LIVE"; exit $PRC ) > "$TMPDIR_END/dashboard-sync" &
        PID_DASH=$!
        sleep 0 & PID_SRHT=$!; sleep 0 & PID_EMIT_END=$!; sleep 0 & PID_EMIT_STATS=$!
        source segment.sh
        echo "SEGMENT_DONE"
    ' > out.txt 2>&1 ); local rc=$?
    cp "$T/segment.sh" "$D/" 2>/dev/null
    local out; out=$(cat "$D/out.txt")
    local emitted=0; [ -s "$D/emit.calls" ] && emitted=1
    if [ $rc -eq 0 ] && grep -q SEGMENT_DONE <<<"$out" && grep -Eq "$want" <<<"$out" && [ $emitted = $want_emit ]; then
        pass=$((pass+1)); echo "ok   $name: $(grep -E 'Dashboard' <<<"$out" | tr '\n' '|' | cut -c1-170)"
    else
        fail=$((fail+1)); echo "FAIL $name rc=$rc emitted=$emitted (want $want_emit)"; echo "$out" | sed 's/^/     /'
    fi
    [ -f "$D/args.txt" ] && echo "     checker args: $(cat "$D/args.txt")"
    [ -s "$D/emit.calls" ] && echo "     emit: $(cat "$D/emit.calls")"
}
cp "$T/segment.sh" "$T/seg.bak"
for d in a b c d e f g h; do :; done
mkdir -p "$T"; for n in ok fidelity_fail_shipped stale instrument inconclusive skipped not_synced no_checker concurrent_record_failed_push overwritten_after_mine env_url_kept; do mkdir -p "$T/$n"; cp "$T/segment.sh" "$T/$n/segment.sh"; done
run ok                    1 0 0      'Dashboard: synced$|Dashboard freshness: OK'
run fidelity_fail_shipped 1 1 0      'synced but NOT verified live \(push-dashboard.sh exit 1\)'
run stale                 1 0 1      'freshness: ❌ FAILED \(exit 1\)' 1
run instrument            1 0 2      'INSTRUMENT FAILURE \(exit 2\)' 1
run inconclusive          1 0 3      'INCONCLUSIVE'
run skipped               0 0 0      'not synced, or not recorded'
run not_synced            0 1 0      'NOT synced \(push-dashboard.sh exit 1\)'
run no_checker            1 0 absent 'NOT CHECKED'
run concurrent_record_failed_push 2 1 0 'NOT synced \(push-dashboard.sh exit 1\)'
run overwritten_after_mine 3 0 0     'a later publish has replaced its record'
run env_url_kept          1 0 0      'Dashboard: synced$' 0 0
grep -q -- '--tier full --root .* | env PHYSPROOF_DASH_URL=unset$' "$T/ok/args.txt" && { pass=$((pass+1)); echo "ok   checker gets no --url and no shell URL when .env sets it"; } || { fail=$((fail+1)); echo "FAIL checker args (ok): $(cat "$T/ok/args.txt")"; }
grep -q -- '| env PHYSPROOF_DASH_URL=https://shell.example$' "$T/env_url_kept/args.txt" && { pass=$((pass+1)); echo "ok   checker keeps the shell URL when .env has none"; } || { fail=$((fail+1)); echo "FAIL checker args (env_url_kept): $(cat "$T/env_url_kept/args.txt")"; }
echo "L3: $pass passed, $fail failed"; [ $fail = 0 ]
