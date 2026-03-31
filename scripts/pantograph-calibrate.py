#!/usr/bin/env python3
"""
pantograph-calibrate.py — Empirical difficulty measurement from proof traces

Reads proof trace data from .sorry-db (populated by Pantograph integration or
sub-agent emit data) and computes measured difficulty scores.  Compares against
human-rated difficulty to detect calibration drift: over-estimated sorrys waste
agent time on low-hanging fruit, under-estimated ones cause stuck loops.

Complements calibrate-difficulty.py (which reads journal prose) by using
*quantitative* trace data: tactic count, dead-end count, elapsed seconds.

Usage:
  python3 scripts/pantograph-calibrate.py              # report to stdout
  python3 scripts/pantograph-calibrate.py --update      # write measured_difficulty + calibration to .sorry-db
  python3 scripts/pantograph-calibrate.py --session 115 # filter to a single session
  python3 scripts/pantograph-calibrate.py --json        # machine-readable JSON output
"""

import argparse
import json
import os
import re
import sys
import tempfile
from datetime import datetime


# ---------------------------------------------------------------------------
# Constants
# ---------------------------------------------------------------------------

DIFFICULTIES = ['trivial', 'easy', 'medium', 'hard', 'very-hard']
DIFFICULTY_ORDER = {d: i for i, d in enumerate(DIFFICULTIES)}

# Score formula weights
WEIGHT_TACTICS = 1.0
WEIGHT_DEAD_ENDS = 2.0
WEIGHT_ELAPSED = 0.1

# Score → difficulty bucket boundaries
SCORE_BUCKETS = [
    (5, 'trivial'),
    (15, 'easy'),
    (40, 'medium'),
    (100, 'hard'),
    (float('inf'), 'very-hard'),
]


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def load_db(path='.sorry-db'):
    """Load the sorry-db JSON file."""
    with open(path) as f:
        return json.load(f)


def save_db(db, path='.sorry-db'):
    """Atomically write updated sorry-db."""
    with tempfile.NamedTemporaryFile('w', dir=os.path.dirname(path) or '.',
                                     suffix='.sorry-db.tmp', delete=False) as tmp:
        json.dump(db, tmp, indent=2)
        tmp_path = tmp.name
    os.replace(tmp_path, path)


def score_to_difficulty(score):
    """Map a numeric score to a difficulty bucket."""
    for threshold, label in SCORE_BUCKETS:
        if score < threshold:
            return label
    return 'very-hard'


def compare_difficulty(rated, measured):
    """Compare rated vs measured difficulty.

    Returns 'accurate', 'over-estimated', or 'under-estimated'.
    'millennium' and 'unknown' are not comparable — returns None.
    """
    if rated not in DIFFICULTY_ORDER or measured not in DIFFICULTY_ORDER:
        return None
    ri = DIFFICULTY_ORDER[rated]
    mi = DIFFICULTY_ORDER[measured]
    if ri == mi:
        return 'accurate'
    elif ri > mi:
        return 'over-estimated'
    else:
        return 'under-estimated'


def parse_elapsed_from_strategy(strategy_str):
    """Try to extract elapsed seconds from strategy text.

    Sub-agent emit format: "120s -- 15 lines, exact? approach"
    Also tries: "2m30s", "elapsed: 45s", etc.
    """
    if not strategy_str:
        return None
    # Pattern: leading NNNs (e.g., "120s -- ...")
    m = re.match(r'^(\d+)s\b', strategy_str)
    if m:
        return int(m.group(1))
    # Pattern: "elapsed: NNNs" or "elapsed NNN"
    m = re.search(r'elapsed[:\s]+(\d+)\s*s', strategy_str, re.IGNORECASE)
    if m:
        return int(m.group(1))
    # Pattern: "NmNs" like "2m30s"
    m = re.search(r'(\d+)m(\d+)s', strategy_str)
    if m:
        return int(m.group(1)) * 60 + int(m.group(2))
    # Pattern: "NNs" anywhere in text
    m = re.search(r'\b(\d+)s\b', strategy_str)
    if m:
        val = int(m.group(1))
        # Avoid matching things like "4s ago" or version numbers
        if 5 <= val <= 36000:  # 5s to 10h — reasonable proof time
            return val
    return None


