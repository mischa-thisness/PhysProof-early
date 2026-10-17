#!/usr/bin/env python3
"""Portable post-freeze report consistency/privacy checks; no gated input is read."""
import collections
import copy
import hashlib
import importlib.util
import json
from pathlib import Path
import re

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('publication_privacy',HERE/'export_publication_sources.py')
privacy=importlib.util.module_from_spec(spec);spec.loader.exec_module(privacy)

# This pins the reviewed, public identity projection. It detects changes to the
# portable receipt; it does not recompute private source bytes or their digests.
IDENTITY_KEYS=('task_identity','declared_task_name','stage_name','stage_index',
               'stage_identity','task_metadata_sha256','instruction_sha256',
               'grading_specification_sha256')
IDENTITY_PROJECTION_SHA256='96c3dab6abd60b8c5e055fce01e5777079f0653b165bf43a9ec05f792550d860'
EXPECTED_CONTROLS=[
    ('inclusive_tolerance','accepted'),
    ('outside_tolerance','rejected'),
    ('nan_literal','rejected'),
    ('boolean_literal','rejected'),
    ('arbitrary_call','rejected'),
    ('alternative_reference_accepted','accepted'),
    ('unlisted_alternative_rejected','rejected'),
    ('common_positive_scale','accepted'),
    ('negative_common_scale','rejected'),
    ('unequal_component_scale','rejected'),
    ('fractional_integer_field','rejected'),
    ('exclusive_upper_range','rejected'),
    ('unreduced_coefficient','rejected'),
    ('manual_zero_sentinel','rejected'),
    ('substantive_manual_equation_pending','manual_pending'),
    ('trusted_exact_byte_manual_accept','accepted'),
    ('changed_manual_bytes_pending','manual_pending'),
]


def require(ok,message):
    if not ok: raise ValueError(message)


