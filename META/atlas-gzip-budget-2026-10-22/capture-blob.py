from pathlib import Path
import gzip,runpy,sys,os,json,hashlib
m=Path(__file__).resolve().parent
root=Path('/home/mischa/.codex/worktrees/axiom-main-release/PhysProof')
os.environ['PHYSPROOF_ROOT']=str(root)
original=gzip.compress
captured=[]
def capture(data,*a,**kw):
 gz=original(data,*a,**kw)
 p=m/'scratch/original-atlas.bin';p.write_bytes(data)
 captured.append({'bytes':len(data),'sha256':hashlib.sha256(data).hexdigest(),'gzip_bytes':len(gz),'gzip_sha256':hashlib.sha256(gz).hexdigest(),'kwargs':kw})
 (m/'capture.json').write_text(json.dumps(captured,indent=2)+'\n')
 return gz
gzip.compress=capture
sys.argv=[str(root/'scripts/build-proof-atlas.py'),'--out',str(m/'scratch/original-atlas'),'--force','--summary']
runpy.run_path(str(root/'scripts/build-proof-atlas.py'),run_name='__main__')
