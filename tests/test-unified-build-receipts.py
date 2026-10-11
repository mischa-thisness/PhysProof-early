#!/usr/bin/env python3
"""A fresh build may add evidence; it may not overwrite an earlier receipt."""
import fcntl
import importlib.util
import json
import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / 'scripts/build-unified-validation.py'
spec = importlib.util.spec_from_file_location('unified', SCRIPT)
unified = importlib.util.module_from_spec(spec)
spec.loader.exec_module(unified)


class BuildReceipts(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory()
        self.addCleanup(self.directory.cleanup)
        self.root = Path(self.directory.name)
        for path, text in {
            'PhysProof/Example.lean': 'example : 1 = 1 := rfl\n',
            'PhysProof.lean': 'import PhysProof.Example\n',
            'lakefile.toml': 'name = "PhysProof"\n',
            'lake-manifest.json': '{"packages": []}\n',
            'lean-toolchain': 'leanprover/lean4:v4.30.0-rc1\n',
            str(unified.RECEIPT): '{"historical": true}\n',
            str(unified.RECEIPT.parent / 'lean-build.log'): 'Historical retained log\n',
            str(unified.RECEIPT_INDEX): json.dumps([str(unified.RECEIPT)]) + '\n',
        }.items():
            destination = self.root / path
            destination.parent.mkdir(parents=True, exist_ok=True)
            destination.write_text(text)
        self.history = {p: p.read_bytes() for p in self.root.rglob('*') if p.is_file()}
        self.receipt = Path('META/new-evidence/build.json')
        self.log = Path('.last-build-output')
        unified.begin_build(self.root)
        self.simulate_build()

    def simulate_build(self, log=None, exit_code='0', target=''):
        log = log or self.log
        base = json.loads((self.root / unified.CHECKPOINT).read_text())['created_ns'] + 1_000_000
        for i, (suffix, contents) in enumerate([
            ('.target', target), ('', 'Build completed successfully\n' * 200), ('.exit', exit_code),
        ]):
            path = self.root / (str(log) + suffix)
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(contents)
            os.utime(path, ns=(base + i, base + i))

    def record(self, **kwargs):
        return unified.record_build(self.root, self.receipt, **kwargs)

    def assert_rejected(self, message, **kwargs):
        before = (self.root / unified.RECEIPT_INDEX).read_bytes()
        with self.assertRaisesRegex((ValueError, FileNotFoundError), message):
            self.record(**kwargs)
        self.assertEqual((self.root / unified.RECEIPT_INDEX).read_bytes(), before)
        self.assertFalse((self.root / self.receipt).exists())
        self.assertFalse((self.root / self.receipt.parent / 'lean-build.log').exists())

    def test_new_success_retains_full_log_and_registers_after_validation(self):
        receipt = self.record()
        for path, contents in self.history.items():
            if path != self.root / unified.RECEIPT_INDEX:
                self.assertEqual(path.read_bytes(), contents)
        saved = self.root / receipt['log']
        self.assertEqual(saved.read_bytes(), (self.root / self.log).read_bytes())
        self.assertEqual(receipt['log_sha256'], receipt['full_log_sha256'])
        self.assertEqual(json.loads((self.root / unified.RECEIPT_INDEX).read_text()),
                         [str(unified.RECEIPT), str(self.receipt)])
        self.assertTrue(unified.build_receipt(self.root, unified.fingerprint(self.root))[2])

    def test_explicit_wrapper_log_can_be_retained_without_any_rewrite(self):
        log = Path('META/new-evidence/verification-build.log')
        self.simulate_build(log=log)
        before = (self.root / log).read_bytes(), (self.root / log).stat().st_mtime_ns
        receipt = self.record(log_path=log, saved_log_path=log)
        self.assertEqual(receipt['log'], str(log))
        self.assertEqual(before, ((self.root / log).read_bytes(), (self.root / log).stat().st_mtime_ns))
        self.assertFalse((self.root / self.receipt.parent / 'lean-build.log').exists())

    def test_existing_receipt_is_immutable(self):
        before = (self.root / unified.RECEIPT).read_bytes()
        with self.assertRaisesRegex(ValueError, 'overwrite a retained receipt'):
            unified.record_build(self.root, unified.RECEIPT)
        self.assertEqual((self.root / unified.RECEIPT).read_bytes(), before)
        self.assertEqual((self.root / unified.RECEIPT_INDEX).read_bytes(), self.history[self.root / unified.RECEIPT_INDEX])

    def test_existing_log_is_immutable(self):
        saved = unified.RECEIPT.parent / 'lean-build.log'
        before = (self.root / saved).read_bytes()
        self.assert_rejected('overwrite a retained log', saved_log_path=saved)
        self.assertEqual((self.root / saved).read_bytes(), before)

    def test_duplicate_record_does_not_touch_log_receipt_or_index(self):
        self.record()
        paths = [self.root / self.receipt, self.root / self.receipt.parent / 'lean-build.log',
                 self.root / unified.RECEIPT_INDEX]
        before = [(p.read_bytes(), p.stat().st_mtime_ns) for p in paths]
        with self.assertRaisesRegex(ValueError, 'overwrite a retained receipt'):
            self.record()
        self.assertEqual(before, [(p.read_bytes(), p.stat().st_mtime_ns) for p in paths])

    def test_failed_build_cannot_add_evidence(self):
        self.simulate_build(exit_code='1')
        self.assert_rejected('did not succeed')

    def test_invalid_exit_code_cannot_add_evidence(self):
        self.simulate_build(exit_code='not-an-exit-code')
        self.assert_rejected('did not succeed')

    def test_targeted_build_cannot_add_full_build_evidence(self):
        self.simulate_build(target='PhysProof.Example')
        self.assert_rejected('full wrapper build is required')

    def test_missing_exit_sidecar_cannot_add_evidence(self):
        (self.root / (str(self.log) + '.exit')).unlink()
        self.assert_rejected('No such file')

    def test_old_log_or_old_sidecars_cannot_add_evidence(self):
        for suffix in ('', '.target', '.exit'):
            with self.subTest(suffix=suffix):
                self.simulate_build()
                os.utime(self.root / (str(self.log) + suffix), ns=(1, 1))
                self.assert_rejected('predates the checkpoint')

    def test_changed_source_cannot_add_evidence(self):
        (self.root / 'PhysProof/Example.lean').write_text('example : 2 = 2 := rfl\n')
        self.assert_rejected('Sources changed since')

    def test_changed_build_configuration_cannot_add_evidence(self):
        (self.root / 'lean-toolchain').write_text('different-toolchain\n')
        self.assert_rejected('Sources changed since')

    def test_touched_root_or_configuration_after_log_cannot_add_evidence(self):
        for name in ('PhysProof.lean', 'lake-manifest.json'):
            with self.subTest(name=name):
                path = self.root / name
                prior = path.stat().st_mtime_ns
                after = (self.root / self.log).stat().st_mtime_ns + 1000
                os.utime(path, ns=(after, after))
                self.assert_rejected('Sources changed after the build log')
                os.utime(path, ns=(prior, prior))

    def test_invalid_checkpoint_cannot_add_evidence(self):
        checkpoint = self.root / unified.CHECKPOINT
        data = json.loads(checkpoint.read_text())
        data['created_ns'] = True
        checkpoint.write_text(json.dumps(data))
        self.assert_rejected('Invalid build checkpoint')

    def test_active_wrapper_build_cannot_add_evidence(self):
        with (self.root / '.lake-build.lock').open('a') as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            self.assert_rejected('still running')

    def test_empty_log_cannot_add_evidence(self):
        log = self.root / self.log
        stamp = log.stat().st_mtime_ns
        log.write_bytes(b'')
        os.utime(log, ns=(stamp, stamp))
        self.assert_rejected('log is empty')

    def test_invalid_index_preserves_all_evidence(self):
        (self.root / unified.RECEIPT_INDEX).write_text('{"wrong": "shape"}\n')
        self.assert_rejected('Invalid validation build receipt index')

    def test_index_collision_does_not_recreate_missing_receipt(self):
        (self.root / unified.RECEIPT_INDEX).write_text(json.dumps([str(self.receipt)]))
        self.assert_rejected('already registered')

    def test_evidence_cannot_escape_checkout(self):
        self.assert_rejected('inside the checkout', saved_log_path='../outside.log')

    def test_writer_rejects_reader_forbidden_paths_before_writes(self):
        for path in (Path('.git/run/build.json'), Path('META/../escape/build.json'),
                     Path('META/.env/build.json')):
            with self.subTest(path=path):
                before = {p.relative_to(self.root): p.read_bytes()
                          for p in self.root.rglob('*') if p.is_file()}
                with self.assertRaisesRegex(ValueError, 'inside the checkout'):
                    unified.record_build(self.root, path)
                self.assertEqual(before, {p.relative_to(self.root): p.read_bytes()
                                         for p in self.root.rglob('*') if p.is_file()})
                self.assertFalse((self.root / '.lake-build.lock').exists())

    def test_absolute_in_checkout_receipt_remains_readable(self):
        self.receipt = self.root / self.receipt
        receipt = self.record()
        self.assertEqual(receipt['log'], 'META/new-evidence/lean-build.log')
        self.assertTrue(unified.build_receipt(self.root, unified.fingerprint(self.root))[2])

    def test_symlinked_index_parent_cannot_write_outside_checkout(self):
        outside = tempfile.TemporaryDirectory()
        self.addCleanup(outside.cleanup)
        external = Path(outside.name) / 'data'
        shutil.move(self.root / 'data', external)
        (self.root / 'data').symlink_to(external, target_is_directory=True)
        before = (external / unified.RECEIPT_INDEX.name).read_bytes()
        self.assert_rejected('inside the checkout')
        self.assertEqual((external / unified.RECEIPT_INDEX.name).read_bytes(), before)
        self.assertFalse((self.root / '.lake-build.lock').exists())

    def test_symlinked_index_leaf_is_not_replaced_or_read(self):
        index = self.root / unified.RECEIPT_INDEX
        retained = self.root / 'retained-index.json'
        index.rename(retained)
        index.symlink_to(retained)
        before = retained.read_bytes()
        self.assert_rejected('inside the checkout')
        self.assertTrue(index.is_symlink())
        self.assertEqual(retained.read_bytes(), before)

    def test_symlinked_lock_paths_cannot_create_external_locks(self):
        for relative, directory in (('.state/cache', True), ('.lake-build.lock', False),
                                    ('.state/cache/validation-build-receipts.lock', False)):
            with self.subTest(relative=relative):
                outside = tempfile.TemporaryDirectory()
                self.addCleanup(outside.cleanup)
                external = Path(outside.name) / 'target'
                if directory:
                    external.mkdir()
                alias = self.root / relative
                alias.parent.mkdir(parents=True, exist_ok=True)
                if alias.exists():
                    alias.rmdir()  # Empty fixture cache directory only.
                alias.symlink_to(external, target_is_directory=directory)
                self.assert_rejected('inside the checkout')
                if directory:
                    self.assertEqual(list(external.iterdir()), [])
                else:
                    self.assertFalse(external.exists())
                alias.unlink()

    def test_checkpoint_and_sidecar_aliases_rejected_before_retaining_evidence(self):
        for relative in (unified.CHECKPOINT, Path(str(self.log) + '.exit'),
                         Path(str(self.log) + '.target')):
            with self.subTest(relative=relative):
                original = self.root / relative
                retained = original.with_name(original.name + '.retained')
                original.rename(retained)
                original.symlink_to(retained)
                self.assert_rejected('inside the checkout')
                original.unlink()
                retained.rename(original)

    def test_begin_build_rejects_aliased_checkpoint_without_overwriting(self):
        checkpoint = self.root / unified.CHECKPOINT
        retained = checkpoint.with_name('retained-checkpoint.json')
        checkpoint.rename(retained)
        checkpoint.symlink_to(retained)
        before = retained.read_bytes()
        with self.assertRaisesRegex(ValueError, 'inside the checkout'):
            unified.begin_build(self.root)
        self.assertEqual(retained.read_bytes(), before)

    def test_default_cli_requires_new_receipt_before_writing_anything(self):
        result = subprocess.run(['python3', str(SCRIPT), '--record-build'],
                                capture_output=True, text=True)
        self.assertEqual(result.returncode, 2)
        self.assertIn('--record-build requires --receipt', result.stderr)

    def test_explicit_checkpoint_is_create_only(self):
        checkpoint = Path('META/new-evidence/checkpoint.json')
        unified.begin_build(self.root, checkpoint)
        before = (self.root / checkpoint).read_bytes()
        with self.assertRaises(FileExistsError):
            unified.begin_build(self.root, checkpoint)
        self.assertEqual((self.root / checkpoint).read_bytes(), before)

    def test_record_uses_explicit_checkpoint(self):
        checkpoint = Path('META/new-evidence/checkpoint.json')
        (self.root / checkpoint).parent.mkdir(parents=True)
        (self.root / checkpoint).write_bytes((self.root / unified.CHECKPOINT).read_bytes())
        (self.root / unified.CHECKPOINT).unlink()
        receipt = self.record(checkpoint_path=checkpoint)
        self.assertEqual(receipt['source_fingerprint'], unified.fingerprint(self.root))

    def test_reader_requires_un_targeted_wrapper_command(self):
        commands = {
            'bash scripts/lake-build.sh': True,
            'LAKE_QUIET=1 LAKE_NO_EMIT=1 bash scripts/lake-build.sh': True,
            'lake clean PhysProof; LAKE_BUILD_LOG=/tmp/build.log bash scripts/lake-build.sh': True,
            'bash scripts/lake-build.sh PhysProof.A': False,
            'lake build PhysProof.A': False,
            'echo bash scripts/lake-build.sh': False,
            'bash scripts/lake-build.sh; echo done': False,
            '"unterminated': False,
            None: False,
        }
        for command, expected in commands.items():
            with self.subTest(command=command):
                self.assertEqual(unified.full_build_command(command), expected)


if __name__ == '__main__':
    unittest.main()
