#!/usr/bin/env python3
from pathlib import Path
import hashlib, json, os, shutil, subprocess, sys, tempfile, time
OUT=Path(__file__).resolve().parent
ENV={**os.environ,'TMPDIR':str(OUT/'tmp'),'PHYSPROOF_HEAVY_LOCK_DIR':str(OUT/'status-lock'),'PHYSPROOF_AGENT':'Codex bounded proposed-fix control'}
results=[]

def run(label,cmd,cwd=None,expected=0,timeout=30):
    started=time.monotonic()
    r=subprocess.run(cmd,cwd=cwd or OUT,env=ENV,capture_output=True,text=True,timeout=timeout)
    (OUT/(label+'.stdout')).write_text(r.stdout); (OUT/(label+'.stderr')).write_text(r.stderr)
    result={'label':label,'command':cmd,'cwd':str(cwd or OUT),'exit_code':r.returncode,'expected_exit_code':expected,'passed':r.returncode==expected,'elapsed_seconds':round(time.monotonic()-started,3)}
    results.append(result)
    (OUT/(label+'.command.json')).write_text(json.dumps(result,indent=2)+'\n')
    if not result['passed']: raise AssertionError(f'{label}: {r.returncode}, expected {expected}\n{r.stderr}')
    return r

old_control='\n'.join([
    'import importlib.util,unittest',
    f'spec=importlib.util.spec_from_file_location("guard_tests",{str(OUT/"patched/tests/test-heavy-job-guard.py")!r})',
    'module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)',
    f'module.SCRIPT=module.Path({str(OUT/"original/scripts/heavy-job-guard.sh")!r})',
    'suite=unittest.TestSuite([module.HeavyJobGuardTests("test_direct_child_exit_status_is_not_stolen_by_descendant_reaper")])',
    'result=unittest.TextTestRunner(verbosity=2).run(suite)',
    'raise SystemExit(0 if result.wasSuccessful() else 1)',
])
old=run('old-interleaving-expected-failure',[sys.executable,'-c',old_control],expected=1)
assert '0 != 37' in old.stderr and 'Ran 1 test' in old.stderr
run('patched-owner-suite',[sys.executable,str(OUT/'patched/tests/test-heavy-job-guard.py'),'-v'],cwd=OUT/'patched')

script=OUT/'patched/scripts/heavy-job-guard.sh'
statuses={
    'success':('raise SystemExit(0)',0,'ok',False,None),
    'nonzero':('raise SystemExit(37)',37,'failed',False,None),
    'signal':('import os,signal; os.kill(os.getpid(),signal.SIGTERM)',143,'interrupted',False,'SIGTERM'),
    'timeout':('import time; time.sleep(8)',124,'timeout',True,None),
}
status_results={}
for label,(code,expected,status,timed_out,sig) in statuses.items():
    receipt=OUT/(label+'-receipt.json')
    cmd=['bash',str(script),'--task','honesty-evidence-2026-10-31-'+label,'--workers','1','--timeout','1','--wait-timeout','2','--receipt',str(receipt),'--',sys.executable,'-c',code]
    run('status-'+label,cmd,cwd=OUT/'patched',expected=expected)
    value=json.loads(receipt.read_text())
    assert (value['status'],value['exit_code'],value['timed_out'],value['signal'])==(status,expected,timed_out,sig),value
    status_results[label]={'status':value['status'],'exit_code':value['exit_code'],'timed_out':value['timed_out'],'signal':value['signal']}

with tempfile.TemporaryDirectory(prefix='patch-check-',dir=OUT/'tmp') as td:
    tree=Path(td)
    for relative in ('scripts/heavy-job-guard.sh','tests/test-heavy-job-guard.py'):
        target=tree/relative;target.parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(OUT/'original'/relative,target)
    run('patch-git-init',['git','init','--quiet'],cwd=tree)
    run('patch-git-add',['git','add','--','scripts/heavy-job-guard.sh','tests/test-heavy-job-guard.py'],cwd=tree)
    run('patch-apply-check',['git','apply','--check','--whitespace=error-all',str(OUT/'heavy-job-guard.patch')],cwd=tree)
    run('patch-apply',['git','apply','--whitespace=error-all',str(OUT/'heavy-job-guard.patch')],cwd=tree)
    run('patch-applied-diff-check',['git','diff','--check'],cwd=tree)
    applied={relative:hashlib.sha256((tree/relative).read_bytes()).hexdigest() for relative in ('scripts/heavy-job-guard.sh','tests/test-heavy-job-guard.py')}
    for relative in applied: assert (tree/relative).read_bytes()==(OUT/'patched'/relative).read_bytes()

report={'base_commit':'b5e8f4e233acba2e375b6e40d98f6714d1e9d1d9','passed':all(x['passed'] for x in results),'old_control':'Exact original helper with proc supplied and actual child exiting after poll/before generic reap; expected assertion 0 != 37 observed. Demonstrates why merely changing the monitor argument is insufficient.','patched_control':'Same deterministic actual-child regression passed inside owner suite; 5 pre-existing owner tests also passed.','status_results':status_results,'commands':results,'applied_source_sha256':applied,'patch_sha256':hashlib.sha256((OUT/'heavy-job-guard.patch').read_bytes()).hexdigest(),'scope':'Private extracted fixtures and synthetic process/lock controls only. Patch application checked in temporary private Git repository; that repository was removed after recording matching applied-source hashes. No production scripts, shared lock, registry or foreign checkout modified.'}
(OUT/'controls-receipt.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({'passed':report['passed'],'owner_tests_passed':6,'old_expected_failure_proved':True,'statuses':status_results,'patch_sha256':report['patch_sha256']},indent=2))
