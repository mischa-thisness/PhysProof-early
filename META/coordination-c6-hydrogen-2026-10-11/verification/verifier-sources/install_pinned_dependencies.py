from pathlib import Path
from datetime import datetime,timezone
import hashlib,json,os,shutil,subprocess,time
out=Path('/home/mischa/.codex/worktrees/hydrogen-validation-handoff/c6-verification')
source=out/'isolated-checkout'
for name in ['npm-userconfig','npm-globalconfig']: (out/name).write_text('')
env={k:v for k,v in os.environ.items() if not any(s in k.upper() for s in ['TOKEN','SECRET','PASSWORD','COOKIE','API_KEY']) and not k.startswith(('NPM_','npm_','CLOUDFLARE_','CF_'))}
env.update(PHYSPROOF_AGENT='Codex-C6-verifier',PHYSPROOF_INVESTIGATION_ID='codex-coordination-c6-hydrogen-2026-10-11',LAKE_NO_EMIT='1',PYTHONDONTWRITEBYTECODE='1',NPM_CONFIG_USERCONFIG=str(out/'npm-userconfig'),NPM_CONFIG_GLOBALCONFIG=str(out/'npm-globalconfig'),NPM_CONFIG_CACHE=str(out/'npm-cache'),PUPPETEER_SKIP_DOWNLOAD='true',XDG_CONFIG_HOME=str(out/'xdg-config'),WRANGLER_SEND_METRICS='false',WRANGLER_SEND_ERROR_REPORTS='false',CLOUDFLARE_LOAD_DEV_VARS_FROM_DOT_ENV='false',CLOUDFLARE_INCLUDE_PROCESS_ENV='false')
env.pop('PHYSPROOF_SESSION_ID',None)
prefix=['bwrap','--die-with-parent','--bind','/','/','--dev-bind','/dev','/dev','--bind','/home','/home','--bind',str(out/'wrangler-home'),str(Path.home()/'.wrangler'),'--']
records=[]
for kind in ['dashboard','tests']:
 cwd=out/'pinned-dependencies'/kind;cwd.mkdir(parents=True,exist_ok=True)
 for name in ['package.json','package-lock.json']: shutil.copyfile(source/kind/name,cwd/name)
 hashes={name:hashlib.sha256((cwd/name).read_bytes()).hexdigest() for name in ['package.json','package-lock.json']}
 argv=['npm','ci','--no-audit','--no-fund','--registry=https://registry.npmjs.org']
 start=datetime.now(timezone.utc).isoformat();clock=time.monotonic()
 p=subprocess.run(prefix+argv,cwd=cwd,env=env,capture_output=True,timeout=600)
 label='npm-ci-'+kind
 (out/(label+'.stdout.txt')).write_bytes(p.stdout);(out/(label+'.stderr.txt')).write_bytes(p.stderr)
 record={'argv':argv,'effective_argv':prefix+argv,'cwd':str(cwd),'started_at':start,'finished_at':datetime.now(timezone.utc).isoformat(),'duration_seconds':round(time.monotonic()-clock,3),'exit_code':p.returncode,'sources_before':hashes,'sources_after':{name:hashlib.sha256((cwd/name).read_bytes()).hexdigest() for name in hashes},'stdout':label+'.stdout.txt','stderr':label+'.stderr.txt','stdout_sha256':hashlib.sha256(p.stdout).hexdigest(),'stderr_sha256':hashlib.sha256(p.stderr).hexdigest(),'credential_isolation':'Explicit empty user/global npm configs, isolated npm cache; host Wrangler directory hidden; no credentials inherited. PUPPETEER_SKIP_DOWNLOAD=true uses existing installed/cache browser later.'}
 (out/(label+'.json')).write_text(json.dumps(record,indent=2)+'\n');records.append(record)
 print(label, 'exit',p.returncode,'seconds',record['duration_seconds'],flush=True)
 if p.returncode: print((p.stdout+p.stderr).decode(errors='replace')[-1800:],flush=True)
(out/'pinned-dependencies.json').write_text(json.dumps(records,indent=2)+'\n')
