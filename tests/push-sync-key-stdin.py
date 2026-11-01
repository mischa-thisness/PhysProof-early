#!/usr/bin/env python3
"""The dashboard sync key never goes on a command line (deploy-15).

A curl argument is readable in /proc/*/cmdline for as long as the request
runs, so a script that sends X-Sync-Key feeds it on stdin (`printf
'X-Sync-Key: %s\\n' "$SYNC_KEY" | curl ... -H @-`, or subprocess `input=`)
or from a 0600 header file. Two checks:

- Every tracked script under scripts/ is scanned for the key header given as
  a -H/--header argument: shell (`-H "X-Sync-Key: $KEY"`) and argument lists
  in Python or JavaScript (`"-H", f"X-Sync-Key: {key}"`). Comment lines are
  skipped. KNOWN_ARGV lists the scripts that still do it: a new one fails at
  once, and a fixed one fails until it is taken off the list.
- The four push scripts are held to the stricter form: every mention of
  X-Sync-Key outside a comment is one of the stdin feeds above, so a form the
  scan does not know (a config file, `-K`, a header built in a variable) fails
  too.

Offline: reads tracked files only.
"""
import re
import subprocess
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

# The key header as a -H/--header argument. The first form is shell (and a
# literal "-HX-Sync-Key" anywhere); the second is an argument list.
KEY_ARG = re.compile(
    r'''(?:-H|--header)[\s=]*["'`]?X-Sync-Key'''
    r'''|["'`](?:-H|--header)["'`]\s*,\s*[rfbu]*["'`]X-Sync-Key''',
    re.IGNORECASE)

# Still passing the key in argv; each needs subprocess input='X-Sync-Key:
# ...\n' with '-H', '@-', as scripts/emit-sysmetrics.py does.
KNOWN_ARGV = set()

PUSH_SCRIPTS = [
    'scripts/push-dashboard.sh',
    'scripts/push-reports.sh',
    'scripts/push-diagrams.sh',
    'scripts/push-annotations.sh',
]
STDIN_FEEDS = [
    '''printf 'X-Sync-Key: %s\\n' "$SYNC_KEY" | curl''',
    """input='X-Sync-Key: ' + sync_key + '\\n'""",
]
SUFFIXES = ('.sh', '.bash', '.py', '.mjs', '.js')


def code(text):
    """The text with comment lines blanked, line numbers kept."""
    return '\n'.join('' if line.lstrip().startswith(('#', '//')) else line
                     for line in text.splitlines())


def key_args(text):
    """[(line, match)] for every key header passed as an argument."""
    body = code(text)
    return [(body.count('\n', 0, m.start()) + 1, m.group()) for m in KEY_ARG.finditer(body)]


def tracked_scripts():
    out = subprocess.run(['git', 'ls-files', '--', 'scripts'], cwd=ROOT,
                         capture_output=True, text=True, check=True).stdout.split()
    return [p for p in out if p.endswith(SUFFIXES) and (ROOT / p).is_file()]


class SyncKeyStaysOffTheCommandLine(unittest.TestCase):
    def test_the_scan_knows_the_forms(self):
        flagged = [
            'curl -s -X POST "$URL" \\\n    -H "X-Sync-Key: ${SYNC_KEY}" \\\n    -d @f',
            "curl --header 'X-Sync-Key: '\"$KEY\" $URL",
            'curl -H"X-Sync-Key: $KEY" $URL',
            'cmd = ["curl",\n       "-H",\n       f"X-Sync-Key: {sync_key}"]',
            "spawn('curl', ['-H', `X-Sync-Key: ${key}`])",
        ]
        passed = [
            "printf 'X-Sync-Key: %s\\n' \"$SYNC_KEY\" | curl -s -H @- \"$URL\"",
            "subprocess.run(['curl', '-H', '@-'], input='X-Sync-Key: ' + sync_key + '\\n')",
            "printf 'X-Sync-Key: %s\\n' \"$SYNC_KEY\" > \"$HDR_FILE\"",
            '    # never -H "X-Sync-Key: $KEY": argv is readable in /proc',
        ]
        for sample in flagged:
            self.assertTrue(key_args(sample), 'not flagged: %r' % sample)
        for sample in passed:
            self.assertEqual(key_args(sample), [], 'flagged: %r' % sample)

    def test_no_script_passes_the_key_as_an_argument(self):
        scripts = tracked_scripts()
        self.assertTrue(set(PUSH_SCRIPTS) <= set(scripts), 'the scan must cover the push scripts')
        offenders = {}
        for path in scripts:
            found = key_args((ROOT / path).read_text(errors='replace'))
            if found:
                offenders[path] = found
        new = {p: f for p, f in offenders.items() if p not in KNOWN_ARGV}
        self.assertEqual(new, {}, 'the sync key is passed as a curl argument (file: [(line, text)]); '
                         'feed it on stdin with -H @- instead')
        fixed = KNOWN_ARGV - set(offenders)
        self.assertEqual(fixed, set(), 'no longer passes the key in argv: remove it from KNOWN_ARGV')

    def test_push_scripts_send_the_key_only_on_stdin(self):
        for path in PUSH_SCRIPTS:
            # One line per command: shell continuations joined.
            body = code((ROOT / path).read_text()).replace('\\\n', ' ')
            lines = [line.strip() for line in body.splitlines() if re.search('x-sync-key', line, re.I)]
            with self.subTest(script=path):
                self.assertTrue(lines, 'the script no longer sends the sync key')
                for line in lines:
                    self.assertTrue(any(feed in line for feed in STDIN_FEEDS),
                                    'not a stdin feed: %s' % line)
                    if '| curl' in line:
                        curl = line.split('| curl', 1)[1]
                        self.assertIn('-H @-', curl, 'curl must read the header from stdin: %s' % line)
                        self.assertNotRegex(curl, '(?i)x-sync-key', line)


if __name__ == '__main__':
    unittest.main(verbosity=1)
