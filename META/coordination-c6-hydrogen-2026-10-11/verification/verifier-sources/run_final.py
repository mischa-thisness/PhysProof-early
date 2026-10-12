from pathlib import Path
from datetime import datetime,timezone
import hashlib,json,os,re,subprocess,time,psutil
ORIGINAL=Path('/home/mischa/.codex/worktrees/hydrogen-validation-handoff/PhysProof')
BASE=ORIGINAL.parent/'c6-verification';ROOT=BASE/'final-checkout';OUT=BASE/'final';OUT.mkdir(exist_ok=True)
HEAD='3c55ba59cd598247ebc228f3dccf6393bbb28b0e'
def now():return datetime.now(timezone.utc).isoformat()
def git(root,*args):return subprocess.check_output(['git','-C',str(root),*args],text=True).strip()
def write(name,obj):(OUT/name).write_text(json.dumps(obj,indent=2)+'\n')
def fingerprint(root):
 result={}
 for name in subprocess.check_output(['git','-C',str(root),'ls-files','-z']).decode().split('\0'):
  if not name:continue
  p=root/name
  if p.name in ['.env','config.toml'] or any(x in p.parts for x in ['auth','credentials']):continue
  if p.is_file() and not p.is_symlink():
   data=p.read_bytes();result[name]={'sha256':hashlib.sha256(data).hexdigest(),'git_blob':hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()}
 return result
assert git(ROOT,'rev-parse','HEAD')==HEAD
original_before=fingerprint(ORIGINAL);source_before=fingerprint(ROOT)
write('original-source-before.json',original_before);write('source-before.json',source_before)
env={k:v for k,v in os.environ.items() if not any(x in k.upper() for x in ['TOKEN','SECRET','PASSWORD','COOKIE','API_KEY']) and not k.startswith(('GIT_','NPM_','npm_','CLOUDFLARE_','CF_'))}
env.update(PHYSPROOF_AGENT='Codex-C6-verifier',PHYSPROOF_INVESTIGATION_ID='codex-coordination-c6-hydrogen-2026-10-11',LAKE_NO_EMIT='1',PYTHONDONTWRITEBYTECODE='1',WRANGLER_SEND_METRICS='false',WRANGLER_SEND_ERROR_REPORTS='false',CLOUDFLARE_LOAD_DEV_VARS_FROM_DOT_ENV='false',CLOUDFLARE_INCLUDE_PROCESS_ENV='false',XDG_CONFIG_HOME=str(BASE/'xdg-config'),NPM_CONFIG_USERCONFIG=str(BASE/'npm-userconfig'),NPM_CONFIG_GLOBALCONFIG=str(BASE/'npm-globalconfig'),NPM_CONFIG_CACHE=str(BASE/'npm-cache'))
for key in ['PHYSPROOF_SESSION_ID','CLAUDE_PROJECT_DIR','PHYSPROOF_DOC_TOPICS']:env.pop(key,None)
prefix=['bwrap','--die-with-parent','--bind','/','/','--dev-bind','/dev','/dev','--bind','/home','/home','--bind',str(BASE/'wrangler-home'),str(Path.home()/'.wrangler'),'--']
summary={'started_at':now(),'source_commit':HEAD,'source_tree':git(ROOT,'rev-parse','HEAD^{tree}'),'execution_root':str(ROOT),'original_root':str(ORIGINAL),'clone_sources_match_original':source_before==original_before,'original_status_before':git(ORIGINAL,'status','--short'),'environment':{k:env[k] for k in ['PHYSPROOF_AGENT','PHYSPROOF_INVESTIGATION_ID','LAKE_NO_EMIT','WRANGLER_SEND_METRICS','WRANGLER_SEND_ERROR_REPORTS','CLOUDFLARE_LOAD_DEV_VARS_FROM_DOT_ENV','CLOUDFLARE_INCLUDE_PROCESS_ENV','XDG_CONFIG_HOME','NPM_CONFIG_USERCONFIG','NPM_CONFIG_GLOBALCONFIG','NPM_CONFIG_CACHE']},'unset_environment':['PHYSPROOF_SESSION_ID','CLAUDE_PROJECT_DIR','PHYSPROOF_DOC_TOPICS'],'sandbox':prefix,'dependencies':{name:json.loads((ROOT/kind/'node_modules'/name/'package.json').read_text())['version'] for kind,name in [('dashboard','esbuild'),('dashboard','wrangler'),('tests','puppeteer')]},'node':subprocess.check_output(['node','--version'],text=True).strip(),'runs':[],'baseline_limit':'The full umbrella at1fff remains red for docs-gate missing .emit-stats-done and known headerstatsC3. Clean-clone freshness prerequisite was resolved using real producer; no falseflag. Final checks here are affected30+10 suites plus pinned build/browser smoke, not a claim that make test is green.'}
write('summary.json',summary)

