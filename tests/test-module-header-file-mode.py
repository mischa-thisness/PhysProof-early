#!/usr/bin/env python3
"""check-module-header.py: `--file` mode, and partial scans that leave the
tracked whole-tree report alone (s1062).

What this file checks, each against temp fixture trees built from the
script's own on-disk fixtures (`tests/fixtures/module-header/`):

  file-mode classes      `--file` prints the same class the self-test's
                         FIXTURES table expects, for all 13 fixtures, and the
                         same class a `--dir ... --json` scan assigns; exit 0
  file-mode no write     `--file` leaves every byte under a temp repo root
                         unchanged, a seeded default report included
  partial --dir          a `--dir` that is not the population root leaves the
                         default report's sha256 unchanged and says so; with
                         an explicit `--json` it writes that path only, and
                         warns if that path is the default report
  population spellings   `--dir PhysProof`, `--dir PhysProof/` and the absolute
                         path all count as the population root and write the
                         default report exactly as the base script did
  full run vs base       the default run (no flags) writes a report that is
                         byte-identical to the base script's except the
                         `generated` timestamp, with identical stdout
  --dir/--json vs base   a fixture tree outside the repo, scanned with --dir
                         and --json, gives byte-identical JSON (except
                         `generated`) and identical stdout (except the report
                         path line) to the base script
  tracked report         on this checkout, a partial `--dir` run leaves
                         `.module-header-report.json`'s sha256 unchanged

and a mutation control: five planted mutants of the CURRENT script. Each must
fail its own check as a property failure, not a crash: a mutant that only
crashed would prove nothing about the property, so a crash on its own check
counts as a failed control. A mutant may also trip checks it does not target.
Those incidental trips are not hidden: the full mutant-by-check table is
pinned in CROSS_MATRIX and asserted by a second test. Three mutants fail only
their own check. Two also trip another one:
  - "--file prints CONFORMING for every file" also fails the file-mode
    no-write check as a property failure, because that check reads the
    printed classes too;
  - "the full run stops writing the default report" makes the partial --dir
    check return a crash, because that check's setup needs the full run's
    report.

The base script is read from git (`BASE_REV`, overridable with
PHYSPROOF_MODULE_HEADER_BASE). If that revision is unavailable the comparison
tests FAIL rather than skip.

Copies of the script run from temp repo roots with PYTHONPATH pointing at this
checkout's `scripts/`, so `lei_lib` and `exposition-channel` are the real ones
and only ROOT (hence REPORT and LEAN_DIR) moves into the temp root.
"""
import hashlib
import importlib.util
import os
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

WT = Path(__file__).resolve().parents[1]
SCRIPTS = WT / "scripts"
SCRIPT = SCRIPTS / "check-module-header.py"
FIX = WT / "tests" / "fixtures" / "module-header"
TRACKED_REPORT = WT / ".module-header-report.json"
REPORT_NAME = ".module-header-report.json"
BASE_REV = os.environ.get("PHYSPROOF_MODULE_HEADER_BASE",
                          "1b787c6a04d9279f7cc454d5af729be79507563d")
CLASSES = ("ABSENT", "PRESENT_LATE", "PRESENT_PARTIAL", "CONFORMING")
CLASS_LINE = re.compile(r"^  (\S.*): (%s)$" % "|".join(CLASSES))
GENERATED = re.compile(rb'"generated": "[^"]*"')

# The fixture tree every temp root carries: population root PhysProof/, a
# partial subdirectory PhysProof/Sub/ holding two of the five files.
TREE = {
    "PhysProof/A.lean": "conforming.lean",
    "PhysProof/Sub/B.lean": "partial.lean",
    "PhysProof/Sub/C.lean": "absent.lean",
    "PhysProof/Other/D.lean": "after-narrative.lean",
    "PhysProof/Other/E.lean": "template-literal.lean",
}
PARTIAL_DIR = "PhysProof/Sub"
PARTIAL_COUNT = 2


def _env():
    env = dict(os.environ)
    env["PYTHONPATH"] = str(SCRIPTS)
    env["PYTHONDONTWRITEBYTECODE"] = "1"
    return env


def current_source() -> str:
    return SCRIPT.read_text(encoding="utf-8")


def base_source() -> str:
    """The base script from git. FAILS CLOSED: an unavailable revision raises,
    so the comparison tests fail rather than skip."""
    out = subprocess.run(
        ["git", "-C", str(WT), "show", "%s:scripts/check-module-header.py" % BASE_REV],
        capture_output=True, text=True)
    if out.returncode != 0:
        raise AssertionError("base script %s unavailable: %s"
                             % (BASE_REV, out.stderr.strip()))
    return out.stdout


