"""Synthetic retained-record mismatch only; no kernel/build/network execution."""
from pathlib import Path
import importlib.util,json,os,tempfile
from unittest.mock import patch
root=Path(__file__).resolve().parents[4]
spec=importlib.util.spec_from_file_location('release_controls',root/'tests/test-validate-proof-release.py')
t=importlib.util.module_from_spec(spec);spec.loader.exec_module(t)
with tempfile.TemporaryDirectory() as directory:
    f=t.Fixture(directory)
    with patch.dict(os.environ,{'PATH':str(f.bin)+':'+os.environ['PATH'],'LEAN_PATH':''}):
        f.initialize_evidence()
        before=t.v.validate(f.args)
        rows=t.records();rows[0]['meta']['lean']['githash']='2'*40
        f.write_export(rows);f.kernel['toolchain']['lean']['githash']='2'*40
        f.refresh_kernel();f.refresh_review()
        after=t.v.validate(f.args)
        print(json.dumps({'baseline_passed':before['passed'],'mutated_passed':after['passed'],'errors':after['errors'],
             'census_toolchain_identity':f.binding['toolchain']['lean'],
             'kernel_receipt_toolchain_identity':f.kernel['toolchain']['lean']},indent=2))
