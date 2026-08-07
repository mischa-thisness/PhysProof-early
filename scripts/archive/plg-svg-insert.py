#!/usr/bin/env python3
"""plg-svg-insert.py — fold authored metaphor SVGs into Lean /- PLAIN -/ blocks.

Reads <scratchpad>/plg-svg/out/<idx>.json files produced by the SVG-authoring
fan-out (each: {idx, file, text, confidence, breaks, svg, rationale}) and inserts
a hand-authored-style `/- PLAIN ... <svg> -/` block into the corresponding Lean
file, at the project's convention point (after the /- @dashboard -/ and any
/- NARRATIVE -/ block, before the module docstring). scan-references.py then
lifts the block into .references-db as the node card's metaphor SVG.

DETERMINISTIC comment-safety is the gate (a /- PLAIN -/ block is a pure Lean
comment — it cannot break compilation UNLESS its body contains a nested `/-` or
a premature `-/`). Every field is checked for those substrings; the SVG must be a
single well-formed <svg ...>...</svg> with a viewBox; confidence in 0..100; a
breaks clause is required when confidence < 60 (the honesty valve,
docs/PLAIN-LANGUAGE-PROTOCOL.md). Idempotent: a file that already has a /- PLAIN
block is left untouched.

Usage:
  python3 scripts/plg-svg-insert.py <scratchpad-dir> [--dry-run]
"""
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
scratch = sys.argv[1] if len(sys.argv) > 1 else "."
DRY = "--dry-run" in sys.argv[2:]
out_dir = os.path.join(scratch, "plg-svg", "out")

SVG_RE = re.compile(r"\A<svg\b[\s\S]*</svg>\Z", re.I)
DASH_RE = re.compile(r"/- @dashboard\b")
NARR_RE = re.compile(r"/- NARRATIVE\b")
PLAIN_RE = re.compile(r"/- PLAIN\b")


def reject(reason):
    return (False, reason)


def validate(g):
    text = (g.get("text") or "").strip()
    svg = (g.get("svg") or "").strip()
    breaks = (g.get("breaks") or "").strip().replace("\n", " ").replace("\r", " ")
    conf = g.get("confidence")
    if not text:
        return reject("empty text")
    if not isinstance(conf, int) or not (0 <= conf <= 100):
        return reject(f"bad confidence {conf!r}")
    if not svg:
        return reject("empty svg")
    if not SVG_RE.match(svg):
        return reject("svg not a single well-formed <svg>...</svg>")
    if "viewBox" not in svg:
        return reject("svg missing viewBox")
    # Comment-safety: no nested open / premature close anywhere in the body.
    for field, val in (("text", text), ("svg", svg), ("breaks", breaks)):
        if "-/" in val:
            return reject(f"{field} contains '-/' (would close the comment early)")
        if "/-" in val:
            return reject(f"{field} contains '/-' (would open a nested comment)")
    # text must not smuggle its own confidence:/breaks: field lines or an <svg
    for line in text.splitlines():
        if re.match(r"(?i)^\s*(confidence|breaks)\s*:", line):
            return reject("text contains a stray confidence:/breaks: line")
    if "<svg" in text.lower():
        return reject("text contains an <svg (svg belongs in the svg field)")
    if conf < 60 and not breaks:
        return reject("confidence < 60 requires a breaks clause (honesty valve)")
    return (True, {"text": text, "svg": svg, "breaks": breaks, "conf": conf})


def build_block(v):
    lines = ["/- PLAIN", v["text"], f"confidence: {v['conf']}"]
    if v["breaks"]:
        lines.append(f"breaks: {v['breaks']}")
    lines.append(v["svg"])
    lines.append("-/")
    return "\n".join(lines)


def first_block_end(content, start):
    """Index just past the first `-/` at or after `start` (comment blocks don't
    nest in these top-of-file metadata blocks)."""
    i = content.find("-/", start)
    return None if i < 0 else i + 2


def insert_point(content):
    """Char index to insert the PLAIN block at: after @dashboard (+ NARRATIVE)."""
    md = DASH_RE.search(content)
    if not md:
        return 0  # no metadata block — top of file is safe (pure comment)
    pos = first_block_end(content, md.start())
    if pos is None:
        return 0
    # If a NARRATIVE block immediately follows (only whitespace between), skip it.
    mn = NARR_RE.search(content, pos)
    if mn and content[pos:mn.start()].strip() == "":
        npos = first_block_end(content, mn.start())
        if npos is not None:
            pos = npos
    return pos


def main():
    if not os.path.isdir(out_dir):
        print(f"no out dir: {out_dir}")
        return 1
    inserted = skipped = rejected = missing = 0
    rej_rows, ins_rows = [], []
    for name in sorted(os.listdir(out_dir), key=lambda s: int(re.sub(r"\D", "", s) or -1)):
        if not name.endswith(".json"):
            continue
        g = json.load(open(os.path.join(out_dir, name)))
        f = g.get("file", "")
        path = os.path.join(ROOT, f)
        if not f or not os.path.isfile(path):
            missing += 1
            rej_rows.append((name, f, "file not found"))
            continue
        content = open(path, encoding="utf-8").read()
        if PLAIN_RE.search(content):
            skipped += 1
            continue  # idempotent — already has a PLAIN block
        ok, res = validate(g)
        if not ok:
            rejected += 1
            rej_rows.append((name, f, res))
            continue
        block = build_block(res)
        # belt-and-suspenders: the assembled block must close exactly once.
        body = block[len("/- PLAIN"):]
        if body.count("-/") != 1 or "/-" in body[:-2]:
            rejected += 1
            rej_rows.append((name, f, "assembled block fails comment-safety"))
            continue
        pos = insert_point(content)
        # land on the next line boundary after pos
        nl = content.find("\n", pos)
        at = (nl + 1) if nl >= 0 else len(content)
        new = content[:at] + "\n" + block + "\n" + content[at:]
        if not DRY:
            with open(path, "w", encoding="utf-8") as fh:
                fh.write(new)
        inserted += 1
        ins_rows.append((f, res["conf"]))

    tag = "[dry-run] " if DRY else ""
    print(f"{tag}inserted={inserted} skipped(existing)={skipped} "
          f"rejected={rejected} missing={missing}")
    if rej_rows:
        print("  rejected/missing:")
        for name, f, why in rej_rows[:40]:
            print(f"    {name} {f}: {why}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
