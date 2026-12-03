#!/bin/bash
# superend-session.sh — Comprehensive session close-out pipeline
#
# The "kitchen sink" counterpart to end-session.sh, just as
# make supersession is to make session.
#
# What this adds over make end:
#   - Phase 0: Build gate (lake build MUST pass before anything else)
#   - Phase A: Full 20-dimension integrity (not just Phase A's ~10)
#   - Phase B: Calibration (difficulty + deadends + dep graph fix)
#   - Phase F: Full regeneration (narratives + diagrams + search index)
#   - Phase G: Deploy + health check (deploy dashboard + curl verify)
#   - Phase I: Final checklist with pass/fail for every phase
#
# Pipeline (9 phases):
#
#   Phase 0: Build gate
#     lake build — hard gate, retries 2x on failure
#
#   Phase A: Full integrity (14 dimensions, parallel waves)
#     Wave 1 (9 parallel): sorry scan, reference scan, vacuous, contagion,
#       sig-drift, sorry-docs, csimp, imports, noncomputable, audit-scan
#     Wave 2 (4 parallel, build-dependent): axiom-audit, envcheck, proof-metrics, lint
#     + journal bridge
#
#   Phase B: Calibration + learning
#     - calibrate-difficulty from journal evidence
#     - attempt-log deadend analysis
#     - validate-deps --fix (auto-fix asymmetric blocks)
#
#   Phase C: Documentation + artifacts
#     - sorry regression guards
#     - CLAUDE.md + README.md update
#     - journal completeness validation
#     - sorry documentation coverage
#     - session SVG visualization
#
#   Phase D: Cleanup
#     - worktree removal + orphan branch cleanup
#
#   Phase E: Commit + push
#     - git add + commit + push origin
#     - push sr.ht mirror (non-blocking)
#
#   Phase F: Full regeneration
#     - AI narratives for phases
#     - dependency diagrams
#     - search index rebuild
#     - research reports from Hypothesis
#
#   Phase G: Deploy + verify
#     - push-dashboard.sh (data sync)
#     - deploy-dashboard.sh (Cloudflare Worker)
#     - curl health check (HTTP 200 + non-empty body)
#
#   Phase H: Emit
#     - session_end recap (auto-generated from journal)
#     - individual proved events
#     - usage stats (universe metrics ship with the Phase G push since s920)
#
#   Phase I: Final checklist
#     - Print pass/fail for every phase
#
# Usage: make superend MSG="session 102: what was done"
#        bash scripts/superend-session.sh "session 102: what was done"

set -uo pipefail
. "$(dirname "$0")/_session-lib.sh"
require_canonical_lifecycle "superend-session.sh" || exit 1
cd "$PROJECT_DIR"

MSG=${1:-"session update"}
START_TIME=$(date +%s)
MAX_RETRIES=2

# Temp dir for parallel output
TMPDIR_END=$(umask 077 && mktemp -d /tmp/physproof-superend-XXXXXX)

# Ensure cleanup + emergency session_end on any failure
cleanup_on_exit() {
    local exit_code=$?
    if [ $exit_code -ne 0 ]; then
        echo ""
        echo "!! Pipeline failed (exit $exit_code) — closeout remains incomplete"
        local SID
        # s920 R10 (same idiom fix as end-session.sh): under pipefail the old
        # `ls -t | head -1 | ... || echo "?"` parse took SIGPIPE on ls and
        # appended "?", giving a two-line session id. .session-number is the
        # session being closed.
        SID=$(grep -E '^[0-9]+$' .session-number 2>/dev/null | head -1 || true)
        SID=${SID:-?}
        bash scripts/emit.sh pipeline_step "session_${SID}_closeout" "superend incomplete (exit $exit_code): $MSG" 2>/dev/null || true
    fi
    rm -rf "$TMPDIR_END"
}
trap cleanup_on_exit EXIT

# Same authored-evidence gate as ordinary closeout, before build or mutation.
CURRENT_SID=$(grep -E '^[0-9]+$' .session-number 2>/dev/null | head -1 || true)
if [ -z "$CURRENT_SID" ]; then
    echo "ERROR: superend requires an assigned .session-number" >&2
    exit 1
fi
export PHYSPROOF_SESSION_ID="$CURRENT_SID"
if ! python3 scripts/session_helpers.py continuity-check --session "$CURRENT_SID" --phase close; then
    echo "ERROR: superend closeout needs authored journal/capsule evidence." >&2
    exit 1
fi
CORE_FAILURES=0


# ── Checklist tracking ──
declare -A CHECKLIST_STATUS
declare -A CHECKLIST_DETAIL
mark_phase() {
    local phase="$1" status="$2" detail="${3:-}"
    CHECKLIST_STATUS["$phase"]="$status"
    CHECKLIST_DETAIL["$phase"]="$detail"
}

# ── Retry helper ──
# Usage: retry_cmd <label> <max_retries> <command...>
# Returns: 0 on success, 1 on exhausted retries
retry_cmd() {
    local label="$1" max="$2"
    shift 2
    local attempt=1
    while [ $attempt -le $((max + 1)) ]; do
        if "$@" 2>&1; then
            return 0
        fi
        if [ $attempt -le "$max" ]; then
            echo "  [$label] Attempt $attempt failed, retrying ($((attempt))/$max)..."
        fi
        attempt=$((attempt + 1))
    done
    echo "  [$label] Failed after $max retries"
    return 1
}

