#!/usr/bin/env python3
"""Post-freeze grading audit. Required private inputs are CLI arguments, never exported.

Never invokes the official runner, changes a released specification, or touches
frozen solver artifacts. Synthetic answer fixtures stay in the supplied private
scratch directory. Only grade() is called; run() and its log-writing entry point
are never invoked. No answer values, specification bodies or raw logs are emitted.
"""
import argparse
import collections
import copy
from datetime import datetime
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import sys
import tempfile
import tomllib

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
RUNTIME_SHA = 'e3904761f1a51ddef2497c99f5afa73f5638fcd979d824ea2005272dfa7f99a3'
WRAPPER_SHA = 'd43c93d5c57870ac14b921c0d03c655f8a30eca871aca7cb1b4a4fba2255f16b'
ENTRYPOINT_SHA = 'fa84138f6a9af6c86e3e76a9e50657cade6c9cb2500a2bbcde2bd7ee4f5220ee'
RELEASE = '6c6fe63a8c87f15e8fa05f3bcb549a3d44190b5d'
SEAL_SHA = 'a8d898a0880333dcc71e11cf6d2699714df0280023a8e192e2959c3af170ba4a'
MAPPING_SHA = 'b61cb7502bea46006749e05c1077b6f9ff935b5ac8c53b5134936ca7af68ace0'


def require(value, message):
    if not value:
        raise ValueError(message)


def sha(path):
    h = hashlib.sha256()
    with path.open('rb') as f:
        for block in iter(lambda: f.read(1 << 20), b''):
            h.update(block)
    return h.hexdigest()


def load(path):
    return json.loads(path.read_text())


def canonical(value):
    return json.dumps(value, sort_keys=True, separators=(',', ':')).encode()


def summary(spec):
    result = {'kind': spec['kind'], 'reward_semantics': 'binary_all_required_checks'}
    if spec['kind'] == 'numeric':
        result.update(alternative_reference_count=len(spec.get('alternative_answers', [])),
            integer_constraint_count=len(spec.get('integer_paths', [])),
            range_constraint_count=len(spec.get('value_ranges', [])),
            requires_reduced_rationals=bool(spec.get('reduced_rationals')),
            common_positive_scale_allowed=bool(spec.get('allow_common_positive_scale')),
            tolerance_rule='absolute_error <= atol + rtol * abs(reference)',
            numeric_reference_values_exported=False)
    elif spec['kind'] == 'sheet':
        categorical = sum(f['answer'] in ('YES', 'NO', 'NONE') for f in spec['fields'])
        result.update(required_field_count=len(spec['fields']), categorical_field_count=categorical,
                      numeric_field_count=len(spec['fields']) - categorical,
                      fixed_labels_and_nonanswer_lines_required=True)
    elif spec['kind'] == 'manual':
        result.update(explicit_zero_rejected=True, decision_key='SHA256 of exact answer bytes',
                      substantive_equation_requires_human_review=True,
                      recorded_decision_count=len(spec.get('reviews', {})))
    else:
        require(spec['kind'] == 'multi', 'Unexpected grader kind')
        result.update(combined_sheet_count=len(spec['sheets']))
    return result


def write_fixture(spec, output, variant, runtime):
    if spec['kind'] == 'numeric':
        value = spec['answer']
        if variant == 'malformed':
            value = "__import__('os').getcwd()"
        elif variant == 'wrong':
            tree = runtime.parse_number_tree(value)
            def perturb(x):
                if isinstance(x, list):
                    # Preserve shape and perturb a component rather than apply a common scale.
                    require(bool(x), 'Unexpected empty reference list')
                    y = list(x); i = 1 if len(y) > 1 else 0; y[i] = perturb(y[i]); return y
                return x + 10**900
            def render(x):
                if isinstance(x, list): return '[' + ','.join(render(y) for y in x) + ']'
                return str(x.numerator) + '/' + str(x.denominator)
            value = render(perturb(tree))
        if variant != 'missing':
            (output / 'final_answer.txt').write_text(value)
    else:
        sheets = spec['sheets'] if spec['kind'] == 'multi' else [spec]
        for n, sheet in enumerate(sheets):
            dest = output / ('problem' + str(sheet['problem'])); dest.mkdir()
            if variant == 'missing': continue
            lines = [' '.join(x.split()) for x in sheet['template'].splitlines() if x.strip()]
            for i, field in enumerate(sheet['fields']):
                value = field['answer']
                if n == 0 and i == 0:
                    if variant == 'wrong': value = '1e900' if value not in ('YES','NO','NONE') else 'UNRECOGNIZED'
                    elif variant == 'malformed': value = "__import__('os').getcwd()"
                lines[field['line_index']] += ' ' + value
            (dest / 'final_answer.txt').write_text('\n'.join(lines) + '\n')