def sha256(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def snapshot(root: Path) -> dict:
    return {str(p.relative_to(root)): sha256(p)
            for p in sorted(root.rglob("*")) if p.is_file()}


def write_tree(base: Path) -> None:
    for rel, fixture in TREE.items():
        dst = base / rel
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(FIX / fixture, dst)


def make_root(tmp: Path, src: str) -> Path:
    """A temp repo root: scripts/check-module-header.py holding `src`, and the
    fixture tree under PhysProof/."""
    (tmp / "scripts").mkdir(parents=True, exist_ok=True)
    (tmp / "scripts" / "check-module-header.py").write_text(src, encoding="utf-8")
    write_tree(tmp)
    return tmp


def install(root: Path, src: str) -> None:
    (root / "scripts" / "check-module-header.py").write_text(src, encoding="utf-8")


def run(root: Path, *args, cwd=None):
    return subprocess.run(
        [sys.executable, str(root / "scripts" / "check-module-header.py"), *args],
        cwd=str(cwd or root), env=_env(), capture_output=True, text=True, timeout=300)


def strip_generated(b: bytes) -> bytes:
    out, n = GENERATED.subn(b'"generated": "<T>"', b, count=1)
    if n != 1:
        raise AssertionError("report carries no `generated` field to mask")
    return out


def classes_from_stdout(stdout: str) -> dict:
    out = {}
    for line in stdout.splitlines():
        m = CLASS_LINE.match(line)
        if m:
            out[m.group(1)] = m.group(2)
    return out


def fixture_table() -> dict:
    """The self-test's FIXTURES table, read from the current script."""
    sys.dont_write_bytecode = True       # leave no .pyc beside the script
    sys.path.insert(0, str(SCRIPTS))
    spec = importlib.util.spec_from_file_location("_cmh_under_test", str(SCRIPT))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return {name: exp for name, (exp, _why) in mod.FIXTURES.items()}


# ── Checks: each returns (kind, detail), kind in {"pass", "property", "crash"}.
# "crash" means a process exited in a way a working script would not; a
# mutant must fail its OWN check with "property", never "crash". On other
# checks it may return any kind, as pinned in CROSS_MATRIX.

def check_file_mode_classes(src: str):
    table = fixture_table()
    with tempfile.TemporaryDirectory() as t:
        root = make_root(Path(t) / "root", src)
        paths = [str(FIX / (name + ".lean")) for name in table]
        p = run(root, "--file", *paths)
        if p.returncode != 0:
            return "crash", "--file exit %d: %s" % (p.returncode, p.stderr[-400:])
        got = classes_from_stdout(p.stdout)
        want = {str(FIX / (name + ".lean")): exp for name, exp in table.items()}
        if got != want:
            diff = {k: (want.get(k), got.get(k)) for k in set(want) | set(got)
                    if want.get(k) != got.get(k)}
            return "property", "--file classes differ from FIXTURES: %s" % diff
        if "no report written" not in p.stdout:
            return "property", "--file did not say that no report was written"
        # the same files, scanned as a directory with --dir/--json
        tree = Path(t) / "fixtures"
        shutil.copytree(FIX, tree)
        out = Path(t) / "out.json"
        q = run(root, "--dir", str(tree), "--json", str(out))
        if q.returncode != 0 or not out.is_file():
            return "crash", "--dir/--json exit %d" % q.returncode
        import json
        rows = {Path(r["file"]).name: r["classification"]
                for r in json.loads(out.read_text())["files"]}
        mine = {Path(k).name: v for k, v in got.items()}
        if rows != mine:
            return "property", "--file and --dir disagree: %s vs %s" % (mine, rows)
    return "pass", "13 fixtures: --file == FIXTURES == --dir/--json"


def check_file_mode_writes_nothing(src: str):
    with tempfile.TemporaryDirectory() as t:
        root = make_root(Path(t) / "root", src)
        (root / REPORT_NAME).write_bytes(b"sentinel: the tracked report\n")
        before = snapshot(root)
        p = run(root, "--file", str(root / "PhysProof/A.lean"),
                str(root / "PhysProof/Sub/B.lean"))
        if p.returncode != 0:
            return "crash", "--file exit %d: %s" % (p.returncode, p.stderr[-400:])
        after = snapshot(root)
        if after != before:
            changed = sorted(k for k in set(before) | set(after)
                             if before.get(k) != after.get(k))
            return "property", "--file changed files under the root: %s" % changed
        got = classes_from_stdout(p.stdout)
        if got != {"PhysProof/A.lean": "CONFORMING",
                   "PhysProof/Sub/B.lean": "PRESENT_PARTIAL"}:
            return "property", "--file labels/classes: %s" % got
    return "pass", "root snapshot unchanged; labels relative to ROOT"


def check_partial_dir_leaves_report(src: str):
    import json
    with tempfile.TemporaryDirectory() as t:
        root = make_root(Path(t) / "root", src)
        p = run(root)                              # the full default run
        rep = root / REPORT_NAME
        if p.returncode != 0 or not rep.is_file():
            return "crash", "full run exit %d, report exists %s" % (p.returncode, rep.is_file())
        sha0 = sha256(rep)
        q = run(root, "--dir", PARTIAL_DIR)
        if q.returncode != 0:
            return "crash", "partial run exit %d: %s" % (q.returncode, q.stderr[-400:])
        if sha256(rep) != sha0:
            return "property", ("partial --dir %s rewrote the default report "
                                "(rollup files now %s)"
                                % (PARTIAL_DIR, json.loads(rep.read_text())["rollup"]["files"]))
        if "report: none written" not in q.stdout:
            return "property", "partial run did not say that no report was written"
        out = Path(t) / "partial.json"
        r = run(root, "--dir", PARTIAL_DIR, "--json", str(out))
        if r.returncode != 0:
            return "crash", "partial --json exit %d" % r.returncode
        if not out.is_file():
            return "property", "partial run with --json wrote nothing"
        if json.loads(out.read_text())["rollup"]["files"] != PARTIAL_COUNT:
            return "property", "partial --json rollup is not the partial population"
        if sha256(rep) != sha0:
            return "property", "partial --json run also rewrote the default report"
    return "pass", "default report sha256 unchanged; --json wrote only its path"


def check_full_run_matches_base(src: str):
    """No flags, then the population root spelled three ways: each new run
    must write the default report byte-identical to the base script's (except
    `generated`) and print identical stdout."""
    base = base_source()
    with tempfile.TemporaryDirectory() as t:
        root = make_root(Path(t) / "root", base)
        rep = root / REPORT_NAME
        spellings = [(), ("--dir", "PhysProof"), ("--dir", "PhysProof/"),
                     ("--dir", str(root / "PhysProof"))]
        for args in spellings:
            install(root, base)
            if rep.exists():
                rep.unlink()
            b = run(root, *args)
            if b.returncode != 0 or not rep.is_file():
                return "crash", "base run %s failed" % (args,)
            base_bytes, base_out = rep.read_bytes(), b.stdout
            rep.unlink()
            install(root, src)
            n = run(root, *args)
            if n.returncode != 0:
                return "crash", "new run %s exit %d: %s" % (args, n.returncode, n.stderr[-400:])
            if not rep.is_file():
                return "property", "new run %s wrote no default report" % (args,)
            if strip_generated(rep.read_bytes()) != strip_generated(base_bytes):
                return "property", "new run %s: report differs from base beyond `generated`" % (args,)
            if n.stdout != base_out:
                return "property", "new run %s: stdout differs from base" % (args,)
    return "pass", "4 spellings of the population root: report and stdout identical to base"


def check_dir_json_matches_base(src: str):
    base = base_source()
    with tempfile.TemporaryDirectory() as t:
        t = Path(t)
        tree = t / "tree"                      # outside both repo roots
        write_tree(tree)
        outs = {}
        for tag, code in (("base", base), ("new", src)):
            root = make_root(t / ("root-" + tag), code)
            out = t / ("out-" + tag) / "report.json"
            out.parent.mkdir()
            p = run(root, "--dir", str(tree), "--json", str(out))
            if p.returncode != 0 or not out.is_file():
                return "crash", "%s run exit %d" % (tag, p.returncode)
            if (root / REPORT_NAME).exists():
                return "property", "%s run with explicit --json also wrote the default report" % tag
            outs[tag] = (out.read_bytes(), p.stdout.replace(str(out), "<OUT>"))
        if strip_generated(outs["new"][0]) != strip_generated(outs["base"][0]):
            return "property", "--dir/--json JSON differs from base beyond `generated`"
        if outs["new"][1] != outs["base"][1]:
            return "property", "--dir/--json stdout differs from base beyond the report path"
    return "pass", "JSON byte-identical except `generated`; stdout identical except the path"


# ── Mutants of the CURRENT script. Each anchor must occur exactly once, so a
# refactor that moves the code fails this file loudly instead of planting
# nothing.
MUTANTS = [
    ("partial --dir writes the default report again",
     "    else:\n        report_path = None\n",
     "    else:\n        report_path = str(REPORT)\n",
     check_partial_dir_leaves_report),
    ("--file writes the default report",
     '    findings = sum(1 for it in items if it["classification"] != "CONFORMING")\n'
     '    print("  %d file(s) analysed',
     '    findings = sum(1 for it in items if it["classification"] != "CONFORMING")\n'
     '    REPORT.write_text("{}\\n", encoding="utf-8")\n'
     '    print("  %d file(s) analysed',
     check_file_mode_writes_nothing),
    ("--file prints CONFORMING for every file",
     'print("  %s: %s" % (it["file"], it["classification"]))',
     'print("  %s: %s" % (it["file"], "CONFORMING"))',
     check_file_mode_classes),
    ("the full run stops writing the default report",
     "    elif full_population:\n        report_path = str(REPORT)\n",
     "    elif full_population:\n        report_path = None\n",
     check_full_run_matches_base),
    ("the population root is compared as a string, not a resolved path",
     "        return Path(d).resolve() == LEAN_DIR.resolve()\n",
     "        return d == str(LEAN_DIR)\n",
     check_full_run_matches_base),
]

# Every check, in the column order of CROSS_MATRIX.
CHECKS = (check_file_mode_classes, check_file_mode_writes_nothing,
          check_partial_dir_leaves_report, check_full_run_matches_base,
          check_dir_json_matches_base)

# What each mutant does to EVERY check (kind per check), measured and pinned.
# A mutant's own check is "property" by construction (MUTANTS); the other
# entries record the incidental trips so that no prose has to claim them.
CROSS_MATRIX = {
    "partial --dir writes the default report again":
        ("pass", "pass", "property", "pass", "pass"),
    "--file writes the default report":
        ("pass", "property", "pass", "pass", "pass"),
    "--file prints CONFORMING for every file":
        ("property", "property", "pass", "pass", "pass"),
    "the full run stops writing the default report":
        ("pass", "pass", "crash", "property", "pass"),
    "the population root is compared as a string, not a resolved path":
        ("pass", "pass", "pass", "property", "pass"),
}


class FileMode(unittest.TestCase):
    def assertPass(self, result):
        kind, detail = result
        self.assertEqual(kind, "pass", detail)

    def test_file_mode_classes_match_fixture_table_and_dir_scan(self):
        self.assertPass(check_file_mode_classes(current_source()))

    def test_file_mode_conforming_and_nonconforming_direct(self):
        p = subprocess.run([sys.executable, str(SCRIPT), "--file",
                            str(FIX / "conforming.lean"), str(FIX / "partial.lean")],
                           cwd=str(WT), env=_env(), capture_output=True, text=True,
                           timeout=300)
        self.assertEqual(p.returncode, 0, p.stderr)
        got = classes_from_stdout(p.stdout)
        self.assertEqual(got.get("tests/fixtures/module-header/conforming.lean"), "CONFORMING")
        self.assertEqual(got.get("tests/fixtures/module-header/partial.lean"), "PRESENT_PARTIAL")
        self.assertIn("sections missing: one_line_answer, main_definitions, main_results, "
                      "why_matters, where_breaks", p.stdout)

    def test_file_mode_writes_nothing(self):
        self.assertPass(check_file_mode_writes_nothing(current_source()))

    def test_file_mode_unreadable_path_exits_2_and_still_reports_the_rest(self):
        p = subprocess.run([sys.executable, str(SCRIPT), "--file",
                            str(FIX / "no-such-fixture.lean"), str(FIX / "absent.lean")],
                           cwd=str(WT), env=_env(), capture_output=True, text=True,
                           timeout=300)
        self.assertEqual(p.returncode, 2, p.stdout)
        self.assertIn("UNREADABLE", p.stdout)
        self.assertEqual(classes_from_stdout(p.stdout).get(
            "tests/fixtures/module-header/absent.lean"), "ABSENT")

    def test_file_mode_gate_keeps_its_meaning(self):
        def gate(name):
            return subprocess.run([sys.executable, str(SCRIPT), "--file",
                                   str(FIX / name), "--gate"], cwd=str(WT), env=_env(),
                                  capture_output=True, text=True, timeout=300).returncode
        self.assertEqual(gate("conforming.lean"), 0)
        self.assertEqual(gate("partial.lean"), 1)

    def test_file_mode_refuses_dir_and_json(self):
        for extra in (["--dir", "PhysProof"], ["--json", "x.json"]):
            p = subprocess.run([sys.executable, str(SCRIPT), "--file",
                                str(FIX / "conforming.lean"), *extra], cwd=str(WT),
                               env=_env(), capture_output=True, text=True, timeout=300)
            self.assertEqual(p.returncode, 2, extra)
            self.assertFalse((WT / "x.json").exists())

    def test_partial_dir_leaves_default_report(self):
        self.assertPass(check_partial_dir_leaves_report(current_source()))

    def test_partial_dir_explicit_json_at_default_report_warns(self):
        # An explicit --json is honoured for any --dir (the spec), so naming
        # the default report on a partial scan still writes it -- but loudly.
        import json
        with tempfile.TemporaryDirectory() as t:
            root = make_root(Path(t) / "root", current_source())
            p = run(root, "--dir", PARTIAL_DIR, "--json", str(root / REPORT_NAME))
            self.assertEqual(p.returncode, 0, p.stderr)
            self.assertIn("warning: --json named the tracked whole-tree report", p.stdout)
            self.assertEqual(json.loads((root / REPORT_NAME).read_text())["rollup"]["files"],
                             PARTIAL_COUNT)
            q = run(root, "--json", str(root / REPORT_NAME))   # full run: no warning
            self.assertEqual(q.returncode, 0, q.stderr)
            self.assertNotIn("warning:", q.stdout)

    def test_full_run_matches_base(self):
        self.assertPass(check_full_run_matches_base(current_source()))

    def test_dir_json_matches_base(self):
        self.assertPass(check_dir_json_matches_base(current_source()))

    def test_partial_dir_leaves_tracked_report_on_this_checkout(self):
        sub = WT / "PhysProof" / "Util"
        if not sub.is_dir():
            sub = next(d for d in sorted((WT / "PhysProof").iterdir()) if d.is_dir())
        existed = TRACKED_REPORT.is_file()
        before = TRACKED_REPORT.read_bytes() if existed else None
        try:
            p = subprocess.run([sys.executable, str(SCRIPT), "--dir", str(sub)],
                               cwd=str(WT), env=_env(), capture_output=True, text=True,
                               timeout=600)
            self.assertEqual(p.returncode, 0, p.stderr)
            self.assertIn("report: none written", p.stdout)
            if existed:
                self.assertEqual(hashlib.sha256(TRACKED_REPORT.read_bytes()).hexdigest(),
                                 hashlib.sha256(before).hexdigest(),
                                 "partial --dir rewrote the tracked report")
            else:
                self.assertFalse(TRACKED_REPORT.exists(),
                                 "partial --dir created the tracked report")
        finally:
            # a failing run must not leave this checkout's tracked file changed
            if existed and TRACKED_REPORT.read_bytes() != before:
                TRACKED_REPORT.write_bytes(before)
            elif not existed and TRACKED_REPORT.exists():
                TRACKED_REPORT.unlink()


class MutationControl(unittest.TestCase):
    def test_every_mutant_fails_its_property_without_crashing(self):
        src = current_source()
        for name, anchor, planted, check in MUTANTS:
            with self.subTest(mutant=name):
                self.assertEqual(src.count(anchor), 1,
                                 "mutant anchor for %r occurs %d times"
                                 % (name, src.count(anchor)))
                kind, detail = check(src.replace(anchor, planted))
                self.assertEqual(kind, "property",
                                 "mutant %r: expected a property failure, got %s (%s)"
                                 % (name, kind, detail))
                print("mutant killed: %s -> %s" % (name, detail), file=sys.stderr)

    def test_cross_matrix_is_as_pinned(self):
        """Run every mutant against every check and compare with CROSS_MATRIX,
        so the docstring's account of incidental trips is asserted, not prose.
        The table must name exactly the mutants in MUTANTS, and each mutant's
        own column must say "property"."""
        src = current_source()
        self.assertEqual(set(CROSS_MATRIX), {m[0] for m in MUTANTS})
        for name, anchor, planted, own in MUTANTS:
            with self.subTest(mutant=name):
                want = CROSS_MATRIX[name]
                self.assertEqual(want[CHECKS.index(own)], "property",
                                 "CROSS_MATRIX row for %r must mark its own check" % name)
                mutated = src.replace(anchor, planted)
                got = tuple(check(mutated)[0] for check in CHECKS)
                print("cross matrix: %s -> %s" % (
                    name, ", ".join("%s=%s" % (c.__name__[len("check_"):], k)
                                    for c, k in zip(CHECKS, got))), file=sys.stderr)
                self.assertEqual(got, want, "mutant %r: matrix row %s, pinned %s"
                                 % (name, got, want))


if __name__ == "__main__":
    unittest.main(verbosity=2)
