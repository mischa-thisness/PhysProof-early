#!/usr/bin/env python3
"""Validate audit completeness, provenance hashes and public-table arithmetic.

Portable mode checks the committed evidence. --verify-cache additionally checks
the local raw-body and extracted-text bytes; no network or benchmark keys used.
"""
import argparse
import collections
import hashlib
import json
import pathlib
import re

ROOT=pathlib.Path(__file__).resolve().parent

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--verify-cache',action='store_true')
    args=parser.parse_args()
    read=lambda p:json.loads(p.read_text())
    ledger=read(ROOT/'source-audit-ledger.json')
    rows=ledger['sources']
    expected={f'{n:02}' for n in range(1,62)}|{f'E{n:02}' for n in range(1,10)}
    assert len(rows)==70 and {x['source_id'] for x in rows}==expected
    assert sum(x['numbered_reference'] for x in rows)==61
    assert dict(collections.Counter(x['review'] for x in rows))==ledger['counts']
    assert sum(x['primary_fulltext_accessible'] for x in rows)==59
    assert all(not x['independent_result_replication'] for x in rows)
    assert all(x['scope'] and x['assessment'] and x['primary_url'].startswith('https://') for x in rows)
    assert not read(ROOT/'pipeline-status.json')['hyperresearch_complete']
    nreceipts=0;nraw=0;ntext=0
    for p in (ROOT/'evidence').glob('*.json'):
        j=read(p)
        if not isinstance(j,dict):continue
        for r in j.get('retrievals',[j]):
            if not isinstance(r,dict) or not r.get('requested_url'):continue
            nreceipts+=1
            if not r.get('sha256'):continue
            assert re.fullmatch('[0-9a-f]{64}',r['sha256']),str(p)
            assert r['bytes']>=0 and r['retrieved_utc']
            if r.get('format')=='gzip':assert 'text_path' not in r
            if args.verify_cache:
                raw=pathlib.Path(r['private_cache']).read_bytes()
                assert len(raw)==r['bytes'] and hashlib.sha256(raw).hexdigest()==r['sha256'],str(p)
                nraw+=1
                if r.get('text_path'):
                    b=pathlib.Path(r['text_path']).read_text(errors='replace').encode('utf-8')
                    assert hashlib.sha256(b).hexdigest()==r['text_sha256'],str(p)
                    ntext+=1
    bad=next(x for x in rows if x['source_id']=='15')
    assert len(bad['rejected_retrievals'])==1
    assert all('supp-15-pmc.json'!=r['receipt'].split('/')[-1] for r in bad['successful_retrievals'])
    table=read(ROOT/'table4-arithmetic.json')
    from check_table4 import compute_rows
    public_rows=read(ROOT/'public-table4-rows.json')
    assert public_rows['html_sha256']==read(ROOT/'evidence/paper-html.json')['sha256']
    assert compute_rows(public_rows)==table, 'All ten public grade-column totals and discordances must match'
    if args.verify_cache:
        from check_table4 import compute, extract_rows
        html=pathlib.Path(read(ROOT/'evidence/paper-html.json')['private_cache'])
        assert extract_rows(html)==public_rows, 'Committed rows must match the cached public source table'
        assert compute(html)==table
    addendum=read(ROOT/'gapfill-ledger.json')
    assert hashlib.sha256((ROOT/'source-audit-ledger.json').read_bytes()).hexdigest()==addendum['baseline_ledger_sha256']
    updates=addendum['updates']
    assert len(updates)==10 and {r['source_id'] for r in updates}=={'12','16','60',*[f'E{n:02}' for n in range(1,8)]}
    reviews={r['source_id']:r['review'] for r in rows}
    for row in updates:
        assert row['prior_review']==reviews[row['source_id']]
        assert not row['independent_result_replication'] and row['scope'] and row['assessment']
        reviews[row['source_id']]=row['review']
        evidence=row.get('new_primary_evidence')
        if evidence and evidence['raw_fulltext_sha256']:
            assert read(ROOT/evidence['receipt'])['sha256']==evidence['raw_fulltext_sha256']
    updated_counts=dict(collections.Counter(reviews.values()))
    assert updated_counts==addendum['updated_review_counts']
    assert updated_counts['scoped_primary_text']+updated_counts['primary_text_via_web']==64
    assert updated_counts['partial_primary_preview']==1
    assert {sid for sid,review in reviews.items() if review in ('metadata_only','metadata_and_abstract')}==set(addendum['remaining_body_gaps'])
    nrendered=0
    if args.verify_cache:
        for page in read(ROOT/'evidence/gap-E03-visual-review.json')['rendered_pages']:
            assert hashlib.sha256(pathlib.Path(page['private_path']).read_bytes()).hexdigest()==page['sha256']
            nrendered+=1
    result={'status':'passed','source_count':70,'numbered':61,'appendix':9,
            'baseline_review_counts':ledger['counts'],'updated_review_counts':updated_counts,
            'scoped_primary_text_count':64,'partial_book_preview_count':1,'remaining_body_gaps':addendum['remaining_body_gaps'],
            'rendered_page_hashes_checked':nrendered,'retrieval_attempts_checked':nreceipts,
            'raw_hashes_checked':nraw,'text_hashes_checked':ntext,
            'cache_checked':args.verify_cache,'table4_totals_match':True,
            'table4_columns_recomputed':10,
            'scope':'Source evidence consistency and public arithmetic; no scientific result replication or hidden-key regrading.'}
    print(json.dumps(result,indent=2))

if __name__=='__main__':main()
