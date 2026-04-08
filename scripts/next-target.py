#!/usr/bin/env python3
"""
next-target.py — Compute the highest-impact next proof target.

Reads .sorry-db AND audit data (contagion, structure fields, instance sorrys,
tautologies) to rank targets by impact:

  Base score:
    blocks_count * 10        (unblocking downstream)
    - difficulty * 3          (harder = lower base)
    - attempts * 2            (diminishing returns)
    + strategy_bonus(2)       (has documented strategy)
    + def_bonus(5)            (def/instance sorrys cascade)

  Audit bonuses (NEW):
    + contagion_bonus(20-40)  (poisons milestone theorems or many downstream)
    + true_field_bonus(15)    (sorry in file with True placeholder fields)
    + instance_sorry_bonus(12)(sorry'd typeclass instance fields)
    + tainted_file_bonus(8)   (file has tainted done proofs)

Usage:
  python3 scripts/next-target.py            # top 5 targets
  python3 scripts/next-target.py --top 10   # top 10
  python3 scripts/next-target.py --json     # machine-readable
  python3 scripts/next-target.py --all      # include stuck/blocked
"""

import json
import sys
import argparse
import os
import subprocess
import time

DIFFICULTY_SCORES = {
    'trivial': 1, 'easy': 2, 'medium': 3,
    'hard': 5, 'very-hard': 8, 'unknown': 4,
}


def load_db():
    if not os.path.exists('.sorry-db'):
        print("No .sorry-db found. Run: ./scripts/sorry-scan.sh", file=sys.stderr)
        sys.exit(1)
    with open('.sorry-db') as f:
        return json.load(f)


AUDIT_CACHE = '.audit-cache.json'
AUDIT_CACHE_MAX_AGE = 600  # 10 minutes


def _load_cached_audit():
    """Load audit cache if it exists and is fresh (< 10 min old)."""
    if not os.path.exists(AUDIT_CACHE):
        return None
    try:
        age = time.time() - os.path.getmtime(AUDIT_CACHE)
        if age > AUDIT_CACHE_MAX_AGE:
            return None
        with open(AUDIT_CACHE) as f:
            return json.load(f)
    except Exception:
        return None


def _save_audit_cache(raw):
    """Persist raw audit results for reuse."""
    try:
        with open(AUDIT_CACHE, 'w') as f:
            json.dump(raw, f)
    except Exception:
        pass


def _run_audit_script(script, cache_key, raw_cache):
    """Run an audit script with --json, or return cached result."""
    if cache_key in raw_cache:
        return raw_cache[cache_key]
    try:
        result = subprocess.run(
            ['python3', script, '--json'],
            capture_output=True, text=True, timeout=30
        )
        if result.stdout:
            data = json.loads(result.stdout)
            raw_cache[cache_key] = data
            return data
    except Exception:
        pass
    return {}


def load_audit_data():
    """Load all available audit data for cross-referencing.

    Results are cached to .audit-cache.json for 10 minutes to avoid
    re-running audit scripts on every invocation.
    """
    cached = _load_cached_audit()
    raw_cache = cached if cached else {}
    wrote_new = cached is None

    audit = {
        'contagion_chains': {},     # name -> chain info
        'contagion_milestones': [], # milestone poisoning
        'struct_fields': {},        # file -> list of findings
        'instance_sorrys': {},      # file -> list of findings
        'tautologies': {},          # file -> list of findings
        'false_done': set(),        # names marked false-done
    }

    # Contagion DB (already persisted as .contagion-db)
    if os.path.exists('.contagion-db'):
        try:
            cdb = json.load(open('.contagion-db'))
            for chain in cdb.get('chains', []):
                audit['contagion_chains'][chain['name']] = chain
            audit['contagion_milestones'] = cdb.get('milestones', [])
        except Exception:
            pass

    # Structure field audit
    data = _run_audit_script('scripts/structure-field-audit.py', 'struct_fields', raw_cache)
    for f in data.get('findings', []):
        filepath = f.get('file', '')
        audit['struct_fields'].setdefault(filepath, []).append(f)

    # Instance sorry audit
    data = _run_audit_script('scripts/instance-sorry-audit.py', 'instance_sorrys', raw_cache)
    for f in data.get('findings', []):
        filepath = f.get('file', '')
        audit['instance_sorrys'].setdefault(filepath, []).append(f)

    # Tautology audit
    data = _run_audit_script('scripts/tautology-audit.py', 'tautologies', raw_cache)
    for f in data.get('findings', []):
        filepath = f.get('file', '')
        audit['tautologies'].setdefault(filepath, []).append(f)
    for fd in data.get('false_done', []):
        audit['false_done'].add(fd.get('name', ''))

    # Save cache if we computed new results
    if wrote_new:
        _save_audit_cache(raw_cache)

    return audit


