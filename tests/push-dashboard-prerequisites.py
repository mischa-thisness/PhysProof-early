import os
import ast
from pathlib import Path
import re
import subprocess
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]

class SyncPrerequisites(unittest.TestCase):
    def test_session_continuity_requires_a_complete_report_before_sync(self):
        import json
        source = (ROOT / 'scripts/push-dashboard.sh').read_text()
        python = source.split("<<'PYSCRIPT'\n", 1)[1].split('\nPYSCRIPT', 1)[0]
        functions = [n for n in ast.parse(python).body
                     if isinstance(n, ast.FunctionDef) and n.name == '_load_session_continuity']
        self.assertEqual(len(functions), 1, 'sync must validate its continuity report before publishing')
        namespace = {'json': json}
        exec(compile(ast.Module(body=functions, type_ignores=[]), '<continuity report>', 'exec'), namespace)
        load = namespace['_load_session_continuity']
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / 'report.json'
            with self.assertRaises(FileNotFoundError): load(path)
            valid = dict(schema_version=1, generated_at='2026-10-04T22:00:00Z', source_revision='a'*40,
                         sessions={}, investigations=[], followups=[], decisions=[], warnings=[], events=[])
            path.write_text(json.dumps(valid))
            self.assertEqual(load(path), valid)
            for key, value in [('schema_version', 2), ('sessions', []), ('followups', {}),
                               ('source_revision', ''), ('generated_at', None), ('events', {})]:
                invalid = dict(valid, **{key: value}); path.write_text(json.dumps(invalid))
                with self.subTest(key=key), self.assertRaises(ValueError): load(path)
            for key in ('sessions', 'investigations', 'decisions', 'followups', 'warnings'):
                invalid = dict(valid); invalid.pop(key); path.write_text(json.dumps(invalid))
                with self.subTest(missing=key), self.assertRaises(ValueError): load(path)
    def test_build_status_uses_current_evidence_and_rejects_newer_inputs(self):
        source = (ROOT / 'scripts/push-dashboard.sh').read_text()
        python = source.split("<<'PYSCRIPT'\n", 1)[1].split('\nPYSCRIPT', 1)[0]
        functions = [n for n in ast.parse(python).body
                     if isinstance(n, ast.FunctionDef) and n.name == '_build_status_from_disk']
        self.assertEqual(len(functions), 1)
        namespace = {'os': os}
        exec(compile(ast.Module(body=functions, type_ignores=[]), '<build status>', 'exec'), namespace)
        status = namespace['_build_status_from_disk']
        original_cwd = os.getcwd()
        with tempfile.TemporaryDirectory() as tmp:
            try:
                os.chdir(tmp)
                Path('PhysProof').mkdir()
                inputs = ['PhysProof/Example.lean', 'PhysProof.lean', 'lakefile.lean',
                          'lakefile.toml', 'lean-toolchain', 'lake-manifest.json']
                for name in inputs:
                    Path(name).write_text('fixture')
                    os.utime(name, (100, 100))
                Path('.last-build-output.exit').write_text('0\n')
                Path('.build-clean-stamp').touch()
                os.utime('.build-clean-stamp', (200, 200))
                for env in ['', 'unknown', 'clean']:
                    with self.subTest(env=env), patch.dict(os.environ, BUILD_STATUS=env):
                        self.assertEqual(status(), 'clean')
                        for name in inputs:
                            os.utime(name, (300, 300))
                            self.assertEqual(status(), 'unknown', name)
                            os.utime(name, (100, 100))
                for env in ['broken', 'errors']:
                    with patch.dict(os.environ, BUILD_STATUS=env):
                        self.assertEqual(status(), env)
                with patch.dict(os.environ, BUILD_STATUS='unknown'):
                    Path('.last-build-output.exit').write_text('1\n')
                    self.assertEqual(status(), 'errors')
                    Path('.last-build-output.exit').write_text('0\n')
                    Path('.build-clean-stamp').unlink()
                    self.assertEqual(status(), 'unknown')
            finally:
                os.chdir(original_cwd)

    def test_publication_tempfiles_can_be_created_twice(self):
        # Execute the real templates, confined to a test directory. On BSD,
        # suffixes after XXXXXX create literal filenames and collide on reuse.
        for script in ['sync-heartbeats.sh', 'push-dashboard.sh', 'deploy-dashboard.sh']:
            templates = re.findall(r'mktemp (/tmp/[A-Za-z0-9_.-]+)', (ROOT / 'scripts' / script).read_text())
            self.assertTrue(templates, script)
            with tempfile.TemporaryDirectory() as tmp:
                for template in templates:
                    with self.subTest(script=script, template=template):
                        template = str(Path(tmp) / Path(template).name)
                        results = [subprocess.run(['mktemp', template], capture_output=True, text=True)
                                   for _ in range(2)]
                        self.assertTrue(all(r.returncode == 0 for r in results), [r.stderr for r in results])
                        self.assertNotEqual(results[0].stdout, results[1].stdout)
                        self.assertTrue(all(Path(r.stdout.strip()).is_file() for r in results))

    def test_heartbeat_tempfile_failure_stops_before_network(self):
        with tempfile.TemporaryDirectory() as tmp:
            directory = Path(tmp)
            (directory / 'scripts').mkdir()
            script = directory / 'scripts/sync-heartbeats.sh'
            script.write_text((ROOT / 'scripts/sync-heartbeats.sh').read_text())
            (directory / 'heartbeats.json').write_text('{}')
            bin_dir = directory / 'bin'
            bin_dir.mkdir()
            for name, text in {'mktemp': '#!/bin/sh\nexit 1\n',
                               'curl': '#!/bin/sh\ntouch "$NETWORK_MARKER"\nprintf 200\n'}.items():
                target = bin_dir / name
                target.write_text(text)
                target.chmod(0o755)
            marker = directory / 'network-called'
            env = dict(os.environ, PATH=str(bin_dir) + os.pathsep + os.environ['PATH'],
                       PHYSPROOF_DASH_URL='https://example.test', PHYSPROOF_SYNC_KEY='fixture-only',
                       NETWORK_MARKER=str(marker))
            result = subprocess.run(['/bin/bash', str(script)], cwd=tmp, env=env,
                                    capture_output=True, text=True)
            self.assertNotEqual(result.returncode, 0, result.stdout)
            self.assertFalse(marker.exists(), 'heartbeat sync must stop when it cannot create auth headers')

    def test_required_sync_rejects_configuration_skips(self):
        script = ROOT / 'scripts/push-dashboard.sh'
        cases = [('', ''), ('https://example.test', ''), ('http://example.test', 'fixture-only')]
        with tempfile.TemporaryDirectory() as tmp:
            # No .env in this cwd; every case exits before builds or network.
            for url, key in cases:
                for strict in ['0', '1']:
                    env = dict(os.environ, PHYSPROOF_DASH_URL=url, PHYSPROOF_SYNC_KEY=key,
                               REQUIRE_DASHBOARD_SYNC=strict)
                    result = subprocess.run(['/bin/bash', str(script)], cwd=tmp, env=env,
                                            capture_output=True, text=True)
                    self.assertEqual(result.returncode, int(strict), (url, strict, result.stdout, result.stderr))
                    self.assertNotIn('Syncing to dashboard', result.stdout)

    def test_journal_counts_require_explicit_closures_and_honor_zero(self):
        source = (ROOT / 'scripts/push-dashboard.sh').read_text()
        python = source.split("<< 'PUSH_PY'\n", 1)[1].split('\nPUSH_PY', 1)[0]
        functions = [n for n in ast.parse(python).body if isinstance(n, ast.FunctionDef) and n.name == 'extract_proved_count']
        self.assertEqual(len(functions), 1, 'journal uploader needs explicit closure-count extraction')
        namespace = {'re': re}
        exec(compile(ast.Module(body=functions, type_ignores=[]), '<journal count>', 'exec'), namespace)
        count = namespace['extract_proved_count']
        self.assertEqual(count('---\nsorrys_proved: 0\n---\n## What I proved\n7 sorrys eliminated\n'), 0)
        self.assertEqual(count('No open sorry was discharged. We proved six additive lemmas.'), 0)
        self.assertEqual(count('## Results\n2 sorrys eliminated\n## What I proved\n2 sorrys eliminated\n'), 2)
        self.assertEqual(count('## What I proved\n- **`new_lemma`** is an additive theorem.\n'), 0)

    def test_production_prerequisites_stop_before_payload_on_any_failure(self):
        helper = ROOT / 'scripts/refresh-dashboard-metrics.sh'
        self.assertTrue(helper.is_file(), 'sync and deploy need the same source-only refresh helper')
        commands = ['sorry-scan.sh', 'detect-conditional-form.py', 'detect-axiom-discharge.py',
                    'detect-exfalso-vacuous.py', 'detect-conclusion-defeq-axiom.py',
                    'classify-proof-kind.py', 'effort-check.py', 'export-module-import-graph.py',
                    'extract-experiment-benchmark.py', 'axiom-stratification.py',
                    'compute-trust-weighted.py', 'scan-references.py', 'signature-registry.py', 'compute-universe-metrics.py',
                    'build-decl-index.py', 'build-progress-observatory.py', 'build-session-continuity.py']
        with tempfile.TemporaryDirectory() as tmp:
            for fail in ['', *commands]:
                log = Path(tmp) / 'calls'; log.write_text('')
                program = '''set -e
probe() { printf '%s\\n' "$1" >> "$CALLS"; [ "${1##*/}" != "$FAIL" ]; }
python3() { probe "$@"; }
bash() { probe "$@"; }
source "$HELPER" "$OUTPUT"
printf payload >> "$CALLS"
'''
                env = dict(os.environ, CALLS=str(log), OUTPUT=str(Path(tmp) / 'universe.json'), FAIL=fail,
                           HELPER=str(helper))
                result = subprocess.run(['/bin/bash', '-c', program], env=env, capture_output=True, text=True)
                actual = [Path(s).name for s in log.read_text().splitlines()]
                if fail:
                    self.assertNotEqual(result.returncode, 0, fail)
                    self.assertEqual(actual, commands[:commands.index(fail) + 1])
                else:
                    self.assertEqual(result.returncode, 0, result.stderr)
                    self.assertEqual(actual, commands + ['payload'])

if __name__ == '__main__': unittest.main()
