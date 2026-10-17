#!/usr/bin/env python3
"""Summarize sealed stage timing and reported usage without transcript content."""
import argparse
from datetime import datetime, timezone
import hashlib
import json
from pathlib import Path

from collect_official import completed_snapshot

BASE = Path(__file__).resolve().parent
FIELDS = ('agent_execution_seconds', 'input_tokens', 'cache_tokens',
          'output_tokens', 'reported_cost_usd')


def summarize(jobs):
    seal_path = BASE / 'official-final-answer-freeze.json'
    seal = json.loads(seal_path.read_text())
    if seal['trials'] != completed_snapshot(jobs, BASE / 'official-answer-freezes'):
        raise ValueError('Submissions no longer match their final seal')
    rows = []
    for entry in seal['trials']:
        result = json.loads((jobs / entry['job'] / entry['trial'] / 'result.json').read_text())
        for stage in result.get('step_results') or [result]:
            usage = stage.get('agent_result') or {}
            times = stage.get('agent_execution') or {}
            start, finish = times.get('started_at'), times.get('finished_at')
            seconds = ((datetime.fromisoformat(finish) - datetime.fromisoformat(start)).total_seconds()
                       if start and finish else None)
            rows.append({'track': entry['track'], 'task': entry['task_identity'],
                         'stage': stage.get('step_name') or entry['task_identity'],
                         'agent_execution_seconds': seconds,
                         'input_tokens': usage.get('n_input_tokens'),
                         'cache_tokens': usage.get('n_cache_tokens'),
                         'output_tokens': usage.get('n_output_tokens'),
                         'reported_cost_usd': usage.get('cost_usd')})
    summary = {}
    for track in ('isolated', 'realistic'):
        selected = [r for r in rows if r['track'] == track]
        if len(selected) != 50:
            raise ValueError('Expected exactly 50 stage records per track')
        summary[track] = {}
        for field in FIELDS:
            values = [r[field] for r in selected if r[field] is not None]
            summary[track][field] = {'sum': sum(values) if values else None,
                                     'rows_with_value': len(values), 'total_rows': len(selected)}
    return {'observed_utc': datetime.now(timezone.utc).isoformat(),
            'seal_sha256': hashlib.sha256(seal_path.read_bytes()).hexdigest(),
            'scope': 'Whitelisted stage timing and provider usage metadata; missing values remain null. Reported costs are estimates, not measured billing.',
            'summary': summary, 'stages': rows}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('jobs', type=Path)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    value = summarize(args.jobs)
    args.output.write_text(json.dumps(value, indent=2) + '\n')
    print(json.dumps({'stage_rows': len(value['stages']), 'tracks': list(value['summary'])}))