def score_sorry(s, audit=None):
    """Score a sorry by impact. Higher = more impactful to work on."""
    blocks = len(s.get('blocks', []))
    diff = DIFFICULTY_SCORES.get(s.get('difficulty', 'unknown'), 4)
    attempts = s.get('attempts', 0)
    stuck = 5 if s.get('status') == 'stuck' else 0
    has_strategy = 2 if s.get('strategy') else 0
    is_def = s.get('kind', '') in ('def', 'structure', 'class', 'instance')
    def_bonus = 5 if is_def else 0

    base = blocks * 10 - diff * 3 - attempts * 2 - stuck + has_strategy + def_bonus

    # ── Audit-informed bonuses ──
    audit_bonus = 0
    audit_tags = []

    if audit:
        name = s.get('name', '')
        filepath = s.get('file', '')

        # 1. Contagion: sorry'd def that poisons milestone theorems
        chain = audit['contagion_chains'].get(name)
        if chain:
            poisoned = chain.get('downstream_poisoned', 0)
            severity = chain.get('severity', '')
            if severity == 'critical':
                audit_bonus += 40
                audit_tags.append(f'contagion:critical({poisoned}↓)')
            elif poisoned > 5:
                audit_bonus += 20
                audit_tags.append(f'contagion:{poisoned}↓')
            elif poisoned > 0:
                audit_bonus += 10
                audit_tags.append(f'contagion:{poisoned}↓')

        # Also check if this sorry poisons a milestone indirectly
        for ms in audit['contagion_milestones']:
            if ms.get('severity') != 'clean':
                poisoners = ms.get('poisoned_by', [])
                if name in poisoners:
                    audit_bonus += 30
                    audit_tags.append(f'poisons:{ms["milestone"]}')

        # 2. Structure field: sorry in a file with True placeholder fields
        if filepath in audit['struct_fields']:
            fields = audit['struct_fields'][filepath]
            critical_count = sum(1 for f in fields if f.get('severity') == 'critical')
            if critical_count > 0:
                audit_bonus += 15
                audit_tags.append(f'true-fields:{critical_count}')
            else:
                audit_bonus += 8
                audit_tags.append('true-fields')

        # 3. Instance sorry: this sorry IS a sorry'd instance field
        if filepath in audit['instance_sorrys']:
            for inst in audit['instance_sorrys'][filepath]:
                if inst.get('severity') == 'critical':
                    audit_bonus += 12
                    audit_tags.append('instance-sorry:critical')
                    break
                elif inst.get('severity') == 'high':
                    audit_bonus += 8
                    audit_tags.append('instance-sorry:high')
                    break

    return base + audit_bonus, audit_tags


