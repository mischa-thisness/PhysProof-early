#!/bin/bash
# Refresh source-derived dashboard inputs before a state/atlas snapshot is made.
# Usage: bash scripts/refresh-dashboard-metrics.sh /absolute/path/universe.json
# No credentials, network requests, or Lean builds. The caller owns the output.
set -euo pipefail

if [ "$#" -ne 1 ] || [ -z "$1" ]; then
    echo "Usage: refresh-dashboard-metrics.sh OUTPUT_UNIVERSE_JSON" >&2
    exit 2
fi
METRICS_OUTPUT="$1"
case "$METRICS_OUTPUT" in
    /*) ;;
    *) METRICS_OUTPUT="$PWD/$METRICS_OUTPUT" ;;
esac
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# Classification must follow the scanner and every detector: raw scanner done
# counts are not the published headline. Explicit exits remain fail-closed even
# when this helper is sourced from a conditional context in a fixture.
bash scripts/sorry-scan.sh || exit $?
python3 scripts/detect-conditional-form.py --summary || exit $?
python3 scripts/detect-axiom-discharge.py --summary || exit $?
python3 scripts/detect-exfalso-vacuous.py --summary || exit $?
python3 scripts/detect-conclusion-defeq-axiom.py --summary || exit $?
python3 scripts/classify-proof-kind.py --summary || exit $?
python3 scripts/effort-check.py --write-json .effort-summary.json || exit $?
python3 scripts/export-module-import-graph.py || exit $?
python3 scripts/extract-experiment-benchmark.py || exit $?
python3 scripts/axiom-stratification.py || exit $?
python3 scripts/compute-trust-weighted.py --summary || exit $?
# Hand-authored PLAIN blocks and outline detector marks must see the same source
# and reports as the atlas that the deployment builds after this helper returns.
python3 scripts/scan-references.py || exit $?
python3 scripts/signature-registry.py --summary || exit $?
python3 scripts/compute-universe-metrics.py --local > "$METRICS_OUTPUT" || exit $?
python3 scripts/build-decl-index.py || exit $?
python3 scripts/build-progress-observatory.py --output .progress-observatory.json || exit $?
python3 scripts/build-session-continuity.py --output .session-continuity.json || exit $?
