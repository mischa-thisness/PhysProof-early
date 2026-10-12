#!/usr/bin/env python3
"""Temporary-fixture tests: no real generators, credentials, server or upload."""
import base64
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest


REPO = Path(__file__).resolve().parents[1]
GUARD = REPO / "scripts/check-glossary-publication.py"
DEPLOY = REPO / "scripts/deploy-dashboard.sh"
EXPECTED = "PHYSPROOF_GLOSSARY_STRATEGY_SHA256"
RECEIPT = "PHYSPROOF_GLOSSARY_PUBLICATION_RECEIPT"


class PublicationGateTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="glossary-publication-test-")
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        for directory in ("scripts", "docs", "dashboard", "bin"):
            (self.root / directory).mkdir()
        self.strategy = self.root / "docs/STRATEGY.md"
        self.strategy.write_text("Reviewed concept and actual session.\n")
        self.expected = hashlib.sha256(self.strategy.read_bytes()).hexdigest()
        self.env = os.environ.copy()
        self.env.pop(EXPECTED, None)
        self.env.pop(RECEIPT, None)
        self.env.update(PYTHONDONTWRITEBYTECODE="1", FIXTURE_ROOT=str(self.root),
                        FIXTURE_EXIT="0", FIXTURE_CHANGE="0")
        self.env["FAKE_CREDENTIAL_SENTINEL"] = "must-not-appear-in-receipts"
        self.checker = self.root / "scripts/check-glossary-coverage.py"
        self.checker.write_text('''import os, sys
from pathlib import Path
root = Path(os.environ["FIXTURE_ROOT"])
assert Path.cwd() == root
assert sys.argv[1:] == ["--gate", "--require-reviewed"]
with (root / "events").open("a") as f: f.write("coverage\\n")
if os.environ["FIXTURE_CHANGE"] == "1":
    (root / "docs/STRATEGY.md").write_text("Changed during coverage.\\n")
sys.stdout.buffer.write(b"coverage stdout\\n")
sys.stdout.buffer.flush()
sys.stderr.buffer.write(b"coverage stderr \\xff\\n")
sys.stderr.buffer.flush()
raise SystemExit(int(os.environ["FIXTURE_EXIT"]))
''')

    def events(self):
        path = self.root / "events"
        return path.read_text().splitlines() if path.exists() else []

    def run_guard(self, expected=None, receipt=False):
        env = self.env.copy()
        if expected is not None:
            env[EXPECTED] = expected
        if receipt:
            env[RECEIPT] = str(self.root / "receipt.json")
        return subprocess.run([sys.executable, str(GUARD), "--root", str(self.root)],
                              cwd=self.root / "dashboard", env=env, capture_output=True)

    def test_unset_is_noop_even_without_sources(self):
        self.strategy.unlink()
        result = self.run_guard(receipt=True)
        self.assertEqual(result.returncode, 0)
        self.assertEqual(self.events(), [])
        self.assertFalse((self.root / "receipt.json").exists())

    def test_success_binds_exact_output_and_preserves_unrelated_files(self):
        sentinel = self.root / "unrelated-history.json"
        sentinel.write_bytes(b"immutable prior evidence")
        before = {p: p.read_bytes() for p in (self.strategy, self.checker, sentinel)}
        result = self.run_guard(self.expected, receipt=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        record = json.loads((self.root / "receipt.json").read_bytes())
        raw = base64.b64decode(record["coverage_output_base64"])
        self.assertEqual(raw, b"coverage stdout\ncoverage stderr \xff\n")
        self.assertEqual(record["coverage_output_sha256"], hashlib.sha256(raw).hexdigest())
        self.assertEqual(record["before_sha256"], self.expected)
        self.assertEqual(record["after_sha256"], self.expected)
        self.assertEqual(record["coverage_exit"], 0)
        self.assertEqual(record["cwd"], str(self.root))
        self.assertEqual(record["verdict"], "PASS")
        self.assertEqual((self.root / "receipt.json").stat().st_mode & 0o777, 0o600)
        self.assertNotIn(self.env["FAKE_CREDENTIAL_SENTINEL"], (self.root / "receipt.json").read_text())
        self.assertEqual(before, {p: p.read_bytes() for p in before})

    def test_malformed_or_empty_optin_fails_before_coverage(self):
        for value in ("", "A" * 64, "abc", "0" * 64 + "\n", "not-a-hash-secret"):
            with self.subTest(value=value):
                result = self.run_guard(value)
                self.assertEqual(result.returncode, 1)
                self.assertEqual(self.events(), [])
                self.assertNotIn(b"not-a-hash-secret", result.stderr)

    def test_hash_mismatch_fails_before_coverage(self):
        result = self.run_guard("0" * 64, receipt=True)
        self.assertEqual(result.returncode, 1)
        self.assertEqual(self.events(), [])
        record = json.loads((self.root / "receipt.json").read_bytes())
        self.assertIsNone(record["coverage_exit"])
        self.assertEqual(record["verdict"], "FAIL")

    def test_coverage_failure_is_fatal_and_preserves_output(self):
        self.env["FIXTURE_EXIT"] = "7"
        result = self.run_guard(self.expected, receipt=True)
        self.assertEqual(result.returncode, 1)
        record = json.loads((self.root / "receipt.json").read_bytes())
        self.assertEqual(record["coverage_exit"], 7)
        self.assertEqual(record["verdict"], "FAIL")
        self.assertIn(b"coverage stdout", result.stdout)

    def test_change_during_coverage_is_fatal(self):
        self.env["FIXTURE_CHANGE"] = "1"
        result = self.run_guard(self.expected, receipt=True)
        self.assertEqual(result.returncode, 1)
        record = json.loads((self.root / "receipt.json").read_bytes())
        self.assertNotEqual(record["after_sha256"], self.expected)
        self.assertIn("changed during", record["failure"])

    def test_missing_strategy_is_fatal(self):
        self.strategy.unlink()
        self.assertEqual(self.run_guard(self.expected).returncode, 1)
        self.assertEqual(self.events(), [])

    def test_missing_coverage_checker_is_fatal(self):
        self.checker.unlink()
        self.assertEqual(self.run_guard(self.expected).returncode, 1)

    def test_existing_receipt_is_preserved_and_refuses_publication(self):
        receipt = self.root / "receipt.json"
        receipt.write_bytes(b"prior receipt")
        self.assertEqual(self.run_guard(self.expected, receipt=True).returncode, 1)
        self.assertEqual(receipt.read_bytes(), b"prior receipt")

    def test_symlink_receipt_cannot_overwrite_source(self):
        (self.root / "receipt.json").symlink_to(self.strategy)
        before = self.strategy.read_bytes()
        self.assertEqual(self.run_guard(self.expected, receipt=True).returncode, 1)
        self.assertEqual(self.strategy.read_bytes(), before)

    def deploy_fixture(self):
        # Run the real deploy script through the new gate. Every pre-gate
        # dependency is a local stub; the next validation stub stops the script
        # before any server, credential lookup or network operation can occur.
        # Isolate the existing script's fixed diagnostic path as well; the
        # executable deployment logic and new gate are otherwise unchanged.
        (self.root / "scripts/deploy-dashboard.sh").write_text(
            DEPLOY.read_text().replace("/tmp/atlas-build.log", str(self.root / "atlas-build.log")))
        shutil.copy2(GUARD, self.root / "scripts/check-glossary-publication.py")
        (self.root / "scripts/push-dashboard.sh").write_text("#!/bin/bash\nexit 0\n")
        (self.root / "scripts/refresh-dashboard-metrics.sh").write_text("#!/bin/bash\nexit 0\n")
        (self.root / "scripts/build-proof-atlas.py").write_text('''import sys, json
from pathlib import Path
p = Path(sys.argv[sys.argv.index("--out") + 1]); p.mkdir()
(p / "manifest.json").write_text(json.dumps({"hash": "fixture"}))
''')
        self.executable("npm", '''from pathlib import Path
import os
r = Path(os.environ["FIXTURE_ROOT"])
with (r / "events").open("a") as f: f.write("build\\n")
(r / "dashboard/dist").mkdir()
(r / "dashboard/dist/index.js").write_text("// fixture worker")
if os.environ.get("FIXTURE_GENERATOR_CHANGE") == "1":
    (r / "docs/STRATEGY.md").write_text("Generator changed reviewed source.\\n")
''')
        self.executable("node", '''from pathlib import Path
import os, sys
assert sys.argv[1].endswith("scripts/validate-dashboard-js.js")
with (Path(os.environ["FIXTURE_ROOT"]) / "events").open("a") as f:
    f.write("post_gate_validation\\n")
raise SystemExit(88)
''')
        self.env["PATH"] = str(self.root / "bin") + os.pathsep + self.env["PATH"]

    def executable(self, name, body):
        path = self.root / "bin" / name
        path.write_text("#!" + sys.executable + "\n" + body)
        path.chmod(0o755)

    def run_deploy(self, expected=None):
        self.deploy_fixture()
        env = self.env.copy()
        if expected is not None:
            env[EXPECTED] = expected
        return subprocess.run(["bash", str(self.root / "scripts/deploy-dashboard.sh")],
                              cwd=self.root, env=env, capture_output=True)

    def test_deploy_unset_preserves_default_path(self):
        self.run_deploy()
        self.assertEqual(self.events(), ["build", "post_gate_validation"])

    def test_deploy_success_runs_strict_gate_after_build(self):
        self.run_deploy(self.expected)
        self.assertEqual(self.events(), ["build", "coverage", "post_gate_validation"])

    def test_deploy_stops_on_generator_changed_source(self):
        self.env["FIXTURE_GENERATOR_CHANGE"] = "1"
        result = self.run_deploy(self.expected)
        self.assertEqual(result.returncode, 1)
        self.assertEqual(self.events(), ["build"])
        self.assertIn(b"nothing uploaded", result.stdout)

    def test_deploy_stops_on_coverage_failure(self):
        self.env["FIXTURE_EXIT"] = "7"
        result = self.run_deploy(self.expected)
        self.assertEqual(result.returncode, 1)
        self.assertEqual(self.events(), ["build", "coverage"])

    def test_deploy_empty_optin_is_not_silently_disabled(self):
        result = self.run_deploy("")
        self.assertEqual(result.returncode, 1)
        self.assertEqual(self.events(), ["build"])

    def test_deploy_gate_precedes_credentials_and_uploads(self):
        text = DEPLOY.read_text()
        gate = text.index('if [ "${PHYSPROOF_GLOSSARY_STRATEGY_SHA256+x}" = x ]; then')
        self.assertLess(text.index('(cd "$PROJECT_DIR/dashboard" && npm run build)'), gate)
        self.assertLess(gate, text.index('# ── Resolve Cloudflare credentials'))
        self.assertLess(gate, text.index('DEPLOY_RESPONSE=$(curl'))
        self.assertLess(gate, text.index('if ! REQUIRE_DASHBOARD_SYNC=1 SKIP_BUILD=1'))


if __name__ == "__main__":
    unittest.main(verbosity=2)
