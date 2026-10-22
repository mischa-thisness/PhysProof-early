#!/usr/bin/env python3
"""
retrospective.py — Meta-learning loop for PhysProof.

Checks whether the system's own predictions were correct:
  - Target prediction accuracy: were top-ranked targets actually proved?
  - Difficulty prediction accuracy: did ratings match outcomes?
  - Strategy recommendation accuracy: did suggested strategies work?
  - Emission compliance trend: is emission quality improving?
  - Journal quality trend: are journals getting better?

Accumulates learning across sessions in .retrospective.json.

Usage:
  python3 scripts/retrospective.py                      # run analysis
  python3 scripts/retrospective.py --summary            # one-line for briefing
  python3 scripts/retrospective.py --json               # machine-readable
  python3 scripts/retrospective.py --session N          # record for session N
"""

import argparse
import glob
import json
import os
import re
import sys
from datetime import datetime
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
RETRO_DB = PROJECT_ROOT / ".retrospective.json"

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _atomic_json import write_json  # noqa: E402
SORRY_DB = PROJECT_ROOT / ".sorry-db"
BRIEFING = PROJECT_ROOT / ".session-briefing.md"
COMPLIANCE_DB = PROJECT_ROOT / ".emission-compliance.json"
ACTIVITY_LOG = PROJECT_ROOT / "JOURNAL" / "activity.log"


def load_json(path):
    try:
        return json.loads(Path(path).read_text())
    except Exception:
        return {}


def load_retro_db():
    db = load_json(RETRO_DB)
    if not db:
        db = {
            'sessions': [],
            # s887: the legacy top-level 'target_accuracy'/'difficulty_accuracy'
            # arrays were initialized here and never appended anywhere — dead
            # schema that read as "instrument broken for 100 sessions" to the
            # s887 archaeology. Removed (zero consumers, grepped). The REAL
            # data is the per-session records below — and their meaning stands
            # corrected: both extractors work, so hit_rate 0.0 across 100
            # sessions is the regime deadlock MEASURED (predictions = the
            # declined sorry pool; proofs = arc theorems; zero overlap), not
            # a name-matcher failure.
            'updated': None,
        }
    return db


def save_retro_db(db):
    db['updated'] = datetime.now().isoformat()
    write_json(RETRO_DB, db, indent=2)


def extract_briefing_targets(briefing_path):
    """Extract top targets from .session-briefing.md."""
    if not briefing_path.is_file():
        return []

    content = briefing_path.read_text()
    targets = []

    # Look for target recommendations (various formats)
    for m in re.finditer(r'[→>]\s*\d+\.\s+(?:theorem|lemma|def)\s+(\S+)', content):
        targets.append(m.group(1))

    # Also try backtick-quoted names after numbered items
    for m in re.finditer(r'\d+\.\s+`([^`]+)`', content):
        targets.append(m.group(1))

    return targets[:10]  # Top 10


def extract_proved_this_session(session_num: int | None = None):
    """Find what was proved in the given session from the activity-log corpus.

    Falls back to the most recent sane session when session_num is None.
    Uses the shared `activity_log` reader so archive data is included.
    The legacy implementation walked only the current activity.log and
    used `session_start` as the boundary — which silently returned the
    whole log whenever start-session.sh forgot to emit that event.
    """
    try:
        import sys as _sys
        _sys.path.insert(0, str(Path(__file__).resolve().parent))
        from activity_log import iter_events  # type: ignore
    except ImportError:
        return _legacy_extract_proved()

    by_session: dict[int, list[str]] = {}
    for e in iter_events(include_archive=True, event_types={"proved"}):
        sid = e.get("session_id")
        if sid is None or not isinstance(sid, int) or sid < 0 or sid >= 10000:
            continue
        if session_num is not None and sid != session_num:
            continue
        target = e.get("target", "")
        if target:
            by_session.setdefault(sid, []).append(target)
    if not by_session:
        return []
    target_sid = session_num if session_num is not None else max(by_session)
    return by_session.get(target_sid, [])


def _legacy_extract_proved():
    """Fallback: parse JOURNAL/activity.log directly."""
    if not ACTIVITY_LOG.is_file():
        return []
    proved = []
    last_start = -1
    lines = ACTIVITY_LOG.read_text().splitlines()
    for i, line in enumerate(lines):
        if 'session_start' in line:
            last_start = i
    for line in lines[max(0, last_start):]:
        m = re.match(r'\[[\d:]+\]\s+proved\s+\|\s+(\S+)', line)
        if m:
            proved.append(m.group(1))
    return proved


