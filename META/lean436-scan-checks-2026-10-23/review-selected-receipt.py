#!/usr/bin/env python3
"""Read-only audit of the retained e403 selected certificate; write only a compact index."""
import datetime
import hashlib
import json
import os
from pathlib import Path
import subprocess

HERE = Path(__file__).resolve().parent
EXTERNAL = Path('/home/mischa/.codex/verification/lean436-selected-e4036e6-2026-10-24')
SOURCE = Path('/home/mischa/.codex/worktrees/lean436-selected-cert/PhysProof')
PREFIX = Path('/home/mischa/.elan/toolchains/leanprover--lean4---v4.36.0-rc1')
EXPECTED = 'fd501d23d4bcadec327d6489c04f4ff8dca676a77a4b1430d54c57980747609e'


def require(value, message):
    if not value:
        raise RuntimeError(message)


def sha(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def git(path, *args):
    return subprocess.check_output(['git', *args], cwd=path, text=True).strip()


def matches(path, value):
    if isinstance(value, dict):
        return path.is_symlink() and os.readlink(path) == value['symlink']
    return (not path.exists()) if value is None else path.is_file() and sha(path) == value


def main():
    receipt_path = EXTERNAL / 'receipt.json'
    require(sha(receipt_path) == EXPECTED, 'receipt hash')
    r = json.loads(receipt_path.read_text())
    require(r['passed'] is True and not r['errors'] and r['inputs_unchanged'] is True,
            'successful immutable-input verdict')
    require(r['commit_bound'] is True and r['initial_status'] == '', 'clean commit binding')
    require(r['source_before']['commit'] == 'e4036e68416bb19ebc35301af2ab526afba8c4c0', 'source commit')
    expected_checkers = {'Lean paranoid', 'lean4lean', 'nanoda', 'con-leche', 'con-ron', 'Lean default'}
    require(set(r['required_checkers']) == expected_checkers, 'checker coverage')
    require(r['checker_acceptance'] == {name: True for name in expected_checkers}, 'checker acceptance')
    require([s['name'] for s in r['steps']] == ['rebuild', 'export', 'paranoid'], 'stage identity')
    for step in r['steps']:
        require(step['exit_code'] == 0 and step['timed_out'] is False, step['name'] + ' exit')
        require(sha(EXTERNAL / step['log']) == step['log_sha256'], step['name'] + ' log hash')
    lines = (EXTERNAL / 'paranoid.log').read_text().splitlines()
    for name in expected_checkers:
        require(lines.count(name + ' kernel accepts the solution') == 1, name + ' acceptance line')
    require([line for line in lines if line.startswith('Uses axioms: ')] ==
            ['Uses axioms: propext, Quot.sound, Classical.choice'], 'axiom policy result')
    require('Build completed successfully (7259 jobs).' in (EXTERNAL / 'rebuild.log').read_text(),
            'actual rebuild conclusion')
    require(sha(Path(r['runner']['path'])) == r['runner']['sha256'], 'runner identity')
    require(sha(SOURCE / 'verification/selected-theorems.json') == r['manifest_sha256'], 'manifest identity')
    require(sha(EXTERNAL / 'packages.json') == r['package_overrides']['sha256'], 'package map identity')
    require(sha(EXTERNAL / 'rebuild/.kernel-packages.json') == r['package_overrides']['sha256'], 'private package map')
    for step in r['steps'][:2]:
        command = step['command']
        require(command[0] == '/usr/bin/bwrap' and '--unshare-all' in command and '--clearenv' in command,
                step['name'] + ' sandbox')
        require('--share-net' not in command, step['name'] + ' no network')
    require('--bind' not in r['steps'][1]['command'], 'export read only')
    require(r['steps'][2]['command'] == [str(PREFIX / 'bin/lake'), 'check', '--paranoid',
            '--from-export=' + str(EXTERNAL / 'selected.ndjson')], 'exact checker command')
    source_counts = {}
    snapshots = {'.': r['source_before'], **r['dependency_sources']}
    for directory, snapshot in snapshots.items():
        original = SOURCE / directory
        require(git(original, 'rev-parse', 'HEAD') == snapshot['commit'], directory + ' commit')
        require(git(original, 'rev-parse', 'HEAD^{tree}') == snapshot['tree'], directory + ' tree')
        require(git(original, 'status', '--porcelain') == '', directory + ' clean')
        omitted = r['omitted_compiled_inputs'][directory]
        for rel, expected in snapshot['files'].items():
            require(matches(original / rel, expected), directory + '/' + rel + ' original hash')
            private = EXTERNAL / 'rebuild' / directory / rel
            if rel in omitted:
                require(not private.exists(), directory + '/' + rel + ' omitted compiled evidence')
            else:
                require(matches(private, expected), directory + '/' + rel + ' private hash')
        source_counts[directory] = len(snapshot['files'])
    print('Source and copied source inventories match', flush=True)
    for rel, expected in r['artifacts_before'].items():
        require(sha(EXTERNAL / 'rebuild' / rel) == expected, rel + ' rebuilt artifact hash')
    for rel, expected in r['trusted_toolchain_files'].items():
        require(sha(PREFIX / rel) == expected, rel + ' installed toolchain hash')
    for name, entry in r['toolchain']['binaries'].items():
        require(sha(Path(entry['path'])) == entry['sha256'], name + ' binary hash')
    print('Artifact and installed toolchain manifests match', flush=True)
    export = EXTERNAL / 'selected.ndjson'
    require(sha(export) == r['export']['sha256'], 'export hash')
    names = {0: ''}
    axioms = []
    requested = {x['name']: x['declaration'] for x in r['export']['selected_theorems']}
    found = {}
    theorem_count = 0
    with export.open() as stream:
        for line in stream:
            row = json.loads(line)
            if 'in' in row:
                part = row.get('str', row.get('num'))
                prefix = names[part['pre']]
                component = str(part.get('str', part.get('i')))
                names[row['in']] = prefix + '.' + component if prefix else component
            if 'axiom' in row:
                axioms.append(names[row['axiom']['name']])
            if 'thm' in row:
                theorem_count += 1
                declaration = row['thm']
                name = names[declaration['name']]
                if name in requested:
                    require(name not in found, 'duplicate selected theorem')
                    found[name] = declaration
    require(found == requested and set(found) == set(r['manifest']['theorems']), 'actual selected theorem records')
    require(set(axioms) == {'propext', 'Quot.sound', 'Classical.choice'} and len(axioms) == 3, 'actual export axioms')
    review = {
        'reviewer': '/root/kernel_semantics',
        'reviewed_at': datetime.datetime.now(datetime.timezone.utc).isoformat(),
        'scope': 'Independent retained-artifact and source review of the completed selected certificate; no repeated build or checker execution',
        'passed': True,
        'external_receipt': str(receipt_path), 'receipt_sha256': EXPECTED,
        'source_commit': r['source_before']['commit'], 'source_tree': r['source_before']['tree'],
        'runner_sha256': r['runner']['sha256'], 'export_sha256': r['export']['sha256'],
        'checker_log_sha256': r['steps'][2]['log_sha256'], 'checkers': r['checker_acceptance'],
        'selected_theorems': r['manifest']['theorems'], 'actual_export_axioms': axioms,
        'source_snapshot_file_counts': source_counts,
        'rebuilt_artifacts_rehashed': len(r['artifacts_before']),
        'installed_toolchain_files_rehashed': len(r['trusted_toolchain_files']),
        'export_theorem_records': theorem_count,
        'steps': [{k: s[k] for k in ['name', 'exit_code', 'elapsed_seconds', 'log_sha256']} for s in r['steps']],
        'sandbox_source_review': {
            'wrapper': 'Rebuild and export use bubblewrap with cleared environment, unshared namespaces/network, read-only source snapshots and trusted toolchain. Rebuild writes only copied .lake paths plus the pin-reviewed ProofWidgets package-lock hash sidecar; export has no writable binds.',
            'checker': 'Installed Lake/CLI/Check.lean runExternalKernel invokes each checker through bubblewrap, grants read-only export/config/executable/toolchain paths, no writable paths, and does not enable network. Lake itself parses the export outside that checker sandbox.',
            'lake_check_source_sha256': sha(PREFIX / 'src/lean/lake/Lake/CLI/Check.lean'),
        },
        'limits': [
            'Only four named theorem dependency closures at e403 are certified; no whole-project certification or final-commit correspondence is asserted.',
            'Installed compiler/runtime/standard-library artifacts, exporter and source-controlled build logic, operating system and sandbox remain trusted inputs; installed bootstrap was not rebuilt.',
            'The six checker runs are distinct; this review does not describe all six implementations as formally verified.',
            'Rebuild log retains a missing read-only .build-status.json telemetry traceback after the successful Lake conclusion; wrapper returned 0. No telemetry success is claimed.',
            'Raw receipt/export/build tree remain external and are referenced by hash rather than copied into Git.',
        ],
    }
    (HERE / 'selected-certificate-review.json').write_text(json.dumps(review, indent=2) + '\n')
    print(json.dumps(review, indent=2))


if __name__ == '__main__':
    main()
