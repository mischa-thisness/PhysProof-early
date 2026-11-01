#!/usr/bin/env python3
"""Read-only bounded receipt/source readback; writes only its owned review directory."""
import datetime, hashlib, json, os, pathlib, re, subprocess
OWN=pathlib.Path('/home/mischa/.codex/worktrees/release-final-acceptance-2026-11-01/PhysProof')
OUT=pathlib.Path(__file__).resolve().parent
RUN=pathlib.Path('/home/mischa/.codex/verification-runs/a45df3cc18b8-2026-11-01-attempt-1')
ROOT=RUN/'checkout'; B=RUN/'bundle'; REV='a45df3cc18b83246bf5fa7a4647ba3ddd7583acd'
ENV={**os.environ,'GIT_OPTIONAL_LOCKS':'0','GIT_NO_REPLACE_OBJECTS':'1'}
commands=[]
def git(root,*args):
 p=subprocess.run(['git',*args],cwd=root,env=ENV,stdout=subprocess.PIPE,stderr=subprocess.PIPE,check=True)
 commands.append({'argv':['git',*args],'cwd':str(root),'exit_code':p.returncode,'stdout_sha256':hashlib.sha256(p.stdout).hexdigest()})
 return p.stdout

def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def tree(root,rev,*paths):
 rows=[]
 for item in git(root,'ls-tree','-r','-z',rev,'--',*paths).split(b'\0'):
  if not item:continue
  meta,name=item.split(b'\t',1);mode,kind,oid=meta.decode().split()
  rows.append((name.decode(),mode,kind,oid))
 return rows

def check_files(root,rows,before=None,select=lambda p:True):
 out=[]
 for name,mode,kind,oid in rows:
  if not select(name):continue
  p=root/name
  if kind!='blob':
   out.append({'path':name,'mode':mode,'ok':False,'reason':'non-blob'});continue
  try:
   b=os.readlink(p).encode() if mode=='120000' else p.read_bytes()
   oid_actual=hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
   digest=hashlib.sha256(b).hexdigest()
   row={'path':name,'mode':mode,'head_blob':oid,'actual_blob':oid_actual,'sha256':digest,'bytes':len(b),'matches_head':oid_actual==oid}
   if before is not None:row['matches_receipt_start']=before.get(name)==digest
   row['ok']=row['matches_head'] and row.get('matches_receipt_start',True)
  except OSError as exc:row={'path':name,'ok':False,'reason':str(exc)}
  out.append(row)
 return {'checked':len(out),'passed':all(x['ok'] for x in out),'mismatches':[x for x in out if not x['ok']],'files':out}

started=datetime.datetime.now(datetime.timezone.utc).isoformat()
capture=json.loads((RUN/'capture-receipt.json').read_text());scheduler=json.loads((RUN/'scheduler-receipt.json').read_text());receipt=json.loads((B/'receipt.json').read_text())
watched=[RUN/'capture-receipt.json',RUN/'scheduler-receipt.json',B/'receipt.json',B/'receipt.sha256',RUN/'producer.log',B/'build.log',B/'public-clone-provenance.captured.json']
before_hash={str(p):sha(p) for p in watched}
checks={}
checks['exact_commit_tree']=git(ROOT,'rev-parse','HEAD').decode().strip()==REV==receipt['commit']==scheduler['head']==capture['requested_commit'] and git(ROOT,'rev-parse','HEAD^{tree}').decode().strip()==receipt['tree']==capture['source_tree']
checks['receipt_checksum']=sha(B/'receipt.json')==(B/'receipt.sha256').read_text().split()[0]
checks['capture_artifact_hashes']=all(sha(RUN/p)==h for p,h in capture['artifact_sha256'].items())
checks['scheduler_hash_crossbinding']=sha(RUN/'scheduler-receipt.json')==capture['scheduler_verification']['sha256']
steps=[]
for s in receipt['steps']:
 p=B/s['log'];steps.append({**s,'actual_log_sha256':sha(p),'log_bytes':p.stat().st_size,'hash_matches':sha(p)==s['log_sha256']})
