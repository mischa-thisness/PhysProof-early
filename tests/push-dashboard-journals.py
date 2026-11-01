#!/usr/bin/env python3
"""Journal upload of scripts/push-dashboard.sh (deploy-09), end to end.

The script's own journal tail (from the SKIP_JOURNALS check to its final exit)
runs in bash inside a scratch git repository whose JOURNAL/ holds fixtures,
against a loopback fake of the Worker's /api/session, /api/sessions and
/api/session/<id>. The fake stores what it is sent the way routes.js does
(numeric ids folded, keeping the longest spelling; an empty svg keeps the
previous one; the index cuts goals at 180 UTF-16 units), records every POST,
and can fail chunk POSTs, hide sessions, or break the index. Nothing leaves
127.0.0.1.

Pinned: the first push from a checkout sends every journal; later pushes send
only sessions whose content changed, plus the newest; the live index can force
a re-send, and a goal past its cut or a number spelled two ways does not
force one; a failed chunk exits 1 and is re-sent next time; the record is per
dashboard URL, versioned, and needs git; the chunk POSTs never overlap
(PARALLEL_WORKERS = 1); a newest journal the dashboard does not serve fails
the push; FULL_JOURNAL_PUSH=1 (make deploy's push, and no other caller's)
sends every journal, which repairs one another checkout overwrote with the
same goal and count; an empty JOURNAL/ exits 0.

Also pinned, around the journals: each failure after the publish is written
to DASHBOARD_FAILURE_CAUSES_OUT (the fidelity check's "pushed but not live"
included, with a stub checker), and superend-session.sh's summary line,
cut from the script and run against a stub push, names a freshness failure
whenever there was one, a journal failure beside it, and no cause it was not
given; and the /api/sync size gate warns past 85% of the Worker's envelope
cap, which the real routes.js handler enforces at the same number.
"""
import json
import os
import re
import shutil
import subprocess
import tempfile
import threading
import time
import unittest
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / 'scripts' / 'push-dashboard.sh'
KEY = 'journals-test-only'
SOURCE = SCRIPT.read_text()
TAIL = SOURCE[SOURCE.index('if [ -n "${SKIP_JOURNALS:-}" ]; then'):]
# The failure-cause block near the top: empties DASHBOARD_FAILURE_CAUSES_OUT
# and defines record_failure_cause.
CAUSES_BLOCK = SOURCE[SOURCE.index('# DASHBOARD_FAILURE_CAUSES_OUT: emptied here'):
                      SOURCE.index('\n}\n', SOURCE.index('record_failure_cause() {')) + 3]
# What push-dashboard.sh has set by the time it reaches the journals.
PREAMBLE = '''set -euo pipefail
PUSH_RC=0
CLEANUP_FILES=""
trap 'rm -f $CLEANUP_FILES' EXIT
DASH_URL="$PHYSPROOF_DASH_URL"
SYNC_KEY="$PHYSPROOF_SYNC_KEY"
''' + CAUSES_BLOCK + '\n'
# The fidelity check (P7) that runs between the publish and the journals.
P7 = SOURCE[SOURCE.index('# P7 (s920): prove it landed.'):SOURCE.index('if [ -n "${SKIP_JOURNALS:-}" ]; then')]
# The words push-dashboard.sh writes, and superend-session.sh reads.
CAUSES = ('freshness', 'journal-upload', 'journal-not-served')


def norm(sid):
    return str(int(sid)) if re.fullmatch(r'[0-9]+', sid) else sid


def js_slice(s, n):
    """String.prototype.slice(0, n): n UTF-16 code units, not code points."""
    return s.encode('utf-16-le', 'surrogatepass')[:2 * n].decode('utf-16-le', 'surrogatepass')


