#!/usr/bin/env python3
"""A dead stderr reader cannot cost emit.sh an event, and offline runs leave nothing in /tmp.

When stderr is a pipe whose reader has exited, a write by the shell itself
raises SIGPIPE, which kills the shell; "|| true" cannot catch a signal.
scripts/emit.sh writes four kinds of advisory line from its own shell on the
activity-event path, besides the truncation warning already covered by
tests/test-emit-truncation-warning.py:

  * the .activity-log.lock WARN in log_activity, which first runs just
    before the archive step (and again for emit_queued);
  * the offline block (PHYSPROOF_DASH_URL / PHYSPROOF_SYNC_KEY unset), before
    the archive step;
  * SCHEMA_WARN and PLG_HINT, after the archive step but before the event is
    sent or queued.

Session 1062 runs each of them as `( ... >&2 ) || true`, and replaces the
per-PID marker file /tmp/physproof-emit-offline-warned.$$ with an exported
_EMIT_OFFLINE_WARNED_PID compared to $$. This test pins:

  * dead_stderr_reader: every case below, run with stderr on a pipe whose
    read end is closed, exits 0 and stores exactly what the live-stderr run
    stores: one archived event with the expected type, target, message,
    channel and depth (none for metrics telemetry), the same event sent to
    the transport when online, the same event queued when the stub answers
    503, and the same activity.log lines;
  * live_stderr: the same stored values, plus the exact stderr lines: the
    offline block once per process, including across the `exec "$0"` re-entry
    of --context (the marker used to do that, and a plain removal prints the
    block twice), and again in a child that inherits a carrier from another
    PID; the lock WARN; SCHEMA_WARN; the four PLG_HINT lines; nothing at all
    for a plain online note;
  * no run, offline or online, creates /tmp/physproof-emit-offline-warned.<pid>
    for its own PID (the bash process the test starts is emit.sh, so its PID
    is known; a file older than the run is a stale one and is ignored).

The one deliberate stderr change is pinned by stale_marker_ignored: a marker
left in /tmp for the same PID (planted by a wrapper that then execs emit.sh)
used to hide the offline block; the block now prints. Stored bytes are the
same either way.

Every case runs a copy of emit.sh in a throwaway directory with the sandbox
of tests/test-emit-truncation-warning.py: a GIT_CEILING_DIRECTORIES fence so
the copy cannot climb to the canonical checkout, no inherited PHYSPROOF_* or
_EMIT_* variables, and a stub curl on PATH that records each payload and
answers 503 (200 where a case says so). emission-schema.py and plg_lib.py are
copied in so SCHEMA_WARN is live. No event reaches the live feed. The
lock_held case holds .activity-log.lock with flock(2) from this process, so
emit.sh's `flock -w 5` times out; that case takes about 5 s per run.

MutationControls plants 8 mutants: the subshell removed at each of the four
sites (killed by SIGPIPE: archive-missing before the archive step,
transport-missing after it), the PID carrier removed, keyed on presence
instead of the PID, or not exported (each changes what prints), and the
/tmp marker restored. Each must pass `bash -n` and be caught by the check it
targets.

Scope: the activity-event path and the --context exec re-entry. The --stats
delivery note and the lines followed by an exit (ERROR, FAIL, DEGRADED,
Unknown option) are unchanged and not run here. Exposure needs SIGPIPE at its
default action in emit.sh; a caller that ignores SIGPIPE turns the same
writes into EPIPE failures, which never killed emit.sh.

    python3 tests/test-emit-stderr-robustness.py      # exit 0 = all pass
"""
import fcntl
import json
import os
from pathlib import Path
import re
import shutil
import signal
import subprocess
import tempfile
import time
import unittest

ROOT = Path(__file__).resolve().parents[1]
EMIT = ROOT / 'scripts' / 'emit.sh'
SUPPORT = ('session-record.py', '_session_continuity.py', 'emission-schema.py', 'plg_lib.py')
MARKER = '/tmp/physproof-emit-offline-warned.{pid}'

