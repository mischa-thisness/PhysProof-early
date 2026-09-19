#!/usr/bin/env python3
"""audit-selftest-coverage.py — which detector code does its own self-test never run?

The question (session 859, `pexp-859-01`). Every rigor detector ships a
planted-fraud fixture, and `make rigor-selftest` reports 11/11 PASS. A fixture
that does not instantiate every input the detector branches on is not a test of
those branches — so the roster can be green while a detector's load-bearing half
has never executed under test.

The instance that prompted this. `detect-unrealized-clause` gained a
cross-declaration index (a clause can be realised through a *type*, not only a
field name). Folding parameter binders into that index dropped the detector's own
founding instance off its findings list — and the self-test stayed green, because
its fixture never defined the type the index needed, so the index path was never
exercised at all.

Method. Run each detector's `--self-test` under `trace`, intersect the executed
lines with the module's own executable statements, and bucket the misses by
enclosing function. Three buckets, and the split is the whole point:

  plumbing    `main`, report writers, CLI, the self-test itself. A fixture-based
              self-test legitimately never runs these.
  traversal   `scan`, `run_scan`, `find_lean_files`, index builders over the
              whole tree. Also legitimately skipped — the fixture is a string,
              not the repository.
  analysis    everything else: parsers, classifiers, suppression filters,
              evaluators. **These are the ones that matter.** A detector whose
              analysis functions go unexecuted under its own self-test has a
              fixture that avoids its code, not a fixture that tests it.

Honesty about what this is. A screen, not a verdict. Uncovered analysis lines
are a reading prompt: some are genuinely unreachable from any single-file
fixture, and only opening the detector settles it. The script prints the
functions so the reading is cheap; it does not classify them for you, and it is
not a gate.

Usage:
    python3 scripts/audit-selftest-coverage.py [--json OUT] [--verbose]
"""

from __future__ import annotations

import argparse
import ast
import io
import json
import os
import runpy
import sys
import trace
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# The rigor roster, kept in step with `make rigor-selftest`.
DETECTORS = [
    "detect-dimensional-inconsistency",
    "detect-measurement-hygiene",
    "detect-empirical-slack",
    "detect-unfalsifiable-prediction",
    "detect-construction-tautology",
    "detect-kernel-trust-extension",
    "detect-conjunct-dependence",
    "detect-orphan-premise",
    "detect-phantom-enforcement",
    "detect-unwitnessed-structure",
    "detect-unrealized-clause",
    "detect-warrant-empty",  # s905, prop-2026-08-12-014
]

PLUMBING = ("main", "self_test", "selftest", "write_report", "render",
            "print_report", "print_human", "emit", "format_", "_cli",
            "summar", "parse_args", "save_", "_json", "report", "sanitize")

TRAVERSAL = ("scan", "run_scan", "find_lean_files", "lean_files", "walk",
             "collect_files", "build_index", "build_indexes",
             "build_field_index", "build_records", "load_")


def classify(fn: str) -> str:
    low = fn.lower()
    if fn == "<module>" or any(k in low for k in PLUMBING):
        return "plumbing"
    if any(low == k or low.startswith(k) for k in TRAVERSAL):
        return "traversal"
    return "analysis"


def analyse_module(path: Path):
    """(line -> enclosing function name, set of executable statement lines)."""
    tree = ast.parse(path.read_text(encoding="utf-8"))
    owner: dict[int, str] = {}
    execl: set[int] = set()
    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            for sub in ast.walk(node):
                if hasattr(sub, "lineno"):
                    owner.setdefault(sub.lineno, node.name)
        if isinstance(node, ast.stmt) and not isinstance(
                node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef,
                       ast.Import, ast.ImportFrom, ast.Expr)):
            execl.add(node.lineno)
    return owner, execl


def run_traced(path: Path) -> set[int] | None:
    """Executed line numbers in `path` while its --self-test runs."""
    tracer = trace.Trace(count=1, trace=0, ignoredirs=[sys.prefix])
    old_argv, old_cwd = sys.argv[:], os.getcwd()
    os.chdir(ROOT)
    sys.argv = [str(path), "--self-test"]
    real_out, real_err = sys.stdout, sys.stderr
    sys.stdout = sys.stderr = io.StringIO()
    try:
        try:
            tracer.runfunc(runpy.run_path, str(path), run_name="__main__")
        except SystemExit:
            pass
        except Exception:
            return None
    finally:
        sys.stdout, sys.stderr = real_out, real_err
        sys.argv = old_argv
        os.chdir(old_cwd)
    return {ln for (fn, ln) in tracer.results().counts if fn == str(path)}


def audit_one(name: str) -> dict:
    path = ROOT / "scripts" / f"{name}.py"
    if not path.exists():
        return {"detector": name, "error": "script not found"}
    owner, execl = analyse_module(path)
    hit = run_traced(path)
    if hit is None:
        return {"detector": name, "error": "self-test raised"}
    buckets: dict[str, dict[str, int]] = {
        "plumbing": {}, "traversal": {}, "analysis": {}}
    for ln in sorted(execl - hit):
        fn = owner.get(ln, "<module>")
        b = buckets[classify(fn)]
        b[fn] = b.get(fn, 0) + 1
    analysis = buckets["analysis"]
    return {
        "detector": name,
        "executable": len(execl),
        "covered": len(execl & hit),
        "pct": round(100.0 * len(execl & hit) / max(1, len(execl)), 1),
        "unrun_analysis_lines": sum(analysis.values()),
        "unrun_analysis_fns": sorted(analysis.items(), key=lambda kv: -kv[1]),
        "unrun_traversal_lines": sum(buckets["traversal"].values()),
        "unrun_plumbing_lines": sum(buckets["plumbing"].values()),
    }


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--json", default=str(ROOT / ".selftest-coverage.json"))
    ap.add_argument("--verbose", "-v", action="store_true")
    args = ap.parse_args()

    rows = [audit_one(n) for n in DETECTORS]
    ok = [r for r in rows if "error" not in r]
    ok.sort(key=lambda r: -r["unrun_analysis_lines"])

    total_unrun = sum(r["unrun_analysis_lines"] for r in ok)
    print(f"Self-test coverage of detector ANALYSIS code: "
          f"{total_unrun} unrun lines across {len(ok)} detectors "
          f"(plumbing and whole-tree traversal excluded — a fixture-based "
          f"self-test skips those by design)")
    print()
    print(f"{'detector':<34} {'cov%':>5} {'analysis':>9}   never-run analysis functions")
    print("-" * 104)
    for r in ok:
        fns = ", ".join(f"{f}({n})" for f, n in
                        r["unrun_analysis_fns"][: (99 if args.verbose else 4)])
        print(f"{r['detector']:<34} {r['pct']:>4.0f}% {r['unrun_analysis_lines']:>9}   "
              f"{fns if args.verbose else fns[:56]}")
    for r in rows:
        if "error" in r:
            print(f"{r['detector']:<34}  ERROR: {r['error']}")

    print()
    print("A row is a reading prompt, not a finding. Open the detector and ask "
          "whether its\nfixture COULD reach the listed function; if it could and "
          "does not, that is the\ns859 shape — a green self-test over a fixture "
          "that avoids the code path.")

    Path(args.json).write_text(json.dumps(rows, indent=1), encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
