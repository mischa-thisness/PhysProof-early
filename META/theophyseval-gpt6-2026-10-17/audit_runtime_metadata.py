#!/usr/bin/env python3
"""Audit completed solver model identity without exposing message/tool content."""
import argparse
from collections import Counter
from datetime import datetime, timezone
import hashlib
import json
from pathlib import Path


def audit(jobs):
    rows = []
    for result_path in sorted(jobs.glob('*/*/result.json')):
        if not json.loads(result_path.read_text()).get('finished_at'):
            continue
        trial = result_path.parent
        for path in sorted(trial.rglob('rollout*.jsonl')):
            # Rollouts are solver-owned; grader directories are never ingested.
            if 'agent' not in path.relative_to(trial).parts or path.is_symlink():
                continue
            contexts = Counter()
            with path.open() as handle:
                for line in handle:
                    event = json.loads(line)
                    if event.get('type') != 'turn_context':
                        continue
                    payload = event.get('payload') or {}
                    contexts[(payload.get('model'), payload.get('effort'), payload.get('cwd'))] += 1
            rows.append({'file': path.relative_to(jobs).as_posix(),
                         'sha256': hashlib.sha256(path.read_bytes()).hexdigest(),
                         'contexts': [{'model': m, 'effort': e, 'cwd': cwd, 'count': count}
                                      for (m, e, cwd), count in sorted(contexts.items())]})
    unexpected = [r['file'] for r in rows if not r['contexts'] or any(
        c['model'] != 'gpt-6-astra' or c['effort'] != 'ultra' or c['cwd'] != '/workspace'
        for c in r['contexts'])]
    return {'observed_utc': datetime.now(timezone.utc).isoformat(),
            'scope': 'Completed solver rollout turn_context fields only; message/tool contents omitted.',
            'rollouts': rows, 'unexpected_runtime_files': unexpected}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('jobs', type=Path)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    value = audit(args.jobs)
    args.output.write_text(json.dumps(value, indent=2) + '\n')
    print(json.dumps({'rollouts_audited': len(value['rollouts']),
                      'unexpected_runtime_files': value['unexpected_runtime_files'],
                      'feedback_exposed': False}))
