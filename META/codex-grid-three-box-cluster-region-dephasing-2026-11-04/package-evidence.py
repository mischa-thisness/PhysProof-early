"""Preserve exact attempt bytes and grades; no build or writes outside owned META."""
from pathlib import Path
import gzip, hashlib, json, re, subprocess
root=Path.cwd();task='codex-grid-three-box-cluster-region-dephasing-2026-11-04';meta=root/'META'/task
source=root/'PhysProof/Targets/GridThreeBoxClusterRegionDephasing.lean';rel=str(source.relative_to(root))
sha=lambda b:hashlib.sha256(b).hexdigest()
names=['threeBoxClusterRegionNoise','threeBoxClusterRegionNoise_measure_prepare',
       'threeBoxClusterRegionNoise_dephasing_iff','threeBoxClusterRegionNoise_reference_separable']
initial=(meta/'source-initial.lean.txt').read_text();final=source.read_text()
def declaration_header(text,start):
 depth=0
 for pos in range(start,len(text)):
  if text[pos] in '([{':depth+=1
  elif text[pos] in ')]}':depth-=1
  if depth==0 and text.startswith(':=',pos):return text[start:pos]
 raise AssertionError('No top-level proof delimiter')
def header(text,name):
 start=re.search(r'^(?:def|theorem) '+re.escape(name)+r'\b',text,re.M).start()
 return declaration_header(text,start)
headers=[{'name':n,'initial_sha256':sha(header(initial,n).encode()),'final_sha256':sha(header(final,n).encode()),
          'byte_identical':header(initial,n)==header(final,n),
          'whitespace_normalized_equal':re.sub(r'\s+','',header(initial,n))==re.sub(r'\s+','',header(final,n))} for n in names]
assert all(x['whitespace_normalized_equal'] for x in headers)
def controls(text):
 return [declaration_header(text,m.start()).rstrip()
         for m in re.finditer(r'^example\b',text,re.M)]
c1=controls(initial);c3=controls(final);assert len(c1)==len(c3)==4
assert all(x==y for x,y in zip(c1[:3],c3[:3]))
assert 'pointerPrior' not in c1[3] and 'pointerPrior' in c3[3]
assert c1[3].split(':\n',1)[1] in c3[3]
(meta/'statement-preservation.json').write_text(json.dumps({
 'initial_sha256':sha(initial.encode()),'final_sha256':sha(final.encode()),'public_headers':headers,
 'public_header_summary':'All four mathematical headers unchanged; measure-prepare header has whitespace wrapping only.',
 'controls':[{'number':i+1,'header_byte_identical':a==b,'initial_header_sha256':sha(a.encode()),'final_header_sha256':sha(b.encode())} for i,(a,b) in enumerate(zip(c1,c3))],
 'control_four_change':'Parent-requested strengthening: actual pointerPrior(basis0.prod tau) 1 = 0 conjoined with the entire unchanged original product-output equation. No weakening.',
 'proof_delta':'Explicit scalar/coercion normalization; earned spectral matrix coercion; Kronecker notation scope; explicit Fin2/reference delta sums; exact relabel witness coercion; endpoint control proof; final unused simp removal.',
 'counts':{'definitions':1,'theorems':3,'controls':4}},indent=2)+'\n')
rows=[];storage=[]
def preserve(path):
 data=path.read_bytes() if path.exists() else gzip.decompress(Path(str(path)+'.gz').read_bytes())
 compressed=gzip.compress(data,mtime=0);out=Path(str(path)+'.gz');out.write_bytes(compressed)
 assert gzip.decompress(compressed)==data
 storage.append({'original':path.name,'compressed':out.name,'raw_sha256':sha(data),'raw_bytes':len(data),
  'gzip_sha256':sha(compressed),'gzip_bytes':len(compressed),'roundtrip_exact':True,
  'trailing_whitespace_lines_preserved':sum(bool(re.search(rb'[\t ]+$',l)) for l in data.splitlines())})
