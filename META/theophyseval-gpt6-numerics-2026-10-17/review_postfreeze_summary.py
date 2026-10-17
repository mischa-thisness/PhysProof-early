#!/usr/bin/env python3
"""Independently join a fixed safe grading report to seals and scalar exports.

Reads no task graders, answer bodies, trajectories, or private reference values.
All source-report files come from the supplied immutable Git commit. Per-trial
freeze manifests are metadata only; artifact bodies are deliberately not opened.
"""
import argparse
import collections
import copy
from datetime import datetime
from fractions import Fraction
import hashlib
import importlib.util
import json
from pathlib import Path
import subprocess
import sys
import tempfile

SOURCE_SCOPE = 'META/theophyseval-gpt6-sources-2026-10-17'
EXPECTED_MAP = 'b61cb7502bea46006749e05c1077b6f9ff935b5ac8c53b5134936ca7af68ace0'


def require(ok, message):
    if not ok:
        raise ValueError(message)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def read(path):
    return json.loads(path.read_bytes())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ('source-repo', 'root-receipts', 'mapping', 'scratch', 'output'):
        parser.add_argument('--' + key, type=Path, required=True)
    parser.add_argument('--source-commit', required=True)
    args = parser.parse_args()
    def blob(name):
        return subprocess.check_output(['git', 'show', args.source_commit + ':' + SOURCE_SCOPE + '/' + name], cwd=args.source_repo)
    report_bytes = blob('postfreeze-grading-audit.json')
    report = json.loads(report_bytes)
    root = args.root_receipts
    seal_bytes = (root / 'official-final-answer-freeze.json').read_bytes()
    raw_bytes = (root / 'official-raw-outcomes.json').read_bytes()
    seal, raw = json.loads(seal_bytes), json.loads(raw_bytes)
    mapping_bytes = args.mapping.read_bytes()
    require(sha(mapping_bytes) == EXPECTED_MAP, 'Frozen identity map changed')
    mapping = json.loads(mapping_bytes)
    require(sha(seal_bytes) == report['provenance']['final_answer_seal_sha256'] == raw['final_answer_seal_sha256'], 'Seal binding mismatch')
    require(sha(raw_bytes) == report['provenance']['raw_outcomes_sha256'], 'Raw export binding mismatch')
    require(datetime.fromisoformat(raw['collected_utc']) > datetime.fromisoformat(seal['sealed_utc']), 'Export preceded seal')
    names = read(root / 'official-task-name-map.json')
    for filename, field in [('official-task-name-map.json', 'declared_task_names_sha256'), ('official-task-identities.json', 'expected_task_identities_sha256')]:
        require(sha((root / filename).read_bytes()) == seal[field], 'Sealed identity manifest changed')
    trial_map = {}
    artifact_metadata = 0
    for trial in seal['trials']:
        require(Path(trial['freeze_file']).name == trial['freeze_file'], 'Invalid manifest path')
        frozen_bytes = (root / 'official-answer-freezes' / trial['freeze_file']).read_bytes()
        require(sha(frozen_bytes) == trial['freeze_sha256'], 'Per-trial freeze manifest changed')
        frozen = json.loads(frozen_bytes)
        require(frozen['job'] == trial['job'] and frozen['trial'] == trial['trial'], 'Trial metadata mismatch')
        key = (trial['track'], trial['task_identity'])
        require(key not in trial_map, 'Duplicate sealed trial')
        trial_map[key] = (trial, frozen)
        artifact_metadata += len(frozen['files'])
    require(len(trial_map) == 94 and artifact_metadata == 1516, 'Wrong freeze coverage')
    raw_lookup = {(x['track'], x['task_name'], x['stage_name']): x for x in raw['stages']}
    require(len(raw_lookup) == len(raw['stages']) == 100, 'Raw stage duplication')
    require([x['paper_id'] for x in mapping['rows']] == [x['paper_id'] for x in report['mapping']], 'Public ID order mismatch')
    grouped = collections.defaultdict(list)
    for identity, audited in zip(mapping['rows'], report['mapping']):
        require(identity['paper_title'] == audited['paper_title'], 'Public title mismatch')
        for track, source in identity['tracks'].items():
            row = audited['tracks'][track]
            task = Path(source['task_directory']).name
            require(row['task_identity'] == task, 'Directory identity mismatch')
            for key in ('stage_name', 'stage_index', 'stage_identity', 'instruction_sha256', 'task_metadata_sha256'):
                require(row[key] == source[key], 'Source-bound row mismatch: ' + key)
            entry = raw_lookup.pop((track, task, row['stage_name'] or task))
            for target, origin in [('raw_rewards', 'raw_rewards'), ('exception_type', 'exception_type'), ('collector_status', 'status'), ('collector_accepted_score', 'accepted_score')]:
                require(row[target] == entry[origin], 'Raw scalar/status mismatch')
            require(entry['exception_type'] is None, 'Execution exception present')
            require(datetime.fromisoformat(entry['agent_execution']['finished_at']) <= datetime.fromisoformat(seal['sealed_utc']), 'Agent finished after seal')
            trial, frozen = trial_map[(track, task)]
            declared = names['jobs'][trial['job']][task]
            require(declared['declared_task_name'] == row['declared_task_name'], 'Declared name mismatch')
            require(declared['pinned_task_metadata_sha256'] == row['task_metadata_sha256'], 'Declared metadata mismatch')
            reward = entry['raw_rewards']['reward']
            require(reward in (0, 1), 'Nonbinary scalar')
            if row['grading_semantics']['kind'] == 'manual':
                expected = 'explicit_zero_sentinel_rejection'
                require(reward == 0 and row['human_review_performed'] is False and row['substantive_proposal_pending'] is False, 'Manual semantics overclaim')
                answer_hashes = [x['sha256'] for x in frozen['files'] if x['path'] == 'artifacts/output/final_answer.txt']
                require(answer_hashes == [row['answer_sha256']] == [sha(b'0\n')], 'Manual zero sentinel hash mismatch')
            else:
                expected = 'automatic_reference_comparison_' + ('pass' if reward else 'fail')
            require(row['audited_status'] == expected, 'Audited status contradicts raw scalar')
            grouped[(track, task)].append(Fraction(reward))
    require(not raw_lookup, 'Unmatched raw stage')
    task_lookup = {(x['track'], x['task_name']): x for x in raw['harbor_task_rewards_for_comparison_only']}
    require(set(task_lookup) == set(grouped) == set(trial_map), 'Task coverage mismatch')
    for key, values in grouped.items():
        require(task_lookup[key]['raw_task_rewards']['reward'] == float(sum(values) / len(values)), 'Task mean differs from stage mean')
    totals = {}
    for track in ('realistic', 'isolated'):
        rows = [x['tracks'][track] for x in report['mapping']]
        status = collections.Counter(x['audited_status'] for x in rows)
        observed = report['per_track_totals'][track]
        task_means = [sum(v) / len(v) for (t, _), v in grouped.items() if t == track]
        require(observed['automatic_reference_comparison_passes'] == status['automatic_reference_comparison_pass'] == 47, 'Automatic pass total mismatch')
        require(observed['automatic_reference_comparison_failures'] == status['automatic_reference_comparison_fail'] == 2, 'Automatic fail total mismatch')
        require(observed['manual_zero_sentinel_rejections'] == status['explicit_zero_sentinel_rejection'] == 1, 'Manual total mismatch')
        require(observed['raw_stage_reward_sum'] == sum(x['raw_rewards']['reward'] for x in rows) == 47, 'Stage total mismatch')
        require(observed['harbor_task_reward_sum'] == sum(task_means) == 44 and len(task_means) == 47, 'Task total mismatch')
        require(observed['raw_task_mean'] == float(sum(task_means) / 47), 'Task average mismatch')
        require(observed['clean_official_score'] is None, 'Raw reward promoted to clean score')
        totals[track] = {'stage_sum': 47, 'stage_denominator': 50, 'task_sum': 44, 'task_denominator': 47, 'manual_sentinel_rejections': 1, 'automatic_fail_ids': [x['paper_id'] for x in report['mapping'] if x['tracks'][track]['audited_status'] == 'automatic_reference_comparison_fail']}
    # Replay the exact committed portable verifier, then retain adversarial gaps.
    args.scratch.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='summary-review-', dir=args.scratch) as tmp:
        temp = Path(tmp)
        for name in ('verify_postfreeze_grading.py', 'audit_postfreeze_graders.py', 'export_publication_sources.py', 'postfreeze-grading-audit.json'):
            (temp / name).write_bytes(blob(name))
        portable = json.loads(subprocess.check_output([sys.executable, '-B', str(temp / 'verify_postfreeze_grading.py')]))
        sys.dont_write_bytecode = True
        module_spec = importlib.util.spec_from_file_location('reviewed_portable', temp / 'verify_postfreeze_grading.py')
        module = importlib.util.module_from_spec(module_spec)
        module_spec.loader.exec_module(module)
        mutations = {
            'independent_control_outcome': lambda x: x['synthetic_validation']['independent_controls'][0].__setitem__('outcome', 'rejected'),
            'aggregate_pass_count': lambda x: x['per_track_totals']['isolated'].__setitem__('automatic_reference_comparison_passes', 50),
            'swapped_row_statuses': lambda x: (x['mapping'][0]['tracks']['isolated'].__setitem__('audited_status', 'automatic_reference_comparison_pass'), x['mapping'][2]['tracks']['isolated'].__setitem__('audited_status', 'automatic_reference_comparison_fail')),
            'unbound_source_digest': lambda x: x['mapping'][0]['tracks']['isolated'].__setitem__('instruction_sha256', '0' * 64),
        }
        adversarial = {}
        for name, mutate in mutations.items():
            changed = copy.deepcopy(report); mutate(changed)
            try:
                module.check(changed)
                adversarial[name] = 'accepted_by_portable_verifier'
            except (ValueError, KeyError, TypeError):
                adversarial[name] = 'rejected_by_portable_verifier'
    result = {'ok': True, 'source_commit': args.source_commit,
        'reviewer': 'GPT-6-Astra, separate subagent review',
        'report_sha256': sha(report_bytes), 'seal_sha256': sha(seal_bytes),
        'raw_export_sha256': sha(raw_bytes), 'identity_map_sha256': sha(mapping_bytes),
        'script_sha256': sha(Path(__file__).read_bytes()), 'source_bound_rows_verified': 100,
        'per_trial_freeze_manifest_hashes_verified': 94, 'artifact_metadata_entries_counted': artifact_metadata,
        'per_track_totals': totals, 'portable_replay': portable, 'portable_adversarial_findings': adversarial,
        'scope': 'Independent scalar, identity, aggregation and freeze-manifest review; no answer bodies, trajectories, grader inputs, or artifact bodies opened. Manual sentinel independently corroborated by sealed answer hash of disclosed zero-newline bytes; CTRF interpretation relies on signed source audit.',
        'interpretation': 'These are raw automatic reference comparisons, not independent scientific replications or valid closed-book scores. The separate trajectory audit is required; the parent reports actual isolated connected-search access. This review does not independently recount those calls.',
        'findings': 'No current report row, denominator, aggregation, or manual-status mismatch found. ' +
            ('All four independent mutation probes are now rejected; the earlier accepted probes remain in the original receipt.'
             if all(x == 'rejected_by_portable_verifier' for x in adversarial.values()) else
             'Portable checker mutation gaps are retained and reported to its owner; source digest binding requires external input or a pinned report hash.')}
    args.output.write_text(json.dumps(result, indent=2, sort_keys=True) + '\n')
    print(json.dumps({'ok': True, 'rows': 100, 'freeze_manifests': 94, 'totals': totals, 'portable_adversarial_findings': adversarial, 'receipt_sha256': sha(args.output.read_bytes())}, indent=2))


if __name__ == '__main__':
    main()
