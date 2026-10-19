"""Freeze real six-retirement preview readback and post-producer source invariants."""
from pathlib import Path
import json,hashlib,datetime,urllib.request,shutil,subprocess
m=Path(__file__).resolve().parent;r=m/'scratch/six-retirement-source';h=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
b=json.loads((m/'six-snapshot-before.json').read_text());changes=[rel for rel,v in b['inputs_before'].items() if h(r/rel)!=v['sha256'] or (r/rel).stat().st_mtime_ns!=v['mtime_ns']];assert not changes
browser=json.loads((m/'six-browser01/six-browser-check.json').read_text());assert browser['pass']
payload=json.loads((m/'scratch/six-payload.json').read_text());assert len(payload['intelligence']['axioms'])==125
atlas=json.loads((r/'.proof-atlas/manifest.json').read_text())
for src,dst in [('.proof-atlas/report.json','six-atlas-report.json'),('.proof-atlas/manifest.json','six-atlas-manifest.json'),('.axiom-stratification.json','six-axiom-stratification.json')]:shutil.copy2(r/src,m/dst)
files=[m/'scratch/six-payload.json',r/'dashboard/dist/index.js',r/'.proof-atlas/manifest.json',*list((r/'.proof-atlas').glob('atlas-*.bin.gz')),r/'.axiom-closure-census.json',r/'.axiom-closure-pure.json']
res=dict(source_commit=b['source_commit'],tooling_overlay_commit='6278aa73a8b84e6e5c12eaca789de5affea14530',recorded_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),source_inputs=868,source_hash_or_mtime_changes_after_producers=changes,axiom_count=125,atlas_hash=atlas['hash'],atlas_nodes=browser['atlas']['N'],artifacts={str(x.relative_to(m)):{'sha256':h(x),'bytes':x.stat().st_size} for x in files},browser_pass=True,browser_assertions=len(browser['assertions']),local_url='http://127.0.0.1:8798/',live_http_status=urllib.request.urlopen('http://127.0.0.1:8798/').status,local_only=True,published=False,independent_kernel_replay=False,retired_theorems=browser['targets'],selected_surface_receipt=browser['surface_receipt'])
(m/'six-dashboard-validation.json').write_text(json.dumps(res,indent=2)+'\n')
print(json.dumps({k:v for k,v in res.items() if k not in ['artifacts','retired_theorems','selected_surface_receipt']},indent=2))
