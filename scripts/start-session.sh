#!/bin/bash
# start-session.sh — Prepare context for a Claude Code session
# Usage: ./scripts/start-session.sh
#
# Generates .session-briefing.md with everything Claude Code needs
# to pick up where the last session left off.

set -euo pipefail

mkdir -p JOURNAL

# Determine session number (find highest existing, not count of files)
SESSION_NUM=$(ls -1 JOURNAL/session-*.md 2>/dev/null | sed 's/.*session-0*//' | sed 's/\.md//' | sort -n | tail -1 || echo 0)
SESSION_NUM=${SESSION_NUM:-0}
SESSION_NUM=$((SESSION_NUM + 1))
SESSION_ID=$(printf '%03d' $SESSION_NUM)
SESSION_FILE="JOURNAL/session-${SESSION_ID}.md"

echo "+==========================================+"
echo "|   PhysProof Session $SESSION_ID                 |"
echo "+==========================================+"

# 1. Scan sorrys
echo "-> Scanning sorry's..."
bash scripts/sorry-scan.sh 2>/dev/null || echo "  (scan had issues)"

# 2. Build
echo "-> Building project..."
BUILD_OUT=$(lake build 2>&1 || true)
ERRORS=$(echo "$BUILD_OUT" | grep -c "error:" 2>/dev/null || true)

# 3. Stats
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

# 4. Top targets
TARGETS=$(python3 scripts/next-target.py --top 3 2>/dev/null || echo "(run sorry-scan first)")

# 5. Previous session
PREV_JOURNAL=""
PREV_FILE=$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1 || echo "")
if [ -n "$PREV_FILE" ]; then
    PREV_JOURNAL=$(cat "$PREV_FILE")
fi

# 6. Lessons learned
LESSONS=""
if [ -f "JOURNAL/lessons-learned.md" ]; then
    LESSONS=$(cat JOURNAL/lessons-learned.md)
fi

# 7. Write briefing
cat > .session-briefing.md << BRIEF
# Session $SESSION_ID Briefing — $(date '+%Y-%m-%d %H:%M')

## Build status
$([ "$ERRORS" -eq 0 ] && echo "✅ Project compiles" || echo "❌ $ERRORS build errors — FIX THESE FIRST")

## Sorry progress
| Metric | Count |
|--------|-------|
| Open sorry's | $TOTAL |
| Proven (done) | $DONE |
| Ready to attempt | $READY |
| Blocked | $BLOCKED |
| Stuck | $STUCK |

## Top proof targets
$TARGETS

## Codebase Audit Findings (from deep analysis 2026-03-14)

### Critical: Type-Position Sorrys (cascading risk)

These sorrys are in TYPE positions and will cause downstream failures when definitions are actually used:

