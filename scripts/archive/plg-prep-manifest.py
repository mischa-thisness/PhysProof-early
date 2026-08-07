#!/usr/bin/env python3
"""plg-prep-manifest.py — build the parallel-backfill work manifest.

Computes the set of node files in .references-db that do NOT yet carry a
plain-language gloss in .narratives-db, and emits a manifest of per-file
context (references + sorry summary) so a fan-out of agents can each author
one Plain-Language Gloss. Mirrors the inputs generate-narratives.py feeds the
serial claude-CLI loop, so the parallel path is cache-compatible.

Output: <scratchpad>/plg-work.json  (list of {idx, file, references, sorry, docstring})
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


def sorry_summary_for_file(sorry_db, file_path):
    sorrys = sorry_db.get("sorrys", [])
    fs = [s for s in sorrys if s.get("file") == file_path]
    total = len(fs)
    done = sum(1 for s in fs if s.get("status") == "done")
    return {"total": total, "done": done, "open": total - done}


def docstrings_for_file(sorry_db, file_path):
    sorrys = sorry_db.get("sorrys", [])
    fs = [s for s in sorrys if s.get("file") == file_path]
    seen, parts = set(), []
    for s in fs:
        for field in ("description", "body", "desc"):
            val = s.get(field, "")
            if val and val not in seen:
                seen.add(val)
                parts.append(val)
    return "\n".join(parts) if parts else "No documentation available"


refs_db = json.load(open(REFERENCES_DB))["files"]
sorry_db = json.load(open(SORRY_DB)) if os.path.isfile(SORRY_DB) else {"sorrys": []}
try:
    narr = json.load(open(NARRATIVES_DB))["files"]
except Exception:
    narr = {}

done = {f for f, v in narr.items() if v.get("plain")}
remaining = [f for f in sorted(refs_db) if f not in done]

manifest = []
for idx, f in enumerate(remaining):
    refs = refs_db[f].get("references", [])
    # Trim references to the fields an author needs (citation + what it backs).
    trimmed = [
        {"type": r.get("type"), "citation": r.get("citation"),
         "description": r.get("description")}
        for r in refs
    ]
    manifest.append({
        "idx": idx,
        "file": f,
        "references": trimmed,
        "sorry": sorry_summary_for_file(sorry_db, f),
        "docstring": docstrings_for_file(sorry_db, f),
    })

out_path = os.path.join(out_dir, "plg-work.json")
with open(out_path, "w") as fh:
    json.dump(manifest, fh, indent=2)

# Split into per-index input files so each agent reads only its own ~1 KB input
# (keeps the workflow args tiny and the agent context focused on one file).
in_dir = os.path.join(out_dir, "plg-in")
os.makedirs(in_dir, exist_ok=True)
for item in manifest:
    with open(os.path.join(in_dir, f"{item['idx']}.json"), "w") as fh:
        json.dump(item, fh, indent=2)

print(f"refs total:   {len(refs_db)}")
print(f"already done: {len(done)}")
print(f"remaining:    {len(remaining)}")
print(f"manifest ->   {out_path}")
print(f"per-index ->  {in_dir}/<idx>.json ({len(manifest)} files)")
