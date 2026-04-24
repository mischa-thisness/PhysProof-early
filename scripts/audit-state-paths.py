#!/usr/bin/env python3
"""audit-state-paths.py — Enumerate hardcoded root-dotfile paths in scripts/
and dashboard/ source, so a migration to .state/{memory,audits,cache}/ can be
dry-run before any writes happen.

The session-308 structural audit proposed moving durable project-memory
files (.sorry-db, .strategy-index.json, .paradigm-data.json, etc.) from the
project root into .state/memory/. Before committing to that, we need to
know how many places in the code hardcode those paths.

This script outputs:
  - Per file: what root-dotfile paths it references
  - Totals by file: dashboard, scripts/, Makefile, .planning/, etc.
  - Per-dotfile: all the callers, grouped

Usage:
    python3 scripts/audit-state-paths.py                  # summary to stdout
    python3 scripts/audit-state-paths.py --out PATH       # markdown to file
    python3 scripts/audit-state-paths.py --json           # JSON

If migration is attempted, the returned list IS the rewrite surface.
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

# Root-dotfile paths to track. Order matches the plan's bucket assignment.
# Key: dotfile name; Value: target .state/ subdir.
DURABLE = {
    ".sorry-db": "memory",
    ".strategy-index.json": "memory",
    ".paradigm-data.json": "memory",
    ".references-db": "memory",
    ".narratives-db": "memory",
    ".papers-db": "memory",
    ".contagion-db": "memory",
    ".kernel-sorry-db": "memory",
    ".signature-registry": "memory",
    ".proof-metrics-db": "memory",
    ".axiom-dependency-matrix.json": "memory",
    ".axiom-stratification.json": "memory",
    ".play-retro.json": "memory",
}

EPHEMERAL_AUDITS = {
    ".emission-compliance.json": "audits",
    ".emission-analytics.json": "audits",
    ".statement-validation.json": "audits",
    ".unused-hypothesis-report.json": "audits",
    ".proof-kind-summary.json": "audits",
    ".axiom-discharge-report.json": "audits",
    ".conditional-form-report.json": "audits",
    ".exfalso-vacuous-report.json": "audits",
    ".triage-report.json": "audits",
    ".sketch-db.json": "audits",
    ".priority-ranking.json": "audits",
    ".contagion-heatmap.json": "audits",
    ".retrospective.json": "audits",
    ".mathlib-gaps.json": "audits",
    ".nolint-registry": "audits",
    ".proof-claims.json": "audits",
}

CACHE = {
    ".session-briefing.md": "cache",
    ".regime.json": "cache",
    ".auto-emit-state.json": "cache",
    ".last-build-output.target": "cache",
    ".effort-summary.json": "cache",
    ".calibration-delta.json": "cache",
    ".axiom-impact.json": "cache",
    ".daemon-registry.json": "cache",
    ".audit-cache.json": "cache",
    ".llm-narrative.stats.json": "cache",
    ".emit-stats-done": "cache",
    ".emit-stats": "cache",
    ".axiom-discharge-audit.md": "cache",
}

ALL_PATHS = {**DURABLE, **EPHEMERAL_AUDITS, **CACHE}


def find_references(dotfile: str) -> list[tuple[str, int, str]]:
    """grep for the dotfile name across code, return (path, lineno, line)."""
    # Search for the literal string
    try:
        result = subprocess.run(
            [
                "grep", "-rn", "-F", dotfile,
                "--include=*.py", "--include=*.sh", "--include=*.js",
                "--include=*.ts", "--include=Makefile", "--include=*.toml",
                "--exclude-dir=.git", "--exclude-dir=.lake",
                "--exclude-dir=node_modules", "--exclude-dir=__pycache__",
                "--exclude-dir=.wrangler", "--exclude-dir=.state",
                "--exclude-dir=Papers", "--exclude-dir=JOURNAL",
                str(PROJECT_ROOT),
            ],
            capture_output=True, text=True, timeout=90,
        )
    except Exception as e:
        print(f"WARN: grep for {dotfile} failed: {e}", file=sys.stderr)
        return []

    hits = []
    for line in result.stdout.splitlines():
        m = re.match(r"^([^:]+):(\d+):(.*)$", line)
        if not m:
            continue
        path_str, lineno_str, content = m.groups()
        # Skip dashboard/dist/ (built artifact)
        if "dashboard/dist/" in path_str:
            continue
        hits.append((path_str, int(lineno_str), content.strip()))
    return hits


def categorize_caller(path: str) -> str:
    """Return category for a caller path."""
    if "scripts/" in path:
        return "scripts"
    if path.endswith("Makefile"):
        return "Makefile"
    if "dashboard/src/" in path:
        return "dashboard"
    if ".planning/" in path:
        return "planning"
    if ".claude/" in path:
        return "claude"
    if "docs/" in path:
        return "docs"
    if path.endswith(".md"):
        return "docs"
    return "other"


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0].strip())
    ap.add_argument("--out", default=None, help="Markdown output path")
    ap.add_argument("--json", action="store_true", help="JSON output (stdout)")
    ap.add_argument("--json-out", default=None, help="JSON output to file")
    args = ap.parse_args()

    results: dict[str, list[dict]] = {}
    for dotfile in ALL_PATHS.keys():
        hits = find_references(dotfile)
        results[dotfile] = [
            {
                "path": h[0].replace(str(PROJECT_ROOT) + "/", ""),
                "line": h[1],
                "text": h[2][:140],
                "category": categorize_caller(h[0]),
            }
            for h in hits
        ]

    # Totals
    total_hits = sum(len(v) for v in results.values())
    per_category = defaultdict(int)
    per_bucket = defaultdict(int)
    for dotfile, hits in results.items():
        for h in hits:
            per_category[h["category"]] += 1
        per_bucket[ALL_PATHS[dotfile]] += len(hits)

    # Emit
    if args.json or args.json_out:
        output = {
            "total_references": total_hits,
            "per_category": dict(per_category),
            "per_bucket": dict(per_bucket),
            "per_file": results,
            "bucket_assignment": ALL_PATHS,
        }
        text = json.dumps(output, indent=2)
        if args.json_out:
            Path(args.json_out).write_text(text)
            print(f"Wrote JSON to {args.json_out}")
        else:
            print(text)
        return 0

    # Markdown output
    lines = [
        "# State-Path Migration Audit",
        "",
        f"Total hardcoded references to root-dotfile state: **{total_hits}**",
        "",
        "## Per-bucket references",
        "",
        "| Target bucket | Reference count |",
        "|---------------|----------------:|",
    ]
    for bucket in ["memory", "audits", "cache"]:
        lines.append(f"| `.state/{bucket}/` | {per_bucket.get(bucket, 0)} |")
    lines.append("")

    lines.append("## Per caller-category")
    lines.append("")
    lines.append("| Caller | Reference count |")
    lines.append("|--------|----------------:|")
    for cat in ["scripts", "Makefile", "dashboard", "planning", "claude", "docs", "other"]:
        if per_category.get(cat, 0) > 0:
            lines.append(f"| {cat} | {per_category[cat]} |")
    lines.append("")

    lines.append("## Per dotfile (top 20 by reference count)")
    lines.append("")
    sorted_files = sorted(results.items(), key=lambda kv: -len(kv[1]))
    for dotfile, hits in sorted_files[:20]:
        bucket = ALL_PATHS[dotfile]
        lines.append(f"### `{dotfile}` → `.state/{bucket}/{dotfile.lstrip('.')}`")
        lines.append(f"{len(hits)} references")
        lines.append("")
        if hits:
            for h in hits[:5]:
                lines.append(f"- `{h['path']}:{h['line']}` — {h['text'][:90]}")
            if len(hits) > 5:
                lines.append(f"- … and {len(hits) - 5} more")
        lines.append("")

    lines.append("## Migration assessment")
    lines.append("")
    if total_hits < 50:
        lines.append("**Low risk**: under 50 references. Safe to migrate in a single PR.")
    elif total_hits < 200:
        lines.append("**Medium risk**: 50-200 references. Split the migration — durable files first, then ephemeral.")
    else:
        lines.append("**High risk**: over 200 references. Migrate in stages; consider symlink compatibility shim.")

    md = "\n".join(lines)
    if args.out:
        Path(args.out).write_text(md)
        print(f"Wrote markdown to {args.out}")
    else:
        print(md)

    return 0


if __name__ == "__main__":
    sys.exit(main())