| Location | Impact |
|----------|--------|
| \`WightmanAxioms.lean:83\` — \`opaque PoincareCover : Type := sorry\` | **Blocks ALL Wightman axiom verification** — W2 covariance can't compile |
| \`CompactSimple.lean:117,131\` — \`opaque G₂/E₈ : Type := sorry\` | Blocks exceptional group theory |
| \`ScalarField.lean:87-98\` — Instance sorrys via \`by sorry\` | Cascades to FockSpace → YangMillsMassGap |
| \`SpectralMeasure.lean:140-163\` — \`sorry\` in domain carrier set | Makes integralUnbounded fragile |

### Critical: Missing Definition — \`GaugeField\`

\`MassGapFromOS.lean:70\` references \`GaugeField\` which is **never defined anywhere** in the codebase. Would be a compile error without sorry.

### Critical: Poincare Group Bottleneck

\`WightmanAxioms.lean:72-83\` defines \`PoincareGroup\` but:
- No \`Group\` instance (no multiplication law)
- Uses direct product instead of semidirect product \`ℝ⁴ ⋊ SO⁺(1,3)\`
- \`PoincareCover\` is \`opaque ... := sorry\`
- **Everything downstream of Wightman axioms is blocked by this**

### Architecture: Completion by Module

| Module | Completion | Sorrys | Risk | Next Step |
|--------|-----------|--------|------|-----------|
| Basic.lean | 95% | 1 | Low | Done |
| Adjoint.lean | 95% | 3 | Low | hellinger_toeplitz, le_adjoint_adjoint |
| Spectrum.lean | 95% | 4 | Low | resolventSet_isOpen (1 remain) |
| SpectralMeasure.lean | 50% | 7 | Med | integralUnbounded definition |
| SpectralTheorem.lean | 5% | 2 | HIGH | Entire proof needed |
| StonesTheorem.lean | 50% | 8 | Med | Unitary group construction |
| Semigroup.lean | 50% | 8 | Med | generator inner sorrys |
| WightmanAxioms.lean | 40% | 4 | HIGH | PoincareCover structure |
| YangMillsMassGap.lean | 5% | 7 | HIGH | Depends on everything |
| MassGapFromOS.lean | 10% | 15 | CRIT | Missing GaugeField |
| MassGapFromLattice.lean | 20% | 12 | CRIT | Transfer matrix, continuum limit |
| ScalarField.lean | 30% | 18 | HIGH | Instances, mass shell measure |
| FockSpace.lean | 20% | 19 | HIGH | Creation/annihilation operators |
| CompactSimple.lean | 10% | 28 | CRIT | Exceptional groups (G₂, E₈) |
| Representations.lean | 15% | 21 | HIGH | Adjoint rep, gluon rep |

### Critical Path: Minimum sorrys to resolve for YangMillsMassGap

\`\`\`
YangMillsMassGap.lean (7 sorrys)
+-- WightmanAxioms.lean (4) <-- BLOCKED by PoincareCover opaque
|   +-- needs: Poincare semidirect product + Group instance
+-- ScalarField.lean (18) <-- BLOCKED by instance sorrys
|   +-- FockSpace.lean (19) <-- creation/annihilation operators
+-- YangMillsClassical.lean (4) <-- yangMillsAction incomplete
+-- CompactSimple.lean (28) <-- exceptional group classification
\`\`\`

~80-100 sorrys on critical path to a meaningful theorem statement.

### Dead Code

- \`raiseIndex\`/\`lowerIndex\` in \`Convention.lean:83-86\` — never referenced
- \`legendreTransform\` in \`Hamiltonian.lean:39\` — defined but unused
- \`canonicalSymplecticForm\` in \`Hamiltonian.lean:118\` — dead code

### Unnecessary \`noncomputable\`

\`minkowskiMetric\`, \`lorentzInner\`, \`leviCivita4\` in \`Convention.lean\` — these are computable matrix/Fin operations.

### Tooling Bugs to Fix

1. **sorry-scan.sh** silently succeeds even if Python crashes — add exit code check
2. **This script** scans BEFORE building — should build first, then scan
3. **lean-oracle.sh:19** prints "COMPILES" even on build failures (\`|| true\` swallows errors)
4. **push-dashboard.sh** silently skips sync on missing .env
5. **end-session.sh:73** doesn't check dashboard sync exit code
6. **dashboard/src/index.js:81,108,138** — no JSON parse error handling, Worker crashes on malformed input
7. **SYNC_KEY in .env** — plaintext in repo, should be 1Password-only

### Data Inconsistencies

| What | Says | Actually |
|------|------|----------|
| README line count | 7,157 | 8,849 |
| .planning/STATE.md | Phase 1 "Executing 66%" | Planning files deleted from git |
| lessons-learned.md | Empty template | Real lessons in .session-briefing.md |

## Previous session
$PREV_JOURNAL

## Accumulated lessons
$LESSONS

## Your instructions for this session

1. **Read this briefing** — you now have full context
2. **If build is broken**: fix compilation errors first
3. **Otherwise**: pick the top-ranked ready sorry from the targets above
4. **Work loop**: edit → \`lake build\` (or \`./scripts/lean-oracle.sh Module.Name\`) → fix → repeat
5. **When done** (proved something OR got stuck), do ALL of these:
   a. \`git add -A && git commit -m "session $SESSION_ID: [what you did]"\`
   b. Write \`$SESSION_FILE\` with this template:

\`\`\`markdown
# Session $SESSION_ID — $(date '+%Y-%m-%d')

## Goal
[What sorry you targeted]

## What I proved
[Theorems completed with strategy summaries]

## What I advanced but didn't complete
[Work-in-progress: partial proofs, blockers, proof sketches left as sorry]

## Files modified
[List of files changed with brief description]

## Sorry status changes
[Which sorrys changed status: open→done, open→stuck, new→open, etc.]

## What worked / what didn't
[Approaches that succeeded vs failed — technical details future sessions need]

## What I learned
[Generalizable insights about Lean4, Mathlib, or physics formalization]

## Next session should
[Concrete next steps with specific proof strategies]

## Feedback / changes to CLAUDE.md
[New lessons, gotchas, or corrections to add to CLAUDE.md accumulated lessons]
\`\`\`

   c. Update \`.sorry-db\`: change status/attempts/notes for any sorry you touched:
      \`python3 scripts/update-sorry.py <name> --status done\`
      \`python3 scripts/update-sorry.py <name> --status stuck --notes "reason"\`

   d. If you learned something generalizable, append to \`JOURNAL/lessons-learned.md\`
BRIEF

# 8. Create journal skeleton if it doesn't exist
if [ ! -f "$SESSION_FILE" ]; then
    cat > "$SESSION_FILE" << JOURNAL
# Session $SESSION_ID — $(date '+%Y-%m-%d')

## Goal
[What sorry you targeted]

## What I proved

## What I advanced but didn't complete

## Files modified

## Sorry status changes

## What worked / what didn't

## What I learned

## Next session should

## Feedback / changes to CLAUDE.md
JOURNAL
    echo "-> Created journal skeleton: $SESSION_FILE"
fi

# 9. Sync dashboard (sorry-db, sessions, build status)
echo "-> Syncing dashboard..."
SKIP_BUILD=1 bash scripts/push-dashboard.sh 2>&1 | sed 's/^/  /'

# 10. Emit session_start event to dashboard
echo "-> Emitting session_start to dashboard..."
bash scripts/emit.sh session_start "$SESSION_ID" "Starting session $SESSION_ID" 2>/dev/null || true

echo ""
echo "  Build:    $([ "$ERRORS" -eq 0 ] && echo "✅ Clean" || echo "❌ $ERRORS errors")"
echo "  Sorry's:  $TOTAL open, $DONE done, $READY ready"
echo "  Journal:  $SESSION_FILE"
echo ""
echo "Briefing written to .session-briefing.md"
echo ""
echo "=== Start Claude Code with: ==="
echo ""
echo "  Read .session-briefing.md and CLAUDE.md."
echo "  Pick the highest-impact ready sorry and work on it."
echo "  Emit progress: ./scripts/emit.sh <type> <target> <message>"
echo "  When done, fill in $SESSION_FILE."
echo ""
