#!/usr/bin/env python3
"""
proof-obligations.py — Extract and simplify proof obligations for sorry'd declarations.

For each sorry'd declaration, extracts:
  1. The full type signature (what needs to be proved)
  2. Available hypotheses (what you can use)
  3. Blocked-by chain (what upstream sorrys block this)
  4. Contagion status (is this poisoned by sorry'd definitions?)
  5. Sketch progress (how much partial proof exists?)
  6. Strategy recommendations (from strategy index)

This replaces the proposed #obligations Lean meta-program with a faster
script-based approach that cross-references all 6 data stores.

Usage:
  python3 scripts/proof-obligations.py TARGET          # single target
  python3 scripts/proof-obligations.py --top 5         # top 5 by priority
  python3 scripts/proof-obligations.py --json TARGET   # machine-readable
  python3 scripts/proof-obligations.py --all           # all open sorrys
"""

import json
import os
import re
import sys
import argparse
from pathlib import Path

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")
CONTAGION_DB = os.path.join(PROJECT_DIR, ".contagion-db")
SKETCH_DB = os.path.join(PROJECT_DIR, ".sketch-db.json")
TRIAGE_DB = os.path.join(PROJECT_DIR, ".triage-report.json")
PRIORITY_DB = os.path.join(PROJECT_DIR, ".priority-ranking.json")
STRATEGY_IDX = os.path.join(PROJECT_DIR, ".strategy-index.json")


def load_json(path):
    if not os.path.exists(path):
        return {}
    try:
        with open(path) as f:
            return json.load(f)
    except Exception:
        return {}


def extract_type_signature(filepath, line_num, name):
    """Extract the full type signature of a declaration from a Lean file."""
    full_path = os.path.join(PROJECT_DIR, filepath)
    if not os.path.exists(full_path):
        return "", "", []

    with open(full_path, encoding='utf-8', errors='replace') as f:
        lines = f.readlines()

    # Find the declaration start
    start = max(0, line_num - 2)
    sig_lines = []
    hypotheses = []
    in_sig = False

    for i in range(start, min(len(lines), line_num + 50)):
        line = lines[i]
        stripped = line.strip()

        # Look for theorem/def/lemma declaration
        if not in_sig:
            if re.match(r'\s*(?:private\s+|protected\s+)?(?:theorem|lemma|def|noncomputable\s+def|instance)\s', line):
                in_sig = True
                sig_lines.append(stripped)
                continue
        else:
            # Collect until := or where
            if re.match(r'\s*:=', stripped) or stripped.startswith(':= by') or stripped == ':= by':
                break
            if stripped.startswith('where'):
                break
            if stripped.startswith('--'):
                continue
            sig_lines.append(stripped)

    full_sig = ' '.join(sig_lines)

    # Extract hypotheses (named parameters in parentheses/brackets)
    hyp_re = re.compile(r'[\(\[]([^)\]]+)[\)\]]')
    for m in hyp_re.finditer(full_sig):
        param = m.group(1).strip()
        if ':' in param:
            hypotheses.append(param)

    # Extract the goal (everything after the last :)
    goal = ""
    colon_parts = full_sig.rsplit(':', 1)
    if len(colon_parts) > 1:
        goal = colon_parts[1].strip()
        # Remove trailing :=
        goal = re.sub(r'\s*:=.*$', '', goal)

    return full_sig, goal, hypotheses


def extract_proof_body(filepath, line_num):
    """Extract the proof body (what's already written)."""
    full_path = os.path.join(PROJECT_DIR, filepath)
    if not os.path.exists(full_path):
        return []

    with open(full_path, encoding='utf-8', errors='replace') as f:
        lines = f.readlines()

    body_lines = []
    in_body = False
    indent_level = 0

    for i in range(max(0, line_num - 1), min(len(lines), line_num + 100)):
        line = lines[i]
        stripped = line.strip()

        if not in_body:
            if ':= by' in line or stripped == ':= by':
                in_body = True
                indent_level = len(line) - len(line.lstrip())
                continue
            elif ':=' in line and 'sorry' in line:
                body_lines.append(stripped)
                break
        else:
            # Check if we've left the proof body (de-indented)
            if stripped and not stripped.startswith('--'):
                curr_indent = len(line) - len(line.lstrip())
                if curr_indent <= indent_level and not line.strip().startswith('|'):
                    break
            if stripped:
                body_lines.append(stripped)

    return body_lines


