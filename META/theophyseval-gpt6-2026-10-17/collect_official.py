#!/usr/bin/env python3
"""Seal every completed submission before exposing official grader outcomes.

The freeze action reads only completion metadata and artifact hashes. The score
action first revalidates the seal, then exports whitelisted grader scalars. It
never prints reference answers, solver text or exception messages. A timeout or
execution error remains invalid even when Harbor has assigned a positive reward.
"""
import argparse
from datetime import datetime, timezone
import hashlib
import json
import math
from pathlib import Path

from monitor_official import inspect_job


EXPECTED_JOBS = {
    f'theophyseval-gpt6-astra-{track}-{kind}-v1': (track, count)
    for track in ('realistic', 'isolated')
    for kind, count in (('single', 46), ('multistep', 1))
}
EXPECTED_STEPS = (
    'all-electron-atomic-solver',
    'norm-conserving-pseudopotentials',
    'separable-pseudopotential-ghosts',
    'plane-wave-crystal-scf',
)
IDENTITIES = Path(__file__).resolve().parent / 'official-task-identities.json'
TASK_NAMES = Path(__file__).resolve().parent / 'official-task-name-map.json'


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def completed_snapshot(jobs_dir, freezes):
    expected_names = json.loads(IDENTITIES.read_text())['jobs']
    names = json.loads(TASK_NAMES.read_text())
    if names['identity_manifest_sha256'] != sha256(IDENTITIES):
        raise ValueError('Declared-name mapping is not bound to pinned identities')
    snapshots = []
    for name, (track, count) in sorted(EXPECTED_JOBS.items()):
        job = jobs_dir / name
        if not (job / 'result.json').is_file():
            raise ValueError('Required job is absent: ' + name)
        state = inspect_job(job, freezes)
        if (not state['job_finished'] or state['planned_trials'] != count
                or state['completed_trials'] != count
                or state['created_trial_dirs'] != count):
            raise ValueError('Required job is incomplete or has unexpected attempts: ' + name)
        results = [json.loads((job / trial['trial'] / 'result.json').read_text())
                   for trial in state['trials']]
        # The preregistered manifest names directories. Harbor reports released
        # task.name values, including a namespace and a pinned 'specturm' typo.
        # Verify both independently instead of fuzzy-normalizing either name.
        actual_names = [Path(result['config']['task']['path']).name for result in results]
        if len(set(actual_names)) != count or set(actual_names) != set(expected_names[name]):
            raise ValueError('Completed task identities differ from the pinned task set: ' + name)
        for identity, result in zip(actual_names, results):
            if result['task_name'] != names['jobs'][name][identity]['declared_task_name']:
                raise ValueError('Reported task name differs from pinned metadata: ' + identity)
        for trial, identity in zip(state['trials'], actual_names):
            if name.endswith('-multistep-v1'):
                steps = tuple(s['step_name'] for s in trial.get('steps', []))
                # Early infrastructure failure may prevent later stages from being
                # instantiated; retain those as missing in the score export.
                if steps != EXPECTED_STEPS[:len(steps)]:
                    raise ValueError('Unexpected multi-step order: ' + trial['trial'])
            freeze = freezes / (name + '--' + trial['trial'] + '.json')
            snapshots.append({'job': name, 'track': track, 'trial': trial['trial'],
                              'task_identity': identity,
                              'freeze_file': freeze.name, 'freeze_sha256': sha256(freeze),
                              'result_sha256': sha256(job / trial['trial'] / 'result.json')})
    return snapshots


def freeze_all(jobs_dir, freezes, seal):
    snapshot = completed_snapshot(jobs_dir, freezes)
    value = {'sealed_utc': datetime.now(timezone.utc).isoformat(),
             'scope': 'All 94 task submissions across both tracks; grader feedback not exposed.',
             'expected_task_identities_sha256': sha256(IDENTITIES),
             'declared_task_names_sha256': sha256(TASK_NAMES),
             'trials': snapshot}
    if seal.exists():
        prior = json.loads(seal.read_text())
        if (prior['trials'] != snapshot
                or prior['expected_task_identities_sha256'] != value['expected_task_identities_sha256']
                or prior['declared_task_names_sha256'] != value['declared_task_names_sha256']):
            raise ValueError('Existing final submission seal does not match')
        return prior
    with seal.open('x') as handle:
        handle.write(json.dumps(value, indent=2) + '\n')
    return value


