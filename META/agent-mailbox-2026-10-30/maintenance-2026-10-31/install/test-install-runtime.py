#!/usr/bin/env python3
"""Isolated rollout failure controls; never invokes a live mailbox hook."""
import contextlib
import hashlib
import importlib.util
import io
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('rollout', HERE / 'install-runtime.py')
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)


def document(agent):
    old = ' '.join(['python3', str(m.RUNTIME), '--state', str(m.STATE), 'hook', '--agent', agent])
    hook = {'type': 'command', 'command': old, 'timeout': 5}
    foreign = {'type': 'command', 'command': 'echo foreign', 'timeout': 17}
    if agent == 'claude':
        return {'unrelated': {'a': [1, 2]}, 'hooks': {
            e: [{'hooks': [dict(hook), dict(foreign)]}]
            for e in ('UserPromptSubmit', 'PostToolUse', 'Stop')}}
    return {'foreign': foreign, 'physproof-agent-mailbox': {'PreInvocation': [hook]}}


class RolloutTests(unittest.TestCase):
    def test_foreign_settings_and_idempotence(self):
        for agent in ('claude', 'gemini'):
            old = document(agent)
            transformed, n = m.patch_hooks(old, agent)
            self.assertEqual(n, 3 if agent == 'claude' else 1)
            self.assertEqual(m.patch_hooks(transformed, agent)[0], transformed)
            def restore(x):
                if isinstance(x, dict):
                    for k, v in x.items():
                        if k == 'command' and v == m.hook_command(agent):
                            x[k] = ' '.join(['python3', str(m.RUNTIME), '--state', str(m.STATE), 'hook', '--agent', agent])
                        else:
                            restore(v)
                elif isinstance(x, list):
                    for v in x:
                        restore(v)
            restore(transformed)
            self.assertEqual(transformed, old)

    def test_missing_error_and_success(self):
        with tempfile.TemporaryDirectory(prefix='mailbox-install-test-') as td:
            root = Path(td)
            for name, code in [('missing', None), ('error', 'raise SystemExit(2)'),
                               ('partial-error', 'print("partial"); raise SystemExit(2)'),
                               ('success', 'print("{}")')]:
                runtime = root / (name + '.py')
                if code is not None:
                    runtime.write_text(code)
                r = subprocess.run(['/bin/sh', '-c', m.hook_command('claude', runtime, root)],
                                   capture_output=True, text=True, timeout=5)
                self.assertEqual(r.returncode, 0)
                self.assertEqual(json.loads(r.stdout), {})

    def test_timeout_even_when_term_is_ignored(self):
        with tempfile.TemporaryDirectory(prefix='mailbox-install-test-') as td:
            root = Path(td)
            runtime = root / 'ignore-term.py'
            runtime.write_text('import signal,time\nprint("partial", flush=True)\nsignal.signal(signal.SIGTERM, signal.SIG_IGN)\ntime.sleep(30)\n')
            r = subprocess.run(['/bin/sh', '-c', m.hook_command('gemini', runtime, root)],
                               capture_output=True, text=True, timeout=4.8)
            self.assertEqual(r.returncode, 0)
            self.assertEqual(json.loads(r.stdout), {})

    def test_concurrent_input_drift(self):
        with tempfile.TemporaryDirectory(prefix='mailbox-install-test-') as td:
            target = Path(td) / 'settings'
            target.write_bytes(b'foreign')
            with self.assertRaises(RuntimeError):
                m.atomic_replace(target, b'old', b'new', 0o600)
            self.assertEqual(target.read_bytes(), b'foreign')

    def test_partial_failure_retains_complete_receipt(self):
        with tempfile.TemporaryDirectory(prefix='mailbox-install-test-') as td:
            root = Path(td)
            runtime = root / 'runtime.py'
            runtime.write_text('old runtime')
            source = root / 'source.py'
            source.write_text('print("{}")')
            cfgs = {a: root / (a + '.json') for a in ('claude', 'gemini')}
            state = root / 'state'
            state.mkdir()
            receipt = root / 'receipt.json'
            with patch.object(m, 'RUNTIME', runtime), patch.object(m, 'STATE', state), patch.object(m, 'CONFIGS', cfgs):
                for a, p in cfgs.items():
                    p.write_text(json.dumps(document(a)))
                argv = ['install-runtime.py', '--source', str(source), '--expected-source-sha',
                        hashlib.sha256(source.read_bytes()).hexdigest(), '--receipt', str(receipt), '--apply']
                real_replace = m.atomic_replace
                def replace(path, old, new, mode):
                    if path == cfgs['gemini']:
                        raise RuntimeError('injected second-file failure')
                    real_replace(path, old, new, mode)
                with patch.object(sys, 'argv', argv), patch.object(m, 'atomic_replace', replace), contextlib.redirect_stdout(io.StringIO()):
                    with self.assertRaises(RuntimeError):
                        m.main()
                data = json.loads(receipt.read_text())
                self.assertEqual(len(data['changes']), 3)
                self.assertEqual([c['applied'] for c in data['changes']], [True, False, False])
                self.assertIn('gemini.json', data['failure']['phase'])
                self.assertTrue(Path(data['private_backup_directory']).is_dir())
                for c in data['changes'][:2]:
                    self.assertEqual(Path(c['backup']).stat().st_mode & 0o777, 0o600)
                self.assertEqual(runtime.read_text(), 'old runtime')


if __name__ == '__main__':
    unittest.main(verbosity=2)
