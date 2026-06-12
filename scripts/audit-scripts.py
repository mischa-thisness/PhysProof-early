#!/usr/bin/env python3
"""audit-scripts.py — Enumerate scripts/ and classify each by how it's invoked.

Categories:
  WIRED_MAKE     — referenced from Makefile (primary user-facing entry)
  WIRED_SCRIPT   — referenced from another script in scripts/ or .claude/hooks/
  WIRED_LIFECYCLE — called by start-session.sh, end-session.sh, or session-loop.sh
  CLI_ONLY       — has __main__ / argparse CLI but no internal callers (intentional tool)
  LIBRARY        — imported as Python module by another script (-helper style)
  ORPHAN         — no callers found; removal candidate

Writes Markdown to stdout (or --out PATH). Also writes structured JSON to
.state/audits/current/script-inventory.json for dashboard / briefing
consumption.

Usage:
    python3 scripts/audit-scripts.py
    python3 scripts/audit-scripts.py --out script-inventory.md
    python3 scripts/audit-scripts.py --json-only
"""
from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
from collections import defaultdict
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
SCRIPTS_DIR = PROJECT_ROOT / "scripts"
MAKEFILE = PROJECT_ROOT / "Makefile"
LIFECYCLE_SCRIPTS = {"start-session.sh", "end-session.sh", "session-loop.sh"}
HOOK_DIR = PROJECT_ROOT / ".claude" / "hooks"

# Scripts whose CLI-only nature is intentional. Kept as an explicit allow-list
# so genuinely dead scripts still surface as ORPHAN.
CLI_ALLOWLIST = {
    "research-target.py",
    "attempt-log.py",
    "knowledge-query.py",
    "query-history.py",
    "effort-check.py",
    "prove.sh",
    "parallel-prove.sh",
    "watch-build.sh",
    "emit.sh",  # called by nearly every other script
    "lake-build.sh",  # called by nearly every other script
}


def enumerate_scripts() -> list[Path]:
    out = []
    for p in SCRIPTS_DIR.iterdir():
        if p.is_file() and p.suffix in {".py", ".sh"} and not p.name.startswith("."):
            out.append(p)
    return sorted(out)


def grep_repo(pattern: str, exclude: set[Path] | None = None) -> list[tuple[Path, int, str]] | None:
    """Return list of (file, lineno, line) hits for pattern, excluding given files.

    Returns None (NOT []) when grep failed or timed out — zero hits from a
    failed grep must not classify a live script as ORPHAN (removal candidate).
    """
    exclude = exclude or set()
    try:
        result = subprocess.run(
            [
                "grep", "-rn", "-F", pattern,
                "--include=*.py", "--include=*.sh", "--include=*.js",
                "--include=Makefile", "--include=*.toml",
                "--exclude-dir=.git", "--exclude-dir=.lake",
                "--exclude-dir=node_modules", "--exclude-dir=__pycache__",
                "--exclude-dir=.wrangler",
                str(PROJECT_ROOT),
            ],
            capture_output=True, text=True, timeout=60,
        )
        # grep: 0 = matches, 1 = no matches, ≥2 = error
        if result.returncode not in (0, 1):
            return None
    except Exception:
        return None
    hits = []
    for line in result.stdout.splitlines():
        # Format: path:lineno:content
        m = re.match(r"^([^:]+):(\d+):(.*)$", line)
        if not m:
            continue
        path_str, lineno_str, content = m.groups()
        path = Path(path_str)
        if path in exclude:
            continue
        hits.append((path, int(lineno_str), content.strip()))
    return hits


