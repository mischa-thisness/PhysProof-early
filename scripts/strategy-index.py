#!/usr/bin/env python3
"""
strategy-index.py — Queryable index of proof strategies from accumulated sessions.

Extracts strategy patterns from:
  1. CLAUDE.md "Proof Patterns (Reusable)" section (manually curated)
  2. Session journals ("What worked", "Proof patterns discovered")
  3. .sorry-db attempt_history (strategy + result fields)
  4. Activity log strategy/discovery/pattern events

Persists to .strategy-index.json for cross-session learning.

Usage:
  python3 scripts/strategy-index.py --rebuild           # full rebuild from all sources
  python3 scripts/strategy-index.py --for <sorry-name>  # strategies relevant to a sorry
  python3 scripts/strategy-index.py --module <path>     # strategies used in module
  python3 scripts/strategy-index.py --failed            # strategies that failed (avoid these)
  python3 scripts/strategy-index.py --summary           # one-line for briefing
  python3 scripts/strategy-index.py --json              # machine-readable output
"""

import argparse
import json
import os
import re
import sys
from collections import defaultdict
from pathlib import Path

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _atomic_json import write_json  # noqa: E402


INDEX_PATH = '.strategy-index.json'


# ── Source 1: CLAUDE.md curated patterns ────────────────────────────────

def extract_claude_md_patterns(path='CLAUDE.md'):
    """Extract manually curated proof patterns from CLAUDE.md."""
    if not os.path.exists(path):
        return []

    text = Path(path).read_text(encoding='utf-8')
    # Find the "Proof Patterns (Reusable)" section
    m = re.search(
        r'## Proof Patterns \(Reusable\)\s*\n(.*?)(?=^## |\Z)',
        text, re.MULTILINE | re.DOTALL
    )
    if not m:
        return []

    section = m.group(1)
    patterns = []

    # Parse numbered patterns: "N. **Name:** Description"
    for pm in re.finditer(
        r'^\d+\.\s+\*\*(.+?)\*\*\s*(.*?)(?=^\d+\.\s+\*\*|\Z)',
        section, re.MULTILINE | re.DOTALL
    ):
        name_raw = pm.group(1).rstrip(':')
        description = pm.group(2).strip()
        # Normalize name to snake_case key
        key = re.sub(r'[^a-zA-Z0-9]+', '_', name_raw).strip('_').lower()

        # Extract tags from description
        tags = set()
        tag_patterns = {
            'convergence': r'converge|cauchy|tendsto|limit',
            'bounded-operator': r'bounded|operator|norm',
            'real-analysis': r'monotone|bounded.*ℝ|sup|inf',
            'structure': r'structure|extensionality|mk\.injEq|funext',
            'sorry-technique': r'sorry|proof.irrelevance|canonical',
            'domain-theory': r'dense|domain|truncat',
            'brainfuck': r'BF|brainfuck|determinism|terminal',
        }
        for tag, pat in tag_patterns.items():
            if re.search(pat, description, re.IGNORECASE):
                tags.add(tag)

        # Extract module hints from description
        modules = set()
        for mod_match in re.finditer(r'(PhysProof/\S+|Analysis/\S+|Foundations/\S+)', description):
            modules.add(mod_match.group(1))
        # Infer from context
        if re.search(r'PVM|spectral|integral', description, re.IGNORECASE):
            modules.add('Analysis/UnboundedOperator')
        if re.search(r'BF|brainfuck', description, re.IGNORECASE):
            modules.add('Foundations/ItFromBit')

        patterns.append({
            'key': key,
            'name': name_raw,
            'description': description.replace('\n', ' ').strip(),
            'source': 'CLAUDE.md',
            'tags': sorted(tags),
            'modules': sorted(modules),
            'successes': [],
            'failures': [],
        })

    return patterns


# ── Source 2: Journal strategy sections ─────────────────────────────────