# Capture before-counts for diff summary
BEFORE_DONE=$(python3 -c "
import json, sys
try:
    with open('.sorry-db') as f:
        print(json.load(f).get('stats',{}).get('done', 0))
except FileNotFoundError:
    print(0)
except json.JSONDecodeError as e:
    print(f'sorry-db JSON corrupt: {e}', file=sys.stderr)
    sys.exit(1)
" 2>/dev/null || echo 0)
BEFORE_DONE="${BEFORE_DONE//[!0-9]/}"; BEFORE_DONE="${BEFORE_DONE:-0}"
# shellcheck source=scripts/proof-delta.sh
. "$(dirname "${BASH_SOURCE[0]}")/proof-delta.sh"
# The delta baseline is the single-writer field, not `.sorry-db` stats.done
# (metric-ambiguous — see scripts/proof-delta.sh). Superend runs its sorry-scan
# in Phase A and its classifier in Phase B, so the early progress line can only
# show a like-for-like RAW delta; the honest one is computed after the classifier
# (search: PROOF DELTA RECOMPUTE) and is what every downstream consumer reads.
BEFORE_HEADLINE=$(proof_delta_headline)
BEFORE_DONE_RAW=$(python3 -c "
import json
try:
    with open('.sorry-db') as f:
        st = json.load(f).get('stats', {})
        # done_scanner_raw only exists when the classifier found a divergence;
        # when it is absent, stats.done IS the raw census (the scanner or a
        # recount wrote it last), so the fallback is correct rather than stale.
        print(st.get('done_scanner_raw') if st.get('done_source') else st.get('done', 0))
except Exception:
    print(0)
" 2>/dev/null || echo 0)
BEFORE_DONE_RAW="${BEFORE_DONE_RAW//[!0-9]/}"; BEFORE_DONE_RAW="${BEFORE_DONE_RAW:-0}"

BEFORE_VACUOUS=$(python3 -c "
import json, sys
try:
    with open('.sorry-db') as f:
        db = json.load(f)
    print(db.get('meta', {}).get('vacuous_count', -1))
except FileNotFoundError:
    print(-1)
except json.JSONDecodeError as e:
    print(f'sorry-db JSON corrupt: {e}', file=sys.stderr)
    sys.exit(1)
" 2>/dev/null || echo "-1")
BEFORE_VACUOUS="${BEFORE_VACUOUS//[!0-9-]/}"; BEFORE_VACUOUS="${BEFORE_VACUOUS:--1}"

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  SUPER END SESSION — comprehensive close-out pipeline      ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# ══════════════════════════════════════════════════════════════════════
# PHASE 0: Build gate
#
# lake build MUST pass before we do any scanning or committing.
# Retries 2x — if it still fails, abort (don't commit broken code).
# ══════════════════════════════════════════════════════════════════════
echo "-> Phase 0: Build gate..."

PHASE0_OK=false
for attempt in 1 2 3; do
    if LAKE_BUILD_LOG="$TMPDIR_END/build-output" bash scripts/lake-build.sh; then
        DECL_COUNT=$(grep -oP '\d+(?= declarations)' "$TMPDIR_END/build-output" | tail -1 || echo "?")
        echo "  Build clean ($DECL_COUNT declarations)"
        PHASE0_OK=true
        mark_phase "0_build" "PASS" "0 errors, $DECL_COUNT declarations"
        break
    else
        if [ "$attempt" -le "$MAX_RETRIES" ]; then
            echo "  Build failed (attempt $attempt/$((MAX_RETRIES+1))), reading errors..."
            # Show the key errors for diagnosis
            grep -E "^.*error.*:" "$TMPDIR_END/build-output" | head -5 | sed 's/^/    /'
            echo "  Retrying..."
        fi
    fi
done

if [ "$PHASE0_OK" = false ]; then
    echo "  !! BUILD FAILED after $((MAX_RETRIES+1)) attempts — aborting superend"
    echo "  Fix build errors and retry: make superend"
    mark_phase "0_build" "FAIL" "build failed after $((MAX_RETRIES+1)) attempts"
    # Still print checklist before exit
    # (fall through to Phase I)
    # Skip all remaining phases
    SKIP_REMAINING=true
else
    SKIP_REMAINING=false
fi

if [ "$SKIP_REMAINING" = false ]; then

# ══════════════════════════════════════════════════════════════════════
# PHASE A: Full integrity (21 dimensions)
#
# Unlike make end (~10 checks), we run ALL 21 integrity dimensions.
# Wave 1: fast checks in parallel
# Wave 2: build-dependent checks in parallel
# ══════════════════════════════════════════════════════════════════════
echo "-> Phase A: Full integrity (21 dimensions)..."

# ── Wave 1 (10 parallel) ──

# 1. Sorry scan
(
    # Scan stdout must not precede the stats line in the subshell's stdout
    # capture (first-line reader downstream) — s722 catch, see end-session.sh.
    bash scripts/sorry-scan.sh >"$TMPDIR_END/sorry-scan-errors" 2>&1 || exit 1
    python3 -c "
import json
with open('.sorry-db') as f:
    s = json.load(f).get('stats', {})
print(f\"{s.get('total',0)}|{s.get('done',0)}|{s.get('ready',0)}\")
" 2>/dev/null || exit 1
) > "$TMPDIR_END/sorry-stats" &
PID_SORRY=$!

# 2. Reference scan
(
    python3 scripts/scan-references.py 2>/dev/null && python3 -c "
import json, sys
try:
    with open('.references-db') as f:
        s = json.load(f).get('stats', {})
    print(f\"{s.get('files_with_references',0)} files, {s.get('total_entries',0)} entries\")
except (FileNotFoundError, json.JSONDecodeError) as e:
    print(f'references-db unavailable: {e}', file=sys.stderr)
    sys.exit(1)
" 2>/dev/null || exit 1
) > "$TMPDIR_END/ref-stats" &
PID_REFS=$!

# 3. Vacuous regression. Invalid JSON is unavailable evidence, not zero.
(
    python3 scripts/detect-vacuous.py --json 2>/dev/null | python3 -c "
import json, sys
print(json.load(sys.stdin)['total'])
"
) > "$TMPDIR_END/vacuous-count" &
PID_VACUOUS=$!

# 4. Signature drift
(
    python3 scripts/signature-registry.py --summary 2>/dev/null || { echo "(signature check failed)"; exit 1; }
) > "$TMPDIR_END/sig-drift" &
PID_SIG_DRIFT=$!

# 5. Axiom contagion
(
    python3 scripts/axiom-contagion.py --summary 2>/dev/null || { echo "(contagion check failed)"; exit 1; }
) > "$TMPDIR_END/contagion" &
PID_CONTAGION=$!

# 6. Sorry documentation coverage
(
    python3 scripts/sorry-doc-audit.py --summary 2>/dev/null || echo "(sorry doc audit failed)"
) > "$TMPDIR_END/sorry-docs" &
PID_SORRY_DOCS=$!

# 7. @[csimp] / compiler trust scan
(
    bash scripts/csimp-scan.sh 2>/dev/null || echo "(csimp scan failed)"
) > "$TMPDIR_END/csimp" &
PID_CSIMP=$!

# 8. Import hygiene
(
    bash scripts/check-imports.sh 2>/dev/null || echo "(import check failed)"
) > "$TMPDIR_END/imports" &
PID_IMPORTS=$!

# 9. Noncomputable audit
(
    python3 scripts/noncomputable-audit.py --summary 2>/dev/null || echo "(noncomputable audit failed)"
) > "$TMPDIR_END/noncomputable" &
PID_NONCOMP=$!

# 10. Audit scan (@audit tags)
(
    bash scripts/audit-scan.sh --stats 2>/dev/null || echo "(audit scan failed)"
) > "$TMPDIR_END/audit-scan" &
PID_AUDIT=$!

# 11. Journal bridge (not really integrity but runs fast)
(
    python3 scripts/bridge-journals.py 2>&1 || true
) > "$TMPDIR_END/bridge-output" &
PID_BRIDGE=$!

# Wait for Wave 1
wait $PID_SORRY || { CORE_FAILURES=$((CORE_FAILURES + 1)); echo "  ERROR: SORRY failed"; }
wait $PID_REFS || { CORE_FAILURES=$((CORE_FAILURES + 1)); echo "  ERROR: REFS failed"; }
wait $PID_VACUOUS || { CORE_FAILURES=$((CORE_FAILURES + 1)); echo "  ERROR: VACUOUS failed"; }
wait $PID_SIG_DRIFT || { CORE_FAILURES=$((CORE_FAILURES + 1)); echo "  ERROR: SIG_DRIFT failed"; }
wait $PID_CONTAGION || { CORE_FAILURES=$((CORE_FAILURES + 1)); echo "  ERROR: CONTAGION failed"; }
wait $PID_SORRY_DOCS || true
wait $PID_CSIMP      || true
wait $PID_IMPORTS    || true
wait $PID_NONCOMP    || true
wait $PID_AUDIT      || true
wait $PID_BRIDGE     || true

echo "  Wave 1 complete (11 checks)"

# ── Wave 2 (4 parallel, build-dependent — heavier) ──

# 12. Full axiom audit (Expr.hasSorry on all declarations)
(
    bash scripts/axiom-audit.sh --summary 2>/dev/null || { echo "(axiom audit failed)"; exit 1; }
) > "$TMPDIR_END/axiom-audit" &
PID_AXIOM_AUDIT=$!

# 13. Environment replay (lean4checker)
#
# Stays SYNCHRONOUS here, deliberately: close-out is where the deep gate is
# supposed to block. s803 only bounds it — ENVCHECK_TIMEOUT reports TIMEOUT
# rather than hanging forever, and the fingerprint cache makes a re-run free
# when the oleans have not changed since the last completed replay.
(
    ENVCHECK_TIMEOUT="${ENVCHECK_TIMEOUT:-1800}" bash scripts/envcheck.sh 2>/dev/null || { echo "(envcheck skipped)"; exit 1; }
) > "$TMPDIR_END/envcheck" &
PID_ENVCHECK=$!

# 14. Proof metrics
(
    bash scripts/proof-metrics.sh --summary 2>/dev/null || echo "(proof metrics failed)"
) > "$TMPDIR_END/proof-metrics" &
PID_METRICS=$!

# 15. #lint (all env_linters)
(
    bash scripts/run-lint.sh 2>/dev/null || echo "(lint failed)"
) > "$TMPDIR_END/lint" &
PID_LINT=$!

# Wait for Wave 2
wait $PID_AXIOM_AUDIT || { CORE_FAILURES=$((CORE_FAILURES + 1)); echo "  ERROR: AXIOM_AUDIT failed"; }
wait $PID_ENVCHECK || { CORE_FAILURES=$((CORE_FAILURES + 1)); echo "  ERROR: ENVCHECK failed"; }
wait $PID_METRICS     || true
wait $PID_LINT        || true

echo "  Wave 2 complete (4 checks)"
if [ "$CORE_FAILURES" -gt 0 ]; then
    echo "ERROR: $CORE_FAILURES core integrity/replay check(s) failed; no commit or publication." >&2
    exit 1
fi

# ── Read Phase A results ──
IFS='|' read -r TOTAL DONE READY <<< "$(tail -n 1 "$TMPDIR_END/sorry-stats" 2>/dev/null)" || { TOTAL=0; DONE=0; READY=0; }
TOTAL="${TOTAL//[!0-9]/}"; TOTAL="${TOTAL:-0}"
DONE="${DONE//[!0-9]/}"; DONE="${DONE:-0}"
READY="${READY//[!0-9]/}"; READY="${READY:-0}"
DONE_SCANNER_RAW="$DONE"
NEW_PROOFS=$((DONE_SCANNER_RAW - BEFORE_DONE_RAW))
PROOF_DELTA_STR=$(proof_delta_format "$NEW_PROOFS")

REF_STATS=$(cat "$TMPDIR_END/ref-stats" 2>/dev/null || echo "unknown")
AFTER_VACUOUS=$(cat "$TMPDIR_END/vacuous-count" 2>/dev/null || echo "0")
AFTER_VACUOUS="${AFTER_VACUOUS//[!0-9]/}"; AFTER_VACUOUS="${AFTER_VACUOUS:-0}"
SIG_DRIFT_OUT=$(cat "$TMPDIR_END/sig-drift" 2>/dev/null || echo "")
CONTAGION_OUT=$(cat "$TMPDIR_END/contagion" 2>/dev/null || echo "")
AXIOM_AUDIT_OUT=$(cat "$TMPDIR_END/axiom-audit" 2>/dev/null || echo "")
ENVCHECK_OUT=$(cat "$TMPDIR_END/envcheck" 2>/dev/null || echo "")
METRICS_OUT=$(cat "$TMPDIR_END/proof-metrics" 2>/dev/null || echo "")
LINT_OUT=$(cat "$TMPDIR_END/lint" 2>/dev/null || echo "")
CSIMP_OUT=$(cat "$TMPDIR_END/csimp" 2>/dev/null || echo "")
IMPORTS_OUT=$(cat "$TMPDIR_END/imports" 2>/dev/null || echo "")
NONCOMP_OUT=$(cat "$TMPDIR_END/noncomputable" 2>/dev/null || echo "")
AUDIT_SCAN_OUT=$(cat "$TMPDIR_END/audit-scan" 2>/dev/null || echo "")
SORRY_DOCS_OUT=$(cat "$TMPDIR_END/sorry-docs" 2>/dev/null || echo "")

echo "  Sorry: $TOTAL open, $DONE done raw ($PROOF_DELTA_STR raw this session), $READY ready"
echo "  References: $REF_STATS"

# ── Integrity gates ──
INTEGRITY_WARNINGS=0

# Vacuous regression
if [ "$BEFORE_VACUOUS" = "-1" ]; then
    echo "  Vacuous: $AFTER_VACUOUS (first baseline)"
elif [ "$AFTER_VACUOUS" -gt "$BEFORE_VACUOUS" ] 2>/dev/null; then
    echo "  !! VACUOUS REGRESSION: $BEFORE_VACUOUS -> $AFTER_VACUOUS"
    python3 scripts/detect-vacuous.py 2>/dev/null | grep -E "CRITICAL|HIGH|MEDIUM" | head -10 | sed 's/^/     /' || true
    INTEGRITY_WARNINGS=$((INTEGRITY_WARNINGS + 1))
elif [ "$AFTER_VACUOUS" -lt "$BEFORE_VACUOUS" ] 2>/dev/null; then
    echo "  Vacuous: $AFTER_VACUOUS (improved from $BEFORE_VACUOUS)"
else
    echo "  Vacuous: $AFTER_VACUOUS (unchanged)"
fi

# Signature drift — decide from the persisted findings, not the summary text
# (the summary prints "(0 critical, 0 high)" whenever ANY drift exists; the
# old text grep for "critical" fired on all-medium benign drift — s722).
SIG_CRIT_COUNT=0
if grep -q "drifted" <<< "$SIG_DRIFT_OUT"; then
    SIG_CRIT_COUNT=$(python3 -c "
import json
try:
    fs = json.load(open('.signature-drift.json')).get('findings', [])
    print(sum(1 for f in fs
              if f.get('severity') == 'critical'
              or f.get('pattern') in ('true_injection', 'trivial_injection')
              or f.get('type') in ('true_injection', 'trivial_injection')))
except Exception:
    print(-1)
" 2>/dev/null || echo "-1")
fi
if [ "$SIG_CRIT_COUNT" != "0" ]; then
    echo "  !! SIGNATURE DRIFT DETECTED ($SIG_CRIT_COUNT critical/injection finding(s); -1 = report unreadable):"
    echo "$SIG_DRIFT_OUT" | head -1 | sed 's/^/     /'
    grep -o '"description": "[^"]*"' .signature-drift.json 2>/dev/null | head -5 | sed 's/^/     /' || true
    INTEGRITY_WARNINGS=$((INTEGRITY_WARNINGS + 1))
elif echo "$SIG_DRIFT_OUT" | grep -q "drifted"; then
    echo "  Signatures: $(echo "$SIG_DRIFT_OUT" | head -1)  [no critical/injection findings]"
else
    echo "  Signatures: stable"
fi

# Contagion
if echo "$CONTAGION_OUT" | grep -qi "milestone.*POISONED\|new.*chain"; then
    echo "  !! NEW CONTAGION:"
    echo "$CONTAGION_OUT" | grep -i "POISONED\|new" | head -3 | sed 's/^/     /'
    INTEGRITY_WARNINGS=$((INTEGRITY_WARNINGS + 1))
else
    echo "  Contagion: $(echo "$CONTAGION_OUT" | head -1)"
fi

# False-done (axiom audit)
if echo "$AXIOM_AUDIT_OUT" | grep -qi "false.done\|FALSE_DONE"; then
    echo "  !! FALSE-DONE ENTRIES:"
    echo "$AXIOM_AUDIT_OUT" | grep -i "false" | head -5 | sed 's/^/     /'
    INTEGRITY_WARNINGS=$((INTEGRITY_WARNINGS + 1))
else
    echo "  Axiom audit: $(echo "$AXIOM_AUDIT_OUT" | head -1)"
fi

# Environment replay
echo "  Envcheck: $(echo "$ENVCHECK_OUT" | head -1)"

# Proof metrics
echo "  Proof metrics: $(echo "$METRICS_OUT" | head -1)"

# Lint
LINT_ERRORS=$(echo "$LINT_OUT" | grep -oP '\d+(?= error)' | head -1 || echo "0")
echo "  Lint: $(echo "$LINT_OUT" | head -1)"

# csimp
echo "  @[csimp]: $(echo "$CSIMP_OUT" | head -1)"

# Imports
echo "  Imports: $(echo "$IMPORTS_OUT" | head -1)"

# Noncomputable
if grep -qi "Layer 1 violation" <<< "$NONCOMP_OUT"; then
    echo "  !! NONCOMPUTABLE Layer 1 violation:"
    echo "$NONCOMP_OUT" | grep -i "violation" | head -3 | sed 's/^/     /'
    INTEGRITY_WARNINGS=$((INTEGRITY_WARNINGS + 1))
else
    echo "  Noncomputable: $(echo "$NONCOMP_OUT" | head -1)"
fi

# Audit scan
echo "  @audit tags: $(echo "$AUDIT_SCAN_OUT" | head -1)"

# Sorry docs
echo "  Sorry docs: $(echo "$SORRY_DOCS_OUT" | head -1)"

if [ "$INTEGRITY_WARNINGS" -gt 0 ]; then
    echo ""
    echo "  *** $INTEGRITY_WARNINGS INTEGRITY WARNING(S) ***"
    echo ""
fi

if [ "$SIG_CRIT_COUNT" != "0" ] || echo "$AXIOM_AUDIT_OUT" | grep -qi "false.done\|FALSE_DONE"; then
    echo "ERROR: truth-critical integrity finding; no commit or publication." >&2
    exit 1
fi

# Store vacuous baseline
python3 -c "
import json
try:
    with open('.sorry-db') as f:
        db = json.load(f)
    if 'meta' not in db:
        db['meta'] = {}
    db['meta']['vacuous_count'] = $AFTER_VACUOUS
    with open('.sorry-db', 'w') as f:
        json.dump(db, f, indent=2)
except FileNotFoundError: pass
except json.JSONDecodeError as e:
    import sys
    print(f'sorry-db corrupt during vacuous write: {e}', file=sys.stderr)
" 2>/dev/null || true

mark_phase "A_integrity" "PASS" "14 checks, $INTEGRITY_WARNINGS warnings"
[ "$INTEGRITY_WARNINGS" -gt 0 ] && mark_phase "A_integrity" "WARN" "14 checks, $INTEGRITY_WARNINGS warnings"

# ══════════════════════════════════════════════════════════════════════
# PHASE B: Calibration + learning
#
# Recalibrate difficulty from this session's evidence while it's fresh.
# Record failed strategies so future sessions don't repeat them.
# Fix any dependency graph inconsistencies.
# ══════════════════════════════════════════════════════════════════════
echo "-> Phase B: Calibration + learning..."

# Difficulty calibration from journals
CALIB_OUT=$(python3 scripts/calibrate-difficulty.py --apply 2>&1 || echo "(calibration failed)")
echo "  Difficulty: $(echo "$CALIB_OUT" | tail -1)"

# Deadend analysis
DEADEND_OUT=$(python3 scripts/attempt-log.py --deadends 2>&1 || echo "(deadend analysis failed)")
DEADEND_COUNT=$(echo "$DEADEND_OUT" | grep -oP '\d+(?= deadend)' | head -1 || echo "0")
echo "  Deadends: $(echo "$DEADEND_OUT" | tail -1)"

# Dependency graph validation + auto-fix
DEPS_OUT=$(python3 scripts/validate-deps.py --fix --summary 2>&1 || echo "(deps check failed)")
echo "  Deps: $(echo "$DEPS_OUT" | head -1)"

# ── Honesty audit (session 247+) ─────────────────────────────────────
# Structural fraud detectors + proof-kind classifier. All detectors run
# in parallel; classifier runs last (consumes the 3 detector reports).
echo "  Honesty audit (session 247):"
(
    python3 scripts/detect-axiom-discharge.py --json > /dev/null 2>&1 \
        && echo "    Axiom-discharge: updated .axiom-discharge-report.json" \
        || echo "    (axiom-discharge unavailable)"
) > "$TMPDIR_END/se-hon-axd" &
PID_SE_AXD=$!
(
    python3 scripts/detect-exfalso-vacuous.py --json > /dev/null 2>&1 \
        && echo "    Exfalso-vacuous: updated .exfalso-vacuous-report.json" \
        || echo "    (exfalso-vacuous unavailable)"
) > "$TMPDIR_END/se-hon-exf" &
PID_SE_EXF=$!
(
    python3 scripts/detect-unused-hypothesis.py --json > /dev/null 2>&1 \
        && echo "    Unused-hypothesis: updated .unused-hypothesis-report.json" \
        || echo "    (unused-hypothesis unavailable)"
) > "$TMPDIR_END/se-hon-uh" &
PID_SE_UH=$!
wait $PID_SE_AXD $PID_SE_EXF $PID_SE_UH 2>/dev/null || true
cat "$TMPDIR_END/se-hon-axd" "$TMPDIR_END/se-hon-exf" "$TMPDIR_END/se-hon-uh" 2>/dev/null || true
SE_PKIND_OUT=$(python3 scripts/classify-proof-kind.py --summary 2>/dev/null || echo "(proof-kind unavailable)")
echo "    Proof-kind: $SE_PKIND_OUT"
# ── PROOF DELTA RECOMPUTE (prop-2026-09-12-002) ──────────────────────────────
# The classifier has now rewritten `.proof-kind-summary.json`, so both operands
# can come from its single-writer headline_done field. Everything downstream —
# the commit-message generator, the recap emission, the phase marks and the final
# summary — reads NEW_PROOFS, PROOF_DELTA_STR and DONE from here.
AFTER_HEADLINE=$(proof_delta_headline)
SE_DELTA=$(proof_delta_compute "$BEFORE_HEADLINE" "$AFTER_HEADLINE")
if proof_delta_is_number "$SE_DELTA"; then
    NEW_PROOFS="$SE_DELTA"
    DONE="$AFTER_HEADLINE"
    PROOF_DELTA_STR=$(proof_delta_format "$NEW_PROOFS")
    echo "    Proof delta: $PROOF_DELTA_STR honest ($BEFORE_HEADLINE -> $AFTER_HEADLINE); scanner raw $DONE_SCANNER_RAW"
else
    NEW_PROOFS=0
    PROOF_DELTA_STR="unavailable"
    echo "    !! proof delta UNAVAILABLE — headline_done unreadable (baseline '[$BEFORE_HEADLINE]', after '[$AFTER_HEADLINE]'); run: make honesty"
fi
python3 scripts/pillar-progress.py > /dev/null 2>&1 && echo "    Pillars: refreshed .pillar-progress.json" || echo "    (pillar-progress unavailable)"
python3 scripts/extract-literature.py --quiet 2>/dev/null && echo "    Literature: refreshed .literature-index.json" || echo "    (literature index unavailable)"

# Emit honesty events to the live feed (counts + deltas + alarms)
bash scripts/emit-honesty-events.sh 2>/dev/null || true

# ── Structural audits (session 308-309) ──────────────────────────────
# Deeper-than-session-end checks: script-inventory classification,
# state-path migration surface, orphan-script detector, Lean module
# import graph. All write state files under .state/ or project root.
# Run in parallel; non-fatal.
echo "  Structural audits (session 308-309):"
(
    python3 scripts/audit-scripts.py --out .state/audits/current/script-inventory.md > /tmp/audit-scripts-superend.log 2>&1 || true
) > "$TMPDIR_END/se-struct-as" &
PID_SE_AS=$!
(
    python3 scripts/audit-state-paths.py --out .state/MIGRATION-SURFACE.md > /tmp/audit-state-paths-superend.log 2>&1 || true
) > "$TMPDIR_END/se-struct-asp" &
PID_SE_ASP=$!
(
    python3 scripts/check-orphans.py > /tmp/check-orphans-superend.log 2>&1 || true
) > "$TMPDIR_END/se-struct-orph" &
PID_SE_ORPH=$!
(
    python3 scripts/export-module-import-graph.py > /tmp/module-graph-superend.log 2>&1 || true
) > "$TMPDIR_END/se-struct-mg" &
PID_SE_MG=$!
wait $PID_SE_AS $PID_SE_ASP $PID_SE_ORPH $PID_SE_MG 2>/dev/null || true
ORPH_COUNT=$(grep -cE 'orphan|No callers' /tmp/check-orphans-superend.log 2>/dev/null || true); ORPH_COUNT=${ORPH_COUNT:-0}
echo "    Script inventory: $(tail -1 /tmp/audit-scripts-superend.log 2>/dev/null | head -c 80 || echo 'written')"
echo "    State-path surface: $(tail -1 /tmp/audit-state-paths-superend.log 2>/dev/null | head -c 80 || echo 'written')"
echo "    Orphans: $([ "$ORPH_COUNT" -eq 0 ] && echo 'none' || echo "$ORPH_COUNT finding(s)")"
echo "    Module graph: $(tail -1 /tmp/module-graph-superend.log 2>/dev/null | head -c 80 || echo 'written')"

mark_phase "B_calibration" "PASS" "calibrated, $DEADEND_COUNT deadends flagged, honesty audit refreshed, structural audits snapshot"

# ══════════════════════════════════════════════════════════════════════
# PHASE C: Documentation + artifacts
# ══════════════════════════════════════════════════════════════════════
echo "-> Phase C: Documentation + artifacts..."

# Sorry regression guards
(
    python3 scripts/generate-guards.py 2>&1
) > "$TMPDIR_END/guard-output" &
PID_GUARDS=$!

# CLAUDE.md + README.md update + AUTO-STATE refill + freshness check (s646)
(
    BUILD_STATUS=clean bash scripts/update-claude-context.sh 2>&1
    python3 scripts/update-doc-state.py 2>&1 || true
    python3 scripts/update-doc-state.py dashboard/src/html/glossary.js 2>&1 || true
    python3 scripts/check-doc-freshness.py 2>&1 | grep -v ": fresh$" || true
) > "$TMPDIR_END/claude-update" &
PID_CLAUDE=$!

# Journal completeness validation
(
    LATEST=$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1 || echo "")
    if [ -z "$LATEST" ]; then
        echo "NO_JOURNAL"
    else
        python3 -c "
import re, sys

REQUIRED = [
    'Goal',
    'What we proved',
    'Sorry status changes',
    'What should happen next',
    'What worked',
    'Proof patterns discovered',
    'Difficulty calibration',
    'Files modified',
    'How this connects to the mass gap',
]

with open('$LATEST') as f:
    content = f.read()

found = []
missing = []
for section in REQUIRED:
    pattern = r'^## ' + re.escape(section)
    if re.search(pattern, content, re.MULTILINE):
        found.append(section)
    else:
        variants = {
            'What we proved': ['What I proved', 'Progress'],
            'What should happen next': ['Next session should', 'Next session'],
            'What worked': [\"What worked / what didn't\", \"What didn't work\"],
            'How this connects to the mass gap': ['Mass gap', 'It from Bit'],
            'Sorry status changes': ['Sorry status'],
        }
        matched = False
        for v in variants.get(section, []):
            if re.search(r'^## ' + re.escape(v), content, re.MULTILINE):
                found.append(section)
                matched = True
                break
        if not matched:
            missing.append(section)

print(f'{len(found)}/{len(REQUIRED)} sections present')
if missing:
    print('MISSING: ' + ', '.join(missing))
else:
    print('COMPLETE')
" 2>/dev/null || echo "(journal check failed)"
    fi
) > "$TMPDIR_END/journal-check" &
PID_JOURNAL=$!

wait $PID_GUARDS  || true
wait $PID_CLAUDE  || true
wait $PID_JOURNAL || true

# Session SVG
## SVG generation disabled — existing SVGs kept as archive
# LATEST_J=$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1 || echo "")
# if [ -n "$LATEST_J" ]; then
#     python3 scripts/generate-session-svg.py "$LATEST_J" 2>/dev/null | sed 's/^/  /' || true
# fi

# Report Phase C
GUARD_OUTPUT=$(cat "$TMPDIR_END/guard-output" 2>/dev/null || echo "")
GUARD_COUNT=$(echo "$GUARD_OUTPUT" | grep -oP 'Inserted \K\d+' || echo "0")
[ "$GUARD_COUNT" -gt 0 ] 2>/dev/null && echo "  Guards: inserted $GUARD_COUNT new assert_no_sorry" || echo "  Guards: up to date"

CLAUDE_OUTPUT=$(cat "$TMPDIR_END/claude-update" 2>/dev/null || echo "")
echo "$CLAUDE_OUTPUT" | grep -q "updated" && echo "  CLAUDE.md + README.md: updated" || echo "  CLAUDE.md: $(echo "$CLAUDE_OUTPUT" | head -1)"

JOURNAL_CHECK=$(cat "$TMPDIR_END/journal-check" 2>/dev/null || echo "")
if grep -q "COMPLETE" <<< "$JOURNAL_CHECK"; then
    echo "  Journal: $(echo "$JOURNAL_CHECK" | head -1) — complete"
elif echo "$JOURNAL_CHECK" | grep -q "MISSING"; then
    echo "  Journal: $(echo "$JOURNAL_CHECK" | head -1)"
    echo "    $(echo "$JOURNAL_CHECK" | grep MISSING | head -1)"
elif echo "$JOURNAL_CHECK" | grep -q "NO_JOURNAL"; then
    echo "  Journal: not found for this session"
else
    echo "  Journal: $(echo "$JOURNAL_CHECK" | head -1)"
fi

mark_phase "C_docs" "PASS" "guards=$GUARD_COUNT, journal=$(echo "$JOURNAL_CHECK" | head -1)"

# ══════════════════════════════════════════════════════════════════════
# PHASE D: Cleanup
# ══════════════════════════════════════════════════════════════════════
echo "-> Phase D: Cleanup..."

# BEGIN coordination-preserve-worktrees
# Concurrent seats own their worktrees and branches. Lifecycle cannot infer
# permission to delete from age, cleanliness, process presence or a lease.
# Owners hand off and archive explicitly; the guarded SessionStart hook only
# handles disposable, unclaimed isolation trees.
WORKTREE_COUNT=0
WORKTREE_SKIPPED=0
BRANCH_COUNT=0
echo "  Worktrees and branches retained for explicit owner-reviewed cleanup"
# END coordination-preserve-worktrees

# Auto-generate journal stub if needed
LATEST_JOURNAL=$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1 || echo "")
if [ -n "$LATEST_JOURNAL" ]; then
    LATEST_SID_RAW=$(echo "$LATEST_JOURNAL" | grep -oE '[0-9]+' | tail -1 || echo "0")
    LATEST_SID=$((10#$LATEST_SID_RAW))
    EXPECTED_SID=$((LATEST_SID + 1))
    EXPECTED_PADDED=$(printf "%03d" "$EXPECTED_SID")
    EXPECTED_JOURNAL="JOURNAL/session-${EXPECTED_PADDED}.md"

    JOURNAL_AGE=$(( $(date +%s) - $(proof_delta_mtime "$LATEST_JOURNAL") ))
    if [ "$JOURNAL_AGE" -gt 7200 ] && [ ! -f "$EXPECTED_JOURNAL" ]; then
        echo "  Auto-generating journal stub for session ${EXPECTED_SID}..."
        bash scripts/generate-journal-stub.sh "$EXPECTED_SID" 2>&1 | sed 's/^/    /'
        LATEST_JOURNAL=$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1 || echo "")
    fi
fi

mark_phase "D_cleanup" "PASS" "$WORKTREE_COUNT worktrees, $BRANCH_COUNT branches"

# ══════════════════════════════════════════════════════════════════════
# PHASE E: Commit + push
# ══════════════════════════════════════════════════════════════════════
echo "-> Phase E: Committing + pushing..."

git add PhysProof/ CLAUDE.md GEMINI*.md .sorry-db .audit-db .contagion-db \
    .signature-registry .proof-metrics-db JOURNAL/ JOURNAL/session-*.md scripts/ \
    dashboard/ dashboard-v2/ \
    Makefile lakefile.toml lean-toolchain PhysProof.lean README.md .gitignore \
    docs/ .devlog/ Linter.lean 2>/dev/null || true

# Safety net: stage any tracked modified files
git diff --name-only | xargs -r git add 2>/dev/null || true

COMMIT_OK=false
COMMIT_OUTPUT=$(git commit -m "$MSG" 2>&1) && {
    echo "  Committed"
    COMMIT_OK=true
} || {
    if grep -q "nothing to commit" <<< "$COMMIT_OUTPUT"; then
        echo "  (nothing to commit)"
        COMMIT_OK=true  # not an error
    else
        echo "  Commit failed:"
        echo "$COMMIT_OUTPUT" | sed 's/^/    /'
    fi
}

if [ "$COMMIT_OK" != true ]; then
    echo "ERROR: closeout commit failed; no push or publication." >&2
    exit 1
fi

PUSH_ORIGIN_OK=false
# Pushing main needs an explicit integrator role (SEC-7, audit 2026-11): the
# role is no longer defaulted here, so an unset role counts as worker. The
# commit above stays local; push it once the role is set, or push a branch.
if ! is_integrator; then
    echo "  Not pushed: pushing main needs PHYSPROOF_COORDINATION_ROLE=integrator." >&2
    echo "  The close-out commit is local. Export the role if you are the designated" >&2
    echo "  integrator and run: git push origin main (docs/COORDINATION.md)." >&2
    exit 1
fi
if retry_cmd "push-origin" "$MAX_RETRIES" git push origin main; then
    echo "  Forgejo: pushed ($(git rev-parse --short HEAD))"
    PUSH_ORIGIN_OK=true
else
    echo "  Forgejo: push failed after retries; no publication"
    exit 1
fi

# sr.ht mirror — non-blocking, no retry
PUSH_SRHT_OK=false
if bash scripts/sync-sourcehut.sh 2>&1 | tee "$TMPDIR_END/sourcehut-sync" | grep -qi "synced\|up to date"; then
    echo "  SourceHut: synced"
    PUSH_SRHT_OK=true
else
    # sync-sourcehut.sh ends every failure with `SRHT_FAIL: <cause>`; read
    # that line, so a trailing line can never displace it (tail -1 is only
    # the fallback for untagged output, e.g. a crash).
    SRHT_ERR=$(grep -m1 '^SRHT_FAIL:' "$TMPDIR_END/sourcehut-sync" 2>/dev/null || tail -1 "$TMPDIR_END/sourcehut-sync" 2>/dev/null || echo "unknown error")
    echo "  SourceHut: failed ($SRHT_ERR) — non-blocking, continuing"
fi

if [ "$COMMIT_OK" = true ] && [ "$PUSH_ORIGIN_OK" = true ]; then
    mark_phase "E_commit" "PASS" "committed + pushed ($(git rev-parse --short HEAD))"
elif [ "$COMMIT_OK" = true ]; then
    mark_phase "E_commit" "WARN" "committed but push failed"
else
    mark_phase "E_commit" "FAIL" "commit failed"
fi

if [ "$PUSH_SRHT_OK" = true ]; then
    mark_phase "E_srht" "PASS" "synced"
else
    # The measured cause, not an assumed one (prop-2026-08-12-004): WARN
    # keeps the mirror non-blocking (exit gates on FAIL_COUNT only), and the
    # "SRHT_FAIL: " prefix is stripped so the cause key fits the ledger row.
    mark_phase "E_srht" "WARN" "${SRHT_ERR#SRHT_FAIL: }"
fi

# ══════════════════════════════════════════════════════════════════════
# PHASE F: Full regeneration
#
# This is what separates superend from end — full content regeneration.
# AI narratives, diagrams, search index.
# ══════════════════════════════════════════════════════════════════════
echo "-> Phase F: Full regeneration..."

# AI narratives (takes a few minutes)
echo "  Generating AI narratives..."
(
    python3 scripts/generate-narratives.py 2>&1 || echo "(narratives failed)"
) > "$TMPDIR_END/narratives" &
PID_NARRATIVES=$!

# Diagrams
(
    bash scripts/push-diagrams.sh 2>&1 || echo "(diagrams failed)"
) > "$TMPDIR_END/diagrams" &
PID_DIAGRAMS=$!

# Search index
(
    python3 scripts/build-search-index.py 2>&1 || echo "(search index failed)"
) > "$TMPDIR_END/search-index" &
PID_SEARCH=$!

# Research reports from Hypothesis annotations
(
    python3 scripts/generate-research-report.py 2>&1 || echo "(research reports skipped)"
) > "$TMPDIR_END/research" &
PID_RESEARCH=$!

wait $PID_NARRATIVES || true
wait $PID_DIAGRAMS   || true
wait $PID_SEARCH     || true
wait $PID_RESEARCH   || true

NARR_OUT=$(cat "$TMPDIR_END/narratives" 2>/dev/null || echo "")
echo "  Narratives: $(echo "$NARR_OUT" | tail -1)"

DIAG_OUT=$(cat "$TMPDIR_END/diagrams" 2>/dev/null || echo "")
echo "  Diagrams: $(echo "$DIAG_OUT" | tail -1)"

SEARCH_OUT=$(cat "$TMPDIR_END/search-index" 2>/dev/null || echo "")
echo "  Search index: $(echo "$SEARCH_OUT" | tail -1)"

RESEARCH_OUT=$(cat "$TMPDIR_END/research" 2>/dev/null || echo "")
echo "  Research: $(echo "$RESEARCH_OUT" | tail -1)"

mark_phase "F_regen" "PASS" "narratives + diagrams + search + research"

# ══════════════════════════════════════════════════════════════════════
# PHASE G: Deploy + verify
#
# Sync data to KV, deploy the Worker, then health-check the site.
# ══════════════════════════════════════════════════════════════════════
echo "-> Phase G: Deploy + verify..."

# Data sync to KV
#
# s920 L6 note. This push is redundant with the one deploy-dashboard.sh makes
# below (its push-dashboard.sh step), but it is kept on purpose: it is the
# only data push when the deploy fails before that step. Since s920 it is
# cheap to keep: .dashboard-publish.lock (P1) serialises the two pushes and the
# slow producers skip unchanged inputs (design §1.3). The build status is no
# longer asserted here (BUILD_STATUS=clean is not honoured since P3; the push
# derives it from disk with scripts/_build_status.py), and pipefail makes the
# loop see push-dashboard.sh's own exit status instead of tee's, so a refused
# or "pushed but not live" push (P2/P7) counts as a failure. A failed push is
# retried (MAX_RETRIES) only when it published nothing: when this push wrote
# its nonce (DASHBOARD_RECORD_NONCE_OUT, after HTTP 200 and its record), the
# failure is the post-publish check, and re-sending the same data cannot fix
# it. A P2 refusal is refused by the pre-check before the refresh, so its
# retries cost a history read each.
# Known close-out gap, outside the header (design L6): superend never runs the
# honesty fraud-corpus gate that make end runs (end-session.sh, the
# test-honesty-detectors.py --quiet step and its red-verdict block), although
# docs/SESSION-PROTOCOL.md says superend does "everything make end does". The
# header's honesty pill is still regenerated on this path, by
# refresh-dashboard-metrics.sh (design §1.4 step 17). Either port that gate
# into Phase B here or correct the protocol doc; that choice is the owner's.
DASH_SYNC_OK=false
DASH_NONCE_FILE="$TMPDIR_END/dashboard-sync.nonce"
DASH_CAUSES_FILE="$TMPDIR_END/dashboard-sync.causes"
DASH_ATTEMPT=1
while :; do
    rm -f "$DASH_NONCE_FILE" "$DASH_CAUSES_FILE"
    DASH_RC=0
    DASHBOARD_RECORD_NONCE_OUT="$DASH_NONCE_FILE" DASHBOARD_FAILURE_CAUSES_OUT="$DASH_CAUSES_FILE" \
        bash -c 'set -o pipefail; SKIP_BUILD=1 SKIP_BRIDGE=1 bash scripts/push-dashboard.sh 2>&1 | tee "$1"' _ "$TMPDIR_END/dashboard-sync" \
        || DASH_RC=$?
    if [ "$DASH_RC" -eq 0 ]; then
        echo "  Dashboard data: synced"
        DASH_SYNC_OK=true
        break
    fi
    if [ -s "$DASH_NONCE_FILE" ]; then
        # The main payload landed. push-dashboard.sh names each failure after
        # it (DASHBOARD_FAILURE_CAUSES_OUT), so the line names what failed: a
        # freshness failure whenever there was one, even beside a journal
        # failure; a journal chunk alone is re-sent by the next push.
        DASH_FRESH=false
        DASH_JOURNAL=false
        if grep -qx 'freshness' "$DASH_CAUSES_FILE" 2>/dev/null; then DASH_FRESH=true; fi
        if grep -qxE 'journal-upload|journal-not-served' "$DASH_CAUSES_FILE" 2>/dev/null; then DASH_JOURNAL=true; fi
        if [ "$DASH_FRESH" = true ]; then
            DASH_ALSO=""
            [ "$DASH_JOURNAL" = false ] || DASH_ALSO="; the session journal upload failed too (the next push re-sends it)"
            echo "  Dashboard data: ❌ published (HTTP 200, recorded) but NOT verified live (push-dashboard.sh exit $DASH_RC); not retried, see .dashboard-freshness.json$DASH_ALSO"
        elif [ "$DASH_JOURNAL" = true ]; then
            echo "  Dashboard data: ❌ main payload published (HTTP 200, recorded) but the session journal upload failed (push-dashboard.sh exit $DASH_RC); the next push re-sends it, see the journal lines above"
        else
            echo "  Dashboard data: ❌ published (HTTP 200, recorded) but push-dashboard.sh exited $DASH_RC afterwards without naming a cause; not retried, see its lines above"
        fi
        DASH_SYNC_OK=true
        break
    fi
    if [ "$DASH_ATTEMPT" -gt "$MAX_RETRIES" ]; then
        echo "  [dashboard-sync] Failed after $MAX_RETRIES retries"
        echo "  Dashboard data: sync failed (push-dashboard.sh exit $DASH_RC)"
        break
    fi
    echo "  [dashboard-sync] Attempt $DASH_ATTEMPT failed (exit $DASH_RC), retrying ($DASH_ATTEMPT/$MAX_RETRIES)..."
    DASH_ATTEMPT=$((DASH_ATTEMPT + 1))
done

# Deploy Cloudflare Worker
DEPLOY_OK=false
if retry_cmd "deploy" "$MAX_RETRIES" bash scripts/deploy-dashboard.sh; then
    echo "  Worker deployed"
    DEPLOY_OK=true
else
    echo "  Worker deploy failed"
fi

# Health check
HEALTH_OK=false
if [ "$DEPLOY_OK" = true ]; then
    BODY_SIZE=$(curl -sf --max-time 10 https://physproof.thisness.us/ 2>/dev/null | wc -c)
    if [ "$BODY_SIZE" -gt 100 ] 2>/dev/null; then
        echo "  Health check: HTTP 200, ${BODY_SIZE} bytes"
        HEALTH_OK=true
    else
        echo "  Health check: FAILED (body=${BODY_SIZE:-0} bytes)"
        # Retry deploy + health check
        for retry in 1 2; do
            echo "  Retrying deploy + health check ($retry/$MAX_RETRIES)..."
            bash scripts/deploy-dashboard.sh 2>/dev/null || continue
            BODY_SIZE=$(curl -sf --max-time 10 https://physproof.thisness.us/ 2>/dev/null | wc -c)
            if [ "$BODY_SIZE" -gt 100 ] 2>/dev/null; then
                echo "  Health check: HTTP 200, ${BODY_SIZE} bytes (retry $retry)"
                HEALTH_OK=true
                break
            fi
        done
    fi
fi

if [ "$DASH_SYNC_OK" = true ] && [ "$DEPLOY_OK" = true ] && [ "$HEALTH_OK" = true ]; then
    mark_phase "G_deploy" "PASS" "synced + deployed + healthy (${BODY_SIZE}B)"
elif [ "$DASH_SYNC_OK" = true ] && [ "$DEPLOY_OK" = true ]; then
    mark_phase "G_deploy" "WARN" "deployed but health check failed"
else
    mark_phase "G_deploy" "FAIL" "deploy pipeline failed"
fi

# ══════════════════════════════════════════════════════════════════════
# PHASE H: Emit
# ══════════════════════════════════════════════════════════════════════
echo "-> Phase H: Emitting..."

SID=$(echo "$LATEST_JOURNAL" | grep -oE '[0-9]+' | tail -1 || echo "?")
if [ "$SID" = "?" ]; then
    echo "WARNING: could not extract session ID from journal path '$LATEST_JOURNAL'" >&2
fi

# Build session recap
SESSION_RECAP=$(python3 -c "
import re, glob, sys
sys.path.insert(0, 'scripts')
from journal_utils import journal_sort_key

new_proofs = $NEW_PROOFS
total_done = $DONE
total_open = $TOTAL

proved_names = []
journals = sorted(glob.glob('JOURNAL/session-*.md'), key=journal_sort_key, reverse=True)
if journals:
    with open(journals[0]) as f:
        content = f.read()
    m = re.search(r'## Sorry status changes?\s*\n(.*?)(?=\n## |\Z)', content, re.DOTALL)
    if m:
        for line in m.group(1).split('\n'):
            if '**done**' in line or '→ done' in line:
                nm = re.search(r'\x60([a-zA-Z_][a-zA-Z0-9_.]*)\x60', line)
                if nm:
                    proved_names.append(nm.group(1))

goal = ''
if journals:
    gm = re.search(r'^## Goal\s*\n(.+)', content, re.MULTILINE)
    if gm:
        goal = gm.group(1).strip()[:100]

parts = []
if new_proofs > 0:
    parts.append(f'{new_proofs} proved')
    if proved_names:
        named = proved_names[:5]
        parts.append(': ' + ', '.join(named))
        if len(proved_names) > 5:
            parts.append(f' (+{len(proved_names) - 5} more)')
elif goal:
    parts.append(goal)
else:
    parts.append('session complete')

parts.append(f'. {total_open} open, {total_done} done')
print(''.join(parts)[:500])
" 2>/dev/null || echo "$MSG")

# Parallel emit
bash scripts/emit.sh session_end "$SID" "$SESSION_RECAP" 2>/dev/null &
PID_EMIT_END=$!

# Universe metrics ship with the Phase G push (refresh-dashboard-metrics.sh
# computes them with --local). The standalone POST that ran here was a second,
# unordered writer of KV universe-metrics that also wrote when the push had
# aborted (s920 L1), so it is gone.

bash scripts/emit.sh --stats &
PID_EMIT_STATS=$!

# Emit individual proved events
if [ "$NEW_PROOFS" -gt 0 ]; then
    python3 -c "
import json, re, glob, subprocess, os, sys
sys.path.insert(0, 'scripts')
from journal_utils import journal_sort_key

journals = sorted(glob.glob('JOURNAL/session-*.md'), key=journal_sort_key, reverse=True)
if not journals:
    exit()
with open(journals[0]) as f:
    content = f.read()

m = re.search(r'## Sorry status changes?\s*\n(.*?)(?=\n## |\Z)', content, re.DOTALL)
if not m:
    exit()

for line in m.group(1).split('\n'):
    if '**done**' in line or '→ done' in line:
        nm = re.search(r'\`([^\`]+)\`', line)
        if nm:
            name = nm.group(1)
            approach = ''
            am = re.search(r'(?:\*\*done\*\*|→ done)[^—]*—\s*(.*)', line)
            if am:
                approach = am.group(1).strip()[:200]
            msg = f'{name} proved'
            if approach:
                msg += f': {approach}'
            subprocess.run(['scripts/emit.sh', 'proved', name, msg],
                          timeout=5, capture_output=True)
" 2>/dev/null || true &
    PID_EMIT_PROOFS=$!
fi

wait $PID_EMIT_END   || true
wait $PID_EMIT_STATS || true
[ -n "${PID_EMIT_PROOFS:-}" ] && wait $PID_EMIT_PROOFS 2>/dev/null || true

echo "  Live feed: $SESSION_RECAP"

if sysmetrics_stop; then
    mark_phase "H_emit" "PASS" "recap ${PROOF_DELTA_STR} proved events; daemon cleanup verified"
else
    echo "ERROR: daemon shutdown incomplete after recap/publication; earlier phases are not rolled back." >&2
    mark_phase "H_emit" "FAIL" "daemon shutdown incomplete; PID records retained"
fi

fi  # end of SKIP_REMAINING guard

# ══════════════════════════════════════════════════════════════════════
# PHASE I: Final checklist
# ══════════════════════════════════════════════════════════════════════
END_TIME=$(date +%s)
ELAPSED=$((END_TIME - START_TIME))

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  Session ${SID:-?} Super End Checklist (${ELAPSED}s)                   ║"
echo "╠══════════════════════════════════════════════════════════════╣"

# Print checklist
PHASES_ORDER=(
    "0_build:Build gate"
    "A_integrity:Full integrity (14 dim)"
    "B_calibration:Calibration + learning"
    "C_docs:Documentation + artifacts"
    "D_cleanup:Worktree cleanup"
    "E_commit:Commit + push origin"
    "E_srht:Push sr.ht mirror"
    "F_regen:Full regeneration"
    "G_deploy:Deploy + verify"
    "H_emit:Emit session recap"
)

PASS_COUNT=0
FAIL_COUNT=0
WARN_COUNT=0
SKIP_COUNT=0

for entry in "${PHASES_ORDER[@]}"; do
    key="${entry%%:*}"
    label="${entry#*:}"
    status="${CHECKLIST_STATUS[$key]:-SKIP}"
    detail="${CHECKLIST_DETAIL[$key]:-}"

    case "$status" in
        PASS)
            icon="[PASS]"
            PASS_COUNT=$((PASS_COUNT + 1))
            ;;
        WARN)
            icon="[WARN]"
            WARN_COUNT=$((WARN_COUNT + 1))
            ;;
        FAIL)
            icon="[FAIL]"
            FAIL_COUNT=$((FAIL_COUNT + 1))
            ;;
        SKIP)
            icon="[SKIP]"
            SKIP_COUNT=$((SKIP_COUNT + 1))
            ;;
    esac

    printf "║  %-6s %-24s %s\n" "$icon" "$label" "$detail" | head -c 62
    echo " ║"
done

echo "╠══════════════════════════════════════════════════════════════╣"
if [ "$SKIP_REMAINING" = false ]; then
    SUMMARY="Proofs: ${PROOF_DELTA_STR} | Open: ${TOTAL} | Done: ${DONE} | Build: clean"
else
    SUMMARY="Build FAILED — remaining phases skipped"
fi
printf "║  %-60s║\n" "$SUMMARY"
printf "║  %-60s║\n" "Phases: $PASS_COUNT pass, $WARN_COUNT warn, $FAIL_COUNT fail, $SKIP_COUNT skip"
echo "╚══════════════════════════════════════════════════════════════╝"

# Fail-closed exit (audit 2026-06-10): a failed Phase 0 build gate (all
# phases skipped) or any FAIL phase previously fell through to the final
# echo and reported exit 0 to `make superend` / automation. Mirror
# end-session.sh's PHASE_FAILURES exit so failure is visible to callers.
if [ "$SKIP_REMAINING" = true ] || [ "$FAIL_COUNT" -gt 0 ]; then
    exit 1
fi