def compute_target_accuracy(predicted_targets, proved_targets):
    """How many predicted targets were actually proved?"""
    if not predicted_targets:
        return {'predicted': 0, 'proved': 0, 'hit_rate': 0, 'hits': [], 'misses': []}

    proved_set = set(proved_targets)
    hits = [t for t in predicted_targets if t in proved_set]
    misses = [t for t in predicted_targets if t not in proved_set]

    return {
        'predicted': len(predicted_targets),
        'proved': len(proved_targets),
        'hit_rate': round(len(hits) / len(predicted_targets), 3) if predicted_targets else 0,
        'hits': hits,
        'misses': misses[:5],
    }


def compute_difficulty_accuracy():
    """Compare difficulty ratings vs outcomes for recently proved sorrys."""
    db = load_json(SORRY_DB)
    results = []

    for s in db.get('sorrys', []):
        if s.get('status') != 'done':
            continue
        history = s.get('attempt_history') or []
        if not history:
            continue

        # Last attempt should be successful
        last = history[-1]
        if last.get('result') != 'success':
            continue

        difficulty = s.get('difficulty', 'unknown')
        total_attempts = len(history)
        failed_attempts = sum(1 for a in history if a.get('result') == 'fail')

        # Infer actual difficulty from attempt pattern
        if failed_attempts == 0 and total_attempts == 1:
            actual = 'trivial'
        elif failed_attempts <= 1:
            actual = 'easy'
        elif failed_attempts <= 3:
            actual = 'medium'
        elif failed_attempts <= 6:
            actual = 'hard'
        else:
            actual = 'very-hard'

        results.append({
            'name': s.get('decl_name', ''),
            'predicted': difficulty,
            'actual': actual,
            'attempts': total_attempts,
            'match': difficulty == actual,
        })

    return results


def compute_trends(db):
    """Compute trends across recorded sessions."""
    sessions = db.get('sessions', [])
    if len(sessions) < 3:
        return {'status': 'insufficient data', 'sessions': len(sessions)}

    recent = sessions[-10:]

    # Target accuracy trend
    target_scores = [s.get('target_hit_rate', 0) for s in recent if 'target_hit_rate' in s]
    avg_target = sum(target_scores) / len(target_scores) if target_scores else 0

    # Emission compliance trend
    compliance_scores = [s.get('emission_score', 0) for s in recent if 'emission_score' in s]
    avg_compliance = sum(compliance_scores) / len(compliance_scores) if compliance_scores else 0

    # Journal quality trend
    journal_scores = [s.get('journal_score', 0) for s in recent if 'journal_score' in s]
    avg_journal = sum(journal_scores) / len(journal_scores) if journal_scores else 0

    # Direction
    def direction(scores):
        if len(scores) < 4:
            return 'insufficient'
        mid = len(scores) // 2
        first = sum(scores[:mid]) / mid
        second = sum(scores[mid:]) / (len(scores) - mid)
        if second > first + 5:
            return 'improving'
        elif second < first - 5:
            return 'declining'
        return 'stable'

    return {
        'status': 'ok',
        'sessions_recorded': len(sessions),
        'target_accuracy_avg': round(avg_target, 3),
        'target_accuracy_trend': direction(target_scores),
        'emission_compliance_avg': round(avg_compliance, 1),
        'emission_compliance_trend': direction(compliance_scores),
        'journal_quality_avg': round(avg_journal, 1),
        'journal_quality_trend': direction(journal_scores),
        'journal_quality_sample_count': len(journal_scores),
        'journal_quality_role': 'historical_quantity_only',
    }


