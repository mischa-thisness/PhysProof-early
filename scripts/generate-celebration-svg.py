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
    """Build the (badge, kicker, primary, secondary, domain, …) content for a level.

    Every level carries `decl` (the per-theorem seed) and `difficulty`, which
    with the domain and the badge's tone set the strip's motif, and
    `principle`, the caption line from svg_physics_common.principle_for: the
    domain's textbook principle, a line naming the subject ("about the mass
    gap: …") when one of its keywords matches (`reflection` only in the qft
    and functional_integral domains) or the domain is `info`, or the
    no-summary fallback for the `frontier` domain and unknown domains.
    render_strip draws that line as the italic caption row at every level and
    viewport; the levels differ in kicker and secondary line. The --explain
    payload built in main() carries the name, locator, proof kind and
    difficulty, not the principle.
    """
    if entry:
        decl = entry.get("decl_name") or target
        desc = entry.get("description") or C.humanize(decl)
        ref = entry.get("reference") or ""
        diff = entry.get("difficulty") or (diff_hint or "")
        pk = entry.get("proof_kind") or ""
        filefull = entry.get("file") or ""
        fileb = C.basename(filefull)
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
        filefull = ""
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
    principle = C.principle_for(domain, entry or {"decl_name": decl, "description": desc})
    # Text ladder: decl name (headline) -> plain meaning (the .sorry-db
    # description, only when genuine) -> general principle -> linked locator.
    # data-lean-file on the footer drives the in-app source popup (openLeanFile).
    meaning = (entry or {}).get("description") or ""
    common = {"badge": badge, "domain": domain, "decl": decl, "meaning": meaning,
              "principle": principle, "difficulty": diff, "locator": loc,
              "lean_file": filefull, "lean_line": line}

    if level == "intuitive":
        kicker = (f"unblocks {nblock} result" + ("s" if nblock != 1 else "")) \
            if nblock else "what it means"
        return {**common, "kicker": kicker, "primary": decl,
                "secondary": loc or "Lean source"}
    if level == "grad":
        bits = [b for b in (loc, pk, diff) if b]
        return {**common, "kicker": "Lean", "primary": decl,
                "secondary": " · ".join(bits) or "Lean declaration"}
    # undergrad (default): symbolic identifier; footer links to the Lean source
    return {**common, "kicker": ((entry or {}).get("kind") or "result"),
            "primary": decl, "secondary": loc or (ref or "Lean source")}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("target")
    ap.add_argument("unblock", nargs="?", default=None)
    ap.add_argument("diff", nargs="?", default=None)
    ap.add_argument("--level", choices=C.LEVELS, default="undergrad")
    ap.add_argument("--viewport", choices=C.VIEWPORTS, default="desktop")
    ap.add_argument("--db", default=None)
    ap.add_argument("--explain", action="store_true")
    # --feature emits the taller 900x120 keystone strip (principle gets its own
    # row). Default is AUTO: on for a genuine keystone proof, off otherwise. Only
    # applies to the desktop viewport. --no-feature forces the standard 900x70.
    ap.add_argument("--feature", dest="feature", action="store_true", default=None)
    ap.add_argument("--no-feature", dest="feature", action="store_false")
    ap.add_argument("--allow-open", action="store_true",
                    help="Allow rendering a strip for an entry whose .sorry-db status is not done")
    args = ap.parse_args()

    db = C.load_db(args.db)
    entry = C.lookup_target(db, args.target)
    if entry and entry.get("status") != "done" and not args.allow_open:
        return 1
    content = _content_for(entry, args.target, args.level, args.unblock, args.diff)
    auto_feature = C.is_triumphant(entry) and C.is_keystone(entry)
    feature = (auto_feature if args.feature is None else args.feature) and args.viewport == "desktop"
    svg = C.render_strip(content, args.viewport, feature=feature)
    sys.stdout.write(svg)

    if args.explain:
        intu = _content_for(entry, args.target, "intuitive", args.unblock, args.diff)
        grad = _content_for(entry, args.target, "grad", args.unblock, args.diff)
        a = (intu["primary"] + " — " + intu["secondary"]).strip()
        b = (grad["primary"] + "  (" + grad["secondary"] + ")").strip()
        block = "\n[EXPLAIN]" + a + "||" + b + "[/EXPLAIN]"
        # The dashboard truncates an SVG-bearing event message at 4000 chars
        # (routes.js msgLimit). Append the reveal block only if the whole
        # message still fits — never let it clip the SVG itself.
        if len(svg) + len(block) <= 3960:
            sys.stdout.write(block)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
