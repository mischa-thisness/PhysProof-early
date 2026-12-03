#!/bin/bash
# end-session.sh — Complete session end pipeline
#
# Goals (in priority order):
#   1. INTEGRITY: Catch regressions before they leave the session
#   2. DOCUMENTATION: Keep journals, README, CLAUDE.md current and complete
#   3. ENGAGING FEED: Emit a rich session recap to the live dashboard
#   4. ACCURACY: Verify sorry-db matches reality, no false-done entries
#
# Pipeline:
#
#   Phase A: Scan + integrity
#     1. Sorry scan → .sorry-db
#     2. Reference scan → .references-db (ephemeral, regenerated from Lean source)
#     3. Vacuous regression check
#     4. Signature drift snapshot (catch type weakening)
#     5. Axiom contagion check (catch new poisoned chains)
#     6. Bridge .claude/sessions/ → JOURNAL/
#
#   Phase B: Documentation + artifacts
#     7. Auto-generate sorry regression guards
#     8. Update CLAUDE.md dynamic section
#     9. Validate journal completeness (required sections + placeholder detection)
#    10. Sorry documentation coverage report
#
#   Phase C: Cleanup
#    11. Worktrees and branches retained (owner-reviewed cleanup)
#
#   Phase D: Commit + push
#    12. Git commit + push to Forgejo
#
#   Phase E: Sync + emit
#    13. Dashboard sync
#    14. SourceHut sync
#    15. Emit rich session recap (achievements, proofs, narrative)
#    16. Emit usage limits
#
# Core integrity steps (1-5) track failures via PHASE_FAILURES counter.
# If any core step fails, the script exits 1 after completing all phases.
# Editorial evidence/content gates run before Phase A; quantity never gates.
# Other later steps (6-10) report diagnostics.
#
# Usage: make end MSG="session 010: prove spectrum_real"
#        bash scripts/end-session.sh "session 010: prove spectrum_real"

set -euo pipefail
. "$(dirname "$0")/_session-lib.sh"
require_canonical_lifecycle "end-session.sh" || exit 1
cd "$PROJECT_DIR"

# Parse flags
WARM_END=false
if [ "${1:-}" = "--warm" ]; then
    WARM_END=true
    shift
fi

MSG=${1:-"session update"}
START_TIME=$(date +%s)
PHASE_FAILURES=0
PARALLEL_FAILURES=0
# Default SID so the summary block doesn't trip `set -u` when Phase E
# is skipped (vacuous-guard or phantom-guard). Real value is set in
# Phase E around line 1165; this stays "?" only when Phase E never ran.
SID="?"

# A failed closeout is a lifecycle diagnostic, not a completed session.
TMPDIR_END=""
cleanup_on_exit() {
    local exit_code=$?
    if [ $exit_code -ne 0 ]; then
        echo ""
        echo "!! Pipeline failed (exit $exit_code) — closeout remains incomplete"
        local SID
        SID="${CURRENT_SID:-${PHYSPROOF_SESSION_ID:-unknown}}"
        bash scripts/emit.sh pipeline_step "session_${SID}_closeout" "closeout incomplete (exit $exit_code): $MSG" 2>/dev/null || true
    fi
    if [ -n "${TMPDIR_END:-}" ]; then
        rm -rf -- "$TMPDIR_END" || true
    fi
}
trap cleanup_on_exit EXIT

# Temp dir for parallel output
TMPDIR_END=$(umask 077 && mktemp -d /tmp/physproof-end-XXXXXX)

echo "+==========================================+"
echo "|   Session End — Full Pipeline            |"
echo "+==========================================+"

# Journal existence check: warn if no journal for current session.
# 2026-06-18 fix: use the authoritative .session-number, falling back to the
# MAX session number on disk — NOT `wc -l` (a COUNT). The count-vs-max bug is
# the 469/470 lost-journal failure: any gap in the sequence makes count < max,
# so EXPECTED_JOURNAL pointed at a low, already-existing journal and this check
# silently passed (false-negative) while the CURRENT session's journal was
# missing. Mirrors the idiom already used in session-loop.sh / start-session.sh.
if [ -f .session-number ]; then
    CURRENT_SID=$(cat .session-number 2>/dev/null | grep -E '^[0-9]+$' | head -1)
fi
if [ -z "${CURRENT_SID:-}" ]; then
    CURRENT_SID=$(ls -1 JOURNAL/session-*.md 2>/dev/null \
        | sed 's|JOURNAL/session-0*||; s|\.md$||' \
        | grep -E '^[0-9]+$' | sort -n | tail -1 || echo 0)
    CURRENT_SID=${CURRENT_SID:-0}
fi
# BEGIN assigned-session journal
EXPECTED_JOURNAL="JOURNAL/session-$(printf '%03d' "$CURRENT_SID").md"
# END assigned-session journal
export PHYSPROOF_SESSION_ID="$CURRENT_SID"
# BEGIN continuity-closeout gate
# Author/evidence gate BEFORE cleanup, commit, sync or session completion. The
# backend preserves the legacy exemption and requires authored capsules at 916+.
# No quantity score or generated summary can satisfy this check.
if ! python3 scripts/session_helpers.py continuity-check --session "$CURRENT_SID" --phase close; then
    bash scripts/emit.sh pipeline_step "session_${CURRENT_SID}_editorial" \
        "Session closeout needs author review: see the named capsule, evidence or journal diagnostic. Research status is unchanged." 2>/dev/null || true
    exit 1
fi
# END continuity-closeout gate
if [ ! -f "$EXPECTED_JOURNAL" ]; then
    echo ""
    echo "  ⚠ WARNING: No journal found at $EXPECTED_JOURNAL"
    echo "    Write the journal BEFORE calling make end."
    echo "    Auto-generating stub (will be scored as POOR quality)..."
    echo ""
fi

# Capture before-counts for diff summary
# shellcheck source=scripts/proof-delta.sh
. "$(dirname "${BASH_SOURCE[0]}")/proof-delta.sh"
# The proof-delta baseline comes from `.proof-kind-summary.json` headline_done,
# NOT from `.sorry-db` stats.done: that field is metric-ambiguous (the scanner
# writes a raw census, classify-proof-kind.py repairs it to the honest headline,
# and `_sorry_stats.recount_stats` — which `update-sorry.py` calls for every
# marked-done sorry — replaces it with the raw census again and deletes the
# provenance keys). Full rationale in scripts/proof-delta.sh.
BEFORE_HEADLINE=$(proof_delta_headline)
# Kept for the legacy vacuous/raw diff lines below; NOT used for the delta.
BEFORE_DONE=$(python3 -c "
import json
try:
    with open('.sorry-db') as f:
        print(json.load(f).get('stats',{}).get('done', 0))
except: print(0)
" 2>/dev/null || echo 0)
BEFORE_DONE="${BEFORE_DONE//[!0-9]/}"; BEFORE_DONE="${BEFORE_DONE:-0}"

BEFORE_VACUOUS=$(python3 -c "
import json
try:
    with open('.sorry-db') as f:
        db = json.load(f)
    print(db.get('meta', {}).get('vacuous_count', -1))
except: print(-1)
" 2>/dev/null || echo "-1")
BEFORE_VACUOUS="${BEFORE_VACUOUS//[!0-9-]/}"; BEFORE_VACUOUS="${BEFORE_VACUOUS:--1}"

# Check if scans can be skipped (no .lean changes since make session, or warm mode)
SKIP_REDUNDANT=false
# Warm closeout still verifies changed inputs. A mode flag cannot certify that
# work performed since startup preserved theorem signatures or axiom closure.
if [ -f .session-scan-stamp ] && ! check_lean_changes .session-scan-stamp; then
    SKIP_REDUNDANT=true
fi

# ══════════════════════════════════════════════════════════════════════
# PHASE A: Scan + integrity
#
# The core integrity checks run here — BEFORE we commit, so regressions
# are caught and reported while the session is still active.
# Sorry-scan and reference-scan ALWAYS run (update DBs).
# Read-only checks skip if no .lean changes since make session.
# ══════════════════════════════════════════════════════════════════════
if $SKIP_REDUNDANT; then
    echo "-> Phase A: Scanning + integrity (skip read-only checks — no .lean changes)..."
else
    echo "-> Phase A: Scanning + integrity (11 parallel jobs)..."
fi

# 1. Sorry scan
# Propagate the scanner's status out of the subshell (audit 2026-06-10):
# the old `|| true` meant the subshell's exit code came from the follow-up
# python reading the OLD .sorry-db, which succeeds — so the core-failure
# wait below could never fire and a stale sorry database shipped silently.
(
    SCAN_OK=1
    # Scan stdout goes to the errors file too — the subshell's stdout IS the
    # stats file, and sorry-scan's chatter ("Database written to .sorry-db")
    # landed as its FIRST line, so the first-line reader downstream sanitized
    # it to 0|0|0 (s722 catch: "Sorry: 0 open, 0 done (+-682 this session)",
    # and s720/s721 session_end feed events read "0 open, 0 done").
    bash scripts/sorry-scan.sh >"$TMPDIR_END/sorry-scan-errors" 2>&1 || SCAN_OK=0
    python3 -c "
import json
with open('.sorry-db') as f:
    s = json.load(f).get('stats', {})
print(f\"{s.get('total',0)}|{s.get('done',0)}|{s.get('ready',0)}\")
" 2>/dev/null || SCAN_OK=0
    [ "$SCAN_OK" -eq 1 ]
) > "$TMPDIR_END/sorry-stats" &
PID_SORRY=$!

# 2. Reference scan (scanner failure exits the subshell non-zero so the
# core wait below counts it — audit 2026-06-10)
(
    REFS_OK=1
    python3 scripts/scan-references.py 2>/dev/null || REFS_OK=0
    if [ "$REFS_OK" -eq 1 ]; then
        python3 -c "
import json
try:
    with open('.references-db') as f:
        s = json.load(f).get('stats', {})
    print(f\"{s.get('files_with_references',0)} files, {s.get('total_entries',0)} entries\")
except Exception:
    raise SystemExit(1)
" 2>/dev/null || REFS_OK=0
    else
        echo "(reference scan skipped)"
    fi
    [ "$REFS_OK" -eq 1 ]
) > "$TMPDIR_END/ref-stats" &
PID_REFS=$!

# 3. Vacuous regression check
if $SKIP_REDUNDANT; then
    echo "0" > "$TMPDIR_END/vacuous-count" &
    PID_VACUOUS=$!
else
(
    # Split the pipeline so a detector failure is attributable (pipefail
    # plus the consumer's own try/except previously masked it — audit
    # 2026-06-10). Fallback count still printed; subshell exits 1.
    if python3 scripts/detect-vacuous.py --json > "$TMPDIR_END/vacuous-raw" 2>/dev/null; then
        python3 -c "
import json, sys
print(json.load(sys.stdin)['total'])
" < "$TMPDIR_END/vacuous-raw" 2>/dev/null
    else
        echo "0"
        exit 1
    fi
) > "$TMPDIR_END/vacuous-count" &
PID_VACUOUS=$!
fi

# 4. Signature drift snapshot — catches type weakening done during this session
if $SKIP_REDUNDANT; then
    echo "(skipped — no .lean changes)" > "$TMPDIR_END/sig-drift" &
    PID_SIG_DRIFT=$!
else
(
    # exit 1 on failure so the core wait counts it (audit 2026-06-10);
    # the fallback string alone read as "Signatures: stable" downstream.
    python3 scripts/signature-registry.py --summary 2>/dev/null || { echo "(signature check failed)"; exit 1; }
) > "$TMPDIR_END/sig-drift" &
PID_SIG_DRIFT=$!
fi

# 5. Axiom contagion — catches new sorry'd defs poisoning downstream
if $SKIP_REDUNDANT; then
    echo "(skipped — no .lean changes)" > "$TMPDIR_END/contagion" &
    PID_CONTAGION=$!
else
(
    # exit 1 on failure so the core wait counts it (audit 2026-06-10)
    python3 scripts/axiom-contagion.py --summary 2>/dev/null || { echo "(contagion check failed)"; exit 1; }
) > "$TMPDIR_END/contagion" &
PID_CONTAGION=$!
fi

# 6. Bridge .claude/sessions/ → JOURNAL/
(
    python3 scripts/bridge-journals.py 2>&1 || true
) > "$TMPDIR_END/bridge-output" &
PID_BRIDGE=$!

# 7. Structure field audit (True placeholder regression)
if $SKIP_REDUNDANT; then
    echo "0" > "$TMPDIR_END/struct-fields-count" &
    PID_STRUCT_FIELDS=$!
else
(
    sf_raw=$(python3 scripts/structure-field-audit.py --json 2>/dev/null) || { rc=$?; echo "0"; exit $rc; }
    printf '%s' "$sf_raw" | python3 -c "
import json, sys
print(json.load(sys.stdin).get('total', 0))
" 2>/dev/null || { rc=$?; echo "0"; exit $rc; }
) > "$TMPDIR_END/struct-fields-count" &
PID_STRUCT_FIELDS=$!
fi

# 8. Instance sorry audit (sorry'd typeclass regression)
if $SKIP_REDUNDANT; then
    echo "(skipped — no .lean changes)" > "$TMPDIR_END/instance-sorrys" &
    PID_INSTANCE_SORRYS=$!
else
(
    python3 scripts/instance-sorry-audit.py --summary 2>/dev/null || { rc=$?; echo "(instance sorry audit failed)"; exit $rc; }
) > "$TMPDIR_END/instance-sorrys" &
PID_INSTANCE_SORRYS=$!
fi

# 9. Tautology audit (false-done regression)
if $SKIP_REDUNDANT; then
    echo "0|0" > "$TMPDIR_END/tautology-stats" &
    PID_TAUTOLOGIES=$!
else
(
    ta_raw=$(python3 scripts/tautology-audit.py --json 2>/dev/null) || { rc=$?; echo "0|0"; exit $rc; }
    printf '%s' "$ta_raw" | python3 -c "
import json, sys
d = json.load(sys.stdin)
print(f\"{d.get('total', 0)}|{len(d.get('false_done', []))}\")
" 2>/dev/null || { rc=$?; echo "0|0"; exit $rc; }
) > "$TMPDIR_END/tautology-stats" &
PID_TAUTOLOGIES=$!
fi

# 10. Vacuous axiom audit (bare Prop fields — no mathematical content)
if $SKIP_REDUNDANT; then
    echo "0" > "$TMPDIR_END/vacuous-axioms-count" &
    PID_VACUOUS_AXIOMS=$!
else
(
    va_raw=$(python3 scripts/vacuous-axiom-audit.py --summary 2>/dev/null) || { rc=$?; echo "0"; exit $rc; }
    printf '%s\n' "$va_raw" | python3 -c "
import re, sys
line = sys.stdin.read().strip()
m = re.search(r'(\d+) bare Prop fields', line)
print(m.group(1) if m else '0')
" 2>/dev/null || { rc=$?; echo "0"; exit $rc; }
) > "$TMPDIR_END/vacuous-axioms-count" &
PID_VACUOUS_AXIOMS=$!
fi

# 11. @[nolint] suppression audit (detect new suppressions)
if $SKIP_REDUNDANT; then
    echo "(skipped — no .lean changes)" > "$TMPDIR_END/nolint-audit" &
    PID_NOLINT=$!
else
(
    bash scripts/nolint-audit.sh --check 2>/dev/null || { rc=$?; echo "(nolint audit failed)"; exit $rc; }
) > "$TMPDIR_END/nolint-audit" &
PID_NOLINT=$!
fi

# Wait for Phase A — core integrity steps count PHASE_FAILURES; non-critical steps count PARALLEL_FAILURES
wait $PID_SORRY      || { PHASE_FAILURES=$((PHASE_FAILURES + 1)); PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); echo "  WARN: sorry scan failed"; head -3 "$TMPDIR_END/sorry-scan-errors" 2>/dev/null | sed 's/^/    /' || true; }
wait $PID_REFS       || { PHASE_FAILURES=$((PHASE_FAILURES + 1)); PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); echo "  WARN: reference scan failed"; }
wait $PID_VACUOUS    || { PHASE_FAILURES=$((PHASE_FAILURES + 1)); PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); echo "  WARN: vacuous check failed"; }
wait $PID_SIG_DRIFT  || { PHASE_FAILURES=$((PHASE_FAILURES + 1)); PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); echo "  WARN: signature drift failed"; }
wait $PID_CONTAGION  || { PHASE_FAILURES=$((PHASE_FAILURES + 1)); PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); echo "  WARN: contagion check failed"; }
wait $PID_BRIDGE     || { PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); echo "  (journal bridge failed)"; }
wait $PID_STRUCT_FIELDS || { PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); echo "  (structure field audit failed)"; }
wait $PID_INSTANCE_SORRYS || { PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); echo "  (instance sorry audit failed)"; }
wait $PID_TAUTOLOGIES || { PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); echo "  (tautology audit failed)"; }
wait $PID_VACUOUS_AXIOMS || { PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); echo "  (vacuous axiom audit failed)"; }
wait $PID_NOLINT         || { PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); echo "  (nolint audit failed)"; }

