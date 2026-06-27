#!/usr/bin/env python3
"""plg-svg-manifest.py — build the per-node metaphor-SVG backfill work manifest.

The Plain-Language Gloss (PLG) text backfill is DONE (s696): every node carries
an analogy. What remains is the per-node metaphor *SVG* — the hand-authored
`<svg>` inside a Lean `/- PLAIN -/` block, the ONLY honest source of the node
card's metaphor drawing (docs/PLAIN-LANGUAGE-PROTOCOL.md). This script enumerates
the node files that have analogy TEXT but no SVG, and emits per-index context so
a fan-out of authoring agents can each compose ONE bespoke metaphor SVG grounded
in the real Lean source + the existing analogy.

A file is "text-only" (needs an SVG) iff its effective Plain-Language Gloss — the
references-db Lean /- PLAIN -/ block if present, else the narratives-db `plain`
field — has text but no svg. Mirrors narrative-audit.effective_plain precedence.

Output:
  <out>/plg-svg-work.json      full manifest (list)
  <out>/plg-svg-in/<idx>.json  per-index context (each agent reads only its own)
"""
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REFERENCES_DB = os.path.join(ROOT, ".references-db")
SORRY_DB = os.path.join(ROOT, ".sorry-db")
NARRATIVES_DB = os.path.join(ROOT, ".narratives-db")

out_dir = sys.argv[1] if len(sys.argv) > 1 else "."
os.makedirs(out_dir, exist_ok=True)

refs_db = json.load(open(REFERENCES_DB)).get("files", {})
sorry_db = json.load(open(SORRY_DB)) if os.path.isfile(SORRY_DB) else {"nodes": []}
try:
    narr_db = json.load(open(NARRATIVES_DB)).get("files", {})
except Exception:
    narr_db = {}


def effective_plain(f):
    """(text, confidence, breaks, has_svg) with references-db(lean) precedence."""
    rp = refs_db.get(f, {}).get("plain")
    if isinstance(rp, dict) and rp.get("text"):
        return rp.get("text"), rp.get("confidence"), rp.get("breaks"), bool(rp.get("svg"))
    e = narr_db.get(f, {})
    if e.get("plain"):
        return e.get("plain"), e.get("plain_confidence"), e.get("plain_breaks"), False
    return None, None, None, False


def effective_narrative(f):
    n = narr_db.get(f, {}).get("narrative")
    if n:
        return n
    return refs_db.get(f, {}).get("narrative")


# Dedupe node files in sorry-db order; keep first node's metadata per file.
manifest = []
seen = set()
for n in sorry_db.get("nodes", []):
    f = n.get("file", "")
    if not f or f in seen:
        continue
    seen.add(f)
    text, conf, breaks, has_svg = effective_plain(f)
    if not text or has_svg:
        continue  # no gloss, or already carries an SVG — not our work
    manifest.append({
        "idx": len(manifest),
        "file": f,
        "node_id": n.get("id", ""),
        "label": n.get("label", ""),
        "phase": n.get("phase"),
        "desc": n.get("desc", ""),
        "relevance": n.get("relevance", ""),
        "plain_text": text,
        "plain_confidence": conf,
        "plain_breaks": breaks,
        "narrative": (effective_narrative(f) or "")[:1400],
    })

with open(os.path.join(out_dir, "plg-svg-work.json"), "w") as fh:
    json.dump(manifest, fh, indent=2)

in_dir = os.path.join(out_dir, "plg-svg-in")
os.makedirs(in_dir, exist_ok=True)
for item in manifest:
    with open(os.path.join(in_dir, f"{item['idx']}.json"), "w") as fh:
        json.dump(item, fh, indent=2)

print(f"text-only node files (need a metaphor SVG): {len(manifest)}")
print(f"manifest  -> {os.path.join(out_dir, 'plg-svg-work.json')}")
print(f"per-index -> {in_dir}/<idx>.json")
