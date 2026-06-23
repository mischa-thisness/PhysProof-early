#!/usr/bin/env python3
"""backfill-journal-plg.py — insert an honest '## In plain language' gloss into
existing journals that lack one.

Every session journal must carry a Plain-Language Gloss (docs/PLAIN-LANGUAGE-
PROTOCOL.md). New journals get it from the template / auto-generator; this script
backfills the historical corpus. It drafts the analogy from each journal's OWN
domain — the theorem names and .lean paths it mentions, classified via
svg_physics_common.pick_domain/principle_for — and rates it honestly LOW
(confidence 45, a 'breaks down where' clause naming that it is machine-drafted
and unreviewed). That is the honest move: a transparently low-confidence draft
is better than a missing section AND better than a fabricated high-confidence
one. High-traffic journals can be hand-upgraded later (raising the number).

Idempotent: skips journals that already have the section.

Usage:
  python3 scripts/backfill-journal-plg.py --dry-run            # report only
  python3 scripts/backfill-journal-plg.py --limit 3            # pilot 3 journals
  python3 scripts/backfill-journal-plg.py                      # backfill all
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
JOURNAL_DIR = ROOT / "JOURNAL"
sys.path.insert(0, str(Path(__file__).resolve().parent))
from svg_physics_common import pick_domain, principle_for  # noqa: E402

HEADING = "## In plain language"
# Anchors, in priority order, BEFORE which the section is inserted.
INSERT_BEFORE = [
    "## How this connects to the mass gap",
    "## How this connects",
    "## What should happen next",
    "## Open questions",
]
# Else, insert AFTER this section's body.
INSERT_AFTER = "## Formalization insights"

BACKTICK_RE = re.compile(r"`([^`]+)`")
LEANPATH_RE = re.compile(r"\b([A-Z][A-Za-z0-9]*(?:/[A-Z][A-Za-z0-9]*)+\.lean)\b")


def derive_domain_entry(text: str) -> dict:
    """Build a pseudo decl entry from the journal's own content for pick_domain."""
    decls = BACKTICK_RE.findall(text)
    paths = LEANPATH_RE.findall(text)
    decl_name = decls[0] if decls else ""
    # a short description = the Goal line if present
    mgoal = re.search(r"(?ims)^##\s*Goal\s*\n+(.+?)(?:\n##|\Z)", text)
    desc = (mgoal.group(1).strip().split("\n")[0][:200] if mgoal else "")
    hay = " ".join(decls[:8] + paths[:8])
    return {"decl_name": decl_name, "description": desc, "name": hay,
            "file": (paths[0] if paths else "")}


def build_section(text: str) -> str:
    entry = derive_domain_entry(text)
    domain = pick_domain(entry)
    principle = principle_for(domain, entry)
    return (
        HEADING + "\n"
        "In everyday terms: " + principle + ". "
        "(Auto-drafted from this journal’s " + domain + " content; a human "
        "pass refines the metaphor and raises the confidence.)\n\n"
        "Analogy confidence: 45/100\n"
        "Breaks down where: machine-drafted from this journal’s domain "
        "keywords — not yet reviewed for fidelity to the session’s "
        "specific result.\n"
    )


def insert_section(text: str, section: str) -> str:
    for anchor in INSERT_BEFORE:
        idx = text.find("\n" + anchor)
        if idx >= 0:
            return text[:idx + 1] + section + "\n" + text[idx + 1:]
    # else after Formalization insights body (next "## " after it)
    ai = text.find("\n" + INSERT_AFTER)
    if ai >= 0:
        nxt = text.find("\n## ", ai + 1)
        if nxt >= 0:
            return text[:nxt + 1] + section + "\n" + text[nxt + 1:]
    # else before the reference divider "---", else append
    div = text.find("\n---\n")
    if div >= 0:
        return text[:div + 1] + section + "\n" + text[div + 1:]
    return text.rstrip() + "\n\n" + section


def main(argv) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--limit", type=int, default=0, help="process at most N journals")
    args = ap.parse_args(argv)

    journals = sorted(JOURNAL_DIR.glob("session-*.md"))
    todo = [j for j in journals if HEADING.lower() not in j.read_text(errors="replace").lower()]
    if args.limit:
        todo = todo[:args.limit]

    done = 0
    for j in todo:
        text = j.read_text(errors="replace")
        section = build_section(text)
        if args.dry_run:
            domain = pick_domain(derive_domain_entry(text))
            print(f"  would backfill {j.name}  [domain: {domain}]")
            done += 1
            continue
        j.write_text(insert_section(text, section))
        done += 1

    verb = "would backfill" if args.dry_run else "backfilled"
    print(f"{verb} {done} journal(s); "
          f"{len(journals) - len([x for x in journals if HEADING.lower() in x.read_text(errors='replace').lower()])} still missing"
          if not args.dry_run else f"{verb} {done} journal(s) (dry-run)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
