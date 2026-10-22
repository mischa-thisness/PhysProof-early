#!/usr/bin/env python3
"""
contagion-priority.py — Contagion-aware priority scoring for proof targets.

Enhances next-target.py scoring with:
  1. Contagion frontier detection: sorry'd DEFINITIONS should be attacked before
     downstream theorems (poisoned theorems can't truly pass even if proved)
  2. Sketch progress bonus: targets with 80%+ sketch completion are cheap wins
  3. Triage integration: POISONED targets deprioritized, LIKELY_TRUE boosted
  4. Cascade prediction: estimates how many sorrys unblock after each fix
  5. Generates a heatmap-ready JSON for the dashboard dependency graph

Usage:
  python3 scripts/contagion-priority.py               # enhanced target ranking
  python3 scripts/contagion-priority.py --frontier     # contagion frontier only
  python3 scripts/contagion-priority.py --heatmap      # dashboard heatmap data
  python3 scripts/contagion-priority.py --json          # machine-readable
"""

import json
import os
import sys
import argparse
import tempfile
from datetime import datetime
from collections import defaultdict

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")
CONTAGION_DB = os.path.join(PROJECT_DIR, ".contagion-db")
SKETCH_DB = os.path.join(PROJECT_DIR, ".sketch-db.json")
TRIAGE_DB = os.path.join(PROJECT_DIR, ".triage-report.json")
OUTPUT_PATH = os.path.join(PROJECT_DIR, ".priority-ranking.json")
HEATMAP_PATH = os.path.join(PROJECT_DIR, ".contagion-heatmap.json")

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import _persistence_score as _ps  # canonical never-give-up base score (audit 2026-06-18)

DIFFICULTY_SCORES = _ps.DIFFICULTY_SCORES


def load_json(path):
    if not os.path.exists(path):
        return {}
    try:
        with open(path) as f:
            return json.load(f)
    except Exception:
        return {}


def atomic_write_json(path, obj):
    """Atomic JSON write (tmp + os.replace). The briefing composer and the
    loop's target ranking read these files while daemons run concurrently —
    a mid-write interrupt must not leave truncated JSON. Same pattern as
    detect-vacuous.py's save_sorry_db."""
    with tempfile.NamedTemporaryFile('w', dir=os.path.dirname(path) or '.',
                                     suffix=os.path.basename(path) + '.tmp',
                                     delete=False) as tmp:
        json.dump(obj, tmp, indent=2)
        tmp_path = tmp.name
    os.replace(tmp_path, path)


def build_poison_graph(contagion_db):
    """Build a graph of what's poisoned by what."""
    poison_sources = {}  # name -> {severity, downstream_count, direct_users}
    poisoned_targets = {}  # name -> list of poison sources

    for chain in contagion_db.get('chains', []):
        name = chain.get('name', '')
        poison_sources[name] = {
            'severity': chain.get('severity', 'low'),
            'downstream': chain.get('downstream_poisoned', 0),
            'direct_users': chain.get('direct_user_names', []),
            'file': chain.get('file', ''),
            'line': chain.get('line', 0),
        }
        for user in chain.get('direct_user_names', []):
            poisoned_targets.setdefault(user, []).append(name)

    return poison_sources, poisoned_targets


def estimate_cascade(name, sorry_db, poison_sources):
    """Estimate how many sorrys become provable if `name` is proved."""
    cascade = 0

    # Direct unblocks from sorry-db
    for s in sorry_db.get('sorrys', []):
        if name in s.get('blocked_by', []):
            cascade += 1

    # Contagion unblocks: if this is a poison source, all direct users become clean
    if name in poison_sources:
        cascade += poison_sources[name]['downstream']

    return cascade


