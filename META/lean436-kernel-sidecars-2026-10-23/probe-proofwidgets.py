#!/usr/bin/env python3
"""Exercise the real pinned buildFileAfterDep rule without compiling Mathlib."""
import argparse
import importlib.util
import json
from pathlib import Path
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location('kernel_runner', ROOT / 'scripts/verify-kernels.py')
v = importlib.util.module_from_spec(spec)
spec.loader.exec_module(v)
p = argparse.ArgumentParser()
p.add_argument('--package-source', type=Path, required=True)
p.add_argument('--output', type=Path, required=True)
a = p.parse_args()
a.output.mkdir(parents=True, exist_ok=False)
source = a.package_source.resolve()
snapshot = v.source_snapshot(source)
revision = v.SOURCE_HASH_SIDECARS['proofwidgets'][0]
assert snapshot['commit'] == revision
assert v.git(source, 'status', '--porcelain') == ''
prefix, bins, toolchain = v.toolchain(ROOT)
report = {'package_source': str(source), 'dependency_snapshot': snapshot,
          'toolchain': toolchain, 'runner_sha256': v.sha(ROOT / 'scripts/verify-kernels.py'),
          'cases': []}
for label, permit_hash in [('read-only-control', False), ('generated-hash', True)]:
    output = a.output / label
    output.mkdir()
    private = output / 'rebuild'
    directory = '.lake/packages/proofwidgets'
    package = private / directory
    v.copy_sources(source, package, snapshot)
    (package / '.lake').mkdir()
    (private / 'scripts').mkdir()
    shutil.copy2(ROOT / 'scripts/lake-build.sh', private / 'scripts/lake-build.sh')
    (private / 'lakefile.toml').write_text('name = "sidecar_probe"\n[[require]]\nname = "proofwidgets"\npath = ".lake/packages/proofwidgets"\n')
    (private / 'lean-toolchain').write_bytes((ROOT / 'lean-toolchain').read_bytes())
    entries = [{'type': 'path', 'dir': str(package), 'name': 'proofwidgets', 'scope': '',
                'configFile': 'lakefile.lean', 'manifestFile': 'lake-manifest.json',
                'inherited': False, 'copy': False}]
    manifest = {'version': '1.3.0', 'name': 'sidecar_probe', 'lakeDir': '.lake',
                'packagesDir': '.lake/packages', 'packages': entries}
    (private / 'lake-manifest.json').write_text(json.dumps(manifest))
    (private / '.kernel-packages.json').write_text(json.dumps({'version': '1.3.0', 'packages': entries}))
    receipt = {'dependency_sources': {directory: snapshot}}
    dependencies = [{'name': 'proofwidgets', 'directory': directory, 'revision': revision}]
    rows = v.prepare_source_hashes(private, dependencies, receipt)
    assert all((private / row['path']).read_bytes() == b'' for row in rows)
    command = v.sandbox(private, prefix, bins['bwrap'],
        ['/bin/bash', 'scripts/lake-build.sh', '--verbose', '--offline', '--no-cache',
         '--packages=.kernel-packages.json', 'proofwidgets/widgetPackageLock', 'proofwidgets/widgetJsAll'],
        True, [directory], writable_files=[row['path'] for row in rows] if permit_hash else [])
    with v.build_lock(private, 0):
        step = v.run_stage('rebuild', command, private, output,
                           v.clean_env(prefix, bins['bwrap']), 120)
    receipt['step'] = step
    receipt['generated_source_hashes_after_rebuild'] = v.source_hash_snapshot(private, rows)
    receipt['source_unchanged'] = all(v.sha(package / rel) == digest
        for rel, digest in snapshot['files'].items() if isinstance(digest, str))
    log = (output / 'rebuild.log').read_text()
    receipt['expected_result'] = (step['exit_code'] == 0 if permit_hash else
                                  step['exit_code'] != 0 and 'read-only file system' in log.lower())
    assert receipt['source_unchanged']
    assert receipt['expected_result'], log
    if permit_hash:
        assert all((private / row['path']).stat().st_size > 0 for row in rows)
        # Lake's actual cached trace path must have replayed rather than running npm.
        assert 'Replayed proofwidgets/widgetPackageLock' in log
        assert 'Replayed proofwidgets/widgetJsAll' in log
        assert 'Build completed successfully' in log
    receipt['case'] = label
    report['cases'].append(receipt)
assert v.source_snapshot(source) == snapshot
report['passed'] = True
report['scope'] = 'Real pinned ProofWidgets file/JS targets in two fresh source-only sandboxes; no Mathlib or selected theorem certification'
(a.output / 'receipt.json').write_text(json.dumps(report, indent=2) + '\n')
print(json.dumps({'passed': report['passed'], 'receipt': str(a.output / 'receipt.json')}))
