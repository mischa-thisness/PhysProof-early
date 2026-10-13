#!/usr/bin/env python3
"""Run the real governance Make recipes with observable local stand-ins."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


class GovernanceMakeTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        shutil.copyfile(ROOT / "Makefile", self.root / "Makefile")
        (self.root / "scripts").mkdir()
        (self.root / "bin").mkdir()
        (self.root / "scripts/temporal-check.sh").write_text("sleep 0.1\ntouch temporal.done\n")
        runner = self.root / "bin/python3"
        runner.write_text('''#!/bin/bash
name=${1##*/}
echo "$name" >> calls
if [ "${FAIL_SCRIPT:-}" = "$name" ]; then echo "injected failure: $name" >&2; exit 37; fi
case "$name" in
  directive-audit.py) sleep 0.1; touch directives.done ;;
  meta-review.py)
    test -f directives.done || { echo "stale directives" >&2; exit 38; }
    sleep 0.1; touch review.done
    echo "meta-review not due: fixture" ;;
  governance-state.py)
    test -f temporal.done && test -f review.done || { echo "stale governance inputs" >&2; exit 39; }
    touch state.done ;;
esac
''')
        runner.chmod(0o755)
        self.env = {**os.environ, "PATH": str(self.root / "bin") + os.pathsep + os.environ["PATH"]}
        self.env.pop("MAKEFLAGS", None)
        self.env.pop("MFLAGS", None)

    def run_make(self, fail=None, target="governance-full"):
        env = dict(self.env)
        if fail:
            env["FAIL_SCRIPT"] = fail
        return subprocess.run(["make", "--no-print-directory", "-j8", target],
                              cwd=self.root, env=env, capture_output=True, text=True, timeout=20)

    def test_parallel_aggregator_waits_for_producers(self):
        result = self.run_make()
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertTrue((self.root / "state.done").exists())
        self.assertEqual((self.root / "calls").read_text().count("directive-audit.py"), 1)

    def test_governance_crash_fails_aggregator(self):
        result = self.run_make("governance-state.py")
        self.assertNotEqual(result.returncode, 0)
        self.assertNotIn("Governance layer complete", result.stdout)

    def test_meta_review_crash_blocks_snapshot(self):
        result = self.run_make("meta-review.py")
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse((self.root / "state.done").exists())

    def test_directive_crash_blocks_review_and_snapshot(self):
        result = self.run_make("directive-audit.py")
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse((self.root / "review.done").exists())
        self.assertFalse((self.root / "state.done").exists())

    def test_not_due_review_is_success_without_output(self):
        result = self.run_make(target="meta-review-silent")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertNotIn("meta-review not due:", result.stdout)


if __name__ == "__main__":
    unittest.main()
