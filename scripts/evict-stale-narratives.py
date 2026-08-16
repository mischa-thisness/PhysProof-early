#!/usr/bin/env python3
"""evict-stale-narratives.py — evict narrative-cache entries whose inputs drifted.

Session 845, the hb-558 structural fix (executed under the s837 blanket
level-2 infrastructure authorization).

The mechanism this closes: an honest repair that CHANGES a file's sorry
count (s840 deleted a false axiom pair; Connection.lean went 1 → 3 open)
silently turns every cached prose narrative about that file into an
OVERCLAIMER — the prose still says the old, smaller count. The deploy
gate (`narrative-audit.py --gate`) then correctly blocks the NEXT deploy
on a stale claim nobody authored this session (the s844 incident, hb 558).

Fix: evict at the same close-out scan that records the sorry-count
change. This script recomputes each cached entry's `input_hash` exactly
the way `generate-narratives.py` does — by IMPORTING the generator's own
`compute_input_hash` / `sorry_summary_for_file`, so the eviction
criterion can never drift from the cache criterion — and drops every
entry whose inputs (references + sorry summary) no longer match. The
lifecycle re-mints evicted entries with true counts on the next
`make regenerate`; eviction costs zero tokens.

Also evicts ORPHANS: cached narratives for files no longer present in
`.references-db` (the generator would silently drop them on its next
real run, but the gate reads the cache before any real run happens).

Usage:
    python3 scripts/evict-stale-narratives.py            # evict, write back
    python3 scripts/evict-stale-narratives.py --dry-run  # report only
Exit 0 on success (including "nothing to evict"); 2 on bad arguments.
"""

import importlib.util
import json
import os
import sys

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
NARRATIVES_DB = ".narratives-db"

USAGE = __doc__.split("Usage:")[1] if "Usage:" in (__doc__ or "") else ""


def _fail_usage(msg):
    print(f"ERROR: {msg}", file=sys.stderr)
    print(f"Usage:{USAGE}", file=sys.stderr)
    sys.exit(2)


def load_generator():
    """Import generate-narratives.py as a module (dash in filename forces
    importlib). Import is side-effect-free: the generator keeps all work
    behind its `if __name__ == "__main__"` guard."""
    path = os.path.join(SCRIPT_DIR, "generate-narratives.py")
    spec = importlib.util.spec_from_file_location("generate_narratives", path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def main():
    args = sys.argv[1:]
    if any(a in ("--help", "-h") for a in args):
        print(__doc__)
        sys.exit(0)
    dry_run = "--dry-run" in args
    unknown = [a for a in args if a not in ("--dry-run",)]
    if unknown:
        _fail_usage(f"unknown argument(s): {' '.join(unknown)}")

    if not os.path.isfile(NARRATIVES_DB):
        print("evict-stale-narratives: no .narratives-db — nothing to evict")
        return

    try:
        with open(NARRATIVES_DB) as f:
            db = json.load(f)
    except (json.JSONDecodeError, OSError) as e:
        # Never wipe a cache we could not read — report and leave it alone.
        print(f"evict-stale-narratives: cannot read {NARRATIVES_DB} ({e}); "
              "leaving it untouched", file=sys.stderr)
        return

    cached_files = db.get("files", {})
    if not cached_files:
        print("evict-stale-narratives: cache empty — nothing to evict")
        return

    gen = load_generator()
    if not os.path.isfile(gen.REFERENCES_DB):
        # The generator would sys.exit(1) here; for the eviction pass a
        # missing refs-db means we cannot recompute hashes — do nothing
        # rather than evict everything on missing input.
        print("evict-stale-narratives: no .references-db — skipping "
              "(cannot recompute input hashes)")
        return
    refs_db = gen.load_references_db()
    sorry_db = gen.load_sorry_db()
    refs_files = refs_db.get("files", {})

    stale, orphaned = [], []
    for file_path, entry in cached_files.items():
        if file_path not in refs_files:
            orphaned.append(file_path)
            continue
        current_hash = gen.compute_input_hash(
            refs_files[file_path].get("references", []),
            gen.sorry_summary_for_file(sorry_db, file_path))
        if entry.get("input_hash") != current_hash:
            stale.append(file_path)

    evict = stale + orphaned
    if not evict:
        print(f"evict-stale-narratives: 0 stale of {len(cached_files)} "
              "cached entries — cache is fresh")
        return

    for file_path in evict:
        tag = "input drift" if file_path in stale else "orphaned"
        print(f"  evict [{tag}]: {file_path}")
    print(f"evict-stale-narratives: {len(stale)} drifted + "
          f"{len(orphaned)} orphaned of {len(cached_files)} cached entries"
          + (" [dry-run — not written]" if dry_run else ""))

    if dry_run:
        return

    for file_path in evict:
        del cached_files[file_path]
    tmp_file = NARRATIVES_DB + ".tmp"
    with open(tmp_file, "w") as f:
        json.dump(db, f, indent=2)
    os.replace(tmp_file, NARRATIVES_DB)
    print(f"evict-stale-narratives: wrote {NARRATIVES_DB} "
          f"({len(cached_files)} entries remain)")


if __name__ == "__main__":
    main()
