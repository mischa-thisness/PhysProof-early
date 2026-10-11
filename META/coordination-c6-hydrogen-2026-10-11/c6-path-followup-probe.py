import ast
import hashlib
import importlib.util
import json
import os
import subprocess
import sys
import tempfile
from datetime import datetime, timezone
from pathlib import Path
sys.dont_write_bytecode = True
root = Path(__file__).resolve().parent / 'PhysProof'
parent = root.parent
spec = importlib.util.spec_from_file_location('c6_followup_unified', root / 'scripts/build-unified-validation.py')
u = importlib.util.module_from_spec(spec)
spec.loader.exec_module(u)
results = []

def snapshot(path):
    rows = {}
    for directory, dirs, files in os.walk(path, followlinks=False):
        for name in sorted(dirs + files):
            item = Path(directory) / name
            rel = str(item.relative_to(path))
            rows[rel] = ('link', os.readlink(item)) if item.is_symlink() else ('dir',) if item.is_dir() else ('file', hashlib.sha256(item.read_bytes()).hexdigest())
    return rows

with tempfile.TemporaryDirectory(prefix='c6-receipt-path-recheck-', dir=parent) as scratch:
    scratch = Path(scratch)
    def fixture(name):
        r = scratch / name
        r.mkdir()
        for rel, data in {'PhysProof/A.lean':'example : 1 = 1 := rfl\n', 'PhysProof.lean':'import PhysProof.A\n', 'lakefile.toml':'name="fixture"\n', 'lake-manifest.json':'{}\n', 'lean-toolchain':'leanprover/lean4:v4.30.0-rc1\n'}.items():
            p = r / rel
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(data)
        u.begin_build(r)
        simulated_build_ns = json.loads((r / u.CHECKPOINT).read_text())['created_ns'] + 1000000
        for rel, data in {'.last-build-output.target':'', '.last-build-output':'Build completed successfully\n', '.last-build-output.exit':'0'}.items():
            p = r / rel
            p.write_text(data)
            os.utime(p, ns=(simulated_build_ns, simulated_build_ns))
        return r
    def reject(name, r, destination):
        before = snapshot(scratch)
        try:
            u.record_build(r, destination)
        except ValueError as error:
            assert 'inside the checkout' in str(error), str(error)
            assert snapshot(scratch) == before, name + ' changed files'
            results.append({'case': name, 'rejected': True, 'error': str(error).replace(str(scratch), '<disposable>'), 'fixture_and_external_targets_unchanged': True})
        else:
            raise AssertionError(name + ' unexpectedly accepted')
    r = fixture('positive-relative')
    u.record_build(r, Path('META/run/build.json'))
    assert u.build_receipt(r, u.fingerprint(r))[2]
    results.append({'case':'relative_positive_control', 'reader_accepts_recorded_receipt':True})
    (r / 'META/run/lean-build.log').write_text('tampered\n')
    assert not u.build_receipt(r, u.fingerprint(r))[2]
    results.append({'case':'tampered_log_control', 'reader_rejects':True})
    r = fixture('index-parent-alias')
    external = scratch / 'outside-data'
    external.mkdir()
    (r / 'data').symlink_to(external, target_is_directory=True)
    reject('receipt_index_parent_symlink', r, Path('META/run/build.json'))
    r = fixture('git-metadata')
    reject('git_metadata_destination', r, Path('.git/run/build.json'))
    r = fixture('lock-parent-alias')
    external = scratch / 'outside-state'
    external.mkdir()
    (r / '.state/cache').symlink_to(external, target_is_directory=True)
    reject('lock_parent_symlink', r, Path('META/run/build.json'))
    r = fixture('positive-absolute')
    u.record_build(r, r / 'META/absolute/build.json')
    assert u.build_receipt(r, u.fingerprint(r))[2]
    results.append({'case':'absolute_in_checkout_positive_control', 'reader_accepts_recorded_receipt':True})
    for rel in ('META/../escape/build.json', 'META/.env/build.json', 'META/.env.local/build.json'):
        r = fixture('forbidden-' + str(len(results)))
        reject('forbidden_path_' + rel, r, Path(rel))
    for sidecar in ('.last-build-output.exit', '.last-build-output.target'):
        r = fixture('sidecar-' + str(len(results)))
        p = r / sidecar
        original = p.with_name(p.name + '.retained')
        p.rename(original)
        p.symlink_to(original)
        reject('sidecar_alias_' + sidecar, r, Path('META/run/build.json'))

source_paths = ['scripts/_input_fingerprint.py', 'scripts/build-progress-observatory.py', 'scripts/build-unified-validation.py', 'scripts/check-dashboard-freshness.py', 'scripts/dashboard-freshness/sandbox.py', 'tests/dashboard-freshness-check.py', 'tests/test-freshness-producer-keys.py', 'tests/test-progress-observatory.py', 'tests/test-unified-build-receipts.py', 'tests/test-unified-validation.py']
for rel in source_paths:
    ast.parse((root / rel).read_text(), filename=rel)
for rel in ('scripts/dashboard-freshness/manifest.json', 'data/progress-evidence.json'):
    json.loads((root / rel).read_text())
head = subprocess.run(['git', 'rev-parse', 'HEAD'], cwd=root, capture_output=True, text=True, check=True).stdout.strip()
report = {'reviewer':'Codex independent subagent protocol_review', 'reviewed_at_utc':datetime.now(timezone.utc).isoformat(), 'baseline_commit':head, 'source_state':'Uncommitted root-agent fix atop baseline; source hashes bind the reviewed bytes.', 'source_sha256':{rel:hashlib.sha256((root / rel).read_bytes()).hexdigest() for rel in source_paths}, 'finding_followup':{'id':'C6-RECEIPT-PATH-1', 'status':'resolved_by_reviewed_fix', 'assessment':'All configurable evidence paths, fixed receipt index and both locks, plus log sidecars, now use the reader path policy before opens or mkdir. Supported absolute in-checkout destinations convert to portable relative paths. The three original failures reject before any fixture or external-target changes. No additional actionable findings identified in the bounded re-review.'}, 'checks':results, 'syntax_checks':{'python_ast_parsed':len(source_paths), 'json_parsed':2}, 'probe_command':'PYTHONDONTWRITEBYTECODE=1 python3 ../c6-path-followup-probe.py', 'probe_script_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest(), 'harness_adjustment':'An initial probe stopped at the positive fixture because filesystem-assigned log mtimes preceded checkpoint created_ns. This successful run sets explicit synthetic wrapper sidecar/log mtimes to checkpoint + 1000000 ns; production code was not changed for the fixture.', 'limitations':['Synthetic receipt probes simulate local wrapper evidence and do not run Lean.', 'No full umbrella build, dashboard smoke, independent exact-commit replay, commit, integration or publication performed by this reviewer.', 'Cooperative filesystem policy is not a defense against a hostile process racing path replacement; no such broader guarantee is claimed.'], 'original_review_preserved':'c6-code-review.json'}
output = parent / 'c6-code-review-followup.json'
output.write_text(json.dumps(report, indent=2) + '\n')
print(json.dumps({'result':'PASS', 'probe_cases':len(results), 'python_ast_checks':len(source_paths), 'json_checks':2, 'head':head, 'followup':str(output), 'writer_sha256':report['source_sha256']['scripts/build-unified-validation.py'], 'tests_sha256':report['source_sha256']['tests/test-unified-build-receipts.py']}, indent=2))