OFFLINE_DASH = 'emit.sh: WARNING \u2014 PHYSPROOF_DASH_URL not set; events land in activity.log only.'
OFFLINE_SYNC = 'emit.sh: WARNING \u2014 PHYSPROOF_SYNC_KEY not set; events land in activity.log only.'
OFFLINE_FOOT = 'emit.sh: (set via .env or environment; this warning prints once per process.)'
OFFLINE_BLOCK = [OFFLINE_DASH, OFFLINE_SYNC, OFFLINE_FOOT]
LOCK_WARN = 'emit.sh: WARN \u2014 .activity-log.lock busy/unavailable >5s; appending unserialized'
PLG_HINT = [
    'PLG_HINT: a --plg flag is inside the quoted message, so it was never parsed.',
    '          Put the message in a variable and the flags AFTER it:',
    '            MSG="\u2026"; ANA="\u2026"',
    # emit.sh's printf has a %s with no argument, so two spaces follow "emit.sh".
    '            emit.sh  <target> "$MSG" --plg "$ANA" --plg-conf 80',
]
CLOCK = re.compile(r'^\[\d\d:\d\d:\d\d\] ')


class Run:
    """One emit.sh invocation in a fresh sandbox, with everything it stored."""

    def __init__(self, source, args, *, online=True, stub_status='503', dead_stderr=False,
                 hold_lock=False, plant_marker=False, env=None):
        with tempfile.TemporaryDirectory(prefix='emit-stderr-') as tmp:
            root = Path(tmp)
            (root / 'scripts').mkdir()
            (root / 'bin').mkdir()
            script = root / 'scripts/emit.sh'
            script.write_text(source, encoding='utf-8')
            script.chmod(0o755)  # --context re-enters with exec "$0"
            for name in SUPPORT:
                shutil.copy2(ROOT / 'scripts' / name, root / 'scripts' / name)
            curl = root / 'bin/curl'
            curl.write_text('#!/bin/bash\nwhile [ "$#" -gt 0 ]; do if [ "$1" = "-d" ]; then '
                            'printf "%s\\n" "$2" >> "$STUB_PAYLOADS"; fi; shift; done\n'
                            'printf "\\n%s" "$STUB_STATUS"\n')
            curl.chmod(0o755)
            base = {k: v for k, v in os.environ.items()
                    if not k.startswith('PHYSPROOF_') and not k.startswith('_EMIT_')}
            base.update({
                # The fence: without it a copy under a worktree's TMPDIR
                # follows the Git common directory to the canonical checkout.
                'GIT_CEILING_DIRECTORIES': str(root.resolve().parent),
                'PATH': str(root / 'bin') + ':' + base.get('PATH', ''),
                'STUB_PAYLOADS': str(root / 'sent.jsonl'),
                'STUB_STATUS': stub_status,
                'LC_ALL': 'C.UTF-8',
            })
            if online:
                base.update({'PHYSPROOF_DASH_URL': 'https://example.invalid', 'PHYSPROOF_SYNC_KEY': 'test'})
            base.update(env or {})
            if plant_marker:
                # The wrapper plants a marker for its own PID, then execs
                # emit.sh, which keeps that PID: the stale-marker situation.
                argv = ['bash', '-c', 'touch "/tmp/physproof-emit-offline-warned.$$" && exec bash "$0" "$@"',
                        str(script), *args]
            else:
                argv = ['bash', str(script), *args]
            lock = None
            if hold_lock:
                lock = open(root / '.activity-log.lock', 'a')
                fcntl.flock(lock, fcntl.LOCK_EX)
            start = time.time()
            try:
                if dead_stderr:
                    # stderr is the write end of a pipe whose read end is
                    # already closed. Popen restores SIGPIPE to its default
                    # in the child (restore_signals=True), so a write by bash
                    # itself kills it, as under a caller whose reader exited.
                    read_end, write_end = os.pipe()
                    os.close(read_end)
                    try:
                        proc = subprocess.Popen(argv, env=base, stdin=subprocess.DEVNULL,
                                                stdout=subprocess.PIPE, stderr=write_end)
                    finally:
                        os.close(write_end)
                    out, err = proc.communicate(timeout=90)
                    err = b''
                else:
                    proc = subprocess.Popen(argv, env=base, stdin=subprocess.DEVNULL,
                                            stdout=subprocess.PIPE, stderr=subprocess.PIPE)
                    out, err = proc.communicate(timeout=90)
            finally:
                if lock is not None:
                    fcntl.flock(lock, fcntl.LOCK_UN)
                    lock.close()
            self.pid = proc.pid
            self.returncode = proc.returncode
            self.stdout = out.decode('utf-8', 'surrogateescape')
            self.stderr = err.decode('utf-8', 'surrogateescape')
            # A marker for this PID written during the run is this run's; one
            # older than the run is a stale file from a reused PID. Remove
            # what the run (or a planted wrapper) wrote, so mutants leave no
            # litter.
            marker = Path(MARKER.format(pid=proc.pid))
            self.tmp_marker = False
            try:
                if marker.stat().st_mtime >= start - 1.0:
                    self.tmp_marker = True
                    marker.unlink()
            except FileNotFoundError:
                pass
            self.events = [json.loads(p.read_text(encoding='utf-8'))
                           for p in sorted((root / 'JOURNAL/events').glob('*/*.json'))]
            sent = root / 'sent.jsonl'
            self.sent = [json.loads(line) for line in sent.read_text(encoding='utf-8').splitlines()] \
                if sent.exists() else []
            queue = root / '.emit-queue'
            self.queue = [json.loads(line) for line in queue.read_text(encoding='utf-8').splitlines() if line] \
                if queue.exists() else []
            log = root / 'JOURNAL/activity.log'
            self.log = log.read_text(encoding='utf-8', errors='surrogateescape').splitlines() \
                if log.exists() else []


