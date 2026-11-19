#!/usr/bin/env python3
"""emit.sh says when it cuts a field, and stores exactly what it stored before.

scripts/emit.sh keeps the first 600 characters of a text message (SVG payloads
and sysmetrics/vitals telemetry are exempt) and the first 120 of a target.
Session 1062 added one stderr WARNING per cut naming the field, its length and
how much the cut drops. This test pins both halves:

  * the warning fires exactly when a cut happens, on stderr only, with the
    right numbers and unit, and never for an exempt payload or a field at or
    under its cap;
  * the stored bytes are the old ones: the archived event, the payload handed
    to the transport and the activity.log line carry message[:600] and
    target[:120], counted in the shell's locale units (characters under
    UTF-8, bytes under LC_ALL=C), and the exit status stays 0, also when
    stderr is a pipe whose reader has gone (the broken_stderr_pipe case: the
    warning's write then raises SIGPIPE, which must not kill emit.sh before
    it archives the event).

Every case runs a copy of emit.sh in a throwaway repository with the sandbox
of tests/test-emission-identity.py: a GIT_CEILING_DIRECTORIES fence so the copy
cannot climb to the canonical checkout, no inherited PHYSPROOF_* variables,
and a stub curl on PATH that records the payload and answers 503. No event
reaches the live feed.

MutationControls plants 11 mutants of emit.sh (warning removed, warning sent
to stdout, dropped length off by one, warning at the cap, unit fixed to
"characters", cap moved, cut removed, target warning removed, cap read from
the environment, enrichment note read from the environment, and the warning's
subshell removed with its "|| true" kept). Each mutant must pass `bash -n`
and fail the specific check its change breaks; all but the last must also
exit 0, and the last must be killed by SIGPIPE before archiving (the defect
it plants). A green run of the real script is then evidence the checks can
see those defects.

Scope: this covers the activity-event path of emit.sh (the default command).
The --context/--limits/--vitals subcommands re-enter that path with short
messages or an exempt type; they are not run here. The C-locale case uses a
message whose 600-byte cut falls between characters: a cut through a
multibyte character makes session-record.py refuse the payload (exit 1, no
archive), before and after this change alike, and is not pinned here.

    python3 tests/test-emit-truncation-warning.py      # exit 0 = all pass
"""
import json
import os
from pathlib import Path
import re
import shutil
import signal
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
EMIT = ROOT / 'scripts' / 'emit.sh'
SUPPORT = ('session-record.py', '_session_continuity.py')
MESSAGE_CAP = 600
TARGET_CAP = 120
ENRICH_NOTE = ', including the .sorry-db note emit.sh appended to this proved event'
WARNING = re.compile(
    r'^emit\.sh: WARNING \u2014 (?P<field>target|message) is (?P<total>\d+) '
    r'(?P<unit>characters|bytes)(?P<note>, including the \.sorry-db note emit\.sh '
    r'appended to this proved event)?; truncated to the first '
    r'(?P<kept>\d+), dropping (?P<dropped>\d+)\.$')


