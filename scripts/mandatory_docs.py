#!/usr/bin/env python3
"""Shared documentation contract: a small core plus task-specific manuals.

Approved by Mischa in s920 (2026-10-06). The previous all-docs rule is
superseded, not silently treated as satisfied. Unknown/missing documents
remain visible. Briefings, proof-agent prompts and transcript checks use
this module; the complete docs inventory remains available for audits.

Set PHYSPROOF_DOC_TOPICS=proof,lifecycle before startup/dispatch, or pass
--topic repeatedly. --path selects topics for intended repo-relative files.
Changing scope means reading the additional manuals before that work.
"""
from __future__ import annotations

import argparse
import json
import os
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
CORE = ["AGENTS.md", "DIRECTIVES.md", "AUTONOMY.md", "docs/SESSION-CONTINUITY.md"]
TOPICS = {
    "proof": ["PROTOCOLS.md", "docs/EFFORT-PROTOCOL.md", "docs/GOTCHAS.md",
              "docs/AUDIT-PROTOCOL.md", "docs/WITNESS-DEPTH.md", "docs/COORDINATION.md"],
    "architecture": ["docs/ARCHITECTURE.md", "docs/YANG-MILLS-CONSTRUCTION.md"],
    "axioms": ["docs/AXIOM-DISCHARGE-PROTOCOL.md", "docs/STATEMENT-REPAIRS.md"],
    "validation": ["docs/VALIDATION-AS-PROOF.md", "docs/RESEARCH-EXPERIMENTAL-BENCHMARKS.md"],
    "coordination": ["docs/COORDINATION.md"],
    "parallel": ["docs/PARALLEL-SESSIONS.md", "docs/COORDINATION.md"],
    "lifecycle": ["OPERATIONS.md", "docs/SESSION-PROTOCOL.md", "docs/LAND-CRITERIA.md",
                  "docs/NEXT-LOOP-INSTRUCTIONS.md", "docs/PLAIN-LANGUAGE-PROTOCOL.md",
                  "docs/COORDINATION.md"],
    "briefing": ["docs/BRIEFING-SYSTEM.md", "docs/DOCUMENTATION-CONTRACT.md"],
    "dashboard": ["OPERATIONS.md", "docs/DASHBOARD-GUIDE.md", "docs/SVG-PROTOCOL.md",
                  "docs/PLAIN-LANGUAGE-PROTOCOL.md", "docs/COORDINATION.md"],
    "governance": ["docs/AUTONOMOUS-GOVERNANCE.md"],
    "reproducibility": ["docs/REPRODUCIBILITY.md", ".state/README.md"],
    "papers": [".agents/skills/papers-index/SKILL.md", "docs/POST-PUBLICATION-PLAN.md",
               "docs/COORDINATION.md"],
}


def topics_for_paths(paths=()):
    """Conservative routing; explicit topics can add context for conceptual work."""
    selected = []
    for raw in paths:
        # Resolve dot components and symlinks before routing; otherwise
        # scripts/../Papers/foo.md silently selects the wrong contract.
        p = (PROJECT_ROOT / Path(raw)).resolve()
        try:
            rel = p.relative_to(PROJECT_ROOT.resolve()).as_posix()
        except ValueError as exc:
            raise ValueError(f"Documentation path is outside the project: {raw}") from exc
        if rel.startswith("PhysProof/") or rel.endswith(".lean"):
            selected += ["proof", "architecture"]
        if any(s in rel for s in ("/Axioms/", "HorizontalLift", "Osterwalder", "Reconstruction")):
            selected += ["axioms"]
        if rel.startswith("PhysProof/Validation/"):
            selected += ["validation"]
        if rel.startswith(("dashboard/", "tests/dashboard")):
            selected += ["dashboard"]
        if rel.startswith("Papers/"):
            selected += ["papers"]
        if rel.startswith("scripts/") or rel in ("Makefile", "OPERATIONS.md"):
            selected += ["lifecycle"]
        if rel in ("docs/COORDINATION.md", "docs/PARALLEL-SESSIONS.md",
                   "docs/SESSION-CONTINUITY.md", "AUTONOMY.md", "DIRECTIVES.md"):
            selected += ["coordination"]
        if any(s in rel for s in ("briefing", "mandatory_docs", "verify-docs-read", "meta-orchestrator")) or rel in ("AGENTS.md", "CLAUDE.md"):
            selected += ["briefing"]
        if rel.startswith(".build") or rel in ("lakefile.toml", "lake-manifest.json", "lean-toolchain"):
            selected += ["reproducibility"]
    return list(dict.fromkeys(selected))


def selected_topics(topics=None, paths=()):
    names = (os.environ.get("PHYSPROOF_DOC_TOPICS", "").split(",")
             if topics is None else list(topics))
    names = [n.strip() for n in names if n.strip()] + topics_for_paths(paths)
    unknown = set(names) - TOPICS.keys()
    if unknown:
        raise ValueError(f"Unknown documentation topics: {', '.join(sorted(unknown))}")
    return list(dict.fromkeys(names))


def tier(name="session", topics=None, paths=()):
    if name not in ("session", "agent"):
        raise ValueError(f"Unknown documentation tier: {name}")
    selected = selected_topics(topics, paths)
    if name == "agent":
        selected = list(dict.fromkeys(["proof", "parallel"] + selected))
    return list(dict.fromkeys(CORE + [p for t in selected for p in TOPICS[t]]))


def session_tier(topics=None, paths=()):
    return tier("session", topics, paths)


def agent_tier(topics=None, paths=()):
    return tier("agent", topics, paths)


def all_docs():
    """Full audit inventory; shrinking the reading core must not shrink audits."""
    return list(dict.fromkeys(CORE + ["CLAUDE.md", "PROTOCOLS.md", "OPERATIONS.md"] +
                              [p.relative_to(PROJECT_ROOT).as_posix()
                               for p in sorted((PROJECT_ROOT / "docs").glob("*.md"))]))


def resolve(rel):
    return PROJECT_ROOT / rel


def describe(rel):
    p = resolve(rel)
    size = p.stat().st_size if p.is_file() else 0
    return {"path": rel, "exists": p.is_file(), "bytes": size, "est_tokens": size // 4}


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--tier", choices=["session", "agent"], default="session")
    ap.add_argument("--topic", action="append", choices=TOPICS)
    ap.add_argument("--path", action="append", default=[])
    ap.add_argument("--all", action="store_true", help="full audit inventory")
    ap.add_argument("--json", action="store_true")
    args = ap.parse_args()
    try:
        topics = selected_topics(args.topic, args.path)
        files = all_docs() if args.all else tier(args.tier, topics, args.path)
    except ValueError as exc:
        ap.error(str(exc))
    rows = [describe(f) for f in files]
    if args.json:
        print(json.dumps({"tier": args.tier, "count": len(rows),
                          "topics": topics,
                          "total_bytes": sum(r["bytes"] for r in rows),
                          "total_est_tokens": sum(r["est_tokens"] for r in rows),
                          "files": rows}, indent=2))
    else:
        print("\n".join(files))
    return int(any(not r["exists"] for r in rows))


if __name__ == "__main__":
    raise SystemExit(main())
