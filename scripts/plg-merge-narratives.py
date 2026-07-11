#!/usr/bin/env python3
"""plg-merge-narratives.py — merge parallel-authored glosses into .narratives-db.

Reads every <scratchpad>/plg-out/<idx>.json produced by the fan-out of authoring
agents and folds them into .narratives-db. Recomputes input_hash EXACTLY as
generate-narratives.py does (SHA-256 of full references-db refs + sorry summary,
first 16 hex) so a later `generate-narratives.py` run treats each entry as cached
and never regenerates it. Atomic write. Idempotent: existing entries are kept;
out-files overwrite their file's entry.

Usage: python3 scripts/plg-merge-narratives.py <scratchpad-dir>
"""
import hashlib
import json
import os
import sys
from datetime import datetime, timezone

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REFERENCES_DB = os.path.join(ROOT, ".references-db")
SORRY_DB = os.path.join(ROOT, ".sorry-db")
NARRATIVES_DB = os.path.join(ROOT, ".narratives-db")

scratch = sys.argv[1] if len(sys.argv) > 1 else "."
out_dir = os.path.join(scratch, "plg-out")


def sorry_summary_for_file(sorry_db, file_path):
    sorrys = sorry_db.get("sorrys", [])
    fs = [s for s in sorrys if s.get("file") == file_path]
    total = len(fs)
    done = sum(1 for s in fs if s.get("status") == "done")
    return {"total": total, "done": done, "open": total - done}


def compute_input_hash(file_refs, sorry_summary):
    payload = json.dumps({"refs": file_refs, "sorry": sorry_summary}, sort_keys=True)
    return hashlib.sha256(payload.encode()).hexdigest()[:16]


refs_db = json.load(open(REFERENCES_DB))["files"]
sorry_db = json.load(open(SORRY_DB)) if os.path.isfile(SORRY_DB) else {"sorrys": []}
try:
    db = json.load(open(NARRATIVES_DB))
except Exception:
    db = {"files": {}}
files = db.setdefault("files", {})

now = datetime.now(timezone.utc).isoformat()
merged = 0
skipped_no_plain = 0
errors = []

for name in sorted(os.listdir(out_dir)) if os.path.isdir(out_dir) else []:
    if not name.endswith(".json"):
        continue
    path = os.path.join(out_dir, name)
    try:
        g = json.load(open(path))
    except Exception as e:
        errors.append(f"{name}: unreadable ({e})")
        continue
    fpath = g.get("file")
    if not fpath:
        errors.append(f"{name}: missing 'file' field")
        continue
    if fpath not in refs_db:
        # Dashboard-node files with no reference citations are absent from
        # references-db (the generator's loop never sees them). They are still
        # valid PLG targets — the audit reads `plain` from narratives-db
        # directly — so accept them with an empty reference set for the hash.
        errors.append(f"{name}: '{fpath}' not in references-db (accepted; hash from empty refs)")
    plain = (g.get("plain") or "").strip()
    if not plain:
        skipped_no_plain += 1
        errors.append(f"{name}: empty plain — agent did not produce a gloss")
        continue

    conf = g.get("plain_confidence")
    try:
        conf = max(0, min(100, int(conf)))
    except (TypeError, ValueError):
        conf = None
    breaks = g.get("plain_breaks")
    if isinstance(breaks, str) and breaks.strip().lower() in ("none", "n/a", "-", ""):
        breaks = None

    full_refs = refs_db.get(fpath, {}).get("references", [])
    ihash = compute_input_hash(full_refs, sorry_summary_for_file(sorry_db, fpath))

    files[fpath] = {
        "narrative": (g.get("narrative") or "").strip(),
        "plain": plain,
        "plain_confidence": conf,
        "plain_breaks": breaks,
        "input_hash": ihash,
        "generated_at": g.get("generated_at") or now,
        "tokens_used": g.get("tokens_used", 0),
    }
    merged += 1

db["generated"] = now
db.setdefault("model", os.environ.get("PHYSPROOF_LLM_MODEL", "claude-fable-5"))

tmp = NARRATIVES_DB + ".tmp"
with open(tmp, "w") as fh:
    json.dump(db, fh, indent=2)
os.replace(tmp, NARRATIVES_DB)

with_plain = sum(1 for v in files.values() if v.get("plain"))
print(f"merged this run: {merged}")
print(f"skipped (no plain): {skipped_no_plain}")
print(f"total files in narratives-db: {len(files)}  | with plain: {with_plain}")
if errors:
    print(f"--- {len(errors)} note(s) ---")
    for e in errors[:25]:
        print("  ", e)
