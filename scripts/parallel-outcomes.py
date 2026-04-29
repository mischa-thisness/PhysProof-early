#!/usr/bin/env python3
"""parallel-outcomes.py — strategy × target × result matrix.

Scans .sorry-db attempt_history for parallel:* entries and builds a matrix
showing which strategies (mathlib-lookup / direct / decomposition /
alternative / counterexample / mathlib:make-prove-dispatched) succeeded
on which targets over recent sessions.

Output:
  .parallel-outcomes.json — machine-readable; consumed by the briefing
                            composer's strategy-card helper.
  stdout (default)        — compact markdown table.

Session 311 (O3): lets us tell the strategy-card briefing helper
"Agent A has 4/5 success rate on mathlib-lookup; Agent C has 0/3 on
decomposition" — surfacing which strategies are actually paying off vs.
which are consuming tokens with no landings.

Usage:
  python3 scripts/parallel-outcomes.py              # markdown summary
  python3 scripts/parallel-outcomes.py --json       # write JSON and exit
  python3 scripts/parallel-outcomes.py --last 10    # last N sessions only
"""

import argparse
import json
import os
import sys
from collections import defaultdict
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
os.chdir(PROJECT_ROOT)

STRATEGIES = [
    'mathlib-lookup',
    'direct',
    'decomposition',
    'alternative',
    'counterexample',
    'make-prove-dispatched',
    'POSTMORTEM',
    'exhausted-gate',
]

SUCCESS_RESULTS = {'success', 'proved'}
PARTIAL_RESULTS = {'partial'}
FAIL_RESULTS = {'fail', 'failed'}


def load_sorry_db():
    with open('.sorry-db') as f:
        return json.load(f)


def parse_parallel_strategy(raw):
    """Extract the strategy family from a 'parallel:<family>:<detail>' string.
    Returns (family, detail) or (None, None)."""
    if not raw or not raw.lower().startswith('parallel:'):
        return (None, None)
    parts = raw.split(':', 2)
    if len(parts) >= 2:
        family = parts[1].strip().lower()
        detail = parts[2].strip() if len(parts) >= 3 else ''
        return (family, detail)
    return (None, None)


def collect_outcomes(sorry_db, last_n_sessions=None):
    """Walk attempt_history; group by target × strategy-family.
    Returns a nested dict: { target_name: { family: {counts...} } }."""
    if last_n_sessions is not None:
        # Determine the session number floor.
        max_session = 0
        for s in sorry_db.get('sorrys', []):
            for a in (s.get('attempt_history', []) or []):
                sess = a.get('session')
                if isinstance(sess, int):
                    max_session = max(max_session, sess)
                elif isinstance(sess, str) and sess.isdigit():
                    max_session = max(max_session, int(sess))
        floor = max(0, max_session - last_n_sessions + 1)
    else:
        floor = 0

    per_target = defaultdict(lambda: defaultdict(
        lambda: {'success': 0, 'partial': 0, 'fail': 0, 'total': 0,
                 'last_session': 0, 'last_result': None,
                 'last_detail': ''}))
    per_family = defaultdict(
        lambda: {'success': 0, 'partial': 0, 'fail': 0, 'total': 0,
                 'targets_seen': set()})
    per_session = defaultdict(lambda: {'dispatches': 0, 'landings': 0})
    # Session-356 instrumentation: track strategy diversity per (target, session)
    # so we can observe whether the post-s356 ASSIGNED-strategy framing in
    # parallel-prove.sh produces the intended 3-distinct-families on hot
    # targets, vs. the pre-s356 FORBIDDEN framing's convergence failure mode.
    # `per_dispatch[(target, session)] = set(family, family, ...)`
    per_dispatch = defaultdict(set)

    for s in sorry_db.get('sorrys', []):
        name = s.get('decl_name', s.get('name', ''))
        if not name:
            continue
        for a in (s.get('attempt_history', []) or []):
            strategy = a.get('strategy') or ''
            family, detail = parse_parallel_strategy(strategy)
            if not family:
                continue

            sess_raw = a.get('session', 0)
            try:
                sess = int(sess_raw) if sess_raw else 0
            except (ValueError, TypeError):
                sess = 0
            if sess < floor:
                continue

            result = (a.get('result') or '').lower()
            bucket = ('success' if result in SUCCESS_RESULTS
                      else 'partial' if result in PARTIAL_RESULTS
                      else 'fail')

            per_target[name][family][bucket] += 1
            per_target[name][family]['total'] += 1
            if sess > per_target[name][family]['last_session']:
                per_target[name][family]['last_session'] = sess
                per_target[name][family]['last_result'] = bucket
                per_target[name][family]['last_detail'] = (detail[:120]
                                                           if detail else '')

            per_family[family][bucket] += 1
            per_family[family]['total'] += 1
            per_family[family]['targets_seen'].add(name)

            per_session[sess]['dispatches'] += 1
            if bucket == 'success':
                per_session[sess]['landings'] += 1

            per_dispatch[(name, sess)].add(family)

    return per_target, per_family, per_session, per_dispatch


