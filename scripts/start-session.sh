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

. "$(dirname "$0")/_session-lib.sh"
require_canonical_lifecycle "make session" || exit 1
cd "$PROJECT_DIR"

# Keep prior failed-start evidence visible to the composer until this run
# succeeds. Creating the marker at entry makes a healthy startup diagnose
# itself as a previous failure. EXIT covers explicit failures (such as the
# sorry scanner gate) as well as commands stopped by errexit.
TMPDIR_SESSION=""
session_start_exit() {
    local status="$1" line="$2"
    if [ "$status" -ne 0 ]; then
        printf 'session=%s exit=%s line=%s time=%s\n' \
            "${SESSION_ID:-?}" "$status" "$line" "$(date -Is)" \
            >> "$PROJECT_DIR/.session-start-incomplete" || true
    else
        rm -f "$PROJECT_DIR/.session-start-incomplete" 2>/dev/null || true
    fi
    if [ -n "$TMPDIR_SESSION" ]; then
        rm -rf -- "$TMPDIR_SESSION" || true
    fi
    return "$status"
}
trap 'session_start_exit "$?" "$LINENO"' EXIT

# Parse flags
WARM_START=false
if [ "${1:-}" = "--warm" ]; then
    WARM_START=true
    # Check if warm start is valid (loop state exists and is fresh)
    if read_loop_state 2>/dev/null && [ "$LOOP_BUILD_CLEAN" = true ] \
       && [ "${LOOP_AGE_S:-9999}" -lt 300 ] \
       && ! check_lean_changes .session-scan-stamp; then
        echo "(warm start — skipping redundant checks)"
    else
        WARM_START=false  # state too old, fall back to cold
    fi
fi

mkdir -p JOURNAL

# ── Tracked git hooks (audit 2026-06-10 #20) ──────────────────────────
# Re-assert core.hooksPath so the gitleaks/bound-widening/sorry-db guards
# survive re-clones — the hook bodies live in tracked .githooks/, not
# untracked .git/hooks. Idempotent; relative path also covers worktrees.
if [ -d .githooks ] && [ "$(git config core.hooksPath 2>/dev/null || true)" != ".githooks" ]; then
    git config core.hooksPath .githooks
fi

# ── Temp file cleanup ─────────────────────────────────────────────────
TMPDIR_SESSION=$(umask 077 && mktemp -d /tmp/physproof-session-XXXXXX)

# ── Foreign-lean snapshot (prop-2026-08-05-003, approved 2026-08-06) ──
# Record every ALREADY-DIRTY tracked .lean file with its content hash.
# At close-out, git_add_tracked treats a dirty .lean whose hash is
# UNCHANGED since this snapshot as another session's in-flight work and
# refuses to stage it — end-session's blanket staging absorbed a parallel
# session's .lean files in two consecutive sessions (s787 16452da21,
# s788 9f9462ee6), corrupting attribution. A file this session later
# edits gets a new hash and stages normally.
{
    git diff --name-only -- '*.lean' 2>/dev/null | while IFS= read -r f; do
        [ -f "$f" ] && printf '%s\t%s\n' "$(sha256sum "$f" | cut -d' ' -f1)" "$f"
    done
} > .session-lean-snapshot 2>/dev/null || true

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
    # Did the previous session do real work? git is the reliable signal:
    # a loop iteration commits its work — including sorry-free lemma
    # additions that close no `.sorry-db` sorry — while a true phantom
    # (the 237/245 pattern) commits nothing. Count commits newer than the
    # previous journal's mtime.
    #
    # Until the 2026-05-20 audit this instead grepped the journal *markdown*
    # for activity-log-formatted `proved` lines (`PROVED_AT_JOURNAL_WRITE`) —
    # a value that is structurally always 0, since journals are prose. The
    # guard therefore reused the session number whenever activity.log
    # momentarily held 0 `proved` events, so an autonomous loop iteration
    # that landed only sorry-free lemmas was misread as a phantom and had
    # its number reused — orphaning that iteration's session SVG.
    # Prefer an exact sha-range boundary (2026-06-18): .session-head-sha records
    # HEAD at the PREVIOUS session's start, so `<that sha>..HEAD` counts exactly
    # the commits the previous session made — immune to the 1s
    # commit-ct-vs-journal-mtime race the awk heuristic had (a real committed
    # iteration whose journal mtime >= the commit's author-timestamp read as 0
    # commits-since and got its number wrongly reused). Fall back to the mtime
    # heuristic only when no recorded sha exists (first run / fresh clone).
    PREV_HEAD_SHA=$(cat .session-head-sha 2>/dev/null | grep -E '^[0-9a-f]{7,40}$' | head -1 || echo "")
    if [ -n "$PREV_HEAD_SHA" ] && git cat-file -e "$PREV_HEAD_SHA" 2>/dev/null; then
        # On error treat as "committed" (echo 1) — the safe direction is to NOT
        # reuse the number, so a real iteration never loses its slot.
        COMMITS_SINCE_JOURNAL=$(git rev-list --count "${PREV_HEAD_SHA}..HEAD" 2>/dev/null || echo 1)
    else
        PREV_JOURNAL_MTIME=$(stat -c%Y "$PREV_JOURNAL" 2>/dev/null || echo 0)
        COMMITS_SINCE_JOURNAL=$(git log --format=%ct 2>/dev/null \
            | awk -v t="$PREV_JOURNAL_MTIME" 'BEGIN{n=0} $1>t{n++} END{print n}')
    fi
    if [ "$JOURNAL_AGE" -lt 600 ] && [ "${COMMITS_SINCE_JOURNAL:-0}" -eq 0 ]; then
        echo "  ⚠ Phantom-session guard: previous session $PREV_NUM is a fresh auto-stub (age: ${JOURNAL_AGE}s, 0 commits since). Reusing session number $PREV_NUM."
        SESSION_NUM=$PREV_NUM
        # Emit so the dashboard records the reuse
        bash scripts/emit.sh pipeline_step "session_$(printf '%03d' "$PREV_NUM")" "phantom-guard: reusing session $PREV_NUM (fresh stub, ${JOURNAL_AGE}s old, 0 commits since)" 2>/dev/null || true
    fi
fi

SESSION_ID=$(printf '%03d' $SESSION_NUM)
SESSION_FILE="JOURNAL/session-${SESSION_ID}.md"
START_TIME=$(date +%s)

# Shared Claude Fable/Codex continuity contract (s916). This reads the previous
# capsule and leaves missing legacy/current evidence visible; it authors nothing.
export PHYSPROOF_SESSION_ID="$SESSION_NUM"
python3 scripts/session_helpers.py continuity-check --session "$SESSION_NUM" --phase open

