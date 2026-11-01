"""Synthetic fixture mutation only. No real checker, build or network execution."""
from pathlib import Path
import importlib.util,json,os,tempfile
from unittest.mock import patch
root=Path(__file__).resolve().parents[4]
spec=importlib.util.spec_from_file_location('release_controls',root/'tests/test-validate-proof-release.py')
t=importlib.util.module_from_spec(spec);spec.loader.exec_module(t)
results=[]
for case, step, command in [
    ('control',None,None),
    ('other-export-file','paranoid',['lake','check','--paranoid','--from-export=not-the-retained-export.ndjson']),
    ('wrong-checker-entrypoint','paranoid',['/bin/echo','check','--paranoid','--from-export=selected.ndjson']),
    ('no-rebuild-command','rebuild',['echo','--offline','--no-cache','--unshare-all']),
    ('no-export-command','export',['echo','not-an-export'])]:
    with tempfile.TemporaryDirectory() as directory:
        f=t.Fixture(directory)
        with patch.dict(os.environ,{'PATH':str(f.bin)+':'+os.environ['PATH'],'LEAN_PATH':''}):
            f.initialize_evidence()
            if step:
                next(r for r in f.kernel['steps'] if r['name']==step)['command']=command
                f.save_kernel();f.refresh_review()
            result=t.v.validate(f.args)
            results.append({'case':case,'passed':result['passed'],'errors':result['errors'],'mutated_command':command})
print(json.dumps(results,indent=2))
