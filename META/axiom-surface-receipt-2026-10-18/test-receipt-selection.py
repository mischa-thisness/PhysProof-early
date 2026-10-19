"""Exercise explicit selection without weakening source/log verification."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
OUT = Path(__file__).resolve().parent
SCRATCH = OUT / 'scratch'
SCRATCH.mkdir(exist_ok=True)
DEFAULT = 'META/validation-batch-publication-2026-10-13/full-build-final.json'
CURRENT = 'META/current/full-build.json'


def digest(data):
    return hashlib.sha256(data).hexdigest()


with tempfile.TemporaryDirectory(dir=SCRATCH, prefix='selection-') as tmp:
    root = Path(tmp)
    (root / 'scripts').mkdir()
    (root / 'dashboard/src/lib').mkdir(parents=True)
    shutil.copy2(ROOT / 'scripts/build-surface-receipt.mjs', root / 'scripts')
    inputs = {
        'PhysProof.lean': b'import PhysProof.Example\n',
        'PhysProof/Example.lean': b'def exampleValue : Nat := 1\n',
        'lakefile.toml': b'name = "fixture"\n',
        'lake-manifest.json': b'{}\n',
        'lean-toolchain': b'fixture-toolchain\n',
    }
    log = b'Build completed successfully (2 jobs).\n'
    for name, data in {**inputs, 'META/current/build.log': log}.items():
        p = root / name
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(data)
    receipt = {
        'schema_version': 1, 'revision': 'a' * 40, 'exit_code': 0,
        'checked_at': '2026-10-19T01:00:00Z', 'scope': 'Fixture, not repository proof.',
        'inputs': {name: digest(data) for name, data in inputs.items()},
        'log': 'META/current/build.log', 'log_sha256': digest(log), 'jobs': 2,
    }
    for name in (CURRENT, DEFAULT):
        p = root / name
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(json.dumps(receipt))
    cases = [
        ('default', [], None, True, DEFAULT),
        ('explicit', ['--receipt', CURRENT], None, True, CURRENT),
        ('environment', [], CURRENT, True, CURRENT),
        ('explicit_precedence', ['--receipt', CURRENT], 'META/missing.json', True, CURRENT),
        ('invalid_explicit_no_fallback', ['--receipt', 'META/missing.json'], CURRENT, False, None),
        ('invalid_environment_no_fallback', [], 'META/missing.json', False, None),
        ('empty_environment', [], '', False, None),
        ('empty_explicit', ['--receipt', ''], None, False, None),
        ('missing_argument', ['--receipt'], None, False, None),
        ('flag_as_argument', ['--receipt', '--check'], None, False, None),
        ('duplicate', ['--receipt', CURRENT, '--receipt', CURRENT], None, False, None),
        ('unknown_option', ['--recepit', CURRENT], None, False, None),
        ('parent_escape', ['--receipt', '../outside.json'], None, False, None),
        ('absolute_path', ['--receipt', str(root / CURRENT)], None, False, None),
    ]
    results = []
    for name, args, override, expected, selected in cases:
        env = os.environ.copy()
        env.pop('PHYSPROOF_SURFACE_RECEIPT', None)
        if override is not None:
            env['PHYSPROOF_SURFACE_RECEIPT'] = override
        generated = root / 'dashboard/src/lib/surface-receipt.js'
        generated.unlink(missing_ok=True)
        run = subprocess.run(['node', 'scripts/build-surface-receipt.mjs', *args, '--check'],
                             cwd=root, env=env, capture_output=True, text=True)
        data = json.loads(run.stdout)
        assert data['verified'] == expected, (name, data)
        assert run.returncode == (0 if expected else 1), (name, run)
        assert not generated.exists(), name
        if selected:
            assert data['receipt'].endswith(selected), (name, data)
            build = subprocess.run(['node', 'scripts/build-surface-receipt.mjs', *args],
                                   cwd=root, env=env, capture_output=True, text=True)
            assert build.returncode == 0, (name, build)
            exported = json.loads(generated.read_text().split(
                'export const SURFACE_RECEIPT = ', 1)[1].rstrip(' ;\n'))
            assert exported == data, (name, exported, data)
        results.append({'case': name, 'verified': data['verified'], 'exit': run.returncode,
                        'pass': True})
    # The selected receipt still fails after a real input is changed.
    (root / 'PhysProof/Example.lean').write_text('def exampleValue : Nat := 2\n')
    env = os.environ.copy()
    env['PHYSPROOF_SURFACE_RECEIPT'] = CURRENT
    run = subprocess.run(['node', 'scripts/build-surface-receipt.mjs', '--check'],
                         cwd=root, env=env, capture_output=True, text=True)
    data = json.loads(run.stdout)
    assert run.returncode == 1 and not data['verified']
    assert 'Input hash mismatch' in data['scope']
    results.append({'case': 'selected_receipt_rejects_changed_input', 'verified': False,
                    'exit': 1, 'pass': True})

(OUT / 'selection-results.json').write_text(json.dumps({'passed': len(results),
    'results': results}, indent=2) + '\n')
print(f'{len(results)} receipt selection checks passed')
