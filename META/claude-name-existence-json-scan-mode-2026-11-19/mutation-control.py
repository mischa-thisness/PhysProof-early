#!/usr/bin/env python3
"""Mutation controls for tests/test-name-existence-scan-json.py.

Each mutant is a copy of scripts/lint-name-existence.py with one edit, placed
in a mirror root: a directory whose top-level entries are symlinks to the
repository's, except `scripts/` (a real directory of per-file symlinks, with
the mutant as the one regular file) and `.name-existence-report.json` (a
regular-file copy, so a mutant that ignores --report rewrites the mirror's copy
and never the tracked one). The lint takes its ROOT from its own location, so
a mutant in the mirror scans the same Papers/, docs/ and implementation trees
as the real script. The token universe is not identical (os.walk does not
descend into the symlinked subdirectories of the mirror's scripts/), which
moves counts but not the JSON-versus-summary agreement the test checks.

M0 is the unmutated script in the same mirror, a control on the mirror
itself: it must pass. Every edit is an exact string replacement that must
match once, so no mutant is a silent copy of the original. A mutant counts as
killed only when exactly its expected tests fail AND the assertion output
carries the reason in EXPECT_TEXT, so a mutant that dies of a crash or an
argument error is reported as unexpected. M2b seeds the mirror's report with
one run of the mutant first, so its rewrite during the test leaves sha256 and
size equal and only the inode/mtime part of the fingerprint can see it.

`--default-equivalence REV` is a second control, on the claim that a run
without --json or --report behaves as before: it builds one mirror with the
script at git revision REV and one with the working-tree script, runs each in
`--summary`, text and `--summary --strict` modes with no new flag, and requires
equal exit codes, byte-equal stdout and byte-equal report files.

Usage (from the repository root):
    python3 META/claude-name-existence-json-scan-mode-2026-11-19/mutation-control.py \
        --work-dir .scratch-work/lne-mutants
    python3 META/claude-name-existence-json-scan-mode-2026-11-19/mutation-control.py \
        --work-dir .scratch-work/lne-equiv --default-equivalence 1b787c6a0
Exit 0 when every mutant (or every mode) behaves as expected.
"""

from __future__ import annotations

import argparse
import hashlib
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

JSON_BRANCH = (
    "    if args.json:\n"
    "        # The same object the report file holds; the exit status is the one\n"
    "        # the text and --summary modes return.\n"
    "        print(json.dumps(res, indent=2))\n"
    "        return 1 if (args.strict and st[\"critical\"]) else 0\n"
)

# name -> (description, [(old, new)], tests expected to fail; empty = must pass)
MUTANTS = {
    "M0-identity": ("unmutated script in the mirror root", [], set()),
    "M1-no-json-branch": (
        "the scan-path `if args.json:` branch deleted (the pre-fix behaviour on stdout)",
        [(JSON_BRANCH, "")],
        {"test_json_stdout_is_the_report_object",
         "test_json_counts_equal_the_summary_line",
         "test_exit_status_is_unchanged_by_the_output_mode"},
    ),
    "M2-report-flag-ignored": (
        "--report parsed but the write goes to the tracked REPORT (the pre-fix write)",
        [("    write_json(report_path, res, indent=2)\n",
          "    write_json(REPORT, res, indent=2)\n")],
        {"test_json_stdout_is_the_report_object",
         "test_summary_line_matches_its_own_report",
         "test_report_flag_leaves_the_tracked_report_untouched"},
    ),
    # Same edit as M2, but the mirror's report is first seeded by one run of
    # the mutant itself, so the rewrite during the test writes the same bytes:
    # sha256 and size stay equal, and only the inode/mtime part can see it.
    "M2b-report-flag-ignored-same-bytes": (
        "as M2, with the mirror's report pre-seeded with the mutant's own output",
        [("    write_json(report_path, res, indent=2)\n",
          "    write_json(REPORT, res, indent=2)\n")],
        {"test_json_stdout_is_the_report_object",
         "test_summary_line_matches_its_own_report",
         "test_report_flag_leaves_the_tracked_report_untouched"},
    ),
    "M3-json-exit-forced-zero": (
        "--json returns 0 even under --strict with critical findings",
        [("        print(json.dumps(res, indent=2))\n"
          "        return 1 if (args.strict and st[\"critical\"]) else 0\n",
          "        print(json.dumps(res, indent=2))\n"
          "        return 0\n")],
        {"test_exit_status_is_unchanged_by_the_output_mode"},
    ),
}


