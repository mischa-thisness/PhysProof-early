#!/usr/bin/env python3
"""Exercise the unchanged freshness checker against isolated source/receipt fixtures."""
import copy,hashlib,importlib.util,json,re,sys,tempfile
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2];M=Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT/'scripts'))
spec=importlib.util.spec_from_file_location('coverage',ROOT/'scripts/check-glossary-coverage.py');mod=importlib.util.module_from_spec(spec);spec.loader.exec_module(mod)
e=next(x for x in json.loads((ROOT/'dashboard/src/data/glossary-entries.json').read_text()) if x['id']=='living-proof')
rows=[]
with tempfile.TemporaryDirectory(prefix='source-fixture-',dir=M) as tmp:
 r=Path(tmp)
 for p in ['docs/LIVING-PROOF.md','docs/STRATEGY.md',e['review']['receipt']['path']]:
  target=r/p;target.parent.mkdir(parents=True,exist_ok=True);target.write_bytes((ROOT/p).read_bytes())
 def check(name,entry,expected):
  result=mod.review_freshness(entry,r);assert expected(result),(name,result);rows.append({'name':name,'result':result,'passed':True})
 clean=lambda x:x['bound'] and not x['errors'] and not x['stale']
 check('current exact stable note is reviewed',e,clean)
 p=r/'docs/LIVING-PROOF.md';original=p.read_bytes();p.write_bytes(original+b' ')
 check('one-byte note change makes review stale',e,lambda x:'source changed: docs/LIVING-PROOF.md' in x['stale'])
 p.write_bytes(original);check('restored exact note is current',e,clean)
 strategy=r/'docs/STRATEGY.md';before=strategy.read_text();after=before.replace('<!-- AUTO-STATE:session -->951<!-- /AUTO-STATE:session -->','<!-- AUTO-STATE:session -->952<!-- /AUTO-STATE:session -->');assert after!=before
 pattern=r'<!-- AUTO-STATE:([^>]+) -->.*?<!-- /AUTO-STATE:\1 -->';strip=lambda s:re.sub(pattern,lambda m:'<AUTO:'+m.group(1)+'>',s,flags=re.S)
 assert strip(before)==strip(after);strategy.write_text(after)
 check('strategy AUTO-only status change leaves stable source current',e,clean)
 changed=copy.deepcopy(e);changed['match_terms'].append('unreviewed matching phrase')
 check('changed matching phrase is still rejected',changed,lambda x:'entry wording or matching forms changed after review' in x['stale'])
 changed=copy.deepcopy(e);changed['html']=changed['html'].replace('research strategy','proved theorem')
 check('changed scientific wording is still rejected',changed,lambda x:'entry wording or matching forms changed after review' in x['stale'])
 receipt=r/e['review']['receipt']['path'];receipt.write_bytes(receipt.read_bytes()+b' ')
 check('changed immutable receipt is rejected',e,lambda x:'authored review receipt changed' in x['errors'])
report={'checker_path':'scripts/check-glossary-coverage.py','checker_sha256':hashlib.sha256((ROOT/'scripts/check-glossary-coverage.py').read_bytes()).hexdigest(),'fixture_scope':'Temporary isolated files only; no production checker/source changed. STRATEGY independence is only for this entry, not all glossary reviews.','controls':rows,'passed':len(rows)}
(M/'stable-source-controls.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
