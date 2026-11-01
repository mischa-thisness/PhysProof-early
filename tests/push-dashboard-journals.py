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
the push.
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
# What push-dashboard.sh has set by the time it reaches the journals.
PREAMBLE = '''set -euo pipefail
PUSH_RC=0
CLEANUP_FILES=""
trap 'rm -f $CLEANUP_FILES' EXIT
DASH_URL="$PHYSPROOF_DASH_URL"
SYNC_KEY="$PHYSPROOF_SYNC_KEY"
'''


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

    def push(self, fake=None):
        fake = fake or self.fake
        env = {k: v for k, v in os.environ.items() if not k.startswith('GIT_')}
        env.update(PHYSPROOF_DASH_URL=fake.url, PHYSPROOF_SYNC_KEY=KEY,
                   GIT_CEILING_DIRECTORIES=str(self.tmp))
        before = len(fake.posts)
        r = subprocess.run(['bash', '-c', PREAMBLE + TAIL], cwd=self.repo, env=env,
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


if __name__ == '__main__':
    unittest.main(verbosity=1)
