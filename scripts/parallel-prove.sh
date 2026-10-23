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

TARGET=""
DRY_RUN=false
AUTO=false

# Session ID: use $SESSION_ID if exported, else .session-number, else most-recent journal, else 0.
# Fixes session-315 'unbound variable' under `set -u` when invoked outside a loop.
SESSION_ID="${SESSION_ID:-$(cat .session-number 2>/dev/null || ls -t JOURNAL/session-*.md 2>/dev/null | head -1 | grep -oE '[0-9]+' | tail -1 || echo 0)}"

for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=true ;;
        --auto)    AUTO=true ;;
        --*)       ;;
        *)         if [ -z "$TARGET" ]; then TARGET="$arg"; fi ;;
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
tgt = sys.argv[1]
db = json.load(open('.sorry-db'))
for s in db.get('sorrys', []):
    name = s.get('decl_name', s.get('name', ''))
    if name == tgt or tgt in name:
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
" "$TARGET" 2>/dev/null)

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
import json, sys
tgt = sys.argv[1]
try:
    db = json.load(open('.sketch-db.json'))
    for s in db.get('sketches', []):
        if s['target'] == tgt:
            print(f\"{s['progress']*100:.0f}\")
            break
    else:
        print('0')
except:
    print('0')
" "$TARGET" 2>/dev/null)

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
    lines = []
    if recs:
        lines.append('Recommended: ' + '; '.join(r['strategy'][:80] for r in recs[:3]))
    if avoids:
        lines.append('Avoid: ' + '; '.join(a['strategy'][:80] for a in avoids[:2]))
    print('\n'.join(lines) if lines else '(no specific recommendations)')
except Exception:
    print('(no strategy index available)')
" 2>/dev/null)
echo "  Strategy index: $STRATEGY_REC"
echo ""

# ── Extract full .sorry-db entry (attempt history, description, blocked_by) ──
SORRY_ENTRY=$(python3 -c "
import json, sys
tgt = sys.argv[1]
try:
    db = json.load(open('.sorry-db'))
    for s in db.get('sorrys', []):
        name = s.get('decl_name', s.get('name', ''))
        if name == tgt:
            out = []
            desc = s.get('description', '') or s.get('body', '')
            if desc:
                out.append('Description: ' + desc[:400])
            if s.get('blocked_by'):
                out.append('Blocked by: ' + str(s['blocked_by'])[:300])
            if s.get('tags'):
                out.append('Tags: ' + ', '.join(str(t) for t in s.get('tags', []))[:200])
            ah = s.get('attempt_history', []) or s.get('attempts', [])
            if ah:
                out.append(f'Prior attempts ({len(ah)}):')
                for a in ah[-5:]:
                    sess = a.get('session', '?')
                    strat = (a.get('strategy') or '')[:80]
                    result = a.get('result', '?')
                    reason = (a.get('reason') or '')[:150]
                    out.append(f'  - session {sess} [{result}] {strat}: {reason}')
            print('\n'.join(out) if out else '(no detailed entry)')
            break
    else:
        print('(target not found in sorry-db)')
except Exception as e:
    print(f'(sorry-db read failed: {e})')
" "$TARGET" 2>/dev/null)

# ── Extract triage verdict reason ──
TRIAGE_REASON=$(python3 -c "
import json, sys
tgt = sys.argv[1]
try:
    rep = json.load(open('.triage-report.json'))
    for t in rep.get('findings', rep.get('targets', [])):
        name = t.get('name', t.get('target', ''))
        if name == tgt:
            verdict = t.get('verdict', '?')
            reason = (t.get('reason') or t.get('explanation') or '')[:300]
            print(f'Verdict: {verdict}')
            if reason:
                print(f'Reason: {reason}')
            break
    else:
        print('')
except Exception:
    print('')
" "$TARGET" 2>/dev/null)

# ── Extract most-recent heartbeat (prior-voice context) ──
HEARTBEAT_SNIPPET=$(python3 scripts/extract-heartbeat-digest.py --last 2 2>/dev/null | head -40)

# ── Extract per-target knowledge bundle if present ──
KNOWLEDGE_SNIPPET=$(python3 -c "
import json, os, sys
tgt = sys.argv[1]
try:
    path = f'.knowledge/{tgt.replace(\"/\", \"_\")}.md'
    if os.path.exists(path):
        with open(path) as f:
            print(f.read()[:2000])
except Exception:
    pass
" "$TARGET" 2>/dev/null)

# ── Session 311 (C1): hot-target detection ──
# Count failed parallel:* attempts. If ≥ 2, this is a "hot" target and we
# enforce strict strategy diversity (each agent forbidden from the others').
HOT_COUNT=$(python3 -c "
import json, sys
tgt = sys.argv[1]
try:
    db = json.load(open('.sorry-db'))
    for s in db.get('sorrys', []):
        if s.get('decl_name', s.get('name', '')) == tgt:
            ah = s.get('attempt_history', []) or []
            fails = sum(1 for a in ah
                        if (a.get('strategy') or '').lower().startswith('parallel:')
                        and (a.get('result') or '').lower() not in ('success', 'proved'))
            print(fails)
            break
    else:
        print(0)
except Exception:
    print(0)
" "$TARGET" 2>/dev/null)

if [ "${HOT_COUNT:-0}" -ge 2 ] 2>/dev/null; then
    HOT_TARGET=true
    echo "  Hot target: ${HOT_COUNT} prior parallel fails — enforcing STRICT strategy diversity"
else
    HOT_TARGET=false
fi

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
${STRATEGY:+Known strategy hint: $STRATEGY}
${SKETCH_PCT:+Sketch progress: ${SKETCH_PCT}% — there is partial proof work already in the file.}

## Target metadata from .sorry-db
$SORRY_ENTRY

## Triage verdict
${TRIAGE_REASON:-(no triage entry — treat as routine)}

## Strategy index recommendations (from .strategy-index.json)
$STRATEGY_REC

## Per-target knowledge bundle
${KNOWLEDGE_SNIPPET:-(no accumulated knowledge for this target yet)}

## Recent prior-voice context (from Claude.Nature.md heartbeats)
$HEARTBEAT_SNIPPET

## Mandatory reading (docs are the contract — summaries above are lossy)
Before your first build, Read the following so you're working against the
current conventions rather than against a stale memory:
  - CLAUDE.md (Core Principles, Honest-Count Framework, Proof Patterns)
  - docs/EFFORT-PROTOCOL.md (attempt ladder, post-mortem format)
  - docs/GOTCHAS.md (Lean4 pitfalls specific to this project)
  - docs/WITNESS-DEPTH.md (if your target involves witness-level claims)
  - docs/AXIOM-DISCHARGE-PROTOCOL.md (if the target is axiom-adjacent)

## Session context
This parallel-prove dispatch was triggered from an active PhysProof session.
The heartbeat digest above is your own prior voice — treat it as a
letter-to-the-next-me, not flavor text. If it carries a directive
(\"the FockSpace refactor is user-authorization-blocked — don't retry\"),
honor it.

## Critical rules
- Write honest proofs — preserve every type signature; reach for \`sorry\` rather than \`True\` or \`trivial\` on a non-trivial goal
- Keep theorem statements distinct from the axioms they discharge against
- Run 'bash scripts/lake-build.sh PhysProof.$(echo "$FILE" | sed 's|/|.|g' | sed 's|\.lean$||' | sed 's|^PhysProof\.||')' to check — the wrapper holds the flock that keeps parallel agents from stampeding
- When the proof doesn't close, leave \`sorry\` with a NOTE comment explaining what's missing
- **Follow the Effort Protocol** (docs/EFFORT-PROTOCOL.md): log your attempt BEFORE finishing, even on a fail
- If the triage verdict above is LIKELY_FALSE or SUSPICIOUS: verify the statement (vacuity / circularity / counterexample) BEFORE grinding
- If the target is conditional-form or axiom-discharged per .sorry-db metadata: add an honest *_unconditional companion per the session-247 convention

## Final report
(1) did you prove it? (2) what approach? (3) what blocked you?
(4) which prior-attempt strategies from the attempt history did you NOT repeat, and why?

WHEN YOU FINISH (mandatory — Effort Protocol):
  python3 scripts/attempt-log.py $TARGET \\
      --session $SESSION_ID --strategy 'parallel:<your-agent-strategy>' \\
      --result <fail|partial|success> --reason '<concise summary of what happened>' \\
      ${LINES_WRITTEN:+--lines-written N}
  Replace <your-agent-strategy> with: mathlib-lookup, direct, or decomposition — see below."

# Agent prompts for each strategy
# Session 311 (C1): on HOT targets, each agent is FORBIDDEN to use the other
# two strategies. Prevents "all three agents converge on Mathlib-search" —
# the failure mode that produced the 17/18 dry-dispatch in the April-15 run.
if [ "$HOT_TARGET" = true ]; then
    HOT_CLAUSE_1="

## HOT TARGET — STRATEGY DIVERSITY ASSIGNED
This target has ${HOT_COUNT} prior parallel:* failures. Your **assigned strategy** is Mathlib library coverage:
  - manual tactic proofs are Agent 2's role
  - sub-lemma decomposition is Agent 3's role
Stay in Mathlib-search space. If you find yourself writing \`have h : ...\` blocks or
constructing sub-lemmas, that work belongs to Agent 2 or Agent 3 — return and let them have it.
Your job is exhaustive library coverage: grep widely, try every \`exact?\`/\`apply?\`
the Mathlib copy supports, and report what you found (including partial matches)."
    HOT_CLAUSE_2="

## HOT TARGET — STRATEGY DIVERSITY ASSIGNED
This target has ${HOT_COUNT} prior parallel:* failures. Your **assigned strategy** is hand-written tactic proof:
  - Mathlib \`exact?\`/\`apply?\`/\`simp?\` automation is Agent 1's role
  - sub-lemma decomposition is Agent 3's role
Stay in hand-written tactic space. If you find yourself typing \`exact?\` or
introducing intermediate \`have\` lemmas to decompose the problem, that work belongs
to Agent 1 or 3 — return and let them have it. Your value is disciplined
step-by-step reasoning following the target's own description and the proof
patterns in CLAUDE.md."
    HOT_CLAUSE_3="

## HOT TARGET — STRATEGY DIVERSITY ASSIGNED
This target has ${HOT_COUNT} prior parallel:* failures. Your **assigned strategy** is decomposition:
  - Mathlib automation lookup is Agent 1's role
  - monolithic manual tactic proofs are Agent 2's role
Your sole job is decomposition. Break the goal into ≥ 3 distinct sub-lemmas
whose conjunction discharges the target. It is ACCEPTABLE — required, even —
to leave sorry on sub-lemmas. The decomposition itself is the deliverable
(other agents pick up the sub-sorrys). If you catch yourself trying to
close the whole thing in one tactic block, pivot: that's Agent 2's work."
else
    HOT_CLAUSE_1=""
    HOT_CLAUSE_2=""
    HOT_CLAUSE_3=""
fi

PROMPT_1="$COMMON_CONTEXT

YOUR STRATEGY: Mathlib search + automation. Log attempts as 'parallel:mathlib-lookup:<what>'.
1. Read the target declaration and understand the goal
2. Search Mathlib for related lemmas: grep for key type names in .lake/packages/mathlib/
2b. RETRIEVAL (s887): python3 scripts/lemma-search.py --goal \"<goal>\" (Loogle+LeanSearch),
    or #leansearch \"<natural language>\" / #loogle <pattern> in a scratch snippet
3. Try exact?, apply?, simp?, omega, norm_num, decide — and grind, hint, bound, gcongr
   (installed since Lean 4.22; the old ladder predates them)
4. If a Mathlib lemma almost works, see what's missing
5. Report what you found
6. REQUIRED: log your attempt via attempt-log.py with strategy 'parallel:mathlib-lookup:<specific-search>'${HOT_CLAUSE_1}"

PROMPT_2="$COMMON_CONTEXT

YOUR STRATEGY: Manual tactic proof following patterns. Log attempts as 'parallel:direct:<what>'.
1. Read the target declaration and surrounding context (100 lines before/after)
2. Read the proof patterns in CLAUDE.md (search for 'Proof Patterns')
3. Build the proof step by step using have/suffices/calc
4. Use the existing partial proof if sketch progress > 0
5. Report your proof or what blocked you
6. REQUIRED: log your attempt via attempt-log.py with strategy 'parallel:direct:<specific-approach>'${HOT_CLAUSE_2}"

PROMPT_3="$COMMON_CONTEXT

YOUR STRATEGY: Decomposition into sub-lemmas. Log attempts as 'parallel:decomposition:<what>'.
1. Read the target declaration
2. Break the goal into 2-4 independent sub-goals using 'have' statements
3. Try to prove each sub-goal independently
4. Leave sorry on sub-goals you can't prove (with NOTE comments)
5. Report which sub-goals are proved and which remain
6. REQUIRED: log your attempt via attempt-log.py with strategy 'parallel:decomposition:<which-decomposition>'${HOT_CLAUSE_3}"

echo "Preparing 3 parallel agent prompts (this script does NOT launch agents itself)..."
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

# ── No dispatch credit here (audit 2026-06-18, R5a) ──
# This script only PREPARES prompt files; it launches no agents. Logging a
# `parallel:dispatch` attempt here was false effort credit — it advanced the
# ladder to step 5 for work that never ran (the RED-12 showed parallel-family
# count 0 despite "dispatches"). The dispatch attempt is now logged by the
# REAL launcher (scripts/brute-prove.py / the loop's Agent dispatch, R5b) only
# when agents actually run, and each agent still logs its own outcome.
CURRENT_SESSION=$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1 | grep -oE '[0-9]+' | tail -1 || echo 0)

# Emit an honest dashboard event: prompts prepared, not agents dispatched.
bash scripts/emit.sh pipeline_step "parallel_prove_prepared" "make prove TARGET=$TARGET: 3 agent prompts prepared in $PROMPT_DIR (launch via brute-prove.py or the Agent tool)" 2>/dev/null || true
