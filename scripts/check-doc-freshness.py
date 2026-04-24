#!/usr/bin/env python3
"""Documentation numeric-freshness linter.

Catches a class of drift where always-loaded docs (CLAUDE.md, README,
reference docs) carry frozen numeric claims (experiment count, axiom
count, file count, sorry count) that disagree with the live data
sources (data/experiment-benchmark.json, .sorry-db,
.axiom-stratification.json).

Session 289 found a semantic-label drift and session 290 automated
its detection (`scripts/check-glossary-semantic.py`). Session 296
found a numeric drift — CLAUDE.md said "163 experiments across 53
files as of session 273" while the live benchmark had moved to 176 /
51 — and session 297 automates its detection here.

Usage:
  python3 scripts/check-doc-freshness.py [file...]
  python3 scripts/check-doc-freshness.py --self-test

Default file if no args: CLAUDE.md

Exit codes:
  0 — no drift (all numeric claims match live data)
  1 — one or more numeric drifts found
  2 — self-test failure
"""
from __future__ import annotations

import json
import re
import sys
import tempfile
from pathlib import Path
from typing import Callable


def _load_json(path: str) -> dict:
    try:
        with open(path) as f:
            return json.load(f)
    except (FileNotFoundError, json.JSONDecodeError):
        return {}


def live_benchmark_experiments() -> int | None:
    data = _load_json("data/experiment-benchmark.json")
    return data.get("stats", {}).get("total_experiments")


def live_benchmark_files() -> int | None:
    data = _load_json("data/experiment-benchmark.json")
    return data.get("stats", {}).get("total_files")


def live_axiom_count() -> int | None:
    data = _load_json(".axiom-stratification.json")
    return data.get("stats", {}).get("total_axioms")


def live_sorry_stat(key: str) -> int | None:
    data = _load_json(".sorry-db")
    return data.get("stats", {}).get(key)


def live_proof_kind(key: str) -> int | None:
    data = _load_json(".proof-kind-summary.json")
    if key == "headline_done":
        return data.get("headline_done")
    if key == "genuine":
        return data.get("honest_genuine_count") or data.get("counts", {}).get("genuine")
    return data.get("counts", {}).get(key)


# (pattern, label, live-lookup) triples. The pattern's first capture
# group is the literal that the linter compares against the live value.
# Patterns are narrow on purpose — broad patterns produce false positives
# from unrelated text (tables, code examples, etc.).
CHECKS: list[tuple[re.Pattern, str, Callable[[], int | None]]] = [
    (
        re.compile(r"\b(\d{2,4})\s+experiments?\s+across\b", re.IGNORECASE),
        "experiments across (benchmark.json total_experiments)",
        live_benchmark_experiments,
    ),
    (
        re.compile(r"\bacross\s+(\d{2,4})\s+`?PhysProof/Validation", re.IGNORECASE),
        "Validation files (benchmark.json total_files)",
        live_benchmark_files,
    ),
    (
        re.compile(r"\b(\d{2,4})\s+Validation/\s+files\b"),
        "Validation/ files (benchmark.json total_files)",
        live_benchmark_files,
    ),
    (
        re.compile(r"\bExtract\s+(\d{2,4})\s+experiments\b", re.IGNORECASE),
        "make benchmark target (benchmark.json total_experiments)",
        live_benchmark_experiments,
    ),
    (
        re.compile(r"\b(\d{2,4})\s+axioms\s+across\s+\d+\s+files\b", re.IGNORECASE),
        "axioms across files (axiom-stratification.json total_axioms)",
        live_axiom_count,
    ),
    (
        re.compile(r"\b(?:genuine|honest\s+genuine|honest\s+proved)\s*[=:]*\s*(\d{3,4})\b", re.IGNORECASE),
        "genuine proof count (proof-kind-summary.counts.genuine)",
        lambda: live_proof_kind("genuine"),
    ),
    (
        re.compile(r"\b(\d{3,4})\s+genuine(?:\s+proofs?)?\b", re.IGNORECASE),
        "genuine proof count (proof-kind-summary.counts.genuine)",
        lambda: live_proof_kind("genuine"),
    ),
    (
        re.compile(r"\bHeadline\s+\"?done\"?:?\s*(\d{3,4})\b", re.IGNORECASE),
        "headline done count (proof-kind-summary.headline_done)",
        lambda: live_proof_kind("headline_done"),
    ),
    (
        re.compile(r"\bheadline\s+done:?\s*(\d{3,4})\b", re.IGNORECASE),
        "headline done count (proof-kind-summary.headline_done)",
        lambda: live_proof_kind("headline_done"),
    ),
]


