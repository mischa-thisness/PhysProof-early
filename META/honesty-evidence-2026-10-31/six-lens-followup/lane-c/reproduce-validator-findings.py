#!/usr/bin/env python3
"""Small private offline probes; no Lean build, checker, network or real credential."""
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import shlex
import tempfile
from unittest.mock import patch


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--source-root', type=Path, required=True)
    ap.add_argument('--output', type=Path, required=True)
    args = ap.parse_args()
    assert not args.output.exists(), 'Preserve completed probe evidence'
    source = args.source_root.resolve()
    spec = importlib.util.spec_from_file_location('lane_c_fixture', source / 'tests/test-validate-proof-release.py')
    m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
    observations = []
    for case in ('positive', '16-ignored-manifest', '17-unreviewed-export', '18-bundle-ancestor', '19-bash-env'):
        with tempfile.TemporaryDirectory(prefix='probe-', dir=args.output.parent) as directory:
            f = m.Fixture(directory)
            with patch.dict(os.environ, {'PATH': str(f.bin) + ':' + os.environ['PATH'], 'LEAN_PATH': ''}):
                f.initialize_evidence()
                if case == '16-ignored-manifest':
                    m.write(f.root / '.lake/alt-manifest.json', f.manifest)
                    f.args.manifest = '.lake/alt-manifest.json'
                elif case == '17-unreviewed-export':
                    folder = f.bundle / 'contracts'
                    m.write(folder / 'export.log', 'Replaced after scope and execution review.\n')
                    record = json.loads((folder / 'export.command.json').read_text())
                    record.update(log_sha256=m.v.sha(folder / 'export.log'), cwd='/unreviewed/cwd', extra='not reviewed')
                    m.write(folder / 'export.command.json', record)
                elif case == '18-bundle-ancestor':
                    f.args.bundle = f.base
                    for key in ('kernel_receipt', 'census', 'pure_census', 'contracts', 'review'):
                        setattr(f.args, key, 'bundle/' + getattr(f.args, key))
                elif case == '19-bash-env':
                    f.release()
                marker = f.base / 'ambient-hook-executed'
                if case == '19-bash-env':
                    hook = m.write(f.base / 'ambient-hook.sh', 'printf ran > ' + shlex.quote(str(marker)) + '\n')
                    with patch.dict(os.environ, {'BASH_ENV': str(hook)}):
                        result = m.v.validate(f.args)
                else:
                    result = m.v.validate(f.args)
                observations.append({'case': case, 'admitted': result['passed'], 'errors': result['errors'],
                                     'ambient_hook_executed': marker.exists()})
    result = {'schema_version': 1, 'kind': 'bounded-offline-validator-probes',
              'source_sha256': {p: hashlib.sha256((source / p).read_bytes()).hexdigest() for p in (
                  'scripts/validate-proof-release.py', 'tests/test-validate-proof-release.py',
                  'scripts/proof-declaration-audit.py', 'scripts/axiom-closure-census.py', 'scripts/_honesty_binding.py')},
              'observations': observations,
              'limits': 'Synthetic private fixtures only; acceptance is not authenticated execution or proof truth.'}
    args.output.write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps(result, indent=2))


if __name__ == '__main__':
    main()
