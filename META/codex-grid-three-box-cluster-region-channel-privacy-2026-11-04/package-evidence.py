"""Create source-bound evidence only within this claimed META directory."""
from pathlib import Path
import gzip, hashlib, json, re
root=Path.cwd(); task='codex-grid-three-box-cluster-region-channel-privacy-2026-11-04'; meta=root/'META'/task
rel='PhysProof/Targets/GridThreeBoxClusterRegionChannelPrivacy.lean'; source=root/rel
sha=lambda b:hashlib.sha256(b).hexdigest()
names=['threeBoxClusterRegionNoise_replacement_iff','threeBoxClusterCoherentRegionReadout_channel']
initial=(meta/'source-initial.lean.txt').read_text(); final=source.read_text()
def header(text,start):
 depth=0
 for i in range(start,len(text)):
  if text[i] in '([{':depth+=1
  elif text[i] in ')]}':depth-=1
  if depth==0 and re.match(r':=\s+by\b',text[i:]):return text[start:i]
 raise ValueError('No balanced top-level proof delimiter')
def named_header(text,name):
 return header(text,re.search(r'^theorem '+re.escape(name)+r'\b',text,re.M).start())
def body(text,name):
 s=re.search(r'^theorem '+re.escape(name)+r'\b',text,re.M).start()
 e=re.search(r'\n(?=/--|--|#check|end )',text[s:])
 return text[s:s+e.start()].rstrip()
def controls(text):
 return [header(text,m.start()) for m in re.finditer(r'^example\b',text,re.M)]
cs0=controls(initial);csf=controls(final);assert len(cs0)==len(csf)==4
public=[]
for name in names:
 h0=named_header(initial,name);hf=named_header(final,name)
 allsame=all(body((meta/f'source-attempt-{i}.target.lean.txt').read_text(),name)==body(initial,name) for i in (1,2,3))
 assert h0==hf and allsame
 public.append({'name':name,'kind':'theorem','initial_header_sha256':sha(h0.encode()),'final_header_sha256':sha(hf.encode()),'header_byte_identical':h0==hf,'complete_declaration_all_attempts_byte_identical':allsame,
 'check_present':bool(re.search(r'^#check '+re.escape(name)+r'$',final,re.M)),
 'guard_present':bool(re.search(r'^assert_pure_kernel '+re.escape(name)+r'$',final,re.M)),
 'explicit_axiom_report_present':bool(re.search(r'^#print axioms '+re.escape(name)+r'$',final,re.M))})
assert all(re.sub(r'\s+','',a)==re.sub(r'\s+','',b) for a,b in zip(cs0,csf))
(meta/'statement-preservation.json').write_text(json.dumps({'initial_source_sha256':sha(initial.encode()),'final_source_sha256':sha(final.encode()),'public':public,
 'controls':[{'number':i+1,'header_byte_identical':a==b,'header_whitespace_normalized_equal':re.sub(r'\s+','',a)==re.sub(r'\s+','',b),'initial_header_sha256':sha(a.encode()),'final_header_sha256':sha(b.encode())} for i,(a,b) in enumerate(zip(cs0,csf))],
 'parser':'Balanced parentheses/brackets/braces; final top-level := by delimiter, not nested named arguments or a let-value :=.',
 'delta':'Explicit diagonal-index cases; private unused-simp cleanup; explicit FGH composition associativity; complex determinant normalization; final unused tactic removal and one control-header whitespace wrap. All public declarations including proofs remain exact.'},indent=2)+'\n')
rows=[];storage=[]
def preserve(p):
 data=p.read_bytes() if p.exists() else gzip.decompress(Path(str(p)+'.gz').read_bytes())
 compressed=gzip.compress(data,mtime=0);out=Path(str(p)+'.gz');out.write_bytes(compressed)
 assert gzip.decompress(out.read_bytes())==data
 storage.append({'raw_name':p.name,'gzip_name':out.name,'raw_sha256':sha(data),'raw_bytes':len(data),'gzip_sha256':sha(compressed),'gzip_bytes':len(compressed),'roundtrip_exact':True,
 'trailing_whitespace_lines_preserved':sum(bool(re.search(rb'[\t ]+$',l)) for l in data.splitlines())})