def render_markdown(per_target, per_family, per_session, per_dispatch, last_n_sessions):
    lines = []
    scope = (f"last {last_n_sessions} sessions"
             if last_n_sessions else "all sessions")
    lines.append(f"# Parallel-dispatch outcomes ({scope})")
    lines.append('')

    # Per-family summary
    lines.append("## Strategy family effectiveness")
    lines.append('')
    lines.append("| Family | Total | Success | Partial | Fail | Success rate | Targets |")
    lines.append("|--------|-------|---------|---------|------|--------------|---------|")
    families_sorted = sorted(per_family.items(),
                             key=lambda x: -x[1]['total'])
    for family, counts in families_sorted:
        if counts['total'] == 0:
            continue
        rate = counts['success'] / counts['total'] * 100 if counts['total'] else 0
        lines.append(
            f"| {family} | {counts['total']} | {counts['success']} | "
            f"{counts['partial']} | {counts['fail']} | {rate:.0f}% | "
            f"{len(counts['targets_seen'])} |"
        )
    lines.append('')

    # Per-session dispatch yield
    if per_session:
        lines.append("## Per-session dispatch yield")
        lines.append('')
        lines.append("| Session | Dispatches | Landings | Yield |")
        lines.append("|---------|------------|----------|-------|")
        for sess in sorted(per_session.keys(), reverse=True)[:10]:
            s = per_session[sess]
            yld = s['landings'] / s['dispatches'] * 100 if s['dispatches'] else 0
            lines.append(
                f"| {sess} | {s['dispatches']} | {s['landings']} | {yld:.0f}% |"
            )
        lines.append('')

    # Under-performing targets (no success across any family)
    if per_target:
        lines.append("## Hot targets (≥ 2 fails, 0 landings)")
        lines.append('')
        hot_rows = []
        for name, families in per_target.items():
            total_fails = sum(f['fail'] for f in families.values())
            total_successes = sum(f['success'] for f in families.values())
            if total_fails >= 2 and total_successes == 0:
                tried = ', '.join(families.keys())
                hot_rows.append((total_fails, name, tried))
        hot_rows.sort(reverse=True)
        if hot_rows:
            lines.append("| Target | Fails | Strategies tried |")
            lines.append("|--------|-------|------------------|")
            for fails, name, tried in hot_rows[:15]:
                lines.append(f"| `{name}` | {fails} | {tried} |")
        else:
            lines.append("_(no hot targets — all targets either proved or not yet dispatched)_")
        lines.append('')

    # Strategy-diversity per dispatch (session-356 instrumentation).
    # Hot-target dispatches (≥3 agents) target diversity = 3. Pre-s356 the
    # FORBIDDEN-strategy framing produced convergence (multiple agents
    # collapsing to one family); post-s356 the ASSIGNED-strategy framing
    # is intended to produce 3 distinct families. Watch the rolling average
    # across the next ~10 hot-target dispatches.
    if per_dispatch:
        recent = sorted(per_dispatch.items(),
                        key=lambda kv: (-kv[0][1], kv[0][0]))[:15]
        # Filter to dispatches with ≥3 agents (i.e. ≥3 attempt rows in
        # parallel:* in the same session; collapsed sets reveal convergence).
        # Approximation: a dispatch with ≥2 entries can show diversity.
        hot_dispatches = [
            ((target, sess), fams) for (target, sess), fams in recent
            if len(per_target.get(target, {})) >= 1
        ]
        if hot_dispatches:
            lines.append("## Strategy diversity per dispatch (s356 watch)")
            lines.append('')
            lines.append("Target diversity = 3 distinct families per hot-target dispatch. "
                         "Convergence (diversity = 1) is the failure mode the s356 "
                         "ASSIGNED framing was intended to fix.")
            lines.append('')
            lines.append("| Session | Target | Families fired | Diversity |")
            lines.append("|---------|--------|----------------|-----------|")
            for (target, sess), fams in hot_dispatches[:12]:
                fams_str = ', '.join(sorted(fams)) or '-'
                lines.append(
                    f"| {sess} | `{target}` | {fams_str} | {len(fams)} |"
                )
            lines.append('')

    return '\n'.join(lines)