def check_unblocked(sorry, all_sorrys, node_status=None):
    """Check if all blockers are resolved."""
    blocked_by = sorry.get('blocked_by', [])
    if not blocked_by:
        return True
    for blocker in blocked_by:
        blocker_entries = [s for s in all_sorrys if s['name'] == blocker]
        if blocker_entries:
            if blocker_entries[0].get('status') != 'done':
                return False
            continue
        if node_status and blocker in node_status:
            if node_status[blocker] != 'done':
                return False
            continue
        return False
    return True


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--json', action='store_true')
    parser.add_argument('--top', type=int, default=5)
    parser.add_argument('--all', action='store_true', help='Include stuck/blocked')
    parser.add_argument('--no-audit', action='store_true', help='Skip audit cross-referencing')
    parser.add_argument('--no-knowledge', action='store_true', help='Skip per-target knowledge bundles')
    args = parser.parse_args()

    db = load_db()
    all_sorrys = db.get('sorrys', [])

    # Load enriched references database (optional)
    global _ref_db
    _ref_db = None
    ref_db_path = os.path.join(os.path.dirname(__file__), '..', '.references-db')
    if os.path.exists(ref_db_path):
        try:
            with open(ref_db_path) as f:
                _ref_db = json.load(f)
        except (json.JSONDecodeError, IOError):
            pass

    # Load audit data for cross-referencing
    audit = None if args.no_audit else load_audit_data()

    # Build node status map
    node_status = {}
    for n in db.get('nodes', []):
        nid = n.get('id', '')
        if nid:
            node_status[nid] = n.get('status', 'open')

    valid_statuses = {'ready', 'open'}
    if args.all:
        valid_statuses.update({'stuck', 'blocked', 'in-progress'})

    targets = []
    for s in all_sorrys:
        status = s.get('status', 'open')
        if status == 'done':
            continue
        if status not in valid_statuses:
            continue
        if not check_unblocked(s, all_sorrys, node_status):
            continue

        score, audit_tags = score_sorry(s, audit)
        targets.append({
            'name': s['name'],
            'file': s['file'],
            'line': s['line'],
            'score': score,
            'blocks': len(s.get('blocks', [])),
            'difficulty': s.get('difficulty', 'unknown'),
            'strategy': s.get('strategy', ''),
            'attempts': s.get('attempts', 0),
            'notes': s.get('last_attempt_notes', ''),
            'reference': s.get('reference', ''),
            'status': s.get('status', 'open'),
            'audit_tags': audit_tags,
            'kind': s.get('kind', ''),
        })

    targets.sort(key=lambda t: t['score'], reverse=True)
    targets = targets[:args.top]

    if args.json:
        json.dump(targets, sys.stdout, indent=2)
        return

    if not targets:
        print("No ready targets. Everything is either blocked or done.")
        blocked = [s for s in all_sorrys if s.get('status') == 'blocked']
        if blocked:
            print(f"\n{len(blocked)} blocked sorrys waiting on upstream:")
            for s in blocked[:5]:
                print(f"  {s['name']} ← blocked by: {', '.join(s.get('blocked_by', []))}")
        return

    stats = db.get('stats', {})
    print(f"{'='*60}")
    print(f"  Top {len(targets)} proof targets")
    print(f"  Total: {stats.get('total',0)} open | {stats.get('done',0)} done | {stats.get('stuck',0)} stuck")
    print(f"{'='*60}\n")

    for i, t in enumerate(targets):
        marker = "→" if i == 0 else " "
        print(f" {marker} {i+1}. {t['name']}")
        print(f"      {t['file']}:{t['line']}")
        tags = f"  |  Audit: {', '.join(t['audit_tags'])}" if t['audit_tags'] else ""
        print(f"      Difficulty: {t['difficulty']}  |  Unblocks: {t['blocks']}  |  Attempts: {t['attempts']}{tags}")
        if t['strategy']:
            s = t['strategy'][:90] + ('...' if len(t['strategy']) > 90 else '')
            print(f"      Strategy: {s}")
        if t['reference']:
            print(f"      Ref: {t['reference']}")
            # Show enriched data from .references-db if available
            if _ref_db:
                file_key = t['file']
                file_refs = _ref_db.get('files', {}).get(file_key, {}).get('references', [])
                for fr in file_refs:
                    ref_text = t['reference'].lower()
                    cite_text = (fr.get('citation', '') or '').lower()
                    # Match by substring overlap
                    if any(w in cite_text for w in ref_text.split()[:3] if len(w) > 3):
                        if fr.get('doi'):
                            print(f"      DOI: https://doi.org/{fr['doi']}")
                        if fr.get('arxiv'):
                            print(f"      arXiv: https://arxiv.org/abs/{fr['arxiv']}")
                        if fr.get('abstract'):
                            ab = fr['abstract'][:150] + ('...' if len(fr['abstract']) > 150 else '')
                            print(f"      Abstract: {ab}")
                        break
        if t['notes']:
            n = t['notes'][:90] + ('...' if len(t['notes']) > 90 else '')
            print(f"      Last attempt: {n}")
        print()

    # ── Per-target knowledge bundles ─────────────────────────────────
    if not args.no_knowledge:
        try:
            import importlib.util
            spec = importlib.util.spec_from_file_location(
                'target_knowledge',
                os.path.join(os.path.dirname(os.path.abspath(__file__)), 'target-knowledge.py'))
            tk = importlib.util.module_from_spec(spec)
            spec.loader.exec_module(tk)

            # Get the sorry entries for our targets
            target_names = {t['name'] for t in targets}
            target_sorry_entries = [s for s in all_sorrys if s['name'] in target_names]

            bundles = tk.build_knowledge(target_sorry_entries)
            has_knowledge = [t for t in targets if bundles.get(t['name'], tk.KnowledgeBundle('', '')).has_knowledge()]

            if has_knowledge:
                print(f"{'='*60}")
                print(f"  Prior knowledge ({len(has_knowledge)} targets with context)")
                print(f"{'='*60}\n")

                for t in has_knowledge:
                    bundle = bundles[t['name']]
                    formatted = tk.format_bundle(bundle)
                    if formatted:
                        decl = t['name'].split()[-1] if ' ' in t['name'] else t['name']
                        print(f"  {decl}:")
                        print(formatted)
                        print()
        except Exception as e:
            print(f"\n  (knowledge loading failed: {e})", file=sys.stderr)


if __name__ == '__main__':
    main()