def parse_lines_from_strategy(strategy_str):
    """Try to extract line count from strategy text.

    Heuristic for tactics_tried when no explicit field exists.
    """
    if not strategy_str:
        return None
    m = re.search(r'(\d+)\s*lines?\b', strategy_str, re.IGNORECASE)
    if m:
        return int(m.group(1))
    return None


# ---------------------------------------------------------------------------
# Trace extraction
# ---------------------------------------------------------------------------

def extract_traces(sorry, session_filter=None):
    """Extract proof trace data from a sorry entry.

    Looks for:
    1. Explicit Pantograph fields: tactics_tried, dead_ends, elapsed, proof_trace
    2. Attempt history entries with embedded data
    3. Strategy strings with parseable timing data

    Returns a list of trace dicts, one per data source found.
    """
    traces = []

    # Source 1: Top-level Pantograph fields (future integration)
    tactics = sorry.get('tactics_tried')
    dead_ends = sorry.get('dead_ends')
    elapsed = sorry.get('elapsed')
    proof_trace = sorry.get('proof_trace')

    if any(v is not None for v in [tactics, dead_ends, elapsed]):
        trace = {
            'source': 'pantograph',
            'tactics_tried': tactics or 0,
            'dead_ends': dead_ends or 0,
            'elapsed': elapsed or 0,
        }
        if proof_trace:
            trace['proof_trace'] = proof_trace
        traces.append(trace)

    # Source 2: Attempt history entries
    for attempt in sorry.get('attempt_history', []):
        if session_filter is not None and attempt.get('session') != session_filter:
            continue

        # Check for structured fields in attempts
        a_tactics = attempt.get('tactics_tried')
        a_dead_ends = attempt.get('dead_ends')
        a_elapsed = attempt.get('elapsed')

        # Parse from strategy string if not explicit
        strategy = attempt.get('strategy', '')
        reason = attempt.get('reason', '')
        combined_text = f"{strategy} {reason}"

        if a_elapsed is None:
            a_elapsed = parse_elapsed_from_strategy(combined_text)

        if a_tactics is None:
            lines = attempt.get('lines_written') or parse_lines_from_strategy(combined_text)
            if lines is not None:
                # Rough heuristic: ~1.5 tactics per line of proof
                a_tactics = int(lines * 1.5)

        if a_dead_ends is None:
            # Count failure indicators in text
            fail_indicators = len(re.findall(
                r'\b(fail|stuck|error|regression|broke|reverted|dead.?end)\b',
                combined_text, re.IGNORECASE
            ))
            if fail_indicators > 0:
                a_dead_ends = fail_indicators

        if any(v is not None for v in [a_tactics, a_dead_ends, a_elapsed]):
            trace = {
                'source': f"attempt_session_{attempt.get('session', '?')}",
                'session': attempt.get('session'),
                'result': attempt.get('result', '?'),
                'tactics_tried': a_tactics or 0,
                'dead_ends': a_dead_ends or 0,
                'elapsed': a_elapsed or 0,
            }
            traces.append(trace)

    return traces


def compute_score(trace):
    """Compute difficulty score from a trace dict."""
    return (
        trace.get('tactics_tried', 0) * WEIGHT_TACTICS
        + trace.get('dead_ends', 0) * WEIGHT_DEAD_ENDS
        + trace.get('elapsed', 0) * WEIGHT_ELAPSED
    )


# ---------------------------------------------------------------------------
# Main pipeline
# ---------------------------------------------------------------------------

