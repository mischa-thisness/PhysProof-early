#!/usr/bin/env python3
"""ots-completion-check.py — OTS completion gate + final report (OTS-AUTO-5, s469).

Checks whether OPERATION TRANQUIL STALLMAN has reached H1 horizon
completion (all H1 deliverables done OR cancelled OR skipped). When
the gate trips, generates a final report (Markdown + JSON) summarising
what landed, what was skipped, what was deferred to H2, and how the
collaboration evolved over the horizon.

Usage:
    python3 scripts/ots-completion-check.py                 # check + report
    python3 scripts/ots-completion-check.py --check-only    # exit code only
    python3 scripts/ots-completion-check.py --out OUT.md    # report path

Exit codes:
    0 — H1 not yet complete (still pending deliverables remain)
    1 — H1 complete (gate tripped; report generated)
    2 — tracker file missing or malformed
"""
from __future__ import annotations

import argparse
import json
import sys
from collections import defaultdict
from datetime import datetime
from pathlib import Path

PROJECT_DIR = Path(__file__).resolve().parent.parent
TRACKER = PROJECT_DIR / ".operation-tranquil-stallman.json"
DEFAULT_REPORT = PROJECT_DIR / "reports" / "OTS-H1-final.md"


def load_tracker() -> dict:
    if not TRACKER.exists():
        print(f"  tracker not found: {TRACKER}", file=sys.stderr)
        sys.exit(2)
    try:
        return json.loads(TRACKER.read_text())
    except Exception as e:
        print(f"  tracker malformed: {e}", file=sys.stderr)
        sys.exit(2)


def is_terminal_status(status: str) -> bool:
    return status in ("complete", "completed", "cancelled", "skipped", "deferred")


def check_complete(tracker: dict, horizon: str = "H1") -> tuple[bool, dict]:
    deliverables = tracker.get("deliverables", [])
    h1 = [d for d in deliverables if d.get("horizon") == horizon]
    if not h1:
        return False, {"reason": f"no {horizon} deliverables found"}
    open_items = [d for d in h1 if not is_terminal_status(d.get("status", ""))]
    return len(open_items) == 0, {
        "horizon": horizon,
        "total": len(h1),
        "complete": sum(1 for d in h1 if d.get("status") in ("complete", "completed")),
        "cancelled": sum(1 for d in h1 if d.get("status") == "cancelled"),
        "skipped": sum(1 for d in h1 if d.get("status") == "skipped"),
        "deferred": sum(1 for d in h1 if d.get("status") == "deferred"),
        "open": len(open_items),
        "open_ids": [d.get("id") for d in open_items],
    }