def record_session(session_num):
    """Record a session's retrospective data."""
    db = load_retro_db()

    # Target accuracy
    predicted = extract_briefing_targets(BRIEFING)
    proved = extract_proved_this_session(session_num)
    target_acc = compute_target_accuracy(predicted, proved)

    # Emission compliance
    compliance = load_json(COMPLIANCE_DB)
    compliance_sessions = compliance.get('sessions', [])
    latest_compliance = compliance_sessions[-1] if compliance_sessions else {}

    # s916: preserve existing historical samples; current quantities are not a
    # quality measurement. New entries carry named editorial diagnostics only.
    journal_score = None
    journal_diagnostics = ['missing journal: no editorial check available']
    journal_path = PROJECT_ROOT / 'JOURNAL' / f'session-{session_num:03d}.md'
    if journal_path.is_file():
        try:
            import importlib.util
            spec = importlib.util.spec_from_file_location(
                "journal_quality",
                str(PROJECT_ROOT / "scripts" / "journal-quality.py")
            )
            jq = importlib.util.module_from_spec(spec)
            spec.loader.exec_module(jq)
            result = jq.score_journal(journal_path)
            if session_num < 916:
                journal_score = result.get('total_score')
            journal_diagnostics = result.get('diagnostics', [])
        except Exception as exc:
            journal_diagnostics = [f'journal diagnostics unavailable: {exc}']

    entry = {
        'session': session_num,
        'timestamp': datetime.now().isoformat(),
        'target_hit_rate': target_acc['hit_rate'],
        'targets_predicted': target_acc['predicted'],
        'targets_proved': target_acc['proved'],
        'target_hits': target_acc['hits'],
        'emission_score': latest_compliance.get('score', 0),
        'journal_diagnostics': journal_diagnostics,
        'journal_measurement': 'editorial_diagnostics_v1',
    }
    if journal_score is not None:
        entry['journal_score'] = journal_score

    # Avoid duplicates
    db['sessions'] = [s for s in db['sessions'] if s.get('session') != session_num]
    db['sessions'].append(entry)
    db['sessions'] = db['sessions'][-100:]  # Keep last 100

    save_retro_db(db)
    return entry, target_acc


def format_report(db, latest_entry=None, target_acc=None):
    """Format retrospective report."""
    trends = compute_trends(db)
    lines = [
        "  Retrospective Learning Loop",
        "  " + "="*50,
    ]

    if trends['status'] == 'insufficient data':
        lines.append(f"  {trends['sessions']} sessions recorded (need 3+ for trends)")
    else:
        lines.append(f"  Sessions recorded: {trends['sessions_recorded']}")
        lines.append(f"")
        lines.append(f"  Target selection accuracy: {trends['target_accuracy_avg']:.0%} ({trends['target_accuracy_trend']})")
        lines.append(f"  Emission compliance avg:   {trends['emission_compliance_avg']:.0f}/100 ({trends['emission_compliance_trend']})")
        if trends['journal_quality_sample_count']:
            lines.append(f"  Historical journal quantity average: {trends['journal_quality_avg']:.0f}/100 "
                         f"({trends['journal_quality_sample_count']} legacy samples; not a current quality measure)")
        else:
            lines.append('  Journal diagnostics: current sessions have no aggregate quality score')

    if latest_entry:
        lines.append(f"\n  This session (#{latest_entry.get('session', '?')}):")
        lines.append(f"    Predicted {latest_entry['targets_predicted']} targets, proved {latest_entry['targets_proved']}")
        if target_acc and target_acc['hits']:
            lines.append(f"    Hits: {', '.join(target_acc['hits'])}")
        if target_acc and target_acc['misses']:
            lines.append(f"    Misses: {', '.join(target_acc['misses'][:3])}")

    # Difficulty accuracy
    diff_results = compute_difficulty_accuracy()
    if diff_results:
        matches = sum(1 for r in diff_results if r['match'])
        total = len(diff_results)
        lines.append(f"\n  Difficulty calibration accuracy: {matches}/{total} ({matches/total:.0%})")

        mismatches = [r for r in diff_results if not r['match']][-5:]
        if mismatches:
            lines.append(f"  Recent mismatches:")
            for m in mismatches:
                lines.append(f"    {m['name']}: predicted={m['predicted']}, actual={m['actual']} ({m['attempts']} attempts)")

    return '\n'.join(lines)


def main():
    parser = argparse.ArgumentParser(description='Retrospective learning loop')
    parser.add_argument('--session', type=int, help='Record for session N')
    parser.add_argument('--summary', action='store_true', help='One-line summary')
    parser.add_argument('--json', action='store_true', help='JSON output')
    args = parser.parse_args()

    db = load_retro_db()

    if args.session:
        entry, target_acc = record_session(args.session)
        print(format_report(db, entry, target_acc))
        return

    if args.summary:
        trends = compute_trends(db)
        if trends['status'] == 'ok':
            print(
                f"  Retro: target accuracy {trends['target_accuracy_avg']:.0%} "
                f"({trends['target_accuracy_trend']}), "
                f"emission {trends['emission_compliance_avg']:.0f}/100 "
                f"({trends['emission_compliance_trend']})"
            )
        else:
            print(f"  Retro: {trends['sessions']} sessions recorded (need 3+)")
        return

    if args.json:
        json.dump({
            'db': db,
            'trends': compute_trends(db),
            'difficulty_accuracy': compute_difficulty_accuracy()[:20],
        }, sys.stdout, indent=2)
        print()
        return

    print(format_report(db))


if __name__ == '__main__':
    main()
