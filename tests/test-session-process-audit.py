#!/usr/bin/env python3
"""Negative controls for the read-only session script audit."""
import importlib.util
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("audit_session", ROOT / "scripts/audit-session-process.py")
audit = importlib.util.module_from_spec(spec)
spec.loader.exec_module(audit)


class AuditTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        (self.root / "scripts").mkdir()
        for entry in audit.ENTRYPOINTS:
            (self.root / entry).write_text("pass\n" if entry.endswith(".py") else "true\n")

    def test_valid_sources_are_checked_without_execution_or_bytecode(self):
        (self.root / "scripts/never.py").write_text("raise RuntimeError('must not run')\n")
        (self.root / "scripts/never.sh").write_text("touch MUST_NOT_EXIST\nexit 97\n")
        (self.root / "scripts/never.js").write_text("throw new Error('must not run');\n")
        self.assertEqual(audit.audit(self.root)["status"], "pass")
        self.assertFalse((self.root / "MUST_NOT_EXIST").exists())
        self.assertFalse(list(self.root.rglob("*.pyc")))

    def test_invalid_python_and_shell_fail_the_gate(self):
        (self.root / "scripts/broken.py").write_text("def broken(:\n")
        (self.root / "scripts/broken.sh").write_text("if true; then\n")
        result = audit.audit(self.root)
        self.assertEqual(result["status"], "fail")
        self.assertEqual({x["path"] for x in result["findings"]},
                         {"scripts/broken.py", "scripts/broken.sh"})

    def test_empty_or_incomplete_tree_is_unverified(self):
        (self.root / audit.ENTRYPOINTS[0]).unlink()
        self.assertEqual(audit.audit(self.root)["status"], "fail")

    def test_missing_checker_is_not_a_pass(self):
        with patch.object(audit.shutil, "which", return_value=None):
            result = audit.audit(self.root)
        self.assertEqual(result["status"], "fail")
        self.assertTrue(any("unavailable" in f["detail"] for f in result["findings"]))

    def test_static_reference_map_follows_helpers_and_cycles(self):
        (self.root / "scripts/start-session.sh").write_text("python3 scripts/helper.py\n")
        (self.root / "scripts/helper.py").write_text("import _shared\n")
        (self.root / "scripts/_shared.py").write_text("# helper.py\n")
        result = audit.audit(self.root)
        self.assertIn("scripts/_shared.py", result["lifecycle_references"])
        self.assertIn("scripts/helper.py", result["lifecycle_references"])

    def test_environment_preloads_do_not_execute(self):
        hook = self.root / "hook.sh"
        hook.write_text("touch PRELOAD_RAN\n")
        with patch.dict(os.environ, {"BASH_ENV": str(hook), "NODE_OPTIONS": "--invalid-preload"}):
            self.assertEqual(audit.audit(self.root)["status"], "pass")
        self.assertFalse((self.root / "PRELOAD_RAN").exists())

    def test_cli_failure_propagates(self):
        (self.root / "scripts/broken.py").write_text("def (\n")
        result = subprocess.run([sys.executable, str(ROOT / "scripts/audit-session-process.py"),
                                 "--root", str(self.root)], capture_output=True, text=True)
        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL", result.stdout)


if __name__ == "__main__":
    unittest.main()
