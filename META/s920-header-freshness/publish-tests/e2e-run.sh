#!/bin/bash
# e2e-run.sh NAME HISTORY_JSON SYNC_CODE CHECK_RC|absent [extra env...]
# Runs the REAL scripts/push-dashboard.sh (copied into the sandbox) under bwrap,
# real tree read-only, network unshared, curl shimmed.
SP=/tmp/claude-1000/-home-mischa-projects-PhysProof/99384627-9750-4d95-b9a3-7484c88be43d/scratchpad; SB=${SB:-$SP/sandbox-publish-fix1}
name=$1; hist=$2; code=$3; chk=$4; shift 4
C=$SP/publish-fix/e2e-$name; rm -rf "$C"; mkdir -p "$C"
printf '%s' "$hist" > "$C/history.json"
cp /home/mischa/projects/PhysProof/scripts/push-dashboard.sh "$SB/scripts/push-dashboard.sh"
if [ "$chk" = absent ]; then rm -f "$SB/scripts/check-dashboard-freshness.py"; else
  printf 'import sys\nopen("%s/checker.called","w").write(" ".join(sys.argv[1:]))\nprint("FAKE CHECKER")\nsys.exit(%s)\n' "$C" "$chk" > "$SB/scripts/check-dashboard-freshness.py"; fi
start=$(date +%s)
$SP/publish-fix/in-sandbox.sh "$SB" env PHYSPROOF_DASH_URL=https://dash.invalid PHYSPROOF_SYNC_KEY=fixture-key-not-real \
  SKIP_BUILD=1 SKIP_BRIDGE=1 SKIP_JOURNALS=1 FAKE_HISTORY_FILE="$C/history.json" FAKE_CAPTURE="$C" FAKE_SYNC_CODE="$code" \
  DASHBOARD_RECORD_NONCE_OUT="$C/nonce.out" "$@" \
  bash scripts/push-dashboard.sh > "$C/run.log" 2>&1
rc=$?
echo "$name: exit=$rc secs=$(( $(date +%s) - start ))" | tee "$C/result"
cp "$SB/.dashboard-last-sync.json" "$C/" 2>/dev/null; cp "$SB/.dashboard-last-payload.json.gz" "$C/" 2>/dev/null
rm -f "$SB/scripts/check-dashboard-freshness.py"
exit 0
