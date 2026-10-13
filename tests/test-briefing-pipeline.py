#!/usr/bin/env python3
"""Behavioral briefing regressions. Only disposable fixture files are mutated."""
from __future__ import annotations

import contextlib
import datetime as dt
import importlib.util
import io
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time
import unittest
from unittest import mock

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = Path(os.environ.get('BRIEFING_TEST_SOURCE_DIR', ROOT / 'scripts'))
sys.path.insert(0, str(ROOT / 'scripts'))


def load(name, root):
    spec = importlib.util.spec_from_file_location(name, SCRIPTS / (name + '.py'))
    module = importlib.util.module_from_spec(spec)
    with mock.patch.dict(os.environ, {'PROJECT_DIR': str(root)}, clear=True):
        spec.loader.exec_module(module)
    return module


class BriefingPipelineTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix='briefing-pipeline-')
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        (self.root / 'scripts').mkdir()
        (self.root / '.session-number').write_text('17')
        self.composer = load('compose-briefing', self.root)

    def test_missing_build_never_claims_clean_or_current_verdict(self):
        text = self.composer.s_build_status()
        self.assertIn('UNVERIFIED', text)
        self.assertNotIn('compiles cleanly', text)
        self.assertNotIn('verdict for HEAD', text)
        self.assertIn('unverified', self.composer.s_instructions('JOURNAL/session-017.md'))

    def test_log_without_exit_is_not_build_success(self):
        (self.root / '.last-build-output').write_text('still building\n')
        composer = load('compose-briefing', self.root)
        self.assertEqual(composer.BUILD_STATUS_SOURCE, 'unknown')
        self.assertIn('UNVERIFIED', composer.s_build_status())

    def test_exit_without_log_is_not_build_success(self):
        (self.root / '.last-build-output.exit').write_text('0')
        self.assertEqual(load('compose-briefing', self.root).BUILD_STATUS_SOURCE, 'unknown')

    def test_disk_build_is_historical_and_scoped_to_project(self):
        (self.root / '.last-build-output.exit').write_text('1')
        (self.root / '.last-build-output').write_text('error: intentional fixture\n')
        composer = load('compose-briefing', self.root)
        self.assertEqual(composer.ERRORS, 1)
        self.assertIn('no commit match', composer.s_build_status())

    def test_project_default_from_outside_checkout(self):
        # Import a copy from a project while cwd contains contradictory evidence.
        target = self.root / 'scripts' / 'compose-briefing.py'
        shutil.copyfile(SCRIPTS / target.name, target)
        (self.root / '.last-build-output.exit').write_text('1')
        (self.root / '.last-build-output').write_text('error: owned project\n')
        outside = self.root / 'outside'
        outside.mkdir()
        (outside / '.last-build-output.exit').write_text('0')
        (outside / '.last-build-output').write_text('no errors\n')
        code = 'import runpy; d=runpy.run_path(' + repr(str(target)) + '); print(d["ERRORS"])'
        result = subprocess.run([sys.executable, '-c', code], cwd=outside,
                                env={'PATH': os.environ['PATH']}, capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.strip(), '1')

    def test_helper_failure_with_stdout_remains_visible(self):
        (self.root / 'scripts' / 'probe.py').write_text(
            'import sys\nprint("partial report")\nprint("source unreadable", file=sys.stderr)\nsys.exit(7)\n')
        for output in [self.composer.run_helper('probe.py'),
                       self.composer.section_or_generate('absent', ('probe.py',))]:
            self.assertIn('exit 7', output)
            self.assertIn('source unreadable', output)
            self.assertIn('partial report', output)

    def test_direct_compose_cannot_consume_unscoped_scanner_cache(self):
        self.composer.TMPDIR_SESSION = self.root
        (self.root / 'priority.out').write_text('foreign session result')
        self.assertEqual(self.composer.read_section('priority'), '')
        self.assertIn('not run', self.composer.s_integrity())
        self.composer.HAS_PRECOMPUTED_SECTIONS = True
        self.assertEqual(self.composer.read_section('priority'), 'foreign session result')

    def test_wrong_shaped_sorry_db_is_unavailable_instead_of_crashing(self):
        (self.root / '.sorry-db').write_text('[1, 2]')
        composer = load('compose-briefing', self.root)
        self.assertIsNone(composer.get_sorry_db())

    def test_helper_timeout_and_missing_script_remain_visible(self):
        with mock.patch.object(self.composer.subprocess, 'run', side_effect=subprocess.TimeoutExpired('probe', 3)):
            self.assertIn('timed out', self.composer.section_or_generate('missing', ('probe.py',), 3))
        self.assertIn('failed with exit', self.composer.run_helper('absent.py'))

    def regime_fixture(self, regime='HOUSEKEEPING', code=1, *, write=True, stderr='', crash=False, delay=0):
        payload = {'regime': regime, 'confidence': 'high', 'reason': 'fixture classification',
                   'attackable': 1 if regime == 'PROOF' else 0, 'fatigued': 0,
                   'permanent': 0, 'housekeeping_signals': []}
        script = ('import json,pathlib,sys,time\n'
                  'with open("producer-order", "a") as stream: stream.write("regime-start\\n")\n'
                  f'time.sleep({delay})\n')
        if write:
            script += 'pathlib.Path(sys.argv[sys.argv.index("--write-json")+1]).write_text(' + repr(json.dumps(payload)) + ')\n'
        script += f'print("**Regime: {regime}**  — fixture classification", flush=True)\n'
        if stderr:
            script += f'print({stderr!r}, file=sys.stderr)\n'
        script += 'with open("producer-order", "a") as stream: stream.write("regime-finish\\n")\n'
        script += 'raise RuntimeError("injected exception")\n' if crash else f'sys.exit({code})\n'
        (self.root / 'scripts/regime-detect.py').write_text(script)
        self.composer._HELPER_CACHE.clear()

    def test_regime_informational_exit_codes_have_matching_fresh_payloads(self):
        for regime, code in [('PROOF', 0), ('HOUSEKEEPING', 1), ('LAND', 2)]:
            with self.subTest(regime=regime):
                self.regime_fixture(regime, code)
                output = self.composer.s_regime()
                self.assertNotIn('failed', output)
                self.assertIn(f'**Regime: {regime}**', output)
                self.assertTrue(self.composer._REGIME_READY)
                self.assertEqual(json.loads((self.root / '.regime.json').read_text())['regime'], regime)
                self.assertEqual(list(self.root.glob('.regime-compose-*')), [])

    def test_regime_nonzero_is_not_exempt_without_valid_current_payload(self):
        for kwargs in [dict(write=False), dict(regime='LAND', code=1), dict(code=3),
                       dict(stderr='write-json failed'), dict(crash=True)]:
            with self.subTest(kwargs=kwargs):
                # A prior valid file must never satisfy the current invocation.
                (self.root / '.regime.json').write_text('{"regime":"HOUSEKEEPING"}')
                self.regime_fixture(**kwargs)
                output = self.composer.s_regime()
                self.assertIn('failed', output)
                self.assertFalse(self.composer._REGIME_READY)
                self.assertEqual(json.loads((self.root / '.regime.json').read_text())['regime'], 'regime_error')

    def test_regime_timeout_remains_failure_and_invalidates_prior_classification(self):
        self.regime_fixture(delay=1)
        output = self.composer._execute_helper('regime-detect.py', ('--write-json', str(self.root / '.regime.json')), 0.01)
        self.assertIn('failed', output)
        self.assertFalse(self.composer._REGIME_READY)
        self.assertEqual(json.loads((self.root / '.regime.json').read_text())['regime'], 'regime_error')

    def test_regime_rejects_bad_schema_even_with_matching_code_and_heading(self):
        self.regime_fixture()
        path = self.root / 'scripts/regime-detect.py'
        path.write_text(path.read_text().replace('"confidence": "high"', '"confidence": 17'))
        self.assertIn('failed', self.composer.s_regime())
        self.assertFalse(self.composer._REGIME_READY)

    def test_objective_cannot_use_old_regime_when_failed_state_cannot_be_written(self):
        self.regime_fixture(crash=True)
        (self.root / '.regime.json').write_text('{"regime":"LAND"}')
        with mock.patch.object(self.composer, 'atomic_write_text', side_effect=OSError('fixture read-only state')):
            self.assertIn('failed', self.composer.s_regime())
        self.assertEqual(self.composer._session_objective_data()['regime'], 'regime_error')

    def test_failed_regime_does_not_run_governance_against_prior_state(self):
        self.regime_fixture(crash=True)
        (self.root / 'scripts/governance-state.py').write_text('from pathlib import Path\nPath("governance-ran").touch()\n')
        self.assertIn('Governance unavailable', self.composer.s_governance())
        self.assertFalse((self.root / 'governance-ran').exists())

    def test_compose_waits_for_regime_and_audits_after_governance(self):
        self.regime_fixture('PROOF', 0, delay=0.15)
        (self.root / '.regime.json').write_text('{"regime":"LAND"}')
        (self.root / 'scripts/governance-state.py').write_text(
            'import json,pathlib\n'
            'regime=json.loads(pathlib.Path(".regime.json").read_text())["regime"]\n'
            'print("Governance regime: " + regime)\n'
            'pathlib.Path("governance-ran").touch()\n'
            'with open("producer-order", "a") as stream: stream.write("governance\\n")\n')
        (self.root / 'scripts/briefing-self-audit.py').write_text(
            'import pathlib\n'
            'assert pathlib.Path("governance-ran").exists(), "audited before producer finished"\n'
            'print("Audit observed completed governance")\n'
            'with open("producer-order", "a") as stream: stream.write("self-audit\\n")\n')
        with contextlib.ExitStack() as stack:
            stack.enter_context(mock.patch.object(self.composer, 'emit'))
            for name in dir(self.composer):
                if name.startswith('s_') and callable(getattr(self.composer, name)) and name not in {'s_regime', 's_governance', 's_self_audit'}:
                    stack.enter_context(mock.patch.object(self.composer, name, return_value=f'Fixture {name}'))
            text = self.composer.compose()
        self.assertIn('Governance regime: PROOF', text)
        self.assertNotIn('Governance regime: LAND', text)
        self.assertIn('Audit observed completed governance', (self.root / '.session-briefing.self-audit.md').read_text())
        self.assertEqual((self.root / 'producer-order').read_text().splitlines(),
                         ['regime-start', 'regime-finish', 'governance', 'self-audit'])

    def test_current_continuity_contract(self):
        text = self.composer.s_instructions('JOURNAL/session-017.md')
        self.assertNotIn('25-40', text)
        self.assertNotIn('12+', text)
        self.assertIn('Workers submit', text)
        self.assertIn('authored capsule', text)

    def test_document_existence_uses_selected_project(self):
        with mock.patch.dict(os.environ, {'PHYSPROOF_DOC_TOPICS': 'lifecycle'}):
            text = self.composer.s_mandatory_docs()
        self.assertIn('`AGENTS.md` (0 bytes) — MISSING', text)
        self.assertIn('docs/SESSION-PROTOCOL.md', text)

    def test_unknown_topic_does_not_silently_shrink_contract(self):
        with mock.patch.dict(os.environ, {'PHYSPROOF_DOC_TOPICS': 'misspelled-scope'}):
            with self.assertRaises(ValueError):
                self.composer.s_mandatory_docs()

    def test_sidecar_write_failure_preserves_existing_file(self):
        target = self.root / 'tier.md'
        target.write_text('last good')
        with mock.patch.object(self.composer.os, 'replace', side_effect=OSError('fixture full disk')):
            with self.assertRaises(OSError):
                self.composer.write_lazy_tier('tier.md', 'REFERENCE', [('Example', 'new')])
        self.assertEqual(target.read_text(), 'last good')
        self.assertEqual(list(self.root.glob('tier.md.*.tmp')), [])

    def test_self_audit_validates_db_json(self):
        (self.root / '.sorry-db').write_text('{bad json')
        (self.root / '.contagion-db').write_text('17')
        audit = load('briefing-self-audit', self.root)
        output = io.StringIO()
        with mock.patch.object(sys, 'argv', ['audit', '--project-dir', str(self.root)]), contextlib.redirect_stdout(output):
            self.assertEqual(audit.main(), 0)
        self.assertIn('**INVALID:** `.sorry-db`', output.getvalue())
        self.assertIn('**INVALID:** `.contagion-db`', output.getvalue())

    def test_governance_producer_failure_is_visible(self):
        (self.root / '.governance-open-incomplete').write_text('temporal failed')
        with mock.patch.object(self.composer, 'run_helper', return_value='old governance result'):
            self.assertIn('GOVERNANCE START INCOMPLETE', self.composer.s_governance())
        audit = load('briefing-self-audit', self.root)
        output = io.StringIO()
        with mock.patch.object(sys, 'argv', ['audit', '--project-dir', str(self.root)]), contextlib.redirect_stdout(output):
            self.assertEqual(audit.main(), 0)
        self.assertIn('GOVERNANCE START INCOMPLETE', output.getvalue())

    def test_self_audit_receives_original_compose_start(self):
        (self.root / 'JOURNAL').mkdir()
        (self.root / 'JOURNAL/session-017.md').write_text('authored result')
        audit = load('briefing-self-audit', self.root)
        output = io.StringIO()
        args = ['audit', '--project-dir', str(self.root), '--compose-started', str(time.time() - 60)]
        with mock.patch.object(sys, 'argv', args), contextlib.redirect_stdout(output):
            self.assertEqual(audit.main(), 0)
        self.assertIn('CARRYFORWARD RACE LIKELY', output.getvalue())

    def doctor(self, log):
        module = load('compose-briefing-doctor', self.root)
        module.CRASH_LOG = self.root / 'crash.log'
        module.CRASH_LOG.write_text(log)
        module.COMPOSER = SCRIPTS / 'compose-briefing.py'
        module.PREV_BRIEFING = self.root / 'prev.md'
        output = io.StringIO()
        with contextlib.redirect_stdout(output):
            rc = module.main(['--json'])
        return rc, json.loads(output.getvalue()), module

    def test_doctor_handles_syntax_error_without_traceback(self):
        rc, diagnostic, _ = self.doctor('  File "compose.py", line 12\n    if broken\n             ^\nSyntaxError: expected colon\n')
        self.assertEqual(rc, 1)
        self.assertEqual(diagnostic['classification']['name'], 'broken-composer')
        self.assertEqual(diagnostic['exception']['line'], '12')

    def test_doctor_handles_trailing_output_and_import_subclass(self):
        rc, diagnostic, _ = self.doctor('Traceback (most recent call last):\n  File "compose.py", line 3, in main\n    import missing\nModuleNotFoundError: missing\nfalling back to previous briefing\n')
        self.assertEqual(rc, 1)
        self.assertEqual(diagnostic['classification']['name'], 'missing-import')

    def test_doctor_unknown_stderr_never_claims_clean(self):
        rc, diagnostic, doctor = self.doctor('Killed\n')
        self.assertEqual(rc, 2)
        self.assertNotIn('ran clean', doctor.report_text(diagnostic))

    def manifest_fixture(self):
        module = load('sync-briefing-doc', self.root)
        module.COMPOSER = self.root / 'composer.py'
        module.MANIFEST = self.root / 'manifest.json'
        module.DOC = self.root / 'doc.md'
        module.COMPOSER.write_text('def unrelated():\n    brief_blocks.append(("Noise", ""))\ndef compose():\n    brief_blocks.append(("Core", ""))\n')
        module.MANIFEST.write_text(json.dumps({'count': 1, 'sections': [{'tier': 'BRIEF', 'title': 'Core'}]}))
        module.DOC.write_text('The composer renders 1 `##` sections.')
        return module

    def test_manifest_extracts_only_compose_and_checks_counts(self):
        module = self.manifest_fixture()
        self.assertEqual(module.extract_sections(), [('BRIEF', 'Core')])
        module.MANIFEST.write_text(json.dumps({'count': 9, 'sections': [{'tier': 'BRIEF', 'title': 'Core'}]}))
        output = io.StringIO()
        with mock.patch.object(sys, 'argv', ['sync', '--check']), contextlib.redirect_stdout(output):
            self.assertEqual(module.main(), 1)
        self.assertIn('manifest count 9', output.getvalue())

    def test_manifest_doc_count_and_bad_schema_are_diagnostics(self):
        module = self.manifest_fixture()
        module.DOC.write_text('The composer renders 99 `##` sections.')
        with mock.patch.object(sys, 'argv', ['sync', '--check']), contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(module.main(), 1)
        module.MANIFEST.write_text('[]')
        with mock.patch.object(sys, 'argv', ['sync', '--check']), contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(module.main(), 1)

    def marker_fixture(self):
        (self.root / '.state').mkdir()
        (self.root / '.session-briefing.md').write_text('# Session 17 Briefing — fixture\n')
        archive = self.root / 'JOURNAL/events/17'
        archive.mkdir(parents=True)
        (self.root / 'scripts/emit.sh').write_text('echo "$PHYSPROOF_SESSION_ID:$*" >> emitted\n')
        return archive

    def marker(self, *args, env_extra=None):
        env = {'PATH': os.environ['PATH'], 'PHYSPROOF_SESSION_ID': '17'}
        env.update(env_extra or {})
        return subprocess.run(['bash', str(SCRIPTS / 'mark-briefing-ingested.sh'), *args],
                              cwd=self.root, env=env, capture_output=True, text=True, timeout=10)

    def test_verify_empty_archive_fails_without_writes(self):
        self.marker_fixture()
        result = self.marker('--verify')
        self.assertEqual(result.returncode, 1, result.stderr)
        self.assertIn('HANDSHAKE_INCOMPLETE', result.stdout)
        self.assertFalse((self.root / '.state/stamps').exists())
        self.assertFalse((self.root / 'emitted').exists())

    def test_verify_accepts_dated_event_across_midnight(self):
        archive = self.marker_fixture()
        start = dt.datetime(2026, 1, 1, 23, 59, tzinfo=dt.timezone.utc)
        os.utime(self.root / '.session-briefing.md', (start.timestamp(), start.timestamp()))
        (archive / 'event.json').write_text(json.dumps({'type': 'strategy', 'session_id': '17',
                                                      'timestamp': '2026-01-02T00:01:00+00:00'}))
        result = self.marker('--verify')
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn('HANDSHAKE_OK', result.stdout)

    def test_other_session_and_dateless_events_do_not_count(self):
        archive = self.marker_fixture()
        (self.root / 'JOURNAL/activity.log').write_text('[23:59:59] strategy foreign | wrong session\n')
        (archive / 'event.json').write_text(json.dumps({'type': 'strategy', 'session_id': '18',
                                                      'timestamp': dt.datetime.now(dt.timezone.utc).isoformat()}))
        result = self.marker('--verify')
        self.assertEqual(result.returncode, 1)
        self.assertIn('HANDSHAKE_INCOMPLETE', result.stdout)

    def test_marker_rejects_unknown_args_before_mutation(self):
        self.marker_fixture()
        result = self.marker('--verfiy')
        self.assertEqual(result.returncode, 2)
        self.assertFalse((self.root / '.state/stamps').exists())
        self.assertFalse((self.root / 'emitted').exists())

    def test_explicit_session_matches_emission_and_briefing(self):
        self.marker_fixture()
        result = self.marker(env_extra={'SESSION_ID': '16'})
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('17:strategy session_17', (self.root / 'emitted').read_text())
        self.assertNotIn('may now launch', result.stdout)
        self.assertNotIn('SVG auto-emitted', result.stdout)

    def test_mismatching_session_cannot_stamp(self):
        self.marker_fixture()
        result = self.marker(env_extra={'PHYSPROOF_SESSION_ID': '18'})
        self.assertEqual(result.returncode, 1)
        self.assertFalse((self.root / '.state/stamps').exists())

    def reading_marker_fixture(self, topics='lifecycle,briefing,governance,coordination'):
        self.marker_fixture()
        for name in ['verify-docs-read.py', 'mandatory_docs.py']:
            shutil.copyfile(SCRIPTS / name, self.root / 'scripts' / name)
        import mandatory_docs
        selected = topics.split(',') if topics else []
        files = mandatory_docs.session_tier(selected)
        for name in files:
            path = self.root / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text('Synthetic documentation control.\n' * 8)
        (self.root / '.session-briefing.md').write_text(
            '# Session 17 Briefing — fixture\nSelected topics: ' +
            (topics.replace(',', ', ') if topics else 'core only; select topics before specialist work') + '\n')
        transcript = self.root / 'caller.jsonl'
        transcript.write_text(''.join(json.dumps({'type': 'assistant', 'message': {'content': [
            {'type': 'tool_use', 'name': 'Read', 'input': {'file_path': str(self.root / name)}}]}}) + '\n'
            for name in files))
        home = self.root / 'home'
        peer = home / '.claude/projects' / ('-' + str(self.root).replace('/', '-').lstrip('-'))
        peer.mkdir(parents=True)
        shutil.copyfile(transcript, peer / 'compliant-peer.jsonl')
        return transcript, {'HOME': str(home), 'PYTHONDONTWRITEBYTECODE': '1'}, len(files)

    def assert_marker_unverified(self, result):
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('UNDETERMINED', result.stdout)
        self.assertIn('UNVERIFIED', result.stdout)
        self.assertNotIn('CONTRACT MET:', result.stdout)
        self.assertTrue((self.root / '.state/stamps/briefing-ingested').is_file())
        emitted = (self.root / 'emitted').read_text()
        self.assertIn('17:strategy session_17', emitted)
        self.assertIn('17:session_start session_17', emitted)

    def test_marker_without_caller_never_samples_compliant_peer(self):
        _, env, _ = self.reading_marker_fixture()
        self.assert_marker_unverified(self.marker(env_extra=env))
        self.assertIn('No peer transcript was sampled', self.marker(env_extra=env).stdout)

    def test_marker_supported_caller_uses_full_briefing_route(self):
        transcript, env, count = self.reading_marker_fixture()
        self.assertGreater(count, 4)
        result = self.marker('--transcript', str(transcript), env_extra=env)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn(f'CONTRACT MET: {count}/{count}', result.stdout)
        self.assertIn('Advisory topic scope: lifecycle, briefing, governance, coordination', result.stdout)
        self.assertIn('no dispatch permission', result.stdout)
        self.assertNotIn('what the agent-dispatch gate will say', result.stdout)

    def test_marker_core_only_is_explicit_and_supported(self):
        transcript, env, count = self.reading_marker_fixture(topics='')
        result = self.marker('--transcript', str(transcript), env_extra={**env, 'PHYSPROOF_DOC_TOPICS': ''})
        self.assertIn(f'CONTRACT MET: {count}/{count}', result.stdout)
        self.assertIn('Advisory topic scope: core only', result.stdout)

    def test_marker_missing_codex_and_malformed_callers_are_unverified(self):
        transcript, env, _ = self.reading_marker_fixture()
        for raw in [None, '{"type":"response_item","payload":{"type":"custom_tool_call","name":"exec","input":"opaque"}}\n',
                    '[]\n', '{invalid JSON\n']:
            with self.subTest(raw=raw):
                if raw is None:
                    transcript.unlink(missing_ok=True)
                else:
                    transcript.write_text(raw)
                self.assert_marker_unverified(self.marker('--transcript', str(transcript), env_extra=env))

    def test_marker_empty_or_malformed_topic_rows_cannot_shrink_to_core(self):
        transcript, env, _ = self.reading_marker_fixture(topics='')
        for topics in ['', '   ', ',', ' , , ', 'proof,', ',proof', 'proof, ,lifecycle']:
            with self.subTest(topics=topics):
                (self.root / '.session-briefing.md').write_text(
                    '# Session 17 Briefing — fixture\nSelected topics: ' + topics + '\n')
                self.assert_marker_unverified(self.marker('--transcript', str(transcript), env_extra=env))

    def test_marker_incomplete_caller_cannot_borrow_peer_reads(self):
        transcript, env, _ = self.reading_marker_fixture()
        transcript.write_text('{"type":"assistant","message":{"content":[{"type":"text","text":"Synthetic zero-read control"}]}}\n')
        result = self.marker('--transcript', str(transcript), env_extra=env)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('CONTRACT NOT MET:', result.stdout)
        self.assertNotIn('CONTRACT MET:', result.stdout)

    def test_marker_scope_mismatch_and_unavailable_scope_remain_unverified(self):
        transcript, env, _ = self.reading_marker_fixture()
        for topics in ['', 'proof', 'invalid-topic']:
            with self.subTest(topics=topics):
                self.assert_marker_unverified(self.marker('--transcript', str(transcript),
                    env_extra={**env, 'PHYSPROOF_DOC_TOPICS': topics}))
        (self.root / '.session-briefing.md').write_text('# Session 17 Briefing — missing scope fixture\n')
        self.assert_marker_unverified(self.marker('--transcript', str(transcript), env_extra=env))

    def test_marker_verifier_failure_or_mismatched_claim_cannot_confirm(self):
        transcript, env, count = self.reading_marker_fixture()
        verifier = self.root / 'scripts/verify-docs-read.py'
        success = {'status': 'ok', 'transcript_format': 'claude', 'transcript': str(transcript),
                   'mandated': count, 'read': count, 'partial_count': 0, 'unread_count': 0,
                   'partial': [], 'unread': []}
        for verdict, code in [(success, 1), ({**success, 'transcript': str(self.root / 'peer.jsonl')}, 0),
                              ({**success, 'mandated': 4, 'read': 4}, 0),
                              ({**success, 'read': True}, 0), ([], 0)]:
            with self.subTest(verdict=verdict, code=code):
                verifier.write_text('import json,sys\nprint(json.dumps(' + repr(verdict) + '))\nsys.exit(' + str(code) + ')\n')
                self.assert_marker_unverified(self.marker('--transcript', str(transcript), env_extra=env))
        verifier.write_text('print("CONTRACT MET: forged failing stdout")\nraise RuntimeError("synthetic failure")\n')
        self.assert_marker_unverified(self.marker('--transcript', str(transcript), env_extra=env))
        verifier.unlink()
        self.assert_marker_unverified(self.marker('--transcript', str(transcript), env_extra=env))

    def test_marker_bad_transcript_options_fail_before_mutation(self):
        self.marker_fixture()
        for args in [('--transcript',), ('--transcript', '--verify'), ('--verify', '--transcript', 'caller.jsonl')]:
            with self.subTest(args=args):
                result = self.marker(*args)
                self.assertEqual(result.returncode, 2)
                self.assertFalse((self.root / '.state/stamps').exists())
                self.assertFalse((self.root / 'emitted').exists())


if __name__ == '__main__':
    unittest.main()
