import os
import ast
import hashlib
import importlib.util
import json
import contextlib
import io
from pathlib import Path
import re
import shutil
import subprocess
import sys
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
        # s920 P3 + R12: the published build status is the shared
        # scripts/_build_status.py derivation, the BUILD_STATUS environment
        # override is no longer honoured for this field, and the producer
        # emits only the client's documented set {clean, broken, unknown}.
        source = (ROOT / 'scripts/push-dashboard.sh').read_text()
        python = source.split("<<'PYSCRIPT'\n", 1)[1].split('\nPYSCRIPT', 1)[0]
        functions = [n for n in ast.parse(python).body
                     if isinstance(n, ast.FunctionDef) and n.name == '_build_status_from_disk']
        self.assertEqual(len(functions), 1)
        namespace = {'os': os, 'sys': sys}
        exec(compile(ast.Module(body=functions, type_ignores=[]), '<build status>', 'exec'), namespace)
        status = namespace['_build_status_from_disk']
        original_cwd = os.getcwd()
        with tempfile.TemporaryDirectory() as tmp:
            try:
                os.chdir(tmp)
                Path('PhysProof').mkdir()
                Path('scripts').mkdir()
                shutil.copy(ROOT / 'scripts/_build_status.py', 'scripts/_build_status.py')
                shutil.copy(ROOT / 'scripts/_lean_sources.py', 'scripts/_lean_sources.py')
                inputs = ['PhysProof/Example.lean', 'PhysProof.lean', 'lakefile.lean',
                          'lakefile.toml', 'lean-toolchain', 'lake-manifest.json']
                for name in inputs:
                    Path(name).write_text('fixture')
                    os.utime(name, (100, 100))
                Path('.last-build-output.exit').write_text('0\n')
                os.utime('.last-build-output.exit', (150, 150))
                Path('.build-clean-stamp').touch()
                os.utime('.build-clean-stamp', (200, 200))
                for env in ['', 'unknown', 'clean', 'broken', 'errors']:
                    with self.subTest(env=env), patch.dict(os.environ, BUILD_STATUS=env):
                        self.assertEqual(status(), 'clean')
                        for name in inputs:
                            os.utime(name, (300, 300))
                            self.assertEqual(status(), 'unknown', name)
                            os.utime(name, (100, 100))
                with patch.dict(os.environ, BUILD_STATUS='clean'):
                    # A failure newer than the clean stamp, with no later edit.
                    Path('.last-build-output.exit').write_text('1\n')
                    os.utime('.last-build-output.exit', (250, 250))
                    self.assertEqual(status(), 'broken')
                    # An edit after the failure: no longer evidence about this tree.
                    os.utime('PhysProof/Example.lean', (260, 260))
                    self.assertEqual(status(), 'unknown')
                    os.utime('PhysProof/Example.lean', (100, 100))
                    # A failure older than a later verified clean build (superend's
                    # private-log gate) does not override it.
                    os.utime('.last-build-output.exit', (180, 180))
                    self.assertEqual(status(), 'clean')
                    Path('.last-build-output.exit').write_text('0\n')
                    os.utime('.last-build-output.exit', (150, 150))
                    Path('.build-clean-stamp').unlink()
                    self.assertEqual(status(), 'unknown')
                    # Without the shared module the field degrades to unknown.
                    Path('.build-clean-stamp').touch()
                    os.utime('.build-clean-stamp', (200, 200))
                    Path('scripts/_build_status.py').unlink()
                    with contextlib.redirect_stderr(io.StringIO()):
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
            (directory / 'scripts/_dotenv.sh').write_text((ROOT / 'scripts/_dotenv.sh').read_text())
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

    # s920 (META/s920-header-freshness/DESIGN.md §1.4): the helper is the one
    # regeneration funnel for every store the header reads. This pins the
    # exact order (dependencies run before their readers), the fail-closed
    # stop after every step, and the two disclosed exceptions: the census may
    # exit 4 ("this tree cannot be measured") and the honesty self-test may
    # exit 1 (report written, verdict red) without stopping the refresh.
    HELPER_COMMANDS = [
        'sorry-scan.sh', 'axiom-closure-census.py',
        'detect-conditional-form.py', 'detect-axiom-discharge.py',
        'detect-exfalso-vacuous.py', 'detect-conclusion-defeq-axiom.py',
        'classify-proof-kind.py', 'effort-check.py', 'export-module-import-graph.py',
        'extract-experiment-benchmark.py', 'axiom-stratification.py',
        'pillar-progress.py', 'compute-trust-weighted.py', 'scan-references.py',
        'signature-registry.py', 'rigor-summary.py', 'test-honesty-detectors.py',
        'extract-literature.py', 'compute-universe-metrics.py', 'build-decl-index.py',
        'axiom-dependency-matrix.py', 'build-progress-observatory.py',
        'build-session-continuity.py', 'extract-heartbeats.py',
        'emission-analytics.py', 'update-doc-state.py']
    # Calls whose arguments carry meaning: the modes that make a producer
    # regenerate (or skip only on an unchanged fingerprint), and the flag that
    # keeps the gated compliance backfill off the publish path.
    HELPER_ARGS = {
        'axiom-closure-census.py': ['--publish-mode'],
        'rigor-summary.py': ['--refresh-stale', '--summary'],
        'axiom-dependency-matrix.py': ['--if-stale'],
        'emission-analytics.py': ['--summary', '--no-backfill'],
        'update-doc-state.py': ['ROADMAP.md'],
        'test-honesty-detectors.py': ['--quiet'],
        'extract-literature.py': ['--quiet'],
        'compute-universe-metrics.py': ['--local'],
    }
    # Exit codes the helper tolerates, per command; every other non-zero stops it.
    TOLERATED = {'axiom-closure-census.py': {4}, 'test-honesty-detectors.py': {1}}

    # What the probe writes as .honesty-self-test.json when the honesty step
    # runs: the real script writes its report before it picks its exit code.
    REWRITTEN = '{"generated": "rewritten-by-this-run"}'

    def run_helper_probe(self, tmp, fail='', rc=1, honesty_report=REWRITTEN,
                         prior_report='{"generated": "before"}', heartbeats=True):
        # The helper runs from a copy in a scratch tree (it cds to its own
        # parent directory), so the probe never reads or writes the real
        # tree's stores. honesty_report=None: the honesty step writes nothing
        # (an uncaught exception before the write); prior_report=None: no
        # report existed before the call.
        tree = Path(tmp) / 'tree'
        if tree.exists():
            shutil.rmtree(tree)
        (tree / 'scripts').mkdir(parents=True)
        helper = tree / 'scripts/refresh-dashboard-metrics.sh'
        shutil.copy(ROOT / 'scripts/refresh-dashboard-metrics.sh', helper)
        if heartbeats:
            (tree / 'heartbeats.md').write_text('fixture\n')
        if prior_report is not None:
            (tree / '.honesty-self-test.json').write_text(prior_report)
        log = Path(tmp) / 'calls'; log.write_text('')
        program = '''set -e
probe() {
    printf '%s\\t%s\\n' "$1" "${*:2}" >> "$CALLS"
    if [ "${1##*/}" = test-honesty-detectors.py ] && [ "$HONESTY_WRITE" = 1 ]; then
        printf '%s' "$HONESTY_REPORT" > .honesty-self-test.json
    fi
    [ "${1##*/}" != "$FAIL" ] || return "$FAILRC"
}
python3() { probe "$@"; }
bash() { probe "$@"; }
source "$HELPER" "$OUTPUT"
printf 'payload\\t\\n' >> "$CALLS"
'''
        env = dict(os.environ, CALLS=str(log), OUTPUT=str(Path(tmp) / 'universe.json'), FAIL=fail,
                   FAILRC=str(rc), HELPER=str(helper),
                   HONESTY_WRITE='0' if honesty_report is None else '1',
                   HONESTY_REPORT=honesty_report or '')
        result = subprocess.run(['/bin/bash', '-c', program], env=env, capture_output=True, text=True)
        rows = [line.split('\t', 1) for line in log.read_text().splitlines()]
        return result, [Path(r[0]).name for r in rows], {Path(r[0]).name: r[1].split() for r in rows}

    def test_production_prerequisites_stop_before_payload_on_any_failure(self):
        helper = ROOT / 'scripts/refresh-dashboard-metrics.sh'
        self.assertTrue(helper.is_file(), 'sync and deploy need the same source-only refresh helper')
        self.assertTrue((ROOT / 'heartbeats.md').is_file(),
                        'the pinned list includes the heartbeats step, which runs when heartbeats.md exists')
        commands = self.HELPER_COMMANDS
        with tempfile.TemporaryDirectory() as tmp:
            result, actual, args = self.run_helper_probe(tmp)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(actual, commands + ['payload'])
            for name, expected in self.HELPER_ARGS.items():
                self.assertEqual(args[name][-len(expected):] if name == 'compute-universe-metrics.py'
                                 else args[name], expected, name)
            for fail in commands:
                # rc 2 is never tolerated, so every step must stop the helper.
                result, actual, _ = self.run_helper_probe(tmp, fail, rc=2)
                self.assertNotEqual(result.returncode, 0, fail)
                self.assertEqual(actual, commands[:commands.index(fail) + 1], fail)
            for fail in commands:
                result, actual, _ = self.run_helper_probe(tmp, fail, rc=1)
                if 1 in self.TOLERATED.get(fail, set()):
                    self.assertEqual(result.returncode, 0, (fail, result.stderr))
                    self.assertEqual(actual, commands + ['payload'], fail)
                else:
                    self.assertNotEqual(result.returncode, 0, fail)
                    self.assertEqual(actual, commands[:commands.index(fail) + 1], fail)

    def test_disclosed_degradations_are_exactly_census_4_and_honesty_1(self):
        commands = self.HELPER_COMMANDS
        with tempfile.TemporaryDirectory() as tmp:
            result, actual, _ = self.run_helper_probe(tmp, 'axiom-closure-census.py', rc=4)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(actual, commands + ['payload'])
            self.assertIn('census_current=false', result.stderr)
            for fail, rc in (('axiom-closure-census.py', 3), ('axiom-closure-census.py', 5),
                             ('test-honesty-detectors.py', 3), ('rigor-summary.py', 4),
                             ('pillar-progress.py', 4), ('extract-heartbeats.py', 4)):
                result, actual, _ = self.run_helper_probe(tmp, fail, rc=rc)
                self.assertEqual(result.returncode, rc, (fail, rc))
                self.assertEqual(actual, commands[:commands.index(fail) + 1], (fail, rc))

    def test_honesty_exit_counts_only_when_its_report_was_rewritten(self):
        # s920 review D1: an uncaught Python exception exits 1, the same code
        # as "report written, verdict red". The helper accepts exit 0 or 1
        # only when .honesty-self-test.json parses and carries a `generated`
        # stamp other than the one it had before the call.
        commands = self.HELPER_COMMANDS
        stop = commands[:commands.index('test-honesty-detectors.py') + 1]
        with tempfile.TemporaryDirectory() as tmp:
            for rc in (0, 1):
                fail = '' if rc == 0 else 'test-honesty-detectors.py'
                for label, report, prior in (
                        ('crash before the write', None, '{"generated": "before"}'),
                        ('crash, no prior report', None, None),
                        ('half-written report', '{"generated": "rewritten", "cas', '{"generated": "before"}'),
                        ('report without a stamp', '{"all_pass": false}', '{"generated": "before"}'),
                        ('stamp unchanged', '{"generated": "before"}', '{"generated": "before"}')):
                    with self.subTest(rc=rc, case=label):
                        result, actual, _ = self.run_helper_probe(tmp, fail, rc=rc, honesty_report=report,
                                                                  prior_report=prior)
                        self.assertEqual(result.returncode, 1, (result.stdout, result.stderr))
                        self.assertEqual(actual, stop)
                        self.assertIn('not published as current', result.stderr)
                for label, prior in (('stamp moved', '{"generated": "before"}'),
                                     ('first report', None), ('unreadable prior', '{broken')):
                    with self.subTest(rc=rc, case=label):
                        result, actual, _ = self.run_helper_probe(tmp, fail, rc=rc, prior_report=prior)
                        self.assertEqual(result.returncode, 0, result.stderr)
                        self.assertEqual(actual, commands + ['payload'])

    def test_heartbeat_step_runs_only_when_heartbeats_md_exists(self):
        commands = [c for c in self.HELPER_COMMANDS if c != 'extract-heartbeats.py']
        with tempfile.TemporaryDirectory() as tmp:
            result, actual, _ = self.run_helper_probe(tmp, heartbeats=False)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(actual, commands + ['payload'])


