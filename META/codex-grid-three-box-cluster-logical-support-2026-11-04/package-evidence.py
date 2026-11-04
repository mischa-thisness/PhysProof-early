"""Retain exact first-pass evidence; writes only this claimed META directory."""
from pathlib import Path
import gzip,hashlib,json,re,subprocess
root=Path.cwd();meta=root/'META/codex-grid-three-box-cluster-logical-support-2026-11-04'
rel='PhysProof/Targets/GridThreeBoxClusterLogicalSupport.lean';source=root/rel;sha=lambda b:hashlib.sha256(b).hexdigest()
rawsource=source.read_bytes();initial=(meta/'source-initial.lean.txt').read_bytes();snap=(meta/'source-attempt-1.target.lean.txt').read_bytes();assert rawsource==initial==snap
text=rawsource.decode();names=['threeBoxClusterLogicalX_support_eligible','threeBoxClusterLogicalXGate_exists_iff']
def header(text,start):
 depth=0
 for i in range(start,len(text)):
  if text[i] in '([{':depth+=1
  elif text[i] in ')]}':depth-=1
  if depth==0 and text.startswith(':=',i):return text[start:i]
 raise AssertionError('No balanced proof delimiter')
public=[]
for n in names:
 start=re.search(r'^theorem '+re.escape(n)+r'\b',text,re.M).start();h=header(text,start)
 public.append({'name':n,'line':text[:start].count('\n')+1,'kind':'theorem','header_sha256':sha(h.encode()),'complete_declaration_initial_final_byte_identical':True,
 'check_present':bool(re.search('^#check '+n+'$',text,re.M)),'guard_present':bool(re.search('^assert_pure_kernel '+n+'$',text,re.M)),
 'explicit_axiom_report_present':bool(re.search('^#print axioms '+n+'$',text,re.M))})
controls=[header(text,m.start()) for m in re.finditer(r'^example\b',text,re.M)];assert len(controls)==4
(meta/'statement-preservation.json').write_text(json.dumps({'initial_sha256':sha(initial),'attempt1_sha256':sha(snap),'final_sha256':sha(rawsource),'complete_source_byte_identical':True,'public':public,'control_header_sha256':[sha(h.encode()) for h in controls],'all_control_blocks_byte_identical':True,'source_delta':'None. First complete candidate passed on its first attempt.','header_parser':'Balanced bracket/parenthesis/brace depth before top-level :=; nested named arguments are not delimiters.'},indent=2)+'\n')
r=json.loads((meta/'attempt-1.json').read_text());p=meta/r['raw_log'];raw=p.read_bytes() if p.exists() else gzip.decompress(Path(str(p)+'.gz').read_bytes());t=raw.decode()
assert sha(raw)==r['raw_log_sha256'] and len(raw)==r['raw_log_bytes']==2429515
assert r['exit_code']==int((meta/'build-attempt-1.exit').read_text())==int((meta/'build-attempt-1.log.exit').read_text())==0
assert r['sources']['target']['sha256']==sha(rawsource)
assert '/bin/lean '+str(source)+' ' in t
assert 'Built PhysProof.Targets.GridThreeBoxClusterLogicalSupport (5.0s)' in t
assert 'Build completed successfully (18430 jobs).' in t
own=re.findall(r'^(?:error|warning): '+re.escape(rel)+r':.*$',t,re.M);assert not own
axioms={}
for n in names:
 a=re.findall(r"info: "+re.escape(rel)+r":\d+:\d+: 'PhysProof.GridAreaLaw\."+n+r"' depends on axioms: \[([^]]*)\]",t);assert len(a)==1
 axioms[n]=[v.strip() for v in a[0].split(',')];assert set(axioms[n])=={'propext','Classical.choice','Quot.sound'}
 assert re.search(r'info: '+re.escape(rel)+r':\d+:\d+: PhysProof.GridAreaLaw\.'+n+r'\s',t)
lines=t.splitlines();start=next(i for i,l in enumerate(lines) if 'Built PhysProof.Targets.GridThreeBoxClusterLogicalSupport (' in l)
(meta/'build-attempt-1.excerpt.txt').write_text('\n'.join(l.rstrip() for l in lines[start:])+'\n')
storage=[]
for name in ['build-attempt-1.log','wrapper-attempt-1.log']:
 p=meta/name;data=p.read_bytes() if p.exists() else gzip.decompress(Path(str(p)+'.gz').read_bytes());z=gzip.compress(data,mtime=0);out=Path(str(p)+'.gz');out.write_bytes(z);assert gzip.decompress(out.read_bytes())==data
 storage.append({'raw_name':name,'gzip_name':out.name,'raw_sha256':sha(data),'raw_bytes':len(data),'gzip_sha256':sha(z),'gzip_bytes':len(z),'roundtrip_exact':True,'trailing_whitespace_lines_preserved':sum(bool(re.search(rb'[\t ]+$',l)) for l in data.splitlines())})
pins=json.loads((meta/'imports-and-reading.json').read_text());protected=json.loads((meta/'protected-inputs.json').read_text())
for row in pins['manuals']+pins['dependencies']+protected:assert sha((root/row['path']).read_bytes())==row['sha256'],row['path']
for row in protected:assert sha(subprocess.check_output(['git','show',r['base']+':'+row['path']]))==row['sha256']
(meta/'validation.json').write_text(json.dumps({'source':rel,'source_sha256':sha(rawsource),'line_count':len(text.splitlines()),'public_definitions':0,'public_theorems':2,'controls':4,'exports':public,'attempts':[{'attempt':1,'exit_code':0,'source_sha256':sha(snap),'raw_sha256':sha(raw),'raw_bytes':len(raw),'actual_own_compiler_invocation':True,'jobs':18430,'own_time':'5.0s','owned_diagnostics':own,'axiom_reports':axioms,'grade':'Whole-package clean PASS; first attempt, no failed attempt or source delta.'}],'exit_sequence':[0],'final':{'checks':2,'guards':2,'explicit_axiom_reports':2,'owned_errors':0,'owned_warnings':0},'pins':{'manuals':len(pins['manuals']),'dependencies':len(pins['dependencies']),'protected_fresh_base_inputs':len(protected),'all_unchanged':True},'new_admissions_or_axioms':False,'budget_overrides':False,'grade':'Author targeted private-seeded incremental build plus independent source/log review; not independent clean replay, external kernel replay, integration or publication.'},indent=2)+'\n')
(meta/'storage.json').write_text(json.dumps({'lossless_artifacts':storage,'plain_logs_retained_until_review':True,'excerpts':'Own-target human-readable excerpt strips trailing whitespace; full raw bytes are retained losslessly.'},indent=2)+'\n')
print(json.dumps({'source':sha(rawsource),'raw':sha(raw),'exit':0,'jobs':18430,'owned_seconds':5.0,'two_complete_standard_trios':True,'gzip_roundtrips':len(storage)}))
