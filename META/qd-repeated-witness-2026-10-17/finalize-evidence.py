"""Bind final sources, wrapper receipts, independent review and immutable failed attempts."""
from pathlib import Path
import datetime,hashlib,json,re,subprocess,tarfile,importlib.util
root=Path.cwd();meta=Path(__file__).resolve().parent
assert root==meta.parents[1]
sha=lambda b:hashlib.sha256(b).hexdigest()
read=lambda n:json.loads((meta/n).read_text())
def write(n,d):(meta/n).write_text(json.dumps(d,indent=2)+'\n')
base='69cb9b0055949cbc57e5e49e806dafa6996071e1'
full=read('full-build-receipt.json');sources={p:sha(Path(p).read_bytes()) for p in full['source_sha256']}
assert full['exit']==0 and full['source_frozen'] and full['source_sha256']==sources
assert full['attempt']=='full04' and full['command']==['bash','scripts/lake-build.sh','PhysProof','PhysProof.Physics.Quantum.RepeatedMeasurementWitness','PhysProof.Validation.QuantumInfo.QDRepeatedWitnessBridge']
log=(meta/full['log']).read_bytes();text=log.decode()
assert sha(log)==full['log_sha256'] and '-- All linting checks passed!' in text
assert 'error: build failed' not in text
jobs=int(re.findall(r'Build completed successfully \((\d+) jobs\)',text)[-1]);assert jobs==9089
lint=re.search(r'Found (\d+) errors in (\d+) declarations \(plus (\d+) automatically generated ones\).*?(\d+) linters',text);assert lint and lint[1]=='0'
assert all('warning: '+p+':' not in text for p in sources)
assert read('review.json')['final_source_sha256']==sources
for p in sources:assert sha((meta/('full04-'+Path(p).name+'.txt')).read_bytes())==sources[p]
assert Path('.last-build-output.exit').read_text().strip()=='0'
assert Path('.last-build-output.target').read_text().split()==full['command'][2:]
assert sha(Path('.last-build-output').read_bytes())==sha(log)
for suffix in ['exit','target']:(meta/('full04.log.'+suffix)).write_bytes(Path('.last-build-output.'+suffix).read_bytes())
old=read('preservation.json')
for p,row in old['files'].items():
 data=Path(p).read_bytes();assert data==subprocess.check_output(['git','show',base+':'+p]);assert sha(data)==row['sha256']
assert not subprocess.check_output(['git','diff','--name-only',base]).strip()
attempts=[read(n+'.json') for n in ['target01','target02','target03','full04']]
assert all(a['source_frozen'] for a in attempts)
write('attempts.json',attempts)
audits=read('scoped-audits.json')
assert all(not a['conditional_form_findings'] and not a['axiom_discharge_findings'] and not a['exfalso_findings'] and a['plg'][0] and a['no_sorry_token'] for a in audits)
guards=sum(a['guard_count'] for a in audits);assert guards==25
spec=importlib.util.spec_from_file_location('plg',root/'scripts/plg_lib.py');plg=importlib.util.module_from_spec(spec);spec.loader.exec_module(plg)
record_checks={'journal_plain_language':plg.validate_plg(plg.parse_journal_plg((meta/'journal.md').read_text())),'reflection_plain_language':plg.validate_plg(dict(plg.parse_marker_plg((meta/'reflection.md').read_text()),text=(meta/'reflection.md').read_text()))}
assert all(x[0] for x in record_checks.values());write('authored-record-checks.json',record_checks)
status=json.loads(subprocess.check_output(['python3','scripts/coordination.py','status']))
claim=next(r for r in status['tasks'] if r['task']=='qd-repeated-witness-2026-10-17');write('claim-snapshot.json',claim)
write('validation.json',{'task':claim['task'],'base':base,'dependency':'qd-density-witness-2026-10-17','recorded_at':datetime.datetime.now(datetime.timezone.utc).isoformat(),'source_sha256':sources,'source_frozen':True,'targeted_build':{'attempt':'target03','exit':0,'jobs':8358,'source_sha256':attempts[2]['source_sha256'],'new_module_warnings':3,'final_delta':'Two whitespace-only bridge lines; final normal full rebuild below.'},'preflight':None,'full_build':dict(full,jobs=jobs,root_linter_errors=0,root_linter_declarations=int(lint[2]),root_linter_automatic_declarations=int(lint[3]),root_linters=int(lint[4]),new_module_warnings=0),'strict_pure_kernel_guards':guards,'no_new_sorry_tokens':True,'scoped_source_audits':'PASS: scoped-audits.json','preservation':{'named_files':len(old['files']),'all_old_tracked_files_unchanged':True},'independent_review':{'status':'PASS','receipt':'review.json'},'source_tools':{'scholarly_suites':6,'reference_checks':20,'offline_audit_report':'untitled-audit-output.json','original_report_restored':True},'evidence_grade':'Local incremental wrapper compilation and strict axiom closure; not clean replay, hosted CI, integration, publication or calibration.'})
raw=sorted(p for p in meta.iterdir() if p.name.endswith(('.log','.lean.txt','.log.exit','.log.target')) or p.name in ['target01.json','target02.json','target03.json','full04.json'])
archive=meta/'logs.tar.gz'
with tarfile.open(archive,'w:gz') as t:
 for p in raw:t.add(p,arcname=p.name,recursive=False)
members={p.name:sha(p.read_bytes()) for p in raw}
with tarfile.open(archive,'r:gz') as t:
 assert {x.name:sha(t.extractfile(x).read()) for x in t.getmembers()}==members
write('logs-manifest.json',{'archive_sha256':sha(archive.read_bytes()),'members':members})
private=Path(subprocess.check_output(['git','rev-parse','--absolute-git-dir'],text=True).strip())/'qd-repeated-witness-raw-evidence';private.mkdir(exist_ok=True)
for p in raw:
 if p.suffix!='.json':
  dst=private/p.name;assert not dst.exists();p.rename(dst)
print(json.dumps({'result':'PASS','full_jobs':jobs,'guards':guards,'raw_archive_members':len(members),'source_sha256':sources}))