# Hand-maintained overrides for reviewed corrections. Journal sections are immutable, and
# this generator does NOT read `## Followup` sections: a journal correction reaches
# .strategy-index.json only through an entry here, keyed on (session, line prefix).
JOURNAL_FOLLOWUP_OVERRIDES = {
    (957, '**What worked:** Factoring the general even-torus transfer kernel'): {
        'description': (
            '**What worked (corrected 2026-10-17):** Factoring the general even-torus '
            'link-reflection Gram kernel in `WilsonOSTransferKernel.lean` directly through '
            '`wilsonAction_link_split_even` and `crossingActionEven_glue` from '
            '`WilsonEvenTorusLinkReflection.lean` (`wilsonEvenOSKernel_kinetic_psd`).'
        ),
        'session': 957,
        'heading': 'What worked',
        'sorry_refs': [
            'WilsonOSTransferKernel.lean',
            'wilsonAction_link_split_even',
            'crossingActionEven_glue',
            'WilsonEvenTorusLinkReflection.lean',
            'wilsonEvenOSKernel_kinetic_psd',
        ],
    },
    (967, "In `SchwartzTestFunctions.lean`, Heartbeat 752's falsifier was confirmed"): {
        'description': (
            "**What worked (corrected 2026-10-17):** In `SchwartzTestFunctions.lean`, because "
            "`osTimeTranslate B hB hT t ht` depends on the proof witness `ht : 0 ≤ t`, proving "
            "`osTimeTranslate_congr` via `subst hst; rfl` makes `osTimeTranslate` proof-irrelevant "
            "in its time-positivity argument (Heartbeat 752's falsifier did not fire) and unlocks "
            "`osInnerProduct_osTimeTranslate_self_eq_half`, "
            "`osInnerProduct_osTimeTranslate_self_sq_le`, and "
            "`osInnerProduct_osTimeTranslate_pow_succ_self_sq_le`."
        ),
        'session': 967,
        'heading': 'What worked',
        'sorry_refs': [
            'SchwartzTestFunctions.lean',
            'osTimeTranslate B hB hT t ht',
            'ht : 0 ≤ t',
            'osTimeTranslate_congr',
            'subst hst; rfl',
            'osTimeTranslate',
            'osInnerProduct_osTimeTranslate_self_eq_half',
            'osInnerProduct_osTimeTranslate_self_sq_le',
            'osInnerProduct_osTimeTranslate_pow_succ_self_sq_le',
        ],
    },
    (967, 'In `SchwartzTestFunctions.lean`, calling `ext x` on an equality in `OSPreHilbert B hB'): {
        'description': (
            "**What didn't (corrected 2026-10-17):** In `SchwartzTestFunctions.lean`, calling "
            "`ext x` on an equality in `OSPreHilbert B hB →ₗ[ℝ] OSPreHilbert B hB` triggered "
            "`Submodule.linearMap_qext`, replacing the quotient vector `x : OSPreHilbert B hB` "
            "with a submodule representative `x : positiveTimeSubmodule n`; switching to "
            "`LinearMap.ext fun x => ...` kept the proof at the quotient level."
        ),
        'session': 967,
        'heading': 'What worked',
        'sorry_refs': [
            'SchwartzTestFunctions.lean',
            'ext x',
            'OSPreHilbert B hB →ₗ[ℝ] OSPreHilbert B hB',
            'Submodule.linearMap_qext',
            'x : OSPreHilbert B hB',
            'x : positiveTimeSubmodule n',
            'LinearMap.ext fun x => ...',
        ],
    },
}

ACTIVITY_FOLLOWUP_OVERRIDES = [
    (
        'Confirmed Heartbeat 752 hypothesis and falsifier',
        'Tested Heartbeat 752 hypothesis (corrected 2026-10-17: falsifier did not fire)',
    ),
    (
        'Submodule.Quotient.linearMap_ext',
        'Submodule.linearMap_qext (corrected 2026-10-17)',
    ),
]


def extract_journal_strategies(journal_dir='JOURNAL'):
    """Extract strategy patterns from session journals, applying JOURNAL_FOLLOWUP_OVERRIDES.

    `## Followup` sections are not read; see the comment above the overrides.
    """
    if not os.path.isdir(journal_dir):
        return []

    strategies = []
    for jf in sorted(Path(journal_dir).glob('session-*.md')):
        try:
            text = jf.read_text(encoding='utf-8')
        except Exception:
            continue

        session_num = None
        m = re.search(r'session-(\d+)', jf.name)
        if m:
            session_num = int(m.group(1))

        # Extract "What worked" or "Proof patterns" sections
        for heading in ('What worked', 'Proof patterns discovered',
                        'Formalization insights', 'Key insights'):
            section_match = re.search(
                r'^##\s+' + re.escape(heading) + r'\b[^\n]*\n(.*?)(?=^## |\Z)',
                text, re.MULTILINE | re.DOTALL
            )
            if not section_match:
                continue

            section = section_match.group(1)
            # Extract bullet points
            for line in section.split('\n'):
                line = line.strip()
                if not line.startswith('-') and not line.startswith('*'):
                    continue
                line = re.sub(r'^[-*]\s+', '', line).strip()
                if len(line) < 20:  # too short to be useful
                    continue

                override = None
                for (ov_sess, ov_prefix), ov_entry in JOURNAL_FOLLOWUP_OVERRIDES.items():
                    if session_num == ov_sess and line.startswith(ov_prefix):
                        override = dict(ov_entry)
                        break
                if override is not None:
                    strategies.append(override)
                    continue

                # Extract sorry name if mentioned
                sorry_refs = re.findall(r'`([^`]+)`', line)

                strategies.append({
                    'description': line[:200],
                    'session': session_num,
                    'heading': heading,
                    'sorry_refs': sorry_refs,
                })

    return strategies