def run(name,argv,cwd=ROOT,timeout=600,smoke=False):
 if smoke:
  listeners=[{'pid':c.pid,'address':c.laddr.ip,'port':c.laddr.port} for c in psutil.net_connections(kind='tcp') if c.status=='LISTEN' and c.laddr.port==8787]
  write('smoke-port-before.json',{'recorded_at':now(),'listeners':listeners})
  if listeners:raise RuntimeError('Port8787 already occupied; refusing ambiguous smoke')
 start,clock=now(),time.monotonic();seen={};timed=False
 stdout_path=OUT/(name+'.stdout.txt');stderr_path=OUT/(name+'.stderr.txt')
 with stdout_path.open('wb') as so,stderr_path.open('wb') as se:
  p=subprocess.Popen(prefix+argv,cwd=cwd,env=env,stdout=so,stderr=se)
  while p.poll() is None:
   if smoke:
    try:
     descendants=psutil.Process(p.pid).children(recursive=True)
     for q in descendants:
      try:
       args=q.cmdline()
       if any('workerd' in a or 'wrangler' in a for a in args):
        seen[q.pid]={'pid':q.pid,'ppid':q.ppid(),'cwd':q.cwd(),'argv':args,'observed_at':now()}
      except (psutil.NoSuchProcess,psutil.AccessDenied):pass
    except (psutil.NoSuchProcess,psutil.AccessDenied):pass
   if time.monotonic()-clock>timeout:
    p.terminate();p.wait();timed=True;break
   time.sleep(0.25)
  code=p.wait()
 stdout=stdout_path.read_bytes();stderr=stderr_path.read_bytes();text=(stdout+b'\n'+stderr).decode(errors='replace')
 record={'name':name,'argv':argv,'effective_argv':prefix+argv,'cwd':str(cwd),'started_at':start,'finished_at':now(),'duration_seconds':round(time.monotonic()-clock,3),'exit_code':code,'timed_out':timed,'stdout':stdout_path.name,'stderr':stderr_path.name,'stdout_sha256':hashlib.sha256(stdout).hexdigest(),'stderr_sha256':hashlib.sha256(stderr).hexdigest(),'unittest_counts':[int(n) for n in re.findall(r'Ran (\d+) tests? in',text)]}
 if smoke:
  record['passed_assertions']=len(re.findall(r'✓ PASS:',text));record['warnings']=len(re.findall(r'⚠ WARN:',text));record['hard_assertions_summary']='All hard assertions passed' in text
  write('smoke-server-processes.json',list(seen.values()))
  record['server_processes_receipt']='smoke-server-processes.json'
 write(name+'.json',record);summary['runs'].append(record);write('summary.json',summary)
 print(name,'exit',code,'tests',record['unittest_counts'],'seconds',record['duration_seconds'],flush=True)
 if code!=0:print(text[-2200:],flush=True)
 return code

try:
 run('test-unified-build-receipts',['python3','tests/test-unified-build-receipts.py','-v'])
 run('test-unified-validation',['python3','tests/test-unified-validation.py','-v'])
 build=run('npm-build',['npm','run','build'],cwd=ROOT/'dashboard')
 write('source-after-build.json',fingerprint(ROOT))
 outputs={str(p.relative_to(ROOT)):{'size':p.stat().st_size,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()} for p in sorted((ROOT/'dashboard/dist').rglob('*')) if p.is_file()}
 write('dashboard-build-outputs.json',outputs)
 if build==0:run('dashboard-smoke',['node','tests/dashboard-smoke.js'],timeout=360,smoke=True)
 else:summary['smoke_not_run']='Build failed'
finally:
 original_after=fingerprint(ORIGINAL);source_after=fingerprint(ROOT)
 write('original-source-after.json',original_after);write('source-after.json',source_after)
 summary.update(finished_at=now(),original_sources_unchanged=original_after==original_before,original_status_after=git(ORIGINAL,'status','--short'),clone_status_after=git(ROOT,'status','--short'),source_commit_after=git(ROOT,'rev-parse','HEAD'),failed_commands=[r['name'] for r in summary['runs'] if r['exit_code']!=0])
 summary['all_final_checks_passed']=len(summary['runs'])==4 and not summary['failed_commands'] and all(not r['timed_out'] for r in summary['runs'])
 summary['generated_tracked_changes']=[name for name in source_before if source_before[name]!=source_after[name]]
 summary['receipt_files']={p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in OUT.iterdir() if p.is_file() and p.name!='summary.json'}
 write('summary.json',summary)
 print(json.dumps({k:summary[k] for k in ['all_final_checks_passed','failed_commands','original_sources_unchanged','original_status_after','clone_status_after','generated_tracked_changes']},indent=2),flush=True)
