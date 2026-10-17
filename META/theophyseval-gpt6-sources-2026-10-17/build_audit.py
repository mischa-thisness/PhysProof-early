#!/usr/bin/env python3
"""Join public retrieval receipts with human-readable GPT-6-Astra audit notes.

No network calls; never reads official benchmark payloads. Raw primary sources
remain in the worker's private Git directory. Metadata and hashes are portable.
"""
import collections
import hashlib
import json
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parent

def read(path):
    return json.loads(path.read_text())

def metadata(receipts):
    """Extract deposited bibliographic facts, preserving provenance."""
    facts=[]
    for path, r in receipts:
        m=r.get('metadata', {})
        if m.get('citation_title'):
            facts.append({'receipt':path, 'title':m['citation_title'][0],
                          'authors':m.get('citation_author', []),
                          'date':m.get('citation_date', m.get('citation_publication_date', []))})
        if 'api.crossref.org/works/' in r.get('requested_url','') and r.get('ok'):
            x=read(pathlib.Path(r['private_cache'])).get('message', {})
            facts.append({'receipt':path, 'title':x.get('title',[''])[0],
                          'authors':[' '.join(filter(None,[a.get('given'),a.get('family')])) for a in x.get('author',[])],
                          'date':x.get('published'), 'doi':x.get('DOI'),
                          'container':x.get('container-title'), 'page':x.get('page')})
    return facts

def build():
    refs=read(ROOT/'references.json')
    extra=read(ROOT/'embedded-source-urls.json')
    notes=read(ROOT/'source-notes.json')
    assert len(refs)==61 and len(extra)==9 and len(notes)==70
    out=[]
    for key,note in notes.items():
        numbered=not key.startswith('E')
        r=refs[int(key)-1] if numbered else {'text':None,'urls':[extra[int(key[1:])-1]]}
        paths=([ROOT/'evidence'/f'ref-{key}.json'] if numbered else [])
        paths+=sorted((ROOT/'evidence').glob(f'supp-{key}*.json'))
        receipts=[]
        for p in paths:
            x=read(p)
            for q in x.get('retrievals',[x]):
                receipts.append((str(p.relative_to(ROOT)),q))
        accepted=[]
        rejected=[]
        for path,q in receipts:
            brief={k:v for k,v in q.items() if k not in ('metadata','private_cache','text_path','page_title')}
            brief['receipt']=path
            if path=='evidence/supp-15-pmc.json':
                brief['rejection_reason']='Wrong guessed PMC identifier: unrelated article; explicitly excluded.'
                rejected.append(brief)
            elif q.get('ok'):
                accepted.append(brief)
        fulltext=note['review'] in ('scoped_primary_text','primary_text_via_web')
        identity=('Identifier/title and cited leading authors checked against primary metadata or title-page/official-page attribution; '
                  'this is bibliographic identity, not independent authentication of author identities or complete proof verification.')
        if key=='38': identity='Public dataset owner, title and URL checked; no hidden payload or author-attributed solution checked.'
        out.append({'source_id':key,'numbered_reference':numbered,
                    'citation_as_printed':r['text'],'cited_urls':list(dict.fromkeys(r['urls'])),
                    'primary_url':r['urls'][0] if r['urls'] else receipts[0][1]['requested_url'],
                    'primary_metadata':metadata(receipts),
                    'bibliographic_identity_check':identity,
                    **note,'primary_fulltext_accessible':fulltext,
                    'independent_result_replication':False,
                    'successful_retrievals':accepted,
                    'rejected_retrievals':rejected,
                    'attempt_receipts':list(dict.fromkeys(path for path,_ in receipts))})
    report={'schema_version':1,'audit_model':'GPT-6-Astra (Codex)',
            'audit_date':'2026-10-17','paper_version':'arXiv:2610.16733v1 (2026-10-09)',
            'base_commit':'5dd1fec875bca46e4a78c1936f4999d69168072e',
            'scope':'All 61 numbered references and nine explicit appendix sources; not their recursive bibliographies.',
            'counts':dict(collections.Counter(x['review'] for x in out)),
            'sources':out}
    (ROOT/'source-audit-ledger.json').write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n')
    rows=['# Complete source ledger','',
          'Authored review by GPT-6-Astra (Codex), 2026-10-17. This is a critical source audit, not a proof-replay certificate. '
          'All 70 explicit sources have an entry. The JSON ledger preserves exact URLs, bibliographic metadata, review scope and retrieval hashes. '
          '“Scoped text” means the relevant primary passages were read; it does not mean every line, calculation, reference or proof was verified.','',
          '| ID | Source and primary link | Review | Support and limits |','|---|---|---|---|']
    labels={'scoped_primary_text':'Scoped text','primary_text_via_web':'Text via web reader',
            'metadata_and_abstract':'Metadata/abstract only','metadata_only':'Metadata only',
            'public_landing_only':'Public landing only'}
    for x in out:
        title=(x['primary_metadata'][0]['title'] if x['primary_metadata'] else x['citation_as_printed']) or x['primary_url']
        if len(title)>155:title=title[:152]+'…'
        url=x['primary_url']
        note=x['assessment']+(' **Discrepancy/locator note:** '+' '.join(x['discrepancies']) if x['discrepancies'] else '')
        escape=lambda s:str(s).replace('|','\\|').replace('\n',' ')
        rows.append(f"| {x['source_id']} | [{escape(title)}]({url}) | {labels[x['review']]} | {escape(note)} |")
    (ROOT/'source-ledger.md').write_text('\n'.join(rows)+'\n')
    print(json.dumps({'sources':len(out),'review_counts':report['counts']},indent=2))

if __name__=='__main__':build()