def get_obligations(target_name):
    """Build complete obligation report for a single sorry target."""
    sorry_db = load_json(SORRY_DB)
    contagion_db = load_json(CONTAGION_DB)
    sketch_db = load_json(SKETCH_DB)
    triage_db = load_json(TRIAGE_DB)
    priority_db = load_json(PRIORITY_DB)
    strategy_idx = load_json(STRATEGY_IDX)

    # Find the sorry entry
    sorry_entry = None
    for s in sorry_db.get('sorrys', []):
        name = s.get('decl_name', s.get('name', ''))
        if name == target_name or target_name.lower() in name.lower():
            sorry_entry = s
            break

    if not sorry_entry:
        return None

    name = sorry_entry.get('decl_name', sorry_entry.get('name', ''))
    filepath = sorry_entry.get('file', '')
    line = sorry_entry.get('line', 0)

    # Extract type signature and hypotheses
    full_sig, goal, hypotheses = extract_type_signature(filepath, line, name)

    # Extract proof body (partial work)
    proof_body = extract_proof_body(filepath, line)

    # Check contagion
    contagion_info = None
    for chain in contagion_db.get('chains', []):
        if name in chain.get('direct_user_names', []):
            contagion_info = {
                'poisoned_by': chain.get('name', ''),
                'severity': chain.get('severity', ''),
            }
            break
        if chain.get('name') == name:
            contagion_info = {
                'is_source': True,
                'downstream': chain.get('downstream_poisoned', 0),
                'severity': chain.get('severity', ''),
            }
            break

    # Check sketch progress
    sketch_info = None
    for sk in sketch_db.get('sketches', []):
        if sk.get('target') == name:
            sketch_info = {
                'progress': sk.get('progress', 0),
                'proved_steps': sk.get('proved_steps', 0),
                'gap_steps': sk.get('gap_steps', 0),
            }
            break

    # Check triage verdict
    triage_verdict = "UNKNOWN"
    for t in triage_db.get('results', []):
        if t.get('name') == name:
            triage_verdict = t.get('verdict', 'UNKNOWN')
            break

    # Check priority score
    priority_score = None
    for p in priority_db.get('targets', []):
        if p.get('name') == name:
            priority_score = p.get('score', 0)
            break

    # Strategy recommendations
    strategies = []
    raw_strats = (strategy_idx.get('strategies')
                  or strategy_idx.get('patterns')
                  or strategy_idx.get('effectiveness')
                  or [])
    for s in raw_strats if isinstance(raw_strats, list) else []:
        if not isinstance(s, dict):
            continue
        desc = s.get('description') or s.get('pattern') or s.get('strategy') or ''
        if name.lower() in desc.lower() or any(name.lower() in str(ex).lower() for ex in (s.get('examples') or [])):
            strategies.append({'description': desc})

    # Blocked by
    blocked_by = sorry_entry.get('blocked_by') or []
    blocks = sorry_entry.get('blocks') or []

    return {
        'name': name,
        'file': filepath,
        'line': line,
        'kind': sorry_entry.get('kind', ''),
        'status': sorry_entry.get('status', ''),
        'difficulty': sorry_entry.get('difficulty', 'unknown'),
        'full_signature': full_sig,
        'goal': goal,
        'hypotheses': hypotheses,
        'proof_body': proof_body,
        'sorry_count': sorry_entry.get('sorry_count', 1),
        'blocked_by': blocked_by,
        'blocks': blocks,
        'contagion': contagion_info,
        'sketch': sketch_info,
        'triage_verdict': triage_verdict,
        'priority_score': priority_score,
        'attempt_count': sorry_entry.get('attempts', 0),
        'strategy_recommendations': [s.get('description', '')[:100] for s in strategies[:3]],
    }


