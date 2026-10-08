#!/usr/bin/env python3
"""Explicit short-lived agent phase report. Reissue only while actively working."""
import argparse, datetime, hashlib, json, os, pathlib, tempfile
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--agent',required=True); p.add_argument('--phase',required=True)
p.add_argument('--ttl',type=int,default=120)
a=p.parse_args(); root=pathlib.Path(__file__).resolve().parent.parent/'.agent-status'
root.mkdir(exist_ok=True)
r={'agent':a.agent[:80],'phase':a.phase[:160],'reported_at':datetime.datetime.now(datetime.timezone.utc).isoformat(),'ttl_seconds':max(1,min(300,a.ttl))}
fd,tmp=tempfile.mkstemp(dir=root,prefix='.tmp-')
with os.fdopen(fd,'w') as f: json.dump(r,f)
os.replace(tmp,root/(hashlib.sha256(a.agent.encode()).hexdigest()[:16]+'.json'))
print('Agent phase reported; expires after',r['ttl_seconds'],'seconds')