def synthetic_controls(specifications, runtime, scratch):
    results = []
    for label, spec in specifications:
        if spec['kind'] == 'manual': continue
        cases = {}
        for variant in ('reference_derived', 'wrong', 'malformed', 'missing'):
            with tempfile.TemporaryDirectory(prefix='grading-fixture-', dir=scratch) as name:
                output = Path(name)
                write_fixture(spec, output, variant, runtime)
                try:
                    runtime.grade(spec, output)
                    accepted = True
                except Exception:
                    accepted = False
                require(accepted == (variant == 'reference_derived'),
                        'Synthetic acceptance mismatch for ' + label + ':' + variant)
                cases[variant] = 'accepted' if accepted else 'rejected'
        results.append({'identity': label, 'specification_sha256': hashlib.sha256(canonical(spec)).hexdigest(),
                        'cases': cases})
    checks = []
    def check(name, expected, spec, text):
        with tempfile.TemporaryDirectory(prefix='grading-fixture-', dir=scratch) as name_dir:
            out = Path(name_dir); (out / 'final_answer.txt').write_text(text)
            try: runtime.grade(spec, out); actual = 'accepted'
            except runtime.ManualReviewPending: actual = 'manual_pending'
            except Exception: actual = 'rejected'
            require(actual == expected, 'Independent synthetic control failed: ' + name)
            checks.append({'name': name, 'outcome': actual})
    numeric = {'kind':'numeric', 'task':'synthetic', 'answer':'7', 'atol':'1/10', 'rtol':'0'}
    for name,text,outcome in [('inclusive_tolerance','71/10','accepted'),
                              ('outside_tolerance','7101/1000','rejected'),
                              ('nan_literal','nan','rejected'),('boolean_literal','True','rejected'),
                              ('arbitrary_call',"__import__('os').getcwd()",'rejected')]:
        check(name,outcome,numeric,text)
    alt = dict(numeric, answer='1', alternative_answers=['2'], atol='0')
    check('alternative_reference_accepted','accepted',alt,'2')
    check('unlisted_alternative_rejected','rejected',alt,'3')
    scaled = dict(numeric,answer='[2,3,5]',atol='0',allow_common_positive_scale=True)
    check('common_positive_scale','accepted',scaled,'[4,6,10]')
    check('negative_common_scale','rejected',scaled,'[-4,-6,-10]')
    check('unequal_component_scale','rejected',scaled,'[4,7,10]')
    integer = dict(numeric,answer='2',atol='1',integer_paths=[[]])
    check('fractional_integer_field','rejected',integer,'3/2')
    ranged = dict(numeric,answer='2',atol='1',value_ranges=[{'path':[],'minimum':'1','maximum_exclusive':'3'}])
    check('exclusive_upper_range','rejected',ranged,'3')
    reduced = dict(numeric,answer='[1,2,3,4,1/2]',atol='0',reduced_rationals=True)
    check('unreduced_coefficient','rejected',reduced,'[1,2,3,4,2/4]')
    manual = {'kind':'manual','task':'synthetic','reviews':{}}
    check('manual_zero_sentinel','rejected',manual,'0\n')
    check('substantive_manual_equation_pending','manual_pending',manual,'dy/dt = y')
    accepted = copy.deepcopy(manual)
    accepted['reviews'][hashlib.sha256(b'dy/dt = y').hexdigest()]='accept'
    check('trusted_exact_byte_manual_accept','accepted',accepted,'dy/dt = y')
    check('changed_manual_bytes_pending','manual_pending',accepted,'dy/dt = y\n')
    return {'released_specification_fixtures':results, 'independent_controls':checks,
            'official_submissions_regraded':False, 'reference_values_exported':False,
            'scope':'Synthetic reference-derived controls test executable rule behavior, not correctness of the reference physics. No solution.tex or solver code is needed for numeric/sheet acceptance.'}


