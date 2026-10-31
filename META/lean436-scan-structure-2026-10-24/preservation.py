#!/usr/bin/env python3
"""Compare comments-stripped declaration headers, trust tokens and exact bounded source edit."""
from pathlib import Path
import hashlib,json,re,subprocess
ROOT=Path(__file__).resolve().parents[2];META=Path(__file__).resolve().parent
TARGET='PhysProof/Foundations/ItFromBit/GapCorrectnessStructure.lean'
BASE='eabea5e3fc8216bd6639b0f24c7e11c2f51c6212'
a=subprocess.check_output(['git','show',BASE+':'+TARGET],cwd=ROOT).decode();b=(ROOT/TARGET).read_text()
old='    simp only [BFState.write, BFState.current, mkBitmapScanState]\n    split_ifs <;> simp_all [beq_iff_eq]'
new='    simp only [BFState.write, BFState.current, mkBitmapScanState, beq_iff_eq]\n    split_ifs <;> simp_all'
assert a.count(old)==1 and a.replace(old,new)==b
# Preserve offsets and line breaks while removing nested comments and strings.
def mask(s):
 o=list(s);i=0;dep=0;string=False
 while i<len(s):
  if dep:
   if s.startswith('/-',i):o[i:i+2]='  ';dep+=1;i+=2;continue
   if s.startswith('-/',i):o[i:i+2]='  ';dep-=1;i+=2;continue
   if s[i]!='\n':o[i]=' '
   i+=1;continue
  if string:
   if s[i]=='\\':
    o[i]=' ';i+=1
    if i<len(s):o[i]=' ';i+=1
    continue
   if s[i]=='"':string=False
   if s[i]!='\n':o[i]=' '
   i+=1;continue
  if s.startswith('/-',i):o[i:i+2]='  ';dep=1;i+=2;continue
  if s.startswith('--',i):
   j=s.find('\n',i);j=len(s) if j<0 else j;o[i:j]=' '*(j-i);i=j;continue
  if s[i]=='"':string=True;o[i]=' '
  i+=1
 return ''.join(o)
pat=re.compile(r'^(?:@\[[^\n]*?\]\s*)?(?:(?:private|protected|noncomputable|unsafe|partial)\s+)*(theorem|lemma|def|abbrev|instance|example|axiom|opaque|inductive|structure|class)\b[^\n]*',re.M)
def decls(s):
 ms=list(pat.finditer(s));out=[]
 for i,m in enumerate(ms):
  end=ms[i+1].start() if i+1<len(ms) else len(s);block=s[m.start():end].strip();cut=re.search(r':=|\bwhere\b',block);head=block[:cut.start()].strip() if cut else block
  out.append({'kind':m.group(1),'header':head,'body':block})
 return out
ma,mb=map(mask,[a,b]);da,db=map(decls,[ma,mb]);guards=lambda s:re.findall(r'^assert_\w+\b[^\n]*',s,re.M);controls=lambda s:re.findall(r'^(?:import|set_option|namespace|end|section|variable|attribute)\b[^\n]*',s,re.M)
data_kinds=['def','abbrev','instance','inductive','structure','class'];native=[i for i,d in enumerate(da) if re.search(r'\bnative_decide\b',d['body'])]
out={'base_commit':BASE,'path':TARGET,'base_sha256':hashlib.sha256(a.encode()).hexdigest(),'source_sha256':hashlib.sha256(b.encode()).hexdigest(),'exact_two_line_replacement_only':True,'declaration_count':len(da),'all_headers_equal':[x['header'] for x in da]==[x['header'] for x in db],'data_declaration_count':sum(d['kind'] in data_kinds for d in da),'all_data_bodies_equal':all(x==y for x,y in zip(da,db) if x['kind'] in data_kinds),'guards':guards(mb),'guards_equal':guards(ma)==guards(mb),'scope_options_imports_equal':controls(ma)==controls(mb),'native_declaration_count':len(native),'native_bodies_equal':all(da[i]==db[i] for i in native),'tokens':{t:[len(re.findall(r'\b'+t+r'\b',s)) for s in [ma,mb]] for t in ['sorry','admit','axiom','opaque','unsafe','partial','native_decide']}}
(META/'preservation.json').write_text(json.dumps(out,indent=2)+'\n');print(json.dumps(out,indent=2))
