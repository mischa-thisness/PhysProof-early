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


def require(ok,message):
    if not ok: raise ValueError(message)


def check(report):
    require(report['phase']=='post_freeze','Wrong exposure phase')
    require(report['sealed_trials_verified']==94 and report['sealed_artifact_hashes_verified']==1516,'Wrong seal coverage')
    require(report['provenance']['audit_script_sha256']==hashlib.sha256((HERE/'audit_postfreeze_graders.py').read_bytes()).hexdigest(),'Audit script changed')
    ids=[r['paper_id'] for r in report['mapping']]
    expected=[f'A{a}{chr(97+b)}' for a,n in enumerate([5,5,3,3,5,4,7,2,5,5,6],1) for b in range(n)]
    require(ids==expected and len(ids)==50,'Public problem identity set/order changed')
    require(report['grader_inventory']=={'specifications':102,'identical_runtime_copies':102,
        'identical_wrapper_copies':102,'identical_entrypoint_copies':102,'authenticated_grader_input_files_reverified':410,'per_track':{'numeric':45,'manual':1,'stage_sheet':4,'parent_combined_sheet':1}},'Wrong grader inventory')
    for track in ('realistic','isolated'):
        rows=[r['tracks'][track] for r in report['mapping']]
        require(len({r['stage_identity'] for r in rows})==50,'Duplicate stage')
        require(len({r['task_identity'] for r in rows})==47,'Wrong task denominator')
        require(collections.Counter(r['grading_semantics']['kind'] for r in rows)=={'numeric':45,'sheet':4,'manual':1},'Wrong kinds')
        require(all(r['raw_rewards'] in ({'reward':0.0},{'reward':1.0}) for r in rows),'Invalid raw reward')
        require(all(r['exception_type'] is None for r in rows),'Execution exception was dropped')
        require(all(r['clean_score_status']=='pending_separate_trajectory_audit' for r in rows),'Unreviewed clean-score promotion')
        require(all(r['track_grading_rules_identical_ignoring_task_label'] for r in report['mapping']),'Track rule discrepancy')
        outcomes=collections.Counter(r['audited_status'] for r in rows)
        require(outcomes=={'automatic_reference_comparison_pass':47,'automatic_reference_comparison_fail':2,
                          'explicit_zero_sentinel_rejection':1},'Outcome categories changed')
        total=report['per_track_totals'][track]
        require(total['problem_stages']==50 and total['harbor_task_count']==47,'Denominator changed')
        require(total['raw_stage_reward_sum']==sum(r['raw_rewards']['reward'] for r in rows)==47,'Stage points mismatch')
        require(total['harbor_task_reward_sum']==44 and total['raw_task_mean']==44/47,'Task weighting mismatch')
        require(total['clean_official_score'] is None,'Raw grade promoted to clean score')
        manual=next(r for r in rows if r['grading_semantics']['kind']=='manual')
        require(manual['collector_status']=='manual_review_pending' and manual['collector_accepted_score'] is None,'Original collector classification overwritten')
        require(manual['human_review_performed'] is False and manual['substantive_proposal_pending'] is False,'Manual review overclaim')
        require(manual['audited_status']=='explicit_zero_sentinel_rejection','Sentinel failure hidden')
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
    require(len(synthetic['independent_controls'])==17,'Independent control gap')
    require(synthetic['official_submissions_regraded'] is False,'Official rerun forbidden')
    require(synthetic['reference_values_exported'] is False,'Reference export forbidden')
    privacy.privacy_scan(report)


def main():
    path=HERE/'postfreeze-grading-audit.json';report=json.loads(path.read_text());check(report)
    checks=['94_trial_1516_artifact_seal_counts','50_public_ids_100_stage_mapping','47_task_vs_50_stage_denominators',
            '102_grader_inventory','98_automatic_stage_rules_plus_2_manual_stages','417_synthetic_cases',
            'original_collector_status_preserved','manual_zero_sentinel_disambiguated','private_content_scan']
    mutations={
        'reject_missing_public_id':lambda r:r['mapping'].pop(),
        'reject_inflated_stage_total':lambda r:r['per_track_totals']['realistic'].__setitem__('raw_stage_reward_sum',50),
        'reject_clean_score_promotion':lambda r:r['per_track_totals']['realistic'].__setitem__('clean_official_score',0.94),
        'reject_manual_status_erasure':lambda r:r['mapping'][1]['tracks']['realistic'].__setitem__('audited_status','manual_review_pending'),
        'reject_changed_raw_scalar':lambda r:r['mapping'][0]['tracks']['realistic'].__setitem__('raw_rewards',{'reward':0.5}),
        'reject_partial_synthetic_pass':lambda r:r['synthetic_validation']['released_specification_fixtures'][0]['cases'].__setitem__('wrong','accepted'),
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
        'scope':'Portable report consistency and privacy, not rerunning private grading or independently proving reference answers.'},indent=2,sort_keys=True))


if __name__=='__main__':main()
