#!/usr/bin/env python3
"""Tests for the whole-tree scan's output modes in `scripts/lint-name-existence.py`.

What is checked, on the live tree of whichever checkout runs the test:

* `--json` on the whole-tree scan prints one JSON object on stdout, and that
  object equals the report the same run wrote to `--report PATH`.
* Its `stats.critical`, `len(fabricated_name)`, `len(fabricated_path)`,
  `stats.advisory`, `stats.planned`, `len(allowlisted)` and
  `stats.referents_checked` equal the numbers on the `--summary` line of a
  second run over the same tree.
* The exit status is the one the text and `--summary` modes return: 1 only
  with `--strict` and at least one critical finding, otherwise 0.
* Both runs point `--report` into a temporary directory, and the tracked
  `.name-existence-report.json` keeps its sha256, inode, size and mtime (or
  stays absent, if this checkout has none). The inode and mtime catch an
  atomic rewrite whose bytes happen to equal the old ones.
* A `--report` in a directory that does not exist, one that names an existing
  directory, and an empty `--report` are each refused with argparse's exit 2
  before the scan, and leave nothing behind. "Before the scan" is read from
  `--verbose`: the scan's first step, building the token index, prints an
  `indexed N tokens from M implementation files` line to stderr, and a refused
  run must not print it. Until session 1062 the directory and the empty string
  were refused only after a full scan, by an IsADirectoryError traceback with
  exit 1.
* A `--report` that is a symlink to a directory is still accepted with exit 0,
  as before: the atomic rename replaces the link with the report. This case
  runs a copy of the script in a temporary root with nothing to scan, so it
  costs no whole-tree scan.

What is not checked: the findings themselves (the lint's `--self-test` owns
that), and the default no-`--report` run, which would rewrite the tracked file
this test exists to protect. The counts depend on the checkout (a worktree
without `.lake/packages` cannot resolve Mathlib names), so the test compares
the two runs with each other, never with a fixed number.

`NAME_EXISTENCE_LINT_SCRIPT` overrides the script under test. The lint takes
its repository root from its own location, and the tracked report checked here
is the one beside that root. This is how the mutation controls in
`META/claude-name-existence-json-scan-mode-2026-11-19/mutation-control.py`
point the test at a mutant.
"""

from __future__ import annotations

import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import unittest

REPO_ROOT = Path(__file__).resolve().parents[1]
SCRIPT = Path(
    os.environ.get("NAME_EXISTENCE_LINT_SCRIPT")
    or REPO_ROOT / "scripts" / "lint-name-existence.py"
)
# Same rule the lint uses for its ROOT: abspath of its own file, symlinks kept.
LINT_ROOT = Path(os.path.dirname(os.path.dirname(os.path.abspath(SCRIPT))))
TRACKED_REPORT = LINT_ROOT / ".name-existence-report.json"
SCAN_TIMEOUT_S = 900

SUMMARY_RE = re.compile(
    r"^name-existence: (?P<critical>\d+) critical "
    r"\((?P<name>\d+) name, (?P<path>\d+) path\), "
    r"(?P<advisory>\d+) advisory, (?P<planned>\d+) planned, "
    r"(?P<allowlisted>\d+) allowlisted "
    r"\((?P<referents>\d+) referents checked\)$"
)


# The line build_token_set prints under --verbose as the scan's first step.
INDEXED_RE = re.compile(r"^\s*indexed \d+ tokens from \d+ implementation files$", re.M)


def run_lint(*args: str, timeout: int = SCAN_TIMEOUT_S, cwd=None,
             script: Path = SCRIPT) -> subprocess.CompletedProcess:
    return subprocess.run(
        [sys.executable, str(script), *args],
        capture_output=True,
        text=True,
        timeout=timeout,
        check=False,
        cwd=cwd,
    )


def fingerprint(path: Path):
    """sha256 plus the inode/size/mtime that an atomic replace would change."""
    if not path.exists():
        return None
    st = path.stat()
    return {
        "sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
        "inode": st.st_ino,
        "size": st.st_size,
        "mtime_ns": st.st_mtime_ns,
    }


