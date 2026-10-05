#!/usr/bin/env python3
"""Run the shipped Layer 3 gate with controlled browser-process outcomes.

No deployment, browser, credentials, or network are involved. The node double
replaces the external process only; the actual shell gate must set both verdicts
and continue to the later post-deploy checks even on a browser failure.
"""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SOURCE = (ROOT / "scripts/deploy-dashboard.sh").read_text()
GATE = SOURCE[SOURCE.index("# Layer 3: Full Puppeteer smoke test"):
              SOURCE.index("# Sync sorry-db + audit data BEFORE Layer 4")]
CORE = """  ✓ PASS: #app-shell exists and is visible (exists=true, visible=true)
  ✓ PASS: #header exists and is visible (exists=true, visible=true)
  ✓ PASS: #content exists and is visible (exists=true, visible=true)
"""
CLEAN = CORE + "All assertions passed.\n"


class BrowserGateTests(unittest.TestCase):
    def run_gate(self, output, exit_code=0, *, dependency=True, runner=True):
        with tempfile.TemporaryDirectory(prefix="physproof-browser-gate-") as tmp:
            work = Path(tmp)
            (work / "tests").mkdir()
            if runner:
                (work / "tests/dashboard-smoke.js").touch()
            (work / "browser-output").write_text(output)
            node = work / "node"
            node.write_text("""#!/bin/bash
if [ "$1" = -e ]; then exit "$BROWSER_DEPENDENCY_EXIT"; fi
cat "$PROJECT_DIR/browser-output"
exit "$BROWSER_EXIT"
""")
            node.chmod(0o755)
            result = subprocess.run(
                ["bash", "-c", "set -euo pipefail\nPROD_OK=true\n" + GATE
                 + '\nprintf "VERDICT:%s:%s\\n" "$LAYER3_OK" "$PROD_OK"\n'],
                env={**os.environ, "PATH": str(work) + os.pathsep + os.environ["PATH"],
                     "PROJECT_DIR": str(work), "DOMAIN": "dashboard.invalid",
                     "BROWSER_DEPENDENCY_EXIT": "0" if dependency else "1",
                     "BROWSER_EXIT": str(exit_code)},
                text=True, capture_output=True, timeout=10)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        return result.stdout

    def assert_gate(self, accepted, output, exit_code=0, **kwargs):
        actual = self.run_gate(output, exit_code, **kwargs)
        verdict = "true:true" if accepted else "false:false"
        self.assertIn("VERDICT:" + verdict, actual)
        if not accepted:
            self.assertNotIn("✅ Layer 3", actual)

    def test_completed_core_checks_pass(self):
        self.assert_gate(True, CLEAN)

    def test_intentional_soft_warning_does_not_block(self):
        self.assert_gate(True, CORE + "  ⚠ WARN: VIZ-D3-02: Fallback content (soft)\n"
                         + "All hard assertions passed (1 soft warning).\n")

    def test_s913_missing_chrome_fatal_cannot_certify_zero_tests(self):
        self.assert_gate(False, "Launching headless browser ...\n"
                         + "FATAL: Could not find Chrome (ver. 131.0.6778.204).\n", 1)

    def test_nonzero_exit_after_core_passes_blocks(self):
        self.assert_gate(False, CLEAN, 137)

    def test_core_failure_blocks(self):
        self.assert_gate(False, CLEAN.replace("✓ PASS: #header", "✗ FAIL: #header"), 1)

    def test_other_hard_failure_blocks(self):
        self.assert_gate(False, CORE + "  ✗ FAIL: ATLAS-03: page error\n"
                         + "Some assertions FAILED.\n", 1)

    def test_hard_failure_blocks_even_if_child_exits_zero(self):
        self.assert_gate(False, CLEAN + "  ✗ FAIL: ATLAS-03: page error\n")

    def test_fatal_blocks_even_if_child_exits_zero(self):
        self.assert_gate(False, CLEAN + "FATAL: interrupted after results\n")

    def test_zero_assertions_blocks_even_with_success_summary(self):
        self.assert_gate(False, "All assertions passed.\n")

    def test_each_required_core_pass_must_be_present(self):
        for line in CORE.splitlines(keepends=True):
            with self.subTest(missing=line):
                self.assert_gate(False, CLEAN.replace(line, ""))

    def test_core_warning_cannot_replace_core_pass(self):
        self.assert_gate(False, CLEAN.replace("✓ PASS: #header", "⚠ WARN: #header"))

    def test_similarly_named_assertion_cannot_replace_core_pass(self):
        self.assert_gate(False, CLEAN.replace("#content exists", "#content-extra exists"))

    def test_incomplete_run_with_core_passes_blocks(self):
        self.assert_gate(False, CORE)

    def test_missing_dependency_blocks(self):
        self.assert_gate(False, CLEAN, dependency=False)

    def test_missing_runner_blocks(self):
        self.assert_gate(False, CLEAN, runner=False)


if __name__ == "__main__":
    unittest.main()
