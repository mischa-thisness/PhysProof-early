#!/usr/bin/env python3
"""Bind a completed Scan wrapper run to its source, imports and transfer files."""
from pathlib import Path
import datetime
import hashlib
import json
import re
import subprocess
import sys
import tomllib

ROOT = Path(__file__).resolve().parents[2]
META = Path(__file__).resolve().parent
PREVIEW = ROOT / '.lake/analysis-frontier-preview'
COMBINED = Path('/home/mischa/.codex/worktrees/lean436-combined/PhysProof')
MODULE = 'PhysProof.Foundations.ItFromBit.GapCorrectnessStructureScanChecks'
REL = MODULE.replace('.', '/')


def sha(path):
    h = hashlib.sha256()
    with path.open('rb') as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b''):
            h.update(block)
    return h.hexdigest()


def comparable_config(root, name):
    text = (root / name).read_text()
    data = tomllib.loads(text) if name.endswith('.toml') else json.loads(text)
    rows = data['require' if name.endswith('.toml') else 'packages']
    quantum = [row for row in rows if row['name'] == 'quantumInfo']
    assert len(quantum) == 1
    row = quantum[0]
    assert row['rev'] in {'c5b75059d51f59d1e4ff6107ee1e6a35f0b17773',
                          'abd2e3686654ea4790e44209f53e0404e7414c1e'}
    if 'inputRev' in row:
        assert row['inputRev'] == row['rev']
        row['inputRev'] = 'QuantumInfo outside Scan import closure'
    row['rev'] = 'QuantumInfo outside Scan import closure'
    # Python structural equality conflates booleans with integers; retain types.
    return json.dumps(data, sort_keys=True, separators=(',', ':'), allow_nan=False)