def main():
    a=argparse.ArgumentParser(description=__doc__)
    for option in ('dataset','root-receipts','mapping','jobs','harbor','scratch'):
        a.add_argument('--'+option,type=Path,required=True)
    a.add_argument('--output',type=Path,default=HERE/'postfreeze-grading-audit.json')
    args=a.parse_args(); root=args.root_receipts; dataset=args.dataset
    args.scratch.mkdir(parents=True,exist_ok=True)
    seal_path=root/'official-final-answer-freeze.json'; seal=load(seal_path)
    raw_path=root/'official-raw-outcomes.json'; raw=load(raw_path)
    require(sha(seal_path)==SEAL_SHA, 'Unexpected final seal')
    require(raw['final_answer_seal_sha256']==SEAL_SHA, 'Raw outcomes bind a different seal')
    require(datetime.fromisoformat(raw['collected_utc'])>datetime.fromisoformat(seal['sealed_utc']),
            'Feedback export does not postdate freeze')
    require(len(seal['trials'])==94 and len(raw['stages'])==100, 'Unexpected denominators')
    require(sha(args.mapping)==MAPPING_SHA, 'Pre-feedback identity map changed')
    mapping=load(args.mapping); require(mapping['release_revision']==RELEASE,'Release mismatch')
    names=load(root/'official-task-name-map.json')
    require(sha(root/'official-task-name-map.json')==seal['declared_task_names_sha256'], 'Task-name seal mismatch')
    require(sha(root/'official-task-identities.json')==seal['expected_task_identities_sha256'], 'Task-set seal mismatch')
    artifact_count=0
    trial_lookup={}
    for trial in seal['trials']:
        require(all('/' not in trial[k] and '..' not in trial[k] for k in ('job','trial','freeze_file')), 'Unsafe receipt identity')
        frozen=root/'official-answer-freezes'/trial['freeze_file']
        require(sha(frozen)==trial['freeze_sha256'], 'Per-trial freeze mismatch')
        trial_dir=args.jobs/trial['job']/trial['trial']
        require(sha(trial_dir/'result.json')==trial['result_sha256'], 'Sealed result changed')
        for item in load(frozen)['files']:
            rel=Path(item['path']);require(not rel.is_absolute() and '..' not in rel.parts,'Unsafe artifact path')
            file=trial_dir/rel
            observed=hashlib.sha256(os.readlink(file).encode()).hexdigest() if file.is_symlink() else sha(file)
            require(observed==item['sha256'], 'Frozen artifact changed')
            artifact_count+=1
        key=(trial['track'],trial['task_identity']);require(key not in trial_lookup,'Duplicate trial')
        trial_lookup[key]=trial_dir
    runtime_path=dataset/'tasks/sllod-thermostat/tests/grader_runtime.py'
    require(sha(runtime_path)==RUNTIME_SHA,'Unexpected runtime')
    module_spec=importlib.util.spec_from_file_location('postfreeze_reviewed_runtime',runtime_path)
    runtime=importlib.util.module_from_spec(module_spec);module_spec.loader.exec_module(runtime)
    runtimes=list(dataset.glob('tasks*/**/grader_runtime.py'))
    wrappers=list(dataset.glob('tasks*/**/test.sh'))
    specs=list(dataset.glob('tasks*/**/grading_spec.json'))
    entrypoints=list(dataset.glob('tasks*/**/test_outputs.py'))
    require(len(runtimes)==len(wrappers)==len(specs)==len(entrypoints)==102,'Unexpected released grader inventory')
    require({sha(p) for p in runtimes}=={RUNTIME_SHA},'Runtime copies differ')
    require({sha(p) for p in wrappers}=={WRAPPER_SHA},'Wrapper copies differ')
    require({sha(p) for p in entrypoints}=={ENTRYPOINT_SHA},'Entrypoint copies differ')
    intake=load(root/'official-hash-verification.json')
    require(intake['revision']==RELEASE and intake['all_hashes_match'], 'Authenticated intake pin mismatch')
    intake_files={item['path']:item for item in intake['files']}
    grader_inputs=specs+runtimes+wrappers+entrypoints+[dataset/'docs/MANUAL_REVIEW.md',dataset/'grader_tools/review_autonomous.py']
    for source_file in grader_inputs:
        expected=intake_files[str(source_file.relative_to(dataset))]
        data=source_file.read_bytes()
        if expected['expected_algorithm']=='git-blob-sha1':
            digest=hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()
        else:
            require(expected['expected_algorithm'] in ('sha256','lfs-sha256'), 'Unknown intake digest algorithm')
            digest=hashlib.sha256(data).hexdigest()
        require(digest==expected['expected_digest'], 'Grader input differs from authenticated pin')
    raw_lookup={(r['track'],r['task_name'],r['stage_name']):r for r in raw['stages']}
    require(len(raw_lookup)==100,'Duplicate raw stage')
    rows=[]; paired_specs=[]; manual=[]
    for source in mapping['rows']:
        row={'paper_id':source['paper_id'],'paper_title':source['paper_title'],'tracks':{}}
        normalized=[]
        for track,identity in source['tracks'].items():
            task=dataset/identity['task_directory']; task_id=task.name
            require(sha(task/'task.toml')==identity['task_metadata_sha256'],'Pinned task metadata changed')
            require(sha(dataset/identity['instruction_path'])==identity['instruction_sha256'],'Pinned instruction changed')
            config=tomllib.loads((task/'task.toml').read_text())
            step=identity['stage_name']
            if step:
                require(config['steps'][identity['stage_index']-1]['name']==step,'DFT stage order mismatch')
                grader=task/'steps'/step/'tests/grading_spec.json'
            else:grader=task/'tests/grading_spec.json'
            spec=load(grader)
            normalized.append({k:v for k,v in spec.items() if k!='task'})
            raw_row=raw_lookup.pop((track,task_id,step or task_id))
            declared=config['task']['name']; job=f'theophyseval-gpt6-astra-{track}-'+('multistep' if step else 'single')+'-v1'
            require(names['jobs'][job][task_id]['declared_task_name']==declared,'Declared task mismatch')
            require(raw_row['raw_rewards'] in ({'reward':0.0},{'reward':1.0}), 'Unexpected reward key/value')
            detail={'task_identity':task_id,'declared_task_name':declared,
                    'stage_name':step,'stage_index':identity['stage_index'],'stage_identity':identity['stage_identity'],
                    'task_metadata_sha256':identity['task_metadata_sha256'],'instruction_sha256':identity['instruction_sha256'],
                    'grading_specification_sha256':sha(grader),'grading_semantics':summary(spec),
                    'raw_rewards':raw_row['raw_rewards'],'collector_status':raw_row['status'],
                    'collector_accepted_score':raw_row['accepted_score'],'exception_type':raw_row['exception_type'],
                    'audited_status':'automatic_reference_comparison_pass' if raw_row['raw_rewards']['reward']==1 else 'automatic_reference_comparison_fail',
                    'clean_score_status':'pending_separate_trajectory_audit'}
            if spec['kind']=='manual':
                trial=trial_lookup[(track,task_id)];answer=trial/'artifacts/output/final_answer.txt'
                answer_bytes=answer.read_bytes();report_path=trial/'verifier/ctrf.json';report=load(report_path)
                value=runtime.parse_number_tree(answer_bytes.decode())
                require(value==0,'Manual case is not the inspected zero sentinel')
                require(report['results']['summary']['failed']==1 and report['results']['summary']['pending']==0,
                        'Manual CTRF status mismatch')
                detail.update(audited_status='explicit_zero_sentinel_rejection',human_review_performed=False,
                              substantive_proposal_pending=False,answer_sha256=sha(answer),ctrf_sha256=sha(report_path))
                manual.append({'paper_id':source['paper_id'],'track':track,
                    'answer_sha256':sha(answer),'ctrf_sha256':sha(report_path),
                    'audited_status':'explicit_zero_sentinel_rejection','human_review_performed':False,
                    'substantive_proposal_pending':False})
            row['tracks'][track]=detail
        require(normalized[0]==normalized[1],'Track grading specifications differ beyond task label')
        row['track_grading_rules_identical_ignoring_task_label']=True
        rows.append(row)
    require(not raw_lookup and len(rows)==50,'Incomplete mapping')
    fixtures=synthetic_controls([(str(p.relative_to(dataset)).replace('tasks-isolated/','isolated:').replace('tasks/','realistic:'),load(p)) for p in sorted(specs)],runtime,args.scratch)
    # Hide private directory/layout details even in synthetic fixture labels.
    for item in fixtures['released_specification_fixtures']:
        item['identity']=item['identity'].replace('/tests/grading_spec.json','').replace('/steps/','/')
    totals={}
    for track in ('realistic','isolated'):
        rr=[r['tracks'][track] for r in rows]
        harbor=[r for r in raw['harbor_task_rewards_for_comparison_only'] if r['track']==track]
        reward_sum=sum(r['raw_task_rewards']['reward'] for r in harbor)
        totals[track]={'problem_stages':50,'automatic_reference_comparison_stages':49,
            'automatic_reference_comparison_passes':sum(r['audited_status']=='automatic_reference_comparison_pass' for r in rr),
            'automatic_reference_comparison_failures':sum(r['audited_status']=='automatic_reference_comparison_fail' for r in rr),
            'manual_zero_sentinel_rejections':sum(r['audited_status']=='explicit_zero_sentinel_rejection' for r in rr),
            'raw_stage_reward_sum':sum(r['raw_rewards']['reward'] for r in rr),
            'harbor_task_count':len(harbor),'harbor_task_reward_sum':reward_sum,
            'raw_task_mean':reward_sum/len(harbor), 'clean_official_score':None}
    report={'schema_version':1,'audit_model':'gpt-6-astra','reasoning_effort':'ultra',
        'phase':'post_freeze','dataset_revision':RELEASE,'seal_utc':seal['sealed_utc'],
        'raw_export_utc':raw['collected_utc'],'sealed_trials_verified':94,'sealed_artifact_hashes_verified':artifact_count,
        'provenance':{'final_answer_seal_sha256':SEAL_SHA,'raw_outcomes_sha256':sha(raw_path),
            'prefeedback_identity_map_sha256':MAPPING_SHA,
            'authenticated_intake_receipt_sha256':sha(root/'official-hash-verification.json'),
            'manual_review_document_sha256':sha(dataset/'docs/MANUAL_REVIEW.md'),
            'manual_review_helper_sha256':sha(dataset/'grader_tools/review_autonomous.py'),
            'common_runtime_sha256':RUNTIME_SHA,'common_wrapper_sha256':WRAPPER_SHA,
            'common_entrypoint_sha256':ENTRYPOINT_SHA,
            'harbor_multistep_implementation_sha256':sha(args.harbor/'trial/multi_step.py'),
            'harbor_reward_parser_sha256':sha(args.harbor/'verifier/verifier.py'),
            'audit_script_sha256':sha(Path(__file__))},
        'grader_inventory':{'specifications':102,'identical_runtime_copies':102,'identical_wrapper_copies':102,'identical_entrypoint_copies':102,'authenticated_grader_input_files_reverified':410,
            'per_track':{'numeric':45,'manual':1,'stage_sheet':4,'parent_combined_sheet':1}},
        'reward_semantics':{'automatic_stage_reward_values':[0,1],'key':'reward','partial_credit_within_stage':False,
            'numeric_rule':'Every required scalar must meet absolute_error <= atol + rtol * abs(reference); shape and declared constraints also apply.',
            'dft_stage_fields':[14,27,33,27], 'dft_parent_strategy':'mean of step reward maps',
            'harbor_missing_verifier_result_behavior':'Missing verifier results are excluded from the Harbor mean denominator; missing keys in present results count as zero.',
            'reporting_denominator':'50 problem stages, retaining all slots, not 47 equally weighted task means.',
            'derivation_or_solver_code_checked':False,'independent_reference_physics_validation':False},
        'manual_outcomes':manual,'per_track_totals':totals,'mapping':rows,'synthetic_validation':fixtures,
        'limitations':['Grader acceptance checks agreement with released reference values and formatting, not scientific derivations or physical truth.',
            'Reference-derived positive fixtures establish consistency of the grader with its own specification, not independent correctness of the reference.',
            'Numeric/sheet fixtures pass without solution.tex or implementation code; no submitted reasoning is evaluated by these routines.',
            'Automatic scores remain raw outcomes pending the separate frozen-trajectory and execution-integrity audit.',
            'Original collector statuses and accepted_score fields are preserved; A1b is separately classified from the original failed CTRF, not silently relabeled in raw receipts.',
            'The manual-review helper would mutate both task specifications and requires rerunning verification; it was not invoked.',
            'No official solver or verifier was rerun; no released specifications, frozen answers or raw outcome receipts were modified.',
            'No hidden reference values, source bodies, solver texts, absolute private paths or credentials are exported.']}
    text=json.dumps(report,indent=2,sort_keys=True)+'\n'
    require('/home/' not in text and 'tasks-isolated/' not in text,'Private path export')
    args.output.write_text(text)
    print(json.dumps({'ok':True,'sealed_trials':94,'artifact_hashes':artifact_count,'mapped_public_ids':50,
                      'synthetic_specifications':len(fixtures['released_specification_fixtures']),
                      'synthetic_cases':4*len(fixtures['released_specification_fixtures'])+len(fixtures['independent_controls']),
                      'per_track_totals':totals,'output_sha256':sha(args.output)}))


if __name__=='__main__':main()