# A failed producer cannot authorize committing or publishing stale reports.
# Wait for all children above, then stop before learning/cleanup/publication.
if [ "$PHASE_FAILURES" -gt 0 ]; then
    echo "ERROR: $PHASE_FAILURES core integrity step(s) failed; closeout stopped before commit/publication." >&2
    exit 1
fi

# Narrative-cache eviction (session 845, hb-558 structural fix): the same
# close-out scan that records a file's sorry-count change evicts that file's
# cached narrative, so an honest repair can never leave an overclaiming
# prose surface for the deploy gate to trip on (the s844 incident). Runs
# after BOTH the sorry scan and the reference scan so the recomputed input
# hashes see fresh data. Advisory — never fatal.
EVICT_OUT=$(python3 scripts/evict-stale-narratives.py 2>/dev/null || echo "(narrative eviction unavailable)")
echo "$EVICT_OUT" | tail -2 | sed 's/^/  /'

# Post-scan learning: backfill attempt history, reclassify unblocked, extract errors, rebuild strategy index
# These run after sorry-scan completes and update .sorry-db with accumulated knowledge
echo "  Learning loop:"
BACKFILL_OUT=$(python3 scripts/backfill-sorry-from-journals.py --summary 2>/dev/null || echo "(backfill unavailable)")
echo "    $BACKFILL_OUT"
RECLASS_OUT=$(python3 scripts/reclassify-unblocked.py --summary 2>/dev/null || echo "(reclassify unavailable)")
echo "    $RECLASS_OUT"
# Blocker re-verify trigger (prop-2026-08-05-006 part (a)): approved proposals
# that name a structure vs open-sorry blocker prose — advisory, never fatal
REVERIFY_OUT=$(python3 scripts/blocker-reverify-trigger.py 2>/dev/null || echo "(blocker-reverify unavailable)")
echo "$REVERIFY_OUT" | sed 's/^/    [blocker-reverify] /' || true
python3 scripts/extract-session-errors.py --apply --from-journals 2>/dev/null || true
STRAT_OUT=$(python3 scripts/strategy-index.py --rebuild --summary 2>/dev/null || echo "(strategy index unavailable)")
echo "    $STRAT_OUT"

# Innovation intelligence: triage, sketches, priority ranking (session 192+)
echo "  Innovation intelligence:"
python3 scripts/triage-statements.py --json > /dev/null 2>&1 && echo "    Triage: updated .triage-report.json" || echo "    (triage unavailable)"
python3 scripts/extract-sketches.py --json > /dev/null 2>&1 && echo "    Sketches: updated .sketch-db.json" || echo "    (sketches unavailable)"
python3 scripts/contagion-priority.py --json > /dev/null 2>&1 && echo "    Priority: updated .priority-ranking.json" || echo "    (priority unavailable)"
python3 scripts/contagion-priority.py --heatmap > /dev/null 2>&1 || true
python3 scripts/axiom-debt.py --summary 2>/dev/null | sed 's/^/    /' || true

# Empirical alignment intelligence (session 213+)
echo "  Empirical alignment:"
# Effort summary JSON (for dashboard intelligence layer — session 248)
python3 scripts/effort-check.py --write-json .effort-summary.json > /dev/null 2>&1 \
    && echo "    Effort: updated .effort-summary.json" \
    || echo "    (effort summary unavailable)"
python3 scripts/axiom-stratification.py --json > /dev/null 2>&1 && echo "    Stratification: updated .axiom-stratification.json" || echo "    (stratification unavailable)"
python3 scripts/detect-conditional-form.py --json > /dev/null 2>&1 && echo "    Conditional-form: updated .conditional-form-report.json" || echo "    (conditional-form unavailable)"
python3 scripts/axiom-dependency-matrix.py > /dev/null 2>&1 && echo "    Axiom matrix: updated .axiom-dependency-matrix.json" || echo "    (axiom matrix unavailable)"
python3 scripts/extract-experiment-benchmark.py > /dev/null 2>&1 && echo "    Benchmark: updated data/experiment-benchmark.json" || echo "    (benchmark unavailable)"
python3 scripts/pillar-progress.py > /dev/null 2>&1 && echo "    Pillars: refreshed .pillar-progress.json" || echo "    (pillar-progress unavailable)"
python3 scripts/extract-literature.py --quiet 2>/dev/null && echo "    Literature: refreshed .literature-index.json" || echo "    (literature index unavailable)"
# Module import DAG — feeds the graph view's Imports overlay via
# intelligence.module_graph. Previously wired ONLY into superend-session.sh, so
# an ordinary close-out never refreshed it: by 2026-09-01 the shipped graph
# covered 387 modules against 421 live .lean files and the overlay was silently
# missing 34 modules (`make graph-audit` had been warning about it). The walk is
# a pure text pass over PhysProof/**/*.lean with no build dependency and runs in
# ~0.05 s, so there is no reason for it to live only on the slow path.
python3 scripts/export-module-import-graph.py > /dev/null 2>&1 && echo "    Module graph: refreshed .module-import-graph.json" || echo "    (module graph unavailable)"
# Rigor-suite aggregate — feeds the header's `rigor` pill (actionable / 9
# detectors). It only re-reads the nine detectors' existing report dotfiles and
# costs ~0.04 s, but nothing in the lifecycle ran it: by 2026-09-07 the shipped
# aggregate was dated 2026-08-05 and the public pill read "127 actionable, 2
# critical" against a true 35 and 0. Aggregating after the detectors above have
# refreshed keeps the pill honest.
python3 scripts/rigor-summary.py > /dev/null 2>&1 && echo "    Rigor suite: refreshed .rigor-suite.json" || echo "    (rigor suite unavailable)"

# Honesty audit (session 247+) — structural fraud detectors + proof-kind classifier
# These refresh in parallel because they're independent of each other.
echo "  Honesty audit (session 247):"
(
    python3 scripts/detect-axiom-discharge.py --json > /dev/null 2>&1 \
        && echo "    Axiom-discharge: updated .axiom-discharge-report.json" \
        || { rc=$?; echo "    (axiom-discharge unavailable)"; exit $rc; }
) > "$TMPDIR_END/honesty-axd" &
PID_HON_AXD=$!
(
    python3 scripts/detect-exfalso-vacuous.py --json > /dev/null 2>&1 \
        && echo "    Exfalso-vacuous: updated .exfalso-vacuous-report.json" \
        || { rc=$?; echo "    (exfalso-vacuous unavailable)"; exit $rc; }
) > "$TMPDIR_END/honesty-exf" &
PID_HON_EXF=$!
(
    python3 scripts/detect-unused-hypothesis.py --json > /dev/null 2>&1 \
        && echo "    Unused-hypothesis: updated .unused-hypothesis-report.json" \
        || { rc=$?; echo "    (unused-hypothesis unavailable)"; exit $rc; }
) > "$TMPDIR_END/honesty-uh" &
PID_HON_UH=$!
wait $PID_HON_AXD 2>/dev/null || PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1))
wait $PID_HON_EXF 2>/dev/null || PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1))
wait $PID_HON_UH  2>/dev/null || PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1))
cat "$TMPDIR_END/honesty-axd" "$TMPDIR_END/honesty-exf" "$TMPDIR_END/honesty-uh" 2>/dev/null || true
# Classifier runs LAST — consumes the 3 reports above to produce .proof-kind-summary.json
# s911: refresh the kernel census first (the classifier's sorry_transitive and
# warrant_empty buckets fail open on a stale one; cached on .lean mtimes), and
# the trust scorer after (the next briefing and its narrative read its file).
python3 scripts/axiom-closure-census.py > /dev/null 2>&1 \
    || echo "    (axiom-closure census unavailable — classifier reads a stale census)"
PKIND_OUT=$(python3 scripts/classify-proof-kind.py --summary 2>/dev/null || echo "(proof-kind classifier unavailable)")
echo "    Proof-kind: $PKIND_OUT"
python3 scripts/trust-factor.py > /dev/null 2>&1 \
    && echo "    Trust-factor: refreshed .trust-factors.json" \
    || echo "    (trust-factor unavailable — .trust-factors.json not refreshed)"

# ── Honesty machinery self-test (session 319) ──
# The five detectors above + classify-proof-kind are unverified — if any
# of them silently regresses tomorrow, the silent-findings count would still
# report 0. Run each detector against the planted-fraud corpus in
# tests/honesty-fraud-corpus/ and assert each fixture is correctly flagged.
HONESTY_SELF_OUT=$(python3 scripts/test-honesty-detectors.py --quiet 2>/dev/null && echo "detectors pass" || echo "FAIL — see .honesty-self-test.json")
echo "    Honesty self-test: $HONESTY_SELF_OUT"
# Set-e-safe flag (the `&& echo || echo` substitution above already exits 0).
# Consumed by the truth-critical integrity gate below — a regressed fraud
# detector must BLOCK commit+push, not merely emit a 'stuck' event and ride
# through (the autonomous loop closes via this script, not `make test`).
# (audit 2026-06-16, #2)
HONESTY_SELF_FAIL=0
if grep -q "FAIL" <<< "$HONESTY_SELF_OUT"; then
    HONESTY_SELF_FAIL=1
    bash scripts/emit.sh stuck "honesty_self_test_fail" "test-honesty-detectors flagged a regression — see .honesty-self-test.json" 2>/dev/null || true
fi

# ── Witness-depth audit (session 319) ──
# The fifth honest-count dimension. For each `_unconditional` companion,
# computes the depth gap (smuggled hypotheses, witness axioms, classification).
WITNESS_DEPTH_OUT=$(python3 scripts/detect-witness-depth.py --summary 2>/dev/null || echo "(witness-depth unavailable)")
echo "    Witness-depth: $WITNESS_DEPTH_OUT"

# ── Trust-weighted aggregate (session 319) ──
# Joins proof-kind classification with axiom stratification to produce a
# trust-weighted "done" count weighted by axiom epistemic level.
TRUST_WEIGHTED_OUT=$(python3 scripts/compute-trust-weighted.py --summary 2>/dev/null || echo "(trust-weighted unavailable)")
echo "    Trust-weighted: $TRUST_WEIGHTED_OUT"

# Emit honesty events to the live feed (counts + deltas + alarms).
# Uses .proof-kind-summary.prev.json to detect session-over-session changes:
#   - insight honest_count_shift   on genuine-count change
#   - axiom_alarm session_NNN      on silent axiom-discharged growth
#   - note conditional_form_new    on new conditional-form findings
#   - note vacuous_new             on new vacuous/exfalso findings
bash scripts/emit-honesty-events.sh 2>/dev/null || true

# Intelligence loop: auto-calibrate difficulty, auto-emit thinking events, emission analytics
echo "  Intelligence loop:"
AUTOCAL_OUT=$(python3 scripts/calibrate-difficulty.py --auto --apply 2>/dev/null || echo "(auto-calibrate unavailable)")
echo "    $AUTOCAL_OUT"
python3 scripts/auto-emit-thinking.py --session-end 2>/dev/null | sed 's/^/    /' || true
python3 scripts/emission-analytics.py --summary 2>/dev/null | sed 's/^/    /' || true

# Read Phase A results
# Read the LAST line (defense in depth: any stray stdout above the stats
# line must not become the stats — see the sorry-scan redirect note above).
IFS='|' read -r TOTAL DONE READY <<< "$(tail -n 1 "$TMPDIR_END/sorry-stats" 2>/dev/null)" || { TOTAL=0; DONE=0; READY=0; }
TOTAL="${TOTAL//[!0-9]/}"; TOTAL="${TOTAL:-0}"
DONE="${DONE//[!0-9]/}"; DONE="${DONE:-0}"
READY="${READY//[!0-9]/}"; READY="${READY:-0}"

REF_STATS=$(cat "$TMPDIR_END/ref-stats" 2>/dev/null || echo "unknown")
AFTER_VACUOUS=$(cat "$TMPDIR_END/vacuous-count" 2>/dev/null || echo "0")
AFTER_VACUOUS="${AFTER_VACUOUS//[!0-9]/}"; AFTER_VACUOUS="${AFTER_VACUOUS:-0}"
SIG_DRIFT_OUT=$(cat "$TMPDIR_END/sig-drift" 2>/dev/null || echo "")
CONTAGION_OUT=$(cat "$TMPDIR_END/contagion" 2>/dev/null || echo "")
STRUCT_FIELDS_COUNT=$(cat "$TMPDIR_END/struct-fields-count" 2>/dev/null || echo "0")
STRUCT_FIELDS_COUNT="${STRUCT_FIELDS_COUNT//[!0-9]/}"; STRUCT_FIELDS_COUNT="${STRUCT_FIELDS_COUNT:-0}"
INSTANCE_SORRYS_OUT=$(cat "$TMPDIR_END/instance-sorrys" 2>/dev/null || echo "")
IFS='|' read -r TAUTOLOGY_COUNT FALSE_DONE_COUNT < "$TMPDIR_END/tautology-stats" 2>/dev/null || { TAUTOLOGY_COUNT=0; FALSE_DONE_COUNT=0; }
VACUOUS_AXIOMS_COUNT=$(cat "$TMPDIR_END/vacuous-axioms-count" 2>/dev/null || echo "0")
VACUOUS_AXIOMS_COUNT="${VACUOUS_AXIOMS_COUNT//[!0-9]/}"; VACUOUS_AXIOMS_COUNT="${VACUOUS_AXIOMS_COUNT:-0}"
TAUTOLOGY_COUNT="${TAUTOLOGY_COUNT//[!0-9]/}"; TAUTOLOGY_COUNT="${TAUTOLOGY_COUNT:-0}"
FALSE_DONE_COUNT="${FALSE_DONE_COUNT//[!0-9]/}"; FALSE_DONE_COUNT="${FALSE_DONE_COUNT:-0}"
NOLINT_AUDIT_OUT=$(cat "$TMPDIR_END/nolint-audit" 2>/dev/null || echo "")

