#!/usr/bin/env python3
"""Exercise real planner/result-update code in independent fixture processes."""
import fcntl
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time
import unittest


ROOT = Path(__file__).resolve().parents[1]
RUNNER = r'''
import json, os, pathlib, runpy, sys, time
repo, action, name = sys.argv[1:]
sys.path.insert(0, str(pathlib.Path(repo) / 'scripts'))
module = runpy.run_path(str(pathlib.Path(repo) / 'scripts/meta-orchestrator.py'))
pathlib.Path('ready-' + name).touch()
if os.environ.get('WAIT_GATE'):
    until = time.monotonic() + 10
    while not pathlib.Path('go').exists():
        if time.monotonic() > until: sys.exit(98)
        time.sleep(0.01)
target = dict(name=name, file='PhysProof/' + name + '.lean', line=1,
              score=1, difficulty='easy', kind='theorem', verdict='ok')
try:
    if action == 'plan':
        module['write_claims']({name: dict(files=[target['file']], total_score=1,
                                         targets=[target])}, [])
    else:
        result = module['update_claims_agent'](
            name, branch='worker/' + name, completed=True,
            results=dict(build_ok=True, results=[dict(name=name, status='proved')]))
        if result is None: sys.exit(74)
except RuntimeError as exc:
    print(str(exc), file=sys.stderr)
    sys.exit(73)
'''


class ClaimsConcurrency(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix='physproof-plan-')
        self.addCleanup(self.tmp.cleanup)
        self.repo = Path(self.tmp.name)
        (self.repo / 'scripts').mkdir()
        for name in ('meta-orchestrator.py', '_statement_repairs.py'):
            shutil.copyfile(ROOT / 'scripts' / name, self.repo / 'scripts' / name)

    @staticmethod
    def stop(p):
        if p.poll() is None:
            p.kill()
        p.communicate()

    def spawn(self, action='plan', name='worker', gate=False):
        env = {**os.environ, 'PYTHONDONTWRITEBYTECODE': '1'}
        env.pop('WAIT_GATE', None)
        if gate:
            env['WAIT_GATE'] = '1'
        p = subprocess.Popen([sys.executable, '-c', RUNNER, str(self.repo), action, name],
                             cwd=self.repo, env=env, text=True,
                             stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        self.addCleanup(self.stop, p)
        return p

    def run_worker(self, action='plan', name='worker'):
        p = self.spawn(action, name)
        out, err = p.communicate(timeout=10)
        return p.returncode, out + err

    def ready(self, *names):
        deadline = time.monotonic() + 5
        while not all((self.repo / ('ready-' + n)).exists() for n in names):
            self.assertLess(time.monotonic(), deadline, 'fixture process did not start')
            time.sleep(0.01)

    def claims(self):
        return json.loads((self.repo / '.proof-claims.json').read_text())

    def test_simultaneous_planners_admit_only_one(self):
        processes = [self.spawn(name=n, gate=True) for n in ('one', 'two')]
        self.ready('one', 'two')
        (self.repo / 'go').touch()
        for p in processes:
            p.communicate(timeout=10)
        self.assertEqual(sorted(p.returncode for p in processes), [0, 73])
        winner = 'one' if processes[0].returncode == 0 else 'two'
        self.assertEqual(list(self.claims()['agents']), [winner])

    def test_nonterminal_and_invalid_plans_are_preserved(self):
        cases = [dict(status=s, agents={'old': {'completed_at': None}})
                 for s in ('planned', 'dispatched', 'unknown', 'agents_complete')]
        cases += [{}, [], None]
        for previous in cases:
            with self.subTest(previous=previous):
                raw = json.dumps(previous)
                (self.repo / '.proof-claims.json').write_text(raw)
                rc, out = self.run_worker()
                self.assertEqual(rc, 73, out)
                self.assertEqual((self.repo / '.proof-claims.json').read_text(), raw)
        (self.repo / '.proof-claims.json').write_text('{truncated')
        rc, out = self.run_worker()
        self.assertEqual(rc, 73, out)
        self.assertIn('unreadable', out)
        self.assertEqual((self.repo / '.proof-claims.json').read_text(), '{truncated')

    def test_planner_takes_result_update_lock_and_reads_after_lock(self):
        self.assertEqual(self.run_worker(name='old')[0], 0)
        with open(self.repo / '.proof-claims.lock', 'w') as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            planner = self.spawn(name='new')
            self.ready('new')
            time.sleep(0.1)
            self.assertIsNone(planner.poll(), 'planner did not wait for update lock')
            old = self.claims()
            old['agents']['old']['branch'] = 'worker/result-arrived'
            (self.repo / '.proof-claims.json').write_text(json.dumps(old))
        out, err = planner.communicate(timeout=10)
        self.assertEqual(planner.returncode, 73, out + err)
        self.assertEqual(self.claims(), old)

    def test_concurrent_result_update_survives_refused_replan(self):
        self.assertEqual(self.run_worker(name='old')[0], 0)
        claims = self.claims()
        # A second unfinished agent keeps the batch active when old finishes.
        claims['agents']['still-running'] = dict(claims['agents']['old'])
        claims['agent_count'] = 2
        (self.repo / '.proof-claims.json').write_text(json.dumps(claims))
        (self.repo / 'ready-old').unlink()
        updater = self.spawn('update', 'old', gate=True)
        planner = self.spawn('plan', 'new', gate=True)
        self.ready('old', 'new')
        (self.repo / 'go').touch()
        updater.communicate(timeout=10)
        planner.communicate(timeout=10)
        self.assertEqual((updater.returncode, planner.returncode), (0, 73))
        current = self.claims()
        self.assertEqual(current['agents']['old']['branch'], 'worker/old')
        self.assertEqual(current['agents']['old']['targets'][0]['result_status'], 'proved')
        self.assertIsNotNone(current['agents']['old']['completed_at'])
        self.assertIsNone(current['agents']['still-running']['completed_at'])

    def test_results_complete_plan_without_dispatch_call_and_are_archived(self):
        self.assertEqual(self.run_worker(name='old')[0], 0)
        prompts = self.repo / '.proof-agents'
        prompts.mkdir()
        (prompts / 'agent-1.md').write_text('original prompt')
        rc, out = self.run_worker('update', 'old')
        self.assertEqual(rc, 0, out)
        completed = self.claims()
        self.assertEqual(completed['status'], 'agents_complete')
        rc, out = self.run_worker(name='new')
        self.assertEqual(rc, 0, out)
        archives = list((prompts / 'archive').glob('completed-*/proof-claims.json'))
        self.assertEqual(len(archives), 1)
        self.assertEqual(json.loads(archives[0].read_text()), completed)
        self.assertEqual(archives[0].with_name('agent-1.md').read_text(), 'original prompt')
        self.assertEqual(list(self.claims()['agents']), ['new'])


if __name__ == '__main__':
    unittest.main()
