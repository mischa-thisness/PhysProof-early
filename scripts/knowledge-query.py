#!/usr/bin/env python3
"""
knowledge-query.py — Unified knowledge query across all PhysProof data stores.

Merges results from 6 stores into a single view per target:
  - .sorry-db (status, difficulty, attempt_history, blocks)
  - .strategy-index.json (strategies with effectiveness)
  - .contagion-db (poison graph)
  - JOURNAL/activity.log (event timeline)
  - target-knowledge.py (dead ends, patterns, questions)
  - .emission-compliance.json (emission quality)

Usage:
  python3 scripts/knowledge-query.py --target integralBounded
  python3 scripts/knowledge-query.py --target integralBounded --json
  python3 scripts/knowledge-query.py --target integralBounded --brief
"""

import argparse
import json
import os
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent


def load_json(path):
    try:
        return json.loads(Path(path).read_text())
    except Exception:
        return {}


def query_sorry_db(target):
    """Direct lookup in .sorry-db."""
    db = load_json(PROJECT_ROOT / '.sorry-db')
    for s in db.get('sorrys', []):
        if s.get('decl_name', '') == target or target in s.get('name', ''):
            return s
    return None


def query_contagion(target):
    """Check contagion status."""
    db = load_json(PROJECT_ROOT / '.contagion-db')

    result = {'poisoned_by': [], 'poisons': [], 'severity': None}

    for chain in db.get('chains', []):
        if chain.get('name') == target:
            result['poisons'] = chain.get('direct_user_names', [])
            result['severity'] = chain.get('severity')
        if target in chain.get('direct_user_names', []):
            result['poisoned_by'].append(chain.get('name'))

    return result


def query_strategy_index(target):
    """Check strategy index for relevant strategies."""
    idx = load_json(PROJECT_ROOT / '.strategy-index.json')

    relevant = {
        'recommended': [],
        'avoid': [],
    }

    # Check successful strategies
    for s in idx.get('successful_strategies', []):
        if target in str(s):
            relevant['recommended'].append(s)

    # Check failed strategies
    for s in idx.get('failed_strategies', []):
        if target in str(s):
            relevant['avoid'].append(s)

    # Check by module
    sorry = query_sorry_db(target)
    if sorry:
        file_path = sorry.get('file', '')
        module = '/'.join(file_path.split('/')[1:3]) if '/' in file_path else ''
        module_data = idx.get('by_module', {}).get(module, {})
        if module_data:
            relevant['module_patterns'] = module_data.get('patterns', [])[:5]

    return relevant


def query_activity_log(target):
    """Search activity.log for target mentions."""
    log_path = PROJECT_ROOT / 'JOURNAL' / 'activity.log'
    if not log_path.is_file():
        return []

    events = []
    line_re = re.compile(r'^\[(\d{2}:\d{2}:\d{2})\]\s+(\S+)\s*\|\s*(.*?)\s*\|\s*(.*)')

    for line in log_path.read_text().splitlines():
        if target not in line:
            continue
        m = line_re.match(line.rstrip())
        if m:
            time_str, event_type, context, payload = m.groups()
            events.append({
                'time': time_str,
                'type': event_type.strip(),
                'context': context.strip(),
                'payload': payload.strip()[:150],
            })

    return events[-20:]  # Last 20 mentions


def query_target_knowledge(target):
    """Run target-knowledge.py for dead ends and patterns."""
    try:
        result = subprocess.run(
            ['python3', 'scripts/target-knowledge.py', '--name', target, '--json'],
            capture_output=True, text=True, timeout=30,
            cwd=str(PROJECT_ROOT)
        )
        if result.returncode == 0 and result.stdout.strip():
            return json.loads(result.stdout)
    except Exception:
        pass
    return {}


def merge_results(target, sorry, contagion, strategies, activity, knowledge):
    """Merge all query results into a unified view."""
    result = {
        'target': target,
        'sorry_db': None,
        'contagion': contagion,
        'strategies': strategies,
        'activity_events': activity,
        'knowledge': knowledge,
        'cross_store_insights': [],
    }

    if sorry:
        result['sorry_db'] = {
            'status': sorry.get('status'),
            'difficulty': sorry.get('difficulty'),
            'file': sorry.get('file'),
            'line': sorry.get('line'),
            'attempts': sorry.get('attempts', 0),
            'blocks': sorry.get('blocks', []),
            'blocked_by': sorry.get('blocked_by', []),
            'attempt_history': sorry.get('attempt_history', [])[-5:],  # Last 5
            'tags': sorry.get('tags', []),
        }

    # ── Cross-store insights ──
    insights = []

    # Insight: poisoned + failed attempts = maybe caused by poisoning
    if contagion.get('poisoned_by') and sorry and sorry.get('attempts', 0) >= 2:
        insights.append(
            f"CORRELATION: {sorry.get('attempts')} failed attempts AND poisoned by "
            f"{', '.join(contagion['poisoned_by'][:3])} -- failures may be caused by contagious sorry"
        )

    # Insight: high unblock count + high difficulty = high-value target
    if sorry and len(sorry.get('blocks', [])) >= 3 and sorry.get('difficulty') in ('hard', 'very-hard'):
        insights.append(
            f"HIGH-VALUE TARGET: rated {sorry.get('difficulty')} but unblocks "
            f"{len(sorry.get('blocks', []))} downstream -- consider investing despite difficulty"
        )

    # Insight: stuck + no strategies tried = need more research
    if sorry and sorry.get('status') == 'stuck' and not strategies.get('recommended'):
        insights.append(
            "UNEXPLORED: marked stuck but no successful strategies found in index -- "
            "may need fundamentally different approach"
        )

    # Insight: many activity events but no proved = friction point
    attempt_events = [e for e in activity if e['type'] in ('attempt', 'strategy')]
    proved_events = [e for e in activity if e['type'] == 'proved']
    if len(attempt_events) >= 5 and not proved_events:
        insights.append(
            f"FRICTION: {len(attempt_events)} attempt/strategy events but 0 proved -- "
            "systematic blocker suspected"
        )

    result['cross_store_insights'] = insights
    return result


