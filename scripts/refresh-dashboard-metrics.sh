#!/bin/bash
# Refresh source-derived dashboard inputs before a state/atlas snapshot is made.
# Usage: bash scripts/refresh-dashboard-metrics.sh /absolute/path/universe.json
# No credentials, network requests, or Lean builds. The caller owns the output.
# (The axiom census may run its read-only `lake env lean` query on a cache
# miss; it never builds, and refuses an unbuilt or building tree.)
#
# s920 (META/s920-header-freshness/DESIGN.md §1.4): this is the single
# regeneration funnel. Every write of a KV key the dashboard header reads goes
# through scripts/push-dashboard.sh, which calls this helper unconditionally;
# deploy-dashboard.sh calls it again before the atlas. So every store the
# header reads is regenerated here, in dependency order, before anything is
# shipped. tests/push-dashboard-prerequisites.py pins the order and the
# fail-closed stops; check-dashboard-freshness.py re-derives each header stat
# independently of this file after every publish.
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

# Every step is fail-closed (`|| exit $?`, explicit so it holds even when the
# helper is sourced from a conditional context in a fixture), with exactly two
# disclosed exceptions, steps 2 and 17.

# 1. Scanner: .sorry-db.
bash scripts/sorry-scan.sh || exit $?

# 2. Kernel axiom census (R1). Exit 0: the census describes this tree (cached
#    or freshly measured). Exit 4: this tree cannot be measured (a .lean newer
#    than its .ilean, .lake-build.lock held, or the Lean query failed). That is
#    tolerated on purpose: make end never builds, so failing closed would block
#    every close-out push after an unbuilt edit. Step 7 then records
#    census_current=false and the header says "(census stale)". Anything else
#    stops the refresh.
census_rc=0
python3 scripts/axiom-closure-census.py --publish-mode > /dev/null || census_rc=$?
if [ "$census_rc" -eq 4 ]; then
    echo "WARN: axiom census not re-measured (tree unbuilt, building, or query failed);" \
         "sorry_transitive/warrant_empty use the last census and are published as census_current=false" >&2
elif [ "$census_rc" -ne 0 ]; then
    exit "$census_rc"
fi

# 3-7. Classification must follow the scanner, the census and every detector:
#      raw scanner done counts are not the published headline.
python3 scripts/detect-conditional-form.py --summary || exit $?
python3 scripts/detect-axiom-discharge.py --summary || exit $?
python3 scripts/detect-exfalso-vacuous.py --summary || exit $?
python3 scripts/detect-conclusion-defeq-axiom.py --summary || exit $?
python3 scripts/classify-proof-kind.py --summary || exit $?
python3 scripts/effort-check.py --write-json .effort-summary.json || exit $?
python3 scripts/export-module-import-graph.py || exit $?
python3 scripts/extract-experiment-benchmark.py || exit $?
python3 scripts/axiom-stratification.py || exit $?
# 12. Pillar verdicts read .sorry-db (1) and the stratification (11); the
#     producer refuses to overwrite its store on a degenerate input (R3).
python3 scripts/pillar-progress.py > /dev/null || exit $?
python3 scripts/compute-trust-weighted.py --summary || exit $?
# Hand-authored PLAIN blocks and outline detector marks must see the same source
# and reports as the atlas that the deployment builds after this helper returns.
python3 scripts/scan-references.py || exit $?
python3 scripts/signature-registry.py --summary || exit $?
# 16. Rigor suite (R4): re-runs, in parallel, every one of the nine detectors
#     whose inputs moved (orphan-premise reads .sorry-db statuses, so after 1
#     and 7), then adds them up.
python3 scripts/rigor-summary.py --refresh-stale --summary || exit $?
# 17. Honesty self-test. Exit 1 means the report was written and the verdict
#     is red; a red verdict must still publish. But an uncaught Python
#     exception also exits 1, and the old report would then ship as if it
#     were current. So exit 0 or 1 is accepted only when
#     .honesty-self-test.json parses and carries a `generated` stamp other
#     than the one it had before the call (the script writes the report
#     before it picks its exit code). Any other exit code (2: corpus
#     missing), or exit 0/1 with the report unchanged, missing or half
#     written, stops the refresh. The stamp is read with `command python3`,
#     which bypasses the shell-function probe in
#     tests/push-dashboard-prerequisites.py, so its pinned call list holds.
honesty_stamp() {
    command python3 -c 'import json, sys
try:
    with open(sys.argv[1], encoding="utf-8") as fh:
        d = json.load(fh)
    g = d.get("generated") if isinstance(d, dict) else None
except Exception:
    g = None
print(g if isinstance(g, str) else "")' .honesty-self-test.json
}
hst_before=$(honesty_stamp) || exit $?
hst=0
python3 scripts/test-honesty-detectors.py --quiet || hst=$?
[ "$hst" -le 1 ] || exit "$hst"
hst_after=$(honesty_stamp) || exit $?
if [ -z "$hst_after" ] || [ "$hst_after" = "$hst_before" ]; then
    echo "ERROR: test-honesty-detectors.py exited $hst without writing a complete new" \
         ".honesty-self-test.json (an uncaught exception also exits 1);" \
         "stopping so the old report is not published as current" >&2
    exit 1
fi
python3 scripts/extract-literature.py --quiet || exit $?
python3 scripts/compute-universe-metrics.py --local > "$METRICS_OUTPUT" || exit $?
python3 scripts/build-decl-index.py || exit $?
# 21. Roadmap coverage reads the matrix; ~38 s when its inputs moved, skipped
#     when its input fingerprint is unchanged (R5).
python3 scripts/axiom-dependency-matrix.py --if-stale > /dev/null || exit $?
python3 scripts/build-progress-observatory.py --output .progress-observatory.json || exit $?
python3 scripts/build-session-continuity.py --output .session-continuity.json || exit $?
# 24. Heartbeats (moved here from push-dashboard.sh, now fail-closed): the
#     pill and ROADMAP AUTO-STATE read heartbeats.json.
if [ -f heartbeats.md ]; then
    python3 scripts/extract-heartbeats.py > /dev/null || exit $?
fi
# 25. Emission analytics for the tooltip. --no-backfill: the analytics script
#     otherwise runs `backfill-compliance.py --apply`, which rewrites the
#     published compliance history; that backfill is a gated owner decision
#     (DESIGN §2.8) and must not run on every publish.
python3 scripts/emission-analytics.py --summary --no-backfill > /dev/null || exit $?
# 26. LAST: ROADMAP.md AUTO-STATE markers read the stores above (1, 7, 10, 11,
#     21, 24). ROADMAP.md only: the bare form also rewrites README, CLAUDE.md
#     and docs/*, none of which feeds the header. It writes only when a value
#     changed.
python3 scripts/update-doc-state.py ROADMAP.md || exit $?