for i in (1,2,3):
 receipt=json.loads((meta/f'attempt-{i}.json').read_text());p=meta/receipt['raw_log']
 raw=p.read_bytes() if p.exists() else gzip.decompress(Path(str(p)+'.gz').read_bytes());t=raw.decode()
 assert sha(raw)==receipt['raw_log_sha256'] and len(raw)==receipt['raw_log_bytes']
 snap=meta/receipt['sources']['target']['snapshot'];assert sha(snap.read_bytes())==receipt['sources']['target']['sha256']
 for suffix in ['.exit','.log.exit']:assert int((meta/f'build-attempt-{i}{suffix}').read_text())==receipt['exit_code']
 diags=re.findall(r'^(error|warning): '+re.escape(rel)+r':.*$',t,re.M)
 axioms={}
 for n in names:
  a=re.findall(r"info: "+re.escape(rel)+r":\d+:\d+: 'PhysProof.GridAreaLaw\."+re.escape(n)+r"' depends on axioms: \[([^]]*)\]",t)
  assert len(a)==1,(i,n)
  axioms[n]=[x.strip() for x in a[0].split(',')]
  if i>1:assert set(axioms[n])=={'propext','Classical.choice','Quot.sound'}
  assert re.search(r'info: '+re.escape(rel)+r':\d+:\d+: PhysProof.GridAreaLaw\.'+re.escape(n)+r'\s',t)
 own=any('/bin/lean '+str(source)+' ' in l for l in t.splitlines());assert own
 timing=re.search(r'(?:Built|Building) PhysProof.Targets.GridThreeBoxClusterRegionChannelPrivacy \(([^)]+)\)',t)
 rows.append({'attempt':i,'exit_code':receipt['exit_code'],'source_sha256':sha(snap.read_bytes()),'raw_sha256':sha(raw),'raw_bytes':len(raw),
 'own_error_count':diags.count('error'),'own_warning_count':diags.count('warning'),'own_diagnostics':re.findall(r'^(?:error|warning): '+re.escape(rel)+r':.*$',t,re.M),
 'own_compiler_invocation':own,'own_time':timing.group(1) if timing else None,'jobs':18442,'axiom_reports':axioms,
 'grade':['FAILED: three helper/control root errors including default-budget timeout plus propagated readout guard; replacement guard alone passed.', 'PASS whole package including four controls; six own warning lines retained.', 'PASS whole package, zero owned diagnostics.'][i-1]})
 lines=t.splitlines();start=next(j for j,l in enumerate(lines) if re.search(r'(?:Built|Building) PhysProof.Targets.GridThreeBoxClusterRegionChannelPrivacy ',l) or ('PhysProof.Targets.GridThreeBoxClusterRegionChannelPrivacy (' in l))
 (meta/f'build-attempt-{i}.excerpt.txt').write_text('\n'.join(l.rstrip() for l in lines[start:])+'\n')
 for kind in ['build','wrapper']:preserve(meta/f'{kind}-attempt-{i}.log')
for a,b in [(1,2),(2,3),(1,3)]:preserve(meta/f'source-attempt-{a}-to-{b}.diff')
assert source.read_bytes()==(meta/'source-attempt-3.target.lean.txt').read_bytes()
assert [r['exit_code'] for r in rows]==[1,0,0]
assert rows[-1]['own_error_count']==rows[-1]['own_warning_count']==0
pins=json.loads((meta/'imports-and-reading.json').read_text());protected=json.loads((meta/'protected-inputs.json').read_text())
for r in pins['manuals']+pins['dependencies']+protected:assert sha((root/r['path']).read_bytes())==r['sha256'],r['path']
(meta/'validation.json').write_text(json.dumps({'source':rel,'source_sha256':sha(source.read_bytes()),'line_count':len(final.splitlines()),'definitions':0,'theorems':2,'controls':4,'exports':public,'attempts':rows,'exit_sequence':[r['exit_code'] for r in rows],
 'final':{'checks':2,'guards':2,'explicit_axiom_reports':2,'own_errors':0,'own_warnings':0,'jobs':18442,'own_time':rows[-1]['own_time']},
 'pins':{'manuals':len(pins['manuals']),'dependencies':len(pins['dependencies']),'protected_inputs':len(protected),'all_unchanged':True},
 'budget_overrides':False,'new_admissions_or_axioms':False,
 'limits':'Author targeted private-seeded incremental wrapper compilation. Inherited dependency warnings and cached diagnostics retained verbatim and are not owned-leaf diagnostics. No independent clean replay, external kernel replay, canonical integration or publication.'},indent=2)+'\n')
(meta/'storage.json').write_text(json.dumps({'lossless_artifacts':storage,'plain_logs_retained_until_review':True,'excerpts':'Human-readable own-leaf excerpts strip trailing whitespace; raw streams are preserved exactly by gzip roundtrip.'},indent=2)+'\n')
print(json.dumps({'attempts':[(r['attempt'],r['exit_code'],r['own_error_count'],r['own_warning_count'],r['own_time']) for r in rows],'gzip_roundtrips':len(storage),'public_exact':[p['complete_declaration_all_attempts_byte_identical'] for p in public]}))
