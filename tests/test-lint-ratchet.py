#!/usr/bin/env python3
"""scripts/lint-ratchet.py fails only when a change adds findings to a file it
touches, counted per rule code against the base revision.

Offline. Runs in a throwaway git repository with stub linters: the stub ruff
reports one F999 per line containing BAD, the stub shellcheck one SC9999 per
such line, so the test needs neither tool installed.
"""
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "scripts" / "lint-ratchet.py"

STUB_RUFF = r'''
import json, sys
args = sys.argv[1:]
files = [a for a in args[1:] if not a.startswith("-") and not a.endswith("pyproject.toml")]
if "--show-files" in args:
    for f in files:
        if "excluded/" not in f.replace("\\", "/"):
            print(f)
    sys.exit(0)
out = []
for f in files:
    for line in open(f, encoding="utf-8"):
        if "BAD" in line:
            out.append({"code": "F999", "filename": f})
print(json.dumps(out))
'''

STUB_SHELLCHECK = r'''
import json, sys
f = sys.argv[-1]
n = sum("BAD" in line for line in open(f, encoding="utf-8"))
print(json.dumps({"comments": [{"code": 9999}] * n}))
sys.exit(1 if n else 0)
'''


def py_cmd(path: Path) -> str:
    return f'"{Path(sys.executable).as_posix()}" "{path.as_posix()}"'


class Ratchet(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.repo = Path(self.tmp.name) / "repo"
        (self.repo / "scripts").mkdir(parents=True)
        shutil.copy(SCRIPT, self.repo / "scripts" / "lint-ratchet.py")
        (self.repo / "pyproject.toml").write_text("[tool.ruff]\n")
        stubs = Path(self.tmp.name) / "stubs"
        stubs.mkdir()
        (stubs / "ruff.py").write_text(STUB_RUFF)
        (stubs / "shellcheck.py").write_text(STUB_SHELLCHECK)
        self.env = dict(os.environ, RUFF=py_cmd(stubs / "ruff.py"),
                        SHELLCHECK=py_cmd(stubs / "shellcheck.py"))
        self.git("init", "-q")
        self.write("a.py", "ok\nBAD old\n")
        self.write("run.sh", "#!/bin/bash\nBAD old\n")
        self.write("hook", "#!/usr/bin/env bash\necho ok\n")
        self.write("excluded/x.py", "ok\n")
        self.write("notes.md", "BAD\n")
        self.commit()

    def tearDown(self):
        self.tmp.cleanup()

    def git(self, *args):
        subprocess.run(["git", *args], cwd=self.repo, check=True, capture_output=True)

    def write(self, rel, text):
        p = self.repo / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(text, newline="\n")

    def commit(self):
        self.git("add", "-A")
        self.git("-c", "user.name=t", "-c", "user.email=t@example.invalid", "commit", "-q", "-m", "c")

    def run_ratchet(self, *args):
        return subprocess.run([sys.executable, "scripts/lint-ratchet.py", *args], cwd=self.repo,
                              env=self.env, capture_output=True, text=True)

    def test_unchanged_findings_pass(self):
        self.write("a.py", "ok\nBAD old\nmore ok\n")
        self.write("run.sh", "#!/bin/bash\nBAD old\necho fine\n")
        self.commit()
        r = self.run_ratchet("--range", "HEAD~1..HEAD")
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)

    def test_new_python_finding_fails(self):
        self.write("a.py", "ok\nBAD old\nBAD new\n")
        self.commit()
        r = self.run_ratchet("--range", "HEAD~1..HEAD")
        self.assertEqual(r.returncode, 1, r.stdout + r.stderr)
        self.assertIn("a.py: F999 1 -> 2", r.stdout)

    def test_new_file_and_extensionless_hook_counted(self):
        self.write("new.py", "BAD\n")
        self.write("hook", "#!/usr/bin/env bash\nBAD\n")
        self.commit()
        r = self.run_ratchet("--range", "HEAD~1..HEAD")
        self.assertEqual(r.returncode, 1, r.stdout + r.stderr)
        self.assertIn("new.py: F999 0 -> 1", r.stdout)
        self.assertIn("hook: SC9999 0 -> 1", r.stdout)

    def test_fixing_findings_passes(self):
        self.write("a.py", "ok\n")
        self.write("run.sh", "#!/bin/bash\n")
        self.commit()
        self.assertEqual(self.run_ratchet("--range", "HEAD~1..HEAD").returncode, 0)

    def test_rename_compares_against_old_path(self):
        self.git("mv", "a.py", "b.py")
        self.commit()
        r = self.run_ratchet("--range", "HEAD~1..HEAD")
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)

    def test_excluded_and_non_code_files_ignored(self):
        self.write("excluded/x.py", "BAD\n")
        self.write("notes.md", "BAD\nBAD\n")
        self.commit()
        self.assertEqual(self.run_ratchet("--range", "HEAD~1..HEAD").returncode, 0)

    def test_staged_mode(self):
        self.write("a.py", "BAD old\nBAD staged\n")
        self.git("add", "a.py")
        r = self.run_ratchet()
        self.assertEqual(r.returncode, 1, r.stdout + r.stderr)

    def test_missing_tool_is_an_error_unless_skipped(self):
        git_dir = os.path.dirname(shutil.which("git"))
        if shutil.which("ruff", path=git_dir):
            self.skipTest("ruff is installed next to git")
        env = {k: v for k, v in self.env.items() if k != "RUFF"}
        env["PATH"] = git_dir
        self.write("a.py", "BAD old\nBAD new\n")
        self.commit()
        args = [sys.executable, "scripts/lint-ratchet.py", "--range", "HEAD~1..HEAD"]
        r = subprocess.run(args, cwd=self.repo, env=env, capture_output=True, text=True)
        self.assertEqual(r.returncode, 2, r.stdout + r.stderr)
        r = subprocess.run(args + ["--skip-missing"], cwd=self.repo, env=env, capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)


if __name__ == "__main__":
    unittest.main()
