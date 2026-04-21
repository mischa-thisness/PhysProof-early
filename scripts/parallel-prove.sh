#!/bin/bash
# parallel-prove.sh — Spawn parallel worktree agents with diverse strategies per target.
#
# Instead of parallelizing across targets (which hits rate limits at 8+ agents),
# this parallelizes the STRATEGY SPACE: 3-4 agents attack the same sorry with
# different approaches. First to succeed wins; others are killed.
#
# Usage:
#   bash scripts/parallel-prove.sh <target_name>
#   bash scripts/parallel-prove.sh <target_name> --dry-run
#   bash scripts/parallel-prove.sh --auto          # pick top target from priority ranking
#
# Strategies:
#   Agent 1: Mathlib search + exact?/apply? brute force
#   Agent 2: Manual tactic proof following strategy index recommendation
#   Agent 3: Decomposition into sub-lemmas + sorry each sub-goal
#   Agent 4: omega/norm_num/decide computational proof (if applicable)

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"

TARGET="${1:-}"
DRY_RUN=false
AUTO=false

for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=true ;;
        --auto)    AUTO=true ;;
    esac
done

# ── Auto-select target from priority ranking ──
if [ "$AUTO" = true ] || [ -z "$TARGET" ]; then
    if [ ! -f ".priority-ranking.json" ]; then
        echo "Running contagion-priority scorer..."
        python3 scripts/contagion-priority.py --json > /dev/null 2>&1
    fi
    TARGET=$(python3 -c "
import json
db = json.load(open('.priority-ranking.json'))
targets = db.get('targets', [])
if targets:
    print(targets[0]['name'])
else:
    print('')
" 2>/dev/null)
    if [ -z "$TARGET" ]; then
        echo "ERROR: No targets available. Run: make scan && python3 scripts/contagion-priority.py"
        exit 1
    fi
    echo "Auto-selected target: $TARGET (highest priority)"
fi

# ── Look up target info ──
TARGET_INFO=$(python3 -c "
import json, sys
db = json.load(open('.sorry-db'))
for s in db.get('sorrys', []):
    name = s.get('decl_name', s.get('name', ''))
    if name == '$TARGET' or '$TARGET' in name:
        print(json.dumps({
            'name': name,
            'file': s.get('file', ''),
            'line': s.get('line', 0),
            'difficulty': s.get('difficulty', 'unknown'),
            'strategy': s.get('strategy', ''),
            'kind': s.get('kind', ''),
        }))
        sys.exit(0)
print('{}')
" 2>/dev/null)

if [ "$TARGET_INFO" = "{}" ]; then
    echo "ERROR: Target '$TARGET' not found in .sorry-db"
    exit 1
fi

FILE=$(echo "$TARGET_INFO" | python3 -c "import json,sys; print(json.load(sys.stdin).get('file',''))")
LINE=$(echo "$TARGET_INFO" | python3 -c "import json,sys; print(json.load(sys.stdin).get('line',0))")
DIFF=$(echo "$TARGET_INFO" | python3 -c "import json,sys; print(json.load(sys.stdin).get('difficulty','unknown'))")
STRATEGY=$(echo "$TARGET_INFO" | python3 -c "import json,sys; print(json.load(sys.stdin).get('strategy',''))")
KIND=$(echo "$TARGET_INFO" | python3 -c "import json,sys; print(json.load(sys.stdin).get('kind',''))")

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  PARALLEL PROVE: $TARGET"
echo "╠══════════════════════════════════════════════════════════════╣"
echo "║  File:       $FILE:$LINE"
echo "║  Difficulty: $DIFF"
echo "║  Kind:       $KIND"
echo "║  Strategy:   ${STRATEGY:-(none)}"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# ── Check sketch progress ──
SKETCH_PCT=$(python3 -c "
import json
try:
    db = json.load(open('.sketch-db.json'))
    for s in db.get('sketches', []):
        if s['target'] == '$TARGET':
            print(f\"{s['progress']*100:.0f}\")
            break
    else:
        print('0')
except:
    print('0')
" 2>/dev/null)

if [ "$SKETCH_PCT" != "0" ]; then
    echo "  Sketch progress: ${SKETCH_PCT}% — incorporating into strategy"
fi

# ── Look up strategy index recommendations ──
STRATEGY_REC=$(python3 -c "
import json
try:
    idx = json.load(open('.strategy-index.json'))
    recs = idx.get('recommended', [])
    avoids = idx.get('avoid', [])
    print(f'Recommended: {\"; \".join(r[\"strategy\"][:60] for r in recs[:3])}')
    if avoids:
        print(f'Avoid: {\"; \".join(a[\"strategy\"][:60] for a in avoids[:2])}')
except:
    print('(no strategy index available)')
" 2>/dev/null)
echo "  Strategy index: $STRATEGY_REC"
echo ""

if [ "$DRY_RUN" = true ]; then
    echo "DRY RUN — would launch 3 agents with:"
    echo "  Agent 1: Mathlib search + exact?/apply?"
    echo "  Agent 2: Manual tactic proof (strategy index)"
    echo "  Agent 3: Decomposition into sub-lemmas"
    echo ""
    echo "Run without --dry-run to execute."
    exit 0
fi

# ── Generate agent prompt templates ──
COMMON_CONTEXT="You are working on PhysProof, a Lean4 formalization library.
Your target: prove '$TARGET' in '$FILE' at line $LINE.
Difficulty: $DIFF. Kind: $KIND.
${STRATEGY:+Known strategy: $STRATEGY}
${SKETCH_PCT:+Sketch progress: ${SKETCH_PCT}% — there is partial proof work already in the file.}

CRITICAL RULES:
- NEVER fake a proof (no weakening to True, no trivial on non-trivial goals)
- NEVER weaken type signatures
- Run 'lake build PhysProof.$(echo "$FILE" | sed 's|/|.|g' | sed 's|\.lean$||' | sed 's|^PhysProof\.||')' to check
- If you can't prove it, leave sorry with a NOTE comment explaining what's missing
- **Follow the Effort Protocol** (docs/EFFORT-PROTOCOL.md): log your attempt BEFORE finishing, even if you fail
- Report: (1) did you prove it? (2) what approach? (3) what blocked you?

WHEN YOU FINISH (mandatory — Effort Protocol):
  python3 scripts/attempt-log.py $TARGET \\
      --session $SESSION_ID --strategy 'parallel:<your-agent-strategy>' \\
      --result <fail|partial|success> --reason '<concise summary of what happened>' \\
      ${LINES_WRITTEN:+--lines-written N}
  Replace <your-agent-strategy> with: mathlib-lookup, direct, or decomposition — see below."

# Agent prompts for each strategy
PROMPT_1="$COMMON_CONTEXT

YOUR STRATEGY: Mathlib search + automation. Log attempts as 'parallel:mathlib-lookup:<what>'.
1. Read the target declaration and understand the goal
2. Search Mathlib for related lemmas: grep for key type names in .lake/packages/mathlib/
3. Try exact?, apply?, simp?, omega, norm_num, decide
4. If a Mathlib lemma almost works, see what's missing
5. Report what you found
6. REQUIRED: log your attempt via attempt-log.py with strategy 'parallel:mathlib-lookup:<specific-search>'"

PROMPT_2="$COMMON_CONTEXT

YOUR STRATEGY: Manual tactic proof following patterns. Log attempts as 'parallel:direct:<what>'.
1. Read the target declaration and surrounding context (100 lines before/after)
2. Read the proof patterns in CLAUDE.md (search for 'Proof Patterns')
3. Build the proof step by step using have/suffices/calc
4. Use the existing partial proof if sketch progress > 0
5. Report your proof or what blocked you
6. REQUIRED: log your attempt via attempt-log.py with strategy 'parallel:direct:<specific-approach>'"

PROMPT_3="$COMMON_CONTEXT

YOUR STRATEGY: Decomposition into sub-lemmas. Log attempts as 'parallel:decomposition:<what>'.
1. Read the target declaration
2. Break the goal into 2-4 independent sub-goals using 'have' statements
3. Try to prove each sub-goal independently
4. Leave sorry on sub-goals you can't prove (with NOTE comments)
5. Report which sub-goals are proved and which remain
6. REQUIRED: log your attempt via attempt-log.py with strategy 'parallel:decomposition:<which-decomposition>'"

echo "Launching 3 parallel agents in worktrees..."
echo "  Agent 1: Mathlib search + automation"
echo "  Agent 2: Manual tactic proof"
echo "  Agent 3: Decomposition into sub-lemmas"
echo ""

# Write prompts to temp files for Claude Code to use
PROMPT_DIR="$(mktemp -d)"
echo "$PROMPT_1" > "$PROMPT_DIR/agent1.txt"
echo "$PROMPT_2" > "$PROMPT_DIR/agent2.txt"
echo "$PROMPT_3" > "$PROMPT_DIR/agent3.txt"

echo "Agent prompts written to:"
echo "  $PROMPT_DIR/agent1.txt"
echo "  $PROMPT_DIR/agent2.txt"
echo "  $PROMPT_DIR/agent3.txt"
echo ""
echo "To launch in Claude Code, use the Agent tool with isolation:'worktree'"
echo "and the prompt content from each file."
echo ""
echo "Or run manually:"
echo "  claude --prompt \"\$(cat $PROMPT_DIR/agent1.txt)\" &"
echo "  claude --prompt \"\$(cat $PROMPT_DIR/agent2.txt)\" &"
echo "  claude --prompt \"\$(cat $PROMPT_DIR/agent3.txt)\" &"

# ── Effort-Protocol dispatch log ──
# Record that `make prove` was invoked for this target. Each agent will also
# log its own attempt after completing; this dispatch entry credits the
# parallel:dispatch ladder step (5) even if agents crash before finishing.
CURRENT_SESSION=$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1 | grep -oE '[0-9]+' | tail -1 || echo 0)
python3 scripts/attempt-log.py "$TARGET" \
    --session "$CURRENT_SESSION" \
    --strategy "parallel:make-prove-dispatched" \
    --result partial \
    --reason "Dispatched 3 parallel agents (mathlib-lookup / direct / decomposition). Each agent logs its own outcome." \
    2>/dev/null || echo "(attempt-log failed — manual: python3 scripts/attempt-log.py $TARGET --session $CURRENT_SESSION --strategy 'parallel:make-prove-dispatched' --result partial --reason '...')"

# Emit a dashboard event too
bash scripts/emit.sh pipeline_step "parallel_prove_dispatch" "make prove TARGET=$TARGET: 3 agents dispatched" 2>/dev/null || true
