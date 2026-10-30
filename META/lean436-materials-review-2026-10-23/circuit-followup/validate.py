#!/usr/bin/env python3
"""Validate the reviewed GridCircuitBoundary paper follow-up without certifying publication."""
from pathlib import Path
from html.parser import HTMLParser
from unittest.mock import patch
import hashlib,json,subprocess,re,sys
ROOT=Path(__file__).resolve().parents[3]
META=Path(__file__).resolve().parent
PAPER=ROOT/'Papers/materials-technology'
PRIOR='2958e7257c7488b570631722cd1ab5f368db9bc3'
SOURCE='f040cd0d240adde98bf16cb9a00ff8dced2fda2e'
GRID='PhysProof/Targets/GridCircuitBoundary.lean'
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
# Compare every anchor/support against its own preceding reviewed revision.
prior_reviews={a['file']:a['source_revision'] for c in old['cases'] for a in [c['anchor']]+c['support']}
review_deltas=[path for path in paths if blob(prior_reviews[path],path)!=(ROOT/path).read_bytes()]
assert review_deltas==[GRID],review_deltas
prior_grid=blob(prior_reviews[GRID],GRID).decode();current_grid=(ROOT/GRID).read_text()
added='    apply congrArg List.length\n    apply List.filter_congr\n    intro g hg\n    by_cases h₁ : g.edge.val.1 ∈ A <;> by_cases h₂ : g.edge.val.2 ∈ A <;>\n      simp [h₁, h₂]\n'
assert current_grid.count(added)==1 and current_grid.replace(added,'')==prior_grid
for key in ('source_hashes_before','source_hashes_after'):
 receipt=json.loads((ROOT/'META/lean436-quantum-three-2026-10-23/build02-command.json').read_text())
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
assert new['source_review_updates'][-1]['previous_revision']==prior_reviews[GRID]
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
result={'source_commit':SOURCE,'source_signature':subprocess.check_output(['git','log','-1','--format=%G?',SOURCE],cwd=ROOT,text=True).strip(),'prior_paper_commit':PRIOR,'audited_source_hashes':source_hashes,'changed_source_files':changes,'source_change':'Only crossingCount_le_edge_uses gains an explicit equality of Boolean/propositional crossing filters by endpoint-membership cases. Every type header, computational body, other proof, guard, option and application assumption remains byte-unchanged.','prior_review_entries_preserved':True,'prior_application_claims_and_measurements_preserved':True,'generator_deterministic':True,'generated_sha256':after,'freshness_mutations_rejected':rejected,'unchanged_inline_scripts_node_syntax_pass':len(p.scripts),'card_count':p.cards,'chsh_count':len(new['chsh']),'build02_quantum_three_source_hash_link':True,'preceding_review_revisions':prior_reviews,'changed_against_each_prior_review':review_deltas,'full_project_build':'Known pending broader migration validation; this review certifies only the scoped source comparison and generator checks','evidence_grade':'Source/generator/syntax validation linked to author cached quantum-three build02 (18,300 jobs). No new Lean build, independent kernel replay, dashboard browser smoke or publication.'}
(META/'validation.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2))
