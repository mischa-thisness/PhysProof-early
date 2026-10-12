from pathlib import Path
from datetime import datetime,timezone
import hashlib,json,shutil
root=Path('/home/mischa/.codex/worktrees/hydrogen-validation-handoff/c6-verification')
bundle=root/'bundle';bundle.mkdir(exist_ok=True)
base=bundle/'baseline-1fff5cb456';base.mkdir(exist_ok=True)
final=bundle/'final-3c55ba59cd';final.mkdir(exist_ok=True)
deps=bundle/'dependencies';deps.mkdir(exist_ok=True)
runner=bundle/'verifier-sources';runner.mkdir(exist_ok=True)
def copy(source,destination):
 destination.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(source,destination)
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
baseline=json.loads((root/'summary.json').read_text());last=json.loads((root/'final/summary.json').read_text())
assert last['source_commit']=='3c55ba59cd598247ebc228f3dccf6393bbb28b0e' and last['all_final_checks_passed']
needed={'summary.json','baseline-report.md','source-fingerprints-before.json','source-fingerprints-after.json','clone-fingerprints-before.json','clone-fingerprints-before-smoke.json','clone-fingerprints-after.json','baseline-source-comparison.json','umbrella-recipes.json','heartbeat-prerequisite.json','baseline-smoke-server-process.json'}
for r in baseline['runs']:
 needed.update([r['name']+'.json',r['stdout'],r['stderr']])
heartbeat=json.loads((root/'heartbeat-prerequisite.json').read_text())
for r in heartbeat['runs']:needed.update([r['name']+'.json',r['stdout'],r['stderr']])
for name in sorted(needed):copy(root/name,base/name)
for p in (root/'final').iterdir():
 if p.is_file():copy(p,final/p.name)
for name in ['pinned-dependencies.json','npm-ci-dashboard.json','npm-ci-dashboard.stdout.txt','npm-ci-dashboard.stderr.txt','npm-ci-tests.json','npm-ci-tests.stdout.txt','npm-ci-tests.stderr.txt']:copy(root/name,deps/name)
for kind in ['dashboard','tests']:
 for name in ['package.json','package-lock.json']:copy(root/'pinned-dependencies'/kind/name,deps/kind/name)
