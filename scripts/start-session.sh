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

mkdir -p JOURNAL

# ── Temp file cleanup ─────────────────────────────────────────────────
TMPDIR_SESSION=$(mktemp -d /tmp/physproof-session-XXXXXX)
trap 'rm -rf "$TMPDIR_SESSION"' EXIT

# ── Determine session number ──────────────────────────────────────────
SESSION_NUM=$(ls -1 JOURNAL/session-*.md 2>/dev/null | sed 's/.*session-0*//' | sed 's/\.md//' | sort -n | tail -1 || echo 0)
SESSION_NUM=${SESSION_NUM:-0}
SESSION_NUM=$((SESSION_NUM + 1))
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
echo "-> [1/10] Building project..."

BUILD_CACHED=false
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
    BUILD_OUT=$(bash scripts/lake-build.sh 2>&1 || true)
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
# STEP 2.5: PANTOGRAPH ENRICHMENT (goal states + tactic index)
#
# Runs after sorry-scan to enrich .sorry-db with structured goal states
# from Pantograph, build the tactic recommendation index, and resolve
# key symbols for top sorrys. These feed into the briefing and agents.
# ══════════════════════════════════════════════════════════════════════
PANTOGRAPH_BIN="/home/mischa/projects/Pantograph/.lake/build/bin/repl"
if [ -x "$PANTOGRAPH_BIN" ]; then
    echo "-> [2.5/10] Pantograph enrichment (goal states + tactic index)..."

    # 2.5a. Goal state extraction (enriches .sorry-db with goal_state fields)
    (
        python3 scripts/pantograph-scan.py --timeout 60 2>"$TMPDIR_SESSION/pantograph-scan-errors" || true
    ) > "$TMPDIR_SESSION/pantograph-scan.out" &
    PID_PANTO_SCAN=$!

    # Wait for scan before running index + inspect (they depend on scan output)
    wait $PID_PANTO_SCAN || echo "   (pantograph scan failed)"
    PANTO_SCAN_OUT=$(cat "$TMPDIR_SESSION/pantograph-scan.out" 2>/dev/null || echo "")
    echo "   Scan: $(echo "$PANTO_SCAN_OUT" | tail -1)"

    # 2.5b + 2.5c: Tactic index + symbol inspection (parallel, both read scan output)
    (
        python3 scripts/pantograph-index.py 2>/dev/null || echo "(tactic index failed)"
    ) > "$TMPDIR_SESSION/pantograph-index.out" &
    PID_PANTO_INDEX=$!

    (
        python3 scripts/pantograph-inspect.py --max 20 --timeout 60 2>/dev/null || echo "(inspect failed)"
    ) > "$TMPDIR_SESSION/pantograph-inspect.out" &
    PID_PANTO_INSPECT=$!

    wait $PID_PANTO_INDEX   || echo "   (tactic index failed)"
    wait $PID_PANTO_INSPECT || echo "   (symbol inspect failed)"

    PANTO_INDEX_OUT=$(cat "$TMPDIR_SESSION/pantograph-index.out" 2>/dev/null || echo "")
    PANTO_INSPECT_OUT=$(cat "$TMPDIR_SESSION/pantograph-inspect.out" 2>/dev/null || echo "")
    echo "   Index: $(echo "$PANTO_INDEX_OUT" | tail -1)"
    echo "   Inspect: $(echo "$PANTO_INSPECT_OUT" | tail -1)"
else
    echo "-> [2.5/10] Pantograph: not installed (skipping enrichment)"
    echo "   Install: cd /home/mischa/projects/Pantograph && lake build"
    PANTO_SCAN_OUT=""
    PANTO_INDEX_OUT=""
    PANTO_INSPECT_OUT=""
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

# ══════════════════════════════════════════════════════════════════════
# STEPS 4-8: PARALLEL INTEGRITY CHECKS + DATA GATHERING
#
# 13 integrity checks are grouped into 3 waves by dependency:
#   Wave 1 (8 checks): read-only on .lean/.sorry-db — fully parallel
#   Wave 2 (4 checks): require clean build — parallel after Wave 1
#   Wave 3 (1 check):  #lint compiles a .lean file — started early, overlaps Wave 2
#
# Steps 5-8 (targets, git, hypothesis, history) are independent of
# integrity checks and run concurrently with Wave 1.
#
# All jobs write output to $TMPDIR_SESSION/<name> temp files.
# ══════════════════════════════════════════════════════════════════════
echo "-> [4-8] Running integrity checks (13) + data gathering in parallel..."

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

