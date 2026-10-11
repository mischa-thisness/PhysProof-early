#!/usr/bin/env python3
"""Check the real build wrapper with a gated Lake stand-in, never a Lean build."""
import fcntl
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time
import unittest


ROOT = Path(__file__).resolve().parents[1]
LAKE = r'''#!/usr/bin/env python3
from pathlib import Path
import os
import sys
import time
source = Path('source').read_text()
with open('invocations', 'a') as stream:
    stream.write(source + '\n')
if os.environ.get('HOLD_FIRST') == '1':
    Path('started').touch()
    until = time.monotonic() + 10
    while not Path('release').exists():
        if time.monotonic() > until:
            sys.exit(98)
        time.sleep(0.01)
print('Lake checked ' + source)
sys.exit(9 if source == 'fail' else 0)
'''


class BuildWaiters(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix='physproof-build-waiter-')
        self.addCleanup(self.tmp.cleanup)
        self.repo = Path(self.tmp.name)
        (self.repo / 'scripts').mkdir()
        (self.repo / 'bin').mkdir()
        shutil.copyfile(ROOT / 'scripts/lake-build.sh', self.repo / 'scripts/lake-build.sh')
        (self.repo / 'scripts/build-status.py').write_text('')
        (self.repo / 'bin/lake').write_text(LAKE)
        (self.repo / 'bin/lake').chmod(0o755)
        self.env = {**os.environ, 'LAKE_NO_EMIT': '1', 'LAKE_LOCK_WAIT': '5',
                    'PATH': str(self.repo / 'bin') + os.pathsep + os.environ['PATH']}
        for key in ('LAKE_NO_LOCK', 'LAKE_BUILD_LOG', 'HOLD_FIRST', 'SKIP_BUILD'):
            self.env.pop(key, None)

    def spawn(self, **env):
        p = subprocess.Popen(['bash', 'scripts/lake-build.sh', 'PhysProof.Test'],
                             cwd=self.repo, env={**self.env, **env}, text=True,
                             stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        self.addCleanup(self.stop, p)
        return p

    @staticmethod
    def stop(p):
        if p.poll() is None:
            p.kill()
        p.communicate()

    def changed_source(self, before, after):
        (self.repo / 'source').write_text(before)
        first = self.spawn(HOLD_FIRST='1')
        deadline = time.monotonic() + 5
        while not (self.repo / 'started').exists():
            self.assertIsNone(first.poll(), 'first Lake invocation exited before gate')
            self.assertLess(time.monotonic(), deadline, 'Lake never reached gate')
            time.sleep(0.01)
        second = self.spawn()
        waiting = second.stderr.readline()
        self.assertIn('another build is running', waiting)
        (self.repo / 'source').write_text(after)
        (self.repo / 'release').touch()
        first.communicate(timeout=10)
        out, err = second.communicate(timeout=10)
        self.assertEqual(first.returncode, 9 if before == 'fail' else 0)
        self.assertEqual(second.returncode, 9 if after == 'fail' else 0, out + err)
        self.assertEqual((self.repo / 'invocations').read_text().splitlines(), [before, after])
        self.assertEqual((self.repo / '.last-build-output.exit').read_text(), str(second.returncode))
        self.assertIn('Lake checked ' + after, out)
        self.assertNotIn('reusing output', err)

    def test_waiter_checks_sources_changed_after_success(self):
        self.changed_source('pass', 'fail')

    def test_waiter_checks_sources_repaired_after_failure(self):
        self.changed_source('fail', 'pass')

    def test_inherited_skip_build_does_not_skip_lake(self):
        (self.repo / 'source').write_text('fail')
        p = self.spawn(SKIP_BUILD='true')
        out, err = p.communicate(timeout=10)
        self.assertEqual(p.returncode, 9, out + err)
        self.assertEqual((self.repo / 'invocations').read_text(), 'fail\n')

    def test_lock_timeout_never_starts_lake(self):
        with open(self.repo / '.lake-build.lock', 'w') as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            p = self.spawn(LAKE_LOCK_WAIT='0')
            out, err = p.communicate(timeout=10)
        self.assertEqual(p.returncode, 75, out + err)
        self.assertFalse((self.repo / 'invocations').exists())

    def test_no_emit_does_not_invoke_emitter_even_with_local_env(self):
        (self.repo / 'source').write_text('pass')
        (self.repo / '.env').write_text('FIXTURE_ONLY=1\n')
        (self.repo / 'scripts/emit.sh').write_text(
            '#!/bin/sh\nprintf unexpected > emitter-was-invoked\n')
        (self.repo / 'scripts/emit.sh').chmod(0o755)
        p = self.spawn()
        out, err = p.communicate(timeout=10)
        self.assertEqual(p.returncode, 0, out + err)
        self.assertFalse((self.repo / 'emitter-was-invoked').exists())


if __name__ == '__main__':
    unittest.main()
