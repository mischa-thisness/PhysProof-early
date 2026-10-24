#!/usr/bin/env python3
"""Read-only Scan setup/import identity comparison, not a completed-build receipt."""
from pathlib import Path
import datetime
import hashlib
import json
import subprocess

ROOT = Path(__file__).resolve().parents[2]
META = Path(__file__).resolve().parent
PREVIEW = ROOT / '.lake/analysis-frontier-preview'
COMBINED = Path('/home/mischa/.codex/worktrees/lean436-combined/PhysProof')
MODULE = 'PhysProof.Foundations.ItFromBit.GapCorrectnessStructureScanChecks'
SETUP = PREVIEW / '.lake/build/ir' / (MODULE.replace('.', '/') + '.setup.json')


def sha(path):
    before = path.stat()
    digest = hashlib.sha256()
    with path.open('rb') as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b''):
            digest.update(block)
    after = path.stat()
    if (before.st_size, before.st_mtime_ns, before.st_ctime_ns) != (
            after.st_size, after.st_mtime_ns, after.st_ctime_ns):
        raise RuntimeError(f'File moved during fingerprint: {path}')
    return {'sha256': digest.hexdigest(), 'size': after.st_size}


def compare(relative):
    left = sha(PREVIEW / relative)
    right = sha(COMBINED / relative) if (COMBINED / relative).is_file() else None
    return {'preview': left, 'combined': right, 'match': left == right}


def main():
    setup = json.loads(SETUP.read_text())
    modules = sorted(setup['importArts'])
    artifacts = {}
    for name in modules:
        for group in setup['importArts'][name]:
            for value in group:
                relative = str(Path(value).relative_to(PREVIEW))
                artifacts[relative] = compare(relative)
    project = sorted([MODULE, *(name for name in modules if name.startswith('PhysProof.'))])
    sources = {name: compare(name.replace('.', '/') + '.lean') for name in project}
    left_pins = {x['name']: x.get('rev') for x in json.loads(
        (PREVIEW / 'lake-manifest.json').read_text())['packages']}
    right_pins = {x['name']: x.get('rev') for x in json.loads(
        (COMBINED / 'lake-manifest.json').read_text())['packages']}
    config = {name: compare(name) for name in ['lean-toolchain', 'lakefile.toml', 'lake-manifest.json']}
    receipt = {
        'recorded_at': datetime.datetime.now(datetime.timezone.utc).isoformat(),
        'scope': 'Read-only mid-run import identity preflight; Scan target completion still pending',
        'preview': str(PREVIEW), 'combined': str(COMBINED),
        'combined_head': subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=COMBINED, text=True).strip(),
        'module': MODULE, 'setup_file': str(SETUP), 'setup_identity': sha(SETUP),
        'setup_options': setup['options'], 'plugins': setup['plugins'], 'dynlibs': setup['dynlibs'],
        'import_modules': modules, 'project_sources': sources, 'config': config,
        'pin_differences': {name: [left_pins.get(name), right_pins.get(name)]
                            for name in sorted(left_pins.keys() | right_pins.keys())
                            if left_pins.get(name) != right_pins.get(name)},
        'import_artifacts': artifacts,
        'project_source_mismatches': [name for name, row in sources.items() if not row['match']],
        'import_artifact_mismatches': [name for name, row in artifacts.items() if not row['match']],
        'limits': ['Hashes sampled during the run, not before all imported artifacts were loaded.',
                   'No final Scan output is certified here; final wrapper result and stable input receipt are required.',
                   'Lake must independently accept unchanged target/import traces in the combined checkout.']}
    (META / 'scan-transfer-preflight.json').write_text(json.dumps(receipt, indent=2) + '\n')
    print(json.dumps({'imports': len(modules), 'import_artifacts': len(artifacts),
                      'project_sources': len(sources),
                      'project_source_mismatches': receipt['project_source_mismatches'],
                      'import_artifact_mismatches': receipt['import_artifact_mismatches']}, indent=2))


if __name__ == '__main__':
    main()