def analyze(db, session_filter=None):
    """Analyze all sorrys with trace data.

    Returns a list of result dicts sorted by score descending.
    """
    results = []

    for sorry in db.get('sorrys', []):
        traces = extract_traces(sorry, session_filter=session_filter)
        if not traces:
            continue

        # Use the best trace (prefer pantograph source, then most recent attempt)
        best = None
        for t in traces:
            if t['source'] == 'pantograph':
                best = t
                break
        if best is None:
            # Pick the trace with highest score (most data)
            best = max(traces, key=compute_score)

        score = compute_score(best)
        if score == 0:
            # No actual data — skip
            continue

        measured = score_to_difficulty(score)
        rated = sorry.get('difficulty', 'unknown')
        calibration = compare_difficulty(rated, measured)

        results.append({
            'name': sorry.get('name', sorry.get('decl_name', '?')),
            'decl_name': sorry.get('decl_name', '?'),
            'file': sorry.get('file', '?'),
            'status': sorry.get('status', '?'),
            'rated': rated,
            'measured': measured,
            'score': round(score, 1),
            'tactics_tried': best.get('tactics_tried', 0),
            'dead_ends': best.get('dead_ends', 0),
            'elapsed': best.get('elapsed', 0),
            'calibration': calibration,
            'source': best.get('source', '?'),
        })

    results.sort(key=lambda r: r['score'], reverse=True)
    return results


def update_db(db, results):
    """Write measured_difficulty and calibration back into sorry-db entries."""
    # Build lookup by decl_name
    result_map = {r['decl_name']: r for r in results}

    updated = 0
    for sorry in db.get('sorrys', []):
        dn = sorry.get('decl_name', '')
        if dn not in result_map:
            continue
        r = result_map[dn]
        sorry['measured_difficulty'] = r['measured']
        sorry['measured_score'] = r['score']
        if r['calibration'] is not None:
            sorry['calibration'] = r['calibration']
        updated += 1

    return updated


def format_markdown(results):
    """Format results as a markdown table suitable for journal inclusion."""
    lines = []
    lines.append('## Proof metrics (Pantograph-measured)')
    lines.append('')

    if not results:
        lines.append('No proof trace data found in .sorry-db.')
        lines.append('')
        lines.append('Proof traces are populated by:')
        lines.append('- Pantograph integration (tactics_tried, dead_ends, elapsed fields)')
        lines.append('- Sub-agent emit data parsed from attempt_history strategy strings')
        lines.append('- Manual attempt-log.py entries with --lines-written')
        return '\n'.join(lines)

    lines.append('| Sorry | Rated | Measured | Tactics | Dead ends | Time | Calibration |')
    lines.append('|-------|-------|----------|---------|-----------|------|-------------|')

    for r in results:
        name = r['name']
        # Truncate long names
        if len(name) > 40:
            name = name[:37] + '...'

        elapsed_str = format_elapsed(r['elapsed'])
        cal_str = r['calibration'] or 'n/a'

        lines.append(
            f"| `{name}` | {r['rated']} | {r['measured']} "
            f"| {r['tactics_tried']} | {r['dead_ends']} "
            f"| {elapsed_str} | {cal_str} |"
        )

    lines.append('')

    # Summary statistics
    calibrated = [r for r in results if r['calibration'] is not None]
    if calibrated:
        accurate = sum(1 for r in calibrated if r['calibration'] == 'accurate')
        over = sum(1 for r in calibrated if r['calibration'] == 'over-estimated')
        under = sum(1 for r in calibrated if r['calibration'] == 'under-estimated')
        total = len(calibrated)
        lines.append(
            f'Calibration: {accurate}/{total} accurate, '
            f'{over}/{total} over-estimated, {under}/{total} under-estimated'
        )

        if total > 0:
            accuracy_pct = round(100 * accurate / total)
            lines.append(f'Accuracy rate: {accuracy_pct}%')

        # Flag worst miscalibrations
        worst_under = [r for r in calibrated if r['calibration'] == 'under-estimated']
        if worst_under:
            worst_under.sort(key=lambda r: r['score'], reverse=True)
            top = worst_under[0]
            lines.append(
                f'Worst under-estimate: `{top["decl_name"]}` '
                f'(rated {top["rated"]}, measured {top["measured"]}, score {top["score"]})'
            )
    else:
        lines.append(
            f'{len(results)} sorrys with trace data, '
            f'none with comparable difficulty ratings.'
        )

    return '\n'.join(lines)


