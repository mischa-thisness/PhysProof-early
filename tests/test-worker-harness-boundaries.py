#!/usr/bin/env python3
"""Worktree setup and post-commit publication boundaries in throwaway Git repos."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]


class WorkerBoundaries(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix='physproof-worker-boundary-')
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.repo = self.root / 'primary'
        self.repo.mkdir()
        self.log = self.root / 'published'
        self.env = {k: v for k, v in os.environ.items() if not k.startswith('GIT_')}
        self.env.update(GIT_CONFIG_GLOBAL='/dev/null', GIT_CONFIG_NOSYSTEM='1',
                        PROBE_LOG=str(self.log))
        self.git(self.repo, 'init', '-q', '-b', 'main')
        (self.repo / 'scripts').mkdir()
        (self.repo / '.githooks').mkdir()
        shutil.copyfile(ROOT / 'scripts/setup-worktree.sh', self.repo / 'scripts/setup-worktree.sh')
        shutil.copyfile(ROOT / '.githooks/post-commit', self.repo / '.githooks/post-commit')
        for script, label in [('sync-nature.sh', 'nature'), ('sync-heartbeats.sh', 'heartbeats'),
                              ('dashboard-autosync.sh', 'autosync')]:
            (self.repo / 'scripts' / script).write_text(
                '#!/bin/bash\nprintf "%s\\n" ' + label + ' >> "$PROBE_LOG"\n')
        for script in ('extract-heartbeats.py', 'extract-heartbeat-signals.py'):
            (self.repo / 'scripts' / script).write_text('')
        (self.repo / 'Claude.Nature.md').write_text('baseline nature\n')
        (self.repo / 'heartbeats.md').write_text('baseline heartbeat\n')
        self.git(self.repo, 'add', 'scripts', '.githooks', 'Claude.Nature.md', 'heartbeats.md')
        self.git(self.repo, 'commit', '-qm', 'baseline')
        (self.repo / 'Claude.Nature.md').write_text('changed nature\n')
        (self.repo / 'heartbeats.md').write_text('changed heartbeat\n')
        self.git(self.repo, 'commit', '-qam', 'authored changes')

    def git(self, repo, *args):
        return subprocess.run(['git', '-C', str(repo), '-c', 'user.name=Fixture',
                               '-c', 'user.email=fixture@example.invalid',
                               '-c', 'commit.gpgsign=false', '-c', 'core.hooksPath=/dev/null',
                               *args], env=self.env, capture_output=True, text=True,
                              check=True).stdout.strip()

    def hook(self, repo):
        result = subprocess.run(['bash', '.githooks/post-commit'], cwd=repo, env=self.env,
                                capture_output=True, text=True, timeout=10)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        return set(self.log.read_text().splitlines()) if self.log.exists() else set()

    def test_primary_main_runs_existing_publication_paths(self):
        self.assertEqual(self.hook(self.repo), {'nature', 'heartbeats', 'autosync'})

    def test_primary_feature_branch_does_not_publish(self):
        self.git(self.repo, 'switch', '-qc', 'worker/topic')
        self.assertEqual(self.hook(self.repo), set())

    def test_primary_detached_head_does_not_publish(self):
        self.git(self.repo, 'switch', '-q', '--detach')
        self.assertEqual(self.hook(self.repo), set())

    def test_linked_worktree_on_main_does_not_publish(self):
        self.git(self.repo, 'switch', '-qc', 'worker/primary')
        linked = self.root / 'linked'
        self.git(self.repo, 'worktree', 'add', '-q', str(linked), 'main')
        self.assertEqual(self.hook(linked), set())

    def test_setup_copies_private_cache_but_no_credentials(self):
        (self.repo / '.lake').mkdir()
        (self.repo / '.lake/cache-example').write_text('cached module')
        (self.repo / '.env').write_text('FIXTURE_CREDENTIAL=local-fixture-value\n')
        linked = self.root / 'linked'
        self.git(self.repo, 'worktree', 'add', '-q', '-b', 'worker/proof', str(linked), 'main')
        result = subprocess.run(['bash', 'scripts/setup-worktree.sh'], cwd=linked,
                                env=self.env, capture_output=True, text=True, timeout=10)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertFalse((linked / '.env').exists())
        self.assertEqual((linked / '.lake/cache-example').read_text(), 'cached module')
        (linked / '.lake/cache-example').write_text('worker changed cache')
        self.assertEqual((self.repo / '.lake/cache-example').read_text(), 'cached module')
        self.assertIn('bash scripts/lake-build.sh PhysProof.Module.Name', result.stdout)

    def test_setup_rejects_shared_and_dangling_cache_symlinks(self):
        (self.repo / '.lake').mkdir()
        (self.repo / '.lake/sentinel').write_text('primary cache')
        linked = self.root / 'linked'
        self.git(self.repo, 'worktree', 'add', '-q', '-b', 'worker/proof', str(linked), 'main')
        for target in (self.repo / '.lake', self.root / 'missing-cache'):
            with self.subTest(target=target):
                (linked / '.lake').symlink_to(target, target_is_directory=True)
                result = subprocess.run(['bash', 'scripts/setup-worktree.sh'], cwd=linked,
                                        env=self.env, capture_output=True, text=True, timeout=10)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn('Refusing', result.stderr)
                self.assertTrue((linked / '.lake').is_symlink())
                self.assertEqual((self.repo / '.lake/sentinel').read_text(), 'primary cache')
                (linked / '.lake').unlink()


if __name__ == '__main__':
    unittest.main()
