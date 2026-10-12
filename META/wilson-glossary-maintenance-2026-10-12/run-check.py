import sys,subprocess,json,os,hashlib,datetime,pathlib
meta=pathlib.Path(__file__).resolve().parent
root=meta.parent.parent
label=sys.argv[1]; command=sys.argv[2:]
assert label and '/' not in label
assert os.environ.get('PHYSPROOF_SESSION_ID')=='948'
assert os.environ.get('SESSION_ID') is None
start=datetime.datetime.now(datetime.timezone.utc).isoformat()
r=subprocess.run(command,cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
(meta/(label+'.log')).write_bytes(r.stdout)
record={'command':command,'cwd':str(root),'started_at':start,'finished_at':datetime.datetime.now(datetime.timezone.utc).isoformat(),'exit':r.returncode,'log_sha256':hashlib.sha256(r.stdout).hexdigest(),'environment':{k:os.environ.get(k) for k in ['PHYSPROOF_AGENT','PHYSPROOF_INVESTIGATION_ID','PHYSPROOF_SESSION_ID','SESSION_ID']}}
(meta/(label+'.json')).write_text(json.dumps(record,indent=2)+'\n')
print(label+': exit '+str(r.returncode))
print(r.stdout.decode(errors='replace')[-5000:])
sys.exit(r.returncode)
