#!/usr/bin/env python3
"""Exercise real lifecycle staging in temporary repositories without publishing."""
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


class ContinuityStaging(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        self.run_command('git', 'init', '-q')
        self.run_command('git', '-c', 'user.name=Fixture', '-c', 'user.email=fixture@example.invalid',
                         '-c', 'core.hooksPath=/dev/null', 'commit', '--allow-empty', '-qm', 'Fixture baseline')
        self.report = self.root / '.session-continuity.json'
        self.report.write_text('{"schema_version":1}\n')

    def tearDown(self):
        self.tmp.cleanup()

    def run_command(self, *args, **kwargs):
        return subprocess.run(args, cwd=self.root, text=True, capture_output=True,
                              check=True, **kwargs).stdout

    def test_new_report_is_staged_by_real_lifecycle_helper(self):
        # Source only the function: loading the full library would select the
        # real script directory. All filesystem and Git actions remain in tmp.
        source = (ROOT / 'scripts/_session-lib.sh').read_text()
        function = source.split('git_add_tracked() {', 1)[1].split('\n}\n', 1)[0]
        script = 'git_add_tracked() {' + function + '\n}\nPROJECT_DIR="$PWD"\ngit_add_tracked\n'
        self.run_command('bash', '-c', script)
        self.assertIn('.session-continuity.json', self.run_command('git', 'diff', '--cached', '--name-only').splitlines())

    def test_first_report_is_not_unstaged_as_foreign(self):
        self.run_command('git', 'add', '.session-continuity.json')
        source = (ROOT / 'scripts/end-session.sh').read_text()
        block = source.split('    if [ -n "$PRE_STAGED" ] && [ "${ALLOW_PRESTAGED_COMMIT:-0}" != "1" ]; then', 1)[1].split('    COMMIT_OK=0', 1)[0]
        script = 'PRE_STAGED=.session-continuity.json\nPRE_STAGED_DELETES=""\nif true; then' + block
        self.run_command('bash', '-c', script)
        self.assertIn('.session-continuity.json', self.run_command('git', 'diff', '--cached', '--name-only').splitlines())


if __name__ == '__main__':
    unittest.main()
