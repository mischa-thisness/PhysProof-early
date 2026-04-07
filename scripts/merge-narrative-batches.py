#!/usr/bin/env python3
"""Merge narrative batch files (.narr-batch-N.json) into .narratives-db and .references-db

Both output files are ephemeral (gitignored). Canonical source is Lean /- NARRATIVE -/ and /- REFERENCES -/ blocks."""

import json
import os
import sys
from datetime import datetime, timezone

PROJECT_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def load_batch(path):
    """Load a batch JSON file, return dict or empty dict on error."""
    try:
        with open(path) as f:
            return json.load(f)
    except (json.JSONDecodeError, FileNotFoundError) as e:
        print(f"  WARNING: Failed to load {path}: {e}")
        return {}

def merge_all():
    # Load existing databases
    narr_path = os.path.join(PROJECT_ROOT, '.narratives-db')
    ref_path = os.path.join(PROJECT_ROOT, '.references-db')

    try:
        with open(narr_path) as f:
            narr_db = json.load(f)
    except FileNotFoundError:
        narr_db = {"generated": "", "model": "opus", "files": {}, "stats": {}}

    try:
        with open(ref_path) as f:
            ref_db = json.load(f)
    except FileNotFoundError:
        ref_db = {"generated": "", "files": {}}

    # Find and load all batch files
    batch_files = sorted([
        os.path.join(PROJECT_ROOT, f)
        for f in os.listdir(PROJECT_ROOT)
        if f.startswith('.narr-batch-') and f.endswith('.json')
    ])

    if not batch_files:
        print("No batch files found!")
        sys.exit(1)

    print(f"Found {len(batch_files)} batch files")
    total_files = 0
    total_refs_updated = 0

    for bf in batch_files:
        batch_name = os.path.basename(bf)
        data = load_batch(bf)
        print(f"  {batch_name}: {len(data)} entries")

        for file_path, entry in data.items():
            total_files += 1

            # Update narratives-db
            if file_path not in narr_db["files"]:
                narr_db["files"][file_path] = {}

            narr_entry = narr_db["files"][file_path]

            # Set structured narrative fields
            if "paragraph1" in entry and entry["paragraph1"]:
                narr_entry["paragraph1"] = entry["paragraph1"]
            if "paragraph2" in entry and entry["paragraph2"]:
                narr_entry["paragraph2"] = entry["paragraph2"]
            if "relevance" in entry and entry["relevance"]:
                narr_entry["relevance"] = entry["relevance"]

            # Keep legacy narrative field for backward compat (combine p1+p2)
            if "paragraph1" in entry and "paragraph2" in entry:
                narr_entry["narrative"] = entry["paragraph1"] + " " + entry["paragraph2"]

            narr_entry["generated_at"] = datetime.now(timezone.utc).isoformat()
            narr_entry["input_hash"] = ""  # Will be recomputed by generate-narratives.py

            # Update references-db
            if "references" in entry and entry["references"]:
                total_refs_updated += 1
                if file_path not in ref_db["files"]:
                    ref_db["files"][file_path] = {"references": []}
                ref_db["files"][file_path]["references"] = entry["references"]

    # Update timestamps
    now = datetime.now(timezone.utc).isoformat()
    narr_db["generated"] = now
    narr_db["model"] = "opus"
    narr_db["stats"] = {
        "files_with_narratives": len(narr_db["files"]),
        "files_generated": total_files,
        "files_cached": 0,
        "files_failed": 0,
        "total_tokens": 0,
        "estimated_cost_usd": 0
    }
    ref_db["generated"] = now

    # Write updated databases
    with open(narr_path, 'w') as f:
        json.dump(narr_db, f, indent=2, ensure_ascii=False)
    print(f"\nWrote {narr_path}: {len(narr_db['files'])} files")

    with open(ref_path, 'w') as f:
        json.dump(ref_db, f, indent=2, ensure_ascii=False)
    print(f"Wrote {ref_path}: {len(ref_db['files'])} files ({total_refs_updated} updated)")

    # Summary
    structured = sum(1 for v in narr_db["files"].values() if "paragraph1" in v)
    legacy_only = sum(1 for v in narr_db["files"].values() if "paragraph1" not in v and "narrative" in v)
    print(f"\nNarrative format: {structured} structured (p1+p2+relevance), {legacy_only} legacy-only")

if __name__ == "__main__":
    merge_all()
