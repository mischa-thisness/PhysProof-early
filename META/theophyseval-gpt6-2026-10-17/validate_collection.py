#!/usr/bin/env python3
"""Synthetic, feedback-canary tests for the final submission/score boundary."""
import hashlib
import argparse
import json
from pathlib import Path
import tempfile
import collect_official

from collect_official import EXPECTED_JOBS, EXPECTED_STEPS, collect_scores, freeze_all


def rejects(fn):
    try:
        fn()
    except (ValueError, RuntimeError):
        return True
    raise AssertionError('Expected fail-closed rejection')


def run():
    checks = {}
    with tempfile.TemporaryDirectory(prefix='theophyseval-collection-test-') as directory:
        root = Path(directory)
        jobs, freezes, seal = root / 'jobs', root / 'freezes', root / 'seal.json'
        jobs.mkdir(); freezes.mkdir()
        identities = root / 'identities.json'
        task_names = root / 'task-names.json'
        original_identities = collect_official.IDENTITIES
        original_task_names = collect_official.TASK_NAMES
        collect_official.IDENTITIES = identities
        collect_official.TASK_NAMES = task_names
        expected_names = {}
        declared_names = {}
        identities.write_text(json.dumps({'jobs': expected_names}))
        def write_name_mapping():
            task_names.write_text(json.dumps({'jobs': declared_names,
                'identity_manifest_sha256': hashlib.sha256(identities.read_bytes()).hexdigest()}))
        write_name_mapping()
        checks['feedback_requires_prior_final_seal'] = rejects(lambda: collect_scores(jobs, freezes, seal))
        checks['missing_job_rejected'] = rejects(lambda: freeze_all(jobs, freezes, seal))
        for name, (track, count) in EXPECTED_JOBS.items():
            job = jobs / name
            job.mkdir()
            expected_names[name] = []
            declared_names[name] = {}
            (job / 'result.json').write_text(json.dumps({'n_total_trials': count, 'finished_at': 'done'}))
            for i in range(count):
                task = ('all-electron-to-crystal' if count == 1 else
                        'autonomous-de' if i == 0 else f'task-{i:02}')
                if track == 'isolated':
                    task += '-isolated'
                expected_names[name].append(task)
                declared = 'TheoPhysEval/' + task
                declared_names[name][task] = {'declared_task_name': declared,
                    'pinned_task_metadata_sha256': '0' * 64}
                trial = job / (task + '__fixture')
                (trial / 'agent').mkdir(parents=True)
                (trial / 'agent' / 'submission.txt').write_text('FROZEN_SOLVER_ANSWER')
                result = {'task_name': declared, 'finished_at': 'done',
                          'config': {'task': {'path': str(root / 'tasks' / task)}},
                          'verifier_result': {'rewards': {'reward': 1}},
                          'exception_info': None}
                if count == 1:
                    result['step_results'] = [
                        {'step_name': step, 'verifier_result': {'rewards': {'reward': 1}},
                         'exception_info': {'exception_type': 'TaskWallDeadlineExceeded',
                                            'exception_message': 'SECRET_FEEDBACK_CANARY'} if j == 2 else None}
                        for j, step in enumerate(EXPECTED_STEPS)]
                (trial / 'result.json').write_text(json.dumps(result))
        identities.write_text(json.dumps({'jobs': expected_names}))
        write_name_mapping()
        first_trial_result = next(jobs.glob('*/*/result.json'))
        original_result = first_trial_result.read_text()
        changed = json.loads(original_result)
        changed['task_name'] = 'unexpected-substitute-task'
        first_trial_result.write_text(json.dumps(changed))
        checks['wrong_task_identity_rejected'] = rejects(lambda: freeze_all(jobs, freezes, seal))
        first_trial_result.write_text(original_result)
        changed = json.loads(original_result)
        changed['config']['task']['path'] = str(root / 'tasks' / 'unexpected-directory')
        first_trial_result.write_text(json.dumps(changed))
        checks['wrong_task_directory_rejected'] = rejects(lambda: freeze_all(jobs, freezes, seal))
        first_trial_result.write_text(original_result)
        link = first_trial_result.parent / 'agent' / 'submission-link'
        link.symlink_to('unread-target-a')
        # Discard only synthetic partial manifests made before the link existed.
        for path in freezes.glob('*.json'):
            path.unlink()
        first = jobs / next(iter(EXPECTED_JOBS)) / 'result.json'
        first.write_text(json.dumps({'n_total_trials': 46, 'finished_at': None}))
        checks['unfinished_job_rejected'] = rejects(lambda: freeze_all(jobs, freezes, seal))
        assert not seal.exists()
        first.write_text(json.dumps({'n_total_trials': 46, 'finished_at': 'done'}))
        frozen = freeze_all(jobs, freezes, seal)
        assert len(frozen['trials']) == 94
        assert not any('SECRET_FEEDBACK_CANARY' in p.read_text() for p in [seal, *freezes.glob('*.json')])
        checks['all_94_submissions_frozen_without_feedback'] = True
        assert freeze_all(jobs, freezes, seal) == frozen
        checks['repeat_freeze_is_immutable'] = True
        scores = collect_scores(jobs, freezes, seal)
        assert len(scores['stages']) == 100
        assert all(sum(r['track'] == t for r in scores['stages']) == 50 for t in ('realistic', 'isolated'))
        checks['four_stage_expansion_produces_50_per_track'] = True
        expired = [r for r in scores['stages'] if r.get('exception_type') == 'TaskWallDeadlineExceeded']
        assert len(expired) == 2 and all(r['accepted_score'] is None and r['raw_rewards']['reward'] == 1 for r in expired)
        checks['positive_timeout_reward_not_accepted'] = True
        manual = [r for r in scores['stages'] if r['status'] == 'manual_review_pending']
        assert len(manual) == 2 and all(r['accepted_score'] is None for r in manual)
        checks['manual_review_excluded_from_automatic_acceptance'] = True
        assert 'SECRET_FEEDBACK_CANARY' not in json.dumps(scores)
        checks['exception_messages_not_exported'] = True
        original_mapping = task_names.read_text()
        task_names.write_text(original_mapping + '\n')
        checks['post_freeze_declared_name_mapping_change_rejected'] = rejects(lambda: collect_scores(jobs, freezes, seal))
        task_names.write_text(original_mapping)
        link.unlink()
        link.symlink_to('unread-target-b')
        checks['post_freeze_symlink_retarget_rejected'] = rejects(lambda: collect_scores(jobs, freezes, seal))
        link.unlink()
        link.symlink_to('unread-target-a')
        artifact = next(jobs.glob('*/*/agent/submission.txt'))
        artifact.write_text('MUTATED')
        checks['post_freeze_artifact_change_rejected'] = rejects(lambda: collect_scores(jobs, freezes, seal))
        collect_official.IDENTITIES = original_identities
        collect_official.TASK_NAMES = original_task_names
    return checks


if __name__ == '__main__':
    base = Path(__file__).resolve().parent
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=base / 'collection-validation.json')
    args = parser.parse_args()
    value = {'scope': 'Synthetic fixtures only; no official grader results read.',
             'checks': run(),
             'source_sha256': {name: hashlib.sha256((base / name).read_bytes()).hexdigest()
                               for name in ('collect_official.py', 'monitor_official.py', 'validate_collection.py')}}
    args.output.write_text(json.dumps(value, indent=2) + '\n')
    print(json.dumps(value, indent=2))
