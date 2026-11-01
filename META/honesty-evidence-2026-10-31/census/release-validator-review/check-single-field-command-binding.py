"""Post-fix synthetic controls preserve the producer's genuine argv template."""
from pathlib import Path
import hashlib,importlib.util,json,os,tempfile
from unittest.mock import patch
root=Path(__file__).resolve().parents[4]
spec=importlib.util.spec_from_file_location('release_controls',root/'tests/test-validate-proof-release.py')
t=importlib.util.module_from_spec(spec);spec.loader.exec_module(t)
results=[]
for case in ('control','only-export-filename','only-selected-theorem'):
    with tempfile.TemporaryDirectory() as directory:
        f=t.Fixture(directory)
        with patch.dict(os.environ,{'PATH':str(f.bin)+':'+os.environ['PATH'],'LEAN_PATH':''}):
            f.initialize_evidence()
            if case=='only-export-filename':
                row=next(r for r in f.kernel['steps'] if r['name']=='paranoid')
                original=row['command'][3].split('=',1)[1]
                row['command'][3]='--from-export='+str(Path(original).with_name('wrong.ndjson'))
            if case=='only-selected-theorem':
                row=next(r for r in f.kernel['steps'] if r['name']=='export')
                row['command'][-1]='PhysProof.Fixture.another'
            f.save_kernel();f.refresh_review()
            result=t.v.validate(f.args)
            results.append({'case':case,'passed':result['passed'],'errors':result['errors']})
print(json.dumps({'validator_sha256':hashlib.sha256((root/'scripts/validate-proof-release.py').read_bytes()).hexdigest(),
                  'tests_sha256':hashlib.sha256((root/'tests/test-validate-proof-release.py').read_bytes()).hexdigest(),
                  'results':results},indent=2))