def stderr_matches(lines, expected):
    """expected: exact strings, or compiled patterns that must fullmatch."""
    if len(lines) != len(expected):
        return False
    return all(e.fullmatch(l) if isinstance(e, re.Pattern) else e == l for l, e in zip(lines, expected))


def check(run, *, args, stderr, channel='activity', archived=True, sent=1, queued=1,
          log=None, dead_stderr=False, marker_planted=False):
    """Failures of one run against the contract, as short tags (empty = pass).

    Stored values are derived from the case's own arguments, never read back
    from the script under test. With dead_stderr the stderr lines cannot be
    read; every other check still runs.
    """
    fails = []
    if run.returncode != 0:
        fails.append('exit-code')
    if run.returncode == -signal.SIGPIPE:
        fails.append('sigpipe')
    if run.stdout:
        fails.append('stdout')
    if not dead_stderr and not stderr_matches(run.stderr.splitlines(), stderr):
        fails.append('stderr')
    if run.tmp_marker and not marker_planted:
        fails.append('tmp-marker')

    event_type, target, message = args[0], args[1], args[2]
    if archived:
        if len(run.events) != 1:
            fails.append('archive-missing')
        else:
            e = run.events[0]
            want = dict(type=event_type, target=target, message=message, channel=channel, depth=2)
            if {k: e.get(k) for k in want} != want or 'analogy' in e:
                fails.append('stored-fields')
    elif run.events:
        fails.append('telemetry-archived')
    if sent:
        if len(run.sent) != 1:
            fails.append('transport-missing')
        elif not run.events or run.sent[0] != run.events[0]:
            fails.append('sent-differs')
    elif run.sent:
        fails.append('unexpected-send')
    if queued:
        if len(run.queue) != 1:
            fails.append('queue-missing')
        elif not run.events or run.queue[0] != run.events[0]:
            fails.append('queue-differs')
    elif run.queue:
        fails.append('unexpected-queue')
    if log is None:
        log = [f'{event_type} | {target} | {message}']
        if sent and queued:
            log.append(f'emit_queued | {event_type} | dashboard unreachable')
    got_log = [CLOCK.sub('', line, count=1) for line in run.log]
    if len(got_log) != len(run.log) or any(CLOCK.match(l) is None for l in run.log) or got_log != log:
        fails.append('log')
    return sorted(set(fails))


# ── The cases. Each returns (args, run options, expectations). ───────────
def case_offline_unset_both():
    args = ['note', 'stderr_case', 'an offline observation kept on disk']
    return args, dict(online=False), dict(stderr=OFFLINE_BLOCK, sent=0, queued=0)


