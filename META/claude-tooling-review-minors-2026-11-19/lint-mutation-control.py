#!/usr/bin/env python3
"""Mutation controls for the --report refusal tests in tests/test-name-existence-scan-json.py.

Each mutant is a copy of scripts/lint-name-existence.py placed in a mirror
root, the same construction as
META/claude-name-existence-json-scan-mode-2026-11-19/mutation-control.py: the
mirror's top-level entries are symlinks to the repository's, except `scripts/`
(a real directory of per-file symlinks, with the mutant as the one regular
file) and `.name-existence-report.json` (a regular-file copy). The lint takes
its ROOT from its own location, so the test, pointed at the mutant through
NAME_EXISTENCE_LINT_SCRIPT, scans the same surfaces as the real script.

  M0  the working-tree script, unmutated: every test must pass.
  M1  the script at the base revision (the pre-fix refusal, which checked only
      that the parent directory exists): the directory and empty-string tests
      must fail on the exit code, 1 (a traceback after the scan) for 2.
  M2  the two new refusals moved to just after the scan: exit 2 and the same
      messages, but the `indexed N tokens` line is printed first, so the same
      two tests must fail on "the scan started before --report was refused".
      This shows the --verbose reading of "before the scan" is load-bearing.
  M3  the directory check without its symlink exception: only the symlink
      test must fail, on its exit code (2 for 0).

A mutant counts as caught only when exactly its expected tests fail and the
assertion output carries the reason in EXPECT_TEXT, so a mutant that dies of
a crash or a syntax error is reported as unexpected. Every edit is an exact
string replacement that must match once.

Usage (from the repository root):
    python3 META/claude-tooling-review-minors-2026-11-19/lint-mutation-control.py \
        --work-dir .scratch-work/lne-mutants --base 2bba46ffd
Exit 0 when every mutant behaves as expected.
"""

from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

REPO = Path(__file__).resolve().parents[2]
LINT = REPO / "scripts" / "lint-name-existence.py"
TEST = REPO / "tests" / "test-name-existence-scan-json.py"

EMPTY_CHECK = (
    '    if args.report == "":\n'
    '        ap.error("--report: the path is empty")\n'
)
DIR_CHECK = (
    '    if os.path.isdir(report_path) and not os.path.islink(report_path):\n'
    '        ap.error(f"--report: names a directory, not a file: {report_path}")\n'
)
AFTER_SCAN = '    st = res["stats"]\n'

REFUSAL_TESTS = {"test_existing_directory_report_is_refused_before_the_scan",
                 "test_empty_report_is_refused_before_the_scan"}

# name -> (description, source ("work" or "base"), [(old, new)], tests that must fail)
MUTANTS = {
    "M0-identity": ("working-tree script, unmutated", "work", [], set()),
    "M1-base-script": ("script at the base revision (pre-fix refusal)", "base", [], REFUSAL_TESTS),
    "M2-refusal-after-scan": (
        "empty and directory refusals moved after the scan (same exit 2, same messages)",
        "work",
        [(EMPTY_CHECK, ""),
         (DIR_CHECK, ""),
         (AFTER_SCAN, AFTER_SCAN + EMPTY_CHECK + DIR_CHECK)],
        REFUSAL_TESTS,
    ),
    "M3-symlink-refused": (
        "directory check without the symlink exception",
        "work",
        [("    if os.path.isdir(report_path) and not os.path.islink(report_path):\n",
          "    if os.path.isdir(report_path):\n")],
        {"test_symlink_to_a_directory_is_still_accepted"},
    ),
}

EXPECT_TEXT = {
    "M1-base-script": "1 != 2",
    "M2-refusal-after-scan": "the scan started before --report was refused",
    "M3-symlink-refused": "2 != 0",
}


def build_mirror(root: Path, lint_text: str) -> Path:
    if root.exists():
        shutil.rmtree(root)
    root.mkdir(parents=True)
    skip = {".git", "scripts", ".name-existence-report.json"}
    work_top = None
    try:
        work_top = root.resolve().relative_to(REPO.resolve()).parts[0]
    except ValueError:
        pass
    for name in os.listdir(REPO):
        if name in skip or name == work_top:
            continue
        os.symlink(REPO / name, root / name)
    (root / "scripts").mkdir()
    for name in os.listdir(REPO / "scripts"):
        if name == "lint-name-existence.py":
            continue
        os.symlink(REPO / "scripts" / name, root / "scripts" / name)
    (root / "scripts" / "lint-name-existence.py").write_text(lint_text, encoding="utf-8")
    tracked = REPO / ".name-existence-report.json"
    if tracked.exists():
        shutil.copy2(tracked, root / ".name-existence-report.json")
    return root / "scripts" / "lint-name-existence.py"


def failed_tests(output: str) -> set[str]:
    return set(re.findall(r"^(?:FAIL|ERROR): (test_\w+)", output, re.M))


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--work-dir", required=True, help="scratch directory for the mirror roots")
    ap.add_argument("--base", required=True, help="git revision of the pre-fix script (M1)")
    ap.add_argument("--only", nargs="*", default=None, help="mutant names to run")
    args = ap.parse_args()

    work = Path(args.work_dir).absolute()
    sources = {
        "work": LINT.read_text(encoding="utf-8"),
        "base": subprocess.run(["git", "show", f"{args.base}:scripts/lint-name-existence.py"],
                               cwd=REPO, capture_output=True, text=True, check=True).stdout,
    }
    results, all_ok = [], True
    for name, (desc, src, edits, expect_fail) in MUTANTS.items():
        if args.only and name not in args.only:
            continue
        text = sources[src]
        for old, new in edits:
            n = text.count(old)
            if n != 1:
                print(f"{name}: edit anchor matched {n} times, expected 1", file=sys.stderr)
                return 2
            text = text.replace(old, new)
        if edits and text == sources[src]:
            print(f"{name}: mutant equals its source", file=sys.stderr)
            return 2
        compiled = subprocess.run([sys.executable, "-c", "import sys; compile(sys.stdin.read(), 'm', 'exec')"],
                                  input=text, capture_output=True, text=True)
        if compiled.returncode != 0:
            print(f"{name}: mutant does not compile: {compiled.stderr[-300:]}", file=sys.stderr)
            return 2
        script = build_mirror(work / name, text)
        env = dict(os.environ, NAME_EXISTENCE_LINT_SCRIPT=str(script))
        proc = subprocess.run([sys.executable, str(TEST), "-v"], capture_output=True,
                              text=True, env=env, cwd=REPO, timeout=3600)
        out = proc.stdout + proc.stderr
        got = failed_tests(out)
        reasons = sorted(set(re.findall(r"^(AssertionError: .{0,160})", out, re.M)))
        want = EXPECT_TEXT.get(name)
        reason_ok = want is None or (bool(reasons) and all(want in r for r in reasons))
        ok = (got == expect_fail) and ((proc.returncode == 0) == (not expect_fail)) and reason_ok
        all_ok &= ok
        results.append({
            "mutant": name,
            "edit": desc,
            "expected_failing_tests": sorted(expect_fail),
            "observed_failing_tests": sorted(got),
            "test_exit_code": proc.returncode,
            "required_reason": want,
            "assertion_lines": reasons[:6],
            "as_expected": ok,
        })
        print(f"{name}: {'as expected' if ok else 'UNEXPECTED'}; failing={sorted(got)}", flush=True)
    print(json.dumps(results, indent=2))
    return 0 if all_ok else 1


if __name__ == "__main__":
    sys.exit(main())