def build_json_output(per_target, per_family, per_session, per_dispatch,
                      last_n_sessions):
    """Produce the JSON payload for briefing-helper consumption."""
    # Diversity rolling average — watch s356 ASSIGNED framing's effect.
    diversity_samples = sorted(
        ((sess, target, sorted(fams)) for (target, sess), fams in per_dispatch.items()),
        key=lambda t: -t[0],
    )
    avg_diversity = (
        sum(len(s[2]) for s in diversity_samples) / len(diversity_samples)
        if diversity_samples else 0.0
    )
    return {
        'scope': (f'last-{last_n_sessions}-sessions'
                  if last_n_sessions else 'all-sessions'),
        'per_family': {
            family: {
                'total': counts['total'],
                'success': counts['success'],
                'partial': counts['partial'],
                'fail': counts['fail'],
                'success_rate': (counts['success'] / counts['total']
                                 if counts['total'] else 0.0),
                'targets_seen': sorted(counts['targets_seen']),
            }
            for family, counts in per_family.items()
        },
        'per_session': {
            str(sess): dict(s)
            for sess, s in sorted(per_session.items(), reverse=True)
        },
        'per_target': {
            name: {
                family: {
                    k: v for k, v in counts.items()
                    if k in ('success', 'partial', 'fail', 'total',
                             'last_session', 'last_result', 'last_detail')
                }
                for family, counts in families.items()
            }
            for name, families in per_target.items()
        },
        'hot_targets': [
            {
                'name': name,
                'fails': sum(f['fail'] for f in families.values()),
                'families_tried': sorted(families.keys()),
            }
            for name, families in per_target.items()
            if (sum(f['fail'] for f in families.values()) >= 2
                and sum(f['success'] for f in families.values()) == 0)
        ],
        # Session-356 instrumentation: strategy diversity per dispatch.
        # Hot-target dispatches target diversity = 3. Convergence to 1 was
        # the FORBIDDEN-framing failure mode the s356 audit reframed.
        'dispatch_diversity': {
            'samples': [
                {'session': sess, 'target': target, 'families': fams,
                 'diversity': len(fams)}
                for sess, target, fams in diversity_samples[:30]
            ],
            'avg_diversity_recent': round(avg_diversity, 2),
            'sample_count': len(diversity_samples),
            'note': ('s356 baseline. Watch the rolling avg as new '
                     'parallel:* dispatches accumulate; ASSIGNED-strategy '
                     'framing intends diversity → 3 on hot targets.'),
        },
    }


def main():
    ap = argparse.ArgumentParser(description='Parallel-dispatch outcomes matrix')
    ap.add_argument('--json', action='store_true',
                    help='Write .parallel-outcomes.json and print markdown')
    ap.add_argument('--json-only', action='store_true',
                    help='Write JSON, no stdout')
    ap.add_argument('--last', type=int,
                    help='Restrict to last N sessions')
    args = ap.parse_args()

    if not os.path.exists('.sorry-db'):
        print("ERROR: .sorry-db not found (run `make scan` first)",
              file=sys.stderr)
        return 1

    sorry_db = load_sorry_db()
    per_target, per_family, per_session, per_dispatch = collect_outcomes(
        sorry_db, last_n_sessions=args.last)

    # Always write JSON (cheap, briefing helpers read it).
    payload = build_json_output(per_target, per_family, per_session,
                                per_dispatch, args.last)
    with open('.parallel-outcomes.json', 'w') as f:
        json.dump(payload, f, indent=2)

    if args.json_only:
        return 0

    print(render_markdown(per_target, per_family, per_session, per_dispatch,
                          args.last))

    if args.json:
        print(f"\n(.parallel-outcomes.json written — "
              f"{len(payload['per_family'])} families, "
              f"{len(payload['hot_targets'])} hot targets)")

    return 0


if __name__ == '__main__':
    sys.exit(main())