# ── Source 3: .sorry-db attempt_history ──────────────────────────────────

def extract_attempt_strategies(sorry_db_path='.sorry-db'):
    """Extract strategies from attempt_history in sorry-db."""
    if not os.path.exists(sorry_db_path):
        return [], []

    with open(sorry_db_path) as f:
        db = json.load(f)

    successes = []
    failures = []

    for sorry in db.get('sorrys', []):
        name = sorry.get('decl_name', sorry.get('name', ''))
        module = sorry.get('file', '').replace('PhysProof/', '').replace('.lean', '')
        difficulty = sorry.get('difficulty', '?')

        for attempt in sorry.get('attempt_history', []):
            strategy = attempt.get('strategy', '')
            if not strategy or strategy == '(from journal)' or strategy == '(migrated from legacy notes)':
                continue

            entry = {
                'sorry': name,
                'module': module,
                'session': attempt.get('session'),
                'strategy': strategy[:200],
                'difficulty': difficulty,
            }

            if attempt.get('result') == 'success':
                successes.append(entry)
            elif attempt.get('result') == 'fail':
                failures.append(entry)

    return successes, failures


# ── Source 4: Activity log events ────────────────────────────────────────

def extract_activity_strategies(activity_path='JOURNAL/activity.log'):
    """Extract strategy/discovery/pattern events from activity log, applying
    ACTIVITY_FOLLOWUP_OVERRIDES (substring replacements; `## Followup` sections are not read)."""
    if not os.path.exists(activity_path):
        return []

    strategies = []
    line_re = re.compile(
        r'^\[(\d{2}:\d{2}:\d{2})\]\s+(strategy|discovery|pattern)\s*\|\s*(.*?)\s*\|\s*(.*)',
        re.DOTALL
    )

    with open(activity_path) as f:
        for line in f:
            m = line_re.match(line.rstrip())
            if not m:
                continue
            time_str, event_type, context, payload = m.groups()
            desc = payload.strip()
            for old_sub, new_sub in ACTIVITY_FOLLOWUP_OVERRIDES:
                if old_sub in desc:
                    desc = desc.replace(old_sub, new_sub)
            strategies.append({
                'type': event_type,
                'context': context.strip(),
                'description': desc[:300],
            })

    return strategies


# ── Index building ──────────────────────────────────────────────────────

def build_index():
    """Build the full strategy index from all sources."""
    # Source 1: Curated patterns
    curated = extract_claude_md_patterns()

    # Source 2: Journal strategies
    journal_strats = extract_journal_strategies()

    # Source 3: Attempt history
    attempt_successes, attempt_failures = extract_attempt_strategies()

    # Source 4: Activity log
    activity_strats = extract_activity_strategies()

    # Compute effectiveness scores
    effectiveness = _compute_effectiveness(attempt_successes, attempt_failures, journal_strats)

    # Build the index
    index = {
        'generated': __import__('datetime').datetime.now().isoformat(),
        'curated_patterns': curated,
        'journal_insights': journal_strats,
        'successful_strategies': attempt_successes,
        'failed_strategies': attempt_failures,
        'activity_strategies': activity_strats,
        'effectiveness': effectiveness,
        'stats': {
            'curated': len(curated),
            'journal_insights': len(journal_strats),
            'successful_attempts': len(attempt_successes),
            'failed_attempts': len(attempt_failures),
            'activity_events': len(activity_strats),
            'effectiveness_scored': len(effectiveness),
        },
        # Build module index for fast lookup
        'by_module': _build_module_index(curated, attempt_successes, attempt_failures),
    }

    return index


