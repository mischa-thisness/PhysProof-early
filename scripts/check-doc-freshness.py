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

Default if no args: the always-loaded docs (CLAUDE.md, README, the four
operating manuals AUTONOMY/DIRECTIVES/PROTOCOLS/OPERATIONS, key docs/*.md).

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


# Resolve evidence from this checkout, regardless of the caller's directory.
ROOT = Path(__file__).resolve().parent.parent


def _load_json(path: str) -> dict:
    try:
        with (ROOT / path).open() as f:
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


# ── Session 789 live sources ──────────────────────────────────────────────
# Added after an audit found six surfaces claiming 22 / 23 / 24 / 27 / 33 / 34
# standalone integrity checks against a live 37, plus a README node count 31%
# low and a heartbeat count 44% low. None of the three had a rule.


def live_integrity_check_count() -> int | None:
    """$(words $(INTEGRITY_CHECKS)) — read from the Makefile itself.

    Sourcing it here rather than from a snapshot means a doc literal and the
    suite's own closing line cannot disagree, which is the drift that
    produced six mutually-inconsistent numbers.
    """
    try:
        text = (ROOT / "Makefile").read_text()
    except OSError:
        return None
    m = re.search(r"^INTEGRITY_CHECKS\s*:?=\s*((?:.*\\\n)*.*)$", text, re.M)
    if not m:
        return None
    return len(m.group(1).replace("\\\n", " ").split())


def live_integrity_dimension_count() -> int | None:
    """len(integrity-summary.py CHECKS) — the FROZEN 22.

    The inverse rule. Every other integrity rule pulls a literal UP toward
    the standalone-target count; this one pins the *reported dimensions* at
    whatever `integrity-summary.py` actually lists, so a future session
    "helpfully" raising 22 to match 37 fails too. The retired "23" branding
    fails both. See docs/AUDIT-PROTOCOL.md and memory project_doc_count_traps.
    """
    try:
        text = (ROOT / "scripts" / "integrity-summary.py").read_text()
    except OSError:
        return None
    m = re.search(r"^CHECKS\s*=\s*\[(.*?)^\]", text, re.M | re.S)
    if not m:
        return None
    return len(re.findall(r"^\s*\(", m.group(1), re.M))


def live_dashboard_nodes() -> int | None:
    n = _load_json(".axiom-stratification.json").get("stats", {}).get("nodes_total")
    if n is None:
        n = len(_load_json(".sorry-db").get("nodes", [])) or None
    return n


def live_heartbeat_count() -> int | None:
    return _load_json("heartbeats.json").get("count")


def live_axiom_level(level: int) -> int | None:
    """Per-level axiom count from axiom-stratification.json.

    Levels: 2 = mathlib-debt, 3 = physics-standard, 4 = physics-extended,
    5 = placeholder. Added session 335 per heartbeat 116 carry-forward
    (close the classifier-vs-state-of-truth gap on stratification literals).
    """
    data = _load_json(".axiom-stratification.json")
    by_level = data.get("stats", {}).get("by_level", {})
    return by_level.get(str(level))


def live_axiom_trust_avg() -> float | None:
    """Trust-weighted average level (lower = closer to kernel).

    Added session 335 per heartbeat 116 carry-forward. Float-valued — the
    matching CHECK uses tolerance=0.05 to absorb rounding (CLAUDE.md uses
    `≈` notation) while still flagging real drift (e.g. 2.55 → 2.34 was
    the s333 stratification-fix delta).
    """
    data = _load_json(".axiom-stratification.json")
    avg = data.get("stats", {}).get("avg_trust_level")
    return float(avg) if avg is not None else None


def live_sorry_stat(key: str) -> int | None:
    data = _load_json(".sorry-db")
    return data.get("stats", {}).get(key)


def live_session_number() -> int | None:
    """Current session from .session-number (single int, source of truth)."""
    try:
        return int((ROOT / ".session-number").read_text().strip())
    except (FileNotFoundError, ValueError):
        return None


def live_proof_kind(key: str) -> int | None:
    data = _load_json(".proof-kind-summary.json")
    if key == "headline_done":
        return data.get("headline_done")
    if key == "genuine":
        return data.get("honest_genuine_count") or data.get("counts", {}).get("genuine")
    return data.get("counts", {}).get(key)


# (pattern, label, live-lookup, tolerance) tuples. The pattern's first
# capture group is the literal that the linter compares against the live
# value. Patterns are narrow on purpose — broad patterns produce false
# positives from unrelated text (tables, code examples, etc.).
#
# tolerance:
#   None — integer-only, exact match required (the default).
#   float — float-valued comparison; |claimed - live| < tolerance is fresh.
#           Used for the trust-weighted average where CLAUDE.md uses `≈`
#           rounding notation (session 335 extension).
CHECKS: list[
    tuple[re.Pattern, str, Callable[[], int | float | None], float | None]
] = [
    (
        re.compile(r"\b(\d{2,4})\s+experiments?\s+across\b", re.IGNORECASE),
        "experiments across (benchmark.json total_experiments)",
        live_benchmark_experiments,
        None,
    ),
    (
        re.compile(r"\bacross\s+(\d{2,4})\s+`?PhysProof/Validation", re.IGNORECASE),
        "Validation files (benchmark.json total_files)",
        live_benchmark_files,
        None,
    ),
    (
        re.compile(r"\b(\d{2,4})\s+Validation/\s+files\b"),
        "Validation/ files (benchmark.json total_files)",
        live_benchmark_files,
        None,
    ),
    (
        re.compile(r"\bExtract\s+(\d{2,4})\s+experiments\b", re.IGNORECASE),
        "make benchmark target (benchmark.json total_experiments)",
        live_benchmark_experiments,
        None,
    ),
    (
        re.compile(r"\b(\d{2,4})\s+axioms\s+across\s+\d+\s+files\b", re.IGNORECASE),
        "axioms across files (axiom-stratification.json total_axioms)",
        live_axiom_count,
        None,
    ),
    # Session 335: stratification-level counts. The "N at <slug> (LK"
    # form is the literal CLAUDE.md uses; broad enough to also match
    # README/STRATEGY drift if those files start carrying the literal.
    (
        re.compile(r"\b(\d{1,3})\s+at\s+mathlib-debt\s*\(\s*L2\b", re.IGNORECASE),
        "L2 mathlib-debt axioms (axiom-stratification.json by_level.2)",
        lambda: live_axiom_level(2),
        None,
    ),
    (
        re.compile(r"\b(\d{1,3})\s+at\s+physics-standard\s*\(\s*L3\b", re.IGNORECASE),
        "L3 physics-standard axioms (axiom-stratification.json by_level.3)",
        lambda: live_axiom_level(3),
        None,
    ),
    (
        re.compile(r"\b(\d{1,3})\s+at\s+physics-extended\s*\(\s*L4\b", re.IGNORECASE),
        "L4 physics-extended axioms (axiom-stratification.json by_level.4)",
        lambda: live_axiom_level(4),
        None,
    ),
    (
        re.compile(r"\b(\d{1,3})\s+at\s+placeholder\s*\(\s*L5\b", re.IGNORECASE),
        "L5 placeholder axioms (axiom-stratification.json by_level.5)",
        lambda: live_axiom_level(5),
        None,
    ),
    # Session 335: trust-weighted average (float, tolerance 0.05).
    # CLAUDE.md uses "Average trust level **≈2.35**" notation; the `≈`
    # is approximation, so 0.01-0.04 rounding is allowed. The s333 delta
    # (2.55 → 2.34) is 0.21 — well outside tolerance — and would flag.
    (
        re.compile(
            r"Average\s+trust\s+level\s+[*~≈\s]*?(\d+\.\d{1,3})",
            re.IGNORECASE,
        ),
        "average trust level (axiom-stratification.json avg_trust_level)",
        live_axiom_trust_avg,
        0.05,
    ),
    (
        re.compile(r"\b(?:genuine|honest\s+genuine|honest\s+proved)\s*[=:]*\s*(\d{3,4})\b", re.IGNORECASE),
        "genuine proof count (proof-kind-summary.counts.genuine)",
        lambda: live_proof_kind("genuine"),
        None,
    ),
    (
        re.compile(r"\b(\d{3,4})\s+genuine(?:\s+proofs?)?\b", re.IGNORECASE),
        "genuine proof count (proof-kind-summary.counts.genuine)",
        lambda: live_proof_kind("genuine"),
        None,
    ),
    (
        re.compile(r"\bHeadline\s+\"?done\"?:?\s*(\d{3,4})\b", re.IGNORECASE),
        "headline done count (proof-kind-summary.headline_done)",
        lambda: live_proof_kind("headline_done"),
        None,
    ),
    (
        re.compile(r"\bheadline\s+done:?\s*(\d{3,4})\b", re.IGNORECASE),
        "headline done count (proof-kind-summary.headline_done)",
        lambda: live_proof_kind("headline_done"),
        None,
    ),
    # Session 646: session-count staleness. Sessions 614-645 closed out
    # with hand-crafted commits, bypassing end-session.sh Phase B — the
    # CLAUDE.md/README generator went dormant for 33 sessions and nothing
    # flagged it. The "Sessions Completed" count naturally trails
    # .session-number by 1 (the running session has no journal yet), so
    # tolerance 2.5 allows lag ≤ 2 and flags ≥ 3.
    (
        re.compile(r"### Sessions Completed\s+(\d{1,4})\s+sessions"),
        "sessions completed (CLAUDE.md auto-gen vs .session-number)",
        live_session_number,
        2.5,
    ),
    (
        re.compile(r"\|\s*Development sessions\s*\|\s*(\d{1,4})\s*\|"),
        "development sessions (README table vs .session-number)",
        live_session_number,
        2.5,
    ),
    # ── s789: the integrity-count family ──────────────────────────────────
    # Two-sided fence. The first three pull a "standalone checks" literal up
    # to $(words $(INTEGRITY_CHECKS)); the fourth pins the *reported
    # dimensions* at integrity-summary.py's frozen list. The retired "23"
    # branding fails both, by construction. The lookahead on the first rule
    # requires "check(s)" nearby so it skips unrelated phrasings such as
    # DASHBOARD-GUIDE's "18 standalone pages".
    (
        re.compile(r"\b(\d{1,3})\s+standalone\b(?=[^\n]{0,40}?\bchecks?\b)"),
        "standalone integrity checks (Makefile INTEGRITY_CHECKS)",
        live_integrity_check_count,
        None,
    ),
    (
        re.compile(r"`?make integrity`?\s+(?:Run|runs?)\s+(?:ALL\s+|all\s+)?(\d{1,3})\b"),
        "make integrity check count (Makefile INTEGRITY_CHECKS)",
        live_integrity_check_count,
        None,
    ),
    (
        re.compile(r"\b(\d{1,3})\s+checks?\s+in\s+parallel\b"),
        "integrity checks in parallel (Makefile INTEGRITY_CHECKS)",
        live_integrity_check_count,
        None,
    ),
    (
        re.compile(
            r"[Ii]ntegrity[^.\n]{0,90}?\b(\d{1,3})\s+"
            r"(?:reported\s+|documented\s+)?dimensions?\b"
        ),
        "integrity DIMENSIONS — frozen (scripts/integrity-summary.py CHECKS)",
        live_integrity_dimension_count,
        None,
    ),
    (
        re.compile(r"\|\s*Dashboard nodes\s*\|\s*(\d{2,4})\b"),
        "dashboard nodes (axiom-stratification stats.nodes_total)",
        live_dashboard_nodes,
        None,
    ),
    (
        re.compile(r"\|\s*Heartbeats[^|\n]*\|\s*(\d{2,4})\s*\|"),
        "heartbeats (heartbeats.json count)",
        live_heartbeat_count,
        None,
    ),
]


# Explicit per-line exemption (session 789). Some numbers in these docs are
# deliberately historical — "the s247 run that established the split saw 653
# genuine" is a record of a finding, and refreshing it would destroy the
# content. check-doc-staleness.py has PAST_TENSE_HINTS for this; the exact
# linter had nothing, so the only ways to silence it were to delete real
# history or to let a permanent finding sit in the output until nobody read it.
#
# Write `freshness-ok: <reason>` in a comment on the same line. The reason is
# mandatory and unparsed — it exists so `grep -rn "freshness-ok"` reads as an
# auditable list of deliberate historical citations rather than a mute pragma.
FRESHNESS_OK = re.compile(r"freshness-ok:\s*\S")


def lint_file(
    path: str,
) -> list[tuple[int, str, str, float | int, float | int]]:
    """Return findings: (line_num, label, literal, claimed, live).

    Session 335: claimed/live may be float (trust-weighted avg) — the
    tolerance field on the CHECK entry decides exact vs approximate
    comparison.

    Session 789: lines carrying a `freshness-ok: <reason>` pragma are skipped.
    """
    content = Path(path).read_text()
    lines = content.splitlines()
    findings: list[tuple[int, str, str, float | int, float | int]] = []
    for pattern, label, live_lookup, tolerance in CHECKS:
        live = live_lookup()
        if live is None:
            continue
        for m in pattern.finditer(content):
            literal = m.group(1)
            try:
                if tolerance is None:
                    claimed: int | float = int(literal)
                else:
                    claimed = float(literal)
            except ValueError:
                continue
            if tolerance is None:
                if claimed == live:
                    continue
            else:
                if abs(float(claimed) - float(live)) < tolerance:
                    continue
            # Find the line number of this match.
            offset = m.start()
            line_num = content[:offset].count("\n") + 1
            if line_num <= len(lines) and FRESHNESS_OK.search(lines[line_num - 1]):
                continue
            findings.append((line_num, label, literal, claimed, live))
    # Sort by line number so output is readable top-to-bottom.
    findings.sort(key=lambda t: t[0])
    return findings


# Fixtures read a controlled evidence tree created by self_test, so missing
# generated reports or a changing project count cannot alter their assertions.
def _live_or(default: int, fn: Callable[[], int | float | None]) -> int | float:
    val = fn()
    return val if val is not None else default


def self_test_fixtures():
    return [
        (
            "s296-pre-fix",
            "Benchmark spans 163 experiments across 53 files as of session 273.",
            # expected stale detections depend on live data; we assert at
            # least 1 finding for 163 vs current live (regardless of 53/files)
            lambda ns: ns >= 1,
        ),
        (
            # s335: dynamic — reference live value so this stays green
            # across benchmark growth (was hardcoded 176 pre-s335; failed
            # silently after s331 grew benchmark to 184).
            "experiments-fresh-dynamic",
            f"Benchmark spans {_live_or(0, live_benchmark_experiments)} "
            f"experiments across {_live_or(0, live_benchmark_files)} files.",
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
        # Session 335: stratification + trust-avg fixtures.
        (
            "stratification-stale-L2",
            "Stratification levels: 10 at mathlib-debt (L2 — historical pre-s333),"
            " 27 at physics-standard (L3), 27 at physics-extended (L4).",
            # 3 stale literals (10/27/27) — at minimum L2 will mismatch live
            lambda ns: ns >= 1,
        ),
        (
            "stratification-fresh-dynamic",
            f"Stratification levels: {_live_or(0, lambda: live_axiom_level(2))} "
            f"at mathlib-debt (L2), "
            f"{_live_or(0, lambda: live_axiom_level(3))} at physics-standard (L3), "
            f"{_live_or(0, lambda: live_axiom_level(4))} at physics-extended (L4), "
            f"{_live_or(0, lambda: live_axiom_level(5))} at placeholder (L5).",
            lambda ns: ns == 0,
        ),
        (
            "trust-avg-stale",
            "Average trust level **≈2.55** (was 2.55 before s333 stratification fix).",
            # 2.55 is well outside tolerance (0.05) of any plausible current
            # live value (~2.34), so this should flag at least once
            lambda ns: ns >= 1,
        ),
        (
            "trust-avg-rounding-tolerance",
            # CLAUDE.md uses ≈2.35 while live may report 2.34 — within
            # tolerance, should NOT flag
            f"Average trust level **≈{_live_or(0.0, live_axiom_trust_avg) + 0.01:.2f}**.",
            lambda ns: ns == 0,
        ),
        # Session 646: session-count fixtures.
        (
            "sessions-completed-stale",
            "### Sessions Completed\n       613 sessions",
            # 613 vs any plausible current value (≥646) is far outside lag 2
            lambda ns: ns >= 1,
        ),
        (
            "sessions-completed-fresh-lag1",
            f"### Sessions Completed\n       "
            f"{_live_or(2, live_session_number) - 1} sessions",
            lambda ns: ns == 0,
        ),
        # ── Session 789 fixtures ──────────────────────────────────────────────
        # Each pins one of the drifts the s789 audit found in the wild, using the
        # exact wording that was live at the time.
        (
            "integrity-standalone-stale",
            "PhysProof uses an automated integrity system: `make integrity` "
            "runs 24 standalone checks (22 reported dimensions).",
            lambda ns: ns >= 1,
        ),
        (
            "integrity-standalone-fresh-dynamic",
            f"`make integrity` runs "
            f"{_live_or(0, live_integrity_check_count)} standalone checks.",
            lambda ns: ns == 0,
        ),
        (
            # THE GUARD ON THE GUARD. The 22 reported dimensions are frozen to
            # integrity-summary.py's CHECKS list; "23" is retired branding that
            # keeps trying to come back. A future session raising 22 toward the
            # standalone count must fail here.
            "integrity-dimensions-frozen-23-must-fail",
            "Reference document for the integrity system (23 documented dimensions).",
            lambda ns: ns >= 1,
        ),
        (
            "integrity-dimensions-frozen-ok-dynamic",
            f"Reference document for the integrity system "
            f"({_live_or(22, live_integrity_dimension_count)} documented dimensions).",
            lambda ns: ns == 0,
        ),
        (
            # The lookahead must not fire on unrelated "N standalone <noun>".
            "integrity-standalone-decoy",
            "The guide ships 18 standalone pages of reference material.",
            lambda ns: ns == 0,
        ),
        (
            "dashboard-nodes-stale",
            "| Dashboard nodes | 253 (across phases 0-11) |",
            lambda ns: ns >= 1,
        ),
        (
            "dashboard-nodes-fresh-dynamic",
            f"| Dashboard nodes | {_live_or(0, live_dashboard_nodes)} (across phases 0-11) |",
            lambda ns: ns == 0,
        ),
        (
            "heartbeats-stale",
            "| Heartbeats ([`heartbeats.md`](heartbeats.md)) | 287 |",
            lambda ns: ns >= 1,
        ),
        (
            "heartbeats-fresh-dynamic",
            f"| Heartbeats ([`heartbeats.md`](heartbeats.md)) | "
            f"{_live_or(0, live_heartbeat_count)} |",
            lambda ns: ns == 0,
        ),
        (
            # The pragma must suppress a real finding, and only on its own line.
            "freshness-ok-pragma-suppresses",
            "`make integrity` runs 24 standalone checks. "
            "<!-- freshness-ok: historical citation, s789 audit -->",
            lambda ns: ns == 0,
        ),
        (
            "freshness-ok-pragma-is-line-scoped",
            "<!-- freshness-ok: this reason covers THIS line only -->\n"
            "`make integrity` runs 24 standalone checks.",
            lambda ns: ns >= 1,
        ),
    ]


def _run_self_test() -> int:
    fixtures = self_test_fixtures()
    failures: list[str] = []
    for name, content, assertion in fixtures:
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
    print(f"SELF-TEST: {len(fixtures)} fixtures PASS")
    return 0


def self_test() -> int:
    """Exercise real loaders and rules against disposable, deterministic evidence."""
    global ROOT
    original_root = ROOT
    # Keep the independent source contract from the original self-test:
    # reported integrity dimensions are deliberately fixed at 22. A standalone
    # script copy can test its algorithms without the rest of the repository.
    if (ROOT / "scripts/integrity-summary.py").exists() and live_integrity_dimension_count() != 22:
        print("SELF-TEST FAILURES: integrity source must retain 22 reported dimensions")
        return 2
    with tempfile.TemporaryDirectory(prefix="doc-freshness-selftest-") as tmp:
        ROOT = Path(tmp)
        try:
            (ROOT / "data").mkdir()
            (ROOT / "scripts").mkdir()
            evidence = {
                "data/experiment-benchmark.json": {"stats": {"total_experiments": 321, "total_files": 72}},
                ".axiom-stratification.json": {"stats": {"total_axioms": 100, "nodes_total": 700,
                    "by_level": {"2": 4, "3": 8, "4": 12, "5": 16}, "avg_trust_level": 1.75}},
                "heartbeats.json": {"count": 500},
            }
            for name, data in evidence.items():
                (ROOT / name).write_text(json.dumps(data))
            (ROOT / ".session-number").write_text("900")
            (ROOT / "Makefile").write_text("INTEGRITY_CHECKS := " + " ".join(f"check-{i}" for i in range(37)) + "\n")
            (ROOT / "scripts/integrity-summary.py").write_text("CHECKS = [\n" + "    ('fixture',),\n" * 22 + "]\n")
            return _run_self_test()
        finally:
            ROOT = original_root


def main(argv: list[str]) -> int:
    if "--self-test" in argv:
        return self_test()
    args = [a for a in argv[1:] if not a.startswith("-")]
    if not args:
        # Default scan: all always-loaded docs + README. Follows the
        # "mandatory-load" list from CLAUDE.md §Reference Documents.
        # The four operating manuals (split out of CLAUDE.md in s498) are
        # loaded at every session start, so they belong here too — added
        # s579 after an audit found OPERATIONS.md carrying a stale snapshot
        # (done 803 vs live 811, axioms 123 vs 122, a self-contradictory
        # trust-avg "≈1.86 exceeding the 2.20 target"). The manuals were
        # de-hardcoded to source-of-truth pointers; registering them here
        # guards against any future session re-introducing a frozen count.
        #
        # s789 widened the list twice over, after an audit found this checker
        # printing "All doc files pass" while README carried a 31%-wrong node
        # count and the dashboard quoted "199 experiments across 61 files"
        # against a live 231/66. Neither was a rule gap — the existing rules
        # matched those strings on the first try. The files were simply never
        # scanned. Two lessons encoded here:
        #   · The DASHBOARD is a doc. `client-app.js` and `glossary.js` are
        #     1.5 MB of hand-written prose and by far the most-read surface in
        #     the project; lint_file is read_text + regex, so format is
        #     irrelevant. This is where the worst drift lived, unguarded.
        #   · Reference-only docs rot hardest, precisely because nobody
        #     re-reads them. QUICKSTART was 40% wrong about the library size.
        # Deliberately absent: dashboard/src/lib/lean-refs.js (module-comment
        # prose, invites false positives) and anything under Papers/, whose
        # counts are pinned to snapshot c7d74337 and enforced separately by
        # scripts/paper-numbers.py --check.
        args = [
            "AGENTS.md",
            "CLAUDE.md",
            "docs/PROJECT-CONTEXT.md",
            "README.md",
            "ROADMAP.md",
            "AUTONOMY.md",
            "DIRECTIVES.md",
            "PROTOCOLS.md",
            "OPERATIONS.md",
            "CONTRIBUTING.md",
            "docs/ARCHITECTURE.md",
            "docs/SESSION-PROTOCOL.md",
            "docs/VALIDATION-AS-PROOF.md",
            "docs/STRATEGY.md",
            "docs/AUDIT-PROTOCOL.md",
            "docs/QUICKSTART.md",
            "docs/WITNESS-DEPTH.md",
            "docs/FRONTIER-RESEARCH.md",
            "docs/DASHBOARD-GUIDE.md",
            "docs/DASHBOARD-GLOSSARY.md",
            "docs/PITCHES.md",
            "docs/WORKFLOW-MAP.md",
            "docs/RIGOR-DETECTORS.md",
            "docs/BRIEFING-SYSTEM.md",
            "dashboard/src/html/client-app.js",
            "dashboard/src/html/glossary.js",
            "dashboard/src/lib/bundled-data.js",
        ]
    total = 0
    scanned = 0
    unverified = 0
    for path in args:
        if not Path(path).exists():
            print(f"skip: {path} not found")
            continue
        scanned += 1
        findings = lint_file(path)
        content = Path(path).read_text()
        lines = content.splitlines()
        unavailable = sorted({label for pattern, label, lookup, _ in CHECKS
                              if lookup() is None and any(
                                  not FRESHNESS_OK.search(lines[content.count("\n", 0, match.start())])
                                  for match in pattern.finditer(content))})
        if unavailable:
            unverified += 1
            print(f"{path}: UNVERIFIED numeric claims — source unavailable: " + "; ".join(unavailable))
        if findings:
            print(f"{path}:")
            for line_num, label, literal, claimed, live in findings:
                delta = float(live) - float(claimed)
                sign = "+" if delta > 0 else ""
                # Float deltas (trust-avg) want decimals; int deltas don't.
                if isinstance(claimed, float) or isinstance(live, float):
                    delta_str = f"{sign}{delta:.2f}"
                else:
                    delta_str = f"{sign}{int(delta)}"
                print(
                    f"  line {line_num}: {label}"
                )
                print(
                    f"    claimed {claimed}, live {live} ({delta_str}) — "
                    f"literal: {literal!r}"
                )
            total += len(findings)
        elif not unavailable:
            print(f"{path}: fresh")
    # Denominator assertion ({scanned: N} pattern, 2026-08-06 audit): this
    # guard used to print "All doc files pass" and exit 0 after scanning ZERO
    # files when run from the wrong cwd — a green light with no denominator.
    # A zero-file scan is a broken scan, never a pass.
    print(f"\n{{scanned: {scanned}}} of {len(args)} listed doc files")
    if scanned == 0:
        print(
            "FAIL: zero files scanned — wrong cwd or every listed path "
            "missing; a scan with an empty denominator proves nothing"
        )
        return 2
    if total > 0:
        print(
            f"\n{total} numeric-drift finding(s) — review each "
            "and refresh against the live source (see session 296)"
        )
        return 1
    if unverified:
        print(f"No detected drift; {unverified} doc file(s) remain UNVERIFIED (advisory).")
    else:
        print("All doc files pass numeric-freshness check")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
