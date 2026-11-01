#!/usr/bin/env python3
from pathlib import Path
import ast, hashlib, json, os, signal, subprocess, sys, time
OUT=Path(__file__).resolve().parent
SCRIPT=OUT/'fixture/scripts/heavy-job-guard.sh'
ENV={**os.environ,'PHYSPROOF_HEAVY_LOCK_DIR':str(OUT/'status-private-lock'),'PHYSPROOF_AGENT':'Codex independent bounded review'}
commands=[]
def run(label,cmd,expected=0,env=None):
    start=time.monotonic()
    r=subprocess.run(cmd,env=env or ENV,cwd=OUT/'fixture',capture_output=True,text=True,timeout=10)
    (OUT/(label+'.stdout')).write_text(r.stdout);(OUT/(label+'.stderr')).write_text(r.stderr)
    commands.append({'label':label,'command':cmd,'exit_code':r.returncode,'expected':expected,'elapsed_seconds':round(time.monotonic()-start,3)})
    assert r.returncode==expected,(label,r.returncode,r.stderr)
    return r

def command(label,code,wait=2):
    return ['bash',str(SCRIPT),'--task','honesty-evidence-2026-10-31-'+label,'--workers','1','--timeout','1','--wait-timeout',str(wait),'--receipt',str(OUT/(label+'-receipt.json')),'--',sys.executable,'-c',code]

statuses={}
for label,code,expected,status,sig in [('direct-zero','raise SystemExit(0)',0,'ok',None),('direct-37','raise SystemExit(37)',37,'failed',None),('direct-signal','import os,signal;os.kill(os.getpid(),signal.SIGTERM)',143,'interrupted','SIGTERM'),('direct-timeout','import time;time.sleep(8)',124,'timeout',None)]:
    run(label,command(label,code),expected)
    receipt=json.loads((OUT/(label+'-receipt.json')).read_text())
    assert (receipt['status'],receipt['signal'],receipt['cleanup_complete'],receipt['residual_pids'])==(status,sig,True,[]),receipt
    statuses[label]={k:receipt[k] for k in ('exit_code','status','signal','cleanup_complete','residual_pids','subreaper_enabled','proc_discovery_errors')}

# Actual direct-child exit after an initial poll. None must not reap it; proc
# must route its exit status into returncode rather than discard wait_status.
body=SCRIPT.read_text().split('"$@" <<\'PY\'\n',1)[1].rsplit('\nPY',1)[0]
node=next(n for n in ast.parse(body).body if isinstance(n,ast.FunctionDef) and n.name=='reap_available_children')
ns={'os':os};exec(compile(ast.Module(body=[node],type_ignores=[]),str(SCRIPT),'exec'),ns)
reap=ns['reap_available_children']; interleavings=[]
for code,wanted in [('os._exit(37)',37),('os.kill(os.getpid(),15)',-15)]:
    rd,wr=os.pipe();p=subprocess.Popen([sys.executable,'-c',f'import os;os.read({rd},1);{code}'],pass_fds=(rd,));os.close(rd)
    try:
        before=p.poll();assert before is None
        os.write(wr,b'x');os.close(wr);wr=None
        deadline=time.monotonic()+2
        while time.monotonic()<deadline:
            if Path(f'/proc/{p.pid}/stat').read_text().rsplit(')',1)[1].split()[0]=='Z':break
            time.sleep(.001)
        else:raise AssertionError('controlled child did not exit')
        none_result=reap(None);assert none_result is None and p.returncode is None
        result=reap(p);after=p.poll();assert result==after==wanted,(result,after,wanted)
        interleavings.append({'initial_poll':before,'reap_none':none_result,'expected':wanted,'reap_proc':result,'subsequent_poll':after})
    finally:
        if wr is not None:os.close(wr)
        if p.poll() is None:p.kill()
        p.wait(timeout=3)

# Seed an explicit known residual in this private holder file, then separately
# exercise residual-PID and PGID-only gates. This tests admission gating, not
# an artificial claim to have reproduced an unkillable process.
lock=OUT/'residual-private-lock';lock.mkdir()
env={**ENV,'PHYSPROOF_HEAVY_LOCK_DIR':str(lock)}
holder=lock/'heavy-job.holder.json';residual=[]
for mode in ('pid','pgid'):
    sleeper=subprocess.Popen([sys.executable,'-c','import time;time.sleep(10)'],start_new_session=True)
    marker=OUT/(mode+'-must-not-start.txt')
    try:
        data={'task':'synthetic-known-residual','state':'residual_descendants','pid':0,'job_pgid':sleeper.pid if mode=='pgid' else None,'residual_pids':[sleeper.pid] if mode=='pid' else []}
        holder.write_text(json.dumps(data)+'\n')
        busy=run(mode+'-residual-status',['bash',str(SCRIPT),'--status'],env=env)
        assert json.loads(busy.stdout)['state']=='busy_residual'
        code=f'from pathlib import Path;Path({str(marker)!r}).write_text("started")'
        run(mode+'-residual-blocked',command(mode+'-residual-blocked',code,1),125,env)
        rec=json.loads((OUT/(mode+'-residual-blocked-receipt.json')).read_text())
        assert rec['status']=='queue_timeout' and rec['started_at'] is None and not marker.exists()
        sleeper.terminate();sleeper.wait(timeout=3)
        free=run(mode+'-residual-ended-status',['bash',str(SCRIPT),'--status'],env=env)
        assert json.loads(free.stdout)['state']=='free'
        run(mode+'-residual-released',command(mode+'-residual-released',code,1),env=env)
        assert marker.exists()
        residual.append({'mode':mode,'status_while_alive':'busy_residual','blocked_exit':125,'command_not_started_while_residual_alive':True,'status_after_exit':'free','later_job_started':True})
    finally:
        if sleeper.poll() is None:sleeper.kill();sleeper.wait(timeout=3)

report={'reviewed_commit':'eec1b41d584939991471d2bfcc40d119d7af1134','script_sha256':hashlib.sha256(SCRIPT.read_bytes()).hexdigest(),'passed':True,'direct_statuses':statuses,'actual_child_interleavings':interleavings,'known_residual_gating':residual,'commands':commands,'scope':'Exact extracted source and synthetic private processes/locks only. Residual gating uses seeded known-live-PID/PGID records; no unkillable cleanup failure or unsupported-platform behavior is claimed.'}
(OUT/'status-residual-controls.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({'passed':True,'direct_statuses':statuses,'actual_child_interleavings':interleavings,'known_residual_gating':residual},indent=2))