def _compute_effectiveness(successes, failures, journal_strats):
    """Compute effectiveness scores for strategies.

    Groups strategies by normalized text, computes win rates, recency,
    and module affinity. Returns ranked list.
    """
    import re as _re
    from collections import defaultdict as _dd

    # Normalize strategy text for grouping
    def normalize(text):
        text = text.lower().strip()
        text = _re.sub(r'session \d+', '', text)
        text = _re.sub(r'\s+', ' ', text)
        return text[:80]

    # Group by strategy text
    groups = _dd(lambda: {'successes': [], 'failures': [], 'modules': set(), 'sessions': set()})

    for s in successes:
        key = normalize(s.get('strategy', ''))
        if not key or len(key) < 10:
            continue
        groups[key]['successes'].append(s)
        groups[key]['modules'].add(s.get('module', '').split('/')[0] if '/' in s.get('module', '') else '')
        if s.get('session'):
            groups[key]['sessions'].add(s['session'])

    for f in failures:
        key = normalize(f.get('strategy', ''))
        if not key or len(key) < 10:
            continue
        groups[key]['failures'].append(f)
        groups[key]['modules'].add(f.get('module', '').split('/')[0] if '/' in f.get('module', '') else '')
        if f.get('session'):
            groups[key]['sessions'].add(f['session'])

    # Score each group
    scored = []
    max_session = max(
        (s.get('session', 0) for s in successes + failures if s.get('session')),
        default=1
    )

    for key, data in groups.items():
        s_count = len(data['successes'])
        f_count = len(data['failures'])
        total = s_count + f_count

        if total == 0:
            continue

        win_rate = s_count / total

        # Recency: strategies used in recent sessions score higher
        sessions = data['sessions']
        if sessions:
            most_recent = max(sessions)
            recency = min(1.0, most_recent / max_session) if max_session > 0 else 0.5
        else:
            recency = 0.5

        # Composite score
        composite = round(win_rate * 0.6 + recency * 0.4, 3)

        scored.append({
            'strategy': key,
            'win_rate': round(win_rate, 3),
            'successes': s_count,
            'failures': f_count,
            'recency': round(recency, 3),
            'composite': composite,
            'modules': sorted(data['modules'] - {''}),
            'sessions': sorted(data['sessions']),
            'verdict': 'RECOMMENDED' if win_rate >= 0.6 else ('AVOID' if win_rate <= 0.3 and total >= 2 else 'NEUTRAL'),
        })

    scored.sort(key=lambda x: -x['composite'])
    return scored


def _build_module_index(curated, successes, failures):
    """Build module → strategies mapping."""
    by_module = defaultdict(lambda: {'successes': [], 'failures': [], 'patterns': []})

    for p in curated:
        for mod in p.get('modules', []):
            by_module[mod]['patterns'].append(p['key'])

    for s in successes:
        mod = s.get('module', '')
        if mod:
            # Use parent module (e.g., Analysis/UnboundedOperator from Analysis/UnboundedOperator/PVMIntegration)
            parts = mod.split('/')
            parent = '/'.join(parts[:2]) if len(parts) > 2 else mod
            by_module[parent]['successes'].append({
                'sorry': s['sorry'],
                'strategy': s['strategy'][:80],
                'session': s['session'],
            })

    for f in failures:
        mod = f.get('module', '')
        if mod:
            parts = mod.split('/')
            parent = '/'.join(parts[:2]) if len(parts) > 2 else mod
            by_module[parent]['failures'].append({
                'sorry': f['sorry'],
                'strategy': f['strategy'][:80],
                'session': f['session'],
            })

    return dict(by_module)


# ── Query functions ─────────────────────────────────────────────────────

def query_for_sorry(index, sorry_name):
    """Find strategies relevant to a sorry by name and module."""
    results = {
        'matching_successes': [],
        'matching_failures': [],
        'curated_patterns': [],
        'journal_insights': [],
    }

    name_lower = sorry_name.lower()

    # Direct matches in attempt history
    for s in index.get('successful_strategies', []):
        if name_lower in s.get('sorry', '').lower():
            results['matching_successes'].append(s)

    for f in index.get('failed_strategies', []):
        if name_lower in f.get('sorry', '').lower():
            results['matching_failures'].append(f)

    # Journal insights mentioning the sorry
    for j in index.get('journal_insights', []):
        if any(name_lower in ref.lower() for ref in j.get('sorry_refs', [])):
            results['journal_insights'].append(j)

    return results


def query_module(index, module_path):
    """Find strategies used in a module."""
    by_module = index.get('by_module', {})

    # Normalize path
    module_path = module_path.replace('PhysProof/', '').replace('.lean', '')

    results = {}
    for mod, data in by_module.items():
        if module_path.lower() in mod.lower():
            results[mod] = data

    return results


# ── Main ────────────────────────────────────────────────────────────────

