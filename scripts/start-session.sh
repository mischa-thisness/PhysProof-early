#!/bin/bash
# start-session.sh — Prepare context for a Claude Code session
# Usage: ./scripts/start-session.sh
#
# Generates .session-briefing.md with everything Claude Code needs
# to pick up where the last session left off.
#
# Step order is optimized: slow/gating steps first, fast steps after.
# Independent steps 5-8 run in PARALLEL via temp files + background jobs.
# With 1M context, the briefing is COMPREHENSIVE — no truncation.

set -euo pipefail

# Source shared library
. "$(dirname "$0")/_session-lib.sh"

# Parse flags
WARM_START=false
if [ "${1:-}" = "--warm" ]; then
    WARM_START=true
    # Check if warm start is valid (loop state exists and is fresh)
    if read_loop_state 2>/dev/null && [ "${LOOP_AGE_S:-9999}" -lt 300 ]; then
        echo "(warm start — skipping redundant checks)"
    else
        WARM_START=false  # state too old, fall back to cold
    fi
fi

mkdir -p JOURNAL

# ── Temp file cleanup ─────────────────────────────────────────────────
TMPDIR_SESSION=$(umask 077 && mktemp -d /tmp/physproof-session-XXXXXX)
trap 'rm -rf "$TMPDIR_SESSION"' EXIT

# ── Determine session number ──────────────────────────────────────────
# Filters to strictly-numeric session IDs only: session-247.md counts;
# session-247-continuation.md, session-247-draft.md etc. are IGNORED.
# (Prevents bash arithmetic errors from non-numeric suffixes — session 247 bug.)
SESSION_NUM=$(ls -1 JOURNAL/session-*.md 2>/dev/null \
    | sed 's/.*session-0*//' \
    | sed 's/\.md$//' \
    | grep -E '^[0-9]+$' \
    | sort -n | tail -1 || echo 0)
SESSION_NUM=${SESSION_NUM:-0}
SESSION_NUM=$((SESSION_NUM + 1))

# ── Phantom-session guard ─────────────────────────────────────────────
# If the most recent journal is a fresh auto-stub (age < 600s) AND no new
# proof work has been logged to activity.log since then, reuse the same
# session number instead of incrementing. Prevents the sessions 237/245
# pattern where the counter advances 244→245→246 without any iteration.
PREV_NUM=$((SESSION_NUM - 1))
PREV_JOURNAL="JOURNAL/session-$(printf '%03d' "$PREV_NUM").md"
if [ -f "$PREV_JOURNAL" ] && grep -q 'Auto-generated: yes' "$PREV_JOURNAL" 2>/dev/null; then
    JOURNAL_AGE=$(( $(date +%s) - $(stat -c%Y "$PREV_JOURNAL" 2>/dev/null || echo 0) ))
    # Also check no real proof work since — count `proved` events newer than the journal
    PROVED_SINCE=$(grep -c '^\[.*\] proved' JOURNAL/activity.log 2>/dev/null || echo 0)
    PROVED_AT_JOURNAL_WRITE=$(grep -c '^\[.*\] proved' "$PREV_JOURNAL" 2>/dev/null || echo 0)
    if [ "$JOURNAL_AGE" -lt 600 ] && [ "$PROVED_SINCE" -le "$PROVED_AT_JOURNAL_WRITE" ]; then
        echo "  ⚠ Phantom-session guard: previous session $PREV_NUM is a fresh auto-stub (age: ${JOURNAL_AGE}s, no new proofs). Reusing session number $PREV_NUM."
        SESSION_NUM=$PREV_NUM
        # Emit so the dashboard records the reuse
        bash scripts/emit.sh pipeline_step "session_$(printf '%03d' "$PREV_NUM")" "phantom-guard: reusing session $PREV_NUM (previous stub was only ${JOURNAL_AGE}s old)" 2>/dev/null || true
    fi
fi

SESSION_ID=$(printf '%03d' $SESSION_NUM)
SESSION_FILE="JOURNAL/session-${SESSION_ID}.md"
START_TIME=$(date +%s)

echo "+==========================================+"
echo "|   PhysProof Session $SESSION_ID                 |"
echo "+==========================================+"

# ══════════════════════════════════════════════════════════════════════
# STEP 1: BUILD (slowest step, gates everything — run first)
#
# BUILD CACHE: Skip if no .lean files changed since last clean build.
# The cache marker is .build-clean-stamp — touched after each clean build.
# ══════════════════════════════════════════════════════════════════════
# ── Step 0a: Proactive activity.log rotation (prevent unbounded growth) ──
bash "$(dirname "$0")/rotate-activity-log.sh" 2>/dev/null || true

# ── Step 0b: Freshness watchdog (quick, pre-build) ──
echo "-> [0/10] Freshness check..."
FRESHNESS_OUT=$(python3 scripts/freshness-watchdog.py --repair 2>/dev/null | tail -15 || echo "(freshness check unavailable)")
echo "   $(python3 scripts/freshness-watchdog.py --summary 2>/dev/null || echo '(unavailable)')"

echo "-> [1/10] Building project..."

# Warm start: skip build if loop state says last build was clean and no .lean changes
BUILD_CACHED=false
if $WARM_START && [ "$LOOP_BUILD_CLEAN" = "true" ] && ! check_lean_changes .build-clean-stamp; then
    BUILD_CACHED=true
    echo "   Warm start — build skipped (loop state: clean, no .lean changes)"
fi
if [ -f .build-clean-stamp ]; then
    STAMP_MTIME=$(stat -c %Y .build-clean-stamp 2>/dev/null || stat -f %m .build-clean-stamp 2>/dev/null || echo 0)
    NEWEST_LEAN=$(find PhysProof/ -name '*.lean' -newer .build-clean-stamp -print -quit 2>/dev/null || true)
    LAKEFILE_CHANGED=$(find . -maxdepth 1 -name 'lakefile.*' -newer .build-clean-stamp -print -quit 2>/dev/null || true)
    TOOLCHAIN_CHANGED=$(find . -maxdepth 1 -name 'lean-toolchain' -newer .build-clean-stamp -print -quit 2>/dev/null || true)
    if [ -z "$NEWEST_LEAN" ] && [ -z "$LAKEFILE_CHANGED" ] && [ -z "$TOOLCHAIN_CHANGED" ]; then
        BUILD_CACHED=true
        echo "   Build cache hit — no .lean/lakefile/toolchain changes since last clean build"
    fi