def case_offline_unset_sync_key():
    args = ['note', 'stderr_case', 'an observation with a URL but no key']
    return (args, dict(online=False, env={'PHYSPROOF_DASH_URL': 'https://example.invalid'}),
            dict(stderr=[OFFLINE_SYNC, OFFLINE_FOOT], sent=0, queued=0))


def case_offline_exec_context():
    # --context re-enters emit.sh with exec "$0", which keeps the PID: the
    # block must print once, as the /tmp marker made it do on base.
    args = ['--context', '5', '10']
    exp = dict(stderr=OFFLINE_BLOCK, archived=False, sent=0, queued=0, log=['context |  | 5/10'])
    return args, dict(online=False), exp


def case_offline_carrier_from_other_pid():
    # A child that inherits the carrier from a parent with another PID (here
    # this test's PID, which the child cannot have) prints its own block.
    args = ['note', 'stderr_case', 'an offline child of another emitter']
    return (args, dict(online=False, env={'_EMIT_OFFLINE_WARNED_PID': str(os.getpid())}),
            dict(stderr=OFFLINE_BLOCK, sent=0, queued=0))


def case_stale_marker_ignored():
    # A marker left in /tmp for this PID used to hide the block; it prints now.
    args = ['note', 'stderr_case', 'an offline run whose PID was used before']
    return (args, dict(online=False, plant_marker=True),
            dict(stderr=OFFLINE_BLOCK, sent=0, queued=0, marker_planted=True))


def case_schema_warn():
    # A thin strategy message draws SCHEMA_WARN after the archive step.
    args = ['strategy', 'stderr_case', 'thin']
    return args, dict(), dict(stderr=[re.compile(r"SCHEMA_WARN: Field 'message' too short \(4 < 10\).*")])


def case_plg_hint():
    # The flag sits inside the quoted message; note has no schema hint, so
    # PLG_HINT is the only stderr text.
    args = ['note', 'stderr_case', 'a note whose gloss flag stayed inside the quotes --plg-conf 80']
    return args, dict(), dict(stderr=PLG_HINT)


def case_schema_and_plg_hint():
    args = ['discovery', 'stderr_case', 'a finding whose gloss flag stayed inside the quotes --plg-conf 80']
    return args, dict(), dict(stderr=[re.compile(r'SCHEMA_WARN: no plain-language analogy.*'), *PLG_HINT])


def case_lock_held():
    # The test holds .activity-log.lock, so emit.sh's flock -w 5 times out
    # and the WARN prints before the archive step. The stub answers 200, so
    # no emit_queued line (and no second 5 s wait) follows.
    args = ['note', 'stderr_case', 'an observation logged while the lock is busy']
    return args, dict(hold_lock=True, stub_status='200'), dict(stderr=[LOCK_WARN], queued=0)


def case_quiet_online():
    # Control: an online note with nothing to warn about writes no stderr.
    args = ['note', 'stderr_case', 'a plain note with nothing to warn about']
    return args, dict(), dict(stderr=[])


CASES = {name[len('case_'):]: fn for name, fn in globals().items() if name.startswith('case_')}


def run_case(source, name, dead_stderr=False):
    args, opts, exp = CASES[name]()
    return check(Run(source, args, dead_stderr=dead_stderr, **opts), args=args, dead_stderr=dead_stderr, **exp)


class StderrRobustnessContract(unittest.TestCase):
    """The real scripts/emit.sh against every case, with a live and a dead stderr reader."""

    @classmethod
    def setUpClass(cls):
        cls.source = EMIT.read_text(encoding='utf-8')

    def test_live_stderr(self):
        for name in CASES:
            with self.subTest(case=name):
                self.assertEqual(run_case(self.source, name), [])

    def test_dead_stderr_reader(self):
        for name in CASES:
            with self.subTest(case=name):
                self.assertEqual(run_case(self.source, name, dead_stderr=True), [])

    def test_no_marker_path_in_code_lines(self):
        # The history comment may name the old marker; no command may.
        code = [l for l in self.source.splitlines() if not l.lstrip().startswith('#')]
        self.assertEqual([l for l in code if 'physproof-emit-offline-warned' in l], [])