def score_target(sorry_entry, poison_sources, poisoned_targets,
                 sketch_progress, triage_verdicts, sorry_db, cur_session=0):
    """Enhanced scoring with contagion awareness."""
    name = sorry_entry.get('decl_name', sorry_entry.get('name', ''))
    kind = sorry_entry.get('kind', '')

    # Base score: canonical never-give-up formula (shared with next-target.py via
    # _persistence_score). Under-invested + stale + hard targets rank UP, not down
    # (audit 2026-06-18 — the old `- attempts*2 - diff*3` buried the hard ones).
    base = _ps.persistence_base(sorry_entry, cur_session)

    # ── INNOVATION: Contagion frontier bonus ──
    # Sorry'd definitions that ARE poison sources get massive bonus
    contagion_bonus = 0
    if name in poison_sources:
        src = poison_sources[name]
        downstream = src['downstream']
        if src['severity'] == 'critical':
            contagion_bonus = 50 + downstream * 5
        elif src['severity'] == 'high':
            contagion_bonus = 30 + downstream * 3
        else:
            contagion_bonus = 15 + downstream * 2

    # ── INNOVATION: Poisoned target penalty ──
    # Targets that are downstream of sorry'd defs get penalized
    # (proving them doesn't fully help — they're still transitively sorry'd)
    poison_penalty = 0
    if name in poisoned_targets and name not in poison_sources:
        sources = poisoned_targets[name]
        poison_penalty = -20 * len(sources)

    # ── INNOVATION: Sketch progress bonus ──
    # Near-complete proofs are cheap wins
    sketch_bonus = 0
    if name in sketch_progress:
        progress = sketch_progress[name]
        if progress >= 0.95:
            sketch_bonus = 40  # Almost done!
        elif progress >= 0.8:
            sketch_bonus = 25
        elif progress >= 0.6:
            sketch_bonus = 10

    # ── INNOVATION: Triage verdict adjustment ──
    triage_adj = 0
    if name in triage_verdicts:
        verdict = triage_verdicts[name]
        if verdict == 'LIKELY_TRUE':
            triage_adj = 15
        elif verdict == 'LIKELY_FALSE':
            triage_adj = -50  # Don't waste time
        elif verdict == 'VACUOUS':
            triage_adj = -30
        elif verdict == 'SUSPICIOUS':
            # Session 208 calibration: ib_resolvent_left_inverse + scalarMeasure_eq_of_bounded_integrals_agree
            # both ranked #1–4 with SUSPICIOUS verdicts but are documented infrastructure blockers
            # (ib_resolvent needs 2+ sub-sorries; scalarMeasure needs a Mathlib-bridge lemma).
            # Heavy penalty so future sessions don't rediscover these dead ends.
            triage_adj = -25
        elif verdict == 'POISONED':
            triage_adj = -15  # Overlap with poison_penalty
        elif verdict == 'FATIGUED':
            triage_adj = -10

    # ── Cascade estimate ──
    cascade = estimate_cascade(name, sorry_db, poison_sources)
    cascade_bonus = cascade * 3

    total = base + contagion_bonus + poison_penalty + sketch_bonus + triage_adj + cascade_bonus

    return {
        'name': name,
        'file': sorry_entry.get('file', ''),
        'line': sorry_entry.get('line', 0),
        'kind': kind,
        'difficulty': sorry_entry.get('difficulty', 'unknown'),
        'score': total,
        'components': {
            'base': base,
            'contagion_frontier': contagion_bonus,
            'poison_penalty': poison_penalty,
            'sketch_progress': sketch_bonus,
            'triage_adjustment': triage_adj,
            'cascade_estimate': cascade_bonus,
        },
        'is_frontier': name in poison_sources,
        'cascade_count': cascade,
        'sketch_pct': sketch_progress.get(name, 0),
        'triage_verdict': triage_verdicts.get(name, 'UNKNOWN'),
    }


def generate_heatmap(scored_targets, poison_sources, poisoned_targets):
    """Generate heatmap data for dashboard dependency graph."""
    nodes = []
    for t in scored_targets:
        heat = min(1.0, max(0.0, (t['score'] + 50) / 200))  # Normalize to 0-1
        node = {
            'id': t['name'],
            'file': t['file'],
            'heat': round(heat, 3),
            'score': t['score'],
            'is_frontier': t['is_frontier'],
            'cascade': t['cascade_count'],
            'poisoned_by': poisoned_targets.get(t['name'], []),
            'poisons': poison_sources.get(t['name'], {}).get('direct_users', []),
        }
        nodes.append(node)
    return nodes