def classify(script: Path) -> tuple[str, list[str]]:
    """Return (category, evidence_lines)."""
    name = script.name
    stem = script.stem  # Python module name form
    evidence = []

    # Search for exact script filename (e.g., "foo.py")
    hits_name = grep_repo(name, exclude={script})
    if hits_name is None:
        # grep failed/timed out — do NOT mislabel as ORPHAN on zero evidence.
        return "UNKNOWN", ["grep failed or timed out — classification unreliable; re-run the audit"]
    # Search for Python-module-import form (e.g., "from foo" or "import foo")
    hits_import = []
    if script.suffix == ".py":
        py_stem = stem.replace("-", "_")
        # Only match "import <stem>" as a WORD — grep -w can do word boundary in ERE
        try:
            result = subprocess.run(
                ["grep", "-rn", "-E", rf"\bimport {re.escape(py_stem)}\b|\bfrom {re.escape(py_stem)} import",
                 "--include=*.py",
                 "--exclude-dir=.git", "--exclude-dir=.lake",
                 "--exclude-dir=node_modules", "--exclude-dir=__pycache__",
                 str(PROJECT_ROOT)],
                capture_output=True, text=True, timeout=30,
            )
            if result.returncode not in (0, 1):
                return "UNKNOWN", ["import grep failed — classification unreliable; re-run the audit"]
            for line in result.stdout.splitlines():
                m = re.match(r"^([^:]+):(\d+):(.*)$", line)
                if m:
                    hits_import.append((Path(m.group(1)), int(m.group(2)), m.group(3).strip()))
        except Exception:
            return "UNKNOWN", ["import grep failed or timed out — classification unreliable; re-run the audit"]

    all_hits = hits_name + hits_import

    # Filter: a hit is only a caller if it's NOT within this script and NOT in JOURNAL/ or Papers/
    real_hits = [
        h for h in all_hits
        if h[0].resolve() != script.resolve()
        and "JOURNAL/" not in str(h[0])
        and "Papers/" not in str(h[0])
        and ".planning/" not in str(h[0])  # .planning holds historical references
        and "docs/" not in str(h[0])  # docs also hold historical references
    ]

    # Categorize by where the callers live
    in_makefile = any(h[0].name == "Makefile" for h in real_hits)
    in_lifecycle = any(h[0].name in LIFECYCLE_SCRIPTS for h in real_hits)
    in_hooks = any(".claude/hooks" in str(h[0]) for h in real_hits)
    in_scripts = any(
        h[0].parent == SCRIPTS_DIR and h[0].name != script.name
        for h in real_hits
    )

    for path, lineno, content in real_hits[:5]:
        rel = path.relative_to(PROJECT_ROOT) if path.is_absolute() else path
        evidence.append(f"{rel}:{lineno}  {content[:100]}")

    if in_makefile:
        return "WIRED_MAKE", evidence
    if in_lifecycle:
        return "WIRED_LIFECYCLE", evidence
    if in_hooks:
        return "WIRED_HOOK", evidence
    if hits_import and not in_scripts:
        # Python module imported from somewhere
        return "LIBRARY", evidence
    if in_scripts:
        return "WIRED_SCRIPT", evidence
    if name in CLI_ALLOWLIST:
        return "CLI_ONLY", evidence
    # Has __main__ / argparse — probably intentional CLI
    try:
        body = script.read_text()
        if 'argparse' in body or "__main__" in body or script.suffix == ".sh":
            return "POSSIBLY_ORPHAN", evidence  # CLI-only but not in allowlist
    except Exception:
        pass
    return "ORPHAN", evidence


def render_markdown(rows: list[dict]) -> str:
    """Render classification as markdown."""
    by_cat = defaultdict(list)
    for r in rows:
        by_cat[r["category"]].append(r)

    order = [
        ("WIRED_MAKE", "Wired to Makefile"),
        ("WIRED_LIFECYCLE", "Wired to session lifecycle (start/end/loop)"),
        ("WIRED_HOOK", "Wired to .claude/hooks"),
        ("WIRED_SCRIPT", "Called from another script"),
        ("LIBRARY", "Imported as Python library"),
        ("CLI_ONLY", "CLI-only tool (explicit allow-list)"),
        ("POSSIBLY_ORPHAN", "Possibly orphaned (CLI but no caller found)"),
        ("ORPHAN", "Orphaned (removal candidate)"),
        ("UNKNOWN", "Unknown (grep failed — NOT a removal candidate; re-run the audit)"),
    ]

    lines = [
        "# Scripts Inventory",
        "",
        f"**{len(rows)} scripts** in `scripts/` — classified by caller analysis.",
        "",
        "## Category totals",
        "",
    ]
    lines.append("| Category | Count |")
    lines.append("|----------|------:|")
    for cat, label in order:
        count = len(by_cat.get(cat, []))
        lines.append(f"| {label} | {count} |")
    lines.append("")

    for cat, label in order:
        entries = by_cat.get(cat, [])
        if not entries:
            continue
        lines.append(f"## {label}")
        lines.append("")
        for r in sorted(entries, key=lambda x: x["script"]):
            lines.append(f"- **`{r['script']}`**")
            for ev in r["evidence"][:2]:
                lines.append(f"  - {ev}")
        lines.append("")

    lines.append("## Guidance")
    lines.append("")
    lines.append("- **Orphan** and **Possibly orphan** entries are the primary removal "
                 "candidates. Before deleting, grep the journal archive in case a "
                 "script was useful in a past session pattern.")
    lines.append("- **CLI-only allow-list** lives in `scripts/audit-scripts.py`; extend "
                 "it when a new intentional tool is added.")
    lines.append("- **Library** scripts must be callable as Python modules. If the "
                 "underscore/hyphen mismatch breaks import, rename to `_<name>.py`.")

    return "\n".join(lines)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0].strip())
    ap.add_argument("--out", default=None,
                    help="Markdown output path (default: stdout)")
    ap.add_argument("--json-only", action="store_true",
                    help="Only write JSON; no markdown")
    ap.add_argument("--json-path",
                    default=".state/audits/current/script-inventory.json",
                    help="JSON output path")
    args = ap.parse_args()

    scripts = enumerate_scripts()
    rows = []
    for s in scripts:
        cat, ev = classify(s)
        rows.append({
            "script": s.name,
            "category": cat,
            "evidence": ev,
        })

    # Write JSON
    json_path = PROJECT_ROOT / args.json_path
    json_path.parent.mkdir(parents=True, exist_ok=True)
    with json_path.open("w") as f:
        json.dump({"scripts": rows}, f, indent=2)

    if args.json_only:
        print(f"Wrote JSON to {json_path.relative_to(PROJECT_ROOT)}")
        return 0

    md = render_markdown(rows)
    if args.out:
        Path(args.out).write_text(md)
        print(f"Wrote markdown to {args.out}")
    else:
        print(md)

    return 0


if __name__ == "__main__":
    sys.exit(main())