def counts_from_json(payload: dict) -> dict:
    st = payload["stats"]
    return {
        "critical": st["critical"],
        "name": len(payload["fabricated_name"]),
        "path": len(payload["fabricated_path"]),
        "advisory": st["advisory"],
        "planned": st.get("planned", 0),
        "allowlisted": len(payload["allowlisted"]),
        "referents": st["referents_checked"],
    }


def counts_from_summary(stdout: str) -> dict:
    lines = [ln for ln in stdout.splitlines() if ln.strip()]
    if len(lines) != 1:
        raise AssertionError(f"--summary printed {len(lines)} lines, expected 1: {stdout!r}")
    m = SUMMARY_RE.match(lines[0])
    if not m:
        raise AssertionError(f"--summary line has an unexpected shape: {lines[0]!r}")
    return {k: int(v) for k, v in m.groupdict().items()}


class NameExistenceScanJsonTests(unittest.TestCase):
    """Two whole-tree scans, shared by every test: `--json --strict` and `--summary`."""

    @classmethod
    def setUpClass(cls) -> None:
        cls._tmp = tempfile.TemporaryDirectory(prefix="physproof-lne-scan-json-")
        tmp = Path(cls._tmp.name)
        cls.json_report = tmp / "json-run-report.json"
        cls.summary_report = tmp / "summary-run-report.json"
        cls.tracked_before = fingerprint(TRACKED_REPORT)
        cls.json_run = run_lint("--json", "--strict", "--report", str(cls.json_report))
        cls.summary_run = run_lint("--summary", "--report", str(cls.summary_report))
        cls.tracked_after = fingerprint(TRACKED_REPORT)

    @classmethod
    def tearDownClass(cls) -> None:
        cls._tmp.cleanup()

    def _json_payload(self) -> dict:
        try:
            return json.loads(self.json_run.stdout)
        except json.JSONDecodeError as exc:
            self.fail(
                f"--json stdout is not JSON ({exc}); it begins "
                f"{self.json_run.stdout[:120]!r}; stderr tail "
                f"{self.json_run.stderr[-400:]!r}"
            )

    def test_json_stdout_is_the_report_object(self) -> None:
        payload = self._json_payload()
        for key in ("stats", "fabricated_name", "fabricated_path", "moved_path",
                    "planned", "advisory_surface", "allowlisted"):
            self.assertIn(key, payload)
        self.assertTrue(self.json_report.is_file(), "--report PATH was not written")
        on_disk = json.loads(self.json_report.read_text(encoding="utf-8"))
        self.assertEqual(payload, on_disk)

    def test_json_counts_equal_the_summary_line(self) -> None:
        payload = self._json_payload()
        self.assertEqual(self.summary_run.returncode, 0, self.summary_run.stderr[-400:])
        self.assertEqual(counts_from_json(payload), counts_from_summary(self.summary_run.stdout))

    def test_summary_line_matches_its_own_report(self) -> None:
        # Same-run check, independent of the --json path: the summary run's
        # --report file and its summary line describe one scan.
        self.assertTrue(self.summary_report.is_file(), "--report PATH was not written")
        on_disk = json.loads(self.summary_report.read_text(encoding="utf-8"))
        self.assertEqual(counts_from_json(on_disk), counts_from_summary(self.summary_run.stdout))
        self.assertEqual(on_disk["stats"]["critical"],
                         len(on_disk["fabricated_name"]) + len(on_disk["fabricated_path"]))

    def test_exit_status_is_unchanged_by_the_output_mode(self) -> None:
        payload = self._json_payload()
        expected = 1 if payload["stats"]["critical"] else 0
        self.assertEqual(self.json_run.returncode, expected,
                         f"--json --strict with {payload['stats']['critical']} critical")
        self.assertEqual(self.summary_run.returncode, 0, "--summary without --strict")

    def test_report_flag_leaves_the_tracked_report_untouched(self) -> None:
        before, after = self.tracked_before, self.tracked_after
        if before is None or after is None:
            changed = [] if before == after else ["existence"]
        else:
            changed = [k for k in before if before[k] != after[k]]
        self.assertEqual(changed, [],
                         f"{TRACKED_REPORT} changed ({', '.join(changed)}) during "
                         f"runs that passed --report")

    def assert_refused_before_the_scan(self, res: subprocess.CompletedProcess, why: str) -> None:
        detail = f"exit {res.returncode}; stderr tail {res.stderr[-400:]!r}"
        self.assertEqual(res.returncode, 2, detail)
        self.assertIn(f"--report: {why}", res.stderr, detail)
        self.assertIsNone(INDEXED_RE.search(res.stderr),
                          f"the scan started before --report was refused: {detail}")
        self.assertNotIn("Traceback", res.stderr, detail)
        self.assertEqual(res.stdout, "", "the scan ran although --report was unusable")

    def test_missing_report_directory_is_refused_before_the_scan(self) -> None:
        with tempfile.TemporaryDirectory(prefix="physproof-lne-noreport-") as td:
            missing = Path(td) / "absent-dir" / "report.json"
            before = fingerprint(TRACKED_REPORT)
            res = run_lint("--summary", "--verbose", "--report", str(missing), timeout=120)
            self.assert_refused_before_the_scan(res, "directory does not exist")
            self.assertFalse(missing.exists())
            self.assertEqual(before, fingerprint(TRACKED_REPORT))

    def test_existing_directory_report_is_refused_before_the_scan(self) -> None:
        with tempfile.TemporaryDirectory(prefix="physproof-lne-dirreport-") as td:
            target = Path(td) / "a-directory"
            target.mkdir()
            before = fingerprint(TRACKED_REPORT)
            res = run_lint("--summary", "--verbose", "--report", str(target), cwd=td)
            self.assert_refused_before_the_scan(res, "names a directory")
            self.assertTrue(target.is_dir() and not target.is_symlink())
            self.assertEqual(sorted(p.name for p in Path(td).iterdir()), ["a-directory"])
            self.assertEqual(list(target.iterdir()), [])
            self.assertEqual(before, fingerprint(TRACKED_REPORT))

    def test_empty_report_is_refused_before_the_scan(self) -> None:
        # An empty path resolves to the working directory, and the atomic
        # write's temp file goes to that directory's parent. Run from a
        # throwaway directory so a regression litters only the test's own
        # temporary tree.
        with tempfile.TemporaryDirectory(prefix="physproof-lne-emptyreport-") as td:
            work = Path(td) / "cwd"
            work.mkdir()
            before = fingerprint(TRACKED_REPORT)
            res = run_lint("--summary", "--verbose", "--report", "", cwd=work)
            self.assert_refused_before_the_scan(res, "the path is empty")
            self.assertEqual(sorted(p.name for p in Path(td).iterdir()), ["cwd"])
            self.assertEqual(list(work.iterdir()), [])
            self.assertEqual(before, fingerprint(TRACKED_REPORT))

    def test_symlink_to_a_directory_is_still_accepted(self) -> None:
        # The refusal is scoped to the inputs that used to fail after the
        # scan. A symlink to a directory never failed: os.replace swaps the
        # link itself for the report. A copy of the script in a root with no
        # surfaces to scan keeps this case to well under a second of scanning.
        with tempfile.TemporaryDirectory(prefix="physproof-lne-linkreport-") as td:
            mirror = Path(td) / "root" / "scripts"
            mirror.mkdir(parents=True)
            for name in (SCRIPT.name, "_atomic_json.py"):
                shutil.copy2(SCRIPT.parent / name, mirror / name)
            target = Path(td) / "a-directory"
            target.mkdir()
            link = Path(td) / "link-to-directory"
            link.symlink_to(target, target_is_directory=True)
            res = run_lint("--summary", "--report", str(link), cwd=td, timeout=120,
                           script=mirror / SCRIPT.name)
            self.assertEqual(res.returncode, 0, res.stderr[-400:])
            counts_from_summary(res.stdout)
            self.assertTrue(link.is_file() and not link.is_symlink(),
                            "the report did not replace the link")
            self.assertIn("stats", json.loads(link.read_text(encoding="utf-8")))
            self.assertEqual(list(target.iterdir()), [])


if __name__ == "__main__":
    unittest.main()
