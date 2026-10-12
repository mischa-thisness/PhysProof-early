"""Run existing smoke against the fully built private bundle, owning its server."""
import os,subprocess,time,urllib.request,signal
from pathlib import Path
root=Path(__file__).resolve().parents[2];meta=Path(__file__).resolve().parent
with (meta/'standard-build-server.log').open('wb') as log:
 p=subprocess.Popen(['node','node_modules/wrangler/bin/wrangler.js','dev','--port','18848','--inspector-port','0'],cwd=root/'dashboard',stdout=log,stderr=subprocess.STDOUT,start_new_session=True)
 try:
  for i in range(120):
   assert p.poll() is None,'Owned server exited'
   try:
    with urllib.request.urlopen('http://127.0.0.1:18848/live',timeout=1) as r:
     if r.status==200:break
   except Exception:time.sleep(.25)
  else:raise RuntimeError('Owned server did not become ready')
  r=subprocess.run(['node','tests/dashboard-smoke.js','--skip-server','--url','http://127.0.0.1:18848'],cwd=root)
  raise SystemExit(r.returncode)
 finally:
  os.killpg(p.pid,signal.SIGTERM)
  try:p.wait(timeout=10)
  except subprocess.TimeoutExpired:os.killpg(p.pid,signal.SIGKILL);p.wait()