def main():
    parser = argparse.ArgumentParser(description="Contagion-aware priority scoring")
    parser.add_argument('--frontier', action='store_true', help="Show contagion frontier only")
    parser.add_argument('--heatmap', action='store_true', help="Generate dashboard heatmap")
    parser.add_argument('--json', action='store_true', help="Machine-readable output")
    parser.add_argument('--top', type=int, default=15, help="Number of targets to show")
    args = parser.parse_args()

    sorry_db = load_json(SORRY_DB)
    contagion_db = load_json(CONTAGION_DB)
    sketch_db = load_json(SKETCH_DB)
    triage_db = load_json(TRIAGE_DB)

    # Build indices
    poison_sources, poisoned_targets = build_poison_graph(contagion_db)

    sketch_progress = {}
    for s in sketch_db.get('sketches', []):
        sketch_progress[s['target']] = s['progress']

    triage_verdicts = {}
    for r in triage_db.get('results', []):
        triage_verdicts[r['name']] = r['verdict']

    # Score all attackable open sorrys (exclude permanent admissions, orphans,
    # statement-level findings, and tracked statement repairs)
    from _sorry_classify import is_permanent, is_orphaned, is_statement_finding
    from _statement_repairs import active_repairs, repair_for
    repairs = active_repairs()
    open_sorrys = [
        s for s in sorry_db.get('sorrys', [])
        if s.get('status') in ('open', 'ready', 'stuck', 'blocked')
        and not is_permanent(s)
        and not is_orphaned(s)
        and not is_statement_finding(s)
        and repair_for(s, repairs) is None
    ]

    cur_session = _ps.current_session(sorry_db)
    scored = []
    for sorry in open_sorrys:
        result = score_target(sorry, poison_sources, poisoned_targets,
                              sketch_progress, triage_verdicts, sorry_db, cur_session)
        scored.append(result)

    scored.sort(key=lambda x: -x['score'])

    if args.frontier:
        scored = [s for s in scored if s['is_frontier']]

    # Save ranking
    ranking = {
        'generated': datetime.now().isoformat(),
        'total_scored': len(scored),
        'frontier_count': sum(1 for s in scored if s['is_frontier']),
        'targets': scored,
    }
    atomic_write_json(OUTPUT_PATH, ranking)

    if args.heatmap:
        heatmap = generate_heatmap(scored, poison_sources, poisoned_targets)
        atomic_write_json(HEATMAP_PATH, {'nodes': heatmap, 'generated': datetime.now().isoformat()})
        if args.json:
            print(json.dumps({'nodes': heatmap}, indent=2))
        else:
            print(f"Heatmap: {len(heatmap)} nodes written to {HEATMAP_PATH}")
        return

    if args.json:
        print(json.dumps(ranking, indent=2))
        return

    # Print report
    tag_str = " (FRONTIER ONLY)" if args.frontier else ""
    print(f"\n{'='*70}")
    print(f"  CONTAGION-AWARE PRIORITY RANKING{tag_str}")
    print(f"  {len(scored)} targets scored | {ranking['frontier_count']} contagion frontier defs")
    print(f"{'='*70}\n")

    print(f"  {'#':>3s}  {'Score':>5s}  {'Target':45s} {'Verdict':12s} {'Cascade':>7s}")
    print(f"  {'---':>3s}  {'-----':>5s}  {'------':45s} {'-------':12s} {'-------':>7s}")

    for i, t in enumerate(scored[:args.top]):
        frontier_mark = " *" if t['is_frontier'] else "  "
        sketch_mark = f" [{t['sketch_pct']*100:.0f}%]" if t['sketch_pct'] > 0 else ""
        print(f"  {i+1:3d}  {t['score']:5d}  {t['name']:45s} "
              f"{t['triage_verdict']:12s} {t['cascade_count']:4d}{frontier_mark}{sketch_mark}")

    # Component breakdown for top 5
    print(f"\n  Top 5 — Score Breakdown:")
    for t in scored[:5]:
        c = t['components']
        parts = []
        if c['base']: parts.append(f"base={c['base']}")
        if c['contagion_frontier']: parts.append(f"frontier={c['contagion_frontier']}")
        if c['poison_penalty']: parts.append(f"poison={c['poison_penalty']}")
        if c['sketch_progress']: parts.append(f"sketch={c['sketch_progress']}")
        if c['triage_adjustment']: parts.append(f"triage={c['triage_adjustment']}")
        if c['cascade_estimate']: parts.append(f"cascade={c['cascade_estimate']}")
        print(f"    {t['name']}: {t['score']} = {' + '.join(parts)}")

    print(f"\n  Ranking saved to {OUTPUT_PATH}")


if __name__ == '__main__':
    main()
