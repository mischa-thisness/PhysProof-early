#!/usr/bin/env python3
"""plg-journal-manifest.py — work manifest for the journal PLG hand-upgrade.

The 619 session journals were machine-drafted with a conservative `Analogy
confidence: 45/100` and an "(Auto-drafted ... a human pass refines the metaphor
and raises the confidence.)" caveat. This enumerates those still at the
machine-draft confidence (<= THRESHOLD), most-recent-first, so a fan-out of
agents can each READ one journal and either honestly re-rate a good analogy or
rewrite a weak one. Each agent reads the real journal file itself.

Output: <out>/plg-journal-work.json + <out>/plg-journal-in/<idx>.json
"""
import glob, json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
out_dir = sys.argv[1] if len(sys.argv) > 1 else "."
THRESHOLD = int(sys.argv[2]) if len(sys.argv) > 2 else 45
os.makedirs(out_dir, exist_ok=True)

SEC = re.compile(r"## In plain language\s*\n(.*?)\nAnalogy confidence:\s*(\d+)\s*/\s*100", re.S)


def session_num(path):
    m = re.search(r"session-(\d+)\.md$", path)
    return int(m.group(1)) if m else -1


manifest = []
for j in sorted(glob.glob(os.path.join(ROOT, "JOURNAL/session-*.md")),
                key=session_num, reverse=True):
    t = open(j, encoding="utf-8", errors="replace").read()
    m = SEC.search(t)
    if not m:
        continue
    conf = int(m.group(2))
    if conf > THRESHOLD:
        continue  # already hand-upgraded
    rel = os.path.relpath(j, ROOT)
    manifest.append({
        "idx": len(manifest),
        "file": rel,
        "session": session_num(j),
        "current_analogy": m.group(1).strip(),
        "current_confidence": conf,
    })

with open(os.path.join(out_dir, "plg-journal-work.json"), "w") as fh:
    json.dump(manifest, fh, indent=2)
in_dir = os.path.join(out_dir, "plg-journal-in")
os.makedirs(in_dir, exist_ok=True)
for it in manifest:
    with open(os.path.join(in_dir, f"{it['idx']}.json"), "w") as fh:
        json.dump(it, fh, indent=2)
print(f"journals at conf <= {THRESHOLD} (most-recent-first): {len(manifest)}")
print(f"manifest -> {os.path.join(out_dir, 'plg-journal-work.json')}")