fi

if [ "$BUILD_CACHED" = false ]; then
    BUILD_OUT=$(LAKE_NO_EMIT=1 bash scripts/lake-build.sh 2>&1 || true)
    ERRORS=$(echo "$BUILD_OUT" | grep -c "error:" 2>/dev/null || true)
    BUILD_ERRORS=""
    if [ "$ERRORS" -gt 0 ]; then
        # Capture ALL build errors
        BUILD_ERRORS=$(echo "$BUILD_OUT" | grep -B1 -A5 "error:")
    else
        # Clean build — touch the cache stamp
        touch .build-clean-stamp
    fi
else
    ERRORS=0
    BUILD_ERRORS=""
    BUILD_OUT="(cached — skipped)"
fi
echo "   Build: $([ "$ERRORS" -eq 0 ] && echo "clean" || echo "$ERRORS errors")"
emit_pipeline "build" "session $SESSION_ID: $([ "$ERRORS" -eq 0 ] && echo 'build clean' || echo "$ERRORS build errors")"

# ══════════════════════════════════════════════════════════════════════
# STEP 2: SORRY SCAN (fast, needed for stats + targets)
# ══════════════════════════════════════════════════════════════════════
echo "-> [2/10] Scanning sorry's..."
SORRY_SCAN_ERR=""
if ! bash scripts/sorry-scan.sh 2>.sorry-scan-errors; then
    SORRY_SCAN_ERR=$(cat .sorry-scan-errors 2>/dev/null || echo "unknown error")
    echo "   (scan failed: $SORRY_SCAN_ERR)"
fi

# ══════════════════════════════════════════════════════════════════════
# STEP 3: STATS (from sorry-db, needed for briefing header + terminal)
# ══════════════════════════════════════════════════════════════════════
echo "-> [3/10] Computing stats..."
SORRY_COUNT=$(grep -rc 'sorry' --include='*.lean' PhysProof/ 2>/dev/null | awk -F: '{s+=$2}END{print s}' || echo "?")

