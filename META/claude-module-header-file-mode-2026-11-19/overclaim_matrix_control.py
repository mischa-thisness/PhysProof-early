#!/usr/bin/env python3
"""Receipt helper: negative control for CROSS_MATRIX in
tests/test-module-header-file-mode.py.

It plants the overclaim the review caught (that the "--file prints CONFORMING
for every file" mutant fails only its own check) into a copy of the test file,
by pinning that row's file-mode no-write column to "pass", and runs only
MutationControl.test_cross_matrix_is_as_pinned. The copy sits one directory
below the worktree, so the test still resolves the real scripts and fixtures.
Exit 0 means the control held: the pinned overclaim made the test FAIL with an
AssertionError on that row. Exit 1 means the control did not hold.
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

WT = Path(__file__).resolve().parents[2]
SRC = WT / "tests" / "test-module-header-file-mode.py"
TRUE_ROW = ('    "--file prints CONFORMING for every file":\n'
            '        ("property", "property", "pass", "pass", "pass"),')
OVERCLAIM = ('    "--file prints CONFORMING for every file":\n'
             '        ("property", "pass", "pass", "pass", "pass"),')

src = SRC.read_text(encoding="utf-8")
if src.count(TRUE_ROW) != 1:
    print("control anchor not found exactly once; the control cannot run")
    sys.exit(1)
d = Path(tempfile.mkdtemp(prefix=".overclaim-ctl-", dir=str(WT)))
try:
    copy = d / "test_copy.py"
    copy.write_text(src.replace(TRUE_ROW, OVERCLAIM), encoding="utf-8")
    p = subprocess.run([sys.executable, "-B", str(copy),
                        "MutationControl.test_cross_matrix_is_as_pinned"],
                       cwd=str(WT), capture_output=True, text=True, timeout=600)
    out = p.stdout + p.stderr
    tail = [l for l in out.splitlines()
            if l.startswith(("AssertionError", "Ran ", "FAILED", "OK"))]
    print("\n".join(tail))
    held = p.returncode != 0 and "AssertionError: Tuples differ" in out
    print("overclaim pinned -> test exit %d; control %s"
          % (p.returncode, "held" if held else "DID NOT HOLD"))
    sys.exit(0 if held else 1)
finally:
    shutil.rmtree(d, ignore_errors=True)