for name in ['run_checks.py','run_final.py','check_heartbeat_prerequisite.py','install_pinned_dependencies.py','assemble_bundle.py']:copy(root/name,runner/name)
invalid=json.loads((root/'attempt-1-invalid-sandbox/summary.json').read_text())
(bundle/'invalid-attempt.json').write_text(json.dumps({'classification':'invalid verification environment; excluded from valid results','reason':'Initial bwrap root bind omitted device and /home bind mounts; /dev/null and executable access failed. Corrected by --dev-bind /dev /dev and --bind /home /home; all affected checks rerun.','source_commit':invalid['head'],'started_at':invalid['started_at'],'finished_at':invalid['finished_at'],'discarded_summary_sha256':sha(root/'attempt-1-invalid-sandbox/summary.json'),'failed_command_names':invalid['failed_commands'],'full_invalid_logs_retained_outside_bundle':str(root/'attempt-1-invalid-sandbox')},indent=2)+'\n')
entries=[r for r in baseline['runs'] if r['name'].startswith('umbrella-remaining-')]
index={'assembled_at':datetime.now(timezone.utc).isoformat(),'baseline':{'commit':baseline['head'],'summary':'baseline-1fff5cb456/summary.json','report':'baseline-1fff5cb456/baseline-report.md','umbrella_entry_count':len(entries),'initial_passed':sum(r['exit_code']==0 for r in entries),'initial_failed':sum(r['exit_code']!=0 for r in entries),'heartbeat_prerequisite':'baseline-1fff5cb456/heartbeat-prerequisite.json','remaining_failures':['docs-gate-selftest: missing .emit-stats-done','header-stats-regression C3: refreshLiveActivity is not defined'],'make_test_exit_after_real_heartbeat_producer':2,'baseline_smoke':{'exit_code':0,'passed_assertions':16,'soft_warnings':1,'dependency_limit':'Copied local dependencies included Wrangler 4.85.0, not final pinned runtime'}},'final':{'commit':last['source_commit'],'summary':'final-3c55ba59cd/summary.json','all_final_checks_passed':last['all_final_checks_passed'],'receipt_tests':30,'unified_validation_tests':10,'build_exit':0,'smoke_exit':0,'smoke_passed_assertions':16,'smoke_soft_warnings':1,'original_sources_unchanged':last['original_sources_unchanged'],'generated_tracked_changes':last['generated_tracked_changes'],'dependencies':last['dependencies']},'dependency_install_receipts':'dependencies/pinned-dependencies.json','scope':'Verification only. Baseline umbrella entries ran at 1fff, not 3c55. Final 3c55 checks are focused affected suites, pinned build and actual local browser smoke. No lifecycle or publication; browser intercepts API/CDN and does not establish live data fidelity. Original worktree never edited by verifier.','exclusions':['Git clones','node_modules','npm cache','private configuration','empty temporary npm configuration files','full invalid-sandbox logs'],'reference_note':'Relative log names resolve beside the JSON that references them. Recorded absolute cwd/argv/config paths describe actual execution, not bundled inputs.'}
(bundle/'index.json').write_text(json.dumps(index,indent=2)+'\n')
(bundle/'README.md').write_text('''# C6 verification evidence

Start with `index.json`. This bundle separates the full baseline test matrix at
`1fff5cb456f9deceb70bc915f54ddb87990d99eb` from focused final verification at
`3c55ba59cd598247ebc228f3dccf6393bbb28b0e`.

Baseline: all 56 umbrella entries were exercised individually after `make test`
stopped. Initially 53 passed and 3 failed. Running the real heartbeat producer in
the disposable clone resolved its ignored-file prerequisite; the repeated
umbrella still exited 2 at the missing `.emit-stats-done` gate. The separate
header-stats C3 failure remains. No false flag was created and neither inherited
failure was repaired here. The baseline additional 23 + 10 tests, build and local
smoke passed with copied local dependencies, including Wrangler 4.85.0.

Final: 30 receipt tests, 10 unified-validation tests, the pinned dashboard build,
and browser smoke passed. Smoke recorded 16 passing assertions and 1 soft D3
fallback warning. Final dependencies: esbuild 0.25.12, Wrangler 4.94.0 and
Puppeteer 23.11.1. `npm ci` used the supplied locks, an isolated cache and explicit
empty user/global npm configurations; no lockfile changed. The final smoke
record includes a vacant-port check and child process ancestry from the exact
final checkout. APIs/CDN are intercepted, so this is not publication evidence.

Every run retains command argv/cwd, UTC times, exit code and stdout/stderr hashes.
Source manifests identify tracked bytes with SHA256 and Git blob IDs. The final
original checkout and disposable clone both retained their tracked bytes; no
tracked artifact was regenerated differently. Two original-source changes
during the baseline window belong to the coordinator's C6 repair and are named
in the baseline report. No verifier writes occurred in the original checkout.

`manifest.json` hashes every other bundled file. Relative artifact names resolve
beside their referring JSON. Absolute cwd/argv paths document where commands ran.
Clones, dependencies, caches and private configuration are excluded. The initial
invalid sandbox attempt is disclosed in `invalid-attempt.json` and excluded from
valid results. All original logs remain outside Git at the recorded location.
''')
# Check the portable artifact references before generating the final manifest.
checked=[]
def validate_refs(value,directory):
 if isinstance(value,dict):
  for key,item in value.items():
   if key in ['stdout','stderr','server_processes_receipt'] and isinstance(item,str):
    path=directory/item
    assert path.is_file(),str(path)
    digest=value.get(key+'_sha256')
    if digest: assert sha(path)==digest,str(path)
    checked.append(str(path.relative_to(bundle)))
   elif key=='receipt_files' and isinstance(item,dict):
    for relative,digest in item.items():assert sha(directory/relative)==digest,relative
   else:validate_refs(item,directory)
 elif isinstance(value,list):
  for item in value:validate_refs(item,directory)
for path in bundle.rglob('*.json'):
 if path.name=='manifest.json':continue
 validate_refs(json.loads(path.read_text()),path.parent)
manifest={str(p.relative_to(bundle)):{'sha256':sha(p),'bytes':p.stat().st_size} for p in sorted(bundle.rglob('*')) if p.is_file() and p.name!='manifest.json'}
(bundle/'manifest.json').write_text(json.dumps({'files':manifest,'artifact_references_checked':len(checked),'file_count':len(manifest),'total_bytes':sum(v['bytes'] for v in manifest.values())},indent=2)+'\n')
print(json.dumps({'bundle':str(bundle),'files':len(manifest),'bytes':sum(v['bytes'] for v in manifest.values()),'artifact_references_checked':len(checked),'index_sha256':sha(bundle/'index.json'),'manifest_sha256':sha(bundle/'manifest.json')},indent=2))
