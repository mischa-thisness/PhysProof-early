import os
import ast
from pathlib import Path
import re
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]

class SyncPrerequisites(unittest.TestCase):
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
                    'build-decl-index.py']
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