def main():
    if sys.flags.optimize:
        raise SystemExit('Optimized Python would disable evidence assertions; refusing collection')
    run = json.loads((META / 'full01-command.json').read_text())
    if not (run.get('passed') is True and run.get('exit_code') == 0 and
            run.get('source_unchanged') is True):
        raise SystemExit('Full wrapper run has not passed with unchanged inputs')
    assert run['command'] == ['bash', str(ROOT / 'scripts/lake-build.sh'), MODULE]
    assert run['cwd'] == str(PREVIEW)
    assert run['environment']['ELAN_TOOLCHAIN'] == 'leanprover/lean4:v4.36.0-rc1'
    assert run['source_checkpoint'] == 'a369a128bb43e71985160b2d1419c48641086c83'
    assert run['source_sha256_before'] == run['source_sha256_after']
    current_sources = [*PREVIEW.joinpath('PhysProof').rglob('*.lean')]
    current_sources += [PREVIEW / name for name in
                        ['PhysProof.lean', 'lean-toolchain', 'lakefile.toml', 'lake-manifest.json']]
    assert len(run['source_sha256_after']) == 906
    assert set(run['source_sha256_after']) == {str(path.relative_to(PREVIEW)) for path in current_sources}
    assert all(sha(PREVIEW / p) == h for p, h in run['source_sha256_after'].items())
    assert sha(META / 'full01.log') == run['log_sha256']
    log = (META / 'full01.log').read_text()
    assert re.search(r'Built ' + re.escape(MODULE) + r'(?:[ \t]+\(|[ \t]*$)', log, re.MULTILINE)
    jobs = re.findall(r'Build completed successfully \(([0-9]+) jobs\)', log)
    assert jobs, 'Missing actual successful Lake build conclusion'

    prior = json.loads((META / 'scan-transfer-preflight.json').read_text())
    setup_path = PREVIEW / '.lake/build/ir' / (REL + '.setup.json')
    assert sha(setup_path) == prior['setup_identity']['sha256']
    setup = json.loads(setup_path.read_text())
    assert setup['name'] == MODULE
    assert sorted(setup['importArts']) == prior['import_modules']
    setup_artifacts = {str(Path(path).relative_to(PREVIEW))
                       for groups in setup['importArts'].values()
                       for group in groups for path in group}
    assert setup_artifacts == set(prior['import_artifacts'])
    assert {MODULE, *(name for name in setup['importArts'] if name.startswith('PhysProof.'))} == set(prior['project_sources'])
    assert len(prior['import_modules']) == 892 and len(setup_artifacts) == 4432
    assert len(prior['project_sources']) == 8
    assert not any(name == 'QuantumInfo' or name.startswith('QuantumInfo.') for name in setup['importArts'])
    assert not any('quantumInfo' in Path(path).parts for path in setup_artifacts)
    preview_pins = {row['name']: row.get('rev') for row in json.loads(
        (PREVIEW / 'lake-manifest.json').read_text())['packages']}
    combined_pins = {row['name']: row.get('rev') for row in json.loads(
        (COMBINED / 'lake-manifest.json').read_text())['packages']}
    pin_differences = {name: [preview_pins.get(name), combined_pins.get(name)]
                       for name in sorted(preview_pins.keys() | combined_pins.keys())
                       if preview_pins.get(name) != combined_pins.get(name)}
    assert set(pin_differences) <= {'quantumInfo'}
    config = {name: {'preview_sha256': sha(PREVIEW / name), 'combined_sha256': sha(COMBINED / name)}
              for name in ['lean-toolchain', 'lakefile.toml', 'lake-manifest.json']}
    assert config['lean-toolchain']['preview_sha256'] == config['lean-toolchain']['combined_sha256']
    for name in ['lakefile.toml', 'lake-manifest.json']:
        assert comparable_config(PREVIEW, name) == comparable_config(COMBINED, name), name
    project_sources = {}
    for name in prior['project_sources']:
        path = name.replace('.', '/') + '.lean'
        digest = sha(PREVIEW / path)
        assert digest == prior['project_sources'][name]['preview']['sha256']
        project_sources[name] = {'sha256': digest, 'combined_sha256': sha(COMBINED / path)}
        assert digest == project_sources[name]['combined_sha256']
    changed_imports = []
    combined_mismatches = []
    for path, row in prior['import_artifacts'].items():
        digest = sha(PREVIEW / path)
        if digest != row['preview']['sha256']:
            changed_imports.append(path)
        if not (COMBINED / path).is_file() or sha(COMBINED / path) != digest:
            combined_mismatches.append(path)
    assert not changed_imports, changed_imports
    assert not combined_mismatches, combined_mismatches

    transfer = {}
    for directory in ['.lake/build/lib/lean', '.lake/build/ir']:
        stem = PREVIEW / directory / REL
        for path in sorted(stem.parent.glob(stem.name + '.*')):
            assert path.is_file() and not path.is_symlink()
            relative = str(path.relative_to(PREVIEW))
            transfer[relative] = {'sha256': sha(path), 'size': path.stat().st_size}
    for suffix in ['.olean', '.ilean', '.trace']:
        assert '.lake/build/lib/lean/' + REL + suffix in transfer
    assert '.lake/build/ir/' + REL + '.setup.json' in transfer
    assert '.lake/build/ir/' + REL + '.c' in transfer

    samples = [json.loads(line) for line in (META / 'full01-resources.jsonl').read_text().splitlines()]
    runtime = [row for row in samples if 'rss' in row]
    lean = Path('/home/mischa/.elan/toolchains/leanprover--lean4---v4.36.0-rc1/bin/lean')
    receipt = {
        'schema_version': 1, 'task': 'lean436-scan-checks-2026-10-23',
        'recorded_at': datetime.datetime.now(datetime.timezone.utc).isoformat(),
        'scope': 'Full cached ScanChecks target compilation and preserved native checks; not whole-project or strict six-kernel certification',
        'full_target_passed': True, 'source_checkpoint': run['source_checkpoint'],
        'jobs': int(jobs[-1]), 'elapsed_seconds': run['elapsed_seconds'],
        'command_receipt_sha256': sha(META / 'full01-command.json'),
        'log_sha256': run['log_sha256'], 'source_input_count': len(run['source_sha256_after']),
        'source_inputs_unchanged': True, 'project_source_closure': project_sources,
        'current_setup_matches_import_preflight': True,
        'setup_sha256': sha(setup_path),
        'import_module_count': len(prior['import_modules']),
        'import_artifact_count': len(prior['import_artifacts']),
        'mid_run_imports_unchanged_at_completion': True,
        'import_artifacts_match_combined': True,
        'import_preflight_sha256': sha(META / 'scan-transfer-preflight.json'),
        'combined_head_at_comparison': subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=COMBINED, text=True).strip(),
        'pin_differences_at_completion': pin_differences,
        'configuration_at_completion': config,
        'parsed_configuration_equal_except_outside_closure_quantuminfo_revision': True,
        'pin_difference_scope': 'Any QuantumInfo pin difference is outside the bound setup import closure; all used import artifacts match exactly.',
        'lean_binary': {'path': str(lean), 'sha256': sha(lean),
                        'version': subprocess.check_output([str(lean), '--version'], text=True).strip()},
        'transfer_files': transfer,
        'transfer_rule': 'Coordinator copies these exact relative paths to its private .lake only after verifying hashes; Lake must independently accept target/import traces before the final full-project wrapper build.',
        'sampled_resources': {'sample_count': len(runtime), 'first': runtime[0], 'last': runtime[-1],
            'max_sampled_rss_kib': max(int(row['rss'].split()[0]) for row in runtime),
            'max_sampled_swap_kib': max(int(row['swap'].split()[0]) for row in runtime),
            'limits': 'Sampling started after the build began; values are sampled observations, not lifetime maxima.'},
        'independent_review_sha256': sha(META / 'independent-scan-source-review.json'),
        'limits': ['Preserved native_decide checks still trust compiled evaluation.',
                   'Project import sources and artifacts match the compared combined checkout; this is not a whole-checkout clean rebuild.',
                   'The import-artifact comparison began mid-run; no pre-start hash claim is made for those compiled inputs.']}
    (META / 'full-validation.json').write_text(json.dumps(receipt, indent=2) + '\n')
    print(json.dumps({k: receipt[k] for k in ['full_target_passed', 'jobs', 'elapsed_seconds',
                                            'source_inputs_unchanged', 'import_artifacts_match_combined']}, indent=2))


if __name__ == '__main__':
    main()
