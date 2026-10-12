#!/usr/bin/env python3
from pathlib import Path
from datetime import datetime,timezone
import hashlib,json,os,re,shlex,subprocess,time
ROOT=Path('/home/mischa/.codex/worktrees/hydrogen-validation-handoff/PhysProof')
OUT=ROOT.parent/'c6-verification'
CLONE=OUT/'isolated-checkout'
HEAD='1fff5cb456f9deceb70bc915f54ddb87990d99eb'
def now(): return datetime.now(timezone.utc).isoformat()
def git(root,*args): return subprocess.check_output(['git','-C',str(root),*args],text=True).strip()
def write(path,data): path.write_text(json.dumps(data,indent=2)+'\n')
def fingerprint(root):
 result={}
 for name in subprocess.check_output(['git','-C',str(root),'ls-files','-z']).decode().split('\0'):
  if not name: continue
  p=root/name
  if p.name=='.env' or p.name=='config.toml' or any(x in p.parts for x in ('auth','credentials')):
   continue
  if p.is_file() and not p.is_symlink():
   data=p.read_bytes()
   result[name]={'sha256':hashlib.sha256(data).hexdigest(),'git_blob':hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()}
 return result
assert git(ROOT,'rev-parse','HEAD')==HEAD
assert git(CLONE,'rev-parse','HEAD')==HEAD
ENV={k:v for k,v in os.environ.items() if not any(x in k.upper() for x in ['TOKEN','SECRET','PASSWORD','COOKIE','API_KEY']) and not k.startswith(('GIT_','CLOUDFLARE_','CF_'))}
ENV.update(PHYSPROOF_AGENT='Codex-C6-verifier',PHYSPROOF_INVESTIGATION_ID='codex-coordination-c6-hydrogen-2026-10-11',LAKE_NO_EMIT='1',PYTHONDONTWRITEBYTECODE='1',WRANGLER_SEND_METRICS='false',WRANGLER_SEND_ERROR_REPORTS='false',CLOUDFLARE_LOAD_DEV_VARS_FROM_DOT_ENV='false',CLOUDFLARE_INCLUDE_PROCESS_ENV='false',XDG_CONFIG_HOME=str(OUT/'xdg-config'),CONTINUITY_SCREENSHOT_DIR=str(OUT/'continuity-screenshots'),CONTINUITY_TEST_PORT='18891')
ENV.pop('PHYSPROOF_SESSION_ID',None)
ENV.pop('CLAUDE_PROJECT_DIR',None)
ENV.pop('PHYSPROOF_DOC_TOPICS',None)
SANDBOX=['bwrap','--die-with-parent','--bind','/','/','--dev-bind','/dev','/dev','--bind','/home','/home','--bind',str(OUT/'wrangler-home'),str(Path.home()/'.wrangler'),'--']
summary={'started_at':now(),'head':HEAD,'tree':git(ROOT,'rev-parse','HEAD^{tree}'),'source_root':str(ROOT),'execution_root':str(CLONE),'original_status_before':git(ROOT,'status','--short'),'environment':{k:ENV[k] for k in ['PHYSPROOF_AGENT','PHYSPROOF_INVESTIGATION_ID','LAKE_NO_EMIT','PYTHONDONTWRITEBYTECODE','WRANGLER_SEND_METRICS','WRANGLER_SEND_ERROR_REPORTS','CLOUDFLARE_LOAD_DEV_VARS_FROM_DOT_ENV','CLOUDFLARE_INCLUDE_PROCESS_ENV','XDG_CONFIG_HOME','CONTINUITY_SCREENSHOT_DIR','CONTINUITY_TEST_PORT']},'unset_environment':['PHYSPROOF_SESSION_ID','CLAUDE_PROJECT_DIR','PHYSPROOF_DOC_TOPICS'],'sandbox':SANDBOX,'scope':'Exact commit local clone for mutating test/build recipes, original checkout unchanged. Legacy Wrangler home hidden behind empty owned directory. No private untracked sources copied. Existing Node dependencies copied by reflink, no network installs.','runs':[]}
original_before=fingerprint(ROOT);clone_before=fingerprint(CLONE)
write(OUT/'source-fingerprints-before.json',original_before)
write(OUT/'clone-fingerprints-before.json',clone_before)
summary['clone_matches_original_tracked_sources']=original_before==clone_before
write(OUT/'summary.json',summary)

