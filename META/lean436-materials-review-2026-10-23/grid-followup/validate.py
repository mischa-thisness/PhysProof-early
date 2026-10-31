#!/usr/bin/env python3
"""Validate the reviewed GridEdgeCircuit paper follow-up without certifying publication."""
from pathlib import Path
from html.parser import HTMLParser
from unittest.mock import patch
import hashlib,json,subprocess,re,sys
ROOT=Path(__file__).resolve().parents[3]
META=Path(__file__).resolve().parent
PAPER=ROOT/'Papers/materials-technology'
PRIOR='c4f363fd4e596ac9f328811181ceb0377f5b7b0a'
SOURCE='b39ee34c44d445a109ff535c854bdd04e3283d76'
GRID='PhysProof/Physics/Quantum/GridEdgeCircuit.lean'
def blob(rev,path):return subprocess.check_output(['git','show',rev+':'+path],cwd=ROOT)
def digest(data):return hashlib.sha256(data).hexdigest()
old=json.loads(blob(PRIOR,'Papers/materials-technology/claim-audit.json'))
for name in ('content.json','template.html'):
 assert (PAPER/name).read_bytes()==blob(PRIOR,'Papers/materials-technology/'+name)
source=(PAPER/'build.py').read_text();compile(source,str(PAPER/'build.py'),'exec')
paths=sorted({a['file'] for c in old['cases'] for a in [c['anchor']]+c['support']})
source_paths=sorted(set(paths)|set(old['chsh_source_hashes']))
source_hashes={};changes=[]
for path in source_paths:
 current=(ROOT/path).read_bytes();assert current==blob(SOURCE,path)
 source_hashes[path]=digest(current)
 if current!=blob(PRIOR,path):changes.append(path)
assert changes==[GRID],changes
# The sole source edit is confined to the anonymous example, after every named declaration.
prior_grid=blob(PRIOR,GRID).decode();current_grid=(ROOT/GRID).read_text()
expected=prior_grid.replace('EdgeGate.Crosses, bellGridEdge] using h','EdgeGate.Crosses, EdgeSites, bellGridEdge, bellEdge] using h')
assert current_grid==expected
for key in ('source_sha256_before','source_sha256_after'):
 receipt=json.loads((ROOT/'META/lean436-combined-2026-10-23/build42-twelve-followers-command.json').read_text())
 assert receipt[key][GRID]==source_hashes[GRID]
assert receipt['exit_code']==0 and receipt['inputs_unchanged']
outputs=('index.html','paper.md','claim-audit.json')
before={n:digest((PAPER/n).read_bytes()) for n in outputs}
subprocess.run([sys.executable,str(PAPER/'build.py')],cwd=ROOT,check=True)
after={n:digest((PAPER/n).read_bytes()) for n in outputs};assert before==after
new=json.loads((PAPER/'claim-audit.json').read_text())
for key in ('title','reviewed','source_revision','source_reviews','scope','chsh','chsh_source_hashes'):
 assert old[key]==new[key],key
assert new['source_review_updates'][:-1]==old['source_review_updates']
assert new['source_review_updates'][-1]['file']==GRID and new['source_review_updates'][-1]['revision']==SOURCE
for a,b in zip(old['cases'],new['cases'],strict=True):
 assert {k:v for k,v in a.items() if k not in ('anchor','support')}=={k:v for k,v in b.items() if k not in ('anchor','support')}
 for x,y in zip([a['anchor']]+a['support'],[b['anchor']]+b['support'],strict=True):
  assert x==y or (x['file']==y['file']==GRID and x['declaration']==y['declaration'] and y['source_revision']==SOURCE)
# Every whole-file anchor freshness check still rejects even comment-only drift.
original_read=Path.read_text
rejected=[]
for path in paths:
 def drift(p,*args,**kwargs):
  s=original_read(p,*args,**kwargs)
  return s+'\n-- in-memory freshness mutation\n' if p==ROOT/path else s
 try:
  with patch.object(Path,'read_text',drift):exec(compile(source,str(PAPER/'build.py'),'exec'),{'__file__':str(PAPER/'build.py')})
 except ValueError as e:
  assert str(e)=='Reviewed source changed: '+path
  rejected.append(path)
 else:raise AssertionError('Unreviewed source accepted: '+path)
assert after=={n:digest((PAPER/n).read_bytes()) for n in outputs}
class Page(HTMLParser):
 def __init__(self):super().__init__();self.scripts=[];self.script=None;self.cards=0
 def handle_starttag(self,t,attrs):
  a=dict(attrs)
  if t=='article' and a.get('class')=='mp-card':self.cards+=1
  if t=='script':self.script=[]
 def handle_data(self,s):
  if self.script is not None:self.script.append(s)
 def handle_endtag(self,t):
  if t=='script' and self.script is not None:self.scripts.append(''.join(self.script));self.script=None
p=Page();p.feed((PAPER/'index.html').read_text());p.close()
p0=Page();p0.feed(blob(PRIOR,'Papers/materials-technology/index.html').decode())
assert p.cards==6 and p.scripts==p0.scripts
for s in p.scripts:subprocess.run(['node','--check'],input=s,text=True,capture_output=True,check=True)
result={'source_commit':SOURCE,'source_signature':subprocess.check_output(['git','log','-1','--format=%G?',SOURCE],cwd=ROOT,text=True).strip(),'prior_paper_commit':PRIOR,'audited_source_hashes':source_hashes,'changed_source_files':changes,'source_change':'Only an anonymous example adds EdgeSites/bellEdge simp unfolding. All named declarations and their proofs, gate data, guards, options and application assumptions remain byte-unchanged.','prior_review_entries_preserved':True,'prior_application_claims_and_measurements_preserved':True,'generator_deterministic':True,'generated_sha256':after,'freshness_mutations_rejected':rejected,'unchanged_inline_scripts_node_syntax_pass':len(p.scripts),'card_count':p.cards,'chsh_count':len(new['chsh']),'build42_source_hash_link':True,'evidence_grade':'Source/generator/syntax validation linked to author cached build42. No new Lean build, independent kernel replay, dashboard browser smoke or publication.'}
(META/'validation.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2))