# ── Bug E gap detector (session 498, journal audit 2026-05-26) ─────────
# Detect missing journals in the session-number sequence. Bug E (per
# META/journal-audit-2026-05-26.md) is the failure mode where the counter
# advances past a session number whose journal was never created
# (end-session.sh interrupted before journal write). Non-blocking — just
# emits a warning event so the dashboard / journal-quality scanner can
# surface the gap. The R2 banner-annotation pass (sessions 471-473)
# created placeholders for any current gaps; this detector catches new
# gaps as they appear.
GAP_LIST=$(python3 -c "
import os, re
nums = []
for fn in sorted(os.listdir('JOURNAL')):
    m = re.match(r'session-(\d+)\.md$', fn)
    if m:
        nums.append(int(m.group(1)))
if nums:
    expected = set(range(min(nums), max(nums) + 1))
    actual = set(nums)
    missing = sorted(expected - actual)
    if missing:
        print(','.join(str(n) for n in missing[:8]))
" 2>/dev/null)
if [ -n "${GAP_LIST:-}" ]; then
    echo "  ⚠ Session-number gaps detected: $GAP_LIST"
    echo "    (run 'python3 scripts/annotate-corrupt-stubs.py' to create"
    echo "     placeholders; see META/journal-audit-2026-05-26.md § Bug E)"
    # s713 RSI fix: emit only gaps NOT already alarmed. The detector fired the
    # identical 'missing journal numbers: 499..506' stuck event 82 times across
    # s633-s712 (a known permanent gap — phantom stubs deleted in c60b85603),
    # which emission-compliance.py had to classify as watchdog-impostor noise.
    # A durable baseline (.state/known-journal-gaps, git-tracked) makes the
    # alarm what it was designed to be: a NEW-gap detector. Console warning
    # above still prints every session; only the live-feed event dedups.
    NEW_GAPS=$(python3 - "$GAP_LIST" .state/known-journal-gaps <<'PYGAPS' 2>/dev/null
import os, sys
gaps = set(x for x in sys.argv[1].split(',') if x.strip())
path = sys.argv[2]
known = set()
if os.path.exists(path):
    known = set(x.strip() for x in open(path) if x.strip())
new = sorted(gaps - known, key=int)
os.makedirs(os.path.dirname(path), exist_ok=True)
with open(path, 'w') as f:
    f.write('\n'.join(sorted(known | gaps, key=int)) + '\n')
print(','.join(new))
PYGAPS
)
    if [ -n "${NEW_GAPS:-}" ]; then
        bash scripts/emit.sh stuck "session_gap_detector" \
            "missing journal numbers (new since last check): $NEW_GAPS" 2>/dev/null || true
    fi
fi

# Persist session number so subprocesses (mark-briefing-ingested.sh,
# auto-emit-thinking.py, emit-honesty-events.sh) resolve it without
# re-grepping JOURNAL/. The old fallback `date +%y%m%d` produced ghost
# ids like `session_260422` that polluted cross-session analytics.
printf '%s\n' "$SESSION_NUM" > .session-number

# Record HEAD at session start (2026-06-18) so the NEXT session's phantom guard
# can count exactly the commits THIS session makes (sha-range, not a timestamp
# heuristic). Written after the phantom guard above has already consumed the
# prior value.
git rev-parse HEAD > .session-head-sha 2>/dev/null || true

# Emit session_start so analytics can bound this session's events in the
# activity log without having to infer from briefing targets. Firing this
# before the heavy build step keeps the boundary timestamp close to the
# actual session start.
bash scripts/emit.sh session_start "session_${SESSION_NUM}" "session ${SESSION_ID} starting" 2>/dev/null || true

# AXLE (Axiom Lean Engine) readiness pulse — surface on the live feed whether the
# advisory 2nd oracle is available this session (lifecycle/Build lens; real AXLE
# proof-results emit later as cognitive events). Fail-soft; never gates startup.
if python3 -c "import sys; sys.path.insert(0,'scripts'); import axle; sys.exit(0 if axle.is_enabled() else 1)" 2>/dev/null; then
    bash scripts/emit.sh pipeline_step "axle:session/${SESSION_NUM}" \
        "AXLE advisory oracle ACTIVE — disprove pre-flight + sorry2lemma available (local build stays the gate)" 2>/dev/null || true
fi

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

# ── Step 0c: Autonomous governance opening (session 310+) ──
# See AUTONOMY.md + docs/AUTONOMOUS-GOVERNANCE.md. Produces state files
# consumed by compose-briefing.py: .temporal-state.json, .governance-state
# snapshot, proposal queue, heartbeat signals. Parallel — <5s total.
echo "-> [0c/10] Governance opening (temporal + state + proposals + heartbeats)..."
GOV_OPEN_FAILURES=0
bash scripts/temporal-check.sh > "$TMPDIR_SESSION/temporal-open.log" 2>&1 &
GOV_PID_TEMP=$!
python3 scripts/proposal-queue.py list > "$TMPDIR_SESSION/proposal-queue-open.log" 2>&1 &
GOV_PID_PROP=$!
python3 scripts/extract-heartbeat-signals.py > "$TMPDIR_SESSION/heartbeat-signals-open.log" 2>&1 &
GOV_PID_HB=$!
for gov_pid in "$GOV_PID_TEMP" "$GOV_PID_PROP" "$GOV_PID_HB"; do
    wait "$gov_pid" || GOV_OPEN_FAILURES=$((GOV_OPEN_FAILURES + 1))
done
# The state reader runs only when its current producers succeeded.
if [ "$GOV_OPEN_FAILURES" -eq 0 ]; then
    python3 scripts/governance-state.py > "$TMPDIR_SESSION/governance-state-open.log" 2>&1 \
        || GOV_OPEN_FAILURES=$((GOV_OPEN_FAILURES + 1))
fi
mkdir -p .state/cache
cp "$TMPDIR_SESSION/"*-open.log .state/cache/
if [ "$GOV_OPEN_FAILURES" -gt 0 ]; then
    printf '%s governance opening command(s) failed; see .state/cache/*-open.log\n' "$GOV_OPEN_FAILURES" > .governance-open-incomplete
    echo "   WARNING: governance opening unavailable; prior reports are stale (see .governance-open-incomplete)."
else
    rm -f .governance-open-incomplete
    PROP_OPEN=$(grep -cE '^\s+prop-.*\[.*OPEN' "$TMPDIR_SESSION/proposal-queue-open.log" 2>/dev/null || true)
    echo "   Temporal + state captured; proposals open: ${PROP_OPEN:-0}"
fi

# ── Step 0c+: Blocker re-derivation gate (s887, process-reform R4) ──
# Runs at SELECTION time, not only close-out: blocker records are inherited
# claims, and the one 32-attempt wall that fell (s796→s799) fell to
# re-reading a 116-session-stale record. Writes .blocker-reverify-report.json
# (pairs = proposal-touched names; unverified = records >= 20 sessions old).
# Advisory; consumed by compose-briefing.py. See docs/EFFORT-PROTOCOL.md.
python3 scripts/blocker-reverify-trigger.py --quiet > "$TMPDIR_SESSION/blocker-reverify-open.log" 2>&1 || true
REVERIFY_STALE=$(python3 -c "import json;print(len(json.load(open('.blocker-reverify-report.json')).get('unverified',[])))" 2>/dev/null || echo 0)
echo "   Blocker re-verify: ${REVERIFY_STALE:-0} UNVERIFIED record(s) (>=20 sessions old)"

# ── Step 0b: Freshness watchdog (quick, pre-build) ──
echo "-> [0/10] Freshness check..."
FRESHNESS_OUT=$(python3 scripts/freshness-watchdog.py --repair 2>/dev/null | tail -15 || echo "(freshness check unavailable)")
echo "   $(python3 scripts/freshness-watchdog.py --summary 2>/dev/null || echo '(unavailable)')"

# ── Step 0c: Doc self-heal + drift detection (s646 audit) ──
# Refill <!-- AUTO-STATE --> regions from live data, then count remaining
# numeric / session-count drift in the always-loaded docs. Non-blocking
# here; if drift is found, CLAUDE.md + README are regenerated right after
# the build below (once BUILD_STATUS is known), so every session BEGINS
# with an accurate self-description even when the previous close-out
# bypassed end-session.sh.
python3 scripts/update-doc-state.py 2>/dev/null | sed -n 's/^updated /   AUTO-STATE healed: /p' || true
DOC_DRIFT=$(python3 scripts/check-doc-freshness.py 2>/dev/null | grep -c "claimed " || true)
DOC_DRIFT=${DOC_DRIFT:-0}
echo "   Doc freshness: $([ "$DOC_DRIFT" -eq 0 ] && echo "fresh" || echo "${DOC_DRIFT} drift finding(s) — will self-heal after build")"

echo "-> [1/10] Building project..."

# BEGIN build-cache block (exercised by tests/test-root-module-lifecycle.py)
# Warm start: skip build if loop state says last build was clean and no build
# input changed. Both legs ask check_lean_changes (_session-lib.sh), whose input
# set is _build_status.py's and includes PhysProof.lean: this leg used to keep
# its own find over PhysProof/, lakefile.* and lean-toolchain, so pulling a
# root-only commit (an added import) skipped the build and the newly imported
# module was never compiled.
BUILD_CACHED=false
if $WARM_START && [ "$LOOP_BUILD_CLEAN" = "true" ] && ! check_lean_changes .build-clean-stamp; then
    BUILD_CACHED=true
    echo "   Warm start — build skipped (loop state: clean, no build-input changes)"
fi
if [ "$BUILD_CACHED" = false ] && [ -f .build-clean-stamp ] && ! check_lean_changes .build-clean-stamp; then
    BUILD_CACHED=true
    echo "   Build cache hit — no build-input changes since last clean build"
fi
# END build-cache block

if [ "$BUILD_CACHED" = false ]; then
    BUILD_EXIT=0
    BUILD_OUT=$(LAKE_NO_EMIT=1 bash scripts/lake-build.sh 2>&1) || BUILD_EXIT=$?
    ERRORS=$(echo "$BUILD_OUT" | grep -c "error:" 2>/dev/null || true)
    # s711: lake-build.sh exits 75 on lock timeout (nothing was built) and can
    # fail without any 'error:' token (OOM/toolchain/linker). Both used to be
    # reported CLEAN and stamped the cache. Treat them as unverified failures.
    if [ "$BUILD_EXIT" -eq 75 ]; then
        echo "   ⚠ Build UNAVAILABLE — lake lock timeout (exit 75); nothing was built"
        ERRORS=1
        BUILD_OUT="error: build unavailable — lake lock timeout (exit 75); no verdict for this tree"
    elif [ "$BUILD_EXIT" -ne 0 ] && [ "$ERRORS" -eq 0 ]; then
        echo "   ⚠ Build FAILED (exit $BUILD_EXIT) with no 'error:' markers — treating as broken"
        ERRORS=1
        BUILD_OUT="$BUILD_OUT
error: build failed with exit $BUILD_EXIT but no error: markers (OOM/toolchain/linker class)"
    fi
    BUILD_RETRIED=false
    if [ "$ERRORS" -gt 0 ] && [ "$BUILD_EXIT" -ne 75 ]; then
        # s711 stale-state guard: a failed first build can reflect stale .lake
        # state left by a crashed prior session (observed s711: the first build
        # replayed errors whose line numbers matched a pre-commit version of
        # CyclicUniverseTest.lean while the committed tree built clean). Retry
        # once before reporting — real errors survive the retry (only failing
        # modules re-elaborate); stale ones recover.
        echo "   First build reported $ERRORS error(s) — retrying once (stale-state guard)..."
        BUILD_RETRIED=true
        BUILD_EXIT=0
        BUILD_OUT=$(LAKE_NO_EMIT=1 bash scripts/lake-build.sh 2>&1) || BUILD_EXIT=$?
        ERRORS=$(echo "$BUILD_OUT" | grep -c "error:" 2>/dev/null || true)
        if [ "$BUILD_EXIT" -ne 0 ] && [ "$ERRORS" -eq 0 ]; then
            ERRORS=1
            BUILD_OUT="$BUILD_OUT
error: retry failed with exit $BUILD_EXIT but no error: markers"
        fi
        if [ "$ERRORS" -eq 0 ]; then
            echo "   Retry clean — first failure was stale build state (recovered)"
        fi
    fi
    BUILD_ERRORS=""
    if [ "$ERRORS" -gt 0 ]; then
        # Capture ALL build errors to a file; export only a capped excerpt.
        # s711: a refactor-wave build can produce a multi-hundred-KB error set;
        # exporting it whole into the env (MAX_ARG_STRLEN ~128KB per string)
        # would E2BIG-crash every composer helper exactly when the briefing
        # matters most. Full set lives in .last-build-errors.
        echo "$BUILD_OUT" | grep -B1 -A5 "error:" > .last-build-errors 2>/dev/null || true
        BUILD_ERRORS=$(head -c 65536 .last-build-errors 2>/dev/null || true)
    else
        # Clean build — touch the cache stamp (only a verified exit-0 build
        # with zero error: markers reaches this branch)
        touch .build-clean-stamp
        rm -f .last-build-errors 2>/dev/null || true
    fi
else
    ERRORS=0
    BUILD_ERRORS=""
    BUILD_OUT="(cached — skipped)"
fi
echo "   Build: $([ "$ERRORS" -eq 0 ] && echo "clean" || echo "$ERRORS errors")"
emit_pipeline "build" "session $SESSION_ID: $([ "$ERRORS" -eq 0 ] && echo 'build clean' || echo "$ERRORS build errors")"

# s646: if step 0c found drift in the always-loaded docs (a prior close-out
# bypassed end-session.sh), regenerate CLAUDE.md + README now that the build
# status is known — the session begins with accurate docs, not just a flag.
if [ "${DOC_DRIFT:-0}" -gt 0 ]; then
    if BUILD_STATUS="$([ "$ERRORS" -eq 0 ] && echo clean || echo "$ERRORS build errors")" \
        bash scripts/update-claude-context.sh >/dev/null 2>&1; then
        echo "   Doc freshness: CLAUDE.md + README regenerated (start-of-session self-heal)"
    else
        echo "   ⚠ Doc freshness: regeneration FAILED — run 'make doc-freshness' for detail"
    fi
fi

# ══════════════════════════════════════════════════════════════════════
# STEP 2: SORRY SCAN (fast, needed for stats + targets)
# ══════════════════════════════════════════════════════════════════════
echo "-> [2/10] Scanning sorry's..."
SORRY_SCAN_ERR=""
if ! bash scripts/sorry-scan.sh 2>.sorry-scan-errors; then
    SORRY_SCAN_ERR=$(cat .sorry-scan-errors 2>/dev/null || echo "unknown error")
    echo "ERROR: sorry scan failed; refusing a briefing from stale counts: $SORRY_SCAN_ERR" >&2
    exit 1
fi

# ══════════════════════════════════════════════════════════════════════
# STEP 3: STATS (from sorry-db, needed for briefing header + terminal)
# ══════════════════════════════════════════════════════════════════════
echo "-> [3/10] Computing stats..."
# NOTE (s855): this is `grep -c` summed over files, i.e. the number of
# LINES containing the substring "sorry" -- dominated by docstrings,
# assert_no_sorry guards and -- NOTE: prose. It is NOT the sorry-token
# count (33 = open + permanent) and NOT the occurrence count. Kept as a
# prose-growth tripwire; every consumer must label it for what it is.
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

# 4a. Audit scan (@audit tags → .audit-db) + orphan check (s850). The Makefile's
#     `audit: orphan-check` prerequisite never ran here (this calls the scanner
#     directly), so an un-imported module — whose assert_* guards never execute
#     in a full build — was invisible to `make session`. Fold the verdict into
#     audit.out; a non-allowlisted orphan prints a `!!` line the summary
#     classifies CRITICAL.
(
    audit_rc=0
    bash scripts/audit-scan.sh --stats 2>"$TMPDIR_SESSION/audit-errors" || audit_rc=$?
    echo ""
    if ! bash scripts/check-orphans.sh 2>>"$TMPDIR_SESSION/audit-errors"; then
        echo "!! ORPHANED MODULES: unreachable from PhysProof.lean — their guards never run in a full build (make orphan-check)"
        audit_rc=1
    fi
    exit "$audit_rc"
) > "$TMPDIR_SESSION/audit.out" &
PID_AUDIT=$!

# 4b. Vacuous scan
(
    python3 scripts/detect-vacuous.py --summary 2>/dev/null || { rc=$?; echo "(vacuous scan failed)"; exit $rc; }
) > "$TMPDIR_SESSION/vacuous.out" &
PID_VACUOUS=$!

# 4d. Axiom contagion (sorry'd defs used as values downstream)
(
    python3 scripts/axiom-contagion.py --summary 2>/dev/null || { rc=$?; echo "(contagion check failed)"; exit $rc; }
) > "$TMPDIR_SESSION/contagion.out" &
PID_CONTAGION=$!

# 4e. Dependency graph validation (cycles, dangling refs, transitive blocks)
(
    python3 scripts/validate-deps.py --summary 2>/dev/null || { rc=$?; echo "(dep validation failed)"; exit $rc; }
) > "$TMPDIR_SESSION/deps.out" &
PID_DEPS=$!

# 4f. Type signature drift (compare against previous session's snapshot)
(
    python3 scripts/signature-registry.py --summary 2>/dev/null || { rc=$?; echo "(signature check failed)"; exit $rc; }
) > "$TMPDIR_SESSION/sig-drift.out" &
PID_SIG_DRIFT=$!

# 4g. Sorry documentation + noncomputable creep audit
(
    python3 scripts/sorry-doc-audit.py --summary 2>/dev/null || { rc=$?; echo "(sorry doc audit failed)"; exit $rc; }
) > "$TMPDIR_SESSION/sorry-docs.out" &
PID_SORRY_DOCS=$!

# 4h. @[csimp] / compiler trust scan
(
    bash scripts/csimp-scan.sh --summary 2>/dev/null || { rc=$?; echo "(csimp scan failed)"; exit $rc; }
) > "$TMPDIR_SESSION/csimp.out" &
PID_CSIMP=$!

# 4j. Import hygiene
(
    bash scripts/check-imports.sh --summary 2>/dev/null || { rc=$?; echo "(import check failed)"; exit $rc; }
) > "$TMPDIR_SESSION/imports.out" &
PID_IMPORTS=$!

# 4k. Noncomputable audit (layer analysis + constructive opportunities)
(
    python3 scripts/noncomputable-audit.py --summary 2>/dev/null || { rc=$?; echo "(noncomputable audit failed)"; exit $rc; }
) > "$TMPDIR_SESSION/noncomputable.out" &
PID_NONCOMPUTABLE=$!

# 4l. Structure field audit (True placeholder fields in structures)
(
    python3 scripts/structure-field-audit.py --summary 2>/dev/null || { rc=$?; echo "(structure field audit failed)"; exit $rc; }
) > "$TMPDIR_SESSION/struct-fields.out" &
PID_STRUCT_FIELDS=$!

# 4m. Tautology audit (proofs that prove nothing meaningful)
(
    python3 scripts/tautology-audit.py --summary 2>/dev/null || { rc=$?; echo "(tautology audit failed)"; exit $rc; }
) > "$TMPDIR_SESSION/tautologies.out" &
PID_TAUTOLOGIES=$!

# 4n. Instance sorry audit (sorry'd typeclass instances — silent contagion)
(
    python3 scripts/instance-sorry-audit.py --summary 2>/dev/null || { rc=$?; echo "(instance sorry audit failed)"; exit $rc; }
) > "$TMPDIR_SESSION/instance-sorrys.out" &
PID_INSTANCE_SORRYS=$!

# 4o. Vacuous axiom audit (bare Prop fields in structures — no mathematical content)
(
    python3 scripts/vacuous-axiom-audit.py --summary 2>/dev/null || { rc=$?; echo "(vacuous axiom audit failed)"; exit $rc; }
) > "$TMPDIR_SESSION/vacuous-axioms.out" &
PID_VACUOUS_AXIOMS=$!

# 4o-bis. Mathlib gaps refresh (writes .mathlib-gaps.json — input to
# mathlib-blocker-inventory.py in the briefing). end-session.sh runs
# `--summary` which does NOT update the JSON, so without this hook the
# briefing's In-house build-queue inventory section reads stale gaps.
# Wired into wave 1 in s403 audit.
(
    python3 scripts/mathlib-gaps.py --json 2>/dev/null > /dev/null || { rc=$?; echo "(mathlib-gaps refresh failed)"; exit $rc; }
) > "$TMPDIR_SESSION/mathlib-gaps.out" &
PID_MATHLIB_GAPS=$!

# 4p. Citation lint (sorry REFERENCE documentation coverage)
(
    bash scripts/citation-lint.sh --summary 2>/dev/null || { rc=$?; echo "(citation lint failed)"; exit $rc; }
) > "$TMPDIR_SESSION/citation-lint.out" &
PID_CITATION_LINT=$!

# 4q. Dashboard YAML lint (validate @dashboard headers)
(
    bash scripts/dashboard-yaml-lint.sh --summary 2>/dev/null || { rc=$?; echo "(dashboard yaml lint failed)"; exit $rc; }
) > "$TMPDIR_SESSION/dashboard-yaml-lint.out" &
PID_DASHBOARD_YAML=$!

# 4r. Proof chain lint (verify DAG matches sorry-db)
(
    python3 scripts/proof-chain-lint.py --summary 2>/dev/null || { rc=$?; echo "(proof chain lint failed)"; exit $rc; }
) > "$TMPDIR_SESSION/proof-chain-lint.out" &
PID_PROOF_CHAIN=$!

# 4s. @[nolint] suppression audit (detect new suppressions)
(
    bash scripts/nolint-audit.sh --check 2>/dev/null || { rc=$?; echo "(nolint audit failed)"; exit $rc; }
) > "$TMPDIR_SESSION/nolint-audit.out" &
PID_NOLINT=$!

# 4i. #lint (Wave 3 — slowest check, start early so it overlaps everything)
(
    bash scripts/run-lint.sh --summary 2>/dev/null || { rc=$?; echo "(lint check failed)"; exit $rc; }
) > "$TMPDIR_SESSION/lint.out" &
PID_LINT=$!
fi  # end of: if ! $WARM_START (integrity checks)

# 5. Top targets (9) — runs in both cold and warm modes
(
    python3 scripts/next-target.py --top 9 2>/dev/null || { rc=$?; echo "(run sorry-scan first)"; exit $rc; }
) > "$TMPDIR_SESSION/targets.md" &
PID_TARGETS=$!

# 5b. Per-target knowledge bundles (accumulated learning from 186+ sessions)
(
    python3 scripts/target-knowledge.py --top 9 2>/dev/null || { rc=$?; echo "(target knowledge unavailable)"; exit $rc; }
) > "$TMPDIR_SESSION/target-knowledge.md" &
PID_KNOWLEDGE=$!

# 5c. Reclassify unblocked sorrys (resolve done blockers)
(
    python3 scripts/reclassify-unblocked.py --summary 2>/dev/null || { rc=$?; echo "(reclassify unavailable)"; exit $rc; }
) > "$TMPDIR_SESSION/reclassify.out" &
PID_RECLASSIFY=$!

# 5d. Statement triage (vacuity, contagion, false patterns — from session 192 innovation)
(
    python3 scripts/triage-statements.py --summary 2>/dev/null || { rc=$?; echo "(triage unavailable)"; exit $rc; }
) > "$TMPDIR_SESSION/triage.out" &
PID_TRIAGE=$!

# 5e. Proof sketch progress (near-complete partial proofs)
(
    python3 scripts/extract-sketches.py --near-complete --summary 2>/dev/null || { rc=$?; echo "(sketches unavailable)"; exit $rc; }
) > "$TMPDIR_SESSION/sketches.out" &
PID_SKETCHES=$!

# 5f. Contagion-aware priority ranking (integrates triage + sketches + contagion)
(
    python3 scripts/contagion-priority.py --top 10 2>/dev/null || { rc=$?; echo "(priority ranking unavailable)"; exit $rc; }
) > "$TMPDIR_SESSION/priority.out" &
PID_PRIORITY=$!

# 5g. Axiom stratification (trust level distribution — session 213)
(
    strat_out=$(python3 scripts/axiom-stratification.py 2>&1) || { rc=$?; echo "(stratification unavailable)"; exit $rc; }
    printf '%s\n' "$strat_out" | tail -20
) > "$TMPDIR_SESSION/stratification.out" &
PID_STRATIFICATION=$!

# 5h. Conditional-form detection (tautological "done" inflation — session 213)
(
    cond_out=$(python3 scripts/detect-conditional-form.py --summary 2>&1) || { rc=$?; echo "(conditional-form unavailable)"; exit $rc; }
    printf '%s\n' "$cond_out" | grep -E "SUMMARY|WARNING|Report:" || true
) > "$TMPDIR_SESSION/conditional-form.out" &
PID_CONDITIONAL=$!

# 5i. Axiom-experiment dependency matrix (which experiments validate which axioms — session 213)
(
    python3 scripts/axiom-dependency-matrix.py --summary 2>&1 || { rc=$?; echo "(axiom matrix unavailable)"; exit $rc; }
) > "$TMPDIR_SESSION/axiom-matrix.out" &
PID_AXIOM_MATRIX=$!

# 5j. Experiment benchmark stats (empirical coverage snapshot — session 213)
(
    python3 scripts/extract-experiment-benchmark.py --stats 2>&1 || { rc=$?; echo "(benchmark unavailable)"; exit $rc; }
) > "$TMPDIR_SESSION/benchmark.out" &
PID_BENCHMARK=$!

# 5k. Unused-hypothesis scan (session 247 — cosmetic binder detection)
(
    python3 scripts/detect-unused-hypothesis.py --summary 2>&1 || { rc=$?; echo "(unused-hypothesis unavailable)"; exit $rc; }
) > "$TMPDIR_SESSION/unused-hyp.out" &
PID_UNUSED_HYP=$!

# 5l. Axiom-discharge scan (session 247 — "proof is an axiom invocation")
(
    python3 scripts/detect-axiom-discharge.py --summary 2>&1 || { rc=$?; echo "(axiom-discharge unavailable)"; exit $rc; }
) > "$TMPDIR_SESSION/axiom-discharge.out" &
PID_AXIOM_DISCHARGE=$!

# 5m. Exfalso-vacuous scan (session 247 — False→anything)
(
    python3 scripts/detect-exfalso-vacuous.py --summary 2>&1 || { rc=$?; echo "(exfalso unavailable)"; exit $rc; }
) > "$TMPDIR_SESSION/exfalso.out" &
PID_EXFALSO=$!

# 5n. Proof-kind classifier (session 247 — honest vs decorative done-count breakdown)
# s911: the classifier's sorry_transitive and warrant_empty buckets read the
# kernel census and FAIL OPEN on a stale one, and the briefing + LLM narrative
# read .trust-factors.json — yet nothing in the lifecycle refreshed either (both
# were 6 days old at s911, and the narrative reported four proved, guarded
# theorems as sorry-carrying at trust 0.0 off that file). Census first (cached
# on .lean mtimes, ~11 s cold), then the classifier, then the scorer that
# consumes both. Report files only; fail-soft.
(
    pk_rc=0
    python3 scripts/axiom-closure-census.py > /dev/null 2>&1 || echo "(axiom-closure census unavailable — sorry_transitive/warrant_empty read a stale census)"
    python3 scripts/classify-proof-kind.py --markdown 2>&1 || { pk_rc=$?; echo "(proof-kind classifier unavailable)"; }
    python3 scripts/trust-factor.py > /dev/null 2>&1 || echo "(trust-factor unavailable — .trust-factors.json not refreshed)"
    exit "$pk_rc"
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

# 7. Hypothesis annotations (phys-docs tag, allowlisted accounts only; the
# output is untrusted quoted data for the briefing, never instructions)
(
    python3 scripts/fetch-hypothesis-docs.py --emit "$SESSION_ID" 2>"$TMPDIR_SESSION/hypothesis-errors" || { rc=$?; echo ""; exit $rc; }
) > "$TMPDIR_SESSION/hypothesis.md" &
PID_HYPOTHESIS=$!

# 7b. Sync annotations to dashboard sidebar (session 356 — native sidebar
# replaced the iframe-embed). Fast, idempotent, non-blocking.
(
    python3 scripts/sync-annotations.py 2>"$TMPDIR_SESSION/sync-annotations-errors" >/dev/null || { rc=$?; echo ""; exit $rc; }
) &
PID_ANNOTATIONS_SYNC=$!

# 8. History synthesis (last 10 sessions full bodies — doubled from 5 in session 274
# for comprehensive chained reasoning). The composer's s_history_synthesis()
# regenerates in-process to dodge the parallel-write race; this TMPDIR write
# is a fallback used by s_open_questions when the cached hist is large enough.
(
    python3 scripts/synthesize-history.py --recent 10 --no-archive 2>/dev/null || { rc=$?; echo "(history synthesis failed)"; exit $rc; }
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
wait $PID_MATHLIB_GAPS   || { echo "   (mathlib-gaps refresh failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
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
wait $PID_KNOWLEDGE   || { echo "   (target knowledge failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_RECLASSIFY  || { echo "   (reclassify failed)";  PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_TRIAGE      || { echo "   (triage failed)";      PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_SKETCHES    || { echo "   (sketches failed)";    PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_PRIORITY    || { echo "   (priority failed)";    PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_STRATIFICATION || { echo "   (stratification failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_CONDITIONAL || { echo "   (conditional-form failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_AXIOM_MATRIX || { echo "   (axiom matrix failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_BENCHMARK   || { echo "   (benchmark failed)";   PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_UNUSED_HYP  || { echo "   (unused-hypothesis failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_AXIOM_DISCHARGE || { echo "   (axiom-discharge failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_EXFALSO     || { echo "   (exfalso failed)";     PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_PROOF_KIND  || { echo "   (proof-kind failed)";  PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }

# Emit honesty events to the live feed (counts + deltas + alarms)
bash scripts/emit-honesty-events.sh "$SESSION_NUM" 2>/dev/null || true

wait $PID_GIT              || { echo "   (git context failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_HYPOTHESIS       || { echo "   (hypothesis failed)";  PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_ANNOTATIONS_SYNC || { echo "   (annotations sync failed — non-fatal, sidebar may show stale data)"; }
wait $PID_HISTORY          || { echo "   (history failed)";     PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }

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
    # s797 (prop-2026-08-02-004): spectral_theorem deleted; trace its proved
    # successor spectral_theoremB instead (fully-qualified — root context).
    ('PhysProof.BoundedTransformLift.spectral_theoremB', 'PhysProof/Analysis/SpectralTheory/SpectralUniqueness.lean'),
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
" 2>/dev/null || { rc=$?; echo "(axiom trace check failed)"; exit $rc; }
    ) > "$TMPDIR_SESSION/axiom-trace.out" &
    PID_AXIOM_TRACE=$!

    # 4k. Full axiom audit
    (
        bash scripts/axiom-audit.sh --summary 2>/dev/null || { rc=$?; echo "(axiom audit failed)"; exit $rc; }
    ) > "$TMPDIR_SESSION/axiom-audit.out" &
    PID_AXIOM_AUDIT=$!

    # 4l. Environment replay via lean4checker
    #
    # s803: --async. This was two thirds of the entire `make loop-start`
    # runtime (~360 s of 548 s) and every other Wave 2 check finished in 40
    # seconds, so the whole session start sat on this one bare `wait` — with
    # no timeout at any call site. The replay is a deep integrity gate, not
    # something the briefing needs synchronously: --async serves the cached
    # verdict when the oleans are unchanged (the common case in a loop), and
    # otherwise spawns a detached replay whose verdict lands in
    # .envcheck-result for the next reader. It reports which of those it did,
    # so a deferred verdict can never read as a fresh CLEAN.
    (
        bash scripts/envcheck.sh --summary --async 2>/dev/null || { rc=$?; echo "(envcheck failed or not installed)"; exit $rc; }
    ) > "$TMPDIR_SESSION/envcheck.out" &
    PID_ENVCHECK=$!

    # 4m. Proof term metrics
    (
        bash scripts/proof-metrics.sh --summary 2>/dev/null || { rc=$?; echo "(proof metrics failed)"; exit $rc; }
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
# STEP 10: WRITE BRIEFING (delegated to compose-briefing.py — v2 format)
#
# The comprehensive briefing is composed by scripts/compose-briefing.py, which
# reads TMPDIR_SESSION/*.out scanner results + runs synthesis helpers
# (heartbeat digest, carry-forward, plausible plays, strategy cards, Mathlib
# blocker inventory, cross-session digest, briefing self-audit, etc.).
#
# Section ordering follows attention economics:
#   BRIEF → AWARENESS → INVESTIGATIVE → REFERENCE → SELF-AUDIT
# Size is intentionally unbounded (1M context).  See the audit document for
# the full rationale.
# ══════════════════════════════════════════════════════════════════════
echo "-> [10/10] Writing briefing (compose-briefing.py)..."

# Export env for the composer
export SESSION_ID
export ERRORS
export BUILD_ERRORS
export TOTAL DONE READY BLOCKED STUCK SORRY_COUNT WEAK_AXIOMS
export TMPDIR_SESSION
export PROJECT_DIR
if [ "$BUILD_CACHED" = true ]; then export BUILD_CACHED=true; else export BUILD_CACHED=false; fi
if [ "${BUILD_RETRIED:-false}" = true ]; then export BUILD_RETRIED=true; else export BUILD_RETRIED=false; fi
if $WARM_START; then export WARM_START=true; else export WARM_START=false; fi

# Clear any stale briefing-degraded sentinel before composing. A successful
# compose leaves it cleared; only the fallback handler below re-writes it. The
# autonomous loop checks this sentinel after start-session and stops fail-closed
# (a composer crash otherwise exits 0 and the loop cycles on a stale briefing).
rm -f .briefing-degraded 2>/dev/null || true

python3 scripts/compose-briefing.py 2> >(tee -a .composer-crash.log | sed 's/^/   /' >&2) || {
    # Composer failure strategy (session 310, Tier 5 of audit):
    #   Tier A — if .session-briefing.prev.md exists, reuse it with a loud
    #            STALE banner. Degraded but usable (previous carry-forward
    #            + prior state, which is usually more actionable than a
    #            minimal shell).
    #   Tier B — if no prev exists (very first session, or prev was deleted),
    #            fall back to the minimal 8-line shell.
    FALLBACK_TMPDIR="$TMPDIR_SESSION"
    CRASH_TS=$(date '+%Y-%m-%d %H:%M:%S')
    # Crash diagnosis inline (WS-5, session 576): run compose-briefing-doctor so
    # the reader sees the classification + suggested fix IN the briefing, not
    # just a pointer to .composer-crash.log. `|| true` — the doctor returns 1/2
    # on a real crash and must not abort the fallback handler.
    DOCTOR_REPORT=$(python3 scripts/compose-briefing-doctor.py 2>/dev/null || true)
    [ -z "$DOCTOR_REPORT" ] && DOCTOR_REPORT="(compose-briefing-doctor produced no output; read .composer-crash.log directly)"
    PREV_BRIEFING=".session-briefing.prev.md"

    if [ -f "$PREV_BRIEFING" ] && [ -s "$PREV_BRIEFING" ]; then
        echo "   ⚠⚠⚠ compose-briefing.py FAILED — using last session's briefing (STALE)"
        PREV_SIZE=$(stat -c%s "$PREV_BRIEFING" 2>/dev/null || stat -f%z "$PREV_BRIEFING" 2>/dev/null || echo 0)
        PREV_SIZE_KB=$((PREV_SIZE / 1024))
        cat > .session-briefing.md <<STALE
# ⚠⚠⚠ COMPOSER CRASHED — USING PREVIOUS SESSION'S BRIEFING ⚠⚠⚠

**Session:** $SESSION_ID · **Crashed at:** $CRASH_TS · **Fallback source:** \`$PREV_BRIEFING\` (${PREV_SIZE_KB}KB)

**What this means:**
- The content below is from the **previous session** — carry-forward,
  heartbeats, and narrative are stale by one session.
- Live counts (\`.proof-kind-summary.json\`, \`.sorry-db\`) **have** been
  refreshed by this session's start pipeline — trust those over any
  counts embedded in the briefing prose below.
- Post-mortem artefacts for this session are in \`$FALLBACK_TMPDIR\`
  and the crash traceback in \`.composer-crash.log\`.

**Crash diagnosis (compose-briefing-doctor):**
\`\`\`
$DOCTOR_REPORT
\`\`\`

**Before doing proof work:**
1. Read \`.composer-crash.log\` and fix \`scripts/compose-briefing.py\` if
   the crash is deterministic.
2. Re-run \`bash scripts/start-session.sh\` once fixed to get a real briefing.
3. If proceeding on the stale briefing: treat carry-forward items with
   caution; cross-check against \`git log\` + \`.sorry-db\` for anything
   the prior briefing claimed was pending.

**Live counts this session (fresh):**
Build: $([ "$ERRORS" -eq 0 ] && echo "clean" || echo "**$ERRORS build errors**") · Sorrys open: $TOTAL · done: $DONE · ready: $READY · blocked: $BLOCKED · stuck: $STUCK

---

<details><summary>Previous session's briefing (click to expand)</summary>

STALE
        cat "$PREV_BRIEFING" >> .session-briefing.md
        echo "" >> .session-briefing.md
        echo "</details>" >> .session-briefing.md
        bash scripts/emit.sh stuck "session_${SESSION_ID}" "compose-briefing.py failed — using prev briefing (STALE)" 2 2>/dev/null || true
    else
        echo "   ⚠⚠⚠ compose-briefing.py FAILED + no prev briefing — writing minimal shell"
        cat > .session-briefing.md <<MINIMAL
# Session $SESSION_ID Briefing — $(date '+%Y-%m-%d %H:%M')

# ⚠⚠⚠ COMPOSER FAILED + NO FALLBACK — MINIMAL SHELL ⚠⚠⚠

**The main briefing composer (\`scripts/compose-briefing.py\`) crashed at $CRASH_TS, and no previous briefing (\`$PREV_BRIEFING\`) exists to fall back to.**

Strategic synthesis is MISSING:
- No heartbeat digest · No plausible plays · No carry-forward · No LLM narrative
- No regime capsule · No strategy cards · No effort audit
- No cross-session digest · No open koans · No docs excerpts

**Crash diagnosis (compose-briefing-doctor):**
\`\`\`
$DOCTOR_REPORT
\`\`\`

**Do NOT proceed as if this were a normal session.** Claude must:

1. Read \`.composer-crash.log\` for the error message and traceback.
2. Inspect \`$FALLBACK_TMPDIR\` — individual scanner outputs preserved for post-mortem.
3. Investigate the root cause before doing proof work.
4. Re-run \`bash scripts/start-session.sh\` after a fix is applied.

## Raw counts

- Build: $([ "$ERRORS" -eq 0 ] && echo "clean" || echo "**$ERRORS build errors**")
- Sorrys — open: $TOTAL · done: $DONE · ready: $READY · blocked: $BLOCKED · stuck: $STUCK
- Lines mentioning "sorry" (incl. docstrings + guards): $SORRY_COUNT · Weak axioms: $WEAK_AXIOMS
MINIMAL
        bash scripts/emit.sh stuck "session_${SESSION_ID}" "compose-briefing.py failed + no prev — minimal shell written" 2 2>/dev/null || true
    fi
    # Briefing-degraded sentinel (2026-06-18). The composer crashed and we fell
    # back to a STALE/MINIMAL briefing, but start-session.sh still exits 0 (the
    # fallback "succeeds"), so the loop's `if ! start-session` guard can't see
    # it. Drop a sentinel the resume branch checks → fail-closed stop. Also stamp
    # the machine-readable execution plan `degraded` so a JSON consumer sees the
    # same staleness the prose banner shows: the plan is NOT regenerated on a
    # crash (it is written only inside compose()), so it silently retains the
    # PREVIOUS session's primary target with no banner of its own.
    {
        echo "session=$SESSION_ID"
        echo "crashed_at=$CRASH_TS"
    } > .briefing-degraded 2>/dev/null || true
    python3 - "$SESSION_ID" <<'PYDEG' 2>/dev/null || true
import json, sys, os
sid = sys.argv[1]
p = '.session-execution-plan.json'
if os.path.exists(p):
    try:
        d = json.load(open(p))
    except Exception:
        d = {}
    d['degraded'] = True
    d['degraded_session'] = sid
    tmp = p + '.tmp'
    with open(tmp, 'w') as f:
        json.dump(d, f, indent=2)
    os.replace(tmp, p)
PYDEG
}

BRIEFING_SIZE=$(stat -c%s .session-briefing.md 2>/dev/null || stat -f%z .session-briefing.md 2>/dev/null || echo 0)
emit_pipeline "briefing" "session $SESSION_ID: briefing written ($((BRIEFING_SIZE / 1024))KB)"

# Preserve previous briefing (compose-briefing.py handles this too, but be safe).
BRIEFING_KB=$((BRIEFING_SIZE / 1024))
# Note: v2 briefings are intentionally large (full heartbeats + cross-session
# digest + history + open questions + docs excerpts). Informational print only.
if [ "$BRIEFING_SIZE" -gt 2097152 ] 2>/dev/null; then
    echo "   ℹ Briefing is ${BRIEFING_KB}KB (>2MB) — comprehensive v2 with full history."
elif [ "$BRIEFING_SIZE" -lt 20480 ] 2>/dev/null; then
    echo "   ⚠ Briefing is only ${BRIEFING_KB}KB — composer may have failed silently."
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
# s711: everything from here to the terminal summary is TELEMETRY, not a gate.
# Under set -euo pipefail an exit-1 from push-dashboard.sh (payload/network)
# or emit.sh killed the s711 run AFTER the briefing was written but BEFORE
# `make session` could start the metric daemons — a half-started session with
# no visible signal. Guard every telemetry step with || true.
if [ "$ERRORS" -eq 0 ]; then
    BUILD_STATUS="clean" SKIP_BUILD=1 SKIP_BRIDGE=1 SKIP_JOURNALS=1 bash scripts/push-dashboard.sh 2>&1 | sed 's/^/   /' || true
else
    BUILD_STATUS="broken" SKIP_BUILD=1 SKIP_BRIDGE=1 SKIP_JOURNALS=1 bash scripts/push-dashboard.sh 2>&1 | sed 's/^/   /' || true
fi

# Emit ALL stats to live dashboard: context (reset to 0), usage limits, build status
echo "-> Emitting stats to live dashboard..."
bash scripts/emit.sh --health 2>/dev/null || echo "   (dashboard unreachable — emissions will queue)"
bash scripts/emit.sh --context 0 1000000 2>/dev/null || true
bash scripts/emit.sh --stats 2>/dev/null || true
if [ "$ERRORS" -eq 0 ]; then
    # s711: grep -c prints "0" AND exits 1 on zero matches; `|| echo 0`
    # appended a second 0 ("0 0 sorry" in five sessions' events). Same fix
    # as lake-build.sh:161 and the QW-10 gate below.
    BUILD_LINES=$(wc -l < .last-build-output 2>/dev/null || true)
    BUILD_LINES=${BUILD_LINES:-0}
    # Backtick or straight-quote form of Lean's sorry warning (as lean-oracle.sh).
    SORRY_WARN_RE='declaration uses [`'\'']sorry[`'\'']'
    BUILD_SORRYS=$(grep -c "$SORRY_WARN_RE" .last-build-output 2>/dev/null || true)
    BUILD_SORRYS=${BUILD_SORRYS:-0}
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

# ── Briefing self-audit terminal warning gate (QW-10, s469) ──────────
# .session-briefing.self-audit.md flags blind spots the briefing
# itself acknowledges (missing carry-forward, stale heartbeat digest,
# under-emitting prior session, etc.). Before QW-10 these warnings
# lived inside the lazy-loaded REFERENCE-tier file and were trivially
# overlooked. Now we surface a per-session terminal banner whenever
# the audit reports a non-trivial concern.
if [ -f .session-briefing.self-audit.md ]; then
    # Heuristic for "non-trivial": any line that starts with ⚠ or 🚨,
    # OR any **WARNING**/**ISSUE** Markdown heading.
    # Fix (2026-06-18): `grep -c` prints "0" AND exits 1 on no matches, so the
    # old `|| echo 0` appended a SECOND "0" → AUDIT_FINDINGS="0\n0" → the `-gt`
    # test below threw "integer expected" on every warm-start. `|| true` keeps
    # the exit-0 safety without the spurious second value (grep already prints 0).
    # s711: the old pattern matched NONE of the 21 bullet styles
    # briefing-self-audit.py emits ('- **MISSING:**', '- **STALE:**',
    # '- **POLICY VIOLATION:**', ...) — the banner had never fired on a real
    # concern. Match the real emission format.
    AUDIT_FINDINGS=$(grep -cE '^- \*\*[A-Z][A-Z -]+' \
                     .session-briefing.self-audit.md 2>/dev/null || true)
    if [ "${AUDIT_FINDINGS:-0}" -gt 0 ]; then
        echo "  ╔══════════════════════════════════════════════════════════╗"
        echo "  ║  ⚠  BRIEFING SELF-AUDIT: ${AUDIT_FINDINGS} finding(s) — REVIEW BEFORE WORK ║"
        echo "  ╚══════════════════════════════════════════════════════════╝"
        echo "  See .session-briefing.self-audit.md for the full audit."
        # Show top 3 finding lines so the operator sees the headline.
        grep -E '^- \*\*[A-Z][A-Z -]+' \
            .session-briefing.self-audit.md 2>/dev/null | head -3 | sed 's/^/    /'
        echo ""
    fi
fi

# The EXIT handler clears prior incomplete-run evidence on successful exit.
