#!/usr/bin/env python3
"""Check public paper summaries against retained scientific audit receipts."""
import hashlib
import argparse
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[2]
PAPER = ROOT / 'Papers/theophyseval-gpt6'
META = Path(__file__).resolve().parent


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def trajectory_summary():
    folder = ROOT / 'META/theophyseval-gpt6-lean-2026-10-17'
    findings_path = folder / 'postfreeze-trajectory-findings.json'
    screening_path = folder / 'postfreeze-trajectory-audit.json'
    f = json.loads(findings_path.read_text())
    assert f['screening_receipt_sha256'] == sha(screening_path)
    g = json.loads((ROOT / 'META/theophyseval-gpt6-sources-2026-10-17/postfreeze-grading-audit.json').read_text())
    names = {hashlib.sha256((r['tracks']['isolated']['task_identity'] + ':single').encode()).hexdigest():r['paper_id']
             for r in g['mapping'] if r['tracks']['isolated']['stage_name'] is None}
    affected = [{'paper_id':names[r['stage_id']], 'call_count':r['call_count'],
                 'return_classifications':r['return_classifications']}
                for r in f['isolated_condition']['affected_stages']]
    return {'findings_sha256':sha(findings_path), 'screening_sha256':sha(screening_path),
            'scope':f['scope'], 'isolated_condition':f['isolated_condition']['classification'],
            'connected_search_calls':f['isolated_condition']['connected_search_calls'],
            'return_classifications':f['isolated_condition']['return_classifications'],
            'affected_public_problems':sorted(affected,key=lambda r:r['paper_id']),
            'grading_reference_and_feedback':f['grading_reference_and_feedback']['classification'],
            'limitations':f['unavailable_or_bounded_evidence']['limits'],
            'encrypted_reasoning_entries':f['unavailable_or_bounded_evidence']['empty_reasoning_summaries'],
            'truncated_tool_return_markers':f['unavailable_or_bounded_evidence']['truncated_tool_return_record_markers'],
            'realistic_incidental_benchmark_context':f['grading_reference_and_feedback']['realistic_public_benchmark_context']['classification'],
            'dft_cleanup_records_clear':f['dft_guard_review']['all_eight_cleanup_records_no_surviving_post_baseline_process'],
            'dft_guard_log_freeze_limit':f['dft_guard_review']['freeze_limit']}


def refresh():
    path = PAPER / 'publication-audit.json'
    public = json.loads(path.read_text())
    public['manuscript_sha256'] = sha(PAPER / 'main.tex')
    official = public['official_evaluation']
    official['access_audit'] = trajectory_summary()
    official['condition_validity']['realistic'] = 'Open-web condition with disclosed local adaptations; completed bounded trajectory audit, not a universal noninterference certificate'
    official['clean_score_status'] = 'No benchmark-compliant isolated score: connected search returned scientific content. Realistic raw grades remain scoped to the adapted run and bounded audit.'
    public['component_commits']['postfreeze_trajectory'] = '05932d3175b6c7c4e64d19ff85053ea00545336e'
    path.write_text(json.dumps(public,indent=2) + '\n')


def check():
    public = json.loads((PAPER / 'publication-audit.json').read_text())
    source_path = ROOT / 'META/theophyseval-gpt6-sources-2026-10-17/publication-source-audit.json'
    grading_path = ROOT / 'META/theophyseval-gpt6-sources-2026-10-17/postfreeze-grading-audit.json'
    grading = json.loads(grading_path.read_text())
    raw = json.loads((META / 'official-raw-outcomes.json').read_text())
    seal_path = META / 'official-final-answer-freeze.json'
    seal = json.loads(seal_path.read_text())
    assert public['manuscript_sha256'] == sha(PAPER / 'main.tex')
    assert public['author']['runtime'] == 'gpt-6-astra'
    assert public['author']['reasoning_effort'] == 'ultra'
    assert sha(PAPER / 'source-audit.json') == sha(source_path) == public['sources']['public_ledger_sha256']
    sources = json.loads(source_path.read_text())['coverage']
    for local, key in [('total','total_sources'),('scoped_primary_text','scoped_primary_text'),
                       ('partial_book_preview','partial_book_preview'),('unavailable_article_bodies','unavailable_article_body'),
                       ('limited_dataset_record','limited_dataset_entry')]:
        assert public['sources'][local] == sources[key]
    formal = ROOT / public['formal']['path']
    assert public['formal']['source_sha256'] == sha(formal)
    assert len(re.findall(r'^theorem\s', formal.read_text(), re.M)) == public['formal']['theorems'] == 43
    assert public['formal']['guard_commands'] == 86
    assert public['local_results']['problem_count'] == 8
    assert public['local_results']['partial_problem_count'] == 1
    assert public['local_results']['unattempted_local_problem_count'] == 41
    official = public['official_evaluation']
    assert official['score'] is None
    assert official['grading_audit_sha256'] == sha(grading_path)
    assert official['raw_outcomes_sha256'] == sha(META / 'official-raw-outcomes.json')
    assert official['final_answer_seal_sha256'] == sha(seal_path) == raw['final_answer_seal_sha256']
    assert len(seal['trials']) == 94 and len(raw['stages']) == 100
    expected = [{'paper_id': r['paper_id'], 'title': r['paper_title'], 'tracks': {
        track: {k:r['tracks'][track][k] for k in ('task_identity','stage_identity','raw_rewards','audited_status')}
        for track in ('isolated','realistic')}} for r in grading['mapping']]
    assert len(expected) == 50 and official['stages'] == expected
    for track in ('isolated','realistic'):
        rows = [r for r in raw['stages'] if r['track'] == track]
        total = sum(r['raw_rewards']['reward'] for r in rows)
        assert total == official['raw_released_grader_points'][track] == grading['per_track_totals'][track]['raw_stage_reward_sum']
        assert len(rows) == official['raw_stage_denominator'] == 50
    assert official['grading_inputs_verified'] == 410
    assert official['synthetic_grading_checks_passed'] == 417
    assert official['condition_validity']['isolated'].startswith('Invalid closed-book condition')
    assert official['access_audit'] == trajectory_summary()
    assert 'pre-freeze' in public['sources']['temporal_scope']
    for name in ('main.tex','index.html','web-template.html','publication-audit.json','source-audit.json','web-receipt.json'):
        text = (PAPER / name).read_text()
        assert not re.search(r'/home/|/tmp/|file://|hf_[A-Za-z0-9]{20,}', text), 'Private path or token pattern: ' + name
    return {'result':'passed','public_problem_rows':50,'raw_stage_rows':100,
            'sealed_trials':94,'nominal_isolated_closed_book_status':'invalid',
            'publication_audit_sha256':sha(PAPER / 'publication-audit.json'),
            'manuscript_sha256':sha(PAPER / 'main.tex'),
            'scope':'Public summary consistency and selected privacy patterns; not a fresh scientific proof or full secret scan'}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--refresh', action='store_true', help='Refresh manuscript fingerprint and derived public trajectory summary before regenerating HTML')
    args = parser.parse_args()
    if args.refresh:
        refresh()
    print(json.dumps(check(), indent=2))
