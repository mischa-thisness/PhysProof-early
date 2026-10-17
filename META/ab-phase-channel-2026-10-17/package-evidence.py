"""Bind retained wrapper evidence to the current source; never performs a build."""
from pathlib import Path
import hashlib, json, re, sys, tarfile, gzip
root=Path(__file__).resolve().parents[2]
meta=Path(__file__).resolve().parent
full_name,target_name=sys.argv[1:3]
files=['PhysProof/Physics/Quantum/AharonovBohmPhaseChannel.lean','PhysProof/Validation/QuantumInfo/AharonovBohmPhaseChannelBridge.lean']
def sha(b):return hashlib.sha256(b).hexdigest()
def write(name,d):(meta/name).write_text(json.dumps(d,indent=2)+'\n')
sources={p:sha((root/p).read_bytes()) for p in files}
full=json.loads((meta/(full_name+'.json')).read_text())
target=json.loads((meta/(target_name+'.json')).read_text())
for rec in [full,target]:
 assert rec['exit']==0 and rec['source_frozen'] is True
 assert rec['source_sha256']==rec['source_after_sha256']==sources
 for p in files:assert gzip.decompress((meta/(rec['attempt']+'-'+Path(p).name+'.gz')).read_bytes())==(root/p).read_bytes()
assert full['command']==['bash','scripts/lake-build.sh','PhysProof']+[p[:-5].replace('/','.') for p in files]
raw=(meta/(full_name+'.log')).read_bytes()
assert b'-- All linting checks passed!' in raw and b'PhysProof.lean:' in raw
assert b'error: build failed' not in raw
jobs=int(re.findall(rb'Build completed successfully \((\d+) jobs\)\.',raw)[-1])
full.update(jobs=jobs,raw_log=full_name+'.log',raw_log_sha256=sha(raw),root_linter_errors=0)
write('full-build-receipt.json',full)
warns=[line for line in raw.decode().splitlines() if any(line.startswith('warning: '+p+':') for p in files)]

guards={p:re.findall(r'^assert_pure_kernel (\S+)',(root/p).read_text(),re.M) for p in files}
failed=[]
for p in meta.glob('build-*.json'):
 d=json.loads(p.read_text())
 if d.get('exit')!=0:failed.append({'attempt':d['attempt'],'exit':d.get('exit'),'source_frozen':d.get('source_frozen')})
validation={'source_sha256':sources,'targeted_build':{'attempt':target_name,'exit':0,'jobs':int(re.findall(rb'Build completed successfully \((\d+) jobs\)\.',(meta/(target_name+'.log')).read_bytes())[-1])},'full_build':{'attempt':full_name,'exit':0,'jobs':jobs,'kind':'incremental private writable cache; root and both new modules explicitly named'},'strict_axiom_guards':sum(map(len,guards.values())),'guard_list':guards,'new_module_warnings':len(warns),'warning_lines':warns,'failed_attempts':failed,'kernel_replay':'Not performed; strict local axiom closure and cached compilation are separate evidence.','source_provenance':'Primary optical record, phase averaging and accessible joint readout scope; specified finite synthetic law; inherited electron uncertainty unresolved.','preservation':'Ten original source/root/pin files byte-identical; see preserved-source.json.','independent_review':'See independent-review.json for exact source binding and scope.'}
write('validation.json',validation)
entries=sorted(p for p in meta.iterdir() if p.is_file() and (p.name.startswith('build-') or p.name.startswith('preflight-')))
archive=meta/'logs.tar.gz'
with tarfile.open(archive,'w:gz') as out:
 for p in entries:out.add(p,arcname=p.name,recursive=False)
members={p.name:sha(p.read_bytes()) for p in entries}
with tarfile.open(archive,'r:gz') as inp:
 assert [m.name for m in inp.getmembers()]==list(members)
 for name,h in members.items():assert sha(inp.extractfile(name).read())==h
write('logs-manifest.json',{'archive':'logs.tar.gz','archive_sha256':sha(archive.read_bytes()),'members':members})
print(json.dumps({'full_attempt':full_name,'jobs':jobs,'sources':sources,'guards':sum(map(len,guards.values())),'archive_members':len(members),'failed_attempts':len(failed)}))