def scalar_rewards(value):
    rewards = (value or {}).get('rewards')
    if rewards is None:
        return None
    if not isinstance(rewards, dict) or any(
            not isinstance(k, str) or type(v) not in (int, float) or not math.isfinite(v)
            for k, v in rewards.items()):
        raise ValueError('Unexpected non-scalar/non-finite grader reward')
    return rewards


def stage_row(track, task_name, stage_name, result, parent_exception=None):
    exception = (result.get('exception_info') or {}).get('exception_type') or parent_exception
    rewards = scalar_rewards(result.get('verifier_result'))
    manual = task_name.removesuffix('-isolated') == 'autonomous-de'
    status = ('execution_error' if exception else 'manual_review_pending' if manual
              else 'missing_grade' if rewards is None else 'automatically_graded')
    return {'track': track, 'task_name': task_name, 'stage_name': stage_name,
            'raw_rewards': rewards, 'exception_type': exception, 'status': status,
            'agent_execution': result.get('agent_execution'),
            'accepted_score': None if status != 'automatically_graded'
            else rewards.get('reward')}


def collect_scores(jobs_dir, freezes, seal):
    if not seal.is_file():
        raise ValueError('Final answer freeze must be created before feedback access')
    frozen = json.loads(seal.read_text())
    if (frozen['expected_task_identities_sha256'] != sha256(IDENTITIES)
            or frozen['declared_task_names_sha256'] != sha256(TASK_NAMES)
            or frozen['trials'] != completed_snapshot(jobs_dir, freezes)):
        raise ValueError('Final answer freeze no longer matches')
    rows = []
    task_rewards = []
    # This is the first point at which grader fields are accessed.
    for entry in frozen['trials']:
        path = jobs_dir / entry['job'] / entry['trial'] / 'result.json'
        result = json.loads(path.read_text())
        task = entry['task_identity']
        parent_exception = (result.get('exception_info') or {}).get('exception_type')
        task_rewards.append({'track': entry['track'], 'task_name': task,
                             'raw_task_rewards': scalar_rewards(result.get('verifier_result')),
                             'exception_type': parent_exception})
        if entry['job'].endswith('-multistep-v1'):
            steps = {s['step_name']: s for s in result.get('step_results') or []}
            for name in EXPECTED_STEPS:
                if name in steps:
                    rows.append(stage_row(entry['track'], task, name, steps[name], parent_exception))
                else:
                    rows.append({'track': entry['track'], 'task_name': task, 'stage_name': name,
                                 'raw_rewards': None, 'accepted_score': None,
                                 'exception_type': parent_exception, 'status': 'not_executed'})
        else:
            rows.append(stage_row(entry['track'], task, task, result))
    for track in ('realistic', 'isolated'):
        selected = [r for r in rows if r['track'] == track]
        if len(selected) != 50 or len({r['stage_name'] for r in selected}) != 50:
            raise ValueError('Expected 50 distinct problem stages per track')
    return {'collected_utc': datetime.now(timezone.utc).isoformat(),
            'final_answer_seal_sha256': sha256(seal), 'stages': rows,
            'harbor_task_rewards_for_comparison_only': task_rewards,
            'official_score': None,
            'aggregation_note': 'No headline score until reward-key, manual-review and contamination audits complete; 47 task means are not 50 stage scores.'}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=('freeze', 'score'))
    parser.add_argument('jobs', type=Path)
    parser.add_argument('--output', type=Path)
    args = parser.parse_args()
    base = Path(__file__).resolve().parent
    freezes = base / 'official-answer-freezes'
    freezes.mkdir(exist_ok=True)
    seal = base / 'official-final-answer-freeze.json'
    if args.action == 'freeze':
        value = freeze_all(args.jobs, freezes, seal)
        print(json.dumps({'sealed_trials': len(value['trials']), 'feedback_exposed': False}))
    else:
        if args.output is None:
            parser.error('score requires --output')
        value = collect_scores(args.jobs, freezes, seal)
        args.output.write_text(json.dumps(value, indent=2) + '\n')
        print(json.dumps({'exported_stages': len(value['stages']), 'output': str(args.output)}))


if __name__ == '__main__':
    main()
