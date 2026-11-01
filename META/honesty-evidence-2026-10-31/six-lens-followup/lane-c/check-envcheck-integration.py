#!/usr/bin/env python3
"""Exercise fixed Git wrapper bytes in synthetic artifacts; fingerprint only."""
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import shlex
import subprocess
import tempfile
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[4]
REVISIONS = ('f18d00115603592a5d23ff82bf362d40da826ff4', 'eec1b41d584939991471d2bfcc40d119d7af1134')


def main():
    ap = argparse.ArgumentParser(); ap.add_argument('--output', type=Path, required=True)
    args = ap.parse_args(); assert not args.output.exists()
    spec = importlib.util.spec_from_file_location('envcheck_fixture', ROOT / 'tests/test-validate-proof-release.py')
    m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
    records = []
    for revision in REVISIONS:
        wrapper_bytes = subprocess.check_output(['/usr/bin/git', 'show', revision + ':scripts/envcheck.sh'], cwd=ROOT)
        with tempfile.TemporaryDirectory(prefix='fingerprint-', dir=args.output.parent) as temp:
            f = m.Fixture(temp)
            wrapper = f.root / 'scripts/envcheck.sh'; wrapper.write_bytes(wrapper_bytes)
            m.command(f.root, '/usr/bin/git', 'add', 'scripts/envcheck.sh')
            m.command(f.root, '/usr/bin/git', '-c', 'user.name=Fixture', '-c', 'user.email=fixture@example.invalid',
                      '-c', 'commit.gpgsign=false', '-c', 'core.hooksPath=/dev/null', 'commit', '-qm', 'Exact wrapper bytes in synthetic fixture')
            (f.root / '.lake/packages').mkdir()
            marker = f.base / 'ambient-hook-executed'
            hook = m.write(f.base / 'ambient-hook.sh', 'printf bad > ' + shlex.quote(str(marker)) + '\n')
            for name in ('elan', 'bash', 'git', 'python3', 'lean'):
                p = m.write(f.bin / name, '#!/bin/sh\nprintf bad > ' + shlex.quote(str(marker)) + '\nexit 95\n')
                p.chmod(0o755)
            calls = []
            real_run = subprocess.run

            def capture(*positional, **keyword):
                result = real_run(*positional, **keyword)
                command = positional[0] if positional else keyword['args']
                if command[0] == '/bin/bash':
                    calls.append({'command': command, 'exit_code': result.returncode,
                                  'environment': keyword.get('env'), 'stdout': result.stdout, 'stderr': result.stderr})
                return result

            api = None; error = None
            with patch.dict(os.environ, {'PATH': str(f.bin) + ':' + os.environ['PATH'], 'BASH_ENV': str(hook),
                                         'ENV': str(hook), 'ELAN_TOOLCHAIN': 'not-the-explicit-toolchain',
                                         'ELAN_HOME': str(f.base / 'unreviewed-elan-home')}), patch.object(subprocess, 'run', capture):
                try:
                    api = m.v.envcheck_fingerprint(f.root, f.prefix, m.v.Reads(), {'workers': 2, 'timeout_seconds': 3600})
                except m.v.Invalid as exc:
                    error = str(exc)
            if revision == REVISIONS[0]:
                assert api is None and error == 'Read-only envcheck fingerprint API failed'
                assert calls[0]['exit_code'] == 2
                release = None
            else:
                assert api is not None and error is None
                f.api = api
                # Generate synthetic records with the real wrapper's fingerprint.
                # The fixture's binary files only answer --version; no compiler or
                # checker is run. This verifies the producer/consumer API boundary.
                f.initialize_evidence(); f.release()
                with patch.dict(os.environ, {'PATH': str(f.bin) + ':' + os.environ['PATH'], 'BASH_ENV': str(hook),
                                             'ELAN_TOOLCHAIN': 'unreviewed', 'ELAN_HOME': '/unreviewed'}):
                    release = m.v.validate(f.args)
                assert release['passed'], release['errors']
                assert release['ordinary_envcheck']['fingerprint'] == api['fingerprint']
            assert not marker.exists()
            record = {'wrapper_commit': revision, 'wrapper_sha256': hashlib.sha256(wrapper_bytes).hexdigest(),
                      'fingerprint_api_supported': api is not None, 'error': error, 'api': api,
                      'ambient_hook_or_PATH_program_executed': marker.exists(), 'calls': calls,
                      'synthetic_release_admitted': release is not None and release['passed'],
                      'real_release_admitted': False, 'compiler_or_kernel_execution': False}
            records.append(record)
    result = {'schema_version': 1, 'passed': True, 'kind': 'real-wrapper-read-only-integration-control',
              'required_dependency': REVISIONS[1], 'records': records,
              'limits': 'Exact wrapper bytes with small synthetic source/artifact trees; fingerprint only, no build or replay. The end-to-end positive release uses fabricated fixture receipts and is not production acceptance.'}
    args.output.write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps({'passed': True, 'records': len(records), 'output_sha256': hashlib.sha256(args.output.read_bytes()).hexdigest()}))


if __name__ == '__main__':
    main()
