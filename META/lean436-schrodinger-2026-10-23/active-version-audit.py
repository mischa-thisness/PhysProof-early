#!/usr/bin/env python3
"""Read-only snapshot of the reviewed migration tooling; writes one new owned receipt.

This records static review/syntax evidence, not a build, replay or certificate.
Run with an explicit comparison checkout and a new output path in this directory.
"""
import argparse
import ast
import datetime
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import tomllib


def sha(data):
    return hashlib.sha256(data).hexdigest()


def git(root, *args):
    return subprocess.check_output(['git', *args], cwd=root).decode().strip()


ap = argparse.ArgumentParser(description=__doc__)
ap.add_argument('--root', type=Path, required=True)
ap.add_argument('--output', type=Path, required=True)
args = ap.parse_args()
root, output = args.root.resolve(), args.output.resolve()
assert output.parent == Path(__file__).resolve().parent
assert not output.exists()
start = datetime.datetime.now(datetime.timezone.utc).isoformat()
head = git(root, 'rev-parse', 'HEAD')
paths = '''lean-toolchain
lakefile.toml
lake-manifest.json
.build.yml
Makefile
README.md
docs/REPRODUCIBILITY.md
docs/AUDIT-PROTOCOL.md
docs/GOTCHAS.md
docs/EFFORT-PROTOCOL.md
docs/MATHLIB-BLOCKERS-REPORT.md
docs/ARC-289-299-RETROSPECTIVE.md
verification/selected-theorems.json
scripts/verify-checkout.py
scripts/verify-kernels.py
scripts/lake-build.sh
scripts/build-status.py
scripts/envcheck.sh
scripts/EnvcheckCoverage.lean
scripts/lean4checker-revision
scripts/compiler-trust-scan.py
scripts/detect-kernel-trust-extension.py
scripts/brute-prove.py
tests/coordination/lean/lean-toolchain
tests/lean436-envcheck-regression.py
tests/lean436-trust-scan.py
tests/test-verify-kernels.py
tests/envcheck-wrapper-regression.sh
tests/test-freshness-producer-keys.py
tests/test-progress-observatory.py
tests/test-unified-build-receipts.py'''.splitlines()
payload = {p: (root / p).read_bytes() for p in paths}
before = {p: sha(b) for p, b in payload.items()}
assert all(sha(subprocess.check_output(['git', 'show', head + ':' + p], cwd=root)) == before[p]
           for p in paths), 'An audited input is dirty'
initial_observed_head = '098e3959af015a4c1dae567c4226cd6eb08b82e7'
assert all(sha(subprocess.check_output(['git', 'show', initial_observed_head + ':' + p], cwd=root)) == before[p]
           for p in paths), 'Audited bytes changed since manual review began'
config = tomllib.loads(payload['lakefile.toml'].decode())
manifest = json.loads(payload['lake-manifest.json'])
selected = json.loads(payload['verification/selected-theorems.json'])
assert payload['lean-toolchain'].decode().strip() == 'leanprover/lean4:v4.36.0-rc1'
assert payload['tests/coordination/lean/lean-toolchain'] == payload['lean-toolchain']
requirements = {p['name']: p for p in config['require']}
assert requirements['mathlib']['rev'] == 'v4.36.0-rc1'
assert requirements['quantumInfo']['rev'] == 'abd2e3686654ea4790e44209f53e0404e7414c1e'
assert requirements['quantumInfo']['git'] == 'https://git.sr.ht/~thisness-us/Lean-QuantumInfo'
assert len(selected['modules']) == len(selected['theorems']) == 4
packages = []
for p in manifest['packages']:
    d = root / manifest['packagesDir'] / p['name']
    assert Path(git(d, 'rev-parse', '--show-toplevel')).resolve() == d.resolve()
    row = {k: p.get(k) for k in ('name', 'url', 'rev', 'inputRev')}
    row.update(actual_rev=git(d, 'rev-parse', 'HEAD'), tree=git(d, 'rev-parse', 'HEAD^{tree}'),
               status=git(d, 'status', '--porcelain'))
    assert row['actual_rev'] == p['rev'] and not row['status']
    packages.append(row)
assert len(packages) == 10
assert next(p for p in packages if p['name'] == 'mathlib')['rev'] == '625d8914199bc567cca9b91f90e8e5afafa5ae51'
syntax = []
for p, b in payload.items():
    if p.endswith('.py'):
        ast.parse(b.decode(), filename=p)
        syntax.append({'path': p, 'method': 'ast.parse, no execution', 'passed': True})
    elif p.endswith('.sh'):
        r = subprocess.run(['bash', '-n', str(root / p)], capture_output=True, text=True)
        assert r.returncode == 0, (p, r.stderr)
        syntax.append({'path': p, 'method': 'bash -n', 'passed': True})
toolchain = Path('/home/mischa/.elan/toolchains/leanprover--lean4---v4.36.0-rc1')
binaries = {}
for name in ('lean', 'lake', 'leanexport', 'leanchecker', 'leanchecker-paranoid', 'lean4lean', 'nanoda_bin', 'con-leche', 'con-ron'):
    p = toolchain / 'bin' / name
    assert p.is_file() and os.access(p, os.X_OK)
    binaries[name] = {'path': str(p), 'sha256': sha(p.read_bytes())}
