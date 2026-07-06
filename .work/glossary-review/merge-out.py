#!/usr/bin/env python3
"""Merge per-batch agent outputs (.work/glossary-review/out/<id>.json, each a
JSON array of {slug,explainer,svg}) into a single explainers.json keyed by slug.
Reports coverage against the 428 expected slugs (from batch-metas.json) and any
duplicate / unexpected / missing slugs or corrupt batch files."""
import json, glob, os

ROOT = "/home/mischa/projects/PhysProof"
OUT = f"{ROOT}/.work/glossary-review/out"
METAS = f"{ROOT}/.work/glossary-review/batch-metas.json"
DEST = f"{ROOT}/.work/glossary-review/explainers.json"

metas = json.load(open(METAS))
expected = {}
for m in metas:
    for s in m["slugs"]:
        expected[s] = m["id"]

merged = {}
bad_files, dupes, unexpected = [], [], []
seen_batches = set()
for path in sorted(glob.glob(f"{OUT}/*.json")):
    bid = os.path.basename(path)[:-5]
    seen_batches.add(bid)
    try:
        arr = json.load(open(path))
    except Exception as e:
        bad_files.append((bid, str(e))); continue
    if isinstance(arr, dict) and "entries" in arr:
        arr = arr["entries"]
    if not isinstance(arr, list):
        bad_files.append((bid, "not a list")); continue
    for e in arr:
        slug = e.get("slug")
        if not slug or "explainer" not in e or "svg" not in e:
            bad_files.append((bid, f"entry missing fields: {str(e)[:60]}")); continue
        if slug in merged:
            dupes.append(slug)
        if slug not in expected:
            unexpected.append(slug)
        merged[slug] = {"explainer": e["explainer"], "svg": e["svg"]}

missing = sorted(set(expected) - set(merged))
missing_batches = sorted(set(m["id"] for m in metas) - seen_batches)

json.dump(merged, open(DEST, "w"), indent=1)
print(f"merged {len(merged)} entries -> {DEST}")
print(f"  expected slugs: {len(expected)}")
print(f"  missing slugs ({len(missing)}): {missing if len(missing)<=40 else missing[:40]+['...']}")
print(f"  missing batch files ({len(missing_batches)}): {missing_batches}")
if dupes: print(f"  duplicate slugs ({len(dupes)}): {sorted(set(dupes))}")
if unexpected: print(f"  unexpected slugs ({len(unexpected)}): {sorted(set(unexpected))}")
if bad_files:
    print(f"  bad/corrupt batch files ({len(bad_files)}):")
    for b in bad_files: print(f"    {b}")