checks['all_retained_step_log_hashes']=all(x['hash_matches'] for x in steps)
build=next(x for x in steps if x['name']=='build');txt=(B/'build.log').read_text(errors='replace')
endings=re.findall(r'^Build completed successfully \((\d+) jobs\)\.$',txt,re.M)
checks['full_wrapper_build_exit0']=build['exit_code']==0 and build['command']==['bash','scripts/lake-build.sh'] and endings==['20519']
checks['failure_exit_consistency']=capture['producer_raw_exit_code']==scheduler['exit_code']==receipt['exit_code']==1
checks['cleanup_report_complete']=scheduler['cleanup_complete'] is True and scheduler['residual_pids']==[] and scheduler['proc_discovery_errors']==0 and scheduler['subreaper_enabled'] is True and scheduler['subreaper_error'] is None and scheduler['timed_out'] is False and scheduler['signal'] is None and scheduler['startup_error'] is None
checks['no_preparation_or_admission']=capture['prepared'] is False and capture['admitted'] is False and receipt['passed'] is False and receipt['publication_admitted'] is False and receipt['proof_evidence']=={'requested':True,'generation_passed':False,'semantic_review_status':'not_established','release_admitted':False}
checks['initial_clone_cache_boundary']=receipt['initial_status']=='' and receipt['preexisting_lake'] is False and receipt['bootstrap'] is True and receipt['shallow_repository'] is False
source=check_files(ROOT,tree(ROOT,REV,'PhysProof','PhysProof.lean','scripts','verification','lean-toolchain','lakefile.toml','lakefile.lean','lake-manifest.json','Makefile','.build.yml'),receipt['input_sha256'])
checks['current_source_config_tools_equal_head_and_start']=source['passed']
production=[x for x in source['files'] if x['path']=='PhysProof.lean' or (x['path'].startswith('PhysProof/') and x['path'].endswith('.lean'))]
manifest=json.loads((ROOT/'lake-manifest.json').read_text()); deps=[]
for p in manifest['packages']:
 d=ROOT/manifest['packagesDir']/p['name']; rec=next(x for x in receipt['dependencies'] if x['name']==p['name'])
 actual=git(d,'rev-parse','HEAD').decode().strip();status=git(d,'status','--porcelain','--untracked-files=all').decode()
 top=git(d,'rev-parse','--show-toplevel').decode().strip()
 f=check_files(d,tree(d,p['rev']),select=lambda n: not n.startswith('META/') and (n.endswith('.lean') or n.endswith('.toml') or pathlib.PurePosixPath(n).name in ['lean-toolchain','lake-manifest.json']))
 deps.append({'name':p['name'],'rev':p['rev'],'actual_rev':actual,'recorded':rec,'top_matches':pathlib.Path(top).resolve()==d.resolve(),'status':status,'proof_config_files':f,'passed':actual==p['rev']==rec['actual_rev'] and rec['matches_pin'] is True and rec['dirty'] is False and not status and f['passed'] and pathlib.Path(top).resolve()==d.resolve()})
checks['dependency_pins_and_proof_config_bytes']=all(x['passed'] for x in deps)
checks['recorded_source_not_changed']=receipt['source_changed'] is False and receipt['untracked_after']==[] and set(receipt['changed_tracked_inputs'])=={'.sorry-db'}
status=git(ROOT,'status','--porcelain','--untracked-files=all').decode()
checks['only_current_tracked_mutation_is_catalogue']=status.strip()=='M .sorry-db'
checks['catalogue_after_hash_matches']=sha(ROOT/'.sorry-db')==receipt['changed_tracked_inputs']['.sorry-db']['after']
checks['checker_binary_identity']=sha(pathlib.Path(receipt['checker']['binary']))==receipt['checker']['sha256']
provenance=json.loads((B/'public-clone-provenance.captured.json').read_text())
checks['public_capture_bound_pending_review']=provenance['checkout_receipt_sha256']==sha(B/'receipt.json') and provenance['source_commit']==REV and provenance['source_tree']==receipt['tree'] and provenance['reviewer'] is None and provenance['review_status']=='pending'
cap_script=OWN/'META/release-final-acceptance-2026-11-01/preflight/prepare-public-attempt.py'
checks['capture_script_hash_matches']=sha(cap_script)==capture['capture_script_sha256']
checks['watched_artifacts_stable']=before_hash=={str(p):sha(p) for p in watched}
result={'schema_version':1,'kind':'independent-terminal-receipt-readback','review_started_at':started,'review_finished_at':datetime.datetime.now(datetime.timezone.utc).isoformat(),'source_commit':REV,'source_tree':receipt['tree'],'review_passed':all(checks.values()),'checks':checks,'attempt_prepared':False,'attempt_admitted':False,'attempt_exit_code':1,'build':build,'build_success_jobs':endings,'build_lines_beginning_error':len(re.findall(r'^error:',txt,re.M)),'steps':steps,'source_scope':'Actual bytes versus exact HEAD blob IDs and initial receipt SHA-256 for production PhysProof, scripts, verification and listed root build/configuration inputs; no historical META traversal.','production_lean_files':len(production),'source_readback':source,'dependencies':deps,'dependency_scope':'All ten actual package HEADs/clean status plus tracked Lean/TOML/toolchain/manifest bytes versus pinned Git blob IDs; no dependency binary derivation claim.','current_status':status,'capture_errors':capture['errors'],'scheduler':scheduler,'proof_evidence':receipt['proof_evidence'],'receipt_errors':receipt['errors'],'public_provenance':provenance,'artifact_sha256':before_hash,'review_script_sha256':sha(pathlib.Path(__file__)),'commands':commands,'limits':['Read-only retained-run review, not a new compilation or kernel replay.','Fresh project checkout with public Mathlib cache bootstrap; not a rebuild of all dependency proof artifacts from source.','The producer records dependencies after all executed phases; current byte readback and source-start/end checks do not provide continuous tamper monitoring.','Scheduler cleanup is recorded observational Linux process-tree/subreaper evidence, not a hard cgroup/host-wide resource guarantee. Configured workers=2 is advisory; actual_workers is null.','No selected-kernel subtree inspected by this lane. Its failure diagnosis is delegated separately.','No new compiled census, declaration audit, ordinary replay, contract-mutant run, integrity/tooling/smoke completion or release admission is established by this attempt. Copied report snapshots are historical/observed bytes, not regenerated census evidence.','Public anonymous clone provenance is captured pending reviewer; no off-LAN or remote-CI claim.']}
(OUT/'review.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps({'review_passed':result['review_passed'],'checks':checks,'production_lean_files':len(production),'source_files_checked':source['checked'],'dependency_proof_config_files':sum(x['proof_config_files']['checked'] for x in deps),'review_json_sha256':sha(OUT/'review.json')},indent=2))
