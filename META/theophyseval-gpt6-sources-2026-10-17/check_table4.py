#!/usr/bin/env python3
"""Recompute public Table 4 totals, not benchmark answers or official grading."""
import argparse
import hashlib
import json
import math
import pathlib
from bs4 import BeautifulSoup

ROOT=pathlib.Path(__file__).resolve().parent

MODEL_ORDER = ['Astra', 'Opus', 'Gemini', 'DeepSeek', 'GLM']

def extract_rows(html):
    raw=html.read_bytes()
    soup=BeautifulSoup(raw,'html.parser')
    table=soup.find(id='A3.T4')
    assert table is not None, 'Public v1 Table 4 not found'
    data=[]
    for row in table.select('tbody tr'):
        values=[c.get_text(' ',strip=True) for c in row.find_all(['td','th'],recursive=False)]
        if len(values)==11 and all(v in ('0','1') for v in values[1:]):
            data.append([int(v) for v in values[1:]])
    assert len(data)==50, f'Expected 50 problem rows; got {len(data)}'
    return {'html_sha256':hashlib.sha256(raw).hexdigest(),
            'column_order':[name+' '+track for name in MODEL_ORDER for track in ('realistic','isolated')],
            'rows':data}

def compute_rows(record):
    data=record['rows']
    assert len(data)==50 and all(len(r)==10 for r in data), 'Expected 50 rows and 10 grades per row'
    assert all(type(v) is int and v in (0,1) for r in data for v in r), 'Grades must be binary integers'
    assert record['column_order']==[name+' '+track for name in MODEL_ORDER for track in ('realistic','isolated')]
    models={}
    for i,name in enumerate(MODEL_ORDER):
        a=sum(r[2*i] for r in data);b=sum(r[2*i+1] for r in data)
        ab=sum(r[2*i]==1 and r[2*i+1]==0 for r in data)
        ba=sum(r[2*i]==0 and r[2*i+1]==1 for r in data)
        d=ab+ba
        pv=min(1.0,2*sum(math.comb(d,k) for k in range(min(ab,ba)+1))/2**d) if d else 1.0
        models[name]={'realistic':a,'isolated':b,'realistic_only':ab,'isolated_only':ba,
                      'exact_paired_discordance_pvalue':pv}
    expected={'Astra':(49,46),'Opus':(46,46),'Gemini':(34,31),'DeepSeek':(27,25),'GLM':(21,26)}
    assert all((v['realistic'],v['isolated'])==expected[k] for k,v in models.items())
    return {'n':50,'method':'Arithmetic check of public Table 4 only; no independent regrading',
            'source_url':'https://arxiv.org/html/2610.16733v1#A3.T4','html_sha256':record['html_sha256'],
            'pvalue_caveat':'Exploratory exact two-sided discordance/sign tests. Linked tasks violate a simple independent-pair interpretation; no equivalence conclusion or repeated-run inference.',
            'models':models}

def compute(html):
    return compute_rows(extract_rows(html))

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--html',type=pathlib.Path,help='Saved exact public arXiv v1 HTML; defaults to private-cache receipt')
    args=parser.parse_args()
    path=args.html or pathlib.Path(json.loads((ROOT/'evidence/paper-html.json').read_text())['private_cache'])
    rows=extract_rows(path)
    (ROOT/'public-table4-rows.json').write_text(json.dumps(rows,indent=2)+'\n')
    result=compute_rows(rows)
    (ROOT/'table4-arithmetic.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps(result,indent=2))