def generate_report(tracker: dict, stats: dict, out_path: Path) -> None:
    horizon = stats["horizon"]
    deliverables = tracker.get("deliverables", [])
    h1 = [d for d in deliverables if d.get("horizon") == horizon]

    # Group by stream
    by_stream: dict[str, list] = defaultdict(list)
    for d in h1:
        by_stream[d.get("stream", "?")].append(d)

    # Compute session-completed distribution
    sessions_used = sorted({d.get("session_completed")
                            for d in h1
                            if d.get("session_completed")})
    first_session = sessions_used[0] if sessions_used else None
    last_session = sessions_used[-1] if sessions_used else None

    lines = []
    lines.append(f"# OPERATION TRANQUIL STALLMAN — Horizon {horizon} Final Report")
    lines.append("")
    lines.append(f"*Generated {datetime.now().isoformat(timespec='seconds')} "
                 f"by `scripts/ots-completion-check.py`.*")
    lines.append("")
    lines.append("## Summary")
    lines.append("")
    lines.append(f"- **Horizon:** {horizon} "
                 f"({tracker.get('horizons', {}).get(horizon, {}).get('label', '?')})")
    lines.append(f"- **Sessions span:** "
                 f"{first_session or '?'}–{last_session or '?'} "
                 f"({(last_session or 0) - (first_session or 0) + 1 if first_session else '?'} sessions)")
    lines.append(f"- **Total deliverables:** {stats['total']}")
    lines.append(f"- **Complete:** {stats['complete']}")
    lines.append(f"- **Cancelled:** {stats['cancelled']}")
    lines.append(f"- **Skipped:** {stats['skipped']}")
    lines.append(f"- **Deferred to next horizon:** {stats['deferred']}")
    lines.append(f"- **Still open at gate:** {stats['open']} "
                 f"{('(' + ', '.join(stats['open_ids']) + ')') if stats['open_ids'] else ''}")
    lines.append("")
    completion_pct = (stats["complete"] / stats["total"] * 100) if stats["total"] else 0
    lines.append(f"**Completion rate:** {completion_pct:.1f}% "
                 f"(complete / total; cancelled + skipped + deferred excluded from numerator).")
    lines.append("")

    # Per-stream breakdown
    lines.append("## By stream")
    lines.append("")
    lines.append("| Stream | Total | Complete | Other |")
    lines.append("|--------|-------|----------|-------|")
    for s in sorted(by_stream.keys()):
        items = by_stream[s]
        n_total = len(items)
        n_complete = sum(1 for d in items if d.get("status") in ("complete", "completed"))
        n_other = n_total - n_complete
        lines.append(f"| {s} | {n_total} | {n_complete} | {n_other} |")
    lines.append("")

    # Completed deliverables list
    lines.append("## Completed deliverables")
    lines.append("")
    completed = sorted([d for d in h1 if d.get("status") in ("complete", "completed")],
                       key=lambda d: (d.get("session_completed") or 9999, d.get("id", "")))
    for d in completed:
        lines.append(f"- **{d.get('id')}** (s{d.get('session_completed', '?')}) — {d.get('title', '')}")
    lines.append("")

    # Non-completed
    other = [d for d in h1 if d.get("status") not in ("complete", "completed")]
    if other:
        lines.append("## Non-complete (cancelled / skipped / deferred / open)")
        lines.append("")
        for d in other:
            note = d.get("note", "")
            lines.append(f"- **{d.get('id')}** [{d.get('status')}] — {d.get('title', '')}"
                         + (f"  *— {note}*" if note else ""))
        lines.append("")

    # Velocity
    if sessions_used:
        per_session = defaultdict(int)
        for d in h1:
            sc = d.get("session_completed")
            if sc and d.get("status") in ("complete", "completed"):
                per_session[sc] += 1
        lines.append("## Velocity (completions per session)")
        lines.append("")
        for s in sorted(per_session.keys()):
            bar = "█" * per_session[s]
            lines.append(f"- s{s}: {bar} ({per_session[s]})")
        lines.append("")

    lines.append("## Closing note")
    lines.append("")
    lines.append("This report is generated automatically by "
                 "`scripts/ots-completion-check.py`. To regenerate after a "
                 "tracker update, re-run:")
    lines.append("")
    lines.append("```")
    lines.append("python3 scripts/ots-completion-check.py --out " + str(out_path))
    lines.append("```")
    lines.append("")
    lines.append("See `docs/AUTONOMOUS-GOVERNANCE.md` for the operational "
                 "framing and `.operation-tranquil-stallman.json` for the "
                 "live tracker.")

    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text("\n".join(lines))


def main(argv):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--check-only", action="store_true",
                        help="exit code only; no report generated")
    parser.add_argument("--horizon", default="H1", help="horizon to check (default H1)")
    parser.add_argument("--out", default=str(DEFAULT_REPORT), help="report output path")
    parser.add_argument("--json", action="store_true",
                        help="print machine-readable JSON status")
    args = parser.parse_args(argv)

    tracker = load_tracker()
    complete, stats = check_complete(tracker, args.horizon)

    if args.json:
        print(json.dumps({"complete": complete, "stats": stats}, indent=2))
    else:
        glyph = "✓" if complete else "·"
        print(f"  ots-completion-check: {glyph} {args.horizon} "
              f"{stats['complete']}/{stats['total']} complete "
              f"({stats['open']} open)")

    if complete and not args.check_only:
        out_path = Path(args.out)
        generate_report(tracker, stats, out_path)
        print(f"  → final report: {out_path}")

    return 1 if complete else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
