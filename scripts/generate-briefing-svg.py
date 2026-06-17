#!/usr/bin/env python3
"""generate-briefing-svg.py — physics-bearing session-briefing strip.

Usage:
  python3 scripts/generate-briefing-svg.py SESSION_ID BUILD_LABEL TOTAL DONE READY STUCK PCT SCORE [opts]
    --level {intuitive,undergrad,grad}   (default: undergrad)
    --viewport {desktop,mobile}          (default: desktop)
    --priority PATH                      (default: ./.priority-ranking.json)
    --db PATH                            (default: ./.sorry-db)
  Outputs one SVG (well under the 4 KB cap) to stdout.

Replaces the old count-keyed abstract metaphors (terrain/ocean/…). This version
LEADS with the mathematics about to be attacked — the #1 frontier target from
`.priority-ranking.json`, cross-referenced into `.sorry-db` for its plain meaning,
textbook anchor, and locator — and DEMOTES the session-state counts to a short
status clause. When no target is a genuine frontier (frontier_count == 0), it
falls back to the highest-score standing gap and says so honestly.
See docs/SVG-PROTOCOL.md § Generated strip SVGs.
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import svg_physics_common as C  # noqa: E402


def _content_for(level, sess, build_label, pct, target, entry, is_frontier):
    decl = (target or {}).get("name") or "the standing frontier"
    filefull = (target or {}).get("file") or (entry or {}).get("file") or ""
    fileb = C.basename(filefull)
    line = (target or {}).get("line") or (entry or {}).get("line")
    diff = (target or {}).get("difficulty") or (entry or {}).get("difficulty") or ""
    verdict = (target or {}).get("triage_verdict") or ""
    desc = (entry or {}).get("description") or (C.humanize(decl) if target else "no fresh frontier tonight")
    ref = (entry or {}).get("reference") or ""
    domain = C.pick_domain(entry or {"decl_name": decl, "file": (target or {}).get("file", "")})

    # A frontier is OPEN, not proved — its badge tone is "open", so the strip
    # composer renders a neutral ambient motif (never a "resolving/settled"
    # animation). The principle still teaches what the open subject is about.
    label = "FRONTIER" if is_frontier else "NEXT GAP"
    badge = (label, "open")
    status = f"build {build_label} · {pct}% proved"
    loc = fileb + ((":" + str(line)) if (fileb and line) else "")
    principle = C.principle_for(domain, entry or {"decl_name": decl, "description": desc})
    meaning = (entry or {}).get("description") or ""
    common = {"badge": badge, "domain": domain, "decl": decl, "meaning": meaning,
              "principle": principle, "difficulty": diff, "locator": loc,
              "lean_file": filefull, "lean_line": line}

    if level == "intuitive":
        return {**common, "kicker": f"session {sess} · {status}",
                "primary": desc, "secondary": loc or status}
    if level == "grad":
        bits = [b for b in (loc, diff, verdict) if b and b != "UNKNOWN"]
        return {**common, "kicker": f"session {sess}",
                "primary": decl, "secondary": (" · ".join(bits) or status)}
    # undergrad
    return {**common, "kicker": f"session {sess} · {status}",
            "primary": decl, "secondary": loc or status}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("session_id")
    ap.add_argument("build_label", nargs="?", default="green")
    ap.add_argument("total", nargs="?", default="0")
    ap.add_argument("done", nargs="?", default="0")
    ap.add_argument("ready", nargs="?", default="0")
    ap.add_argument("stuck", nargs="?", default="0")
    ap.add_argument("pct", nargs="?", default="0")
    ap.add_argument("score", nargs="?", default="0")
    ap.add_argument("--level", choices=C.LEVELS, default="undergrad")
    ap.add_argument("--viewport", choices=C.VIEWPORTS, default="desktop")
    ap.add_argument("--priority", default=None)
    ap.add_argument("--db", default=None)
    args = ap.parse_args()

    prio = C.load_priority(args.priority)
    target, is_frontier = C.top_frontier(prio)
    db = C.load_db(args.db)
    entry = C.lookup_target(db, (target or {}).get("name", "")) if target else None

    content = _content_for(args.level, args.session_id, args.build_label,
                           args.pct, target, entry, is_frontier)
    sys.stdout.write(C.render_strip(content, args.viewport))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
