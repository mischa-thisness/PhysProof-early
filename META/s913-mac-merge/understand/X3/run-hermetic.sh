#!/usr/bin/env bash
# Runs the hermetic Mac-line tests against an exported copy of THEIRS (no checkout touched).
U=$(cd "$(dirname "$0")" && pwd); T=${1:-$U/theirs-tree}; cd "$T" || exit 2
export PYTHONDONTWRITEBYTECODE=1
for c in "python3 tests/deploy-browser-gate.py" "node tests/dashboard-browser-selection.js" "python3 tests/test-backup-offsite.py" "python3 tests/session-vitals-regression.py" "bash tests/envcheck-wrapper-regression.sh" "python3 tests/push-dashboard-prerequisites.py" "node tests/progress-api.mjs" "node tests/progress-rendering.js" "python3 tests/test-progress-observatory.py" "node tests/header-stats-regression.mjs"; do
  n=${c##*/}; s=$(date +%s.%N); timeout 300 $c > "$U/run-$n.out" 2>&1; rc=$?; e=$(date +%s.%N)
  printf '%s rc=%s t=%.1fs :: %s\n' "$c" $rc "$(echo "$e - $s" | bc)" "$(tail -1 "$U/run-$n.out" | cut -c1-150)"
done
