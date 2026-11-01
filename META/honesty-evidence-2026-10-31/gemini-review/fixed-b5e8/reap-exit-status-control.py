#!/usr/bin/env python3
"""Deterministic scheduling control of the exact guard reaper, not an end-to-end frequency claim."""
from pathlib import Path
import ast, hashlib, json, os, subprocess, sys, time
out=Path(__file__).resolve().parent
script=out/'fixture/scripts/heavy-job-guard.sh'
text=script.read_text(); body=text.split("\"$@\" <<'PY'\n",1)[1].rsplit('\nPY',1)[0]
tree=ast.parse(body)
node=next(n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name=='reap_available_children')
namespace={'os':os}
exec(compile(ast.Module(body=[node],type_ignores=[]),str(script),'exec'),namespace)
read_fd,write_fd=os.pipe()
proc=subprocess.Popen([sys.executable,'-c',f'import os; os.read({read_fd},1); os._exit(37)'],pass_fds=(read_fd,))
os.close(read_fd)
initial=proc.poll()
os.write(write_fd,b'x'); os.close(write_fd)
# Child exit between the outer proc.poll() and reap_available_children(None)
# is a legal scheduler interleaving in the unmodified monitor loop.
deadline=time.monotonic()+2
while time.monotonic()<deadline:
    p=Path(f'/proc/{proc.pid}/stat')
    if p.exists() and p.read_text().rsplit(')',1)[1].split()[0]=='Z': break
    time.sleep(.001)
namespace['reap_available_children'](None)
after=proc.poll()
r={'reviewed_commit':'b5e8f4e233acba2e375b6e40d98f6714d1e9d1d9','guard_sha256':hashlib.sha256(script.read_bytes()).hexdigest(),'exact_function':'reap_available_children','requested_child_exit_code':37,'outer_poll_before_child_exit':initial,'poll_after_exact_reaper_call':after,'failure_status_lost':initial is None and after==0,'scope':'Deterministic function-level scheduler interleaving using exact extracted reaper and actual Popen child; not a measured production race frequency. No production files, actual shared lock, or foreign checkout touched.'}
(out/'reap-exit-status-control.json').write_text(json.dumps(r,indent=2)+'\n')
print(json.dumps(r,indent=2))