def run(name,argv,cwd=CLONE,timeout=360):
 start,clock=now(),time.monotonic();timed=False
 command=SANDBOX+argv
 try:
  p=subprocess.run(command,cwd=cwd,env=ENV,capture_output=True,timeout=timeout)
  stdout,stderr,code=p.stdout,p.stderr,p.returncode
 except subprocess.TimeoutExpired as e:
  stdout,stderr,code,timed=e.stdout or b'',e.stderr or b'',None,True
 (OUT/(name+'.stdout.txt')).write_bytes(stdout);(OUT/(name+'.stderr.txt')).write_bytes(stderr)
 text=(stdout+b'\n'+stderr).decode(errors='replace')
 rec={'name':name,'argv':argv,'effective_argv':command,'cwd':str(cwd),'started_at':start,'finished_at':now(),'duration_seconds':round(time.monotonic()-clock,3),'exit_code':code,'timed_out':timed,'stdout':name+'.stdout.txt','stderr':name+'.stderr.txt','stdout_sha256':hashlib.sha256(stdout).hexdigest(),'stderr_sha256':hashlib.sha256(stderr).hexdigest(),'unittest_counts':[int(n) for n in re.findall(r'Ran (\d+) tests? in',text)]}
 write(OUT/(name+'.json'),rec);summary['runs'].append(rec);write(OUT/'summary.json',summary)
 print(f'{name}: exit={code} duration={rec["duration_seconds"]}s',flush=True)
 if code!=0: print(text[-900:],flush=True)
 return rec,text

try:
 umbrella,output=run('make-test',['make','test'],timeout=600)
 # Keep the fail-fast result intact and run each recipe after its first known failing gate.
 lines=(CLONE/'Makefile').read_text().splitlines()
 start=next(i for i,s in enumerate(lines) if s.startswith('test: '))
 recipes=[]
 for line in lines[start+1:]:
  if line and not line.startswith('\t'): break
  if line.startswith('\t@'):
   command=line[2:]
   if command.startswith('echo '): continue
   command=command.replace('$(MAKE)','make')
   recipes.append(command)
 write(OUT/'umbrella-recipes.json',{'prerequisites':['make test-bound-widening','make honesty-self-test'],'recipes':recipes})
 failed_index=recipes.index('make docs-gate-selftest --no-print-directory')
 if umbrella['exit_code']==0:
  remainder=[]
 elif 'docs-gate-selftest' in output:
  remainder=recipes[failed_index+1:]
 else:
  # Unexpected earlier failure: all individual recipes expose the complete result.
  remainder=['make test-bound-widening','make honesty-self-test',*recipes]
 summary['remaining_recipe_count']=len(remainder)
 for n,command in enumerate(remainder,1):
  argv=['bash','-c',command] if any(x in command for x in ['&&','||','>','{']) else shlex.split(command)
  run(f'umbrella-remaining-{n:02d}',argv,timeout=600)
 for name in ['test-unified-build-receipts','test-unified-validation']:
  run(name,['python3','tests/'+name+'.py','-v'],cwd=CLONE,timeout=360)
 run('npm-build',['npm','run','build'],cwd=CLONE/'dashboard',timeout=600)
 write(OUT/'clone-fingerprints-before-smoke.json',fingerprint(CLONE))
 run('dashboard-smoke',['node','tests/dashboard-smoke.js'],timeout=360)
finally:
 original_after=fingerprint(ROOT)
 write(OUT/'source-fingerprints-after.json',original_after)
 write(OUT/'clone-fingerprints-after.json',fingerprint(CLONE))
 summary['finished_at']=now();summary['original_sources_unchanged']=original_after==original_before
 summary['original_status_after']=git(ROOT,'status','--short');summary['clone_status_after']=git(CLONE,'status','--short')
 summary['failed_commands']=[r['name'] for r in summary['runs'] if r['exit_code']!=0]
 summary['command_count']=len(summary['runs'])
 summary['source_manifest_sha256']=hashlib.sha256((OUT/'source-fingerprints-before.json').read_bytes()).hexdigest()
 summary['verifier_sha256']=hashlib.sha256(Path(__file__).read_bytes()).hexdigest()
 write(OUT/'summary.json',summary)
 print(json.dumps({k:summary[k] for k in ['command_count','failed_commands','original_sources_unchanged','original_status_after','clone_status_after']},indent=2),flush=True)