# The reason each mutant must fail for: a substring of its assertion output.
EXPECT_TEXT = {
    "M1-no-json-branch": "--json stdout is not JSON",
    "M2-report-flag-ignored": "Lists differ: ['",  # which fields depends on how stale the tracked report is
    "M2b-report-flag-ignored-same-bytes": "Lists differ: ['inode', 'mtime_ns'] != []",
    "M3-json-exit-forced-zero": "--json --strict with",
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


def default_equivalence(work: Path, rev: str) -> int:
    old = subprocess.run(["git", "show", f"{rev}:scripts/lint-name-existence.py"],
                         cwd=REPO, capture_output=True, text=True, check=True).stdout
    new = LINT.read_text(encoding="utf-8")
    seen = {}
    for tag, text in (("old", old), ("new", new)):
        script = build_mirror(work / tag, text)
        for mode in (["--summary"], [], ["--summary", "--strict"]):
            p = subprocess.run([sys.executable, str(script), *mode], capture_output=True,
                               text=True, timeout=3600)
            rep = (work / tag / ".name-existence-report.json").read_bytes()
            seen[(tag, " ".join(mode) or "<text>")] = (
                p.returncode, hashlib.sha256(p.stdout.encode()).hexdigest(),
                hashlib.sha256(rep).hexdigest())
    rows, ok = [], True
    for mode in ("--summary", "<text>", "--summary --strict"):
        a, b = seen[("old", mode)], seen[("new", mode)]
        ok &= a == b
        rows.append({"mode": mode, "exit_old": a[0], "exit_new": b[0],
                     "stdout_sha256_equal": a[1] == b[1], "report_sha256_equal": a[2] == b[2],
                     "report_sha256": b[2]})
    print(json.dumps({"rev": rev, "all_equal": ok, "modes": rows}, indent=2))
    return 0 if ok else 1


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--work-dir", required=True, help="scratch directory for the mirror roots")
    ap.add_argument("--only", nargs="*", default=None, help="mutant names to run")
    ap.add_argument("--default-equivalence", metavar="REV", default=None,
                    help="compare no-new-flag runs of the script at REV and the working tree")
    args = ap.parse_args()

    work = Path(args.work_dir).absolute()
    if args.default_equivalence:
        return default_equivalence(work, args.default_equivalence)
    source = LINT.read_text(encoding="utf-8")
    results = []
    all_ok = True
    for name, (desc, edits, expect_fail) in MUTANTS.items():
        if args.only and name not in args.only:
            continue
        text = source
        for old, new in edits:
            n = text.count(old)
            if n != 1:
                print(f"{name}: edit anchor matched {n} times, expected 1", file=sys.stderr)
                return 2
            text = text.replace(old, new)
        if edits and text == source:
            print(f"{name}: mutant equals the original", file=sys.stderr)
            return 2
        script = build_mirror(work / name, text)
        if name.startswith("M2b"):
            seed = subprocess.run([sys.executable, str(script), "--summary"],
                                  capture_output=True, text=True, timeout=3600)
            if seed.returncode != 0:
                print(f"{name}: seeding run failed: {seed.stderr[-300:]}", file=sys.stderr)
                return 2
        env = dict(os.environ, NAME_EXISTENCE_LINT_SCRIPT=str(script))
        proc = subprocess.run([sys.executable, str(TEST), "-v"], capture_output=True,
                              text=True, env=env, cwd=REPO, timeout=3600)
        out = proc.stdout + proc.stderr
        got = failed_tests(out)
        reasons = sorted(set(re.findall(r"^(AssertionError: .{0,200})", out, re.M)))
        want = EXPECT_TEXT.get(name)
        reason_ok = want is None or any(want in r for r in reasons)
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
        print(f"{name}: {'as expected' if ok else 'UNEXPECTED'}; failing={sorted(got)}",
              flush=True)
    print(json.dumps(results, indent=2))
    return 0 if all_ok else 1


if __name__ == "__main__":
    sys.exit(main())
