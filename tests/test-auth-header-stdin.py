#!/usr/bin/env python3
"""Bearer tokens never go on a curl command line (SEC-16, audit 2026-11).

A curl argument is readable in /proc/*/cmdline by every local user for as
long as the request runs. push-inverter.sh polls Home Assistant about 23 times
a minute, so its long-lived HA token used to be visible almost continuously.

- Every tracked shell script is scanned for an Authorization header given as
  a -H/--header argument (comment lines skipped).
- push-inverter.sh's ha_get is cut out and run against a stub curl: the token
  must arrive on stdin and be absent from curl's argv.

Offline: stub curl only.
Run: python3 tests/test-auth-header-stdin.py
"""
import os
import re
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BASH = shutil.which("bash") or "/bin/bash"
AUTH_ARG = re.compile(r'''(?:-H|--header)[\s=]*["']?Authorization''', re.IGNORECASE)


class AuthorizationHeaderStaysOffTheCommandLine(unittest.TestCase):
    def test_no_shell_script_passes_authorization_as_an_argument(self):
        files = subprocess.run(["git", "ls-files", "--", "scripts", ".githooks", ".claude/hooks"],
                               cwd=ROOT, capture_output=True, text=True, check=True).stdout.split()
        offenders = []
        for rel in files:
            if not (rel.endswith(".sh") or rel.startswith(".githooks/")) or not (ROOT / rel).is_file():
                continue
            for n, line in enumerate((ROOT / rel).read_text(errors="replace").splitlines(), 1):
                if not line.lstrip().startswith("#") and AUTH_ARG.search(line):
                    offenders.append("%s:%d" % (rel, n))
        self.assertEqual(offenders, [], "feed the header on stdin: printf 'Authorization: Bearer %s\\n' \"$T\" | curl -H @-")

    def test_push_inverter_sends_the_token_on_stdin(self):
        source = (ROOT / "scripts/push-inverter.sh").read_text()
        start = source.index("ha_get() (")
        body = source[start:source.index("\n)\n", start) + 3]
        token = "placeholder-ha-token-not-real"
        with tempfile.TemporaryDirectory() as tmp:
            work = Path(tmp)
            bin_dir = work / "bin"
            bin_dir.mkdir()
            curl = bin_dir / "curl"
            curl.write_text('#!/bin/bash\nprintf "%s\\n" "$@" > "$WORK/argv"\ncat > "$WORK/stdin"\n'
                            'printf \'{"state": "12.5"}\'\n')
            curl.chmod(0o755)
            # The JSON parse after curl; a stub so the test needs no python3.
            parse = bin_dir / "python3"
            parse.write_text('#!/bin/bash\ncat >/dev/null\necho 12.5\n')
            parse.chmod(0o755)
            script = body + '\nha_get sensor.example >/dev/null\n'
            env = dict(os.environ, PATH=str(bin_dir) + os.pathsep + os.environ["PATH"],
                       WORK=work.as_posix(), HA_TOKEN=token, HA_URL="https://ha.example")
            result = subprocess.run([BASH, "-c", script], env=env, capture_output=True,
                                    text=True, timeout=30)
            self.assertEqual(result.returncode, 0, result.stderr)
            argv = (work / "argv").read_text()
            self.assertNotIn(token, argv)
            self.assertIn("@-", argv.split())
            self.assertIn("https://ha.example/api/states/sensor.example", argv)
            self.assertEqual((work / "stdin").read_text(), "Authorization: Bearer %s\n" % token)


if __name__ == "__main__":
    unittest.main(verbosity=1)