def format_elapsed(seconds):
    """Format seconds into human-readable duration."""
    if seconds == 0:
        return '-'
    if seconds < 60:
        return f'{seconds}s'
    if seconds < 3600:
        m = seconds // 60
        s = seconds % 60
        return f'{m}m{s}s' if s else f'{m}m'
    h = seconds // 3600
    m = (seconds % 3600) // 60
    return f'{h}h{m}m' if m else f'{h}h'


def format_json(results):
    """Format results as JSON."""
    return json.dumps({
        'generated': datetime.now().isoformat(),
        'count': len(results),
        'results': results,
        'summary': compute_summary(results),
    }, indent=2)


def compute_summary(results):
    """Compute summary statistics."""
    calibrated = [r for r in results if r['calibration'] is not None]
    if not calibrated:
        return {
            'total_with_traces': len(results),
            'total_calibrated': 0,
        }
    return {
        'total_with_traces': len(results),
        'total_calibrated': len(calibrated),
        'accurate': sum(1 for r in calibrated if r['calibration'] == 'accurate'),
        'over_estimated': sum(1 for r in calibrated if r['calibration'] == 'over-estimated'),
        'under_estimated': sum(1 for r in calibrated if r['calibration'] == 'under-estimated'),
        'accuracy_pct': round(
            100 * sum(1 for r in calibrated if r['calibration'] == 'accurate') / len(calibrated)
        ) if calibrated else 0,
        'avg_score': round(
            sum(r['score'] for r in results) / len(results), 1
        ) if results else 0,
    }


# ---------------------------------------------------------------------------
# CLI
# ---------------------------------------------------------------------------

def main():
    parser = argparse.ArgumentParser(
        description='Empirical difficulty measurement from proof traces',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Score formula:
  score = (tactics_tried * 1.0) + (dead_ends * 2.0) + (elapsed_seconds * 0.1)

Difficulty buckets:
  0-5     trivial
  5-15    easy
  15-40   medium
  40-100  hard
  100+    very-hard

Data sources (checked in priority order):
  1. Pantograph fields: tactics_tried, dead_ends, elapsed (future integration)
  2. Attempt history: lines_written, strategy text with timing
  3. Strategy string parsing: "120s -- 15 lines, ..." format from sub-agent emits
""")
    parser.add_argument('--session', type=int, default=None,
                        help='Filter to traces from a specific session number')
    parser.add_argument('--json', action='store_true',
                        help='Output machine-readable JSON')
    parser.add_argument('--update', action='store_true',
                        help='Write measured_difficulty and calibration back to .sorry-db')
    parser.add_argument('--db', default='.sorry-db',
                        help='Path to sorry-db file (default: .sorry-db)')
    parser.add_argument('--summary', action='store_true',
                        help='One-line summary for session briefing')
    args = parser.parse_args()

    if not os.path.exists(args.db):
        print(f'Error: {args.db} not found', file=sys.stderr)
        sys.exit(1)

    db = load_db(args.db)
    results = analyze(db, session_filter=args.session)

    if args.summary:
        if not results:
            print('Pantograph calibration: no proof trace data found')
        else:
            summary = compute_summary(results)
            cal = summary.get('total_calibrated', 0)
            acc = summary.get('accurate', 0)
            print(
                f"Pantograph calibration: {len(results)} traces, "
                f"{cal} calibrated ({acc} accurate), "
                f"avg score {summary.get('avg_score', 0)}"
            )
        return

    if args.update:
        count = update_db(db, results)
        save_db(db, args.db)
        print(f'Updated {count} entries in {args.db}')
        if not args.json:
            print()
            print(format_markdown(results))
        return

    if args.json:
        print(format_json(results))
    else:
        print(format_markdown(results))


if __name__ == '__main__':
    main()