# 4i. #lint (Wave 3 — slowest check, start early so it overlaps everything)
(
    bash scripts/run-lint.sh --summary 2>/dev/null || echo "(lint check failed)"
) > "$TMPDIR_SESSION/lint.out" &
PID_LINT=$!

# 5. Top targets (9)
(
    python3 scripts/next-target.py --top 9 2>/dev/null || echo "(run sorry-scan first)"
) > "$TMPDIR_SESSION/targets.md" &
PID_TARGETS=$!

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
    python3 scripts/fetch-hypothesis.py --emit "$SESSION_ID" 2>"$TMPDIR_SESSION/hypothesis-errors" || echo ""
) > "$TMPDIR_SESSION/hypothesis.md" &
PID_HYPOTHESIS=$!

# 8. History synthesis (last 24 sessions, full content, no compaction)
(
    python3 scripts/synthesize-history.py --recent 24 2>/dev/null || echo "(history synthesis failed)"
) > "$TMPDIR_SESSION/history.md" &
PID_HISTORY=$!

# ── Wait for Wave 1 + Steps 5-8 ──────────────────────────────────────
PARALLEL_FAILURES=0

# Wave 1 integrity checks
wait $PID_AUDIT       || { echo "   (audit scan failed)";    PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_VACUOUS     || { echo "   (vacuous scan failed)";  PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_CONTAGION   || { echo "   (contagion failed)";     PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_DEPS        || { echo "   (deps failed)";          PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_SIG_DRIFT   || { echo "   (sig drift failed)";     PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_SORRY_DOCS  || { echo "   (sorry docs failed)";    PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_NONCOMPUTABLE || { echo "   (noncomputable audit failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_CSIMP       || { echo "   (csimp failed)";         PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_IMPORTS     || { echo "   (imports failed)";       PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }

echo "   Wave 1 complete (9 checks)"

# Read Wave 1 results into variables
AUDIT_SUMMARY=$(cat "$TMPDIR_SESSION/audit.out")
if [ -s "$TMPDIR_SESSION/audit-errors" ]; then
    AUDIT_ERR_CONTENT=$(cat "$TMPDIR_SESSION/audit-errors")
    if [ -z "$AUDIT_SUMMARY" ]; then
        AUDIT_SUMMARY="(audit scan failed: $AUDIT_ERR_CONTENT)"
    fi
fi
VACUOUS_OUT=$(cat "$TMPDIR_SESSION/vacuous.out")
CONTAGION_OUT=$(cat "$TMPDIR_SESSION/contagion.out")
DEPS_OUT=$(cat "$TMPDIR_SESSION/deps.out")
SIG_DRIFT_OUT=$(cat "$TMPDIR_SESSION/sig-drift.out")
SORRY_DOC_OUT=$(cat "$TMPDIR_SESSION/sorry-docs.out")
CSIMP_OUT=$(cat "$TMPDIR_SESSION/csimp.out")
IMPORTS_OUT=$(cat "$TMPDIR_SESSION/imports.out")
NONCOMPUTABLE_OUT=$(cat "$TMPDIR_SESSION/noncomputable.out")

# Steps 5-8 data gathering
wait $PID_TARGETS     || { echo "   (targets failed)";     PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_GIT         || { echo "   (git context failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_HYPOTHESIS  || { echo "   (hypothesis failed)";  PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
wait $PID_HISTORY     || { echo "   (history failed)";     PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }

# Log hypothesis errors if any
if [ -s "$TMPDIR_SESSION/hypothesis-errors" ]; then
    cat "$TMPDIR_SESSION/hypothesis-errors" | sed 's/^/   /' >&2
fi

# Read steps 5-8 results into variables
TARGETS=$(cat "$TMPDIR_SESSION/targets.md")
GIT_CONTEXT=$(cat "$TMPDIR_SESSION/git-context.md")
HYPOTHESIS_MD=$(cat "$TMPDIR_SESSION/hypothesis.md")
HISTORY_SYNTHESIS=$(cat "$TMPDIR_SESSION/history.md")

echo "   Data gathering complete"

# ── Wave 2 (build-dependent checks — parallel) ───────────────────────
if [ "$ERRORS" -eq 0 ]; then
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

    AXIOM_TRACE=$(cat "$TMPDIR_SESSION/axiom-trace.out")
    AXIOM_AUDIT_OUT=$(cat "$TMPDIR_SESSION/axiom-audit.out")
    ENVCHECK_OUT=$(cat "$TMPDIR_SESSION/envcheck.out")
    PROOF_METRICS_OUT=$(cat "$TMPDIR_SESSION/proof-metrics.out")

    echo "   Wave 2 complete (4 checks)"
else
    AXIOM_TRACE="(skipped — build is broken, axiom trace would fail)"
    AXIOM_AUDIT_OUT="(skipped — build is broken)"
    ENVCHECK_OUT="(skipped — build is broken)"
    PROOF_METRICS_OUT="(skipped — build is broken)"
fi

# ── Wave 3: #lint (started with Wave 1, wait for it now) ─────────────
echo "   Waiting for #lint..."
wait $PID_LINT || { echo "   (lint failed)"; PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1)); }
LINT_OUT=$(cat "$TMPDIR_SESSION/lint.out")

echo "   Integrity checks complete (14/14, $PARALLEL_FAILURES failures)"

# ══════════════════════════════════════════════════════════════════════
# STEP 9: LEAN SOURCE SNAPSHOT (full codebase — critical for context)
# This is the most important data for Claude. Validate it worked.
# ══════════════════════════════════════════════════════════════════════
echo "-> [9/10] Capturing Lean source files..."
LEAN_SNAPSHOT=$(python3 -c "
import glob, os, sys

files = sorted(glob.glob('PhysProof/**/*.lean', recursive=True))
if not files:
    print('FATAL: No .lean files found in PhysProof/', file=sys.stderr)
    sys.exit(1)

total_bytes = 0
total_lines = 0
parts = []
errors = []
for f in files:
    try:
        with open(f, encoding='utf-8', errors='replace') as fh:
            content = fh.read()
        total_bytes += len(content)
        total_lines += content.count('\n') + 1
        rel = f  # already relative
        parts.append(f'### {rel}\n\`\`\`lean\n{content}\n\`\`\`')
    except OSError as e:
        errors.append(f'ERROR reading {f}: {e}')

header = f'## Lean source snapshot ({len(files)} files, {total_bytes // 1024}KB, ~{total_lines} lines)\n'
if errors:
    header += '\n**Read errors:**\n' + '\n'.join(f'- {e}' for e in errors) + '\n'

# Sanity check
if len(files) < 10:
    print(f'WARNING: Only {len(files)} .lean files found — expected 50+', file=sys.stderr)
if total_bytes < 10000:
    print(f'WARNING: Only {total_bytes} bytes of Lean source — expected 100KB+', file=sys.stderr)

print(header)
print('\n'.join(parts))
print(f'\n_Snapshot complete: {len(files)} files, {total_bytes:,} bytes._', file=sys.stderr)
" 2>/dev/null)

# Validate the snapshot isn't empty
if [ -z "$LEAN_SNAPSHOT" ] || [ ${#LEAN_SNAPSHOT} -lt 1000 ]; then
    echo "   CRITICAL: Lean snapshot failed or is too small (${#LEAN_SNAPSHOT} chars)"
    echo "   Retrying without stderr suppression..."
    LEAN_SNAPSHOT=$(python3 -c "
import glob, os
files = sorted(glob.glob('PhysProof/**/*.lean', recursive=True))
total_bytes = 0
parts = []
for f in files:
    try:
        with open(f, encoding='utf-8', errors='replace') as fh:
            content = fh.read()
        total_bytes += len(content)
        parts.append(f'### {f}\n\`\`\`lean\n{content}\n\`\`\`')
    except OSError:
        continue
print(f'## Lean source snapshot ({len(files)} files, {total_bytes // 1024}KB)\n')
print('\n'.join(parts))
")
fi
echo "   Snapshot: ${#LEAN_SNAPSHOT} chars captured"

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

## Integrity check (14 dimensions)

### Audit scan (@audit tags)
$AUDIT_SUMMARY

### Vacuous declarations
$VACUOUS_OUT

### Axiom traces (milestone theorems)
$AXIOM_TRACE

### Axiom contagion (sorry'd defs → downstream poisoning)
$CONTAGION_OUT

### Dependency graph validation
$DEPS_OUT

### Type signature drift (vs. previous session)
$SIG_DRIFT_OUT

### Sorry documentation + noncomputable creep
$SORRY_DOC_OUT

### @[csimp] / compiler trust scan
$CSIMP_OUT

### #lint (all Batteries/Mathlib env_linters)
$LINT_OUT

### Import hygiene
$IMPORTS_OUT

### Full axiom audit (all declarations)
$AXIOM_AUDIT_OUT

### Environment replay (lean4checker)
$ENVCHECK_OUT

### Proof term metrics
$PROOF_METRICS_OUT

### Noncomputable audit (constructive computability)
$NONCOMPUTABLE_OUT

## Pantograph intelligence

### Goal states extracted
$PANTO_SCAN_OUT

### Tactic recommendation index
$PANTO_INDEX_OUT

### Symbol resolution (top sorrys)
$PANTO_INSPECT_OUT

### Goal states for top targets
$(python3 -c "
import json
try:
    with open('.sorry-db') as f:
        db = json.load(f)
    sorrys = [s for s in db.get('sorrys', [])
              if s.get('status') != 'done' and s.get('goal_state')]
    # Sort by blocks count (impact)
    sorrys.sort(key=lambda s: len(s.get('blocks', [])), reverse=True)
    for s in sorrys[:9]:
        name = s.get('decl_name', s.get('name', '?'))
        gs = s.get('goal_state', '')
        imports = s.get('suggested_imports', [])
        print(f'#### \`{name}\`')
        print(f'\`\`\`lean')
        print(gs)
        print(f'\`\`\`')
        if imports:
            print(f'Suggested imports: {\", \".join(imports[:5])}')
        print()
except Exception as e:
    print(f'(goal state display failed: {e})')
" 2>/dev/null || echo "(no goal states available — run make pantograph-scan)")

### Tactic suggestions for top targets
$(python3 -c "
import json
try:
    with open('.tactic-index.json') as f:
        index = json.load(f)
    with open('.sorry-db') as f:
        db = json.load(f)
    sorrys = [s for s in db.get('sorrys', [])
              if s.get('status') != 'done' and s.get('goal_state')]
    sorrys.sort(key=lambda s: len(s.get('blocks', [])), reverse=True)
    patterns = index.get('patterns', {})
    for s in sorrys[:5]:
        name = s.get('decl_name', s.get('name', '?'))
        gs = s.get('goal_state', '')
        # Simple pattern matching: look for head category
        matches = []
        for pat, tactics in patterns.items():
            if any(kw in gs.lower() for kw in pat.lower().split('_')[:2]):
                for t in tactics[:3]:
                    matches.append(t.get('tactic', '?'))
        if matches:
            print(f'- \`{name}\`: try {', '.join(matches[:3])}')
except:
    pass
" 2>/dev/null || true)

### Pantograph audit (auto-provable sorrys)
$(python3 -c "
import json, os
if os.path.isfile('.pantograph-audit.json'):
    with open('.pantograph-audit.json') as f:
        audit = json.load(f)
    proved = audit.get('proved', [])
    total = audit.get('total', 0)
    print(f'Last audit: {len(proved)}/{total} auto-provable ({len(proved)/max(total,1)*100:.0f}%)')
    if proved:
        print('Auto-provable:')
        for p in proved:
            print(f'  - \`{p[\"name\"]}\` ({p.get(\"file\",\"\").split(\"/\")[-1]}) — {\"|\".join(p.get(\"tactics\",[]))}')
    failed = len(audit.get('failed', []))
    errors = len(audit.get('error', []))
    print(f'Failed: {failed}, FQN errors: {errors}')
else:
    print('No audit yet. Run: make pantograph-audit')
" 2>/dev/null || echo "(pantograph audit not available)")

### Proof checkpoints (resumable)
$(bash scripts/pantograph-pickle.sh list 2>/dev/null || echo "(no checkpoints)")

## Top proof targets (ranked by impact)
$TARGETS

## Batch targets (easy/trivial sorrys grouped by file)

$(python3 -c "
import json, os
try:
    with open('.sorry-db') as f:
        db = json.load(f)
    sorrys = db.get('sorrys', [])
    easy = [s for s in sorrys
            if s.get('status') != 'done'
            and s.get('difficulty') in ('trivial', 'easy')]
    if not easy:
        print('No trivial/easy sorrys remaining.')
    else:
        by_file = {}
        for s in easy:
            basename = os.path.basename(s.get('file', ''))
            by_file.setdefault(basename, []).append(s)
        clusters = sorted(by_file.items(), key=lambda x: -len(x[1]))
        print(f'{len(easy)} easy/trivial sorrys across {len(clusters)} files:')
        print()
        print('| File | Line | Sorry | Difficulty |')
        print('|------|------|-------|------------|')
        # Show ALL easy/trivial targets — no truncation with 1M context
        for fname, group in clusters:
            for s in sorted(group, key=lambda x: x.get('line', 0)):
                decl = s.get('decl_name', s.get('name', '?'))
                print(f'| \`{fname}\` | {s.get(\"line\",\"?\")} | {decl} | {s.get(\"difficulty\",\"?\")} |')
except Exception as e:
    print(f'(batch target generation failed: {e})')
" 2>/dev/null || echo "(sorry-db not available — run make scan)")

## Codebase audit (dynamic)

$(python3 -c "
import json, os
try:
    with open('.sorry-db') as f:
        db = json.load(f)
    sorrys = db.get('sorrys', [])
    open_s = [s for s in sorrys if s.get('status') != 'done']
    done_s = [s for s in sorrys if s.get('status') == 'done']

    # Definition sorrys (cascade risk)
    def_sorrys = [s for s in open_s if s.get('kind') in ('def', 'structure', 'class', 'instance')]
    thm_sorrys = [s for s in open_s if s.get('kind') in ('theorem', 'lemma')]

    # Group by difficulty
    by_diff = {}
    for s in open_s:
        d = s.get('difficulty', 'unknown')
        by_diff[d] = by_diff.get(d, 0) + 1

    # ALL files by sorry count (not just top 8)
    by_file = {}
    for s in open_s:
        f = os.path.basename(s.get('file', ''))
        by_file[f] = by_file.get(f, 0) + s.get('sorry_count', 1)
    top_files = sorted(by_file.items(), key=lambda x: -x[1])

    print('### Sorry breakdown')
    print()
    print('| Difficulty | Count |')
    print('|-----------|-------|')
    for d in ['trivial', 'easy', 'medium', 'hard', 'very-hard', 'unknown']:
        if d in by_diff:
            print(f'| {d} | {by_diff[d]} |')
    print()
    print(f'Definition/instance sorrys (cascade risk): {len(def_sorrys)}')
    print(f'Theorem/lemma sorrys: {len(thm_sorrys)}')
    print()
    print('### Files by open sorry tokens')
    print()
    for f, c in top_files:
        print(f'- \`{f}\`: {c} tokens')
except Exception as e:
    print(f'(audit generation failed: {e})')
" 2>/dev/null || echo "(sorry-db not available — run make scan)")

## Changes since last session
$GIT_CONTEXT

## Hypothesis annotations
$HYPOTHESIS_MD

$HISTORY_SYNTHESIS

$LEAN_SNAPSHOT

## Your instructions for this session

1. **Read this briefing** — see CLAUDE.md "Live Feed Emit Protocol" for event types and frequency (15-25 events/session)
2. **Emit session_start with your strategy** (single combined event — do NOT emit a separate strategy event):
   \`./scripts/emit.sh session_start "$SESSION_ID" "Your session strategy here"\`
3. **If build is broken**: fix compilation errors first
4. **Check Hypothesis annotations above** — if any are relevant to the session's proving or tooling work, emit an insight event:
   \`./scripts/emit.sh insight <target> "[hypothesis] <what the annotation contributes>"\`
   Incorporate relevant annotations into your approach (references, strategies, corrections from papers).
5. **Otherwise**: pick the top-ranked ready sorry from the targets above
6. **Work loop**: edit -> \`lake build\` (or \`./scripts/lean-oracle.sh Module.Name\`) -> emit events -> fix -> repeat
7. **Emit events**: Use \`./scripts/emit.sh <type> <target> <msg>\` throughout the session. Aim for 15-25 events per session.
8. **Pantograph proof search**: Before manual proof work, try \`python3 scripts/pantograph-search.py --name <sorry> --save-trace --emit --verbose\`
   - Queries Loogle + LeanSearch for candidate lemmas automatically
   - Tries tactic battery with tree search and backtracking
   - If it finds the proof, you just need to transcribe the tactic sequence into the .lean file
   - Use \`python3 scripts/lemma-search.py --goal "<goal state>"\` for manual lemma discovery
9. **Pantograph emit**: Use \`./scripts/pantograph-emit.sh <type> <target> <msg>\` for structured events:
   - \`goal_state\`: emit the actual Lean goal when starting a sorry
   - \`eureka\`: emit when a tactic collapses the goal dramatically
   - \`loogle_hit\` / \`leansearch_hit\`: emit when external search finds a key lemma
10. **Checkpoints**: If you close some subgoals but can't finish, save progress:
    \`bash scripts/pantograph-pickle.sh save <sorry_name> <state_id> <module>\`
   Standard: strategy, attempt, code, error, insight, proved, stuck, build.
   Reasoning (emit 3-5 per session): pivot, discovery, translation, counterexample, dependency, difficulty_revision, axiom_alarm, pattern.
8. **Before ending**, write \`$SESSION_FILE\`. Required sections listed in CLAUDE.md "Session Journal Requirements" (11 minimum).
   Full template with examples: \`JOURNAL/TEMPLATE.md\`. Include \`## Hypothesis annotations\` if any were relevant.
   Update \`.sorry-db\` for any sorry you touched:
   \`python3 scripts/update-sorry.py <name> --status done\`
9. **End the session with ONE command**: \`make end MSG="session $SESSION_ID: [what you did]"\`
   This handles: sorry scan -> CLAUDE.md update -> journal bridge -> git commit/push -> dashboard sync -> SourceHut sync.
   For parallel sessions: merge agent worktrees, commit, write journal FIRST, then run \`make end\`.
   \`make end\` must run on the **main** branch (it will refuse to run from worktree branches).
BRIEF

BRIEFING_SIZE=$(stat -c%s .session-briefing.md 2>/dev/null || stat -f%z .session-briefing.md 2>/dev/null || echo 0)

# ── Briefing size guard ───────────────────────────────────────────────
# 1M context ~ 4M chars ~ 4MB. Warn if briefing exceeds 800KB (~200K tokens).
BRIEFING_KB=$((BRIEFING_SIZE / 1024))
if [ "$BRIEFING_SIZE" -gt 819200 ] 2>/dev/null; then
    echo ""
    echo "   WARNING: Briefing is ${BRIEFING_KB}KB (>800KB)"
    echo "   This may consume >20% of context window before Claude starts working."
    echo "   Consider: reduce --recent count, or exclude low-value journal sections."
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
bash scripts/emit-context.sh 0 1000000 2>/dev/null || true
bash scripts/emit-stats.sh 2>/dev/null || true
if [ "$ERRORS" -eq 0 ]; then
    bash scripts/emit.sh build "$SESSION_ID" "session start: build clean" 2>/dev/null || true
else
    bash scripts/emit.sh build "$SESSION_ID" "session start: $ERRORS build errors" 2>/dev/null || true
fi

# Start sysmetrics emitter in background (if not already running)
if ! pgrep -f 'emit-sysmetrics.py' > /dev/null 2>&1; then
    echo "-> Starting sysmetrics monitor (background)..."
    nohup python3 scripts/emit-sysmetrics.py --interval 5 > /dev/null 2>&1 &
    echo "   PID $! — sends CPU/mem/agent count to dashboard every 5s"
else
    echo "-> Sysmetrics monitor already running"
fi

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
echo "  Briefing: .session-briefing.md (${BRIEFING_KB}KB)"
echo "  Journal:  $SESSION_FILE"
echo ""
echo "  Start Claude Code, then:"
echo "  1. Ingest briefing (read .session-briefing.md)"
echo "  2. bash scripts/mark-briefing-ingested.sh"
echo "  3. ./scripts/emit-stats.sh && ./scripts/emit-context.sh <est> 1000000"
echo "  4. bash scripts/mark-stats-emitted.sh"
echo "  5. Pick targets and go"
echo ""