def _load_script(name, filename):
    """Import a producer script as a module (read-only; no main() run)."""
    scripts = str(ROOT / 'scripts')
    if scripts not in sys.path:
        sys.path.insert(0, scripts)
    spec = importlib.util.spec_from_file_location(name, ROOT / 'scripts' / filename)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


# A stand-in rigor detector: `mode-<key>` beside the tree's scripts/ says
# write (default) / noop (exit 0, report untouched) / fail (exit 3).
FAKE_DETECTOR = """import json, os, sys
from datetime import datetime, timezone
key = os.path.basename(__file__)[:-3]
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
mode_file = os.path.join(root, 'mode-' + key)
mode = open(mode_file).read().strip() if os.path.exists(mode_file) else 'write'
if mode == 'fail':
    sys.exit(3)
if mode == 'write':
    with open(os.path.join(root, '.report-' + key + '.json'), 'w') as fh:
        json.dump({'generated': datetime.now(timezone.utc).isoformat(),
                   'findings': [{'severity': 'high'}], 'stats': {'files_scanned': 1}}, fh)
print(key + ' measured')
"""


class HelperProducerBranches(unittest.TestCase):
    """s920 producer branches the refresh helper relies on (review D4):
    R4 rigor `--refresh-stale`, R5 matrix `--if-stale`, R3 pillar refusals,
    R7 (ii) replay currency, and the fingerprint module's own self-test.
    Every case runs against a temporary tree; nothing reads or writes the
    real tree's stores."""

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.stack = contextlib.ExitStack()
        self.addCleanup(self.stack.close)
        (self.root / 'PhysProof').mkdir()
        self.lean = self.root / 'PhysProof/A.lean'
        self.lean.write_text('theorem a : True := trivial\n')
        os.utime(self.lean, (1_000_000_000, 1_000_000_000))

    def bump(self, path, seconds=10):
        t = path.stat().st_mtime + seconds
        os.utime(path, (t, t))

    # ---- R4: rigor-summary.py --refresh-stale ---------------------------

    def rigor_tree(self):
        rigor = _load_script('rigor_summary_t', 'rigor-summary.py')
        (self.root / 'scripts').mkdir()
        for lexer in rigor.SHARED_LEXERS:
            (self.root / lexer).write_text('# lexer fixture\n')
        detectors = []
        for key in ('alpha', 'orphan-premise'):
            (self.root / 'scripts' / (key + '.py')).write_text(FAKE_DETECTOR)
            detectors.append((key, key, key + '.py', '.report-' + key + '.json', 'honesty', '?'))
        self.sorry_db = self.root / '.sorry-db'
        self.write_db([{'name': 'a', 'status': 'open', 'line': 1},
                       {'name': 'b', 'status': 'done', 'line': 2}])
        for name, value in (('PROJECT_DIR', str(self.root)), ('DETECTORS', detectors),
                            ('REPORT_PATH', str(self.root / '.rigor-suite.json'))):
            self.stack.enter_context(patch.object(rigor, name, value))
        return rigor

    def write_db(self, rows):
        self.sorry_db.write_text(json.dumps({'sorrys': rows}))

    def mode(self, key, mode):
        (self.root / ('mode-' + key)).write_text(mode)

    def refresh(self, rigor, state):
        return rigor.refresh_stale(state, log=io.StringIO())

    def test_rigor_refresh_reruns_exactly_the_detectors_whose_inputs_moved(self):
        rigor = self.rigor_tree()
        state, ran, failures = self.refresh(rigor, None)
        self.assertEqual((ran, failures), (['alpha', 'orphan-premise'], []))
        report = self.root / '.report-alpha.json'
        self.assertEqual(state['detectors']['alpha']['report_sha256'],
                         hashlib.sha256(report.read_bytes()).hexdigest())
        # Unchanged inputs: nothing re-runs and the state is reproduced.
        again, ran, failures = self.refresh(rigor, state)
        self.assertEqual((ran, failures, again), ([], [], state))
        # A .lean edit moves every detector's fingerprint.
        self.bump(self.lean)
        state, ran, failures = self.refresh(rigor, state)
        self.assertEqual((ran, failures), (['alpha', 'orphan-premise'], []))
        # orphan-premise reads .sorry-db statuses in file order: a reorder
        # re-runs it alone; a field it does not read re-runs nothing.
        self.write_db([{'name': 'a', 'status': 'open', 'line': 7},
                       {'name': 'b', 'status': 'done', 'line': 2}])
        state, ran, _ = self.refresh(rigor, state)
        self.assertEqual(ran, [])
        self.write_db([{'name': 'b', 'status': 'done', 'line': 2},
                       {'name': 'a', 'status': 'open', 'line': 7}])
        state, ran, _ = self.refresh(rigor, state)
        self.assertEqual(ran, ['orphan-premise'])
        # A report rewritten by anything else is re-measured, not trusted.
        report.write_text(report.read_text().replace('high', 'low'))
        state, ran, _ = self.refresh(rigor, state)
        self.assertEqual(ran, ['alpha'])

    def test_rigor_refresh_fails_closed(self):
        rigor = self.rigor_tree()
        state, _, failures = self.refresh(rigor, None)
        self.assertEqual(failures, [])
        self.bump(self.lean)
        self.mode('alpha', 'fail')
        _, _, failures = self.refresh(rigor, state)
        self.assertEqual(len(failures), 1)
        self.assertIn('alpha: exit 3', failures[0])
        # review D2: exit 0 with the report left as it was is a failure, and
        # the old report's sha256 is not recorded as current.
        self.mode('alpha', 'noop')
        after, _, failures = self.refresh(rigor, state)
        self.assertEqual(len(failures), 1)
        self.assertIn('was not rewritten', failures[0])
        retry, ran, _ = self.refresh(rigor, after)
        self.assertIn('alpha', ran, 'an unmeasured detector must be retried next run')
        (self.root / '.report-alpha.json').unlink()
        _, _, failures = self.refresh(rigor, state)
        self.assertIn('missing or unreadable', failures[0])

    def test_rigor_main_skips_unchanged_and_never_aggregates_a_failure(self):
        rigor = self.rigor_tree()
        suite = self.root / '.rigor-suite.json'
        argv = ['rigor-summary.py', '--refresh-stale', '--summary']

        def main():
            with patch('sys.argv', argv), contextlib.redirect_stdout(io.StringIO()), \
                    contextlib.redirect_stderr(io.StringIO()):
                return rigor.main()

        self.assertEqual(main(), 0)
        first = suite.read_bytes()
        self.assertEqual(json.loads(first)['actionable'], 2)
        self.assertEqual(main(), 0)
        self.assertEqual(suite.read_bytes(), first, 'nothing re-ran: the aggregate stays byte-identical')
        self.bump(self.lean)
        self.mode('orphan-premise', 'fail')
        self.assertEqual(main(), 1)
        self.assertEqual(suite.read_bytes(), first)

    def test_rigor_input_freshness_flags_reports_older_than_the_newest_lean(self):
        rigor = self.rigor_tree()
        lean_t = self.lean.stat().st_mtime
        iso = lambda t: __import__('datetime').datetime.fromtimestamp(
            t, __import__('datetime').timezone.utc).isoformat()
        rows = [dict(key='old', present=True, generated=iso(lean_t - 60)),
                dict(key='new', present=True, generated=iso(lean_t + 60)),
                dict(key='gone', present=False, generated=None),
                dict(key='nostamp', present=True, generated=None),
                dict(key='narrow', present=True, generated=iso(lean_t + 60),
                     scope={'metric': 'files_scanned', 'value': 0})]
        out = rigor._input_freshness(rows)
        self.assertEqual(out['stale_detectors'], ['gone', 'narrow', 'nostamp', 'old'])
        self.assertIn('generated before the newest PhysProof .lean edit', out['stale_reasons']['old'])
        self.assertIn('report missing or unreadable', out['stale_reasons']['gone'])
        self.assertIn('scanned 0 of 1 live .lean files', out['stale_reasons']['narrow'])

    # ---- R5: axiom-dependency-matrix.py --if-stale -----------------------

    def test_matrix_if_stale_skips_only_on_an_unchanged_fingerprint(self):
        mx = _load_script('axiom_dependency_matrix_t', 'axiom-dependency-matrix.py')
        matrix = self.root / '.axiom-dependency-matrix.json'
        sorry_db = self.root / '.sorry-db'
        node = {'id': 'n1', 'file': 'PhysProof/A.lean', 'blocks': ['n2'], 'blockedBy': [],
                'status': 'open'}
        sorry_db.write_text(json.dumps({'nodes': [node]}))
        (self.root / '.contagion-db').write_text(json.dumps({'chains': []}))
        for name, value in (('PROJECT_DIR', str(self.root)), ('MATRIX_PATH', str(matrix))):
            self.stack.enter_context(patch.object(mx, name, value))
        build = self.stack.enter_context(patch.object(mx, 'evidence_key', return_value='build1'))

        class Scanned(Exception):
            pass
        self.stack.enter_context(patch.object(mx, 'find_axiom_declarations', side_effect=Scanned))

        def run(*flags):
            with patch('sys.argv', ['axiom-dependency-matrix.py', '--if-stale', *flags]), \
                    contextlib.redirect_stderr(io.StringIO()):
                try:
                    mx.main()
                except Scanned:
                    return 'scanned'
                return 'skipped'

        self.assertEqual(run(), 'scanned', 'no matrix yet')
        matrix.write_text('{broken')
        self.assertEqual(run(), 'scanned', 'unreadable matrix')
        matrix.write_text(json.dumps({'inputs_fingerprint': mx.inputs_fingerprint()}))
        before = matrix.read_bytes()
        self.assertEqual(run(), 'skipped')
        self.assertEqual(matrix.read_bytes(), before)
        self.assertEqual(run('--summary'), 'scanned', 'stdout modes always measure')
        sorry_db.write_text(json.dumps({'nodes': [dict(node, status='done')]}))
        self.assertEqual(run(), 'skipped', 'a .sorry-db field the matrix does not read')
        sorry_db.write_text(json.dumps({'nodes': [dict(node, blockedBy=['n0'])]}))
        self.assertEqual(run(), 'skipped', 'dashboard edges do not establish proof dependence')
        build.return_value = 'build2'
        self.assertEqual(run(), 'scanned', 'a rebuilt proof environment invalidates evidence')
        matrix.write_text(json.dumps({'inputs_fingerprint': mx.inputs_fingerprint()}))
        build.side_effect = RuntimeError('unbuilt tree')
        with self.assertRaisesRegex(RuntimeError, 'unbuilt tree'):
            run()
        build.side_effect = None
        self.bump(self.lean)
        self.assertEqual(run(), 'scanned', 'a .lean edit')

    # ---- R3: pillar-progress.py refusals ---------------------------------

    def test_pillar_progress_never_overwrites_its_store_on_a_degenerate_input(self):
        pp = _load_script('pillar_progress_t', 'pillar-progress.py')
        store = self.root / '.pillar-progress.json'
        sorry_db = self.root / '.sorry-db'
        reports = {}
        for name, value in (('PROGRESS_PATH', store), ('SORRY_DB_PATH', sorry_db)):
            self.stack.enter_context(patch.object(pp, name, value))
        self.stack.enter_context(patch.object(pp, '_load_criteria', return_value={
            'pillars': {'ym': {'name': 'Yang-Mills'}, 'ifb': {'name': 'It from Bit'}}}))
        self.stack.enter_context(patch.object(pp, '_audit_pillar', side_effect=lambda k: reports[k]))

        def main():
            with patch('sys.argv', ['pillar-progress.py']), \
                    contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
                return pp.main()

        good = {'verdict': 'BLOCKED', 'blocker_count': 2}
        store.write_text('{"prior": true}')
        for label, db in (('missing', None), ('not JSON', '{broken'), ('no rows', '{"sorrys": []}'),
                          ('rows not a list', '{"sorrys": "x"}')):
            with self.subTest(db=label):
                if db is None:
                    sorry_db.unlink(missing_ok=True)
                else:
                    sorry_db.write_text(db)
                reports.update(ym=good, ifb=good)
                self.assertEqual(main(), 2)
                self.assertEqual(store.read_text(), '{"prior": true}')
        sorry_db.write_text(json.dumps({'sorrys': [{'name': 'a', 'status': 'open'}]}))
        for label, bad in (('crash', {'error': 'timed out', 'blockers': []}), ('no verdict', {}),
                           ('unknown verdict', {'verdict': 'MAYBE', 'blocker_count': 0}),
                           ('bool count', {'verdict': 'SHAPED', 'blocker_count': True}),
                           ('not a report', [])):
            with self.subTest(audit=label):
                reports.update(ym=good, ifb=bad)
                self.assertEqual(main(), 1)
                self.assertEqual(store.read_text(), '{"prior": true}')
        reports.update(ym=good, ifb={'verdict': 'SHAPED', 'blocker_count': 0})
        self.assertEqual(main(), 0)
        written = json.loads(store.read_text())['pillars']
        self.assertEqual((written['ym']['current_blockers'], written['ifb']['progress_pct']), (2, 100.0))

    # ---- R7 (ii): replay receipt currency ------------------------------------

    def test_replay_receipt_is_current_only_for_the_artifacts_it_replayed(self):
        obs = _load_script('progress_observatory_t', 'build-progress-observatory.py')
        fp, other = 'a' * 64, 'b' * 64
        clean = fp + '\n2026-10-01T00:00:00Z\nEnvironment replay: CLEAN (450 verified)'
        errors = fp + '\n2026-10-01T00:00:00Z\nEnvironment replay: 3 ERRORS detected'
        self.assertEqual(obs.replay_evidence(clean, 'head')['status'], 'partial')
        self.assertEqual(obs.replay_evidence(clean, 'head', fp)['status'], 'partial')
        cannot = obs.replay_evidence(clean, 'head', None)
        self.assertEqual(cannot['status'], 'unavailable')
        self.assertIn('could not be computed', cannot['detail'])
        moved = obs.replay_evidence(clean, 'head', other)
        self.assertEqual(moved['status'], 'stale')
        self.assertIn('replay verified artifacts since rebuilt', moved['detail'])
        # review D3: a receipt that was not clean never reads as verified.
        for current in (fp, other, None):
            with self.subTest(current=current):
                e = obs.replay_evidence(errors, 'head', current)
                self.assertEqual(e['status'], 'unavailable')
                self.assertNotIn('verified artifacts', e['detail'])
        self.assertEqual(obs.replay_evidence('no receipt', 'head', fp)['status'], 'unavailable')

    # ---- §1.3: the fingerprint module's own self-test ------------------------

    def test_input_fingerprint_self_test_passes(self):
        result = subprocess.run([sys.executable, str(ROOT / 'scripts/_input_fingerprint.py'), '--self-test'],
                                capture_output=True, text=True, timeout=120)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)

if __name__ == '__main__': unittest.main()
