#!/usr/bin/env python3
from pathlib import Path
import json, os, subprocess, sys, time, hashlib
OUT=Path(__file__).resolve().parent
GUARD=OUT/'patched/scripts/heavy-job-guard.sh'
ENV={**os.environ,'PHYSPROOF_HEAVY_LOCK_DIR':str(OUT/'independent-lock'),'PHYSPROOF_AGENT':'Codex bounded review'}

def run(cmd,label,timeout=10):
    start=time.monotonic()
    r=subprocess.run(cmd,env=ENV,cwd=OUT/'patched',capture_output=True,text=True,timeout=timeout)
    (OUT/(label+'.stdout')).write_text(r.stdout); (OUT/(label+'.stderr')).write_text(r.stderr)
    return {'command':cmd,'exit_code':r.returncode,'elapsed_seconds':time.monotonic()-start}

def command(label,code,timeout=1):
    return ['bash',str(GUARD),'--task','honesty-evidence-2026-10-31-'+label,'--workers','1','--timeout',str(timeout),'--wait-timeout','5','--receipt',str(OUT/(label+'-receipt.json')),'--',sys.executable,'-c',code]

# Same parent/sleeping-child marker structure as the original 474e failure.
marker=OUT/'original-descendant-marker.txt'
child=f'import time; from pathlib import Path; time.sleep(2); Path({str(marker)!r}).write_text("descendant survived wrapper timeout\\n")'
parent=f'import subprocess,sys,time; subprocess.Popen([sys.executable,"-c",{child!r}]); time.sleep(8)'
original=run(command('original',parent),'original')
time.sleep(2.2)
status=run(['bash',str(GUARD),'--status'],'original-status')
original.update({'descendant_survived':marker.exists(),'status_after':json.loads((OUT/'original-status.stdout').read_text()),'receipt':json.loads((OUT/'original-receipt.json').read_text())})

# Independent overlapping-job check, with child escaping the job session and ignoring TERM.
trace=OUT/'trace.jsonl'; child_pid=OUT/'child.pid'
child_code='\n'.join([
    'import os,signal,time,json',
    'from pathlib import Path',
    'os.setsid()',
    'signal.signal(signal.SIGTERM,signal.SIG_IGN)',
    f'Path({str(child_pid)!r}).write_text(str(os.getpid()))',
    'end=time.monotonic()+4',
    'while time.monotonic()<end:',
    f'    with open({str(trace)!r},"a") as f: f.write(json.dumps({{"actor":"first_child","time":time.monotonic()}})+"\\n")',
    '    time.sleep(0.03)',
])
parent_code=f'import subprocess,sys,time; subprocess.Popen([sys.executable,"-c",{child_code!r}]); time.sleep(8)'
first_cmd=command('overlap-first',parent_code)
with (OUT/'overlap-first.stdout').open('w') as fo,(OUT/'overlap-first.stderr').open('w') as fe:
    first=subprocess.Popen(first_cmd,env=ENV,cwd=OUT/'patched',stdout=fo,stderr=fe)
    try:
        deadline=time.monotonic()+3
        while not child_pid.exists() and time.monotonic()<deadline: time.sleep(.02)
        if not child_pid.exists(): raise RuntimeError('first child did not start')
        second_code='\n'.join([
            'import json,time,os',
            f'pid=int(open({str(child_pid)!r}).read())',
            'try:',
            '    os.kill(pid,0)',
            '    alive=True',
            'except ProcessLookupError: alive=False',
            f'with open({str(trace)!r},"a") as f: f.write(json.dumps({{"actor":"second_start","time":time.monotonic(),"first_child_exists":alive}})+"\\n")',
            'time.sleep(.5)',
        ])
        second=run(command('overlap-second',second_code,5),'overlap-second')
        first.wait(timeout=8)
    finally:
        if first.poll() is None:
            first.terminate(); first.wait(timeout=8)

time.sleep(1)
events=[json.loads(x) for x in trace.read_text().splitlines()]
second_start=next(x for x in events if x['actor']=='second_start')
overlap={'first_command':first_cmd,'first_exit_code':first.returncode,'second':second,'second_start':second_start,'child_events':sum(x['actor']=='first_child' for x in events),'events_after_second_start':[x for x in events if x['actor']=='first_child' and x['time']>=second_start['time']],'first_receipt':json.loads((OUT/'overlap-first-receipt.json').read_text()),'second_receipt':json.loads((OUT/'overlap-second-receipt.json').read_text())}
passed=(original['exit_code']==124 and not original['descendant_survived'] and original['status_after']['state']=='free' and first.returncode==124 and second['exit_code']==0 and not second_start['first_child_exists'] and not overlap['events_after_second_start'] and overlap['second_receipt']['contended_at_entry'])
result={'base_commit':'b5e8f4e233acba2e375b6e40d98f6714d1e9d1d9','proposed_patch_sha256':hashlib.sha256((OUT/'heavy-job-guard.patch').read_bytes()).hexdigest(),'guard_sha256':hashlib.sha256(GUARD.read_bytes()).hexdigest(),'passed':passed,'original_reproducer':original,'independent_session_escape_overlap':overlap,'scope':'Only proposed patched guard and synthetic processes/private lock under review directory; no actual shared lock or production job.'}
(OUT/'independent-controls.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps({'passed':passed,'original_returncode':original['exit_code'],'original_marker_absent':not marker.exists(),'escaped_child_exists_at_second_start':second_start['first_child_exists'],'overlap_events':len(overlap['events_after_second_start']),'second_contended':overlap['second_receipt']['contended_at_entry']},indent=2))
sys.exit(0 if passed else 1)
