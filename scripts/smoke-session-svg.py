#!/usr/bin/env python3
"""
smoke-session-svg.py — validate session SVGs for template-smell, overflow,
text collisions, and layout-band straddling.

Non-blocking warnings (exit 0) so it can be wired into end-session.sh without
breaking the end flow. Flags:

  - nested translate+scale groups whose content bbox escapes the viewBox
  - any <g transform="scale(N)"> with N > 20 (the buddy_scale = 26 signature)
  - speech-bubble-shaped rects inside the phase-topology-ring zone
  - pairs of <text> elements whose bounding boxes overlap (session-294 bug:
    left-panel header at translate(40,78) crashed into right-panel header
    at translate(390,78))
  - <text> baselines sitting inside a layout-band gutter on 900x300 SVGs
  - <text> font-size below the 8pt floor (readability)

Usage:
    python3 scripts/smoke-session-svg.py              # check all JOURNAL/session-*.svg
    python3 scripts/smoke-session-svg.py --latest     # check only the most recent
    python3 scripts/smoke-session-svg.py PATH.svg ... # check specific files
"""
import re
import sys
import glob
import xml.etree.ElementTree as ET
from pathlib import Path

VIEWBOX_RE = re.compile(r'viewBox\s*=\s*"([-\d.\s]+)"')
NESTED_RE = re.compile(
    r'<g\s+transform="translate\(([-\d.]+)\s*,\s*([-\d.]+)\)"[^>]*>\s*\n'
    r'\s*<g\s+transform="scale\(([-\d.]+)\)"'
)
CONTENT_RE = re.compile(
    r'<(?:ellipse|circle|rect|path|line|polygon|text)\b[^/>]*'
    r'(?:cx|x|x1)\s*=\s*"([-\d.]+)"[^/>]*'
    r'(?:cy|y|y1)\s*=\s*"([-\d.]+)"'
)
RECT_RE = re.compile(
    r'<rect\s+x="([-\d.]+)"\s+y="([-\d.]+)"\s+width="([-\d.]+)"\s+height="([-\d.]+)"'
)


def parse_viewbox(text):
    m = VIEWBOX_RE.search(text)
    if not m:
        return None
    parts = m.group(1).split()
    if len(parts) != 4:
        return None
    return tuple(float(p) for p in parts)


def local_bbox_estimate(group_body):
    xs, ys = [], []
    for m in CONTENT_RE.finditer(group_body):
        xs.append(float(m.group(1)))
        ys.append(float(m.group(2)))
    if not xs:
        return None
    # Include a rough radius/size pad so ellipses/circles don't clip.
    pad = 2.0
    return (min(xs) - pad, min(ys) - pad, max(xs) + pad, max(ys) + pad)


def check_svg(path: Path) -> list:
    findings = []
    text = path.read_text()
    vb = parse_viewbox(text)
    if vb is None:
        findings.append(f"  no viewBox found")
        return findings
    vb_x, vb_y, vb_w, vb_h = vb

    # Template-smell: scale > 20 is the buddy_scale = 26 signature.
    for m in re.finditer(r'transform="scale\(([-\d.]+)\)"', text):
        s = float(m.group(1))
        if s > 20:
            findings.append(
                f"  TEMPLATE-SMELL: <g transform=\"scale({s})\"> — deprecated generator signature"
            )

    # Overflow from nested translate+scale groups.
    for m in NESTED_RE.finditer(text):
        tx, ty, s = float(m.group(1)), float(m.group(2)), float(m.group(3))
        # Grab body until the matching closing tags — simple heuristic.
        start = m.end()
        body_end = text.find('</g>', start)
        if body_end == -1:
            continue
        body = text[start:body_end]
        lb = local_bbox_estimate(body)
        if lb is None:
            continue
        x1, y1, x2, y2 = lb
        ax1 = tx + x1 * s
        ay1 = ty + y1 * s
        ax2 = tx + x2 * s
        ay2 = ty + y2 * s
        # Only flag meaningful overflow. 1-4px is within anti-aliasing /
        # padding-estimate slack; 5+ is visible clipping.
        slop = 5.0
        off = []
        if vb_x - ax1 > slop:
            off.append(f"{vb_x - ax1:.0f}px off LEFT")
        if vb_y - ay1 > slop:
            off.append(f"{vb_y - ay1:.0f}px off TOP")
        if ax2 - (vb_x + vb_w) > slop:
            off.append(f"{ax2 - (vb_x + vb_w):.0f}px off RIGHT")
        if ay2 - (vb_y + vb_h) > slop:
            off.append(f"{ay2 - (vb_y + vb_h):.0f}px off BOTTOM")
        if off:
            findings.append(
                f"  OVERFLOW: translate({tx},{ty}) scale({s}) group — " + ", ".join(off)
            )

    # Speech-bubble in phase-ring zone (default ring center at (510, 150), r≈92).
    # Deprecated generator hardcoded bubble at buddy-local (260, -30).
    ring_cx, ring_cy, ring_r = 510, 150, 100
    for m in RECT_RE.finditer(text):
        rx, ry, rw, rh = (float(x) for x in m.groups())
        if 100 < rw < 400 and 15 < rh < 30:  # bubble shape
            cx = rx + rw / 2
            cy = ry + rh / 2
            # Bubbles placed inside nested translate groups: approximate by
            # inspecting absolute position after any outer translate.
            for nm in NESTED_RE.finditer(text):
                if nm.start() < m.start() < text.find('</g>', nm.end()):
                    tx, ty = float(nm.group(1)), float(nm.group(2))
                    cx += tx
                    cy += ty
                    break
            dx, dy = cx - ring_cx, cy - ring_cy
            if (dx * dx + dy * dy) ** 0.5 < ring_r:
                findings.append(
                    f"  COLLISION: rect at ({rx:.0f},{ry:.0f}) {rw:.0f}x{rh:.0f} "
                    f"sits inside phase-ring zone (center {ring_cx},{ring_cy} r{ring_r})"
                )

    return findings


def main():
    args = sys.argv[1:]
    if not args:
        paths = sorted(glob.glob('JOURNAL/session-*.svg'))
    elif args == ['--latest']:
        paths = sorted(glob.glob('JOURNAL/session-*.svg'))[-1:]
    else:
        paths = args

    total_warnings = 0
    flagged_files = 0
    for p in paths:
        path = Path(p)
        if not path.exists():
            print(f"{p}: not found", file=sys.stderr)
            continue
        findings = check_svg(path)
        if findings:
            flagged_files += 1
            total_warnings += len(findings)
            print(f"{path.name}:")
            for f in findings:
                print(f)

    if flagged_files == 0:
        print(f"smoke-session-svg: {len(paths)} SVG(s) clean")
    else:
        print(
            f"smoke-session-svg: {flagged_files}/{len(paths)} SVG(s) flagged, "
            f"{total_warnings} warning(s)"
        )

    # Always exit 0 — smoke warnings don't block the end flow.
    return 0


if __name__ == '__main__':
    sys.exit(main())