STATS=$(python3 -c "
import json
try:
    with open('.sorry-db') as f:
        s = json.load(f).get('stats', {})
    print(f\"{s.get('total','?')}|{s.get('done','?')}|{s.get('ready','?')}|{s.get('blocked','?')}|{s.get('stuck','?')}\")
except: print('?|?|?|?|?')
" 2>/dev/null || echo "?|?|?|?|?")
IFS='|' read -r TOTAL DONE READY BLOCKED STUCK <<< "$STATS"

# Count weak axioms (bare Prop fields suppressed via @[nolint barePropField]).
# Exclude PhysProof/Linter.lean so the linter's own docstring reference
# (which mentions "@[nolint barePropField]" as an example) is not counted.
WEAK_AXIOMS=$(grep -rc '@\[nolint.*barePropField' PhysProof/ --include="*.lean" --exclude=Linter.lean 2>/dev/null | grep -v ':0$' | cut -d: -f2 | paste -sd+ | bc 2>/dev/null || echo "0")

# ══════════════════════════════════════════════════════════════════════
# STEPS 4-8: PARALLEL INTEGRITY CHECKS + DATA GATHERING
#
# 16 integrity checks are grouped into 3 waves by dependency:
#   Wave 1 (15 checks): read-only on .lean/.sorry-db — fully parallel
#   Wave 2 (4 checks): require clean build — parallel after Wave 1
#   Wave 3 (1 check):  #lint compiles a .lean file — started early, overlaps Wave 2
#
# Steps 5-8 (targets, git, hypothesis, history) are independent of
# integrity checks and run concurrently with Wave 1.
#
# All jobs write output to $TMPDIR_SESSION/<name> temp files.
# ══════════════════════════════════════════════════════════════════════
if $WARM_START; then
    echo "-> [4-8] Warm start — skipping integrity checks, running data gathering only..."
    emit_pipeline "integrity" "session $SESSION_ID: warm start — integrity skipped"

    # Write skip markers so integrity-summary.py knows these were skipped
    for check in audit vacuous contagion deps sig-drift sorry-docs csimp imports \
                 noncomputable struct-fields tautologies instance-sorrys vacuous-axioms \
                 citation-lint dashboard-yaml-lint proof-chain-lint nolint-audit lint \
                 axiom-trace axiom-audit envcheck proof-metrics; do
        echo "(skipped — warm start)" > "$TMPDIR_SESSION/$check.out"
    done
    PARALLEL_FAILURES=0
else
echo "-> [4-8] Running integrity checks (21) + data gathering in parallel..."
fi  # warm-start gate for integrity header

# Data gathering jobs run in BOTH cold and warm modes
if ! $WARM_START; then
# ── Wave 1 (no build dependency) + Steps 5-8 — all launched together ──

# 4a. Audit scan (@audit tags → .audit-db)
(
    bash scripts/audit-scan.sh --stats 2>"$TMPDIR_SESSION/audit-errors" || true
) > "$TMPDIR_SESSION/audit.out" &
PID_AUDIT=$!

# 4b. Vacuous scan
(
    python3 scripts/detect-vacuous.py --summary 2>/dev/null || echo "(vacuous scan failed)"
) > "$TMPDIR_SESSION/vacuous.out" &
PID_VACUOUS=$!

# 4d. Axiom contagion (sorry'd defs used as values downstream)
(
    python3 scripts/axiom-contagion.py --summary 2>/dev/null || echo "(contagion check failed)"
) > "$TMPDIR_SESSION/contagion.out" &
PID_CONTAGION=$!

# 4e. Dependency graph validation (cycles, dangling refs, transitive blocks)
(
    python3 scripts/validate-deps.py --summary 2>/dev/null || echo "(dep validation failed)"
) > "$TMPDIR_SESSION/deps.out" &
PID_DEPS=$!

# 4f. Type signature drift (compare against previous session's snapshot)
(
    python3 scripts/signature-registry.py --summary 2>/dev/null || echo "(signature check failed)"
) > "$TMPDIR_SESSION/sig-drift.out" &
PID_SIG_DRIFT=$!

# 4g. Sorry documentation + noncomputable creep audit
(
    python3 scripts/sorry-doc-audit.py --summary 2>/dev/null || echo "(sorry doc audit failed)"
) > "$TMPDIR_SESSION/sorry-docs.out" &
PID_SORRY_DOCS=$!

# 4h. @[csimp] / compiler trust scan
(
    bash scripts/csimp-scan.sh --summary 2>/dev/null || echo "(csimp scan failed)"
) > "$TMPDIR_SESSION/csimp.out" &
PID_CSIMP=$!

# 4j. Import hygiene
(
    bash scripts/check-imports.sh --summary 2>/dev/null || echo "(import check failed)"
) > "$TMPDIR_SESSION/imports.out" &
PID_IMPORTS=$!

# 4k. Noncomputable audit (layer analysis + constructive opportunities)
(
    python3 scripts/noncomputable-audit.py --summary 2>/dev/null || echo "(noncomputable audit failed)"
) > "$TMPDIR_SESSION/noncomputable.out" &
PID_NONCOMPUTABLE=$!

# 4l. Structure field audit (True placeholder fields in structures)
(
    python3 scripts/structure-field-audit.py --summary 2>/dev/null || echo "(structure field audit failed)"
) > "$TMPDIR_SESSION/struct-fields.out" &
PID_STRUCT_FIELDS=$!

# 4m. Tautology audit (proofs that prove nothing meaningful)
(
    python3 scripts/tautology-audit.py --summary 2>/dev/null || echo "(tautology audit failed)"
) > "$TMPDIR_SESSION/tautologies.out" &
PID_TAUTOLOGIES=$!

# 4n. Instance sorry audit (sorry'd typeclass instances — silent contagion)
(
    python3 scripts/instance-sorry-audit.py --summary 2>/dev/null || echo "(instance sorry audit failed)"
) > "$TMPDIR_SESSION/instance-sorrys.out" &
PID_INSTANCE_SORRYS=$!

# 4o. Vacuous axiom audit (bare Prop fields in structures — no mathematical content)
(
    python3 scripts/vacuous-axiom-audit.py --summary 2>/dev/null || echo "(vacuous axiom audit failed)"
) > "$TMPDIR_SESSION/vacuous-axioms.out" &
PID_VACUOUS_AXIOMS=$!

# 4p. Citation lint (sorry REFERENCE documentation coverage)
(
    bash scripts/citation-lint.sh --summary 2>/dev/null || echo "(citation lint failed)"
) > "$TMPDIR_SESSION/citation-lint.out" &
PID_CITATION_LINT=$!

# 4q. Dashboard YAML lint (validate @dashboard headers)
(
    bash scripts/dashboard-yaml-lint.sh --summary 2>/dev/null || echo "(dashboard yaml lint failed)"
) > "$TMPDIR_SESSION/dashboard-yaml-lint.out" &
PID_DASHBOARD_YAML=$!

# 4r. Proof chain lint (verify DAG matches sorry-db)
(
    python3 scripts/proof-chain-lint.py --summary 2>/dev/null || echo "(proof chain lint failed)"
) > "$TMPDIR_SESSION/proof-chain-lint.out" &
PID_PROOF_CHAIN=$!

# 4s. @[nolint] suppression audit (detect new suppressions)
(
    bash scripts/nolint-audit.sh --check 2>/dev/null || echo "(nolint audit failed)"
) > "$TMPDIR_SESSION/nolint-audit.out" &
PID_NOLINT=$!

# 4i. #lint (Wave 3 — slowest check, start early so it overlaps everything)
(
    bash scripts/run-lint.sh --summary 2>/dev/null || echo "(lint check failed)"
) > "$TMPDIR_SESSION/lint.out" &
PID_LINT=$!
fi  # end of: if ! $WARM_START (integrity checks)

# 5. Top targets (9) — runs in both cold and warm modes
(
    python3 scripts/next-target.py --top 9 2>/dev/null || echo "(run sorry-scan first)"
) > "$TMPDIR_SESSION/targets.md" &
PID_TARGETS=$!

# 5b. Per-target knowledge bundles (accumulated learning from 186+ sessions)
(
    python3 scripts/target-knowledge.py --top 9 2>/dev/null || echo "(target knowledge unavailable)"
) > "$TMPDIR_SESSION/target-knowledge.md" &
PID_KNOWLEDGE=$!

# 5c. Reclassify unblocked sorrys (resolve done blockers)
(
    python3 scripts/reclassify-unblocked.py --summary 2>/dev/null || echo "(reclassify unavailable)"
) > "$TMPDIR_SESSION/reclassify.out" &
PID_RECLASSIFY=$!

# 5d. Statement triage (vacuity, contagion, false patterns — from session 192 innovation)
(
    python3 scripts/triage-statements.py --summary 2>/dev/null || echo "(triage unavailable)"
) > "$TMPDIR_SESSION/triage.out" &
PID_TRIAGE=$!

# 5e. Proof sketch progress (near-complete partial proofs)
(
    python3 scripts/extract-sketches.py --near-complete --summary 2>/dev/null || echo "(sketches unavailable)"
) > "$TMPDIR_SESSION/sketches.out" &
PID_SKETCHES=$!

# 5f. Contagion-aware priority ranking (integrates triage + sketches + contagion)
(
    python3 scripts/contagion-priority.py --top 10 2>/dev/null || echo "(priority ranking unavailable)"
) > "$TMPDIR_SESSION/priority.out" &
PID_PRIORITY=$!

# 5g. Axiom stratification (trust level distribution — session 213)
(
    python3 scripts/axiom-stratification.py 2>&1 | tail -20 || echo "(stratification unavailable)"
) > "$TMPDIR_SESSION/stratification.out" &
PID_STRATIFICATION=$!

# 5h. Conditional-form detection (tautological "done" inflation — session 213)
(
    python3 scripts/detect-conditional-form.py --summary 2>&1 | grep -E "SUMMARY|WARNING|Report:" || echo "(conditional-form unavailable)"
) > "$TMPDIR_SESSION/conditional-form.out" &
PID_CONDITIONAL=$!

# 5i. Axiom-experiment dependency matrix (which experiments validate which axioms — session 213)
(
    python3 scripts/axiom-dependency-matrix.py --summary 2>&1 || echo "(axiom matrix unavailable)"
) > "$TMPDIR_SESSION/axiom-matrix.out" &
PID_AXIOM_MATRIX=$!

# 5j. Experiment benchmark stats (empirical coverage snapshot — session 213)
(
    python3 scripts/extract-experiment-benchmark.py --stats 2>&1 || echo "(benchmark unavailable)"
) > "$TMPDIR_SESSION/benchmark.out" &
PID_BENCHMARK=$!

# 5k. Unused-hypothesis scan (session 247 — cosmetic binder detection)
(
    python3 scripts/detect-unused-hypothesis.py --summary 2>&1 || echo "(unused-hypothesis unavailable)"
) > "$TMPDIR_SESSION/unused-hyp.out" &
PID_UNUSED_HYP=$!

# 5l. Axiom-discharge scan (session 247 — "proof is an axiom invocation")
(
    python3 scripts/detect-axiom-discharge.py --summary 2>&1 || echo "(axiom-discharge unavailable)"
) > "$TMPDIR_SESSION/axiom-discharge.out" &
PID_AXIOM_DISCHARGE=$!

# 5m. Exfalso-vacuous scan (session 247 — False→anything)
(
    python3 scripts/detect-exfalso-vacuous.py --summary 2>&1 || echo "(exfalso unavailable)"
) > "$TMPDIR_SESSION/exfalso.out" &
PID_EXFALSO=$!

# 5n. Proof-kind classifier (session 247 — honest vs decorative done-count breakdown)
(
    python3 scripts/classify-proof-kind.py --markdown 2>&1 || echo "(proof-kind classifier unavailable)"
) > "$TMPDIR_SESSION/proof-kind.md" &
PID_PROOF_KIND=$!

# 6. Git context (commits + file changes since last session)
(
    LAST_SESSION_COMMIT=$(git log --all --oneline --grep="^session\|^agent:\|^chore: session\|make end" --format="%H" -1 2>/dev/null || echo "")
    if [ -n "$LAST_SESSION_COMMIT" ]; then
        GIT_LOG=$(git log --oneline "$LAST_SESSION_COMMIT"..HEAD 2>/dev/null || echo "(could not compute log)")
        GIT_DIFF_STAT=$(git diff --stat "$LAST_SESSION_COMMIT"..HEAD 2>/dev/null || echo "(could not compute diff)")
        if [ -z "$GIT_LOG" ] && [ -z "$GIT_DIFF_STAT" ]; then
            echo "(no changes since last session commit: $(git log --oneline -1 "$LAST_SESSION_COMMIT" 2>/dev/null))"
        else
            echo "### Commits since last session"
            echo '```'
            echo "$GIT_LOG"
            echo '```'
            echo ""
            echo "### Files changed"
            echo '```'
            echo "$GIT_DIFF_STAT"
            echo '```'
        fi
    else
        echo "(could not find last session commit)"
    fi
) > "$TMPDIR_SESSION/git-context.md" &
PID_GIT=$!

# 7. Hypothesis annotations (fetch phys tag only, retag after ingestion)
(
    python3 scripts/fetch-hypothesis-docs.py --emit "$SESSION_ID" 2>"$TMPDIR_SESSION/hypothesis-errors" || echo ""
) > "$TMPDIR_SESSION/hypothesis.md" &
PID_HYPOTHESIS=$!

# 8. History synthesis (last 24 sessions, full content, no compaction)
(
    python3 scripts/synthesize-history.py --recent 5 --no-archive 2>/dev/null || echo "(history synthesis failed)"
) > "$TMPDIR_SESSION/history.md" &
PID_HISTORY=$!

# ── Wait for all parallel jobs ────────────────────────────────────────
PARALLEL_FAILURES=0

if ! $WARM_START; then
# Wave 1 integrity checks (skipped in warm mode)
wait $PID_AUDIT       || { echo "   (audit scan failed)";    PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_VACUOUS     || { echo "   (vacuous scan failed)";  PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_CONTAGION   || { echo "   (contagion failed)";     PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_DEPS        || { echo "   (deps failed)";          PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_SIG_DRIFT   || { echo "   (sig drift failed)";     PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_SORRY_DOCS  || { echo "   (sorry docs failed)";    PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_NONCOMPUTABLE || { echo "   (noncomputable audit failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_CSIMP       || { echo "   (csimp failed)";         PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_IMPORTS     || { echo "   (imports failed)";       PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_STRUCT_FIELDS || { echo "   (struct fields failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_TAUTOLOGIES || { echo "   (tautologies failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_INSTANCE_SORRYS || { echo "   (instance sorrys failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_VACUOUS_AXIOMS || { echo "   (vacuous axioms failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_CITATION_LINT  || { echo "   (citation lint failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_DASHBOARD_YAML || { echo "   (dashboard yaml lint failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_PROOF_CHAIN    || { echo "   (proof chain lint failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_NOLINT         || { echo "   (nolint audit failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }

echo "   Wave 1 complete (${PARALLEL_FAILURES:-0} failures)"

# Stamp scan completion — end-session.sh uses this to skip redundant re-scans
touch .session-scan-stamp

# Fix up audit.out if scan failed but errors were captured
if [ -s "$TMPDIR_SESSION/audit-errors" ] && [ ! -s "$TMPDIR_SESSION/audit.out" ]; then
    echo "(audit scan failed: $(cat "$TMPDIR_SESSION/audit-errors"))" > "$TMPDIR_SESSION/audit.out"
fi
# Note: integrity check outputs stay in $TMPDIR_SESSION/*.out files.
# The integrity-summary.py script reads them directly — no shell variables needed.
fi  # end of: if ! $WARM_START (wave 1 wait)

# Steps 5-8 data gathering (runs in both cold and warm modes)
wait $PID_TARGETS     || { echo "   (targets failed)";     PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_KNOWLEDGE   || echo "   (target knowledge failed)"
wait $PID_RECLASSIFY  || echo "   (reclassify failed)"
wait $PID_TRIAGE      || echo "   (triage failed)"
wait $PID_SKETCHES    || echo "   (sketches failed)"
wait $PID_PRIORITY    || echo "   (priority failed)"
wait $PID_STRATIFICATION || echo "   (stratification failed)"
wait $PID_CONDITIONAL || echo "   (conditional-form failed)"
wait $PID_AXIOM_MATRIX || echo "   (axiom matrix failed)"
wait $PID_BENCHMARK   || echo "   (benchmark failed)"
wait $PID_UNUSED_HYP  || echo "   (unused-hypothesis failed)"
wait $PID_AXIOM_DISCHARGE || echo "   (axiom-discharge failed)"
wait $PID_EXFALSO     || echo "   (exfalso failed)"
wait $PID_PROOF_KIND  || echo "   (proof-kind failed)"

# Emit honesty events to the live feed (counts + deltas + alarms)
bash scripts/emit-honesty-events.sh "$SESSION_NUM" 2>/dev/null || true

wait $PID_GIT         || { echo "   (git context failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_HYPOTHESIS  || { echo "   (hypothesis failed)";  PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_HISTORY     || { echo "   (history failed)";     PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }

# Log hypothesis errors if any
if [ -s "$TMPDIR_SESSION/hypothesis-errors" ]; then
    cat "$TMPDIR_SESSION/hypothesis-errors" | sed 's/^/   /' >&2
fi

# Read steps 5-8 results into variables
TARGETS=$(cat "$TMPDIR_SESSION/targets.md")
TARGET_KNOWLEDGE=$(cat "$TMPDIR_SESSION/target-knowledge.md" 2>/dev/null || echo "")
RECLASSIFY_OUT=$(cat "$TMPDIR_SESSION/reclassify.out" 2>/dev/null || echo "")
TRIAGE_OUT=$(cat "$TMPDIR_SESSION/triage.out" 2>/dev/null || echo "")
SKETCHES_OUT=$(cat "$TMPDIR_SESSION/sketches.out" 2>/dev/null || echo "")
PRIORITY_OUT=$(cat "$TMPDIR_SESSION/priority.out" 2>/dev/null || echo "")
STRATIFICATION_OUT=$(cat "$TMPDIR_SESSION/stratification.out" 2>/dev/null || echo "")
CONDITIONAL_OUT=$(cat "$TMPDIR_SESSION/conditional-form.out" 2>/dev/null || echo "")
AXIOM_MATRIX_OUT=$(cat "$TMPDIR_SESSION/axiom-matrix.out" 2>/dev/null || echo "")
BENCHMARK_OUT=$(cat "$TMPDIR_SESSION/benchmark.out" 2>/dev/null || echo "")
UNUSED_HYP_OUT=$(cat "$TMPDIR_SESSION/unused-hyp.out" 2>/dev/null || echo "")
AXIOM_DISCHARGE_OUT=$(cat "$TMPDIR_SESSION/axiom-discharge.out" 2>/dev/null || echo "")
EXFALSO_OUT=$(cat "$TMPDIR_SESSION/exfalso.out" 2>/dev/null || echo "")
PROOF_KIND_OUT=$(cat "$TMPDIR_SESSION/proof-kind.md" 2>/dev/null || echo "")
python3 scripts/effort-check.py --write-json .effort-summary.json > /dev/null 2>&1 || true
EFFORT_BRIEFING=$(python3 scripts/effort-check.py --briefing 2>/dev/null || echo "")
EFFORT_SUMMARY=$(python3 scripts/effort-check.py --summary 2>/dev/null || echo "")
GIT_CONTEXT=$(cat "$TMPDIR_SESSION/git-context.md")
HYPOTHESIS_MD=$(cat "$TMPDIR_SESSION/hypothesis.md")
HISTORY_SYNTHESIS=$(cat "$TMPDIR_SESSION/history.md")

echo "   Data gathering complete"

# ── Wave 2 (build-dependent checks — parallel) ───────────────────────
if $WARM_START; then
    echo "   Wave 2+3: skipped (warm start)"
elif [ "$ERRORS" -eq 0 ]; then
    echo "   Wave 2: build-dependent checks (4 in parallel)..."

    # 4c. Axiom trace on milestone theorems
    (
        python3 -c "
import subprocess, re, tempfile, os

milestones = [
    ('yang_mills_existence_and_mass_gap', 'PhysProof/Targets/YangMillsMassGap.lean'),
    ('free_scalar_has_mass_gap', 'PhysProof/Targets/YangMillsMassGap.lean'),
    ('spectral_theorem', 'PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean'),
    ('stones_theorem', 'PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean'),
    ('it_from_bit', 'PhysProof/Foundations/ItFromBit/ItFromBit.lean'),
]

results = []
for name, filepath in milestones:
    try:
        module = filepath.replace('/', '.').replace('.lean', '')
        script = f'import {module}\n#print axioms {name}\n'
        with tempfile.NamedTemporaryFile(mode='w', suffix='.lean', dir='.', delete=False) as tf:
            tf.write(script)
            tf_path = tf.name
        try:
            out = subprocess.run(['lake', 'env', 'lean', tf_path],
                               capture_output=True, text=True, timeout=60)
        finally:
            os.unlink(tf_path)
        combined = out.stdout + out.stderr
        axiom_lines = [l.strip() for l in combined.split('\n')
                      if l.strip() and not l.strip().startswith('import')
                      and 'Lean' not in l and 'lake' not in l.lower()]
        unexpected = [a for a in axiom_lines
                     if a and 'sorryAx' not in a
                     and 'propext' not in a
                     and 'Quot.sound' not in a
                     and 'Classical.choice' not in a
                     and name not in a
                     and 'depends on' not in a.lower()
                     and \"'\" not in a]
        status = 'CLEAN' if not unexpected else f'UNEXPECTED: {unexpected}'
        has_sorry = any('sorryAx' in a for a in axiom_lines)
        results.append(f'- \`{name}\`: {\"sorryAx\" if has_sorry else \"no sorryAx\"} | {status}')
    except Exception as e:
        results.append(f'- \`{name}\`: (check failed: {e})')

print('\n'.join(results))
" 2>/dev/null || echo "(axiom trace check failed)"
    ) > "$TMPDIR_SESSION/axiom-trace.out" &
    PID_AXIOM_TRACE=$!

    # 4k. Full axiom audit
    (
        bash scripts/axiom-audit.sh --summary 2>/dev/null || echo "(axiom audit failed)"
    ) > "$TMPDIR_SESSION/axiom-audit.out" &
    PID_AXIOM_AUDIT=$!

    # 4l. Environment replay via lean4checker
    (
        bash scripts/envcheck.sh --summary 2>/dev/null || echo "(envcheck failed or not installed)"
    ) > "$TMPDIR_SESSION/envcheck.out" &
    PID_ENVCHECK=$!

    # 4m. Proof term metrics
    (
        bash scripts/proof-metrics.sh --summary 2>/dev/null || echo "(proof metrics failed)"
    ) > "$TMPDIR_SESSION/proof-metrics.out" &
    PID_PROOF_METRICS=$!

    # Wait for Wave 2
    wait $PID_AXIOM_TRACE   || { echo "   (axiom trace failed)";   PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
    wait $PID_AXIOM_AUDIT   || { echo "   (axiom audit failed)";   PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
    wait $PID_ENVCHECK      || { echo "   (envcheck failed)";      PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
    wait $PID_PROOF_METRICS || { echo "   (proof metrics failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }

    echo "   Wave 2 complete (4 checks)"
else
    # Write skip markers so integrity-summary.py knows these were skipped
    echo "(skipped — build is broken)" > "$TMPDIR_SESSION/axiom-trace.out"
    echo "(skipped — build is broken)" > "$TMPDIR_SESSION/axiom-audit.out"
    echo "(skipped — build is broken)" > "$TMPDIR_SESSION/envcheck.out"
    echo "(skipped — build is broken)" > "$TMPDIR_SESSION/proof-metrics.out"
fi

if ! $WARM_START; then
# ── Wave 3: #lint (started with Wave 1, wait for it now) ─────────────
echo "   Waiting for #lint..."
wait $PID_LINT || { echo "   (lint failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
fi

echo "   Integrity checks complete ($PARALLEL_FAILURES failures)"
emit_pipeline "integrity" "session $SESSION_ID: all checks complete ($PARALLEL_FAILURES failures)"

# ══════════════════════════════════════════════════════════════════════
# STEP 9: LEAN FILE INDEX (compact — Claude reads files on-demand)
#
# Instead of dumping every .lean file verbatim (~4.4MB), generate a
# compact index with filename, line count, and open sorry count.
# Claude has Read/Grep/Glob tools to access file contents when needed.
# ══════════════════════════════════════════════════════════════════════
echo "-> [9/10] Building Lean file index..."
LEAN_FILE_INDEX=$(python3 scripts/session_helpers.py file-index 2>/dev/null)

if [ -z "$LEAN_FILE_INDEX" ]; then
    echo "   WARNING: File index generation failed"
    LEAN_FILE_INDEX="## Lean file index\n\n(generation failed — use Glob/Grep to explore PhysProof/)"
fi
echo "   Index: ${#LEAN_FILE_INDEX} chars (was ~4.4MB as full snapshot)"

# ══════════════════════════════════════════════════════════════════════
# STEP 10: WRITE BRIEFING (comprehensive — use all 1M context)
# ══════════════════════════════════════════════════════════════════════
echo "-> [10/10] Writing briefing..."
cat > .session-briefing.md << BRIEF
# Session $SESSION_ID Briefing — $(date '+%Y-%m-%d %H:%M')

## Build status
$([ "$ERRORS" -eq 0 ] && echo "Project compiles cleanly." || echo "**$ERRORS build errors — FIX THESE FIRST**")
$([ -n "$BUILD_ERRORS" ] && echo "" && echo '```' && echo "$BUILD_ERRORS" && echo '```')

## Sorry progress
| Metric | Count |
|--------|-------|
| Open sorry's | $TOTAL |
| Proven (done) | $DONE |
| Ready to attempt | $READY |
| Blocked | $BLOCKED |
| Stuck | $STUCK |
| Raw sorry tokens | $SORRY_COUNT |
| Weak axioms (bare Prop) | $WEAK_AXIOMS |

## Integrity check (22 dimensions)

$(python3 scripts/integrity-summary.py "$TMPDIR_SESSION" 2>/dev/null || echo "(integrity summary generation failed)")

## Top proof targets (ranked by impact)
$TARGETS

## Effort audit — under-invested targets

> $EFFORT_SUMMARY

Before declaring ANY target blocked or falling back to \`sorry\`, you must meet the per-target effort minimums (≥ 5 attempts, ≥ 3 strategy families, ≥ 3 probes, ≥ 1 Mathlib search, ≥ 1 counterexample, + post-mortem). See **docs/EFFORT-PROTOCOL.md** for the full protocol. Log every attempt with \`scripts/attempt-log.py\` using strategy prefixes (\`mathlib-lookup:\`, \`direct:\`, \`decomposition:\`, \`alt:\`, \`parallel:\`, \`verification:\`, \`probe:\`, \`POSTMORTEM\`).

$EFFORT_BRIEFING

## Contagion-aware priority ranking
$PRIORITY_OUT

## Statement triage (false/poisoned/suspicious/likely-true)
$TRIAGE_OUT

## Near-complete proof sketches (>70% done)
$SKETCHES_OUT

## Empirical alignment (session 213+)

### Axiom stratification (trust levels)
$STRATIFICATION_OUT

### Conditional-form tautologies (done count inflation)
$CONDITIONAL_OUT

### Axiom-experiment dependency matrix
$AXIOM_MATRIX_OUT

### Experiment benchmark
$BENCHMARK_OUT

## Honest proof-kind breakdown (session 247+)

$PROOF_KIND_OUT

### Cheat detectors (session 247)

- **Unused-hypothesis scan:** $UNUSED_HYP_OUT
- **Axiom-discharge scan:** $AXIOM_DISCHARGE_OUT
- **Exfalso-vacuous scan:** $EXFALSO_OUT

Detail: \`.unused-hypothesis-report.json\`, \`.axiom-discharge-report.json\`, \`.exfalso-vacuous-report.json\`, \`.proof-kind-summary.json\`.

## Target knowledge (accumulated learning from prior sessions)
$TARGET_KNOWLEDGE

$([ -n "$RECLASSIFY_OUT" ] && echo "**Blocker reclassification:** $RECLASSIFY_OUT" || true)

## Batch targets (easy/trivial sorrys grouped by file)

$(python3 scripts/session_helpers.py batch-targets 2>/dev/null || echo "(sorry-db not available — run make scan)")

## Codebase audit (dynamic)

$(python3 scripts/session_helpers.py codebase-audit 2>/dev/null || echo "(sorry-db not available — run make scan)")

## Changes since last session
$GIT_CONTEXT

## Hypothesis annotations
$HYPOTHESIS_MD

$HISTORY_SYNTHESIS

## Intelligence summary

$(python3 scripts/emission-compliance.py --summary 2>/dev/null || echo "(compliance data unavailable)")
$(python3 scripts/retrospective.py --summary 2>/dev/null || echo "(retrospective data unavailable)")
$(python3 scripts/journal-quality.py --summary 2>/dev/null || echo "(journal quality data unavailable)")
$(python3 scripts/emission-analytics.py --summary 2>/dev/null || echo "(analytics unavailable)")

## Emission health

$(
# Daemon status
SYSMETRICS_PID=""
if [ -f "$PROJECT_DIR/.sysmetrics.pid" ]; then
    SYSMETRICS_PID=$(cat "$PROJECT_DIR/.sysmetrics.pid" 2>/dev/null)
    if [ -n "$SYSMETRICS_PID" ] && kill -0 "$SYSMETRICS_PID" 2>/dev/null; then
        echo "- Sysmetrics daemon: RUNNING (pid $SYSMETRICS_PID)"
    else
        echo "- Sysmetrics daemon: DEAD (stale pid $SYSMETRICS_PID) -- will restart via start-daemons.sh"
    fi
else
    echo "- Sysmetrics daemon: NOT RUNNING -- will start via start-daemons.sh"
fi
# Queue depth
if [ -f "$PROJECT_DIR/.emit-queue" ]; then
    QUEUE_DEPTH=$(wc -l < "$PROJECT_DIR/.emit-queue" 2>/dev/null || echo 0)
    if [ "$QUEUE_DEPTH" -gt 0 ] 2>/dev/null; then
        echo "- Emit queue: $QUEUE_DEPTH events pending (dashboard may be unreachable)"
    else
        echo "- Emit queue: empty (all events delivered)"
    fi
else
    echo "- Emit queue: empty (all events delivered)"
fi
# Last activity log entry age
if [ -f "$PROJECT_DIR/JOURNAL/activity.log" ]; then
    LAST_LINE=$(tail -1 "$PROJECT_DIR/JOURNAL/activity.log" 2>/dev/null | grep -oP '^\[\K[0-9:]+' || echo "")
    if [ -n "$LAST_LINE" ]; then
        echo "- Last emission: $LAST_LINE today"
    fi
fi
)

$LEAN_FILE_INDEX

## Your instructions for this session

1. **Read this briefing** — see docs/DASHBOARD-GUIDE.md "Live Feed Emit Protocol" for event types and frequency (15-25 events/session)
2. **Emit session_start with your strategy** (single combined event — do NOT emit a separate strategy event):
   \`./scripts/emit.sh session_start "$SESSION_ID" "Your session strategy here"\`
3. **If build is broken**: fix compilation errors first
4. **Check Hypothesis annotations above** — if any are relevant to the session's proving or tooling work, emit an insight event:
   \`./scripts/emit.sh insight <target> "[hypothesis] <what the annotation contributes>"\`
   Incorporate relevant annotations into your approach (references, strategies, corrections from papers).
5. **Otherwise**: pick the top-ranked ready sorry from the targets above
6. **Apply the Effort Protocol** (docs/EFFORT-PROTOCOL.md) — the default bias is to under-invest. Before bailing on any target:
   - Climb the attempt ladder (mathlib-lookup -> direct -> decomposition -> alt -> \`make prove TARGET=<name>\` -> verification)
   - Log every attempt: \`python3 scripts/attempt-log.py <name> --session $SESSION_ID --strategy '<prefix>:<what>' --result <r> --reason '<why>'\`
   - Check investment: \`make effort TARGET=<name>\` — **RED verdict means KEEP TRYING**, regardless of how blocked it feels
   - If genuinely bailing: write POSTMORTEM first (\`--strategy POSTMORTEM --reason '<4-part post-mortem>'\`). No silent \`sorry\` fallbacks.
   - Tokens are not scarce — the 5h budget exists to be spent. Per-target floors: TRIVIAL 10-30k, EASY 50-100k, MEDIUM 100-300k, HARD 300k-1M.
7. **Work loop**: edit -> \`lake build\` (or \`./scripts/lean-oracle.sh Module.Name\`) -> emit events -> fix -> repeat
8. **Emit events**: Use \`./scripts/emit.sh <type> <target> <msg> [depth]\` throughout the session. Aim for 15-25 events per session.
   Standard: strategy, attempt, code, error, insight, proved, stuck, build.
   Reasoning (emit 6-10 per session): pivot, discovery, translation, counterexample, dependency, difficulty_revision, axiom_alarm, pattern.
   Audience (emit 3-5 per session): struggle, explain, connection. These educate viewers — write for a general audience.
   Optional depth: 1=general, 2=math-literate (default), 3=Lean-specific. Proved events auto-enrich from sorry-db.
9. **Before ending**, write \`$SESSION_FILE\`. Required sections listed in docs/SESSION-PROTOCOL.md "Session Journal Requirements" (12 minimum).
   Full template with examples: \`JOURNAL/TEMPLATE.md\`. Include \`## Hypothesis annotations\` if any were relevant.
   Update \`.sorry-db\` for any sorry you touched:
   \`python3 scripts/update-sorry.py <name> --status done\`
10. **End the session with ONE command**: \`make end MSG="session $SESSION_ID: [what you did]"\`
   This handles: sorry scan -> CLAUDE.md dynamic section update -> journal bridge -> git commit/push -> dashboard sync -> SourceHut sync.
   For parallel sessions: merge agent worktrees, commit, write journal FIRST, then run \`make end\`.
   \`make end\` must run on the **main** branch (it will refuse to run from worktree branches).
BRIEF

BRIEFING_SIZE=$(stat -c%s .session-briefing.md 2>/dev/null || stat -f%z .session-briefing.md 2>/dev/null || echo 0)
emit_pipeline "briefing" "session $SESSION_ID: briefing written ($((BRIEFING_SIZE / 1024))KB)"

# ── Briefing size guard ───────────────────────────────────────────────
# Compact briefing should be ~200-400KB. Warn if it exceeds 500KB.
BRIEFING_KB=$((BRIEFING_SIZE / 1024))
if [ "$BRIEFING_SIZE" -gt 512000 ] 2>/dev/null; then
    echo ""
    echo "   WARNING: Briefing is ${BRIEFING_KB}KB (>500KB)"
    echo "   Expected ~200-400KB with compact format. Check for regressions."
    echo "   Consider: reduce --recent count in synthesize-history.py."
fi

# ══════════════════════════════════════════════════════════════════════
# POST-BRIEFING: Dashboard sync + stats emission
# ══════════════════════════════════════════════════════════════════════

# Sync dashboard state (sorry-db, audit-db, build status)
# NOTE: We do NOT push session journals here — journals haven't changed
# since last `make end`. Journal push happens only in end-session.sh.
echo "-> Syncing dashboard state..."
if [ "$ERRORS" -eq 0 ]; then
    BUILD_STATUS="clean" SKIP_BUILD=1 SKIP_BRIDGE=1 SKIP_JOURNALS=1 bash scripts/push-dashboard.sh 2>&1 | sed 's/^/   /'
else
    BUILD_STATUS="broken" SKIP_BUILD=1 SKIP_BRIDGE=1 SKIP_JOURNALS=1 bash scripts/push-dashboard.sh 2>&1 | sed 's/^/   /'
fi

# Emit ALL stats to live dashboard: context (reset to 0), usage limits, build status
echo "-> Emitting stats to live dashboard..."
bash scripts/emit.sh --health 2>/dev/null || echo "   (dashboard unreachable — emissions will queue)"
bash scripts/emit.sh --context 0 1000000
bash scripts/emit.sh --stats
if [ "$ERRORS" -eq 0 ]; then
    BUILD_LINES=$(wc -l < .last-build-output 2>/dev/null || echo 0)
    BUILD_SORRYS=$(grep -c "uses 'sorry'" .last-build-output 2>/dev/null || echo 0)
    bash scripts/emit.sh build "$SESSION_ID" "session start: build clean ($BUILD_LINES lines, $BUILD_SORRYS sorry)" 2>/dev/null || true
else
    ERR_SAMPLE=$(grep "error:" .last-build-output 2>/dev/null | head -3 | tr '\n' ' | ' | head -c 300)
    bash scripts/emit.sh build "$SESSION_ID" "session start: $ERRORS build errors: $ERR_SAMPLE" 2>/dev/null || true
fi

# Briefing SVGs are generated by Claude in-conversation after session start.
# Claude composes original SVG art and emits via:
#   bash scripts/emit.sh insight "session_NNN" "<svg ...>"
# Fallback: python3 scripts/generate-briefing-svg.py SESSION_ID BUILD_LABEL TOTAL DONE READY STUCK PCT SCORE

# Daemons (sysmetrics + inverter) are now started by `make session` via start-daemons.sh

# ══════════════════════════════════════════════════════════════════════
# TERMINAL SUMMARY
# ══════════════════════════════════════════════════════════════════════
END_TIME=$(date +%s)
ELAPSED=$((END_TIME - START_TIME))

echo ""
echo "  +-----------------------------------------+"
echo "  | Session $SESSION_ID ready    (${ELAPSED}s)          |"
echo "  +-----------------------------------------+"
echo "  Build:    $([ "$ERRORS" -eq 0 ] && echo "clean$([ "$BUILD_CACHED" = true ] && echo ' (cached)')" || echo "$ERRORS errors — FIX FIRST")"
echo "  Sorry's:  $TOTAL open, $DONE done, $READY ready"
echo "  Weak:     $WEAK_AXIOMS bare-Prop structures (not sorrys, but vacuously satisfiable)"
echo "  Briefing: .session-briefing.md (${BRIEFING_KB}KB)"
echo "  Journal:  $SESSION_FILE"
echo ""
echo "  Start Claude Code, then:"
echo "  1. Ingest briefing (read .session-briefing.md)"
echo "  2. bash scripts/mark-briefing-ingested.sh"
echo "  3. ./scripts/emit.sh --stats  (auto-creates .emit-stats-done)"
echo "  4. Pick targets and go"
echo ""
