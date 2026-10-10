#!/usr/bin/env python3
"""Verify published hydrogen source, catalogue, graph and Progress against this tree."""
import concurrent.futures, datetime, hashlib, json, subprocess, urllib.parse, urllib.request
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
BASE = 'https://physproof.thisness.us'
def get(path):
    req = urllib.request.Request(BASE + path, headers={'User-Agent':'physproof-freshness-check/1'})
    return urllib.request.urlopen(req, timeout=60).read()
paths = ['/api/state','/api/intelligence','/api/progress','/api/unified-validation','/api/atlas/manifest']
with concurrent.futures.ThreadPoolExecutor(max_workers=5) as pool:
    data = dict(zip(paths, map(json.loads, pool.map(get, paths))))
state, intel, progress, validation, atlas = (data[p] for p in paths)
head = subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip()
assert intel['publish']['git_hash_full'] == head
assert intel['publish']['tree_dirty'] is False
local = json.loads((ROOT/'dashboard/src/data/unified-validation.json').read_text())
assert validation == local
assert validation['verification']['local_build']
assert validation['counts']['refutations'] == 88
nodes = {n['id']:n for n in state['state']['sorry_db']['nodes']}
chain = ['coulomb_dirac_quantization','coulomb_finite_mass','hydrogen_recoil_enclosure','hydrogen_2026_test','hydrogen_recoil_test','unified_validation']
for a,b in zip(chain,chain[1:]):
    assert a in nodes[b]['blockedBy'], (a,b)
module_graph = json.loads((ROOT/'.module-import-graph.json').read_text())
assert intel['module_graph']['edges'] == module_graph['edges']
assert intel['module_graph']['modules'] == module_graph['modules']
assert atlas['hash'] == json.loads((ROOT/'.proof-atlas/manifest.json').read_text())['hash']
assert progress['source_revision'] == head
assert progress['scope_gains']['status'] == 'available'
gain = next(x for x in progress['scope_gains']['items'] if x['id']=='hydrogen-finite-mass-correction')
assert gain['status'] == 'verified'
for node, basename in [('hydrogen_dirac_enclosure', 'HydrogenDiracEnclosure'),
                       ('hydrogen_recoil_enclosure', 'HydrogenRecoilEnclosure')]:
    assert nodes[node]['file'] == f'PhysProof/Validation/ParticlePhysics/{basename}.lean'
files = sorted({nodes[n]['file'] for n in chain +
                ['hydrogen_dirac_enclosure', 'coulomb_dirac_polynomial_witness']})
source_hashes = {}
for file in files:
    raw = get('/api/file?path='+urllib.parse.quote(file,safe=''))
    assert raw == (ROOT/file).read_bytes(), file
    source_hashes[file] = hashlib.sha256(raw).hexdigest()
result = dict(checked_at=datetime.datetime.now(datetime.timezone.utc).isoformat(),commit=head,
    publish=intel['publish'],counts=validation['counts'],hub=validation['hub'],
    module_graph_stats=module_graph['stats'],atlas_hash=atlas['hash'],atlas_counts=atlas['counts'],
    new_curated_chain=chain,progress_gain_status=gain['status'],source_sha256=source_hashes,
    scope='Live bytes and graph/catalogue agreement; not an independent physics experiment or proof replay.')
import argparse
parser = argparse.ArgumentParser()
parser.add_argument('--output', required=True)
args = parser.parse_args()
output = Path(args.output)
assert not output.exists(), 'Readbacks are create-only; choose a new path.'
output.write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps({k:result[k] for k in ['commit','counts','atlas_hash','progress_gain_status']},indent=2))
