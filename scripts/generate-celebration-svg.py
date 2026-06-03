#!/usr/bin/env python3
"""generate-celebration-svg.py — physics-bearing celebration strip for a proved theorem.

Usage:
  python3 scripts/generate-celebration-svg.py TARGET [UNBLOCK] [DIFF] [opts]
    --level {intuitive,undergrad,grad}   (default: undergrad)
    --viewport {desktop,mobile}          (default: desktop)
    --db PATH                            (default: ./.sorry-db)
    --explain                            append an [EXPLAIN]intuitive||grad[/EXPLAIN]
                                         block so the live feed's "?" reveals the
                                         other two levels (reuses existing UI)
  Outputs one SVG (well under the 4 KB event-message cap) to stdout.

Replaces the old abstract-fireworks generator (10 random styles, ~16-27 KB, which
the dashboard API truncated at 4000 bytes — so it rendered garbled). This version
names the ACTUAL theorem: its plain-language meaning, its symbolic identifier, its
Lean-precise locator — labelled by its `.sorry-db` proof_kind so a `specified` /
`vacuous` / `axiom_discharged` result is never dressed up as a clean proof.
See docs/SVG-PROTOCOL.md § Generated strip SVGs / § Honesty in SVGs.

The positional UNBLOCK / DIFF args are accepted for backward compatibility with
emit.sh but are superseded by the richer `.sorry-db` lookup when the target is found.
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import svg_physics_common as C  # noqa: E402


def _content_for(entry, target, level, unblock_hint, diff_hint):
    """Build the (badge, kicker, primary, secondary, domain) content for a level."""
    if entry:
        decl = entry.get("decl_name") or target
        desc = entry.get("description") or C.humanize(decl)
        ref = entry.get("reference") or ""
        diff = entry.get("difficulty") or (diff_hint or "")
        pk = entry.get("proof_kind") or ""
        fileb = C.basename(entry.get("file") or "")
        line = entry.get("line")
        blocks = entry.get("blocks") or []
        domain = C.pick_domain(entry)
        badge = C.honesty_badge(entry)
    else:
        decl = target
        desc = C.humanize(target)
        ref = ""
        diff = (diff_hint or "").lower() if diff_hint and diff_hint != "UNKNOWN" else ""
        pk = ""
        fileb = ""
        line = None
        try:
            blocks = [None] * int(unblock_hint) if unblock_hint else []
        except (TypeError, ValueError):
            blocks = []
        domain = "frontier"
        badge = ("RECORDED", "open")

    loc = fileb + ((":" + str(line)) if (fileb and line) else "")
    nblock = len([b for b in blocks if b is not None]) if blocks else 0

    if level == "intuitive":
        secondary = (f"unblocks {nblock} downstream result" + ("s" if nblock != 1 else "")) \
            if nblock else (domain + " result")
        return {"badge": badge, "kicker": "what it means", "primary": desc,
                "secondary": secondary, "domain": domain}
    if level == "grad":
        bits = [b for b in (loc, pk, diff) if b]
        return {"badge": badge, "kicker": "Lean", "primary": decl,
                "secondary": " · ".join(bits) or "Lean declaration", "domain": domain}
    # undergrad (default): symbolic identifier + textbook anchor
    return {"badge": badge, "kicker": ((entry or {}).get("kind") or "result"),
            "primary": decl, "secondary": ref or desc, "domain": domain}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("target")
    ap.add_argument("unblock", nargs="?", default=None)
    ap.add_argument("diff", nargs="?", default=None)
    ap.add_argument("--level", choices=C.LEVELS, default="undergrad")
    ap.add_argument("--viewport", choices=C.VIEWPORTS, default="desktop")
    ap.add_argument("--db", default=None)
    ap.add_argument("--explain", action="store_true")
    args = ap.parse_args()

    db = C.load_db(args.db)
    entry = C.lookup_target(db, args.target)
    content = _content_for(entry, args.target, args.level, args.unblock, args.diff)
    svg = C.render_strip(content, args.viewport)
    sys.stdout.write(svg)

    if args.explain:
        intu = _content_for(entry, args.target, "intuitive", args.unblock, args.diff)
        grad = _content_for(entry, args.target, "grad", args.unblock, args.diff)
        a = (intu["primary"] + " — " + intu["secondary"]).strip()
        b = (grad["primary"] + "  (" + grad["secondary"] + ")").strip()
        sys.stdout.write("\n[EXPLAIN]" + a + "||" + b + "[/EXPLAIN]")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
