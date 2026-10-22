"""Bind the unchanged checked source to its local wrapper-build evidence."""
from pathlib import Path
import datetime
import gzip
import hashlib
import json
import subprocess

ROOT = Path(__file__).resolve().parents[2]
META = Path(__file__).resolve().parent
SOURCE = '491b44b428802080a61aa4027ab18a363c8c1bbf'
BASE = '85c4d81a79765e098c7f06a4ebec0b32e4982553'
MODULE = 'PhysProof/Physics/QFT/FreeField/PoincareActionLaw.lean'


def git(*args):
    return subprocess.check_output(['git', *args], cwd=ROOT)


def sha(data):
    return hashlib.sha256(data).hexdigest()


data = (ROOT / MODULE).read_bytes()
assert data == git('show', SOURCE + ':' + MODULE)
inputs = {}
for name in git('ls-files', '*.lean', 'lean-toolchain', 'lake-manifest.json').decode().splitlines():
    if name.startswith('PhysProof/') or name in (
            'PhysProof.lean', 'lakefile.lean', 'lean-toolchain', 'lake-manifest.json'):
        content = (ROOT / name).read_bytes()
        assert content == git('show', SOURCE + ':' + name)
        inputs[name] = sha(content)
(META / 'input-hashes.json').write_text(json.dumps(inputs, indent=2, sort_keys=True) + '\n')
log = (META / 'build01.log').read_bytes()
assert int((META / 'build01.log.exit').read_text()) == 0
assert b'Build completed successfully (8304 jobs).' in log
assert b'warning: PhysProof/Physics/QFT/FreeField/PoincareActionLaw.lean' not in log
assert b'error: PhysProof/Physics/QFT/FreeField/PoincareActionLaw.lean' not in log
archive = META / 'build01.log.gz'
archive.write_bytes(gzip.compress(log, mtime=0))
receipt = {
    'source_commit': SOURCE, 'base_commit': BASE,
    'recorded_utc': datetime.datetime.now(datetime.timezone.utc).isoformat(),
    'source_file': MODULE, 'source_sha256': sha(data),
    'source_signature': git('log', '-1', '--format=%G?', SOURCE).decode().strip(),
    'input_count': len(inputs),
    'input_manifest_sha256': sha((META / 'input-hashes.json').read_bytes()),
    'toolchain': (ROOT / 'lean-toolchain').read_text().strip(),
    'command': "env -u PHYSPROOF_SESSION_ID PHYSPROOF_AGENT='Codex Poincare action worker' "
               "PHYSPROOF_INVESTIGATION_ID=poincare-test-function-action-2026-10-21 "
               "LAKE_NO_EMIT=1 bash scripts/lake-build.sh "
               "PhysProof.Physics.QFT.FreeField.PoincareActionLaw",
    'target': (META / 'build01.log.target').read_text(),
    'exit': 0, 'jobs': 8304, 'log_sha256': sha(log),
    'archive': archive.name, 'archive_sha256': sha(archive.read_bytes()),
    'pure_kernel_guards': [line.split(' ', 1)[1] for line in data.decode().splitlines()
                           if line.startswith('assert_pure_kernel ')],
    'headline_closure': ['propext', 'Classical.choice', 'Quot.sound'],
    'module_warnings': 0,
    'scope': 'Local targeted wrapper build using a private inherited dependency cache; '
             'not a full integration build or independent clean kernel replay.'
}
(META / 'build-receipt.json').write_text(json.dumps(receipt, indent=2) + '\n')
scan = META / 'scan-source' / MODULE
scan.parent.mkdir(parents=True, exist_ok=True)
scan.write_bytes(data)
runs = []
for script in ['detect-conditional-form.py', 'detect-axiom-discharge.py',
               'detect-exfalso-vacuous.py', 'detect-degenerate-witness.py']:
    process = subprocess.run(['python3', 'scripts/' + script, '--root',
                              str((META / 'scan-source').relative_to(ROOT)), '--json'],
                             cwd=ROOT, capture_output=True, text=True)
    output = META / (script.removesuffix('.py') + '.json')
    output.write_text(process.stdout)
    (META / (script.removesuffix('.py') + '.stderr')).write_text(process.stderr)
    runs.append({'script': script, 'exit': process.returncode,
                 'output': output.name, 'sha256': sha(process.stdout.encode())})
(META / 'scan-receipt.json').write_text(json.dumps({
    'source_sha256': sha(data), 'runs': runs,
    'scope': 'Standalone exact-source corpus scans, not global project coverage; '
             'no canonical reports were regenerated.'}, indent=2) + '\n')
print(json.dumps({'source': SOURCE, 'inputs': len(inputs), 'guards': len(receipt['pure_kernel_guards']),
                  'jobs': receipt['jobs'], 'source_sha256': sha(data)}, indent=2))