version = subprocess.check_output([str(toolchain / 'bin/lean'), '--version'], cwd=root, text=True).strip()
assert '4.36.0-rc1' in version and 'c9afcddf514a6772bd4d649f7cfc04eff0b9f15e' in version
upstream = {}
for p in ('src/lean/LeanChecker.lean', 'src/lean/Lean/Replay.lean', 'src/lean/lake/Lake/CLI/Check.lean'):
    upstream[p] = sha((toolchain / p).read_bytes())
known_old = {
    'docs/ARC-289-299-RETROSPECTIVE.md': 'dated retrospective',
    'docs/GOTCHAS.md': 'explicit historical inventory or named session anecdote',
    'docs/EFFORT-PROTOCOL.md': 'historical sorry-diagnostic parsing example',
    'docs/MATHLIB-BLOCKERS-REPORT.md': 'explicit Historical Reference; session-234 snapshot body intentionally retained',
    'scripts/brute-prove.py': 'historical diagnostic parsing comment',
    'tests/test-freshness-producer-keys.py': 'test fixture, not active toolchain',
    'tests/test-progress-observatory.py': 'test fixture, not active toolchain',
    'tests/test-unified-build-receipts.py': 'test fixture, not active toolchain',
    'tests/test-verify-kernels.py': 'intentional toolchain-mismatch negative control',
}
scan_paths = git(root, 'ls-files', 'scripts', 'tests', 'docs', '.agents', 'README.md',
                 'AGENTS.md', 'AUTONOMY.md', 'DIRECTIVES.md', 'PROTOCOLS.md',
                 '.build.yml', 'lean-toolchain', 'lakefile.toml').splitlines()
scan_inputs, old_references = {}, []
for p in scan_paths:
    if p.startswith(('docs/generated/', 'docs/archive/', 'docs/audit-archive/', 'docs/milestones/')):
        continue
    if Path(p).suffix not in ('.py', '.sh', '.md', '.toml', '.yml', '.yaml') and Path(p).name != 'lean-toolchain':
        continue
    b = (root / p).read_bytes()
    scan_inputs[p] = sha(b)
    for line, text in enumerate(b.decode().splitlines(), 1):
        if re.search(r'4\.3[0-5](?:\D|$)|c5b75059', text):
            assert p in known_old, ('Unreviewed older-version reference', p, line, text)
            old_references.append({'path': p, 'line': line, 'text': text,
                                   'classification': known_old[p]})
after = {p: sha((root / p).read_bytes()) for p in paths}
assert before == after
assert all(sha((root / p).read_bytes()) == digest for p, digest in scan_inputs.items())
assert git(root, 'rev-parse', 'HEAD') == head
receipt = {
    'schema_version': 1,
    'status': 'Static active-version/tooling audit complete; no active blocker found in the reviewed scope',
    'reviewer': 'Codex upgrade_surface independent worker',
    'root': str(root), 'initial_manual_review_head': initial_observed_head,
    'snapshot_head': head, 'snapshot_tree': git(root, 'rev-parse', 'HEAD^{tree}'),
    'started_at': start, 'finished_at': datetime.datetime.now(datetime.timezone.utc).isoformat(),
    'audited_inputs': before, 'audited_inputs_unchanged_since_initial_review_and_committed_at_snapshot': True,
    'tracked_dirty_paths_outside_audit': git(root, 'diff', '--name-only').splitlines(),
    'pins': {'toolchain': payload['lean-toolchain'].decode().strip(), 'requirements': requirements},
    'dependency_checkouts': packages, 'selected_manifest': selected,
    'installed_lean_version': version, 'installed_binary_identities': binaries,
    'installed_upstream_interface_sources': upstream, 'syntax_checks': syntax,
    'version_search': {'scope': 'Tracked scripts/tests/current docs/.agents and named root manuals/config; source text extensions only',
                       'excluded': ['generated reports, databases and dashboard output', 'docs/generated', 'docs/archive', 'docs/audit-archive', 'docs/milestones', 'Papers'],
                       'input_hashes': scan_inputs, 'older_references': old_references},
    'findings': [],
    'manual_findings': 'See active-version-audit.md for line references and verification-scope distinctions.',
    'limitations': [
        'No root writes, generator, Lean build, test suite, ordinary replay or kernel verification was run by this audit.',
        'Only lean --version, syntax parsers and read-only Git/filesystem inspections executed; executable presence is not checker acceptance.',
        'The root checkout had unrelated active proof edits; this binds only the listed committed audit inputs, not a clean whole-project checkout.',
        'No remote CI execution, canonical integration, deployment or public readback is established.',
        'Historical and generated narrative output was not globally rewritten or recertified.',
    ],
}
with output.open('x') as f:
    json.dump(receipt, f, indent=2)
    f.write('\n')
print(json.dumps({'output': str(output), 'head': head, 'audit_inputs': len(paths),
                  'version_search_inputs': len(scan_inputs), 'historical_or_fixture_references': len(old_references),
                  'syntax_checks': len(syntax), 'dependencies': len(packages), 'findings': []}))