def check(report):
    require(report['phase']=='post_freeze','Wrong exposure phase')
    require(report['sealed_trials_verified']==94 and report['sealed_artifact_hashes_verified']==1516,'Wrong seal coverage')
    require(report['provenance']['audit_script_sha256']==hashlib.sha256((HERE/'audit_postfreeze_graders.py').read_bytes()).hexdigest(),'Audit script changed')
    ids=[r['paper_id'] for r in report['mapping']]
    expected=[f'A{a}{chr(97+b)}' for a,n in enumerate([5,5,3,3,5,4,7,2,5,5,6],1) for b in range(n)]
    require(ids==expected and len(ids)==50,'Public problem identity set/order changed')
    projection=[{'paper_id':r['paper_id'],'tracks':{
        t:{k:s[k] for k in IDENTITY_KEYS} for t,s in r['tracks'].items()
    }} for r in report['mapping']]
    digest=hashlib.sha256(json.dumps(projection,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    require(digest==IDENTITY_PROJECTION_SHA256,'Frozen reviewed identity projection changed')
    require(report['grader_inventory']=={'specifications':102,'identical_runtime_copies':102,
        'identical_wrapper_copies':102,'identical_entrypoint_copies':102,'authenticated_grader_input_files_reverified':410,'per_track':{'numeric':45,'manual':1,'stage_sheet':4,'parent_combined_sheet':1}},'Wrong grader inventory')
    for track in ('realistic','isolated'):
        rows=[r['tracks'][track] for r in report['mapping']]
        require(len({r['stage_identity'] for r in rows})==50,'Duplicate stage')
        require(len({r['task_identity'] for r in rows})==47,'Wrong task denominator')
        require(collections.Counter(r['grading_semantics']['kind'] for r in rows)=={'numeric':45,'sheet':4,'manual':1},'Wrong kinds')
        require(all(r['raw_rewards'] in ({'reward':0.0},{'reward':1.0}) for r in rows),'Invalid raw reward')
        require(all(type(r['raw_rewards']['reward']) in (int,float) for r in rows),'Non-numeric raw reward')
        require(all(r['exception_type'] is None for r in rows),'Execution exception was dropped')
        require(all(r['clean_score_status']=='pending_separate_trajectory_audit' for r in rows),'Unreviewed clean-score promotion')
        require(all(r['track_grading_rules_identical_ignoring_task_label'] for r in report['mapping']),'Track rule discrepancy')
        outcomes=collections.Counter(r['audited_status'] for r in rows)
        require(outcomes=={'automatic_reference_comparison_pass':47,'automatic_reference_comparison_fail':2,
                          'explicit_zero_sentinel_rejection':1},'Outcome categories changed')
        manual=next(r for r in rows if r['grading_semantics']['kind']=='manual')
        require(manual['collector_status']=='manual_review_pending' and manual['collector_accepted_score'] is None,'Original collector classification overwritten')
        require(manual['human_review_performed'] is False and manual['substantive_proposal_pending'] is False,'Manual review overclaim')
        require(manual['audited_status']=='explicit_zero_sentinel_rejection','Sentinel failure hidden')
        require(manual['raw_rewards']=={'reward':0.0},'Sentinel rejection has positive reward')
        automatic=[r for r in rows if r['grading_semantics']['kind']!='manual']
        for row in automatic:
            reward=row['raw_rewards']['reward']
            expected_status='automatic_reference_comparison_'+('pass' if reward==1 else 'fail')
            require(row['audited_status']==expected_status,'Audited classification contradicts raw reward')
            require(row['collector_status']=='automatically_graded','Automatic collector status changed')
            require(row['collector_accepted_score']==reward,'Collector score contradicts raw reward')
        by_task=collections.defaultdict(list)
        for row in rows: by_task[row['task_identity']].append(row['raw_rewards']['reward'])
        # All frozen stages have verifier results and no execution exceptions.
        # Harbor averages stage rewards within each task, then averages tasks.
        task_sum=sum(sum(values)/len(values) for values in by_task.values())
        expected_total={
            'problem_stages':len(rows),
            'automatic_reference_comparison_stages':len(automatic),
            'automatic_reference_comparison_passes':sum(r['audited_status']=='automatic_reference_comparison_pass' for r in rows),
            'automatic_reference_comparison_failures':sum(r['audited_status']=='automatic_reference_comparison_fail' for r in rows),
            'manual_zero_sentinel_rejections':sum(r['audited_status']=='explicit_zero_sentinel_rejection' for r in rows),
            'raw_stage_reward_sum':sum(r['raw_rewards']['reward'] for r in rows),
            'harbor_task_count':len(by_task),
            'harbor_task_reward_sum':task_sum,
            'raw_task_mean':task_sum/len(by_task),
            'clean_official_score':None,
        }
        require(report['per_track_totals'][track]==expected_total,'Reported totals differ from row-derived totals')
        dft=[r for r in rows if r['stage_name']]
        require([r['stage_index'] for r in dft]==[1,2,3,4],'DFT order changed')
        require([r['grading_semantics']['required_field_count'] for r in dft]==[14,27,33,27],'DFT field coverage changed')
        for row in rows:
            for key in ('task_metadata_sha256','instruction_sha256','grading_specification_sha256'):
                require(re.fullmatch('[0-9a-f]{64}',row[key]),'Invalid source digest')
    synthetic=report['synthetic_validation']
    require(len(synthetic['released_specification_fixtures'])==100,'Synthetic specification gap')
    for fixture in synthetic['released_specification_fixtures']:
        require(fixture['cases']=={'reference_derived':'accepted','wrong':'rejected','malformed':'rejected','missing':'rejected'},'Synthetic negative control accepted')
    require(synthetic['independent_controls']==[
        {'name':name,'outcome':outcome} for name,outcome in EXPECTED_CONTROLS
    ],'Independent control identity/order/outcome changed')
    require(synthetic['official_submissions_regraded'] is False,'Official rerun forbidden')
    require(synthetic['reference_values_exported'] is False,'Reference export forbidden')
    privacy.privacy_scan(report)


def main():
    path=HERE/'postfreeze-grading-audit.json';report=json.loads(path.read_text());check(report)
    checks=['94_trial_1516_artifact_seal_counts','50_public_ids_100_stage_mapping','47_task_vs_50_stage_denominators',
            '102_grader_inventory','98_automatic_stage_rules_plus_2_manual_stages','417_synthetic_cases',
            'original_collector_status_preserved','manual_zero_sentinel_disambiguated','private_content_scan',
            'row_reward_status_collector_consistency','all_totals_recomputed_from_rows',
            '17_independent_control_identities_and_outcomes','frozen_reviewed_identity_projection']
    def swap_automatic_statuses(report):
        rows=[report['mapping'][i]['tracks']['isolated'] for i in (0,2)]
        rows[0]['audited_status'],rows[1]['audited_status']=rows[1]['audited_status'],rows[0]['audited_status']

    mutations={
        'reject_missing_public_id':lambda r:r['mapping'].pop(),
        'reject_inflated_stage_total':lambda r:r['per_track_totals']['realistic'].__setitem__('raw_stage_reward_sum',50),
        'reject_clean_score_promotion':lambda r:r['per_track_totals']['realistic'].__setitem__('clean_official_score',0.94),
        'reject_manual_status_erasure':lambda r:r['mapping'][1]['tracks']['realistic'].__setitem__('audited_status','manual_review_pending'),
        'reject_changed_raw_scalar':lambda r:r['mapping'][0]['tracks']['realistic'].__setitem__('raw_rewards',{'reward':0.5}),
        'reject_partial_synthetic_pass':lambda r:r['synthetic_validation']['released_specification_fixtures'][0]['cases'].__setitem__('wrong','accepted'),
        'reject_changed_independent_control_outcome':lambda r:r['synthetic_validation']['independent_controls'][0].__setitem__('outcome','rejected'),
        'reject_changed_independent_control_name':lambda r:r['synthetic_validation']['independent_controls'][0].__setitem__('name','unreviewed_control'),
        'reject_duplicate_independent_control':lambda r:r['synthetic_validation']['independent_controls'].__setitem__(1,copy.deepcopy(r['synthetic_validation']['independent_controls'][0])),
        'reject_inflated_automatic_pass_total':lambda r:r['per_track_totals']['isolated'].__setitem__('automatic_reference_comparison_passes',50),
        'reject_inflated_automatic_stage_total':lambda r:r['per_track_totals']['isolated'].__setitem__('automatic_reference_comparison_stages',50),
        'reject_changed_failure_total':lambda r:r['per_track_totals']['isolated'].__setitem__('automatic_reference_comparison_failures',0),
        'reject_changed_manual_total':lambda r:r['per_track_totals']['isolated'].__setitem__('manual_zero_sentinel_rejections',0),
        'reject_swapped_audited_statuses':swap_automatic_statuses,
        'reject_changed_collector_score':lambda r:r['mapping'][0]['tracks']['isolated'].__setitem__('collector_accepted_score',1.0),
        'reject_changed_collector_status':lambda r:r['mapping'][0]['tracks']['isolated'].__setitem__('collector_status','manual_review_pending'),
        'reject_changed_instruction_digest':lambda r:r['mapping'][0]['tracks']['isolated'].__setitem__('instruction_sha256','0'*64),
        'reject_manual_positive_reward':lambda r:r['mapping'][1]['tracks']['isolated'].__setitem__('raw_rewards',{'reward':1.0}),
        'reject_boolean_raw_reward':lambda r:r['mapping'][0]['tracks']['isolated'].__setitem__('raw_rewards',{'reward':False}),
        'reject_private_path':lambda r:r['limitations'].append('/home/example/private/reference.json'),
        'reject_answer_body_field':lambda r:r['mapping'][0].__setitem__('body','synthetic hidden answer'),
    }
    for name,mutate in mutations.items():
        bad=copy.deepcopy(report);mutate(bad)
        try:check(bad)
        except (ValueError,KeyError,TypeError):checks.append(name)
        else:raise ValueError('Negative control accepted: '+name)
    print(json.dumps({'ok':True,'checks_passed':len(checks),'checks':checks,
        'report_sha256':hashlib.sha256(path.read_bytes()).hexdigest(),
        'verifier_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
        'identity_projection_sha256':IDENTITY_PROJECTION_SHA256,
        'scope':'Portable row/aggregate/control consistency, frozen reviewed identity binding and privacy. Private source bytes are not recomputed, private grading is not rerun, and reference answers are not independently proved.'},indent=2,sort_keys=True))


if __name__=='__main__':main()
