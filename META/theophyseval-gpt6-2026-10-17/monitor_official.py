#!/usr/bin/env python3
"""Read execution status and freeze artifacts without revealing grader feedback.

Only whitelisted result metadata is emitted. Verifier results, exception
messages, solver text and task files are never printed. A per-trial freeze is
written only after Harbor has completed the trial. Existing freezes are checked,
not replaced. The host-private raw job directory is not a paper artifact.
"""
import argparse
from collections import Counter
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path


def digest(path):
    h = hashlib.sha256()
    with path.open('rb') as handle:
        for block in iter(lambda: handle.read(1024 * 1024), b''):
            h.update(block)
    return h.hexdigest()


def inspect_job(job, freezes):
    state = json.loads((job / 'result.json').read_text())
    rows = []
    for trial in sorted(p for p in job.iterdir() if p.is_dir()):
        result_path = trial / 'result.json'
        row = {'trial': trial.name, 'finished': False}
        if result_path.is_file():
            result = json.loads(result_path.read_text())
            row.update(finished=bool(result.get('finished_at')),
                       started_at=result.get('started_at'),
                       finished_at=result.get('finished_at'),
                       agent_execution=result.get('agent_execution'),
                       exception_type=(result.get('exception_info') or {}).get('exception_type'),
                       model=(result.get('agent_info') or {}).get('model_info'),
                       verifier_environment_mode=result.get('verifier_environment_mode'))
            row['steps'] = [
                {'step_name': step['step_name'],
                 'agent_execution': step.get('agent_execution'),
                 'exception_type': (step.get('exception_info') or {}).get('exception_type')}
                for step in (result.get('step_results') or [])]
            if row['finished']:
                files = []
                bases = [trial] + sorted(p for p in (trial / 'steps').glob('*') if p.is_dir())
                for base in bases:
                    for folder in ('artifacts', 'agent'):
                        for path in sorted((base / folder).rglob('*')):
                            if path.is_symlink():
                                files.append({'path': path.relative_to(trial).as_posix(),
                                              'symlink_not_followed': True,
                                              'symlink_target_sha256': hashlib.sha256(
                                                  os.fsencode(os.readlink(path))).hexdigest()})
                            elif path.is_file():
                                files.append({'path': path.relative_to(trial).as_posix(),
                                              'bytes': path.stat().st_size,
                                              'sha256': digest(path)})
                frozen = {'job': job.name, 'trial': trial.name,
                          'finished_at': row['finished_at'], 'files': files,
                          'scope': 'Solver logs and collected artifacts only; no feedback or reference contents.'}
                dest = freezes / (job.name + '--' + trial.name + '.json')
                if dest.exists():
                    if json.loads(dest.read_text()) != frozen:
                        raise RuntimeError('Frozen solver artifact changed: ' + trial.name)
                else:
                    dest.write_text(json.dumps(frozen, indent=2) + '\n')
                row['frozen_files'] = len(files)
        rows.append(row)
    return {'job': job.name, 'planned_trials': state['n_total_trials'],
            'job_finished': state.get('finished_at') is not None,
            'completed_trials': sum(r['finished'] for r in rows),
            'created_trial_dirs': len(rows),
            'exception_counts': dict(Counter(r.get('exception_type') for r in rows
                                            if r.get('exception_type'))),
            'step_exception_counts': dict(Counter(s['exception_type'] for r in rows
                                                 for s in r.get('steps', [])
                                                 if s.get('exception_type'))),
            'trials': rows}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('jobs', type=Path)
    parser.add_argument('--receipt', type=Path)
    args = parser.parse_args()
    freezes = Path(__file__).resolve().parent / 'official-answer-freezes'
    freezes.mkdir(exist_ok=True)
    jobs = [inspect_job(p, freezes) for p in sorted(args.jobs.iterdir())
            if p.is_dir() and (p / 'result.json').is_file()]
    result = {'observed_utc': datetime.now(timezone.utc).isoformat(), 'jobs': jobs,
              'feedback_exposed_by_monitor': False, 'official_score': None}
    if args.receipt:
        args.receipt.write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps({**result, 'jobs': [{k: v for k, v in j.items() if k != 'trials'}
                                       for j in jobs]}, indent=2))


if __name__ == '__main__':
    main()
