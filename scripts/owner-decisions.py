#!/usr/bin/env python3
"""owner-decisions.py: one page of the recorded decisions that wait on the owner.

Read-only. It replays JOURNAL/continuity through the same report the briefing
uses (scripts/_session_continuity.build_report), keeps the decisions that are
still pending, and prints the ones whose text addresses the owner, oldest
first and numbered, so they can be answered by number.

"Addresses the owner" is a text match (see OWNER_PATTERN). It is a filter for
reading, not a judgement: --all lists every pending decision.

    python3 scripts/owner-decisions.py                 # the owner's page, Markdown on stdout
    python3 scripts/owner-decisions.py --all           # every pending decision
    python3 scripts/owner-decisions.py --write PATH    # also write the page to PATH

Nothing is recorded by this script. An answer becomes a followup record through
scripts/session-record.py (docs/SESSION-CONTINUITY.md, "Decisions and outcomes").
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path
from typing import Dict, Iterable, List

RESOLVED = {"answered", "resolved", "verified"}
# Words that mark a question as the owner's to answer.
OWNER_PATTERN = re.compile(
    r"\b(mischa(?:'s)?|the owner|owner'?s? (?:decision|call|approval|ruling|answer)|"
    r"user-only|level[- ]?[34]|needs? (?:the )?(?:owner|user)|awaits? (?:the )?(?:owner|user))\b",
    re.IGNORECASE,
)


def effective_status(decision: Dict) -> str:
    if decision.get("conflict"):
        return "conflict"
    return str(decision.get("effective_status", decision.get("status", "unknown")))


def is_pending(decision: Dict) -> bool:
    """Same rule as extract-carryforward.pending_decisions: only a supported
    affirmative disposition leaves the queue; a conflict stays in it."""
    return bool(decision.get("conflict")) or effective_status(decision) not in RESOLVED


def addresses_owner(decision: Dict) -> bool:
    return bool(OWNER_PATTERN.search(str(decision.get("text", ""))))


def sort_key(decision: Dict):
    session = str(decision.get("session_id", ""))
    digits = re.sub(r"\D", "", session)
    return (str(decision.get("recorded_at", "")), int(digits) if digits else 0,
            str(decision.get("decision_id") or decision.get("id") or ""))


def select(decisions: Iterable[Dict], include_all: bool = False) -> List[Dict]:
    pending = [d for d in decisions if is_pending(d)]
    chosen = pending if include_all else [d for d in pending if addresses_owner(d)]
    return sorted(chosen, key=sort_key)


def one_line(text: str, limit: int = 420) -> str:
    flat = " ".join(str(text).split())
    return flat if len(flat) <= limit else flat[: limit - 1].rstrip() + "…"


def render(decisions: List[Dict], include_all: bool, pending_total: int, generated: str) -> str:
    title = "Every pending decision" if include_all else "Decisions that wait on the owner"
    lines = [f"# {title}", ""]
    lines.append(
        f"Generated {generated} from `JOURNAL/continuity/`. {pending_total} recorded decisions are "
        f"pending; {len(decisions)} are listed here"
        + ("." if include_all else ", chosen because their text names the owner or an owner-level call.")
    )
    lines.append("")
    if not decisions:
        lines.append("Nothing is listed. That does not mean nothing is open: run with `--all`.")
        return "\n".join(lines) + "\n"
    lines.append("Answer by number, for example \"3 yes, 5 no\". An agent then records each answer as a followup.")
    lines.append("")
    for index, decision in enumerate(decisions, 1):
        ident = decision.get("decision_id") or decision.get("id") or "unknown-id"
        when = str(decision.get("recorded_at", ""))[:10] or "undated"
        status = effective_status(decision)
        lines.append(
            f"{index}. **{ident}** ({status}; session {decision.get('session_id', '?')}, {when}, "
            f"{decision.get('author', 'unknown author')})"
        )
        lines.append(f"   {one_line(decision.get('text', ''))}")
        evidence = [e.get("path") or e.get("url") for e in decision.get("evidence", []) or []
                    if isinstance(e, dict) and (e.get("path") or e.get("url"))]
        if evidence:
            lines.append("   Evidence: " + ", ".join(f"`{item}`" for item in evidence[:4]))
        lines.append("")
    return "\n".join(lines).rstrip() + "\n"


def load_report(root: Path) -> Dict:
    sys.path.insert(0, str(root / "scripts"))
    from _session_continuity import build_report  # type: ignore
    return build_report(root)


def main(argv: List[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--all", action="store_true", help="list every pending decision")
    parser.add_argument("--write", metavar="PATH", help="also write the page to PATH")
    parser.add_argument("--root", default=str(Path(__file__).resolve().parent.parent))
    parser.add_argument("--date", default="", help="date to print in the header (default: today, UTC)")
    args = parser.parse_args(argv)

    root = Path(args.root)
    try:
        report = load_report(root)
    except (ImportError, OSError, ValueError) as exc:
        print(f"owner-decisions: continuity records unavailable: {exc}", file=sys.stderr)
        return 2
    decisions = report.get("decisions", [])
    pending_total = sum(1 for d in decisions if is_pending(d))
    chosen = select(decisions, include_all=args.all)
    if args.date:
        generated = args.date
    else:
        from datetime import datetime, timezone
        generated = datetime.now(timezone.utc).strftime("%Y-%m-%d")
    page = render(chosen, args.all, pending_total, generated)
    sys.stdout.write(page)
    if args.write:
        Path(args.write).write_text(page, encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
