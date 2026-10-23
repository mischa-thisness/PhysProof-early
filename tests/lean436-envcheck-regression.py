#!/usr/bin/env python3
"""Offline process-boundary controls for bundled checker coverage and failure handling."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

REPO = Path(__file__).resolve().parents[1]


def executable(path, text):
    path.write_text(text)
    path.chmod(0o755)


class BundledReplayTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="physproof-bundled-replay-")
        self.root = Path(self.temp.name)
        for directory in ["bin", "toolchain/bin", "scripts", "PhysProof", ".lake/packages",
                          ".lake/build/lib/lean/PhysProof"]:
            (self.root / directory).mkdir(parents=True, exist_ok=True)
        for name in ["envcheck.sh", "EnvcheckCoverage.lean"]:
            shutil.copy(REPO / "scripts" / name, self.root / "scripts" / name)
        (self.root / "lean-toolchain").write_text("leanprover/lean4:v4.36.0-rc1\n")
        self.modules = ["PhysProof", "PhysProof.A", "PhysProof.B", "PhysProof.C"]
        for name in self.modules:
            source = self.root / (name.replace(".", "/") + ".lean")
            source.write_text("-- fixture\n")
            self.artifact(name).write_text("fixture artifact\n")
        executable(self.root / "bin/elan", "#!/usr/bin/env python3\nfrom pathlib import Path\nprint(Path('toolchain/bin/lean').resolve())\n")
        executable(self.root / "bin/lake", """#!/usr/bin/env python3
import os, sys
assert sys.argv[1] == 'env'
os.execvp(sys.argv[2], sys.argv[2:])
""")
        executable(self.root / "toolchain/bin/lean", """#!/usr/bin/env python3
import json, os, sys, time
from pathlib import Path
assert sys.argv[1] == '--json'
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
    row = {'module': name, 'path': str(path.resolve()), 'imports': graph[name]}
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

    def run_wrapper(self, mode="clean", expected=0, force=True, **extra_env):
        result = subprocess.run(["bash", "scripts/envcheck.sh", *(["--force"] if force else [])],
                                cwd=self.root, env={**self.env, "FIXTURE_MODE": mode, **extra_env},
                                text=True, capture_output=True, timeout=15)
        self.assertEqual(result.returncode, expected, result.stdout + result.stderr)
        return result.stdout + result.stderr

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
        self.assertEqual(receipt["workers"], 1)
        self.assertIn("trusted imported environments", receipt["claim"])
        self.assertEqual([json.loads(line) for line in (self.root / "calls.jsonl").read_text().splitlines()],
                         [self.modules])
        self.assertIn("cached", self.run_wrapper(force=False))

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

    def test_missing_compiled_module_cannot_pass(self):
        self.artifact("PhysProof.C").unlink()
        self.assertIn("missing compiled project module PhysProof.C", self.run_wrapper(expected=1))

    def test_stale_source_cannot_pass(self):
        source = self.root / "PhysProof/A.lean"
        artifact_time = self.artifact("PhysProof.A").stat().st_mtime_ns
        os.utime(source, ns=(artifact_time + 1000000000, artifact_time + 1000000000))
        self.assertIn("source newer", self.run_wrapper(expected=1))

    def test_bad_coverage_cannot_pass(self):
        for mode in ["missing_header", "shadowed", "duplicate", "corrupt"]:
            with self.subTest(mode=mode):
                self.assertNotIn("Environment replay: CLEAN", self.run_wrapper(mode, expected=1))

    def test_failure_and_text_rejection_cannot_pass(self):
        for mode in ["failure", "text_error"]:
            with self.subTest(mode=mode):
                self.assertIn("ERRORS DETECTED", self.run_wrapper(mode, expected=1))

    def test_timeouts_never_cache_a_verdict(self):
        self.assertIn("TIMEOUT", self.run_wrapper("timeout", expected=1))
        self.assertFalse((self.root / ".envcheck-result").exists())
        self.assertIn("TIMEOUT", self.run_wrapper("slow", expected=1, ENVCHECK_TIMEOUT="1"))
        self.assertFalse((self.root / ".envcheck-result").exists())

    def test_moving_artifacts_never_cache_a_verdict(self):
        self.assertIn("NOT a verdict", self.run_wrapper("moved", expected=1))
        self.assertFalse((self.root / ".envcheck-result").exists())

    def test_changed_module_list_or_missing_acknowledgements_cannot_pass(self):
        for mode in ["changed_list", "missing_ack"]:
            with self.subTest(mode=mode):
                self.assertNotIn("CLEAN", self.run_wrapper(mode, expected=1))


if __name__ == "__main__":
    unittest.main()