def text(n, alphabet='abcdefghijklmnopqrstuvwxyz0123456789'):
    """n characters with no short period, so a wrong prefix length shows."""
    return ''.join(alphabet[(i * 7 + i // len(alphabet)) % len(alphabet)] for i in range(n))


class Run:
    """One emit.sh invocation in a fresh sandbox, with everything it stored."""

    def __init__(self, source, args, env=None, sorry_db=None, closed_stderr=False):
        with tempfile.TemporaryDirectory(prefix='emit-trunc-') as tmp:
            root = Path(tmp)
            (root / 'scripts').mkdir()
            (root / 'bin').mkdir()
            (root / 'scripts/emit.sh').write_text(source, encoding='utf-8')
            for name in SUPPORT:
                shutil.copy2(ROOT / 'scripts' / name, root / 'scripts' / name)
            if sorry_db is not None:
                (root / '.sorry-db').write_text(json.dumps(sorry_db))
            curl = root / 'bin/curl'
            curl.write_text('#!/bin/bash\nwhile [ "$#" -gt 0 ]; do if [ "$1" = "-d" ]; then '
                            'printf "%s\\n" "$2" >> "$STUB_PAYLOADS"; fi; shift; done\nprintf "\\n503"\n')
            curl.chmod(0o755)
            base = {k: v for k, v in os.environ.items() if not k.startswith('PHYSPROOF_')}
            base.update({
                # The fence: without it a copy under a worktree's TMPDIR
                # follows the Git common directory to the canonical checkout.
                'GIT_CEILING_DIRECTORIES': str(root.resolve().parent),
                'PATH': str(root / 'bin') + ':' + base.get('PATH', ''),
                'STUB_PAYLOADS': str(root / 'sent.jsonl'),
                'PHYSPROOF_DASH_URL': 'https://example.invalid',
                'PHYSPROOF_SYNC_KEY': 'test',
                'LC_ALL': 'C.UTF-8',
            })
            base.update(env or {})
            argv = ['bash', str(root / 'scripts/emit.sh'), *args]
            self.closed_stderr = closed_stderr
            if closed_stderr:
                # stderr is the write end of a pipe whose read end is already
                # closed. subprocess restores SIGPIPE to its default in the
                # child (restore_signals=True), so a write by bash itself kills
                # it, as it would under a caller whose reader has exited.
                read_end, write_end = os.pipe()
                os.close(read_end)
                try:
                    proc = subprocess.run(argv, env=base, stdout=subprocess.PIPE,
                                          stderr=write_end, timeout=60)
                finally:
                    os.close(write_end)
                self.stderr = ''
            else:
                proc = subprocess.run(argv, env=base, capture_output=True, timeout=60)
                self.stderr = proc.stderr.decode('utf-8', 'surrogateescape')
            self.returncode = proc.returncode
            self.stdout = proc.stdout.decode('utf-8', 'surrogateescape')
            self.events = [json.loads(p.read_text(encoding='utf-8'))
                           for p in sorted((root / 'JOURNAL/events').glob('*/*.json'))]
            sent = root / 'sent.jsonl'
            self.sent = [json.loads(line) for line in sent.read_text(encoding='utf-8').splitlines()] \
                if sent.exists() else []
            log = root / 'JOURNAL/activity.log'
            self.log = log.read_text(encoding='utf-8', errors='surrogateescape').splitlines() \
                if log.exists() else []

    def warnings(self, stream='stderr'):
        lines = (self.stderr if stream == 'stderr' else self.stdout).splitlines()
        return [m.groupdict() for m in map(WARNING.match, lines) if m]

    def log_fields(self, event_type):
        """(target, message) of the activity.log line for this event type."""
        for line in self.log:
            m = re.match(r'^\[\d\d:\d\d:\d\d\] (\S+) \| ', line)
            if m and m.group(1) == event_type:
                _, target, message = line.split(' | ', 2)
                return target, message
        return None


def check(run, *, event_type, target, message, warn, unit='characters', note=False,
          archived=True, analogy=None, log_message=None, closed_stderr=False):
    """Failures of one run against the contract, as short tags (empty = pass).

    target/message are what the caller passed; warn lists the fields that must
    be cut, in order. Stored values are derived from the caps, never read back
    from the script under test; log_message overrides the expected text of the
    activity.log line where emit.sh folds a --plg gloss into it. With
    closed_stderr the warnings cannot be read, so only their absence from
    stdout is checked; every stored-bytes check still runs.
    """
    fails = []
    if run.returncode != 0:
        fails.append('exit-code')
    if run.returncode == -signal.SIGPIPE:
        fails.append('sigpipe')
    # The shell's unit: characters under UTF-8, UTF-8 bytes under LC_ALL=C.
    if unit == 'bytes':
        length = lambda s: len(s.encode('utf-8'))
        cut = lambda s, n: s.encode('utf-8')[:n].decode('utf-8', 'surrogateescape')
    else:
        length = len
        cut = lambda s, n: s[:n]
    stored_target = cut(target, TARGET_CAP)
    exempt = '<svg' in message or event_type in ('sysmetrics', 'vitals')
    stored_message = message if exempt else cut(message, MESSAGE_CAP)
    if log_message is None:
        log_message = stored_message

    if run.warnings('stdout') or 'WARNING' in run.stdout:
        fails.append('warning-on-stdout')
    got = [] if closed_stderr else run.warnings()
    if not closed_stderr and [w['field'] for w in got] != list(warn):
        fails.append('no-warning' if len(got) < len(warn) else 'spurious-warning')
    for w in got:
        whole = target if w['field'] == 'target' else message
        cap = TARGET_CAP if w['field'] == 'target' else MESSAGE_CAP
        if (int(w['total']), int(w['kept']), int(w['dropped'])) != (length(whole), cap, length(whole) - cap):
            fails.append('wrong-numbers')
        if w['unit'] != unit:
            fails.append('wrong-unit')
        if bool(w['note']) != (note and w['field'] == 'message'):
            fails.append('wrong-note')

    if archived:
        if len(run.events) != 1:
            fails.append('archive-missing')
        else:
            e = run.events[0]
            if e.get('message') != stored_message:
                fails.append('stored-message')
            if e.get('target') != stored_target:
                fails.append('stored-target')
            if analogy is not None and e.get('analogy') != analogy:
                fails.append('stored-analogy')
    elif run.events:
        fails.append('telemetry-archived')
    if len(run.sent) != 1:
        fails.append('transport-missing')
    else:
        if run.sent[0].get('message') != stored_message:
            fails.append('sent-message')
        if run.sent[0].get('target') != stored_target:
            fails.append('sent-target')
    fields = run.log_fields(event_type)
    if fields is None:
        fails.append('log-missing')
    elif fields != (stored_target, log_message):
        fails.append('log-line')
    return sorted(set(fails))


# ── The cases. Each returns (argv, env, sorry_db, expectations). ──────────
def case_message_700():
    m = text(700)
    return ['note', 'trunc_case', m], {}, None, dict(event_type='note', target='trunc_case', message=m, warn=['message'])


def case_message_600():
    m = text(600)
    return ['note', 'trunc_case', m], {}, None, dict(event_type='note', target='trunc_case', message=m, warn=[])


def case_message_601():
    m = text(601)
    return ['note', 'trunc_case', m], {}, None, dict(event_type='note', target='trunc_case', message=m, warn=['message'])


def case_svg_900():
    body = ''.join(f'<rect x="{i}" y="0" width="1" height="1"/>' for i in range(30))
    m = '<svg viewBox="0 0 900 70" xmlns="http://www.w3.org/2000/svg">' + body + '</svg>'
    assert len(m) > 900
    return ['figure', 'trunc_svg', m], {}, None, dict(event_type='figure', target='trunc_svg', message=m, warn=[])


def case_target_130():
    t = text(130)
    return ['note', t, 'short message'], {}, None, dict(event_type='note', target=t, message='short message', warn=['target'])


def case_target_120():
    t = text(120)
    return ['note', t, 'short message'], {}, None, dict(event_type='note', target=t, message='short message', warn=[])


def case_both_cut():
    t, m = text(130), text(700)
    return ['note', t, m], {}, None, dict(event_type='note', target=t, message=m, warn=['target', 'message'])


def case_structured_analogy():
    # --plg carries the gloss in its own field, which emit.sh never caps.
    # The local log line folds the gloss in after the message (s891).
    a = text(700, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ')
    m = 'a short formal message'
    return (['discovery', 'trunc_plg', m, '--plg', a, '--plg-conf', '80'], {}, None,
            dict(event_type='discovery', target='trunc_plg', message=m, warn=[], analogy=a,
                 log_message=m + ' || ' + a + ' (plg 80/100)'))


def case_shorthand_cut():
    # "<formal> || <analogy>": the analogy field is split off BEFORE the cut,
    # so it stays whole while the message field loses its tail.
    formal, gloss = text(400), text(300, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ')
    m = formal + ' || ' + gloss
    return (['discovery', 'trunc_shorthand', m, '--plg-conf', '80'], {}, None,
            dict(event_type='discovery', target='trunc_shorthand', message=m, warn=['message'], analogy=gloss))


def case_broken_stderr_pipe():
    # Both fields cut while stderr's reader is gone: each warning's write
    # raises SIGPIPE. emit.sh must still exit 0 and store, send and log the
    # same bytes as with a live stderr.
    t, m = text(130), text(700)
    exp = dict(event_type='note', target=t, message=m, warn=['target', 'message'], closed_stderr=True)
    return ['note', t, m], {}, None, exp


def case_vitals_700():
    m = text(700)
    return ['vitals', '', m], {}, None, dict(event_type='vitals', target='', message=m, warn=[], archived=False)


def case_c_locale_bytes():
    # 300 two-byte characters + 3 ASCII: 603 bytes, 303 characters. Under
    # LC_ALL=C bash counts bytes, so the old cut (and the warning) is in bytes
    # and lands on a character boundary here.
    m = '\u00e9' * 300 + 'abc'
    exp = dict(event_type='note', target='trunc_case', message=m, warn=['message'], unit='bytes')
    return ['note', 'trunc_case', m], {'LC_ALL': 'C'}, None, exp


def case_utf8_locale_chars():
    m = '\u00e9' * 300 + 'abc'
    return ['note', 'trunc_case', m], {}, None, dict(event_type='note', target='trunc_case', message=m, warn=[])


def case_utf8_locale_cut():
    m = '\u00e9' * 700
    return ['note', 'trunc_case', m], {}, None, dict(event_type='note', target='trunc_case', message=m, warn=['message'])


SORRY_DB = {'sorrys': [{'decl_name': 'Demo.trunc_thm', 'difficulty': 'hard', 'attempts': 2}]}
ENRICHED_SUFFIX = ' [rated hard | 2 prior attempts]'


def case_proved_enrichment():
    # 590 authored characters + the 32-character .sorry-db note = 622 stored
    # before the cut; the warning names the note as part of the length.
    m = text(590)
    exp = dict(event_type='proved', target='trunc_thm', message=m + ENRICHED_SUFFIX, warn=['message'], note=True)
    return ['proved', 'trunc_thm', m], {}, SORRY_DB, exp


def case_env_cannot_fake_enrichment():
    m = text(700)
    exp = dict(event_type='note', target='trunc_case', message=m, warn=['message'], note=False)
    return ['note', 'trunc_case', m], {'_EMIT_ENRICHED': '1', 'ENRICHMENT': 'x'}, None, exp


def case_env_cannot_move_cap():
    m = text(700)
    exp = dict(event_type='note', target='trunc_case', message=m, warn=['message'])
    return ['note', 'trunc_case', m], {'_EMIT_MESSAGE_CAP': '5000', '_EMIT_TARGET_CAP': '5000'}, None, exp


CASES = {name[len('case_'):]: fn for name, fn in globals().items() if name.startswith('case_')}


def run_case(source, name):
    argv, env, sorry_db, exp = CASES[name]()
    return check(Run(source, argv, env, sorry_db, exp.get('closed_stderr', False)), **exp)


class TruncationWarningContract(unittest.TestCase):
    """The real scripts/emit.sh against every case."""

    @classmethod
    def setUpClass(cls):
        cls.source = EMIT.read_text(encoding='utf-8')

    def test_cases(self):
        for name in CASES:
            with self.subTest(case=name):
                self.assertEqual(run_case(self.source, name), [])

    def test_enriched_message_keeps_its_first_600(self):
        # Spelled out once: what the proved case stores is the authored text
        # plus the first 10 characters of the note, nothing else.
        argv, env, db, exp = case_proved_enrichment()
        run = Run(self.source, argv, env, db)
        self.assertEqual(run.events[0]['message'], text(590) + ' [rated ha')
        self.assertEqual(len(run.events[0]['message']), 600)


# ── Mutation controls ────────────────────────────────────────────────────
MUTANTS = {
    # name: (anchor, replacement, case, the tag that case must report).
    # anchor/replacement may be equal-length tuples (edits applied together)
    # and the tag a tuple (every tag must be reported).
    'warning_removed': ('if [ "${#MESSAGE}" -gt "$_EMIT_MESSAGE_CAP" ]; then',
                        'if false; then', 'message_700', 'no-warning'),
    'warning_on_stdout': ('"$1" "$2" "$unit" "${4:-}" "$3" "$(( $2 - $3 ))" >&2',
                          '"$1" "$2" "$unit" "${4:-}" "$3" "$(( $2 - $3 ))"', 'message_700', 'warning-on-stdout'),
    'dropped_off_by_one': ('"$(( $2 - $3 ))" >&2', '"$(( $2 - $3 + 1 ))" >&2', 'message_601', 'wrong-numbers'),
    'warns_at_the_cap': ('if [ "${#MESSAGE}" -gt "$_EMIT_MESSAGE_CAP" ]; then',
                         'if [ "${#MESSAGE}" -ge "$_EMIT_MESSAGE_CAP" ]; then', 'message_600', 'spurious-warning'),
    'unit_always_characters': ('[ "${#sample}" -eq 1 ] || unit=bytes', 'true || unit=bytes',
                               'c_locale_bytes', 'wrong-unit'),
    'cap_moved': ('_EMIT_MESSAGE_CAP=600', '_EMIT_MESSAGE_CAP=550', 'message_700', 'stored-message'),
    'cut_removed': ('MESSAGE="${MESSAGE:0:$_EMIT_MESSAGE_CAP}"', 'MESSAGE="${MESSAGE}"',
                    'message_700', 'stored-message'),
    'target_warning_removed': ('if [ "${#TARGET}" -gt "$_EMIT_TARGET_CAP" ]; then',
                               'if false; then', 'target_130', 'no-warning'),
    'cap_read_from_env': ('_EMIT_MESSAGE_CAP=600', '_EMIT_MESSAGE_CAP="${_EMIT_MESSAGE_CAP:-600}"',
                          'env_cannot_move_cap', 'stored-message'),
    'note_from_env': ('_EMIT_ENRICHED=""   #', '_EMIT_ENRICHED="${_EMIT_ENRICHED:-}"   #',
                      'env_cannot_fake_enrichment', 'wrong-note'),
    # The printf back in emit.sh's own shell, "|| true" kept: SIGPIPE is a
    # signal, not a status, so "|| true" cannot catch it and the shell dies
    # before archiving. The subshell is what the broken_stderr_pipe case pins.
    'subshell_removed': (("( printf 'emit.sh: WARNING", '"$(( $2 - $3 ))" >&2 ) || true'),
                         ("printf 'emit.sh: WARNING", '"$(( $2 - $3 ))" >&2 || true'),
                         'broken_stderr_pipe', ('sigpipe', 'archive-missing')),
}
DEATH_TAGS = {'exit-code', 'sigpipe'}


class MutationControls(unittest.TestCase):
    """Each planted defect must be caught by the check it targets."""

    @classmethod
    def setUpClass(cls):
        cls.source = EMIT.read_text(encoding='utf-8')

    def test_mutants_are_caught(self):
        for name, (anchor, replacement, case, tag) in MUTANTS.items():
            with self.subTest(mutant=name):
                anchors = (anchor,) if isinstance(anchor, str) else anchor
                replacements = (replacement,) if isinstance(replacement, str) else replacement
                tags = (tag,) if isinstance(tag, str) else tag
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
                fails = run_case(mutant, case)
                if not DEATH_TAGS & set(tags):
                    self.assertNotIn('exit-code', fails, f'{name} crashed instead of misbehaving')
                for t in tags:
                    self.assertIn(t, fails, f'{name} was not caught on {case}: {fails}')
                # The real script passes the same case, so the tag is the mutant's doing.
                self.assertEqual(run_case(self.source, case), [])


if __name__ == '__main__':
    unittest.main(verbosity=2)