class FakeWorker:
    def __init__(self):
        self.store, self.posts, self.fail_ids, self.hidden = {}, [], set(), set()
        self.index_status, self.inflight, self.max_inflight = 200, 0, 0
        self.lock = threading.Lock()
        fake = self

        class Handler(BaseHTTPRequestHandler):
            def log_message(self, *a):
                pass

            def reply(self, status, body):
                data = json.dumps(body).encode()
                self.send_response(status)
                self.send_header('Content-Type', 'application/json')
                self.send_header('Content-Length', str(len(data)))
                self.end_headers()
                self.wfile.write(data)

            def do_GET(self):
                if self.path == '/api/sessions':
                    if fake.index_status != 200:
                        return self.reply(fake.index_status, {'error': 'forced'})
                    rows = [{'id': e['id'], 'goal': js_slice(e['goal'], 180), 'sorrys_proved': e['sorrys_proved'] or 0}
                            for k, e in fake.store.items() if k not in fake.hidden]
                    return self.reply(200, {'sessions': rows, 'count': len(rows)})
                m = re.fullmatch(r'/api/session/(.+)', self.path)
                if m and norm(m.group(1)) in fake.store and norm(m.group(1)) not in fake.hidden:
                    return self.reply(200, {'ok': True, 'session': fake.store[norm(m.group(1))]})
                self.reply(404, {'ok': False})

            def do_POST(self):
                body = self.rfile.read(int(self.headers['Content-Length']))
                if self.path != '/api/session' or self.headers.get('X-Sync-Key') != KEY:
                    return self.reply(401, {'error': 'unauthorized'})
                with fake.lock:
                    fake.inflight += 1
                    fake.max_inflight = max(fake.max_inflight, fake.inflight)
                time.sleep(0.05)  # long enough for a second worker to overlap
                items = json.loads(body)['sessions']
                with fake.lock:
                    fake.inflight -= 1
                    fake.posts.append([(i['session_id'], i['markdown'].splitlines()[0]) for i in items])
                for i in items:
                    old = fake.store.get(norm(i['session_id']), {})
                    if old and len(i['session_id']) < len(old['id']):
                        continue                        # "007" outlives "7"
                    fake.store[norm(i['session_id'])] = {
                        'id': i['session_id'], 'goal': i.get('goal') or '', 'markdown': i.get('markdown') or '',
                        'svg': i.get('svg') or old.get('svg', ''), 'sorrys_proved': i.get('sorrys_proved') or 0}
                if any(norm(i['session_id']) in fake.fail_ids for i in items):
                    # Stored, then failed (a KV put that threw late): the index
                    # shows the sessions, so only the record can re-send them.
                    return self.reply(500, {'error': 'forced'})
                self.reply(200, {'ok': True, 'count': len(items)})

        self.server = ThreadingHTTPServer(('127.0.0.1', 0), Handler)
        self.url = 'http://127.0.0.1:%d' % self.server.server_address[1]
        threading.Thread(target=self.server.serve_forever, daemon=True).start()

    def close(self):
        self.server.shutdown()
        self.server.server_close()

    def sent(self, since=0):
        """Files (first markdown line) sent since POST number `since`, in order."""
        return [f for post in self.posts[since:] for _, f in post]