def print_obligation(obl):
    """Pretty-print a single obligation."""
    print(f"\n{'='*65}")
    print(f"  PROOF OBLIGATIONS: {obl['name']}")
    print(f"{'='*65}")
    print(f"  File: {obl['file']}:{obl['line']}")
    print(f"  Kind: {obl['kind']}  Status: {obl['status']}  "
          f"Difficulty: {obl['difficulty']}")
    if obl['priority_score'] is not None:
        print(f"  Priority: {obl['priority_score']}  "
              f"Triage: {obl['triage_verdict']}")
    print()

    # Goal
    print(f"  GOAL:")
    if obl['goal']:
        # Word-wrap at 60 chars
        goal = obl['goal']
        while len(goal) > 60:
            break_at = goal[:60].rfind(' ')
            if break_at == -1:
                break_at = 60
            print(f"    {goal[:break_at]}")
            goal = goal[break_at:].lstrip()
        if goal:
            print(f"    {goal}")
    else:
        print(f"    (could not extract goal — read file manually)")
    print()

    # Hypotheses
    if obl['hypotheses']:
        print(f"  AVAILABLE HYPOTHESES ({len(obl['hypotheses'])}):")
        for h in obl['hypotheses']:
            print(f"    {h}")
        print()

    # Partial proof
    if obl['proof_body']:
        print(f"  EXISTING PROOF WORK ({len(obl['proof_body'])} lines):")
        for line in obl['proof_body'][:10]:
            print(f"    {line}")
        if len(obl['proof_body']) > 10:
            print(f"    ... ({len(obl['proof_body']) - 10} more lines)")
        print()

    # Sketch progress
    if obl['sketch']:
        sk = obl['sketch']
        print(f"  SKETCH PROGRESS: {sk['progress']*100:.0f}% "
              f"({sk['proved_steps']} proved, {sk['gap_steps']} gaps)")
        print()

    # Dependencies
    if obl['blocked_by']:
        print(f"  BLOCKED BY: {', '.join(obl['blocked_by'])}")
    if obl['blocks']:
        print(f"  BLOCKS: {', '.join(obl['blocks'][:5])}"
              + (f" (+{len(obl['blocks'])-5} more)" if len(obl['blocks']) > 5 else ""))

    # Contagion
    if obl['contagion']:
        c = obl['contagion']
        if c.get('is_source'):
            print(f"  CONTAGION: SOURCE — poisons {c['downstream']} downstream "
                  f"({c['severity']})")
        else:
            print(f"  CONTAGION: POISONED by '{c['poisoned_by']}' ({c['severity']})")

    # Strategy
    if obl['strategy_recommendations']:
        print(f"  STRATEGIES:")
        for s in obl['strategy_recommendations']:
            print(f"    - {s}")

    print()


def main():
    parser = argparse.ArgumentParser(description="Proof obligation extraction")
    parser.add_argument('target', nargs='?', help="Target sorry name")
    parser.add_argument('--top', type=int, help="Show top N by priority")
    parser.add_argument('--all', action='store_true', help="All open sorrys")
    parser.add_argument('--json', action='store_true', help="JSON output")
    args = parser.parse_args()

    if args.target:
        obl = get_obligations(args.target)
        if not obl:
            print(f"Target '{args.target}' not found in .sorry-db")
            sys.exit(1)
        if args.json:
            print(json.dumps(obl, indent=2))
        else:
            print_obligation(obl)
        return

    # Multiple targets
    sorry_db = load_json(SORRY_DB)
    priority_db = load_json(PRIORITY_DB)

    if args.top or args.all:
        # Use priority ranking if available
        targets = []
        if priority_db.get('targets'):
            for t in priority_db['targets']:
                targets.append(t['name'])
        else:
            for s in sorry_db.get('sorrys', []):
                if s.get('status') in ('open', 'ready', 'stuck'):
                    targets.append(s.get('decl_name', s.get('name', '')))

        limit = args.top if args.top else len(targets)
        obligations = []
        for name in targets[:limit]:
            obl = get_obligations(name)
            if obl:
                obligations.append(obl)

        if args.json:
            print(json.dumps(obligations, indent=2))
        else:
            for obl in obligations:
                print_obligation(obl)
        return

    # Default: show usage
    parser.print_help()


if __name__ == '__main__':
    main()