# ── Mutation controls ────────────────────────────────────────────────────
CARRIER_TEST = '[ "${_EMIT_OFFLINE_WARNED_PID:-}" != "$$" ]'
CARRIER_SET = 'export _EMIT_OFFLINE_WARNED_PID="$$"'
MUTANTS = {
    # name: (anchors, replacements, case, dead_stderr, tags every one of which must be reported).
    'flock_warn_subshell_removed': (
        ('|| ( echo "emit.sh: WARN \u2014 .activity-log.lock busy/unavailable >5s; appending unserialized" >&2 ) \\',),
        ('|| echo "emit.sh: WARN \u2014 .activity-log.lock busy/unavailable >5s; appending unserialized" >&2 \\',),
        'lock_held', True, ('sigpipe', 'archive-missing')),
    'offline_subshell_removed': (
        ('(   # offline warning block', 'prints once per process.)" >&2\n        ) || true'),
        ('{   # offline warning block', 'prints once per process.)" >&2\n        } || true'),
        'offline_unset_both', True, ('sigpipe', 'archive-missing')),
    'schema_warn_subshell_removed': (
        ("( printf '%s\\n' \"$SCHEMA_WARN\" >&2 ) || true",),
        ("printf '%s\\n' \"$SCHEMA_WARN\" >&2 || true",),
        'schema_warn', True, ('sigpipe', 'transport-missing')),
    'plg_hint_subshell_removed': (
        ('(   # PLG_HINT block', "--plg-conf 80\\n' >&2\n            ) || true"),
        ('{   # PLG_HINT block', "--plg-conf 80\\n' >&2\n            } || true"),
        'plg_hint', True, ('sigpipe', 'transport-missing')),
    # A plain removal of the marker: the exec re-entry prints the block twice.
    'carrier_removed': ((CARRIER_TEST,), ('true',), 'offline_exec_context', False, ('stderr',)),
    # Keyed on presence: a child of another emitter would stay silent.
    'carrier_keyed_on_presence': ((CARRIER_TEST,), ('[ -z "${_EMIT_OFFLINE_WARNED_PID:-}" ]',),
                                  'offline_carrier_from_other_pid', False, ('stderr',)),
    # Not exported: the exec'd shell never sees it and prints again.
    'carrier_not_exported': ((CARRIER_SET,), ('_EMIT_OFFLINE_WARNED_PID="$$"',),
                             'offline_exec_context', False, ('stderr',)),
    'tmp_marker_restored': ((CARRIER_SET,), (CARRIER_SET + '; touch "/tmp/physproof-emit-offline-warned.$$"',),
                            'offline_unset_both', False, ('tmp-marker',)),
}
DEATH_TAGS = {'exit-code', 'sigpipe'}


class MutationControls(unittest.TestCase):
    """Each planted defect must be caught by the check it targets."""

    @classmethod
    def setUpClass(cls):
        cls.source = EMIT.read_text(encoding='utf-8')

    def test_mutants_are_caught(self):
        for name, (anchors, replacements, case, dead, tags) in MUTANTS.items():
            with self.subTest(mutant=name):
                self.assertEqual(len(anchors), len(replacements))
                mutant = self.source
                for a, r in zip(anchors, replacements):
                    self.assertEqual(self.source.count(a), 1,
                                     f'mutant anchor for {name} must occur exactly once; update the control')
                    mutant = mutant.replace(a, r)
                with tempfile.NamedTemporaryFile('w', suffix='.sh', delete=False, encoding='utf-8') as f:
                    f.write(mutant)
                try:
                    syntax = subprocess.run(['bash', '-n', f.name], capture_output=True, text=True)
                finally:
                    os.unlink(f.name)
                self.assertEqual(syntax.returncode, 0, f'{name} is not valid bash: {syntax.stderr}')
                fails = run_case(mutant, case, dead_stderr=dead)
                if not DEATH_TAGS & set(tags):
                    self.assertNotIn('exit-code', fails, f'{name} crashed instead of misbehaving')
                for t in tags:
                    self.assertIn(t, fails, f'{name} was not caught on {case}: {fails}')


if __name__ == '__main__':
    unittest.main(verbosity=2)
