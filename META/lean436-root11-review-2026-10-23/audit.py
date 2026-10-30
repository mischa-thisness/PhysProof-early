#!/usr/bin/env python3
"""Source-only independent migration review; no Lean build or trust replay."""
import hashlib,json,re,subprocess,sys
from pathlib import Path
BASE='5f91241f9d0a57df30a5faef747b3d055d30cff5'
ROOT=Path('/home/mischa/.codex/worktrees/lean436-combined/PhysProof')
META=Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT/'scripts'))
from _lean_comments import strip_comments_and_strings
from _lean_decl_re import decl_re

def census(source):
 code=strip_comments_and_strings(source)
 matches=list(decl_re(multiline=True).finditer(code))
 declarations={}
 for i,m in enumerate(matches):
  end=matches[i+1].start() if i+1<len(matches) else len(code)
  segment=code[m.start():end]
  header=segment.split(':=',1)[0].split('\n  |',1)[0].split(' where',1)[0]
  declarations[m['name']]={'kind':m['kind'],'header':' '.join(header.split()),'segment':' '.join(segment.split())}
 return {'declarations':declarations,'imports':re.findall(r'^import [^\n]*',code,re.M),'guards':re.findall(r'^\s*(assert_[^\n]*)',code,re.M),'options':re.findall(r'^\s*(set_option[^\n]*)',code,re.M),'tokens':{t:len(re.findall(r'\b'+t+r'\b',code)) for t in ('sorry','admit','axiom','native_decide','unsafe')}}

snapshot=sys.argv[1] if len(sys.argv)>1 else 'snapshot02'
hashes=json.loads((META/(snapshot+'-hashes.json')).read_text())
rows=[]
for path,digest in hashes.items():
 current=(ROOT/path).read_bytes()
 assert hashlib.sha256(current).hexdigest()==digest,('Snapshot changed; independently re-review before refreshing',path)
 old=subprocess.check_output(['git','show',BASE+':'+path],cwd=ROOT,text=True)
 a,b=census(old),census(current.decode())
 assert a['imports']==b['imports']
 assert a['guards']==b['guards']
 assert a['tokens']==b['tokens']
 assert a['declarations'].keys()==b['declarations'].keys()
 changes=[]
 for name,decl in a['declarations'].items():
  other=b['declarations'][name]
  if decl['header']!=other['header']:
   assert path.endswith('/HaagKastler.lean')
   assert (name=='poincareActOnRegion' and other['header']=='noncomputable '+decl['header']) or (name.startswith(('LocalAlgebraNet','HKTheory')) and decl['header']=='@[nolint checkUnivs] '+other['header']),(path,name,decl['header'],other['header'])
  if decl['segment']!=other['segment']:changes.append({'name':name,'kind':decl['kind']})
 if path.endswith('/HaagKastler.lean'):
  assert b['options']==a['options']+['set_option linter.checkUnivs false in']*2
 else:assert a['options']==b['options']
 rows.append({'path':path,'sha256':digest,'declaration_headers':len(a['declarations']),'guards_preserved':len(a['guards']),'imports_preserved':True,'options_before':a['options'],'options_after':b['options'],'code_tokens_preserved':a['tokens'],'changed_declaration_segments':changes})
result={'baseline':BASE,'source_worktree':str(ROOT),'review_stage':'Reviewed snapshot; final source hashes/build receipt await parent freeze','files':rows,'header_comparison_exception':'HaagKastler: removed two obsolete nolint attributes; poincareActOnRegion gains noncomputable annotation, preserving the declaration name, type and body.','declared_axioms_and_admissions':'No additions/removals in these reviewed files. Existing declarations remain.','evidence_grade':'Source review only; no new builds or verified-kernel replay by reviewer.'}
(META/(snapshot+'-audit.json')).write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps({'declaration_headers':sum(x['declaration_headers'] for x in rows),'guards':sum(x['guards_preserved'] for x in rows),'files':rows},indent=2))