for i in (1,2,3):
 receipt=json.loads((meta/f'attempt-{i}.json').read_text());rawpath=meta/receipt['raw_log']
 raw=rawpath.read_bytes() if rawpath.exists() else gzip.decompress(Path(str(rawpath)+'.gz').read_bytes())
 assert sha(raw)==receipt['raw_log_sha256'] and len(raw)==receipt['raw_log_bytes']
 snap=meta/receipt['sources']['target']['snapshot'];assert sha(snap.read_bytes())==receipt['sources']['target']['sha256']
 for suffix in ['.exit','.log.exit']:assert int((meta/f'build-attempt-{i}{suffix}').read_text())==receipt['exit_code']
 text=raw.decode();diags=re.findall(r'^(error|warning): '+re.escape(rel)+r':.*$',text,re.M)
 dlines=re.findall(r'^(?:error|warning): '+re.escape(rel)+r':.*$',text,re.M)
 axioms={};checks={}
 for n in names:
  results=re.findall(r"info: "+re.escape(rel)+r":\d+:\d+: 'PhysProof.GridAreaLaw\."+re.escape(n)+r"' depends on axioms: \[([^]]*)\]",text)
  assert len(results)==1,(i,n)
  axioms[n]=[x.strip() for x in results[0].split(',')]
  if i>1:assert set(axioms[n])=={'propext','Classical.choice','Quot.sound'}
  checks[n]=bool(re.search(r'info: '+re.escape(rel)+r':\d+:\d+: PhysProof.GridAreaLaw\.'+re.escape(n)+r'(?:\s|\.)',text))
  assert checks[n] and f'assert_pure_kernel {n}\n' in snap.read_text()
 own=any(str(source) in l and '/bin/lean ' in l for l in text.splitlines());assert own
 timing=re.search(r'(?:Built|Building) PhysProof.Targets.GridThreeBoxClusterRegionDephasing \(([^)]+)\)',text)
 if not timing:timing=re.search(r'PhysProof.Targets.GridThreeBoxClusterRegionDephasing \(([^)]+)\)',text)
 rows.append({'attempt':i,'status':('FAILED' if i==1 else 'PASS with one own warning' if i==2 else 'PASS zero own diagnostics'),
  'exit_code':receipt['exit_code'],'source_sha256':sha(snap.read_bytes()),'raw_sha256':sha(raw),'raw_bytes':len(raw),
  'own_compiler_invocation':own,'own_leaf_time':timing.group(1) if timing else None,'jobs':18438,
  'own_error_count':diags.count('error'),'own_warning_count':diags.count('warning'),'own_diagnostics':dlines,
  'checks':checks,'axiom_reports':axioms,
  'boundary':('Whole package failed: helper/control elaboration errors, propagated sorryAx in all three theorem guards. Definition guard passed only.' if i==1 else 'Whole package passed including four controls and four named pure guards; attempt2 warning retained.')})
 for kind in ['build','wrapper']:preserve(meta/f'{kind}-attempt-{i}.log')
 lines=text.splitlines();start=next(j for j,l in enumerate(lines) if re.search(r'(?:Built|Building) PhysProof.Targets.GridThreeBoxClusterRegionDephasing ',l))
 (meta/f'build-attempt-{i}.excerpt.txt').write_text('\n'.join(l.rstrip() for l in lines[start:])+'\n')
for a,b in [(1,2),(2,3),(1,3)]:preserve(meta/f'source-attempt-{a}-to-{b}.diff')
assert source.read_bytes()==(meta/'source-attempt-3.target.lean.txt').read_bytes()
assert rows[-1]['own_error_count']==rows[-1]['own_warning_count']==0
(meta/'validation.json').write_text(json.dumps({'source':rel,'final_source_sha256':sha(source.read_bytes()),'final_line_count':len(final.splitlines()),
 'attempts':rows,'exit_sequence':[x['exit_code'] for x in rows],
 'command':['bash','scripts/lake-build.sh','PhysProof.Targets.GridThreeBoxClusterRegionDephasing'],
 'limits':'Author targeted private-seed incremental compilation; cached dependency output retained verbatim. No independent clean replay, external kernel replay, canonical integration or publication claim.',
 'new_admissions_or_axioms':False,'budget_overrides':False},indent=2)+'\n')
(meta/'storage.json').write_text(json.dumps({'lossless_artifacts':storage,'readable_excerpt_grade':'Own-target excerpt with trailing whitespace removed; raw byte streams retained losslessly as gzip.'},indent=2)+'\n')
print(json.dumps({'attempts':[(x['attempt'],x['status'],x['own_error_count'],x['own_warning_count'],x['own_leaf_time']) for x in rows], 'gzip_roundtrips':len(storage),'header_bytes':[x['byte_identical'] for x in headers]}))
