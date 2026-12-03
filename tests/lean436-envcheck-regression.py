#!/usr/bin/env python3
"""Offline process-boundary controls for bundled checker coverage and failure handling."""

import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

REPO = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location("integrity_summary", REPO / "scripts/integrity-summary.py")
INTEGRITY = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(INTEGRITY)


def executable(path, text):
    path.write_text(text)
    path.chmod(0o755)


class BundledReplayTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="physproof-bundled-replay-")
        self.root = Path(self.temp.name)
        for directory in ["bin", "toolchain/bin", "toolchain/lib/lean/Lean", "scripts", "PhysProof", ".lake/packages",
                          ".lake/build/lib/lean/PhysProof"]:
            (self.root / directory).mkdir(parents=True, exist_ok=True)
        for name in ["envcheck.sh", "EnvcheckCoverage.lean", "_lean_sources.py"]:
            shutil.copy(REPO / "scripts" / name, self.root / "scripts" / name)
        (self.root / "lean-toolchain").write_text("leanprover/lean4:v4.36.0-rc1\n")
        self.modules = ["PhysProof", "PhysProof.A", "PhysProof.B", "PhysProof.C"]
        for name in self.modules:
            source = self.root / (name.replace(".", "/") + ".lean")
            source.write_text("-- fixture\n")
            self.artifact(name).write_text("fixture artifact\n")
            for suffix in [".server", ".private"]:
                Path(str(self.artifact(name)) + suffix).write_text("fixture module part\n")
        for name in ["LeanChecker.olean", "Lean/Replay.olean", "Lean/Replay.ir.sig"]:
            (self.root / "toolchain/lib/lean" / name).write_text("trusted checker library\n")
        executable(self.root / "bin/elan", "#!/usr/bin/env python3\nfrom pathlib import Path\nprint(Path('toolchain/bin/lean').resolve())\n")
        executable(self.root / "bin/lake", """#!/usr/bin/env python3
import os, sys
assert sys.argv[1] == 'env'
if os.environ.get('FIXTURE_MODE') == 'silent_process':
    print('fixture process stopped')
    sys.exit(3)
os.execvp(sys.argv[2], sys.argv[2:])
""")
        executable(self.root / "toolchain/bin/lean", """#!/usr/bin/env python3
import json, os, sys, time
from pathlib import Path
assert sys.argv[1] == '--json'
assert Path(os.environ['LEAN_PATH'].split(os.pathsep)[0]).resolve() == Path('toolchain/lib/lean').resolve()
assert Path(os.environ['PHYSPROOF_ENVCHECK_TOOLCHAIN_LIB']).resolve() == Path('toolchain/lib/lean').resolve()
assert int(os.environ['PHYSPROOF_ENVCHECK_WORKERS']) >= 1
mode = os.environ.get('FIXTURE_MODE', 'clean')
action = os.environ['PHYSPROOF_ENVCHECK_ACTION']
names = Path(os.environ['PHYSPROOF_ENVCHECK_MODULE_LIST']).read_text().splitlines()
graph = {'PhysProof': ['PhysProof.A'], 'PhysProof.A': [],
         'PhysProof.B': ['PhysProof.C'], 'PhysProof.C': []}
if mode == 'corrupt':
    print('error: corrupted module header', file=sys.stderr)
    sys.exit(1)
rows = []
if action == 'replay':
    with Path('calls.jsonl').open('a') as handle:
        handle.write(json.dumps(names) + '\\n')
    if mode == 'failure':
        print('uncaught exception: invalid declaration')
        sys.exit(1)
    if mode == 'timeout': sys.exit(124)
    if mode == 'slow': time.sleep(30)
    if mode == 'moved':
        with Path('.lake/build/lib/lean/PhysProof/A.olean').open('a') as handle:
            handle.write('changed')
    if mode == 'changed_list':
        Path(os.environ['PHYSPROOF_ENVCHECK_MODULE_LIST']).write_text('PhysProof\\n')
    if mode == 'text_error':
        print(json.dumps({'severity': 'error', 'data': 'fixture rejection'}))
        sys.exit(0)
    if mode == 'missing_ack': names = names[:-1]
    rows = [{'replayed': name} for name in names]
    print(json.dumps({'severity': 'information', 'data': '\\n'.join(map(json.dumps, rows))}))
    sys.exit(0)
assert action == 'headers'
for name in names:
    if mode == 'missing_header' and name == 'PhysProof.B': continue
    path = Path('.lake/build/lib/lean') / (name.replace('.', '/') + '.olean')
    if mode == 'shadowed' and name == 'PhysProof.B': path = Path('other.olean')
    parts = [str(path.resolve()) + suffix for suffix in ['', '.server', '.private']]
    if mode == 'legacy': parts = parts[:1]
    if mode == 'missing_part_census': parts = parts[:-1]
    row = {'module': name, 'path': str(path.resolve()), 'imports': graph[name],
           'is_module': mode != 'legacy', 'parts': parts}
    rows.append(row)
    if mode == 'duplicate' and name == 'PhysProof.B': rows.append(row)
print(json.dumps({'severity': 'information', 'data': '\\n'.join(map(json.dumps, rows))}))
""")
        # Identity-only sentinel: the bounded adapter must never invoke CLI
        # namespace mode (which would spawn an unbounded per-module task pool).
        executable(self.root / "toolchain/bin/leanchecker", """#!/bin/sh
echo 'invalid declaration: unexpected checker CLI invocation' >&2
exit 99
""")
        self.env = {**os.environ, "PATH": f"{self.root / 'bin'}:{os.environ['PATH']}",
                    "ENVCHECK_TIMEOUT": "0", "ENVCHECK_WORKERS": "8"}

    def tearDown(self):
        self.temp.cleanup()

    def artifact(self, name):
        return self.root / ".lake/build/lib/lean" / (name.replace(".", "/") + ".olean")

    def run_wrapper(self, mode="clean", expected=0, force=True, summary=False, **extra_env):
        result = subprocess.run(["bash", "scripts/envcheck.sh", *(["--force"] if force else []),
                                 *(["--summary"] if summary else [])],
                                cwd=self.root, env={**self.env, "FIXTURE_MODE": mode, **extra_env},
                                text=True, capture_output=True, timeout=15)
        self.assertEqual(result.returncode, expected, result.stdout + result.stderr)
        # Summary consumers classify the verdict on stdout, not progress stderr.
        return result.stdout if summary else result.stdout + result.stderr

    def test_unknown_flags_fail_before_replay(self):
        result = subprocess.run(["bash", "scripts/envcheck.sh", "--unknown"],
                                cwd=self.root, env=self.env, text=True, capture_output=True)
        self.assertEqual(result.returncode, 2)
        self.assertIn("unknown envcheck argument", result.stderr)
        self.assertFalse((self.root / "calls.jsonl").exists())

    def test_compiled_census_includes_orphans_and_uses_exact_modules(self):
        output = self.run_wrapper()
        self.assertIn("4 modules", output)
        receipt = json.loads((self.root / ".lake/envcheck-coverage.json").read_text())
        self.assertEqual(receipt["modules"], self.modules)
        self.assertTrue(receipt["completed"])
        self.assertEqual(receipt["completed_modules"], self.modules)
        self.assertEqual(receipt["workers"], 8)
        self.assertEqual(receipt["timeout_seconds"], 0)
        self.assertEqual(receipt["fingerprint_algorithm"], "envcheck-fingerprint-v5-bundled-complete-parts")
        self.assertIn("trusted imported environments", receipt["claim"])
        self.assertIn("unsafe/partial constants skipped", receipt["claim"])
        self.assertEqual(len(receipt["module_parts"]["PhysProof.B"]["parts"]), 3)
        self.assertEqual([json.loads(line) for line in (self.root / "calls.jsonl").read_text().splitlines()],
                         [self.modules])
        self.assertIn("cached", self.run_wrapper(force=False))
        self.run_wrapper(ENVCHECK_WORKERS="3", ENVCHECK_TIMEOUT="2400")
        receipt3 = json.loads((self.root / ".lake/envcheck-coverage.json").read_text())
        self.assertEqual(receipt3["workers"], 3)
        self.assertEqual(receipt3["timeout_seconds"], 2400)
        for bad_w in ["0", "-1", "65", "nope"]:
            self.assertIn("positive integer", self.run_wrapper(expected=1, ENVCHECK_WORKERS=bad_w))
        for bad_t in ["-1", "nope", "1.5"]:
            self.assertIn("non-negative integer", self.run_wrapper(expected=1, ENVCHECK_TIMEOUT=bad_t))

    def test_checker_content_changes_invalidate_cache(self):
        self.run_wrapper()
        binary = self.root / "toolchain/bin/leanchecker"
        old = binary.stat()
        binary.write_text(binary.read_text().replace("invalid declaration", "invalid declaratioN"))
        os.utime(binary, ns=(old.st_atime_ns, old.st_mtime_ns))
        self.assertNotIn("cached", self.run_wrapper(force=False))

    def test_helper_content_changes_invalidate_cache(self):
        self.run_wrapper()
        with (self.root / "scripts/EnvcheckCoverage.lean").open("a") as handle:
            handle.write("\n-- fixture change\n")
        self.assertNotIn("cached", self.run_wrapper(force=False))

    def test_private_proof_and_checker_ir_changes_invalidate_cache(self):
        for path in [Path(str(self.artifact("PhysProof.B")) + ".private"),
                     self.root / "toolchain/lib/lean/Lean/Replay.ir.sig"]:
            with self.subTest(path=path):
                self.run_wrapper()
                old = path.stat()
                path.write_text(path.read_text().upper())
                os.utime(path, ns=(old.st_atime_ns, old.st_mtime_ns))
                self.assertNotIn("cached", self.run_wrapper(force=False))

    def test_toolchain_library_precedes_inherited_shadow_path(self):
        shadow = self.root / "shadow"
        shadow.mkdir()
        (shadow / "LeanChecker.olean").write_text("untrusted shadow")
        self.run_wrapper(LEAN_PATH=str(shadow))
        receipt = json.loads((self.root / ".lake/envcheck-coverage.json").read_text())
        self.assertEqual(receipt["checker_libraries"]["LeanChecker"]["path"],
                         str(self.root / "toolchain/lib/lean/LeanChecker.olean"))

    def test_missing_module_parts_cannot_pass(self):
        for suffix in [".private", ".server"]:
            with self.subTest(suffix=suffix):
                path = Path(str(self.artifact("PhysProof.B")) + suffix)
                original = path.read_bytes()
                path.unlink()
                self.assertIn("incomplete or mismatched module parts", self.run_wrapper(expected=1))
                path.write_bytes(original)

    def test_legacy_modules_need_only_the_single_artifact(self):
        for name in self.modules:
            for suffix in [".server", ".private"]:
                Path(str(self.artifact(name)) + suffix).unlink()
        self.run_wrapper("legacy")
        receipt = json.loads((self.root / ".lake/envcheck-coverage.json").read_text())
        self.assertTrue(all(not row["is_module"] and len(row["parts"]) == 1
                            for row in receipt["module_parts"].values()))

    def test_missing_compiled_module_cannot_pass(self):
        self.artifact("PhysProof.C").unlink()
        self.assertIn("missing compiled project module PhysProof.C", self.run_wrapper(expected=1))

    def test_stale_source_cannot_pass(self):
        source = self.root / "PhysProof/A.lean"
        artifact_time = self.artifact("PhysProof.A").stat().st_mtime_ns
        os.utime(source, ns=(artifact_time + 1000000000, artifact_time + 1000000000))
        self.assertIn("source newer", self.run_wrapper(expected=1))

    def test_bad_coverage_cannot_pass(self):
        for mode in ["missing_header", "shadowed", "duplicate", "corrupt", "missing_part_census"]:
            with self.subTest(mode=mode):
                self.assertNotIn("Environment replay: CLEAN", self.run_wrapper(mode, expected=1))

    def test_failure_and_text_rejection_cannot_pass(self):
        for mode in ["failure", "text_error"]:
            with self.subTest(mode=mode):
                self.assertIn("ERRORS DETECTED", self.run_wrapper(mode, expected=1))

    def test_clean_summary_and_cache_retain_replay_scope(self):
        for force in [True, False]:
            with self.subTest(force=force):
                output = self.run_wrapper(force=force, summary=True)
                self.assertIn("Environment replay: CLEAN (4 modules covered;", output)
                self.assertIn("selected safe non-partial project declarations replayed", output)
                self.assertIn("imports trusted; project/native axioms permitted", output)
                self.assertEqual(INTEGRITY.classify(output), "pass")
                self.assertEqual("cached" in output, not force)
        self.assertEqual(len((self.root / "calls.jsonl").read_text().splitlines()), 1)

    def test_silent_process_failure_never_passes_summary_or_cache(self):
        normal = self.run_wrapper("silent_process", expected=1)
        self.assertIn("process exit 3; 0 diagnosed errors", normal)
        self.assertNotIn("ERRORS DETECTED (0", normal)
        for force in [True, False]:
            with self.subTest(force=force):
                output = self.run_wrapper("silent_process", force=force, summary=True)
                self.assertIn("Environment replay: FAILED (process exit 3; 0 diagnosed errors)", output)
                self.assertIn("NOT verified", output)
                self.assertEqual(INTEGRITY.classify(output), "critical")
                self.assertEqual("cached" in output, not force)
        self.run_wrapper("clean", expected=1, force=False)
        self.assertFalse((self.root / "calls.jsonl").exists())

    def test_classifier_rejects_legacy_zero_error_failure_text(self):
        self.assertEqual(INTEGRITY.classify("Environment replay: 0 ERRORS detected"), "critical")
        self.assertEqual(INTEGRITY.classify("Environment replay: FAILED (process exit 3)"), "critical")

    def test_timeouts_never_cache_a_verdict(self):
        self.assertIn("TIMEOUT", self.run_wrapper("timeout", expected=1))
        self.assertFalse((self.root / ".envcheck-result").exists())
        self.assertIn("TIMEOUT", self.run_wrapper("slow", expected=1, ENVCHECK_TIMEOUT="1"))
        self.assertFalse((self.root / ".envcheck-result").exists())

    def test_moving_artifacts_never_cache_a_verdict(self):
        self.assertIn("NOT a verdict", self.run_wrapper("moved", expected=1))
        self.assertFalse((self.root / ".envcheck-result").exists())
        output = self.run_wrapper("moved", summary=True)
        self.assertIn("NOT a verdict", output)
        self.assertEqual(INTEGRITY.classify(output), "warning")
        self.assertFalse((self.root / ".envcheck-result").exists())

    def test_changed_module_list_or_missing_acknowledgements_cannot_pass(self):
        for mode in ["changed_list", "missing_ack"]:
            with self.subTest(mode=mode):
                self.assertNotIn("CLEAN", self.run_wrapper(mode, expected=1))

    def test_fingerprint_json_is_read_only_and_matches_receipt(self):
        res = subprocess.run(
            ["bash", "scripts/envcheck.sh", "--fingerprint-json"],
            cwd=self.root, env=self.env, text=True, capture_output=True
        )
        self.assertEqual(res.returncode, 0, res.stderr)
        fp_data = json.loads(res.stdout)
        self.assertEqual(fp_data["schema_version"], 1)
        self.assertEqual(fp_data["fingerprint_algorithm"], "envcheck-fingerprint-v5-bundled-complete-parts")
        self.assertEqual(fp_data["checker_mode"], "bundled")
        self.assertEqual(fp_data["workers"], 8)
        self.assertEqual(fp_data["timeout_seconds"], 0)
        self.assertTrue(fp_data["scope"]["read_only"])
        self.assertFalse(fp_data["scope"]["strict_multi_kernel_certification"])
        self.assertFalse((self.root / ".envcheck-result").exists())
        self.assertFalse((self.root / ".lake/envcheck-coverage.json").exists())
        self.assertFalse((self.root / "calls.jsonl").exists())

        self.run_wrapper(ENVCHECK_WORKERS="5", ENVCHECK_TIMEOUT="2400")
        receipt = json.loads((self.root / ".lake/envcheck-coverage.json").read_text())
        self.assertEqual(fp_data["fingerprint"], receipt["input_fingerprint"])
        self.assertEqual(fp_data["fingerprint_algorithm"], receipt["fingerprint_algorithm"])
        self.assertEqual(receipt["workers"], 5)
        self.assertEqual(receipt["timeout_seconds"], 2400)

        # Admission passing receipt resources into --fingerprint-json matches exactly:
        matched = subprocess.run(
            ["bash", "scripts/envcheck.sh", "--fingerprint-json"],
            cwd=self.root,
            env={
                **self.env,
                "ENVCHECK_WORKERS": str(receipt["workers"]),
                "ENVCHECK_TIMEOUT": str(receipt["timeout_seconds"]),
            },
            text=True,
            capture_output=True,
        )
        self.assertEqual(matched.returncode, 0, matched.stderr)
        matched_data = json.loads(matched.stdout)
        self.assertEqual(matched_data["workers"], receipt["workers"])
        self.assertEqual(matched_data["timeout_seconds"], receipt["timeout_seconds"])
        self.assertEqual(matched_data["fingerprint_algorithm"], receipt["fingerprint_algorithm"])
        self.assertEqual(matched_data["fingerprint"], receipt["input_fingerprint"])

        # Explicit worker or timeout mismatch is surfaced in the JSON payload:
        mismatch_w = json.loads(
            subprocess.check_output(
                ["bash", "scripts/envcheck.sh", "--fingerprint-json"],
                cwd=self.root,
                env={**self.env, "ENVCHECK_WORKERS": "2", "ENVCHECK_TIMEOUT": "2400"},
                text=True,
            )
        )
        self.assertNotEqual(mismatch_w["workers"], receipt["workers"])
        mismatch_t = json.loads(
            subprocess.check_output(
                ["bash", "scripts/envcheck.sh", "--fingerprint-json"],
                cwd=self.root,
                env={**self.env, "ENVCHECK_WORKERS": "5", "ENVCHECK_TIMEOUT": "1800"},
                text=True,
            )
        )
        self.assertNotEqual(mismatch_t["timeout_seconds"], receipt["timeout_seconds"])

        for bad_env in [{"ENVCHECK_WORKERS": "0"}, {"ENVCHECK_TIMEOUT": "nope"}]:
            bad = subprocess.run(
                ["bash", "scripts/envcheck.sh", "--fingerprint-json"],
                cwd=self.root, env={**self.env, **bad_env}, text=True, capture_output=True
            )
            self.assertNotEqual(bad.returncode, 0)

        (self.root / "lean-toolchain").unlink()
        missing_tc = subprocess.run(
            ["bash", "scripts/envcheck.sh", "--fingerprint-json"],
            cwd=self.root, env=self.env, text=True, capture_output=True
        )
        self.assertNotEqual(missing_tc.returncode, 0)


if __name__ == "__main__":
    unittest.main()