class JournalUpload(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp(prefix='journal-push-test-'))
        self.repo = self.tmp / 'repo'
        (self.repo / 'JOURNAL').mkdir(parents=True)
        self.git('init', '-q')
        for n in range(1, 34):
            self.journal('session-%03d' % n)
        (self.repo / 'JOURNAL' / 'session-004.svg').write_text('<svg>4</svg>')
        # Two files, one id: the Worker keeps the later (session-020.md).
        self.journal('session-020-extra')
        self.fake = FakeWorker()

    def tearDown(self):
        self.fake.close()
        shutil.rmtree(self.tmp, ignore_errors=True)

    def git(self, *args):
        subprocess.run(['git', *args], cwd=self.repo, check=True, capture_output=True)

    def journal(self, name, goal=None, extra=''):
        (self.repo / 'JOURNAL' / (name + '.md')).write_text(
            '%s\n\n## Goal\n%s\n\nBody.%s\n' % (name, goal or 'Goal of ' + name, extra), encoding='utf-8')

    def push(self, fake=None, body=TAIL, **extra):
        fake = fake or self.fake
        env = {k: v for k, v in os.environ.items()
               if not k.startswith('GIT_') and k not in ('FULL_JOURNAL_PUSH', 'DASHBOARD_FAILURE_CAUSES_OUT')}
        env.update(PHYSPROOF_DASH_URL=fake.url, PHYSPROOF_SYNC_KEY=KEY,
                   GIT_CEILING_DIRECTORIES=str(self.tmp), **extra)
        before = len(fake.posts)
        r = subprocess.run(['bash', '-c', PREAMBLE + body], cwd=self.repo, env=env,
                           capture_output=True, text=True, timeout=120)
        return r, fake.sent(before)

    def record(self):
        path = self.repo / '.git' / 'physproof-journal-push.json'
        return json.loads(path.read_text()) if path.exists() else None

    def test_first_push_sends_everything_then_only_what_changed(self):
        r, sent = self.push()
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        self.assertEqual(len(sent), 34, sent)
        self.assertEqual([len(p) for p in self.fake.posts], [15, 15, 4])
        self.assertLess(sent.index('session-020-extra'), sent.index('session-020'))
        self.assertIn('No journal upload record for this dashboard', r.stdout)
        self.assertIn('Pushed 34 session journals', r.stdout)
        self.assertEqual(self.fake.max_inflight, 1, 'chunk POSTs must stay serial (PARALLEL_WORKERS = 1)')
        self.assertEqual(len(self.record()['destinations'][self.fake.url]), 33)

        r, sent = self.push()
        self.assertEqual((r.returncode, sent), (0, ['session-033']), r.stdout)
        self.assertIn('Pushed 1 session journals (1 chunks, 1-way parallel; 33 unchanged since the last upload)', r.stdout)

        self.journal('session-010', extra=' Revised.')
        (self.repo / 'JOURNAL' / 'session-004.svg').write_text('<svg>4, redrawn</svg>')
        r, sent = self.push()
        self.assertEqual((r.returncode, sent), (0, ['session-004', 'session-010', 'session-033']), r.stdout)

        # A change to either file of one id re-sends both, in the original order.
        self.journal('session-020-extra', extra=' Revised.')
        r, sent = self.push()
        self.assertEqual(sent, ['session-020-extra', 'session-020', 'session-033'])
        self.assertEqual(self.fake.store['20']['markdown'].splitlines()[0], 'session-020')

    def test_live_index_overrides_the_record(self):
        self.assertEqual(self.push()[0].returncode, 0)
        self.fake.hidden.add('5')                       # the KV store lost it
        self.fake.store['6']['goal'] = 'Another checkout wrote this'
        self.fake.store['7']['sorrys_proved'] = 9
        r, sent = self.push()
        self.assertEqual(sent, ['session-005', 'session-006', 'session-007', 'session-033'], r.stdout)
        self.fake.hidden.clear()
        self.fake.index_status = 500
        r, sent = self.push()
        self.assertEqual((r.returncode, len(sent)), (0, 34), r.stdout)
        self.assertIn('Live journal index unreadable (HTTP 500); sending every journal', r.stdout)

    def test_goals_past_the_index_cut_do_not_force_a_resend(self):
        self.journal('session-011', goal='g' * 190)
        # A non-BMP character before the cut: 180 UTF-16 units are 179 code points.
        self.journal('session-012', goal='a' * 170 + '\U0001F600' + 'a' * 20)
        self.assertEqual(self.push()[0].returncode, 0)
        self.assertEqual([len(self.fake.store[k]['goal']) for k in ('11', '12')], [190, 191], 'goals reach the Worker uncut')
        r, sent = self.push()
        self.assertEqual((r.returncode, sent), (0, ['session-033']), r.stdout)

    def test_one_number_spelled_two_ways_is_one_session(self):
        # The Worker folds "007" and "7" and keeps the longer spelling, so
        # session-007.md stays live although session-7-notes.md posts after it.
        self.journal('session-7-notes')
        self.assertEqual(self.push()[0].returncode, 0)
        self.assertEqual(self.fake.store['7']['markdown'].splitlines()[0], 'session-007')
        r, sent = self.push()
        self.assertEqual((r.returncode, sent), (0, ['session-033']), r.stdout)
        self.journal('session-7-notes', extra=' Revised.')
        r, sent = self.push()
        self.assertEqual(sent, ['session-007', 'session-7-notes', 'session-033'], r.stdout)

    def test_a_record_of_another_version_is_ignored(self):
        self.assertEqual(self.push()[0].returncode, 0)
        path = self.repo / '.git' / 'physproof-journal-push.json'
        path.write_text(json.dumps(dict(self.record(), version=2)))
        r, sent = self.push()
        self.assertEqual((r.returncode, len(sent)), (0, 34), r.stdout)
        self.assertIn('No journal upload record for this dashboard', r.stdout)
        self.assertEqual(self.record()['version'], 1)

    def test_failed_chunk_exits_nonzero_and_is_sent_again(self):
        self.fake.fail_ids = {'18'}                     # in the second chunk
        r, sent = self.push()
        self.assertEqual(r.returncode, 1, r.stdout + r.stderr)
        self.assertIn('Chunk 2/3 failed (HTTP 500)', r.stdout)
        self.assertIn('❌ Pushed 19/34 journals (15 failed)', r.stdout)
        self.assertIn('Session journal push failed (exit 1)', r.stdout)
        failed_chunk = [f for _, f in self.fake.posts[1]]
        self.fake.fail_ids = set()
        r, sent = self.push()
        self.assertEqual(r.returncode, 0, r.stdout)
        self.assertEqual(sent, failed_chunk + ['session-033'])

    def test_record_is_per_dashboard_and_needs_git(self):
        self.assertEqual(len(self.push()[1]), 34)
        other = FakeWorker()                            # a second dashboard
        self.addCleanup(other.close)
        r, sent = self.push(other)
        self.assertEqual((r.returncode, len(sent)), (0, 34), r.stdout)
        self.assertEqual(sorted(self.record()['destinations']), sorted([self.fake.url, other.url]))
        shutil.rmtree(self.repo / '.git')
        for _ in range(2):
            r, sent = self.push()
            self.assertEqual((r.returncode, len(sent)), (0, 34), r.stdout)
        self.assertEqual(sorted(p.name for p in self.repo.iterdir()), ['JOURNAL'], 'no record outside git')

    def test_newest_journal_missing_after_the_push_fails_it(self):
        self.fake.hidden.add('33')                      # accepted, never served
        r, _ = self.push()
        self.assertEqual(r.returncode, 1, r.stdout)
        self.assertIn('Session 033 NOT on dashboard after retry (HTTP 404)', r.stdout)

    def test_the_uploader_keeps_one_worker(self):
        self.assertRegex(SOURCE, r'(?m)^PARALLEL_WORKERS = 1\b')

    def test_full_push_repairs_a_body_another_checkout_overwrote(self):
        self.assertEqual(self.push()[0].returncode, 0)
        # Another checkout uploads a body-only change: same goal, same count,
        # so the live index cannot tell, and an incremental push leaves it.
        self.fake.store['10']['markdown'] = 'session-010\n\n## Goal\nGoal of session-010\n\nDRAFT FROM B.\n'
        r, sent = self.push()
        self.assertEqual((r.returncode, sent), (0, ['session-033']), r.stdout)
        self.assertIn('DRAFT FROM B.', self.fake.store['10']['markdown'])
        self.fake.index_status = 500                    # a full push does not need the index
        r, sent = self.push(FULL_JOURNAL_PUSH='1')
        self.assertEqual((r.returncode, len(sent)), (0, 34), r.stdout)
        self.assertIn('FULL_JOURNAL_PUSH=1: sending every journal', r.stdout)
        self.assertNotIn('Live journal index unreadable', r.stdout)
        self.assertIn('Pushed 34 session journals (3 chunks, 1-way parallel)\n', r.stdout)
        self.assertNotIn('DRAFT FROM B.', self.fake.store['10']['markdown'])
        self.fake.index_status = 200
        r, sent = self.push()                           # the record is current again
        self.assertEqual((r.returncode, sent), (0, ['session-033']), r.stdout)
        r, sent = self.push(FULL_JOURNAL_PUSH='0')
        self.assertEqual(sent, ['session-033'], 'only "1" switches it on')

    def test_only_the_deploy_asks_for_a_full_push(self):
        users = sorted(p.relative_to(ROOT).as_posix() for p in [*(ROOT / 'scripts').glob('*.sh'), ROOT / 'Makefile']
                       if 'FULL_JOURNAL_PUSH=1' in p.read_text(errors='replace')
                       and p.name != 'push-dashboard.sh')
        self.assertEqual(users, ['scripts/deploy-dashboard.sh'], 'make sync and make end stay incremental')

    def test_an_empty_journal_directory_exits_zero(self):
        for f in (self.repo / 'JOURNAL').iterdir():
            f.unlink()
        r, sent = self.push()
        self.assertEqual((r.returncode, sent), (0, []), r.stdout + r.stderr)
        self.assertIn('No session journals found', r.stdout)
        self.assertNotIn('Verif', r.stdout)

    def causes(self):
        return self.causes_path.read_text().split() if self.causes_path.exists() else None

    def push_with_causes(self, body=TAIL, **extra):
        self.causes_path = self.tmp / 'causes'
        self.causes_path.write_text('freshness\n')      # a previous run's, emptied at start
        return self.push(body=body, DASHBOARD_FAILURE_CAUSES_OUT=str(self.causes_path), **extra)

    def test_each_journal_failure_is_written_as_a_cause(self):
        r, _ = self.push_with_causes()
        self.assertEqual((r.returncode, self.causes()), (0, []), r.stdout + r.stderr)
        self.fake.fail_ids = {'33'}                     # the newest is always sent
        r, _ = self.push_with_causes()
        self.assertEqual((r.returncode, self.causes()), (1, ['journal-upload']), r.stdout)
        self.fake.fail_ids = set()
        self.fake.hidden.add('33')
        r, _ = self.push_with_causes()
        self.assertEqual((r.returncode, self.causes()), (1, ['journal-not-served']), r.stdout)
        self.fake.fail_ids = {'33'}
        r, _ = self.push_with_causes()
        self.assertEqual((r.returncode, self.causes()), (1, ['journal-upload', 'journal-not-served']), r.stdout)

    def test_the_fidelity_failure_is_written_as_a_cause(self):
        (self.repo / 'scripts').mkdir()
        (self.repo / 'scripts' / 'check-dashboard-freshness.py').write_text(
            'import os, sys\nsys.exit(int(os.environ["STUB_FRESHNESS_RC"]))\n')
        body = 'RECORD_OK=true\n' + P7 + TAIL
        for rc, hide, want, code in [(0, False, [], 0), (1, False, ['freshness'], 1),
                                     (1, True, ['freshness', 'journal-not-served'], 1),
                                     (2, False, [], 0), (3, False, [], 0)]:
            with self.subTest(freshness_rc=rc, newest_hidden=hide):
                self.fake.hidden = {'33'} if hide else set()
                r, _ = self.push_with_causes(body=body, SKIP_BRIDGE='1', STUB_FRESHNESS_RC=str(rc))
                self.assertEqual((r.returncode, self.causes()), (code, want), r.stdout + r.stderr)
                self.assertEqual('PUSHED BUT NOT LIVE' in r.stderr, rc == 1)
        self.assertEqual(set(re.findall(r'(?m)record_failure_cause ([a-z-]+)(?=\s*(?:;|$))', SOURCE)), set(CAUSES))


