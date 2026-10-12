from pathlib import Path
from datetime import datetime,timezone
import hashlib,json,os,subprocess,time
out=Path('/home/mischa/.codex/worktrees/hydrogen-validation-handoff/c6-verification');root=out/'isolated-checkout'
env={k:v for k,v in os.environ.items() if not any(s in k.upper() for s in ['TOKEN','SECRET','PASSWORD','COOKIE','API_KEY']) and not k.startswith(('CLOUDFLARE_','CF_','GIT_'))}
env.update(PHYSPROOF_AGENT='Codex-C6-verifier',PHYSPROOF_INVESTIGATION_ID='codex-coordination-c6-hydrogen-2026-10-11',LAKE_NO_EMIT='1',PYTHONDONTWRITEBYTECODE='1');env.pop('PHYSPROOF_SESSION_ID',None);env.pop('PHYSPROOF_DOC_TOPICS',None)
prefix=['bwrap','--die-with-parent','--bind','/','/','--dev-bind','/dev','/dev','--bind','/home','/home','--bind',str(out/'wrangler-home'),str(Path.home()/'.wrangler'),'--']
records=[]
for name,argv in [('heartbeat-producer',['python3','scripts/extract-heartbeats.py']),('freshness-selftest-with-produced-heartbeats',['python3','scripts/check-doc-freshness.py','--self-test']),('make-test-with-produced-heartbeats',['make','test'])]:
 start=datetime.now(timezone.utc).isoformat();clock=time.monotonic()
 p=subprocess.run(prefix+argv,cwd=root,env=env,capture_output=True,timeout=120)
 for label,data in [('stdout',p.stdout),('stderr',p.stderr)]: (out/(name+'.'+label+'.txt')).write_bytes(data)
 rec={'name':name,'argv':argv,'effective_argv':prefix+argv,'cwd':str(root),'head':subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip(),'started_at':start,'finished_at':datetime.now(timezone.utc).isoformat(),'duration_seconds':round(time.monotonic()-clock,3),'exit_code':p.returncode,'stdout':name+'.stdout.txt','stderr':name+'.stderr.txt','stdout_sha256':hashlib.sha256(p.stdout).hexdigest(),'stderr_sha256':hashlib.sha256(p.stderr).hexdigest(),'stats_flag_exists':(root/'.emit-stats-done').exists()}
 (out/(name+'.json')).write_text(json.dumps(rec,indent=2)+'\n');records.append(rec)
 print(name,'exit',p.returncode,flush=True)
 if p.returncode: print((p.stdout+p.stderr).decode(errors='replace')[-550:],flush=True)
report={'runs':records,'source_inputs':{p:hashlib.sha256((root/p).read_bytes()).hexdigest() for p in ['scripts/extract-heartbeats.py','scripts/_heartbeat_re.py','scripts/plg_lib.py','heartbeats.md','scripts/check-doc-freshness.py','Makefile']},'generated_heartbeat_sha256':hashlib.sha256((root/'heartbeats.json').read_bytes()).hexdigest(),'generated_heartbeat_count':json.loads((root/'heartbeats.json').read_text())['count'],'conclusion':'Real producer resolves freshness selftest prerequisite; make test still fails the unchanged dispatch-gate requirement. No .emit-stats-done flag created.'}
(out/'heartbeat-prerequisite.json').write_text(json.dumps(report,indent=2)+'\n')