# ── The proof delta: ONE field, ONE writer (prop-2026-09-12-002) ─────────────
# Both operands are `.proof-kind-summary.json` headline_done — see
# scripts/proof-delta.sh for why `.sorry-db` stats.done cannot serve, what the
# old raw-minus-honest subtraction published (fifteen wrong session_end events,
# s837/s838 at "2 proved" and s888-s904 at "20 proved"), and the one residual
# imprecision this leaves. DONE keeps naming the honest headline because that is
# the figure CLAUDE.md, the journals and the dashboard quote; the scanner census
# stays available, labelled, as DONE_SCANNER_RAW.
DONE_SCANNER_RAW="$DONE"
AFTER_HEADLINE=$(proof_delta_headline)
NEW_PROOFS=$(proof_delta_compute "$BEFORE_HEADLINE" "$AFTER_HEADLINE")
if proof_delta_is_number "$NEW_PROOFS"; then
    DONE="$AFTER_HEADLINE"
    PROOF_DELTA_STR=$(proof_delta_format "$NEW_PROOFS")
else
    # The classifier did not run or its summary is unreadable. Say so instead of
    # printing a raw census under the word "honest", and keep NEW_PROOFS
    # arithmetic-safe for the `-gt 0` gates downstream.
    NEW_PROOFS=0
    PROOF_DELTA_STR="unavailable"
    echo "  !! proof delta UNAVAILABLE — .proof-kind-summary.json headline_done"
    echo "     unreadable (baseline '[$BEFORE_HEADLINE]', after '[$AFTER_HEADLINE]');"
    echo "     reporting the scanner census only. Run: make honesty"
fi
echo "  Sorry: $TOTAL open, $DONE done honest ($PROOF_DELTA_STR this session), $DONE_SCANNER_RAW raw, $READY ready"
emit_pipeline "phase_a" "end: scan complete — $TOTAL open, $DONE done honest ($PROOF_DELTA_STR), $DONE_SCANNER_RAW raw, $READY ready"
echo "  References: $REF_STATS"

# ── Truth audit (truth-critical checks not reached by the hand-picked subset) ──
# CLAUDE.md: sessions 148-153 found a 12% false-statement rate. These four
# detectors catch vacuous/circular statements, in-house build-queue items
# (formerly "Mathlib blockers"; charter §3 of docs/YANG-MILLS-CONSTRUCTION.md),
# cross-surface glossary drift, and doc numeric staleness — all already in
# the make-integrity set but previously not invoked from end-session.sh.
# Run in parallel; capture counts for regression alerting.
# Logs land in the per-run $TMPDIR_END, not fixed /tmp names (audit
# 2026-06-10): concurrent close-outs sharing /tmp/*-end.log read each
# other's half-written logs and mis-attribute or mask violations.
echo "  Truth audit:"
(
    python3 scripts/validate-statements.py > "$TMPDIR_END/validate-statements-end.log" 2>&1 || true
) > "$TMPDIR_END/truth-vs" &
PID_TRUTH_VS=$!
(
    python3 scripts/mathlib-gaps.py --summary > "$TMPDIR_END/mathlib-gaps-end.log" 2>&1 || true
) > "$TMPDIR_END/truth-mg" &
PID_TRUTH_MG=$!
(
    python3 scripts/check-glossary-semantic.py > "$TMPDIR_END/glossary-semantic-end.log" 2>&1 || true
) > "$TMPDIR_END/truth-gs" &
PID_TRUTH_GS=$!
(
    python3 scripts/check-doc-freshness.py > "$TMPDIR_END/doc-freshness-end.log" 2>&1 || true
) > "$TMPDIR_END/truth-df" &
PID_TRUTH_DF=$!
(
    python3 scripts/check-glossary-coverage.py --json > "$TMPDIR_END/glossary-coverage-end.log" 2>&1 || true
) > "$TMPDIR_END/truth-gc" &
PID_TRUTH_GC=$!
wait $PID_TRUTH_VS $PID_TRUTH_MG $PID_TRUTH_GS $PID_TRUTH_DF $PID_TRUTH_GC 2>/dev/null || true
# Read counts from the JSON the validator always writes — grep'ing the human
# report double-counts the literal header lines `SUSPICIOUS:` and `LIKELY_BUG:`
# which fire even when the audit found 0 of either (regression source for the
# 30-session-recurring `false_statement_detected` event, fixed session 331).
# Relative path — the script cd's to the repo toplevel at the top; a
# hardcoded /home/mischa path silently zeroed the counts from worktrees
# or clones (audit 2026-06-10).
VS_JSON=.statement-validation.json
if [ -f "$VS_JSON" ]; then
    VS_SUSPICIOUS=$(python3 -c "import json,sys; d=json.load(open(sys.argv[1])); print(d.get('stats',{}).get('suspicious',0))" "$VS_JSON" 2>/dev/null || echo 0)
    VS_LIKELY_BUG=$(python3 -c "import json,sys; d=json.load(open(sys.argv[1])); print(d.get('stats',{}).get('likely_bug',0))" "$VS_JSON" 2>/dev/null || echo 0)
else
    VS_SUSPICIOUS=0
    VS_LIKELY_BUG=0
fi
VS_SUSPICIOUS=${VS_SUSPICIOUS:-0}
VS_LIKELY_BUG=${VS_LIKELY_BUG:-0}
GS_FAIL=$(grep -cE 'FAIL|drift' "$TMPDIR_END/glossary-semantic-end.log" 2>/dev/null || true); GS_FAIL=${GS_FAIL:-0}
DF_STALE=$(grep -cE 'stale|drift' "$TMPDIR_END/doc-freshness-end.log" 2>/dev/null || true); DF_STALE=${DF_STALE:-0}
# Glossary coverage: hard = schema/link/matcher defects, missing required concepts,
# or unmapped papers/source domains. Source-review gaps, new modules/manuals and
# changelog age are advisory. Parse stable JSON keys from the expanded checker.
GC_LOG="$TMPDIR_END/glossary-coverage-end.log"
if [ -f "$GC_LOG" ]; then
    GC_HARD=$(python3 -c "import json,sys; print(json.load(open(sys.argv[1])).get('hard_findings',0))" "$GC_LOG" 2>/dev/null || echo 0)
    GC_ADV=$(python3 -c "import json,sys; print(json.load(open(sys.argv[1])).get('advisory_findings',0))" "$GC_LOG" 2>/dev/null || echo 0)
else
    GC_HARD=0; GC_ADV=0
fi
GC_HARD=${GC_HARD:-0}; GC_ADV=${GC_ADV:-0}
echo "    Statement validation: $VS_SUSPICIOUS suspicious, $VS_LIKELY_BUG likely-bug"
echo "    Build queue: $(tail -1 "$TMPDIR_END/mathlib-gaps-end.log" 2>/dev/null | head -c 80)"
echo "    Glossary semantic: $([ "$GS_FAIL" -eq 0 ] && echo 'clean' || echo "$GS_FAIL drift finding(s)")"
echo "    Doc freshness: $([ "$DF_STALE" -eq 0 ] && echo 'clean' || echo "$DF_STALE stale doc(s)")"
echo "    Glossary coverage: $([ "$GC_HARD" -eq 0 ] && echo 'coverage clean' || echo "$GC_HARD coverage defect(s)")$([ "${GC_ADV:-0}" -gt 0 ] && echo " (+$GC_ADV advisory)")"
if [ "${VS_LIKELY_BUG:-0}" -gt 0 ] 2>/dev/null; then
    bash scripts/emit.sh stuck "false_statement_detected" "validate-statements flagged $VS_LIKELY_BUG likely-bug statement(s) — see .statement-validation.json" 2>/dev/null || true
fi
if [ "${GC_HARD:-0}" -gt 0 ] 2>/dev/null; then
    bash scripts/emit.sh stuck "glossary_coverage_gap" "check-glossary-coverage flagged $GC_HARD coverage defect(s); inspect $GC_LOG and update the authoritative glossary entries or coverage mapping" 2>/dev/null || true
fi

# ── Integrity gate ───────────────────────────────────────────────────
# Two tiers (audit 2026-06-10 — the old "halt on CRITICAL regressions"
# comment promised an enforcement the code never performed):
#   * truth-critical findings (FALSE-DONE tautologies, true/trivial-
#     injection signature drift) set INTEGRITY_CRITICAL, which skips
#     commit+push in Phase D (override: ALLOW_INTEGRITY_REGRESSION=1);
#   * everything else (vacuous regression, new contagion chains, new
#     @[nolint] suppressions) stays warn-only via INTEGRITY_WARNINGS.
INTEGRITY_WARNINGS=0
INTEGRITY_CRITICAL=0

# Honesty machinery self-test regression — truth-critical (audit 2026-06-16, #2).
# A silently-regressed fraud detector would let real fraud pass as 'done' while
# the live silent-findings count still reads 0. The corpus is green today, so
# wiring this in fails nothing now; it arms the gate against a future regression.
# Escape hatch ALLOW_HONESTY_SELFTEST_FAIL=1 (mirrors ALLOW_INTEGRITY_REGRESSION,
# which also still works at the Phase-D guard).
if [ "${HONESTY_SELF_FAIL:-0}" -gt 0 ] && [ "${ALLOW_HONESTY_SELFTEST_FAIL:-0}" != "1" ]; then
    echo "  !! HONESTY SELF-TEST REGRESSION: a fraud detector failed its planted-fraud corpus"
    echo "     (see .honesty-self-test.json — override: ALLOW_HONESTY_SELFTEST_FAIL=1)"
    INTEGRITY_WARNINGS=$((INTEGRITY_WARNINGS + 1))
    INTEGRITY_CRITICAL=$((INTEGRITY_CRITICAL + 1))
fi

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

# Signature drift — CRITICAL / true-injection drift is truth-critical.
# Decide from the persisted findings (.signature-drift.json, written by this
# run BEFORE the snapshot refresh), NOT by grepping the summary text: the
# summary prints "(0 critical, 0 high)" counts whenever ANY drift exists, so
# a case-insensitive text grep for "critical" blocked Phase D on all-medium
# benign drift (first fired s722 on a documented honest rename). Fail-closed:
# summary reports drift but the findings file is unreadable → -1 → blocked.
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
    INTEGRITY_CRITICAL=$((INTEGRITY_CRITICAL + 1))
elif echo "$SIG_DRIFT_OUT" | grep -qi "drift\|changed\|weakened"; then
    echo "  Signatures: $(echo "$SIG_DRIFT_OUT" | head -1)"
elif echo "$SIG_DRIFT_OUT" | grep -q "(signature check failed)"; then
    echo "  Signatures: check FAILED (counted in core failures — NOT verified stable)"
else
    echo "  Signatures: stable"
fi

# Contagion — report new chains
if echo "$CONTAGION_OUT" | grep -qi "milestone.*POISONED\|new.*chain"; then
    echo "  !! NEW CONTAGION:"
    echo "$CONTAGION_OUT" | grep -i "POISONED\|new" | head -3 | sed 's/^/     /'
    INTEGRITY_WARNINGS=$((INTEGRITY_WARNINGS + 1))
else
    echo "  Contagion: $(echo "$CONTAGION_OUT" | head -1)"
fi

# Structure field placeholders — report count
echo "  Structure fields: $STRUCT_FIELDS_COUNT True placeholders"

# Instance sorry audit — report
if grep -qi "critical" <<< "$INSTANCE_SORRYS_OUT"; then
    echo "  Instance sorrys: $(echo "$INSTANCE_SORRYS_OUT" | head -1)"
else
    echo "  Instance sorrys: $(echo "$INSTANCE_SORRYS_OUT" | head -1)"
fi

# Vacuous axioms — bare Prop fields
if [ "$VACUOUS_AXIOMS_COUNT" -gt 0 ] 2>/dev/null; then
    echo "  Vacuous axioms: $VACUOUS_AXIOMS_COUNT bare Prop fields"
fi

# Tautology / false-done regression — truth-critical
if [ "$FALSE_DONE_COUNT" -gt 0 ] 2>/dev/null; then
    echo "  !! FALSE-DONE: $FALSE_DONE_COUNT tautological proofs marked 'done' in sorry-db"
    INTEGRITY_WARNINGS=$((INTEGRITY_WARNINGS + 1))
    INTEGRITY_CRITICAL=$((INTEGRITY_CRITICAL + 1))
else
    echo "  Tautologies: $TAUTOLOGY_COUNT (0 false-done)"
fi

# @[nolint] suppression regression
if grep -q "NEW @\[nolint\]" 2>/dev/null <<< "$NOLINT_AUDIT_OUT"; then
    echo "  !! NEW @[nolint] SUPPRESSIONS — someone bypassed a linter"
    echo "$NOLINT_AUDIT_OUT" | grep "^  +" | head -5
    INTEGRITY_WARNINGS=$((INTEGRITY_WARNINGS + 1))
else
    echo "  Nolint: no new suppressions"
fi

if [ "$INTEGRITY_WARNINGS" -gt 0 ]; then
    echo ""
    echo "  *** $INTEGRITY_WARNINGS INTEGRITY WARNING(S) — review before next session ***"
    if [ "$INTEGRITY_CRITICAL" -gt 0 ]; then
        echo "  *** $INTEGRITY_CRITICAL truth-critical — Phase D commit+push will be BLOCKED ***"
        echo "  *** (override: ALLOW_INTEGRITY_REGRESSION=1)                              ***"
    fi
    echo ""
fi