class SuperendDashboardLine(unittest.TestCase):
    """superend-session.sh's data-sync loop, cut from the script and run
    against a stub push-dashboard.sh that writes a nonce and the causes it is
    given, the way the real one does (JournalUpload pins the real words)."""

    SUPEREND = (ROOT / 'scripts' / 'superend-session.sh').read_text()
    LOOP = SUPEREND[SUPEREND.index('DASH_SYNC_OK=false\nDASH_NONCE_FILE'):SUPEREND.index('# Deploy Cloudflare Worker')]
    STUB = '''#!/bin/bash
echo "stub push: causes=[${STUB_CAUSES:-}]"
[ -z "${STUB_NONCE:-}" ] || echo nonce-abc > "$DASHBOARD_RECORD_NONCE_OUT"
if [ -n "${DASHBOARD_FAILURE_CAUSES_OUT:-}" ]; then
    : > "$DASHBOARD_FAILURE_CAUSES_OUT"
    for c in ${STUB_CAUSES:-}; do echo "$c" >> "$DASHBOARD_FAILURE_CAUSES_OUT"; done
fi
exit "$STUB_RC"
'''

    def line(self, rc, causes='', nonce=True):
        with tempfile.TemporaryDirectory() as d:
            (Path(d) / 'scripts').mkdir()
            (Path(d) / 'scripts' / 'push-dashboard.sh').write_text(self.STUB)
            (Path(d) / 'end').mkdir()
            env = {'PATH': '/usr/bin:/bin', 'STUB_RC': str(rc), 'STUB_CAUSES': causes,
                   'STUB_NONCE': '1' if nonce else ''}
            r = subprocess.run(['bash', '-c', 'set -uo pipefail\nMAX_RETRIES=2\nTMPDIR_END="$PWD/end"\n'
                                + self.LOOP + '\necho "DASH_SYNC_OK=$DASH_SYNC_OK"'],
                               cwd=d, env=env, capture_output=True, text=True, timeout=60)
        self.assertEqual(r.returncode, 0, r.stderr)
        summary = [l for l in r.stdout.splitlines() if 'Dashboard data:' in l]
        self.assertEqual(len(summary), 1, r.stdout)
        return summary[0], r.stdout

    def test_each_combination_names_what_failed(self):
        fresh = 'NOT verified live (push-dashboard.sh exit 1); not retried, see .dashboard-freshness.json'
        journal_only = 'main payload published (HTTP 200, recorded) but the session journal upload failed'
        also = '; the session journal upload failed too (the next push re-sends it)'
        for causes, expect, absent in [
                ('freshness', [fresh], [journal_only, also]),
                ('journal-upload', [journal_only], [fresh]),
                ('journal-not-served', [journal_only], [fresh]),
                ('freshness journal-upload', [fresh + also], [journal_only]),
                ('freshness journal-not-served', [fresh + also], [journal_only]),
                ('journal-upload freshness', [fresh + also], [journal_only])]:
            with self.subTest(causes=causes):
                line, out = self.line(1, causes)
                for text in expect:
                    self.assertIn(text, line)
                for text in absent:
                    self.assertNotIn(text, line)
                self.assertIn('DASH_SYNC_OK=true', out)
                self.assertEqual(out.count('stub push'), 1, 'a published push is not retried')

    def test_it_reads_the_words_push_dashboard_writes(self):
        groups = re.findall(r"grep -qxE? '([a-z|-]+)' \"\$DASH_CAUSES_FILE\"", self.LOOP)
        self.assertEqual({w for g in groups for w in g.split('|')}, set(CAUSES))

    def test_no_cause_blames_nothing(self):
        line, out = self.line(2)
        self.assertIn('push-dashboard.sh exited 2 afterwards without naming a cause', line)
        self.assertNotIn('freshness', line)
        self.assertNotIn('journal', line)

    def test_success_and_an_unpublished_failure_are_unchanged(self):
        self.assertEqual(self.line(0)[0], '  Dashboard data: synced')
        line, out = self.line(1, nonce=False)
        self.assertEqual(line, '  Dashboard data: sync failed (push-dashboard.sh exit 1)')
        self.assertEqual(out.count('stub push'), 3, 'nothing published, so it is retried')
        self.assertIn('DASH_SYNC_OK=false', out)