def main():
    parser = argparse.ArgumentParser(
        description='Build and query proof strategy index'
    )
    parser.add_argument('--rebuild', action='store_true',
                        help='Rebuild index from all sources')
    parser.add_argument('--for', metavar='NAME', dest='for_sorry',
                        help='Strategies relevant to a sorry')
    parser.add_argument('--module', metavar='PATH',
                        help='Strategies used in a module')
    parser.add_argument('--failed', action='store_true',
                        help='Show failed strategies (avoid these)')
    parser.add_argument('--summary', action='store_true',
                        help='One-line summary for briefing')
    parser.add_argument('--json', action='store_true',
                        help='Machine-readable JSON output')
    args = parser.parse_args()

    # Rebuild if requested or if index doesn't exist
    if args.rebuild or not os.path.exists(INDEX_PATH):
        index = build_index()
        write_json(INDEX_PATH, index, indent=2)
        if not args.summary and not args.json:
            s = index['stats']
            print(f"Rebuilt strategy index: {s['curated']} curated, "
                  f"{s['journal_insights']} journal insights, "
                  f"{s['successful_attempts']} successful attempts, "
                  f"{s['failed_attempts']} failed attempts, "
                  f"{s['activity_events']} activity events")
            print(f"Written to {INDEX_PATH}")
        if not args.for_sorry and not args.module and not args.failed and not args.summary:
            return
    elif os.path.exists(INDEX_PATH):
        with open(INDEX_PATH) as f:
            index = json.load(f)
    else:
        print("No strategy index found. Run with --rebuild first.", file=sys.stderr)
        sys.exit(1)

    if args.summary:
        s = index.get('stats', {})
        total = s.get('curated', 0) + s.get('journal_insights', 0)
        print(f"Strategy index: {total} patterns, "
              f"{s.get('successful_attempts', 0)} successes, "
              f"{s.get('failed_attempts', 0)} failures")
        return

    if args.for_sorry:
        results = query_for_sorry(index, args.for_sorry)
        if args.json:
            json.dump(results, sys.stdout, indent=2, default=str)
            return

        print(f"Strategies for '{args.for_sorry}':\n")

        if results['matching_failures']:
            print("  AVOID (failed previously):")
            for f in results['matching_failures']:
                print(f"    session {f.get('session', '?')}: {f['strategy']}")
            print()

        if results['matching_successes']:
            print("  WORKED:")
            for s in results['matching_successes']:
                print(f"    session {s.get('session', '?')}: {s['strategy']}")
            print()

        if results['curated_patterns']:
            print("  Curated patterns:")
            for p in results['curated_patterns']:
                print(f"    {p['name']}: {p['description'][:100]}")
            print()

        if results['journal_insights']:
            print("  Journal insights:")
            for j in results['journal_insights']:
                print(f"    session {j.get('session', '?')}: {j['description'][:100]}")
            print()

        if not any(results.values()):
            print("  No direct matches. Try --module to find strategies by area.")
        return

    if args.module:
        results = query_module(index, args.module)
        if args.json:
            json.dump(results, sys.stdout, indent=2, default=str)
            return

        if not results:
            print(f"No strategies found for module '{args.module}'")
            return

        for mod, data in results.items():
            print(f"\n  {mod}:")
            if data.get('patterns'):
                print(f"    Curated patterns: {', '.join(data['patterns'])}")
            if data.get('successes'):
                print(f"    Successes ({len(data['successes'])}):")
                for s in data['successes'][:5]:
                    print(f"      {s['sorry']}: {s['strategy']}")
            if data.get('failures'):
                print(f"    Failures ({len(data['failures'])}):")
                for f in data['failures'][:5]:
                    print(f"      {f['sorry']}: {f['strategy']}")
        return

    if args.failed:
        failures = index.get('failed_strategies', [])
        if args.json:
            json.dump(failures, sys.stdout, indent=2, default=str)
            return

        if not failures:
            print("No failed strategies recorded.")
            return

        print(f"{len(failures)} failed strategies:\n")
        # Group by module
        by_module = defaultdict(list)
        for f in failures:
            by_module[f.get('module', 'unknown')].append(f)

        for mod, fails in sorted(by_module.items()):
            print(f"  {mod}:")
            for f in fails:
                print(f"    {f['sorry']} (session {f.get('session', '?')}): {f['strategy'][:80]}")
            print()
        return

    # Default: show full stats
    s = index.get('stats', {})
    print(f"Strategy index ({index.get('generated', '?')}):")
    print(f"  Curated patterns: {s.get('curated', 0)}")
    print(f"  Journal insights: {s.get('journal_insights', 0)}")
    print(f"  Successful attempts: {s.get('successful_attempts', 0)}")
    print(f"  Failed attempts: {s.get('failed_attempts', 0)}")
    print(f"  Activity events: {s.get('activity_events', 0)}")
    print(f"  Modules indexed: {len(index.get('by_module', {}))}")
    print(f"\nUse --for, --module, --failed, or --summary for queries")


if __name__ == '__main__':
    main()