# ── Effort Protocol gate (session 248+) ──────────────────────────────
# Preserve the strict audit's verdict (unlogged targets, RED progression,
# or audit errors). Report its actual causes, including when overridden.
# Override with EFFORT_AUDIT_SKIP=1 for emergencies.
# See docs/EFFORT-PROTOCOL.md.
SESSION_NUM_FOR_AUDIT="$CURRENT_SID"
if [ -n "$SESSION_NUM_FOR_AUDIT" ]; then
    # Separate assignment from exit-code capture: under `set -e`, we need
    # the `&& / ||` construct so a non-zero audit exit doesn't abort the script.
    AUDIT_EXIT=0
    AUDIT_OUT=$(python3 scripts/effort-session-audit.py --session "$SESSION_NUM_FOR_AUDIT" --strict --json 2>&1) || AUDIT_EXIT=$?
    if [ "$AUDIT_EXIT" -ne 0 ]; then
        # Format the SAME result that supplied the exit code; a second audit
        # could observe changed inputs. These labels never decide the gate.
        # Keep report text out of event labels and never evaluate it as code.
        AUDIT_FORMATTED=$(python3 -B -c '
import contextlib
import io
import json
import runpy
import sys

raw = sys.stdin.read()
causes = []
display = raw
try:
    result = json.loads(raw)
    if not isinstance(result, dict):
        raise ValueError("report is not an object")
    unlogged = result["unlogged_targets"]
    rr = result["red_rot"]
    if (not isinstance(unlogged, list) or not isinstance(rr, dict)
            or type(rr.get("violation")) is not bool
            or not (rr.get("error") is None or isinstance(rr["error"], str))):
        raise ValueError("invalid cause fields")
    if unlogged:
        causes.append("unlogged targets")
    if rr["violation"]:
        causes.append("RED progression failure")
    if rr.get("error"):
        causes.append("RED audit error")
    if result.get("error") or not causes:
        causes.append("audit execution/report error")
    # Reuse the unchanged human renderer, without calling audit() again.
    # A broken renderer falls back to the raw report, not a clean verdict.
    try:
        rendered = io.StringIO()
        with contextlib.redirect_stdout(rendered):
            sys.path.insert(0, "scripts")
            module = runpy.run_path("scripts/effort-session-audit.py")
            module["print_report"](result)
        display = rendered.getvalue()
    except Exception:
        causes.append("audit report rendering error")
except (ValueError, KeyError, TypeError):
    causes = ["audit execution/report error"]
print("; ".join(causes))
print(display, end="")
' <<< "$AUDIT_OUT" 2>/dev/null) || AUDIT_FORMATTED=$'audit execution/report error\n'"$AUDIT_OUT"
        AUDIT_REASON="${AUDIT_FORMATTED%%$'\n'*} (exit $AUDIT_EXIT)"
        AUDIT_OUT="${AUDIT_FORMATTED#*$'\n'}"
    fi
    if [ "$AUDIT_EXIT" -eq 0 ]; then
        SUMMARY=$(python3 scripts/effort-session-audit.py --session "$SESSION_NUM_FOR_AUDIT" --summary 2>/dev/null || echo 'skipped')
        echo "  Effort audit: $SUMMARY"
    elif [ "${EFFORT_AUDIT_SKIP:-0}" = "1" ]; then
        echo "  Effort audit: !! OVERRIDDEN via EFFORT_AUDIT_SKIP=1 — $AUDIT_REASON"
        # Consume all input even though the preview is bounded, avoiding a
        # producer SIGPIPE under pipefail for large reports.
        printf '%s\n' "$AUDIT_OUT" | sed -n '1,20{s/^/     /;p;}'
        bash scripts/emit.sh note "effort_audit_skip" "session $SESSION_NUM_FOR_AUDIT: make end ran with EFFORT_AUDIT_SKIP=1 ($AUDIT_REASON)" 2>/dev/null || true
    else
        echo ""
        echo "  !! EFFORT AUDIT FAILED — $AUDIT_REASON"
        echo ""
        printf '%s\n' "$AUDIT_OUT" | sed 's/^/     /'
        echo ""
        echo "     Resolve the reported audit failure(s) above before retrying."
        echo "     To override (use sparingly): EFFORT_AUDIT_SKIP=1 make end MSG=\"$MSG\""
        echo "     Full protocol: docs/EFFORT-PROTOCOL.md"
        echo ""
        bash scripts/emit.sh pipeline_step "effort_audit_fail" "session $SESSION_NUM_FOR_AUDIT: make end blocked — $AUDIT_REASON" 2>/dev/null || true
        exit 1
    fi
fi

# ── Autonomous governance closing (session 310+) ──
# See AUTONOMY.md + docs/AUTONOMOUS-GOVERNANCE.md. Three closing checks:
#   * governance-state.py — end-of-session snapshot of aggregate state
#   * directive-audit.py  — did the session honour DIRECTIVES.md?
#   * meta-review.py      — drift detection (self-gates on cadence)
# Run in parallel; captured to logs for inspection. Non-fatal.
echo "  Governance closing:"
# Per-run logs in $TMPDIR_END (audit 2026-06-10: fixed /tmp names let
# concurrent close-outs clobber each other's gate inputs). Stable copies
# of the two operator-facing logs land under .state/cache/ — TMPDIR_END
# is removed on exit, so the emit messages must point somewhere durable.
# Producers have real dependencies: meta-review consumes directive results,
# and the final state snapshot consumes all refreshed governance inputs.
GOV_FAILURES=0
bash scripts/temporal-check.sh > "$TMPDIR_END/temporal-close.log" 2>&1 || GOV_FAILURES=$((GOV_FAILURES + 1))
python3 scripts/directive-audit.py > "$TMPDIR_END/directive-audit-close.log" 2>&1 || GOV_FAILURES=$((GOV_FAILURES + 1))
if [ "$GOV_FAILURES" -eq 0 ]; then
    python3 scripts/meta-review.py > "$TMPDIR_END/meta-review-close.log" 2>&1 || GOV_FAILURES=$((GOV_FAILURES + 1))
fi
if [ "$GOV_FAILURES" -eq 0 ]; then
    python3 scripts/governance-state.py > "$TMPDIR_END/governance-state-close.log" 2>&1 || GOV_FAILURES=$((GOV_FAILURES + 1))
fi
mkdir -p .state/cache
cp "$TMPDIR_END/"*-close.log .state/cache/
if [ "$GOV_FAILURES" -gt 0 ]; then
    echo "ERROR: governance closing command failed; no commit/publication. See .state/cache/*-close.log." >&2
    exit 1
fi
# Count genuine directive violations from the JSON the run above wrote (audit
# 2026-06-16, #10): the old grep matched 'VIOLAT|violation|_NOT_ HONOURED' —
# tokens directive-audit.py's renderer never emits — so it always reported
# 'clean' and the directive_violation emit below was unreachable dead code.
DIR_VIOL=$(python3 -c 'import json
try:
    r = json.load(open(".directive-audit.json"))
    print(sum(1 for x in r.get("results", []) if x.get("status") in ("fail", "error")))
except Exception:
    raise SystemExit(1)' 2>/dev/null) || { echo 'ERROR: directive report unavailable; no commit/publication.' >&2; exit 1; }
# Same dead-grep class (audit 2026-06-16, #10): meta-review emits "Drift
# severity: **moderate**/**critical**", which the all-caps 'DRIFT|...|CRITICAL'
# pattern never matched. Match the actual emitted severity line (case-insensitive).
META_DUE=$(grep -ciE 'drift severity:\s*\**(moderate|critical)' "$TMPDIR_END/meta-review-close.log" 2>/dev/null || true); META_DUE=${META_DUE:-0}
echo "    State snapshot: $(grep -m1 'Honest-count' "$TMPDIR_END/governance-state-close.log" 2>/dev/null || echo '(unavailable)')"
echo "    Directive audit: $([ "$DIR_VIOL" -eq 0 ] && echo 'clean' || echo "$DIR_VIOL violation(s)")"
echo "    Meta-review: $([ "$META_DUE" -eq 0 ] && echo 'no drift' || echo "$META_DUE drift finding(s)")"
if [ "${DIR_VIOL:-0}" -gt 0 ] 2>/dev/null; then
    bash scripts/emit.sh stuck "directive_violation" "directive-audit flagged $DIR_VIOL violation(s) — see .state/cache/directive-audit-close.log" 2>/dev/null || true
fi
if [ "${META_DUE:-0}" -gt 0 ] 2>/dev/null; then
    bash scripts/emit.sh insight "meta_review_drift" "meta-review detected $META_DUE drift finding(s) — see .state/cache/meta-review-close.log" 2>/dev/null || true
fi
# Auto-expire stale proposals (audit 2026-06-18). AUTONOMY.md's "30 days of
# silence = rejection" was never enforced: proposal-queue.py has cmd_expire but
# no lifecycle script ever called it, so the queue only accreted (25 open, 0
# expired). Wire it here so the queue self-resolves. Idempotent + non-fatal.
EXPIRED_OUT=$(python3 scripts/proposal-queue.py expire 2>/dev/null || echo "")
echo "    Proposal queue: ${EXPIRED_OUT:-(skipped)}"
if grep -qE 'expired [1-9]' <<< "$EXPIRED_OUT"; then
    bash scripts/emit.sh insight "proposals_expired" "$EXPIRED_OUT — 30-day silence = rejection per AUTONOMY.md" 2>/dev/null || true
fi
# Measure: re-read metrics for any process-experiment whose horizon has elapsed
# (audit 2026-06-18 — the loop's missing MEASURE limb). Non-fatal; prints the
# delta for each due experiment so a process change gets a before/after verdict.
PROCEXP_OUT=$(python3 scripts/process-experiment.py check --brief 2>/dev/null || echo "")
if [ -n "$PROCEXP_OUT" ]; then
    echo "    Process experiments:"
    echo "$PROCEXP_OUT" | sed 's/^/      /'
fi

# Store vacuous count in .sorry-db for next session's baseline (flock + atomic os.replace)
python3 -c "
import fcntl, json, os, tempfile
try:
    with open('.sorry-db.lock', 'w') as lock_fh:
        fcntl.flock(lock_fh, fcntl.LOCK_EX)
        with open('.sorry-db', encoding='utf-8') as f:
            db = json.load(f)
        if 'meta' not in db or not isinstance(db['meta'], dict):
            db['meta'] = {}
        db['meta']['vacuous_count'] = $AFTER_VACUOUS
        fd, tmp_path = tempfile.mkstemp(dir='.', prefix='.sorry-db.', suffix='.tmp')
        try:
            with os.fdopen(fd, 'w', encoding='utf-8') as out_fh:
                json.dump(db, out_fh, indent=2)
                out_fh.write('\n')
            os.replace(tmp_path, '.sorry-db')
        except Exception:
            try:
                os.unlink(tmp_path)
            except OSError:
                pass
            raise
except Exception:
    pass
" 2>/dev/null || true

# ══════════════════════════════════════════════════════════════════════
# PHASE B: Documentation + artifacts (parallel)
#
# Generate guards, update docs, validate journal quality.
# ══════════════════════════════════════════════════════════════════════
echo "-> Phase B: Documentation + artifacts..."

# 7. Sorry regression guards — run and wait BEFORE deriving build status so
# any newly inserted `assert_no_sorry` guard mtimes on .lean files are seen
# equally by both CLAUDE.md (update-claude-context.sh) and push-dashboard.sh.
(
    python3 scripts/generate-guards.py 2>&1
) > "$TMPDIR_END/guard-output" &
PID_GUARDS=$!
wait $PID_GUARDS || { echo "  (guard generation failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }

# Derive the build status instead of asserting it (audit 2026-06-10):
# make end never runs lake, so BUILD_STATUS=clean was a fabrication that
# landed verbatim in CLAUDE.md ("Build completed successfully") and on
# the live dashboard. "clean" is only honest when .build-clean-stamp
# (touched by start-session.sh after a verified clean build) is still
# fresh relative to every build input (check_lean_changes: _build_status.py's
# set, PhysProof.lean included); otherwise the status is genuinely unknown
# and both surfaces should say so.
derive_build_status() {
    if check_lean_changes .build-clean-stamp; then
        echo unknown
    else
        echo clean
    fi
}
DERIVED_BUILD_STATUS=$(derive_build_status)
if [ "$DERIVED_BUILD_STATUS" = "clean" ]; then
    CLAUDE_BUILD_STATUS=clean
else
    CLAUDE_BUILD_STATUS="Build not verified at session end (build inputs changed after the last verified clean build — run \`lake build\`)."
fi
echo "  Build status (derived from .build-clean-stamp): $DERIVED_BUILD_STATUS"

# 8. Update CLAUDE.md + README.md
(
    BUILD_STATUS="$CLAUDE_BUILD_STATUS" bash scripts/update-claude-context.sh 2>&1
) > "$TMPDIR_END/claude-update" &
PID_CLAUDE=$!

# 8a. Refill AUTO-STATE markers in docs/, then flag any remaining drift.
# Added session 310 (Tier 4 of audit). Trio of scripts (third added s646):
#   update-doc-state.py — self-healing fill of <!-- AUTO-STATE:KEY --> regions
#   check-doc-staleness.py — complain about hardcoded values outside AUTO-STATE
#   check-doc-freshness.py — numeric + session-count drift in always-loaded docs
# None blocks the session end; all are informational (the pre-commit
# doc-freshness guard is the blocking layer).
(
    # Bare invocation = DEFAULT_TARGETS (root manuals) + docs/*.md. Before s789
    # this passed an explicit list, so ROADMAP/OPERATIONS/CONTRIBUTING/PROTOCOLS
    # could not host a marker at all — which is exactly where the drift pooled.
    # glossary.js is appended here and NOT in doc-freshness-guard.sh: the
    # pre-commit hook runs check-dashboard-build.sh before that guard, so
    # rewriting a dashboard source there would land after its own validation.
    ds_rc=0
    python3 scripts/update-doc-state.py 2>&1 || { ds_rc=$?; echo "(doc-state update failed)"; }
    python3 scripts/update-doc-state.py dashboard/src/html/glossary.js 2>&1 || true
    echo ""
    python3 scripts/check-doc-staleness.py --summary 2>&1 || true
    echo ""
    python3 scripts/check-doc-freshness.py 2>&1 | grep -v ": fresh$" || true
    exit "$ds_rc"
) > "$TMPDIR_END/doc-state" &
PID_DOC_STATE=$!

# 8b. Refresh the briefing section manifest so docs/code drift can't accumulate
# (WS-5, session 576). AST-walks compose-briefing.py:compose() and rewrites
# .briefing-section-manifest.json + the "renders N sections" count in
# docs/BRIEFING-SYSTEM.md. Fast + synchronous; briefing-self-audit.py --check
# compares against this manifest next session.
python3 scripts/sync-briefing-doc.py --write 2>/dev/null || echo "  (briefing-doc sync skipped)"

# 9. Journal completeness validation
(
    LATEST="$EXPECTED_JOURNAL"
    if [ -z "$LATEST" ]; then
        echo "NO_JOURNAL"
    else
        python3 scripts/session_helpers.py validate-journal "$LATEST" 2>/dev/null || { rc=$?; echo "(journal check failed)"; exit $rc; }
    fi
) > "$TMPDIR_END/journal-check" &
PID_JOURNAL=$!

# 10. Sorry documentation coverage
(
    python3 scripts/sorry-doc-audit.py --summary 2>/dev/null || { rc=$?; echo "(sorry doc audit failed)"; exit $rc; }
) > "$TMPDIR_END/sorry-docs" &
PID_SORRY_DOCS=$!

# 10a. Named editorial diagnostics. Quantity observations never gate or emit
# scientific STUCK; the authored-content check ran before any publication.
(
    python3 scripts/journal-quality.py --diagnose "$EXPECTED_JOURNAL"
) > "$TMPDIR_END/journal-quality" &
PID_JOURNAL_QUALITY=$!

# 10b. Emission compliance recording
(
    # s920 R10: the session id is CURRENT_SID (parsed from .session-number at
    # the top of this script). The old `ls -t | head -1 | ... || echo "0"`
    # parse, under pipefail, took SIGPIPE on ls and appended "0", giving
    # $'919\n0'; argparse rejected it, stderr went to /dev/null, and no
    # compliance row was recorded from s913 on (verify-publish-paths S7).
    SID_NUM="$CURRENT_SID"
    python3 scripts/emission-compliance.py --record "$SID_NUM" --summary 2>&1 || { rc=$?; echo "(compliance recording failed)"; exit $rc; }
) > "$TMPDIR_END/compliance" &
PID_COMPLIANCE=$!

# 10c. Sync @[nolint] registry (auto-snapshot so make end doesn't warn on next session)
bash scripts/nolint-audit.sh --snapshot 2>/dev/null || true

# Wait for Phase B
wait $PID_CLAUDE    || { echo "  (CLAUDE.md update failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_DOC_STATE || { echo "  (doc-state refill failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_JOURNAL   || { echo "  (journal check failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_SORRY_DOCS || { echo "  (sorry docs failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_JOURNAL_QUALITY || { echo "  (journal quality scoring failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_COMPLIANCE || { echo "  (compliance recording failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }

# Surface any doc-staleness / doc-freshness drift (informational, non-blocking)
DOC_STATE_OUT=$(cat "$TMPDIR_END/doc-state" 2>/dev/null || echo "")
if grep -qE "Doc staleness: [1-9]" <<< "$DOC_STATE_OUT"; then
    DRIFT_LINE=$(echo "$DOC_STATE_OUT" | grep "Doc staleness:" | head -1)
    echo "  ⚠ $DRIFT_LINE — run 'make doc-stale' for detail"
fi
if grep -q "numeric-drift finding" <<< "$DOC_STATE_OUT"; then
    echo "  ⚠ $(echo "$DOC_STATE_OUT" | grep "numeric-drift finding" | head -1) — always-loaded docs carry stale counts"
fi

# Report intelligence results
JOURNAL_QUALITY_OUT=$(cat "$TMPDIR_END/journal-quality" 2>/dev/null || echo "")
if [ -n "$JOURNAL_QUALITY_OUT" ]; then
    echo "  $JOURNAL_QUALITY_OUT"
fi
COMPLIANCE_OUT=$(cat "$TMPDIR_END/compliance" 2>/dev/null || echo "")
if [ -n "$COMPLIANCE_OUT" ]; then
    echo "  $COMPLIANCE_OUT"
fi

# Session 916: meaningful observable updates, never a creative-event quota.
# Event counts cannot establish research quality or justify invented findings.
echo "  Live activity: report questions, checks, findings and changed approaches as they occur."
echo "  Review attributed evidence and gaps using docs/SESSION-CONTINUITY.md; no event quota."

# 10c. Check session SVG exists (Claude hand-authors — no template fallback)
# BEGIN assigned-session SVG gate
# Auxiliary accounts and later sessions may be written during this closeout.
# Their mtimes cannot change which session's artwork is required.
LATEST_J="$EXPECTED_JOURNAL"
SVG_MISSING=0
if [ -n "$LATEST_J" ]; then
    LATEST_SVG="${LATEST_J%.md}.svg"
    # Self-test the scripted strip generators (briefing/celebration) — they pipe
    # straight to emit.sh so nothing lands on disk to scan. Checks size (4 KB
    # cap), mobile legibility, and honesty-bucket labels. Non-blocking.
    echo "  $(python3 scripts/smoke-session-svg.py --check-generators --counts 2>/dev/null || true)"
    if [ -f "$LATEST_SVG" ]; then
        SIZE=$(wc -c < "$LATEST_SVG")
        echo "  SVG: $(basename "$LATEST_SVG") ($SIZE bytes, hand-authored)"
        # Smoke-check the latest SVG for template-smell / overflow (non-blocking).
        python3 scripts/smoke-session-svg.py "$LATEST_SVG" 2>/dev/null | sed 's/^/  /' || true
        # Banner if overlap/font findings exist — sessions 340-357 silently
        # shipped 12 broken SVGs because the warnings above were buried in
        # the end log. Surface a prompt the next session can't miss.
        SVG_COUNTS=$(python3 scripts/smoke-session-svg.py --counts "$LATEST_SVG" 2>/dev/null || true)
        SVG_OVERLAPS=$(echo "$SVG_COUNTS" | sed -n 's/.*overlaps=\([0-9]*\).*/\1/p')
        SVG_FONT=$(echo "$SVG_COUNTS" | sed -n 's/.*font=\([0-9]*\).*/\1/p')
        # 2026-06-16 advisory counters (forward-only; non-blocking here).
        SVG_TWIN=$(echo "$SVG_COUNTS" | sed -n 's/.*twin=\([0-9]*\).*/\1/p')
        SVG_SKETCH=$(echo "$SVG_COUNTS" | sed -n 's/.*sketch=\([0-9]*\).*/\1/p')
        SVG_CAPTION=$(echo "$SVG_COUNTS" | sed -n 's/.*caption=\([0-9]*\).*/\1/p')
        SVG_DUP=$(echo "$SVG_COUNTS" | sed -n 's/.*dup=\([0-9]*\).*/\1/p')
        SVG_ANIM_UNSAFE=$(echo "$SVG_COUNTS" | sed -n 's/.*anim_unsafe=\([0-9]*\).*/\1/p')
        if [ "${SVG_ANIM_UNSAFE:-0}" -gt 0 ]; then
            echo ""
            echo "  ╭─────────────────────────────────────────────────────────────╮"
            echo "  │  ✖ UNSAFE ANIMATION: $(basename "$LATEST_SVG")"
            echo "  │  <script>/foreignObject/on*= will be STRIPPED by the dashboard"
            echo "  │  sanitizer — the art renders broken. Use declarative <animate>."
            echo "  │  This BLOCKS session-loop.sh resume. Fix before cycling."
            echo "  ╰─────────────────────────────────────────────────────────────╯"
        fi
        if [ "${SVG_OVERLAPS:-0}" -gt 0 ] || [ "${SVG_FONT:-0}" -gt 0 ]; then
            echo ""
            echo "  ╭─────────────────────────────────────────────────────────────╮"
            echo "  │  ⚠ SVG TEXT OVERLAP: $(basename "$LATEST_SVG")"
            echo "  │  overlaps=${SVG_OVERLAPS:-0} font-floor=${SVG_FONT:-0} — fix before cycling."
            echo "  │  See docs/SVG-PROTOCOL.md (text-overlap rules, 8pt floor)."
            echo "  │  Run: python3 scripts/smoke-session-svg.py $LATEST_SVG"
            echo "  ╰─────────────────────────────────────────────────────────────╯"
        fi
        # Advisory nudges (forward-only mandates — never block here).
        if [ "${SVG_TWIN:-0}" -gt 0 ] || [ "${SVG_SKETCH:-0}" -gt 0 ] || [ "${SVG_CAPTION:-0}" -gt 0 ] || [ "${SVG_DUP:-0}" -gt 0 ]; then
            echo "  ⓘ SVG advisories: twin=${SVG_TWIN:-0} sketch=${SVG_SKETCH:-0} caption=${SVG_CAPTION:-0} dup=${SVG_DUP:-0} (see docs/SVG-PROTOCOL.md)"
        fi
    else
        echo ""
        echo "  ⚠ MISSING: $(basename "$LATEST_SVG")"
        echo "    Compose a fresh session SVG (viewBox 0 0 900 300) from the journal."
        echo "    Embed physics/computation/information concepts into the art."
        echo "    No template. Each SVG unique. See CLAUDE.md > Three SVG moments."
        echo ""
        # s613 audit: a missing SVG is no longer warn-only. Sessions 610-611
        # silently shipped journals with no paired SVG because this branch
        # only echoed. Flag it; the Phase D missing-SVG guard below blocks
        # commit+push (override ALLOW_MISSING_SVG=1) so the artifact record
        # stays paired — one journal ⇒ one hand-authored SVG.
        SVG_MISSING=1
    fi

    # Title-extraction guardrail: confirm the dashboard will surface a title.
    # Mirrors the fallback chain in scripts/push-dashboard.sh extract_title().
    TITLE_CHECK=$(python3 - "$LATEST_J" <<'PYEOF'
import re, sys
with open(sys.argv[1]) as f:
    content = f.read()
def extract_title(c):
    gm = re.search(r'^## Goal\s*\n(.+)', c, re.MULTILINE)
    if gm:
        t = gm.group(1).strip()
        if t: return t[:200]
    h1 = re.search(r'^#\s+Session\s+\d+\s+(?:—|–|--)\s*(.+?)\s*$', c, re.MULTILINE)
    if h1:
        sub = h1.group(1).strip()
        if sub and not re.match(r'^\d{4}-\d{2}-\d{2}$', sub): return sub[:200]
    body = re.sub(r'^#\s+Session\s+\d+.*\n', '', c, count=1, flags=re.MULTILINE)
    for mm in re.finditer(r'\*\*([^*\n]{4,}?)\*\*', body):
        t = mm.group(1).strip()
        if not t: continue
        if re.match(r'^[0-9a-f]{6,}$', t): continue
        up = t.upper()
        if 'TODO' in up or 'FIXME' in up: continue
        return t[:200]
    for line in body.splitlines():
        s = line.strip()
        if not s or s.startswith('#'): continue
        s = re.sub(r'^\*+\s*', '', s)
        s = re.sub(r'\s*\*+$', '', s)
        s = s.strip()
        if s: return s[:200]
    return ''
print(extract_title(content))
PYEOF
)
    if [ -z "$TITLE_CHECK" ]; then
        echo "  ⚠ $(basename "$LATEST_J") has no extractable title — dashboard row will render headless."
        echo "    Add a '## Goal' section, or put a descriptive tagline on the H1 or first paragraph."
    fi
fi
# END assigned-session SVG gate

# Report Phase B
GUARD_OUTPUT=$(cat "$TMPDIR_END/guard-output" 2>/dev/null || echo "")
GUARD_COUNT=$(echo "$GUARD_OUTPUT" | grep -oP 'Inserted \K\d+' || echo "0")
if [ "$GUARD_COUNT" -gt 0 ] 2>/dev/null; then
    echo "  Guards: inserted $GUARD_COUNT new assert_no_sorry"
else
    echo "  Guards: up to date"
fi

CLAUDE_OUTPUT=$(cat "$TMPDIR_END/claude-update" 2>/dev/null || echo "")
if grep -q "updated" <<< "$CLAUDE_OUTPUT"; then
    echo "  CLAUDE.md + README.md: updated"
else
    # s646: a silent generator failure here is how the s614-645 staleness
    # would re-enter through the front door — make it unmissable.
    echo "  ⚠ CLAUDE.md regeneration FAILED — always-loaded docs may now be stale"
    echo "    first output line: $(echo "$CLAUDE_OUTPUT" | head -1)"
    echo "    fix: bash scripts/update-claude-context.sh   (no BUILD_STATUS env — it runs lake build and derives the real status)"
fi

JOURNAL_CHECK=$(cat "$TMPDIR_END/journal-check" 2>/dev/null || echo "")
if grep -q "COMPLETE" <<< "$JOURNAL_CHECK"; then
    echo "  Journal: $(echo "$JOURNAL_CHECK" | head -1) — complete"
elif echo "$JOURNAL_CHECK" | grep -q "MISSING"; then
    echo "  Journal: $(echo "$JOURNAL_CHECK" | head -1)"
    echo "    $(echo "$JOURNAL_CHECK" | grep MISSING | head -1)"
elif echo "$JOURNAL_CHECK" | grep -q "NO_JOURNAL"; then
    echo "  ⚠ Journal: not found for this session"
else
    echo "  Journal: $(echo "$JOURNAL_CHECK" | head -1)"
fi

SORRY_DOCS_OUT=$(cat "$TMPDIR_END/sorry-docs" 2>/dev/null || echo "")
echo "  Sorry docs: $(echo "$SORRY_DOCS_OUT" | head -1)"

# ══════════════════════════════════════════════════════════════════════
# PHASE C: Cleanup
# ══════════════════════════════════════════════════════════════════════
echo "-> Phase C: Cleanup..."

# Activity log rotation: archive entries older than 30 days
ACTIVITY_LOG="JOURNAL/activity.log"
if [ -f "$ACTIVITY_LOG" ]; then
    LINE_COUNT=$(wc -l < "$ACTIVITY_LOG" 2>/dev/null || echo 0)
    if [ "$LINE_COUNT" -gt 5000 ]; then
        mkdir -p JOURNAL/activity-archive
        ARCHIVE_NAME="JOURNAL/activity-archive/activity-$(date +%Y-%m).log"
        # Keep last 3000 lines in active log, archive the rest
        ARCHIVE_LINES=$((LINE_COUNT - 3000))
        head -n "$ARCHIVE_LINES" "$ACTIVITY_LOG" >> "$ARCHIVE_NAME"
        tail -n 3000 "$ACTIVITY_LOG" > "${ACTIVITY_LOG}.tmp"
        mv "${ACTIVITY_LOG}.tmp" "$ACTIVITY_LOG"
        echo "  Activity log: archived $ARCHIVE_LINES lines to $ARCHIVE_NAME (kept 3000)"
    fi
fi

# Session 311 (O1): archive stale .proof-agents/*.md prompt files.
# Condition: .proof-claims.json shows agents_complete OR files are > 48h old.
# Files move to .proof-agents/archive/session-NNN/ — nothing is deleted.
if [ -d .proof-agents ] && ls .proof-agents/agent-*.md >/dev/null 2>&1; then
    CLAIMS_STATUS=$(python3 -c "
import json, os
try:
    with open('.proof-claims.json') as f:
        print(json.load(f).get('status', 'unknown'))
except Exception:
    print('no-claims')
" 2>/dev/null)
    OLDEST_AGE=$(find .proof-agents -maxdepth 1 -name 'agent-*.md' -printf '%T@\n' 2>/dev/null | sort -n | head -1)
    NOW_EPOCH=$(date +%s)
    AGE_HOURS=0
    if [ -n "$OLDEST_AGE" ]; then
        AGE_HOURS=$(python3 -c "print(int(($NOW_EPOCH - $OLDEST_AGE) / 3600))" 2>/dev/null || echo 0)
    fi
    SHOULD_ARCHIVE=false
    if [ "$CLAIMS_STATUS" = "agents_complete" ]; then
        SHOULD_ARCHIVE=true
    elif [ "${AGE_HOURS:-0}" -ge 48 ] 2>/dev/null; then
        SHOULD_ARCHIVE=true
    fi
    if [ "$SHOULD_ARCHIVE" = true ]; then
        # s920 R10: same idiom as the compliance parse; under pipefail the old
        # `ls -t | head -1 | ... || echo 0` could yield $'919\n0' and a
        # directory name with a newline in it.
        SID="$CURRENT_SID"
        ARCHIVE_DIR=".proof-agents/archive/session-${SID}"
        mkdir -p "$ARCHIVE_DIR"
        mv .proof-agents/agent-*.md "$ARCHIVE_DIR/" 2>/dev/null || true
        if [ -f .proof-claims.json ]; then
            cp .proof-claims.json "$ARCHIVE_DIR/proof-claims.json"
        fi
        MOVED=$(ls "$ARCHIVE_DIR"/agent-*.md 2>/dev/null | wc -l)
        echo "  .proof-agents archived: $MOVED files → $ARCHIVE_DIR (status=$CLAIMS_STATUS, age=${AGE_HOURS}h)"
    fi
fi

# Session 311 (O2): surface newly-exhausted targets (≥ 3 consecutive
# empty parallel:* dispatches). filter_targetable already auto-excludes
# them; this block just informs the operator via the live feed.
EXHAUSTED=$(python3 -c "
import json
try:
    with open('.sorry-db') as f:
        db = json.load(f)
    hits = []
    for s in db.get('sorrys', []):
        if s.get('status') not in ('open', 'ready'):
            continue
        ah = s.get('attempt_history', []) or []
        consec = 0
        for a in reversed(ah):
            strat = (a.get('strategy') or '').lower()
            result = (a.get('result') or '').lower()
            if not strat.startswith('parallel:'):
                continue
            if result in ('success', 'proved'):
                break
            consec += 1
            if consec >= 5:
                break
        if consec >= 3:
            hits.append(s.get('decl_name', s.get('name', '')))
    print(','.join(hits))
except Exception:
    print('')
" 2>/dev/null)
if [ -n "$EXHAUSTED" ]; then
    EXH_COUNT=$(echo "$EXHAUSTED" | tr ',' '\n' | wc -l)
    echo "  Exhausted targets: $EXH_COUNT (≥ 3 consecutive empty parallel dispatches)"
    bash scripts/emit.sh note "exhausted_targets_$(echo $EXH_COUNT)" "Parallel-dispatch exhausted: $EXHAUSTED — auto-excluded from next meta-orchestrator plan" 2>/dev/null || true
fi

# Refresh parallel-outcomes.json so briefing helpers pick up the latest matrix.
python3 scripts/parallel-outcomes.py --json-only 2>/dev/null || true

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

# BEGIN assigned-session stub selection
# Startup owns allocation/draft creation. Closeout checks the same authored
# journal that passed the continuity gate; it never infers a new session from
# journal age or switches to another author's newer auxiliary account.
LATEST_JOURNAL="$EXPECTED_JOURNAL"
# END assigned-session stub selection

# ── Journal stub guard ──────────────────────────────────────────────
# Warn if the latest journal still contains placeholder markers from the
# stub template. This prevents auto-publishing unedited stubs.
if [ -n "$LATEST_JOURNAL" ] && grep -q '(Edit with the session' "$LATEST_JOURNAL" 2>/dev/null; then
    echo ""
    echo "  ╔══════════════════════════════════════════════════════════╗"
    echo "  ║  ⚠  JOURNAL STUB DETECTED — not a real journal         ║"
    echo "  ║  $LATEST_JOURNAL still has placeholder text.            "
    echo "  ║  The stub will be committed and pushed as-is.           ║"
    echo "  ║  Write the real journal BEFORE running make end.        ║"
    echo "  ╚══════════════════════════════════════════════════════════╝"
    echo ""
fi

# ── Phantom-stub guard ─────────────────────────────────────────────
# Session 237/245 pattern: journal is an auto-generated stub AND no real
# proof work occurred since the session started. Skip the commit+push so
# the next start-session.sh's phantom-guard can reuse the session number.
# Opt out with ALLOW_PHANTOM_COMMIT=1 for debugging.
#
# s470 tightening: the original `STUB_AGE < 900 AND NEW_PROOFS == 0`
# pair was unreliable. NEW_PROOFS is `DONE - BEFORE_DONE` (line ~420);
# whenever a session shipped sorry-free lemmas, the next cycle's
# BEFORE_DONE inherits the bumped value, so NEW_PROOFS can stay > 0
# across multiple subsequent vacuous cycles. This bypassed the guard
# and let auto-stub journals (sessions 471–477, deleted s470) get
# committed and pushed to the dashboard.
#
# The tightened guard combines THREE signals — any one of them firing
# is sufficient to classify the journal as a phantom:
#
#   (a) STUB_AGE < 900 AND NEW_PROOFS == 0
#       (the original heuristic — preserved for backward compat).
#
#   (b) The stub body still contains the auto-generator's template
#       placeholder phrases verbatim. `generate-auto-journal.py`
#       inserts "(no proofs)", "(no partial progress recorded)",
#       and "(no calibration data this session)" when the activity
#       log is empty for the section. A journal with all three
#       intact is structurally phantom regardless of any counter.
#
#   (c) STUB_AGE < 300 AND total file size < 5 KB
#       (the size + freshness combo. A real session journal carrying
#       at least one substantive subsection runs well past 5 KB. A
#       just-created auto-stub with only template content stays
#       under 4.5 KB. The 300 s window prevents this from misfiring
#       on a deliberately-brief journal written by Claude.)
#
# All three checks are independent ORs. Any opt-out via
# ALLOW_PHANTOM_COMMIT=1 is still respected.
PHANTOM_DETECTED=0
if [ -n "$LATEST_JOURNAL" ] && grep -q 'Auto-generated: yes' "$LATEST_JOURNAL" 2>/dev/null; then
    if [ "${ALLOW_PHANTOM_COMMIT:-0}" != "1" ]; then
        STUB_AGE=$(( $(date +%s) - $(proof_delta_mtime "$LATEST_JOURNAL") ))
        STUB_SIZE=$(proof_delta_size "$LATEST_JOURNAL")
        PROVED_THIS_SESSION="${NEW_PROOFS:-0}"

        # Signal (a): original NEW_PROOFS heuristic.
        PHANTOM_SIG_A=0
        if [ "$STUB_AGE" -lt 900 ] && [ "${PROVED_THIS_SESSION:-0}" -eq 0 ]; then
            PHANTOM_SIG_A=1
        fi

        # Signal (b): structural template placeholders still present.
        # Count how many of the three canonical placeholders survive.
        PHANTOM_TEMPLATE_HITS=0
        for needle in '(no proofs)' '(no partial progress recorded)' '(no calibration data this session)'; do
            if grep -qF "$needle" "$LATEST_JOURNAL" 2>/dev/null; then
                PHANTOM_TEMPLATE_HITS=$((PHANTOM_TEMPLATE_HITS + 1))
            fi
        done
        PHANTOM_SIG_B=0
        # All three placeholders present → the auto-stub was committed
        # without enrichment. Two-of-three is fragile (a Claude that
        # only filled in proofs but left the calibration default would
        # be misflagged); insist on all three.
        if [ "$PHANTOM_TEMPLATE_HITS" -ge 3 ]; then
            PHANTOM_SIG_B=1
        fi

        # Signal (c): just-created + tiny file.
        PHANTOM_SIG_C=0
        if [ "$STUB_AGE" -lt 300 ] && [ "$STUB_SIZE" -lt 5120 ]; then
            PHANTOM_SIG_C=1
        fi

        if [ "$PHANTOM_SIG_A" -eq 1 ] || [ "$PHANTOM_SIG_B" -eq 1 ] || [ "$PHANTOM_SIG_C" -eq 1 ]; then
            echo ""
            echo "  ╔══════════════════════════════════════════════════════════╗"
            echo "  ║  ⚠  PHANTOM SESSION DETECTED — skipping commit+push     ║"
            echo "  ║  $LATEST_JOURNAL is an auto-stub, no proofs.            "
            echo "  ║  Signals: a=$PHANTOM_SIG_A b=$PHANTOM_SIG_B c=$PHANTOM_SIG_C  age=${STUB_AGE}s size=${STUB_SIZE}B"
            echo "  ║  Next start-session will reuse this session number.     ║"
            echo "  ║  (override with ALLOW_PHANTOM_COMMIT=1)                 ║"
            echo "  ╚══════════════════════════════════════════════════════════╝"
            echo ""
            PHANTOM_DETECTED=1
            bash scripts/emit.sh pipeline_step "phantom_guard" "phantom detected — sig:a=$PHANTOM_SIG_A,b=$PHANTOM_SIG_B,c=$PHANTOM_SIG_C age=${STUB_AGE}s size=${STUB_SIZE}B" 2>/dev/null || true
        fi
    fi
fi

# ══════════════════════════════════════════════════════════════════════
# PHASE D: Commit + push
# ══════════════════════════════════════════════════════════════════════
echo "-> Phase D: Committing + pushing..."

# ── Staged-index snapshot (s575 guard, s671 refinement) ─────────────
# s575 incident + 2026-06-10 audit recurrence: a concurrent session/loop
# shares this git index. Anything staged BEFORE end-session runs is a
# candidate "foreign" entry, and a bare `git commit` after git_add_tracked
# would sweep it (once: a 17-file deletion) into an unrelated commit.
# Snapshot the index here — before the first git_add_tracked call below.
#
# s671 refinement: the original guard unstaged ALL pre-staged entries,
# which dropped THIS session's own new files (e.g. a new PhysProof/*.lean)
# while still committing the tracked PhysProof.lean import line that
# referenced them → a pushed BROKEN commit (import of a missing module).
# The commit step below now classifies a pre-staged entry as foreign ONLY
# if it is a DELETION (the s575 failure mode) or it lives OUTSIDE this
# session's own output dirs/files (the keep-list mirrors git_add_tracked in
# scripts/_session-lib.sh). This session's additions/modifications under
# PhysProof/, JOURNAL/, Papers/, META/, docs/, ... are KEPT.
# ALLOW_PRESTAGED_COMMIT=1 still commits ALL pre-staged work unconditionally.
PRE_STAGED=$(git diff --cached --name-only 2>/dev/null || true)
# Pre-staged DELETIONS specifically — always foreign below, regardless of
# directory, preserving the s575 deletion-sweep protection.
PRE_STAGED_DELETES=$(git diff --cached --name-only --diff-filter=D 2>/dev/null || true)

# ── Vacuous-cycle guard ─────────────────────────────────────────────
# Heartbeat 214 (s468, 2026-05-24): when a session-loop.sh resume runs
# without real work happening, the cycle's diff is purely state-file
# noise (json maintained by the learning loop, .sorry-db sentinels,
# axiom-debt snapshots, etc.). Detect "all-noise diff" and skip commit+push
# to keep git history honest. State accumulates in the working tree until a
# substantive cycle lands and commits everything together.
#
# Substance signal: any of .lean / Papers/ / docs/ / dashboard/ / scripts/ /
# JOURNAL/session-*.md / *.svg / Claude.Nature.md / README.md / CLAUDE.md /
# *.html / *.css. Noise signal: dotfile JSONs in repo root, .sorry-db,
# .last-build-*, .references-db, .nolint-registry, .state/, JOURNAL/activity.log
# (telemetry append, dashboard reads via sync).
#
# Opt out with ALLOW_VACUOUS_COMMIT=1 (e.g., when you want to push state
# manually). Phantom-guard still takes precedence.
VACUOUS_DETECTED=0
if [ "${PHANTOM_DETECTED:-0}" -eq 0 ] && [ "${ALLOW_VACUOUS_COMMIT:-0}" != "1" ]; then
    git_add_tracked >/dev/null 2>&1 || true
    STAGED_FILES=$(git diff --cached --name-only 2>/dev/null)
    if [ -n "$STAGED_FILES" ]; then
        # Filter out known auto-touched-every-cycle files first, then check
        # whether anything substantive remains. CLAUDE.md gets its timestamp
        # rewritten by scripts/update-claude-context.sh each cycle; activity.log
        # is the telemetry stream daemons append to constantly.
        # NOTE: this file runs under `set -euo pipefail`. The `|| true` on
        # each pipeline catches grep-exit-1 (no matches), which is the
        # expected vacuous-cycle outcome — without these tolerances the
        # whole script silently exits at the first empty pipeline.
        FILTERED=$(printf "%s\n" "$STAGED_FILES" | { grep -vE '^(CLAUDE\.md|JOURNAL/activity\.log)$' || true; })
        SUBSTANTIVE=$(printf "%s\n" "$FILTERED" | { grep -E '\.(lean|svg|html|css|py|sh|toml|yaml|yml|tex|bib)$|^(Papers|docs|dashboard|scripts|PhysProof)/|^(Claude\.Nature|README|AUTONOMY|DIRECTIVES|MEMORY)\.md$|^JOURNAL/session-[0-9]+\.md$|^JOURNAL/session-[0-9]+\.svg$' || true; } | head -1)
        if [ -z "$SUBSTANTIVE" ]; then
            echo ""
            echo "  ╔══════════════════════════════════════════════════════════╗"
            echo "  ║  ⚠  VACUOUS CYCLE DETECTED — skipping commit+push       ║"
            echo "  ║  Diff is purely state-file noise (no substance under    ║"
            echo "  ║  PhysProof/, scripts/, dashboard/, Papers/, docs/, or   ║"
            echo "  ║  a new JOURNAL/session journal). State accumulates and  ║"
            echo "  ║  will commit on the next substantive cycle.             ║"
            echo "  ║  (override with ALLOW_VACUOUS_COMMIT=1)                 ║"
            echo "  ╚══════════════════════════════════════════════════════════╝"
            echo ""
            VACUOUS_DETECTED=1
        fi
    fi
fi

# ── Missing-SVG guard (s613 audit) ──────────────────────────────────
# Sessions 610-611 committed journals with no paired session-NNN.svg
# because the Phase B SVG check only warned. Each real session ships its
# hand-authored SVG; block commit+push when it is missing and the cycle
# is otherwise substantive, so journal + SVG land in the same commit.
# Defers to phantom/vacuous guards (they already skip Phase D). The loop's
# own pre-resume gate (session-loop.sh) catches this first in autonomous
# runs; this is the backstop for a manual `make end`.
# Opt out with ALLOW_MISSING_SVG=1.
SVG_MISSING_BLOCK=0
if [ "${SVG_MISSING:-0}" -eq 1 ] \
   && [ "${PHANTOM_DETECTED:-0}" -eq 0 ] \
   && [ "${VACUOUS_DETECTED:-0}" -eq 0 ] \
   && [ "${ALLOW_MISSING_SVG:-0}" != "1" ]; then
    echo ""
    echo "  ╔══════════════════════════════════════════════════════════╗"
    echo "  ║  ⚠  MISSING SESSION SVG — skipping commit+push          ║"
    echo "  ║  $(basename "${LATEST_SVG:-session-?.svg}") was never authored.            "
    echo "  ║  Each session ships one hand-composed SVG (0 0 900 300). ║"
    echo "  ║  Compose it with the Write tool, then re-run make end.   ║"
    echo "  ║  (override with ALLOW_MISSING_SVG=1)                     ║"
    echo "  ╚══════════════════════════════════════════════════════════╝"
    echo ""
    SVG_MISSING_BLOCK=1
    bash scripts/emit.sh pipeline_step "svg_missing_guard" "missing session SVG — commit+push skipped" 2>/dev/null || true
fi

# ── Integrity-regression guard (audit 2026-06-10) ───────────────────
# Makes the Phase A integrity gate real for the truth-critical subset:
# FALSE-DONE tautologies or true/trivial-injection signature drift skip
# commit+push instead of riding through on a warning banner. Defers to
# the phantom/vacuous/SVG guards (they already skip Phase D).
# Opt out with ALLOW_INTEGRITY_REGRESSION=1.
INTEGRITY_BLOCK=0
if [ "${INTEGRITY_CRITICAL:-0}" -gt 0 ] \
   && [ "${PHANTOM_DETECTED:-0}" -eq 0 ] \
   && [ "${VACUOUS_DETECTED:-0}" -eq 0 ] \
   && [ "${SVG_MISSING_BLOCK:-0}" -eq 0 ] \
   && [ "${ALLOW_INTEGRITY_REGRESSION:-0}" != "1" ]; then
    echo ""
    echo "  ╔══════════════════════════════════════════════════════════╗"
    echo "  ║  ⚠  TRUTH-CRITICAL INTEGRITY REGRESSION — skipping       ║"
    echo "  ║  commit+push. $INTEGRITY_CRITICAL finding(s): FALSE-DONE tautologies     "
    echo "  ║  and/or true/trivial-injection signature drift (see the  ║"
    echo "  ║  integrity gate output above). Fix the regression, then  ║"
    echo "  ║  re-run make end.                                        ║"
    echo "  ║  (override with ALLOW_INTEGRITY_REGRESSION=1)            ║"
    echo "  ╚══════════════════════════════════════════════════════════╝"
    echo ""
    INTEGRITY_BLOCK=1
    bash scripts/emit.sh pipeline_step "integrity_guard" "truth-critical integrity regression ($INTEGRITY_CRITICAL finding(s)) — commit+push skipped" 2>/dev/null || true
fi

# Phantom-guard: skip commit entirely if PHANTOM_DETECTED was set above.
if [ "${PHANTOM_DETECTED:-0}" -eq 1 ]; then
    echo "  Phantom session — Phase D SKIPPED (no commit, no push)"
    echo "  (Next start-session.sh will reuse session number; run session-loop.sh resume to continue)"
    COMMIT_OK=0
    # Cleanup loop-state sentinel so next resume re-enters at same session
    rm -f .session-loop-yield 2>/dev/null || true
elif [ "${SVG_MISSING_BLOCK:-0}" -eq 1 ]; then
    echo "  Missing SVG — Phase D SKIPPED (no commit, no push)"
    echo "  (Work staged; compose JOURNAL/session-NNN.svg, then re-run make end)"
    COMMIT_OK=0
    rm -f .session-loop-yield 2>/dev/null || true
elif [ "${INTEGRITY_BLOCK:-0}" -eq 1 ]; then
    echo "  Truth-critical integrity regression — Phase D SKIPPED (no commit, no push)"
    echo "  (Fix the regression, or re-run with ALLOW_INTEGRITY_REGRESSION=1)"
    COMMIT_OK=0
    rm -f .session-loop-yield 2>/dev/null || true
elif [ "${VACUOUS_DETECTED:-0}" -eq 1 ]; then
    echo "  Vacuous cycle — Phase D SKIPPED (no commit, no push)"
    echo "  (State staged; will commit on next substantive cycle)"
    # Emit a quiet pipeline_step so the audit trail records the skip,
    # but no calibration/insight spam on the live feed.
    bash scripts/emit.sh pipeline_step "vacuous_guard" "vacuous cycle — commit+push skipped (state noise only)" 2>/dev/null || true
    COMMIT_OK=0
    rm -f .session-loop-yield 2>/dev/null || true
else
    # Refresh dashboard metrics BEFORE git_add_tracked + git commit so tracked
    # report stores are committed in Phase D and Phase E's push-dashboard.sh
    # hits the fresh content-addressed receipt without dirtying the tree after commit.
    bash scripts/refresh-dashboard-metrics.sh "$TMPDIR_END/universe-metrics.json" --if-needed >/dev/null \
        || echo "  WARN: pre-commit dashboard metrics refresh failed" >&2
    git_add_tracked
    # ── Staged-index (foreign work) guard — see PRE_STAGED snapshot above ──
    # Answers the s575 incident and its 2026-06-10 recurrence: never sweep
    # another process's staged work into this session's commit. s671 refinement:
    # classify each pre-staged entry — a path is FOREIGN iff it is a DELETION
    # (the s575 failure mode) OR it lives OUTSIDE this session's own output
    # dirs/files (keep-list mirrors git_add_tracked in scripts/_session-lib.sh).
    # This session's own additions/modifications under PhysProof/, JOURNAL/,
    # Papers/, META/, docs/, ... are KEPT (s671: dropping them produced a pushed
    # broken commit). ALLOW_PRESTAGED_COMMIT=1 commits ALL pre-staged work.
    #
    # s889: `reports/*` and `.lei-audit-shards/*` added to the keep-list. They
    # were absent, so the guard classified 29 of the LEI audit's 32 pre-staged
    # deliverables as foreign — 14 shard JSONs and 15 report markdowns. Because
    # git_add_tracked only re-stages files that are ALREADY TRACKED, unstaging a
    # NEW file drops it from the commit permanently and silently: the close-out
    # would have published a journal citing `reports/lei-audit-2026-08-29/**`
    # while that directory existed nowhere in the repository. Same s671 failure
    # shape (a guard dropping this session's own new output), one directory over.
    if [ -n "$PRE_STAGED" ] && [ "${ALLOW_PRESTAGED_COMMIT:-0}" != "1" ]; then
        FOREIGN_ENTRIES=""
        while IFS= read -r p; do
            [ -n "$p" ] || continue
            # Deletions are always foreign (preserve the s575 deletion-sweep guard).
            if printf '%s\n' "$PRE_STAGED_DELETES" | grep -qxF -- "$p"; then
                FOREIGN_ENTRIES="${FOREIGN_ENTRIES}${p}"$'\n'
                continue
            fi
            # Non-deletion: keep iff it is one of THIS session's output paths.
            case "$p" in
                PhysProof/*|JOURNAL/*|scripts/*|dashboard/*|dashboard-v2/*|docs/*|tests/*|Papers/*|META/*|reports/*|.lei-audit-shards/*|.devlog/*) : ;;
                CLAUDE.md|README.md|ROADMAP.md|OPERATIONS.md|PROTOCOLS.md|Makefile|lakefile.toml|lean-toolchain|PhysProof.lean|.gitignore|Linter.lean|AUTONOMY.md|DIRECTIVES.md|MEMORY.md|Claude.Nature.md|heartbeats.md|heartbeats.json|GEMINI*.md) : ;;
                .sorry-db|.audit-db|.contagion-db|.signature-registry|.proof-metrics-db|.strategy-index.json|.emit-stats-done|.emission-compliance.json|.emission-analytics.json|.retrospective.json|.daemon-registry.json) : ;;
                # s890: three more lifecycle state files, added after the s890
                # close-out dropped two of them from its own commit. They are
                # the same class as the line above — written by the lifecycle,
                # tracked, and belonging to the session that produced them.
                #
                # This also corrects an assumption made when the keep-list was
                # first patched: unstaging a TRACKED file does not merely defer
                # it, because the guard's `git restore --staged` runs AFTER
                # `git_add_tracked`, so nothing re-adds it. The file survives on
                # disk (it is not the permanent loss an untracked file suffers)
                # but it misses the commit it was staged for — here, a heartbeat
                # signal index and a process-experiment ledger entry that were
                # the whole point of the session that wrote them.
                .heartbeat-signals.json|.process-experiments.jsonl|.plg-confidence.json|.session-continuity.json) : ;;
                *) FOREIGN_ENTRIES="${FOREIGN_ENTRIES}${p}"$'\n' ;;
            esac
        done <<< "$PRE_STAGED"
        FOREIGN_ENTRIES=$(printf '%s' "$FOREIGN_ENTRIES" | sed '/^$/d')
        if [ -n "$FOREIGN_ENTRIES" ]; then
            echo ""
            echo "  ╔══════════════════════════════════════════════════════════╗"
            echo "  ║  ⚠  FOREIGN STAGED ENTRIES — excluded from this commit  ║"
            echo "  ║  Pre-staged DELETIONS or paths outside this session's    ║"
            echo "  ║  output dirs (s575: concurrent session sharing the index)║"
            echo "  ║  are unstaged. This session's own new/modified files     ║"
            echo "  ║  under PhysProof/, JOURNAL/, Papers/, ... are KEPT.       ║"
            echo "  ║  Commit ALL pre-staged work with ALLOW_PRESTAGED_COMMIT=1.║"
            echo "  ╚══════════════════════════════════════════════════════════╝"
            printf '%s\n' "$FOREIGN_ENTRIES" | sed 's/^/    foreign: /'
            bash scripts/emit.sh pipeline_step "staged_index_guard" \
                "foreign pre-staged entries excluded from session commit: $(printf '%s' "$FOREIGN_ENTRIES" | tr '\n' ' ' | head -c 300)" 2>/dev/null || true
            UNSTAGE_FAILED=0
            while IFS= read -r p; do
                [ -n "$p" ] || continue
                git restore --staged -- "$p" 2>/dev/null || UNSTAGE_FAILED=1
            done <<< "$FOREIGN_ENTRIES"
            if [ "$UNSTAGE_FAILED" -eq 1 ]; then
                echo "  !! Could not unstage foreign entries — ABORTING commit"
                echo "     (refusing to sweep another session's staged work; resolve the index manually)"
                exit 1
            fi
        fi
    fi
    COMMIT_OK=0
    # s903: remember HEAD before committing so the deploy notice in Phase E
    # can tell "this close-out committed" from "nothing to commit, HEAD is
    # someone else's commit" (prop-2026-08-30-004).
    PRE_COMMIT_HEAD=$(git rev-parse HEAD 2>/dev/null || true)
    COMMIT_OUTPUT=$(git commit -m "$MSG" 2>&1) && { echo "  Committed"; COMMIT_OK=1; } || {
        # "nothing added to commit but untracked files present" is git's
        # wording when only untracked files exist; it is not a refusal.
        if grep -qE "nothing (added )?to commit" <<< "$COMMIT_OUTPUT"; then
            echo "  (nothing to commit)"
            COMMIT_OK=1  # nothing to commit is fine
        else
            echo "  Commit failed:"
            echo "$COMMIT_OUTPUT" | sed 's/^/    /'
            # A refused commit (the gitleaks pre-commit scan, a doc or build
            # guard) used to leave the exit code at 0, so the loop published
            # and moved on, and the next iteration restaged the same files
            # and was refused again, silently (2026-10-11 review). Fail
            # closed like the integrity blocks below, and say why on the feed.
            COMMIT_BLOCK=1
            bash scripts/emit.sh stuck "commit_refused" \
                "close-out commit refused: $(grep -m1 -E 'BLOCKED|leaks found|ERROR|error' <<< "$COMMIT_OUTPUT" | head -c 200)" 2>/dev/null || true
        fi
    }
fi

# PUSH_OK (2026-06-18): the session_end / proved events fire on a successful
# LOCAL commit (COMMIT_OK), which announces durability the iteration may not
# have. Capture whether the push actually reached the remote so the recap can
# say so — the loud success event should not imply off-machine durability that
# a failed push didn't deliver.
#
# Push target (SEC-7, audit 2026-11): the role is never defaulted to
# integrator. Inside the autonomous loop in branch mode (the default, see
# loop_publish_mode in _session-lib.sh) the commit goes to the loop's review
# branch and session-loop.sh opens the pull request. Pushing main needs an
# explicit PHYSPROOF_COORDINATION_ROLE=integrator.
PUSH_OK=0
PUSH_MAIN=0
if [ "$COMMIT_OK" -eq 1 ]; then
    if loop_publishes_branch; then
        LOOP_REVIEW_BRANCH=$(loop_review_branch)
        if git push origin "HEAD:refs/heads/$LOOP_REVIEW_BRANCH" 2>&1; then
            echo "  origin: pushed $(git rev-parse --short HEAD) to $LOOP_REVIEW_BRANCH (review branch)"
            emit_pipeline "phase_d" "end: pushed $(git rev-parse --short HEAD) to $LOOP_REVIEW_BRANCH"
            PUSH_OK=1
        else
            echo "  origin: push to $LOOP_REVIEW_BRANCH failed"
        fi
    elif is_integrator; then
        if git push origin main 2>&1; then
            echo "  origin: pushed ($(git rev-parse --short HEAD))"
            emit_pipeline "phase_d" "end: pushed $(git rev-parse --short HEAD) to origin"
            PUSH_OK=1
            PUSH_MAIN=1
        else
            echo "  origin: push failed"
        fi
    else
        echo "  Not pushed: pushing main needs PHYSPROOF_COORDINATION_ROLE=integrator."
        echo "  Push a branch and open a pull request, or export the role if you are the"
        echo "  designated integrator (docs/COORDINATION.md)."
    fi
else
    echo "  !! Skipping push — commit failed"
fi

# ══════════════════════════════════════════════════════════════════════
# PHASE E: Sync + emit rich session recap
#
# The session_end event should tell a STORY — what was achieved, what
# was discovered, what the key insight was. Observers watching the live
# dashboard should feel the session's impact.
#
# Gated on Phase D: only emit if commit succeeded (or nothing to commit).
# ══════════════════════════════════════════════════════════════════════
if [ "$COMMIT_OK" -eq 0 ]; then
    echo "-> Phase E: SKIPPED (commit failed — not emitting session_end)"
else
echo "-> Phase E: Syncing + emitting..."

# BEGIN assigned-session recap identity
SID="$CURRENT_SID"
# END assigned-session recap identity

# Build a rich session recap message for the live feed
SESSION_RECAP=$(python3 scripts/session_helpers.py session-recap \
    --new-proofs "$NEW_PROOFS" --done "$DONE" --total "$TOTAL" 2>/dev/null || echo "$MSG")

# Parallel: dashboard sync, SourceHut sync, session recap emit, usage stats
# The build status is not passed in: push-dashboard.sh derives it from disk
# evidence at payload time with scripts/_build_status.py (s920 P3), which is
# also after Phase B's generate-guards.py may have touched .lean files.
# Phase E tells "this push shipped" from its own record, not from a scan of
# its output (memory output_scan_fails_open): push-dashboard.sh rewrites
# .dashboard-last-sync.json only after HTTP 200 and writes that publish's nonce
# to DASHBOARD_RECORD_NONCE_OUT. Comparing the two nonces (not file times)
# keeps a record written meanwhile by an autosync push, which this push may
# have waited for on .dashboard-publish.lock, from being taken for this one.
rm -f "$TMPDIR_END/dashboard-sync.nonce"
(
    DASHBOARD_RECORD_NONCE_OUT="$TMPDIR_END/dashboard-sync.nonce" \
        SKIP_BUILD=1 SKIP_BRIDGE=1 bash scripts/push-dashboard.sh 2>&1  # SKIP_BRIDGE: already bridged in Phase A
) > "$TMPDIR_END/dashboard-sync" &
PID_DASH=$!

(
    # The mirror follows main, so it moves only when this run pushed main as
    # the explicit integrator (the P-land pre-push hook refuses a push to
    # refs/heads/main on ANY remote without that role).
    if [ "$PUSH_MAIN" -eq 1 ]; then
        bash scripts/sync-sourcehut.sh 2>&1
    else
        echo "skipped (main was not pushed by an explicit integrator)"
    fi
) > "$TMPDIR_END/sourcehut-sync" &
PID_SRHT=$!

# Tag the recap with durability (2026-06-18): a non-durable close (committed
# locally but not pushed to the remote) is marked in the SAME event that
# announces success, not only in a separate transient push-fail echo.
DURABILITY_TAG=$([ "${PUSH_OK:-0}" -eq 1 ] && echo "" || echo " · ⚠ UNPUSHED (local only)")
bash scripts/emit.sh session_end "$SID" "${SESSION_RECAP}${DURABILITY_TAG}" 2>/dev/null &
PID_EMIT_END=$!

# Universe metrics ship inside the push above (refresh-dashboard-metrics.sh
# computes them with --local). The standalone POST that used to run here was a
# second, unordered writer of KV universe-metrics that also wrote when the
# push aborted (s920 L1), so it is gone.

bash scripts/emit.sh --stats &
PID_EMIT_STATS=$!

# Retrospective learning loop: record session predictions vs outcomes
(
    python3 scripts/retrospective.py --session "$SID" 2>&1
) > "$TMPDIR_END/retrospective" &
PID_RETRO=$!

# If proofs were made, emit individual proved events for the feed
if [ "$NEW_PROOFS" -gt 0 ]; then
    python3 -c "
import sys, os, glob, subprocess
sys.path.insert(0, os.path.join(os.getcwd(), 'scripts'))
from journal_utils import extract_proved_names, journal_sort_key

journals = sorted(glob.glob('JOURNAL/session-*.md'), key=journal_sort_key, reverse=True)
if not journals:
    exit()
with open(journals[0]) as f:
    content = f.read()

names = extract_proved_names(content)
emit = os.path.join(os.getcwd(), 'scripts', 'emit.sh')
for name in names:
    msg = f'{name} proved'
    subprocess.run([emit, 'proved', name, msg],
                  timeout=5, capture_output=True)
" 2>/dev/null || true &
PID_EMIT_PROOFS=$!
fi

# Wait for network operations
DASH_RC=0
wait $PID_DASH || DASH_RC=$?
DASH_SHIPPED=false
DASH_SUPERSEDED=false
DASH_NONCE=$(head -1 "$TMPDIR_END/dashboard-sync.nonce" 2>/dev/null | tr -d '[:space:]' || true)
if [ -n "$DASH_NONCE" ]; then
    if python3 -c '
import json, sys
sys.exit(0 if json.load(open(".dashboard-last-sync.json")).get("nonce") == sys.argv[1] else 1)
' "$DASH_NONCE" 2>/dev/null; then
        DASH_SHIPPED=true
    else
        # This push got HTTP 200 and wrote its nonce, but another publish has
        # replaced the record since; the full check would judge that one.
        DASH_SUPERSEDED=true
    fi
fi

wait $PID_SRHT       || echo "  (SourceHut sync failed)"
wait $PID_EMIT_END   || true
wait $PID_EMIT_STATS || true
[ -n "${PID_EMIT_PROOFS:-}" ] && wait $PID_EMIT_PROOFS 2>/dev/null || true

# s920 L3: full-tier freshness check of what this push shipped. It starts only
# after the jobs above have finished, because the checker fails closed (exit 2)
# when a tracked store changes under it, and `emit.sh --stats` writes one.
# Loud, never fatal: make end has already committed. No --url: the checker
# reads PHYSPROOF_DASH_URL from .env itself (env_file_url). When .env sets it,
# the push used that value (it sources .env over the environment), so the
# variable is dropped here and a different value in this shell cannot point
# the check at another site. This script never loads .env, so the sync key is
# never in its environment.
PID_FRESH=""
if [ "$DASH_SHIPPED" = true ] && [ -f scripts/check-dashboard-freshness.py ]; then
    FRESH_ENV=(env)
    if grep -Eq '^[[:space:]]*(export[[:space:]]+)?PHYSPROOF_DASH_URL[[:space:]]*=' .env 2>/dev/null; then
        FRESH_ENV=(env -u PHYSPROOF_DASH_URL)
    fi
    (
        "${FRESH_ENV[@]}" python3 scripts/check-dashboard-freshness.py --tier full --root "$PWD" 2>&1
    ) > "$TMPDIR_END/dashboard-freshness" &
    PID_FRESH=$!
fi
[ -n "${PID_RETRO:-}" ] && wait $PID_RETRO 2>/dev/null || true

# Report Phase E
DASH_OUTPUT=$(cat "$TMPDIR_END/dashboard-sync" 2>/dev/null || echo "")
# s920 L3: the verdict comes from the push's exit status and its own record,
# not from grepping its output.
if [ "$DASH_SHIPPED" = true ] && [ "$DASH_RC" -eq 0 ]; then
    echo "  Dashboard: synced"
elif [ "$DASH_SHIPPED" = true ]; then
    echo "  Dashboard: ❌ synced but NOT verified live (push-dashboard.sh exit $DASH_RC):"
    echo "$DASH_OUTPUT" | grep -E '❌|⚠⚠' | head -5 | sed 's/^/     /' || true
elif [ "$DASH_SUPERSEDED" = true ]; then
    echo "  Dashboard: ⚠ synced (push-dashboard.sh exit $DASH_RC), but a later publish has replaced its record; this push was not checked here (run make dashboard-freshness)"
elif [ "$DASH_RC" -eq 0 ]; then
    echo "  Dashboard: ⚠ not synced, or not recorded (push-dashboard.sh exit 0 but no record of this push in .dashboard-last-sync.json):"
    echo "$DASH_OUTPUT" | grep -E '⚠|Skipping' | head -3 | sed 's/^/     /' || true
else
    echo "  Dashboard: ❌ NOT synced (push-dashboard.sh exit $DASH_RC):"
    echo "$DASH_OUTPUT" | grep -E '❌|ERROR|⚠' | head -5 | sed 's/^/     /' || true
fi

# s920 L3: the full-tier freshness verdict. On failure print the table, emit
# one pipeline_step naming the failing stats, keep .dashboard-freshness.json.
if [ -n "$PID_FRESH" ]; then
    FRESH_RC=0
    wait "$PID_FRESH" || FRESH_RC=$?
    FRESH_OUTPUT=$(cat "$TMPDIR_END/dashboard-freshness" 2>/dev/null || echo "")
    case "$FRESH_RC" in
        0) echo "  Dashboard freshness: OK (live = shipped = fresh for every header stat)" ;;
        3) echo "  Dashboard freshness: ⚠ INCONCLUSIVE (the tree moved or a build is running; see .dashboard-freshness.json)" ;;
        *)
            if [ "$FRESH_RC" -eq 2 ]; then
                echo "  Dashboard freshness: ❌ INSTRUMENT FAILURE (exit 2); the header was not verified:"
            else
                echo "  Dashboard freshness: ❌ FAILED (exit $FRESH_RC); the live header differs from a fresh derivation:"
            fi
            echo "$FRESH_OUTPUT" | sed 's/^/     /'
            FRESH_FAILING=$(python3 -c '
import json, sys
try:
    report = json.load(open(".dashboard-freshness.json"))
except Exception:
    sys.exit(0)
rows = report.get("rows") or report.get("stats") or report.get("results") or []
if isinstance(rows, dict):
    rows = [dict(v, stat=k) if isinstance(v, dict) else {"stat": k, "verdict": v} for k, v in rows.items()]
bad = []
for row in rows if isinstance(rows, list) else []:
    if isinstance(row, dict) and str(row.get("verdict", "OK")).split()[0].upper() not in ("OK", "INCONCLUSIVE"):
        bad.append("%s=%s" % (row.get("stat") or row.get("name") or "?", str(row.get("verdict")).split()[0]))
print(", ".join(bad)[:400])
' 2>/dev/null || true)
            echo "     (kept .dashboard-freshness.json)"
            bash scripts/emit.sh pipeline_step "dashboard_freshness_fail" \
                "session ${CURRENT_SID}: post-publish freshness check exit ${FRESH_RC}: ${FRESH_FAILING:-see .dashboard-freshness.json}" 2>/dev/null || true
            ;;
    esac
elif [ "$DASH_SHIPPED" = true ]; then
    echo "  Dashboard freshness: ⚠ NOT CHECKED (scripts/check-dashboard-freshness.py is not installed)"
fi
# Report journal push status separately (journals are critical — don't silently swallow failures)
if grep -q "Pushed.*session journals" <<< "$DASH_OUTPUT"; then
    JOURNAL_LINE=$(echo "$DASH_OUTPUT" | grep "Pushed.*session journals")
    echo "  Journals: $JOURNAL_LINE"
elif echo "$DASH_OUTPUT" | grep -q "Skipping journal push"; then
    echo "  Journals: ⚠ SKIPPED (SKIP_JOURNALS was set — should not happen in make end)"
elif echo "$DASH_OUTPUT" | grep -q "DASH_URL.*not set\|SYNC_KEY.*not set"; then
    echo "  Journals: ❌ SKIPPED (missing PHYSPROOF_DASH_URL or PHYSPROOF_SYNC_KEY in .env)"
elif echo "$DASH_OUTPUT" | grep -q "journal.*failed\|Chunk.*failed"; then
    echo "  Journals: ❌ PUSH FAILED — $(echo "$DASH_OUTPUT" | grep -i 'fail' | head -1)"
else
    echo "  Journals: ⚠ status unknown (check: bash scripts/push-dashboard.sh)"
fi

SRHT_OUTPUT=$(cat "$TMPDIR_END/sourcehut-sync" 2>/dev/null || echo "")
if echo "$SRHT_OUTPUT" | grep -q "synced\|up to date"; then
    echo "  SourceHut: synced"
else
    echo "  SourceHut: $(echo "$SRHT_OUTPUT" | tail -1)"
fi

echo "  Live feed: $SESSION_RECAP"

# ── Dashboard-source deploy warning (prop-2026-08-30-004, option (a), s891) ──
# Phase E's sync is push-dashboard.sh, which is a DATA sync (SKIP_BUILD=1). It
# does not rebuild or upload the dashboard JS. Meanwhile step 8a above rewrites
# dashboard/src/html/glossary.js (AUTO-STATE refill) and Phase D commits it — so
# a session whose counts changed ships a corrected SOURCE file to git while the
# live /glossary keeps serving the previously built bundle. Measured at the s889
# close-out: live 235 experiments / 68 files / 231 pass / 4 fail against a true
# 282 / 76 / 277 / 5, a 47-experiment lag on a public page, until `make deploy`
# was run by hand.
#
# The proposal's predicate was `git diff --cached`; that is empty here because
# Phase D has already committed. The commit that just landed is the right
# subject, so this reads HEAD — but only when HEAD moved in Phase D
# (PRE_COMMIT_HEAD != HEAD). "nothing to commit" also sets COMMIT_OK=1, and
# then HEAD is an older commit, possibly another session's; s903 found the
# s891 form re-warned about it on every idle close-out.
#
# Scope limit, stated rather than silently held: this fires only when the commit
# SUCCEEDED (the whole block is inside the COMMIT_OK gate). A phantom/vacuous/
# integrity skip leaves the same staleness on the page, but those paths already
# print their own loud box and the skip is the bigger finding.
#
# Exercised by tests/end-session-deploy-notice.sh, which sed-extracts the
# marked block below and runs it in a throwaway repo — keep the markers.
# BEGIN deploy-notice block (s903)
DASH_SRC_FILES=""
if [ "${PRE_COMMIT_HEAD:-}" != "$(git rev-parse HEAD 2>/dev/null || true)" ]; then
    DASH_SRC_FILES=$({ git diff-tree --no-commit-id --name-only -r HEAD -- dashboard/src 2>/dev/null || true; } | { grep . || true; })
fi
if [ -n "$DASH_SRC_FILES" ]; then
    DASH_SRC_CHANGED=$(printf '%s\n' "$DASH_SRC_FILES" | { grep -c . || true; })
    if [ -f .session-loop-state.json ] && [ "${PHYSPROOF_LOOP_PUBLISH:-branch}" = "main" ]; then
        # Legacy loop main mode (s615 directive): loop_publish runs
        # `make deploy` immediately after end-session.sh returns. Note it,
        # do not alarm.
        echo "  Deploy:    $DASH_SRC_CHANGED dashboard/src file(s) in this commit — loop_publish will deploy"
    elif [ -f .session-loop-state.json ]; then
        # Loop branch mode (SEC-7 default): the commit goes to a review
        # branch and pull request; the integrator deploys after merge.
        echo "  Deploy:    $DASH_SRC_CHANGED dashboard/src file(s) in this commit — deploy after the loop pull request merges"
    else
        echo ""
        echo "  ════════════════════════════════════════════════════════════"
        echo "  ⚠  DASHBOARD SOURCE COMMITTED BUT NOT DEPLOYED"
        echo "  ════════════════════════════════════════════════════════════"
        printf '%s\n' "$DASH_SRC_FILES" | sed 's/^/       /'
        echo ""
        echo "     Phase E synced DATA only. The live page still serves the"
        echo "     previously built bundle. To publish these changes:"
        echo ""
        echo "         make deploy"
        echo ""
        echo "  ════════════════════════════════════════════════════════════"
        echo ""
        bash scripts/emit.sh pipeline_step "deploy_needed" "close-out committed $DASH_SRC_CHANGED dashboard/src file(s) ($(printf '%s' "$DASH_SRC_FILES" | tr '\n' ' ')) but Phase E syncs data only — run make deploy or the live page keeps serving the previous build" 2>/dev/null || true
    fi
fi
# END deploy-notice block (s903)

if ! sysmetrics_stop; then
    echo "ERROR: daemon shutdown incomplete after earlier closeout phases; PID records retained for review." >&2
    exit 1
fi

fi  # end COMMIT_OK gate for Phase E

# ── Off-site backup (audit 2026-06-10 H-3/H-4) ──────────────────────
# Light tier: memory + plans corpus → private rclone remote. Runs outside
# the COMMIT_OK gate — memory files change even on skipped-commit cycles.
# Non-core by design: warn LOUDLY on failure but never block session end.
# Full repo bundles: backup-offsite.sh --auto/--full (docs/DISASTER-RECOVERY.md).
if OFFSITE_OUT=$(timeout 180 bash scripts/backup-offsite.sh --light 2>&1); then
    echo "  Off-site: $(echo "$OFFSITE_OUT" | tail -1)"
else
    echo "  ⚠ OFF-SITE BACKUP FAILED (non-blocking) — memory/plans have no fresh off-machine copy"
    echo "$OFFSITE_OUT" | tail -3 | sed 's/^/    /'
    echo "    Re-run manually: bash scripts/backup-offsite.sh --light"
    bash scripts/emit.sh pipeline_step "offsite_backup" \
        "off-site light backup FAILED at session end — run scripts/backup-offsite.sh --light" 2>/dev/null || true
fi

# ══════════════════════════════════════════════════════════════════════
# SUMMARY
# ══════════════════════════════════════════════════════════════════════
END_TIME=$(date +%s)
ELAPSED=$((END_TIME - START_TIME))

# Write loop state for warm-start optimization (skip if SID extraction failed)
if [ "$SID" != "?" ]; then
write_loop_state "$SID" "$([ "$PHASE_FAILURES" -eq 0 ] && echo true || echo false)" \
    "$(python3 -c "import json; print(json.load(open('.session-loop-state.json')).get('loop_iteration',0))" 2>/dev/null || echo 0)"
else
    echo "WARNING: skipping loop state write — SID is '?'" >&2
fi

# Skip the "complete" emit when SID is "?" (Phase E was skipped — vacuous
# or phantom cycle). The session didn't really complete in any meaningful
# sense; suppressing the emit keeps the audit log honest and the feed quiet.
if [ "$SID" != "?" ]; then
    emit_pipeline "complete" "session $SID complete: $PROOF_DELTA_STR proofs, $DONE done, ${ELAPSED}s"
fi

# s611: nudge the heartbeat→memory promotion (the reflection feedback loop).
# Heartbeats are write-only to the dashboard; a durable operational lesson
# only reaches the next session if it also lands in memory/ or a Nature koan.
echo ""
echo "→ Close-out reminder: did a heartbeat this session name a DURABLE lesson"
echo "  (a recurring trap / reflex / gotcha)? Promote it to memory/ or a koan —"
echo "  see the koan-backlog line in the briefing's heartbeat section."

echo ""
echo "+==========================================+"
echo "|   Session $SID Complete    (${ELAPSED}s)          |"
echo "+==========================================+"
echo "|                                          |"
if [ "$NEW_PROOFS" -gt 0 ]; then
echo "|   Proved: $(printf '%-30s' "$NEW_PROOFS new this session")|"
fi
echo "|   Done:   $(printf '%-30s' "$DONE (of $((TOTAL + DONE)))")|"
echo "|   Open:   $(printf '%-30s' "$TOTAL remaining")|"
echo "|   Ready:  $(printf '%-30s' "$READY for next session")|"
# `paste -sd+` without a file operand is a GNU extension; BSD paste prints its
# usage and exits non-zero, so this whole pipeline fell to the `|| echo 0`
# fallback on macOS and the box has been showing "Weak: 0" unconditionally here
# (s904; the seventh GNU-ism in the docs/GOTCHAS.md PhysProof-6 family). The
# explicit `-` reads stdin on both.
WEAK_AXIOMS=$(grep -rc '@\[nolint.*barePropField' PhysProof/ --include="*.lean" --exclude=Linter.lean 2>/dev/null | grep -v ':0$' | cut -d: -f2 | paste -sd+ - | bc 2>/dev/null || echo "0")
echo "|   Weak:   $(printf '%-30s' "$WEAK_AXIOMS bare-Prop structures")|"
if [ "$INTEGRITY_WARNINGS" -gt 0 ]; then
echo "|                                          |"
echo "|   ⚠ $INTEGRITY_WARNINGS integrity warning(s)               |"
fi
if [ "$PHASE_FAILURES" -gt 0 ]; then
echo "|                                          |"
echo "|   !! $PHASE_FAILURES core integrity step(s) failed      |"
fi
echo "|                                          |"
echo "+==========================================+"

# Exit with failure if core integrity steps failed OR a truth-critical block
# skipped the commit. Fail-closed (2026-06-18): the autonomous loop's
# `if ! bash scripts/end-session.sh --warm` guard must FIRE on an integrity /
# missing-SVG block, not publish a stale HEAD and advance the iteration as
# "clean". The block branches set COMMIT_OK=0 but previously left the exit code
# at 0 (only PHASE_FAILURES gated it), so the loop silently swallowed the block
# — exactly the failure the 2026-06-10 fail-closed audit claimed to have fixed
# (it fixed a *crashing* end-session, not a *deliberately-blocking* one).
# VACUOUS / PHANTOM stay exit-0: those are benign expected skips the loop's
# phantom-reuse + empty-cycle handling already accounts for.
if [ "$PHASE_FAILURES" -gt 0 ] || [ "${INTEGRITY_BLOCK:-0}" -eq 1 ] || [ "${SVG_MISSING_BLOCK:-0}" -eq 1 ] \
   || [ "${COMMIT_BLOCK:-0}" -eq 1 ]; then
    exit 1
fi