class SyncEnvelopeCap(unittest.TestCase):
    """The near-cap warning on the /api/sync body, and its cap against the
    Worker's: the warning fires past 85% and never fails the push, and the
    real handler refuses one unit over the same number."""

    GATE = SOURCE[SOURCE.index('PAYLOAD_SIZE=$(stat -c%s "$PAYLOAD_FILE"'):
                  SOURCE.index('\nfi\n', SOURCE.index('if [ "$PAYLOAD_SIZE" -gt ')) + 4]

    def cap(self):
        m = re.search(r'(?m)^SYNC_ENVELOPE_CAP=(\d+)$', SOURCE)
        self.assertTrue(m, 'push-dashboard.sh defines SYNC_ENVELOPE_CAP')
        return int(m.group(1))

    def test_the_warning_cap_is_the_gate_cap(self):
        self.assertEqual(re.findall(r'"\$PAYLOAD_SIZE" -gt (\d+)', SOURCE), [str(self.cap())])

    def test_the_worker_refuses_one_unit_over_the_same_cap(self):
        routes = (ROOT / 'dashboard' / 'src' / 'api' / 'routes.js').as_uri()
        script = '''import { handleApiRequest } from %s;
const CAP = Number(process.argv[1]);
const stored = new Map();
const env = { SYNC_KEY: 'test-only', PHYSPROOF: {
  async put(k, v) { stored.set(k, String(v)); },
  async get(k, type) { const v = stored.has(k) ? stored.get(k) : null; return type === 'json' && v !== null ? JSON.parse(v) : v; },
  async delete(k) { stored.delete(k); },
  async list() { return { keys: [], list_complete: true }; } } };
const head = '{"git_hash":"abcdef1","sorry_db":{"stats":{"done":1,"total":2}},"pad":"';
const post = async units => {
  const url = new URL('/api/sync', 'https://example.test');
  const body = head + 'x'.repeat(units - head.length - 2) + '"}';
  return (await handleApiRequest(new Request(url, { method: 'POST', headers: { 'X-Sync-Key': 'test-only' }, body }),
                                 env, url.pathname, url)).status;
};
console.log(JSON.stringify([await post(CAP + 1), await post(CAP)]));
''' % json.dumps(routes)
        r = subprocess.run(['node', '--input-type=module', '-e', script, str(self.cap())],
                           capture_output=True, text=True, timeout=120)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertEqual(json.loads(r.stdout.strip().splitlines()[-1]), [413, 200])

    def test_the_warning_fires_past_85_percent_and_never_fails_the_push(self):
        cap = self.cap()
        threshold = cap * 85 // 100
        with tempfile.TemporaryDirectory() as d:
            payload = Path(d) / 'payload.json'
            for size, warns, rc in [(4096, False, 0), (threshold, False, 0), (threshold + 1, True, 0),
                                    (cap, True, 0), (cap + 1, True, 1)]:
                with self.subTest(size=size):
                    with open(payload, 'wb') as f:
                        f.truncate(size)                # sparse: only stat reads it
                    r = subprocess.run(['bash', '-c', 'set -euo pipefail\nPAYLOAD_FILE="$1"\n' + self.GATE + 'echo passed-the-gate',
                                        '_', str(payload)], capture_output=True, text=True, timeout=30)
                    self.assertEqual(r.returncode, rc, r.stdout + r.stderr)
                    self.assertEqual('over 85% of the Worker' in r.stderr, warns, r.stderr)
                    self.assertNotIn('85%', r.stdout, 'the warning goes to stderr')
                    self.assertEqual('passed-the-gate' in r.stdout, rc == 0)
                    if warns:
                        self.assertIn('%d bytes, over 85%% of the Worker\'s %d-byte envelope cap' % (size, cap), r.stderr)


if __name__ == '__main__':
    unittest.main(verbosity=1)