def lint_file(path: str) -> list[tuple[int, str, str, int, int]]:
    """Return findings: (line_num, label, literal, claimed, live)."""
    content = Path(path).read_text()
    findings: list[tuple[int, str, str, int, int]] = []
    lines = content.splitlines()
    for pattern, label, live_lookup in CHECKS:
        live = live_lookup()
        if live is None:
            continue
        for m in pattern.finditer(content):
            literal = m.group(1)
            try:
                claimed = int(literal)
            except ValueError:
                continue
            if claimed == live:
                continue
            # Find the line number of this match.
            offset = m.start()
            line_num = content[:offset].count("\n") + 1
            findings.append((line_num, label, literal, claimed, live))
    # Sort by line number so output is readable top-to-bottom.
    findings.sort(key=lambda t: t[0])
    return findings


SELF_TEST_FIXTURES = [
    (
        "s296-pre-fix",
        "Benchmark spans 163 experiments across 53 files as of session 273.",
        # expected stale detections depend on live data; we assert at
        # least 1 finding for 163 vs current 176 (regardless of 53/files)
        lambda ns: ns >= 1,
    ),
    (
        "s296-post-fix",
        "Benchmark spans 176 experiments across 51 files as of session 294.",
        lambda ns: ns == 0,
    ),
    (
        "no-numeric-claim",
        "Some prose about proofs and axioms without explicit counts.",
        lambda ns: ns == 0,
    ),
    (
        "double-literal",
        "Extract 163 experiments to data/experiment-benchmark.json.",
        lambda ns: ns >= 1,
    ),
    (
        "code-example-guard",
        "in code: `benchmark.total = 176;`",
        # narrow pattern doesn't match bare numbers in code examples
        lambda ns: ns == 0,
    ),
]


def self_test() -> int:
    failures: list[str] = []
    for name, content, assertion in SELF_TEST_FIXTURES:
        with tempfile.NamedTemporaryFile(
            mode="w", suffix=".md", delete=False
        ) as f:
            f.write(content)
            tmp = f.name
        try:
            findings = lint_file(tmp)
            if not assertion(len(findings)):
                failures.append(
                    f"{name}: assertion failed. findings={len(findings)}: {findings}"
                )
        finally:
            Path(tmp).unlink(missing_ok=True)
    if failures:
        print("SELF-TEST FAILURES:")
        for f in failures:
            print(f"  - {f}")
        return 2
    print(f"SELF-TEST: {len(SELF_TEST_FIXTURES)} fixtures PASS")
    return 0


def main(argv: list[str]) -> int:
    if "--self-test" in argv:
        return self_test()
    args = [a for a in argv[1:] if not a.startswith("-")]
    if not args:
        # Default scan: all always-loaded docs + README. Follows the
        # "mandatory-load" list from CLAUDE.md §Reference Documents.
        args = [
            "CLAUDE.md",
            "README.md",
            "docs/ARCHITECTURE.md",
            "docs/SESSION-PROTOCOL.md",
            "docs/VALIDATION-AS-PROOF.md",
            "docs/STRATEGY.md",
        ]
    total = 0
    for path in args:
        if not Path(path).exists():
            print(f"skip: {path} not found")
            continue
        findings = lint_file(path)
        if findings:
            print(f"{path}:")
            for line_num, label, literal, claimed, live in findings:
                delta = live - claimed
                sign = "+" if delta > 0 else ""
                print(
                    f"  line {line_num}: {label}"
                )
                print(
                    f"    claimed {claimed}, live {live} ({sign}{delta}) — "
                    f"literal: {literal!r}"
                )
            total += len(findings)
        else:
            print(f"{path}: fresh")
    if total > 0:
        print(
            f"\n{total} numeric-drift finding(s) — review each "
            "and refresh against the live source (see session 296)"
        )
        return 1
    print("\nAll doc files pass numeric-freshness check")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