def format_report(result):
    """Format unified knowledge report."""
    lines = []
    lines.append(f"  Knowledge: {result['target']}")
    lines.append(f"  {'='*55}")

    # Sorry DB
    s = result.get('sorry_db')
    if s:
        lines.append(f"  Status: {s['status']}  |  Difficulty: {s['difficulty']}  |  Attempts: {s['attempts']}")
        lines.append(f"  File: {s['file']}:{s.get('line', '?')}")
        if s.get('blocks'):
            lines.append(f"  Unblocks: {', '.join(s['blocks'][:5])}")
        if s.get('blocked_by'):
            lines.append(f"  Blocked by: {', '.join(s['blocked_by'][:5])}")
    else:
        lines.append(f"  (not found in sorry-db)")

    # Contagion
    c = result.get('contagion', {})
    if c.get('poisoned_by'):
        lines.append(f"  POISONED by: {', '.join(c['poisoned_by'][:3])}")
    if c.get('poisons'):
        lines.append(f"  Poisons: {len(c['poisons'])} downstream declarations")

    # Strategies
    strat = result.get('strategies', {})
    if strat.get('recommended'):
        lines.append(f"\n  Recommended strategies ({len(strat['recommended'])}):")
        for s in strat['recommended'][:3]:
            lines.append(f"    + {str(s)[:100]}")
    if strat.get('avoid'):
        lines.append(f"\n  Strategies to AVOID ({len(strat['avoid'])}):")
        for s in strat['avoid'][:3]:
            lines.append(f"    - {str(s)[:100]}")

    # Activity timeline
    activity = result.get('activity_events', [])
    if activity:
        lines.append(f"\n  Activity timeline ({len(activity)} events):")
        for e in activity[-5:]:
            lines.append(f"    [{e['time']}] {e['type']:15s} {e['payload'][:80]}")

    # Cross-store insights
    insights = result.get('cross_store_insights', [])
    if insights:
        lines.append(f"\n  Cross-store insights:")
        for i in insights:
            lines.append(f"    * {i}")

    # Attempt history
    if s and s.get('attempt_history'):
        lines.append(f"\n  Recent attempts:")
        for a in s['attempt_history'][-3:]:
            lines.append(f"    Session {a.get('session', '?')}: {a.get('strategy', '?')[:60]} -> {a.get('result', '?')}")

    return '\n'.join(lines)


def main():
    parser = argparse.ArgumentParser(description='Unified knowledge query')
    parser.add_argument('--target', required=True, help='Sorry/declaration name to query')
    parser.add_argument('--json', action='store_true', help='JSON output')
    parser.add_argument('--brief', action='store_true', help='Brief summary')
    args = parser.parse_args()

    target = args.target

    # Run queries in parallel
    with ThreadPoolExecutor(max_workers=5) as pool:
        futures = {
            pool.submit(query_sorry_db, target): 'sorry',
            pool.submit(query_contagion, target): 'contagion',
            pool.submit(query_strategy_index, target): 'strategies',
            pool.submit(query_activity_log, target): 'activity',
            pool.submit(query_target_knowledge, target): 'knowledge',
        }

        results = {}
        for future in as_completed(futures):
            key = futures[future]
            try:
                results[key] = future.result()
            except Exception as e:
                results[key] = {} if key != 'activity' else []

    merged = merge_results(
        target,
        results.get('sorry'),
        results.get('contagion', {}),
        results.get('strategies', {}),
        results.get('activity', []),
        results.get('knowledge', {}),
    )

    if args.json:
        json.dump(merged, sys.stdout, indent=2, default=str)
        print()
    elif args.brief:
        s = merged.get('sorry_db')
        if s:
            print(f"  {target}: {s['status']} ({s['difficulty']}) | {s['attempts']} attempts | unblocks {len(s.get('blocks', []))}")
        insights = merged.get('cross_store_insights', [])
        for i in insights:
            print(f"    * {i}")
    else:
        print(format_report(merged))


if __name__ == '__main__':
    main()
