#!/usr/bin/env python3
"""
apply-paper-links.py — Single-writer apply-script for the no_paper_link
remediation dispatch.

Reads the 5 agent-N-output.json files in `.work/papers-link-agents/`,
merges them, and inserts `  - Title | URL | paper` lines into each
target Lean file's `/- @dashboard -/` block — specifically just before
the `integrity:` line that closes the metadata section.

Single-writer-on-purpose: the dispatched agents emit JSON only so no
worktree merges, no race with the autonomous loop. This script is the
sole editor.

Output: prints per-file insertion summary; writes nothing else.

Usage:
  python3 scripts/apply-paper-links.py                  # apply all agent outputs
  python3 scripts/apply-paper-links.py --dry-run        # show what would change
  python3 scripts/apply-paper-links.py --agent 3        # one agent only
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
WORK_DIR = PROJECT_ROOT / ".work" / "papers-link-agents"

# The @dashboard block layout varies across files: some have links+integrity
# (compact_simple), some have links but no integrity (sym_map_descent), and
# Validation/*Test files have neither links nor integrity. The splice logic
# below handles all three.
INTEGRITY_RE = re.compile(r"^integrity:", re.MULTILINE)
LINKS_HDR_RE = re.compile(r"^links:\s*$", re.MULTILINE)
LINK_LINE_RE = re.compile(r"^  - (.+) \| (.+) \| (\S+)$", re.MULTILINE)
DASHBOARD_START = "/- @dashboard"


def load_agent_outputs(only_agent: int | None) -> dict[str, list[dict]]:
    """Returns {node_id: [paper, paper, ...]} merged across agents."""
    merged: dict[str, list[dict]] = {}
    for path in sorted(WORK_DIR.glob("agent-*-output.json")):
        if only_agent is not None:
            if f"agent-{only_agent}-" not in path.name:
                continue
        try:
            data = json.loads(path.read_text())
        except (OSError, json.JSONDecodeError) as e:
            print(f"  ! {path.name}: load failed ({e}) — skipping", file=sys.stderr)
            continue
        n_nodes = sum(1 for x in data if x.get("papers_to_add"))
        n_papers = sum(len(x.get("papers_to_add", [])) for x in data)
        print(f"  + {path.name}: {n_nodes} nodes with papers ({n_papers} total)")
        for entry in data:
            nid = entry.get("node_id")
            papers = entry.get("papers_to_add", [])
            if not nid or not papers:
                continue
            merged.setdefault(nid, []).extend(papers)
    return merged


def resolve_node_to_file(node_id: str) -> Path | None:
    """Map node_id → Lean file path via the `id:` line in the @dashboard
    block. Cheaper than loading .sorry-db (which the autonomous loop may be
    writing)."""
    # Use the audit JSON as a stable map — it's the input that defined the gap
    audit = json.loads((PROJECT_ROOT / ".papers-coverage-audit.json").read_text())
    for n in audit["nodes"]:
        if n["id"] == node_id:
            return PROJECT_ROOT / n["file"]
    return None


def existing_link_urls(text: str) -> set[str]:
    """URLs already in the @dashboard links: block, for dedup."""
    return {m.group(2).strip() for m in LINK_LINE_RE.finditer(text)}


def _build_lines(papers: list[dict], existing: set[str]
                 ) -> tuple[list[str], list[str], list[str]]:
    """Build link lines from papers, deduping against existing URLs.
    Returns (new_lines, added_titles, skip_reasons)."""
    new_lines: list[str] = []
    added: list[str] = []
    skipped: list[str] = []
    for p in papers:
        title = (p.get("title") or "").strip()
        url = (p.get("url") or "").strip()
        ptype = (p.get("type") or "paper").strip()
        if not title or not url:
            skipped.append(f"missing title/url: {p!r}")
            continue
        if url in existing:
            skipped.append(f"dup url: {url}")
            continue
        title = title.replace(" | ", " — ").replace("|", "/")
        new_lines.append(f"  - {title} | {url} | {ptype}")
        existing.add(url)
        added.append(title)
    return new_lines, added, skipped


def insert_paper_lines(text: str, papers: list[dict]
                       ) -> tuple[str, list[str], list[str]]:
    """Insert ` - title | url | paper` lines into the @dashboard metadata.

    Three layouts handled:
      A. links: + integrity: → append after last link line within links:
      B. links: + no integrity: → same (append after last link line)
      C. no links: → insert a `links:` section before integrity: (or before
         the closing `---` if integrity: is absent too)

    Returns (new_text, [added_titles], [skip_reasons]).
    """
    if not papers:
        return text, [], ["no papers"]

    # Locate @dashboard block bounds (line indices).
    # Two formats exist:
    #   A) `--- <body> -/`  — metadata closed by yaml-style `---` separator,
    #      body inside the same comment (compact_simple)
    #   B) `-/` — metadata-only comment closed by `-/`, body in a separate
    #      `/- ... -/` block below (ultimate_laptop)
    # End-of-metadata is whichever marker appears first.
    lines = text.split("\n")
    dash_start = next((i for i, ln in enumerate(lines)
                       if ln.strip() == DASHBOARD_START), None)
    if dash_start is None:
        return text, [], ["no @dashboard block"]
    dash_end = next(
        (i for i in range(dash_start + 1, len(lines))
         if lines[i].strip() in ("---", "-/")),
        None,
    )
    if dash_end is None:
        return text, [], ["no closing --- or -/ after @dashboard"]

    block_lines = lines[dash_start:dash_end]
    block_text = "\n".join(block_lines)
    existing = existing_link_urls(block_text)
    new_lines, added, skipped = _build_lines(papers, existing)
    if not new_lines:
        return text, added, skipped

    # Find links: header within block (line index relative to lines[])
    links_idx = next(
        (i for i in range(dash_start, dash_end)
         if lines[i].strip() == "links:"),
        None,
    )

    if links_idx is not None:
        # Cases A + B: find last contiguous `  - ...` line under links:
        insert_at = links_idx + 1
        while (insert_at < dash_end
               and lines[insert_at].startswith("  - ")
               and " | " in lines[insert_at]):
            insert_at += 1
        # insert BEFORE insert_at (i.e. after the last link line)
        new_block = lines[:insert_at] + new_lines + lines[insert_at:]
    else:
        # Case C: no links section — synthesize one.
        # Place it before integrity: if present, else before the closing ---
        integ_idx = next(
            (i for i in range(dash_start, dash_end)
             if lines[i].startswith("integrity:")),
            None,
        )
        insert_at = integ_idx if integ_idx is not None else dash_end
        new_block = lines[:insert_at] + ["links:"] + new_lines + lines[insert_at:]

    return "\n".join(new_block), added, skipped


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0].strip())
    ap.add_argument("--dry-run", action="store_true",
                    help="Print intended edits without writing files")
    ap.add_argument("--agent", type=int, default=None,
                    help="Apply only one agent's output (1-5)")
    args = ap.parse_args()

    if not WORK_DIR.exists():
        print(f"ERROR: {WORK_DIR} missing — agents haven't run yet?", file=sys.stderr)
        return 2

    print("Loading agent outputs:")
    merged = load_agent_outputs(args.agent)
    print(f"\nMerged: {len(merged)} nodes with new paper citations.\n")

    summary = {"files_edited": 0, "lines_added": 0,
               "files_skipped": 0, "papers_skipped": 0}
    per_file: list[str] = []

    for node_id in sorted(merged):
        papers = merged[node_id]
        lean = resolve_node_to_file(node_id)
        if not lean or not lean.exists():
            per_file.append(f"  ✗ {node_id:35} no Lean file found")
            summary["files_skipped"] += 1
            continue
        text = lean.read_text()
        new_text, added, skipped = insert_paper_lines(text, papers)
        if not added:
            per_file.append(
                f"  ✗ {node_id:35} no lines added"
                + (f" ({'; '.join(skipped)})" if skipped else "")
            )
            summary["files_skipped"] += 1
            summary["papers_skipped"] += len(skipped)
            continue
        if args.dry_run:
            per_file.append(f"  [dry] {node_id:35} would add {len(added)}: "
                            + ", ".join(t[:40] for t in added))
        else:
            lean.write_text(new_text)
            per_file.append(f"  ✓ {node_id:35} +{len(added)} "
                            f"({lean.relative_to(PROJECT_ROOT)})")
        summary["files_edited"] += 1
        summary["lines_added"] += len(added)
        summary["papers_skipped"] += len(skipped)

    print("\n".join(per_file))
    print(f"\nSummary: {summary['files_edited']} files edited, "
          f"{summary['lines_added']} paper lines added, "
          f"{summary['files_skipped']} skipped, "
          f"{summary['papers_skipped']} papers skipped (dup or invalid).")
    if args.dry_run:
        print("\n(dry-run — no files modified)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
