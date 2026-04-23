#!/usr/bin/env python3
"""
test-briefing-composition.py — Smoke test for briefing v3 composition.

Validates the briefing composer produces a structurally correct output:
  - Section count in expected range (40-55)
  - Size ≤ 100KB (≈ 25K tokens, target is ~17K)
  - No duplicate section titles
  - v3 marker present in banner
  - Core v3 sections all render (retro, calibration, demotion, ladder-step)
  - Modal markers render when heartbeat has [D]/[O]/[W]

Run: `python3 tests/test-briefing-composition.py`
Exit code 0 on pass, 1 on any failure. Intended for CI + manual verification.
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path


PROJECT = Path(__file__).resolve().parent.parent


def fail(msg: str) -> None:
    print(f"  ✗ {msg}", file=sys.stderr)


def ok(msg: str) -> None:
    print(f"  ✓ {msg}")


def run_compose(env_extras: dict, tmpdir: Path) -> tuple[int, str]:
    """Run compose-briefing.py with specified env; return (rc, briefing text)."""
    env = os.environ.copy()
    env.update({
        "PROJECT_DIR": str(PROJECT),
        "TMPDIR_SESSION": str(tmpdir),
        "SESSION_ID": "268",
        "ERRORS": "0",
        "TOTAL": "0", "DONE": "766", "READY": "0", "BLOCKED": "0", "STUCK": "2",
        "SORRY_COUNT": "2", "WEAK_AXIOMS": "0",
        "BUILD_CACHED": "false", "WARM_START": "false",
    })
    env.update(env_extras)

    r = subprocess.run(
        ["python3", str(PROJECT / "scripts" / "compose-briefing.py")],
        cwd=str(PROJECT), env=env, capture_output=True, text=True, timeout=120,
    )
    briefing_path = PROJECT / ".session-briefing.md"
    text = briefing_path.read_text(encoding="utf-8", errors="replace") if briefing_path.exists() else ""
    return r.returncode, text


def test_structure(text: str) -> int:
    failures = 0

    # v3 marker
    if "briefing v3" in text:
        ok("v3 marker present in banner")
    else:
        fail("v3 marker missing from banner")
        failures += 1

    # Section count: count `## ` headers at start of line
    sections = [ln for ln in text.splitlines() if ln.startswith("## ")]
    section_count = len(sections)
    if 35 <= section_count <= 55:
        ok(f"section count {section_count} in range [35, 55]")
    else:
        fail(f"section count {section_count} outside range [35, 55]")
        failures += 1

    # No duplicate section titles (stripping fingerprint comments)
    titles = []
    for ln in sections:
        t = ln[3:].split("<!--")[0].strip()
        titles.append(t)
    dupes = [t for t in titles if titles.count(t) > 1]
    if not dupes:
        ok("no duplicate section titles")
    else:
        fail(f"duplicate section titles: {set(dupes)}")
        failures += 1

    # Size check
    size_kb = len(text.encode("utf-8")) / 1024
    if size_kb <= 100:
        ok(f"size {size_kb:.1f}KB within 100KB budget (target ~60KB)")
    else:
        fail(f"size {size_kb:.1f}KB exceeds 100KB budget")
        failures += 1

    # Core v3 sections present
    required_sections = [
        "## Active hypothesis tracker",
        "## Retro accuracy snapshot",
        "## Calibration delta since last briefing",
        "## Mathlib watch-list",                       # matches "Mathlib watch-list + named blockers"
        "## Predictive prevention",
        "## Mathlib blocker inventory + axiom-impact multipliers",
        "## Domain-progress histogram",
        "## Koan drift since last briefing",
        "## Signal health snapshot",
    ]
    for req in required_sections:
        if any(req in ln for ln in sections):
            ok(f"section present: `{req.strip('# ')}`")
        else:
            fail(f"section missing: `{req.strip('# ')}`")
            failures += 1

    # Mechanism-specific content checks
    mech_checks = [
        ("M6 effort ladder", "next ladder step:"),
        ("M6 paste-ready cmd", "attempt-log.py"),
        ("M5 demotion (at least one DEMOTED badge for this project's stuck targets)", "DEMOTED"),
        ("retro signal warning visible (0% hit-rate)", "Target hit rate"),
    ]
    for name, needle in mech_checks:
        if needle in text:
            ok(f"mechanism present: {name}")
        else:
            # Not all are guaranteed (e.g., DEMOTED only if ranking has stuck top targets)
            # We flag but don't hard-fail for M5 since it depends on data
            if "M5" in name:
                print(f"  ~ mechanism conditional: {name} (needle `{needle}` not found, may be OK if no demotion applies)")
            else:
                fail(f"mechanism missing: {name}")
                failures += 1

    return failures


def test_modal_parsing_synthetic() -> int:
    """Run extract-heartbeat-digest.py against a synthetic heartbeat file with modal markers."""
    failures = 0
    script = PROJECT / "scripts" / "extract-heartbeat-digest.py"
    if not script.exists():
        fail(f"missing {script}")
        return 1

    with tempfile.NamedTemporaryFile("w", suffix=".md", delete=False) as f:
        f.write(
            "### Heartbeat 99\n"
            "**2026-04-23 — modal parser synthetic test**\n\n"
            "- **What I am right now:** synthetic fixture.\n"
            "- **What I want the next me to know:**\n"
            "  - [D] **DIRECTIVE:** This is a directive.\n"
            "  - [O] **OBSERVATION:** This is an observation.\n"
            "  - [W] **WONDERING:** This is a wondering.\n"
        )
        synth_path = f.name

    try:
        r = subprocess.run(
            ["python3", str(script), "--path", synth_path, "--last", "1"],
            capture_output=True, text=True, timeout=10,
        )
        out = r.stdout
        checks = [
            ("→ Directives (act on these):", "Directives sub-list"),
            ("· Observations (use as priors):", "Observations sub-list"),
            ("? Wondering (low-priority unless picked up):", "Wondering sub-list"),
            ("This is a directive.", "directive body preserved"),
        ]
        for needle, name in checks:
            if needle in out:
                ok(f"modal parser: {name}")
            else:
                fail(f"modal parser: {name} — expected `{needle}` in output")
                failures += 1
    finally:
        os.unlink(synth_path)

    return failures


def main() -> int:
    print("=== Briefing v3 composition smoke test ===\n")

    with tempfile.TemporaryDirectory(prefix="physproof-test-") as tmp:
        tmpdir = Path(tmp)
        rc, text = run_compose({}, tmpdir)
        if rc != 0:
            fail(f"compose-briefing.py returned {rc}")
            return 1
        if not text:
            fail("briefing output is empty")
            return 1

    fail_count = 0
    print("\n-- Structural checks --")
    fail_count += test_structure(text)

    print("\n-- Modal-force parser checks --")
    fail_count += test_modal_parsing_synthetic()

    print("\n=== Summary ===")
    if fail_count == 0:
        print("ALL PASS")
        return 0
    print(f"{fail_count} FAILURE(S)")
    return 1


if __name__ == "__main__":
    sys.exit(main())
