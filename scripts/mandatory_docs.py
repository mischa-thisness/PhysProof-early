#!/usr/bin/env python3
"""Single source of truth for the session documentation contract.

WHY THIS EXISTS
---------------
Before this module the mandate was defined in three places that disagreed:

  * `CLAUDE.md` § Reference Documents  — "all `docs/*.md`" + 4 root manuals
  * `scripts/compose-briefing.py`      — a hardcoded 15-name `always_load` set,
                                         everything else demoted to
                                         "reference-only (read when topical)"
  * `scripts/meta-orchestrator.py`     — a hand-written 6-doc list for agents

A contract with three definitions has none. Worse, the briefing's
always-load/reference-only split directly contradicted CLAUDE.md's "Files
under `docs/` are part of the session contract, not 'on demand'".

Measured before the fix (50 transcripts, 2026-07-24 -> 2026-08-11): median
0 of 36 mandated docs read per session; 19 of 25 sessions read zero. The one
gate that existed checked a flag file Claude created for itself. See
`scripts/verify-docs-read.py` for the replacement, which measures from the
session transcript -- a channel Claude does not author.

TWO TIERS, DECLARED RATHER THAN ACCIDENTAL
------------------------------------------
`session_tier()` is the full contract: every `docs/*.md` plus the four root
governance manuals. This is what CLAUDE.md says and what the briefing now
renders.

`agent_tier()` is deliberately narrower -- a parallel proof agent works one
target in a worktree and does not need the dashboard or papers docs. The
difference used to be an accident of two hand-maintained lists; here it is a
named subset with a stated reason. Changing either tier is AUTONOMY level 3
("add or remove a `docs/*.md` entry from the always-load list").

Globbed at call time, so a new `docs/*.md` is mandated the moment it lands --
no list to forget to update.

Usage:
    python3 scripts/mandatory_docs.py                # session tier, one path per line
    python3 scripts/mandatory_docs.py --tier agent
    python3 scripts/mandatory_docs.py --json         # with sizes + token estimates
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import List

PROJECT_ROOT = Path(__file__).resolve().parent.parent

# Repo-root governance files. Not documentation -- the collaboration contract.
# Read before anything under docs/.
ROOT_MANUALS: List[str] = [
    "AUTONOMY.md",
    "DIRECTIVES.md",
    "PROTOCOLS.md",
    "OPERATIONS.md",
]

# The narrower agent tier. A proof agent needs the honesty machinery and the
# Lean traps; it does not need dashboard, papers, or roadmap docs.
# `CLAUDE.md` is listed explicitly here because an agent prompt is not a
# session -- it does not inherit the project memory file automatically.
AGENT_TIER: List[str] = [
    "CLAUDE.md",
    "docs/EFFORT-PROTOCOL.md",
    "docs/PARALLEL-SESSIONS.md",
    "docs/GOTCHAS.md",
    "docs/AUDIT-PROTOCOL.md",
    "docs/AXIOM-DISCHARGE-PROTOCOL.md",
    "docs/SESSION-PROTOCOL.md",
]


def session_tier() -> List[str]:
    """The full contract: 4 root manuals + every docs/*.md, repo-relative."""
    out = [n for n in ROOT_MANUALS if (PROJECT_ROOT / n).is_file()]
    docs = PROJECT_ROOT / "docs"
    if docs.is_dir():
        out += [f"docs/{p.name}" for p in sorted(docs.glob("*.md"))]
    return out


def agent_tier() -> List[str]:
    """The declared narrower subset handed to parallel proof agents."""
    return [n for n in AGENT_TIER if (PROJECT_ROOT / n).is_file()]


def tier(name: str = "session") -> List[str]:
    return agent_tier() if name == "agent" else session_tier()


def resolve(rel: str) -> Path:
    return PROJECT_ROOT / rel


def describe(rel: str) -> dict:
    p = resolve(rel)
    try:
        size = p.stat().st_size
    except OSError:
        size = 0
    # Same chars/4 convention the rest of the tooling uses.
    return {"path": rel, "bytes": size, "est_tokens": size // 4}


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--tier", choices=["session", "agent"], default="session")
    ap.add_argument("--json", action="store_true")
    args = ap.parse_args()

    files = tier(args.tier)
    if args.json:
        rows = [describe(f) for f in files]
        print(json.dumps({
            "tier": args.tier,
            "count": len(rows),
            "total_bytes": sum(r["bytes"] for r in rows),
            "total_est_tokens": sum(r["est_tokens"] for r in rows),
            "files": rows,
        }, indent=2))
    else:
        for f in files:
            print(f)
    return 0


if __name__ == "__main__":
    sys.exit(main())
