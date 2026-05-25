#!/usr/bin/env python3
"""rotate-crash-log.py — JSONL rotation for .composer-crash.log (QW-7, session 469).

start-session.sh:712 appends raw stderr from compose-briefing.py to
.composer-crash.log unconditionally. The file grows without bound and
old tracebacks accumulate without per-entry boundaries. compose-briefing-
doctor.py has to grep for "Traceback (most recent call last):" to find
the latest crash.

This script does the cheap rotation: extract each traceback as a JSON
record (timestamp, session, traceback lines, exception summary) and
write to .composer-crash.jsonl as one record per line. Keeps the last
KEEP_N records. Optionally truncates the raw log on success.

Usage:
    python3 scripts/rotate-crash-log.py            # rotate, keep last 20
    python3 scripts/rotate-crash-log.py --keep 50  # keep last 50
    python3 scripts/rotate-crash-log.py --dry-run  # show what would happen
    python3 scripts/rotate-crash-log.py --truncate # also empty the raw log

Exit codes:
    0 — rotation succeeded (or no crashes to rotate)
    1 — rotation failed (filesystem error, malformed log, etc.)

Hooked into session-end via Makefile target `crash-log-rotate` (s469).
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys
import time
from pathlib import Path
from typing import List, Dict, Optional

PROJECT_DIR = Path(__file__).resolve().parent.parent
CRASH_LOG = PROJECT_DIR / ".composer-crash.log"
CRASH_JSONL = PROJECT_DIR / ".composer-crash.jsonl"


def split_tracebacks(text: str) -> List[List[str]]:
    """Return list of traceback blocks; each block is a list of lines."""
    lines = text.splitlines()
    blocks: List[List[str]] = []
    cur: List[str] = []
    in_trace = False
    for ln in lines:
        if ln.startswith("Traceback "):
            if in_trace and cur:
                blocks.append(cur)
            cur = [ln]
            in_trace = True
        elif in_trace:
            # The traceback ends at the next blank line OR the line after
            # the exception type line. Simplest heuristic: append until
            # we hit a blank line, then close.
            if not ln.strip():
                blocks.append(cur)
                cur = []
                in_trace = False
            else:
                cur.append(ln)
    if in_trace and cur:
        blocks.append(cur)
    return blocks


def summarize_exception(block: List[str]) -> Dict[str, Optional[str]]:
    if not block:
        return {"exc_type": None, "exc_msg": None}
    last = block[-1].strip()
    m = re.match(r"^([A-Za-z_][\w.]*)(?::\s*(.*))?$", last)
    return {"exc_type": m.group(1) if m else None,
            "exc_msg": m.group(2) if m else last}


def build_record(block: List[str], rotated_at: int) -> Dict[str, object]:
    exc = summarize_exception(block)
    return {
        "rotated_at": rotated_at,
        "exc_type": exc["exc_type"],
        "exc_msg": exc["exc_msg"],
        "n_lines": len(block),
        "traceback": block,
    }


def read_existing_jsonl(path: Path) -> List[Dict]:
    if not path.exists():
        return []
    out = []
    for ln in path.read_text(encoding="utf-8", errors="replace").splitlines():
        ln = ln.strip()
        if not ln:
            continue
        try:
            out.append(json.loads(ln))
        except Exception:
            continue
    return out


def main(argv: List[str]) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--keep", type=int, default=20,
                        help="number of most recent records to retain (default 20)")
    parser.add_argument("--dry-run", action="store_true",
                        help="show what would be written without modifying files")
    parser.add_argument("--truncate", action="store_true",
                        help="also empty .composer-crash.log after successful rotation")
    args = parser.parse_args(argv)

    if not CRASH_LOG.exists():
        print(f"  no {CRASH_LOG.name} — nothing to rotate", file=sys.stderr)
        return 0

    try:
        log_text = CRASH_LOG.read_text(encoding="utf-8", errors="replace")
    except Exception as e:
        print(f"  failed to read {CRASH_LOG.name}: {e}", file=sys.stderr)
        return 1

    new_blocks = split_tracebacks(log_text)
    if not new_blocks:
        print(f"  {CRASH_LOG.name} contains no tracebacks", file=sys.stderr)
        if args.truncate and not args.dry_run:
            CRASH_LOG.write_text("")
            print(f"  truncated {CRASH_LOG.name}", file=sys.stderr)
        return 0

    rotated_at = int(time.time())
    new_records = [build_record(b, rotated_at) for b in new_blocks]
    existing = read_existing_jsonl(CRASH_JSONL)

    # Deduplicate by traceback signature (exception + first/last 3 lines).
    def sig(rec: Dict) -> str:
        tb = rec.get("traceback") or []
        anchor = "\n".join(tb[:3] + tb[-3:]) if tb else ""
        return f"{rec.get('exc_type')}::{rec.get('exc_msg')}::{anchor}"

    seen = {sig(r) for r in existing}
    fresh = [r for r in new_records if sig(r) not in seen]

    combined = (existing + fresh)[-args.keep:]

    print(f"  found {len(new_blocks)} traceback(s) in raw log", file=sys.stderr)
    print(f"  existing JSONL records: {len(existing)}", file=sys.stderr)
    print(f"  fresh (deduplicated): {len(fresh)}", file=sys.stderr)
    print(f"  retaining last {len(combined)} (cap={args.keep})", file=sys.stderr)

    if args.dry_run:
        print("  dry-run: not writing", file=sys.stderr)
        return 0

    try:
        tmp = CRASH_JSONL.with_suffix(".jsonl.tmp")
        with tmp.open("w", encoding="utf-8") as f:
            for r in combined:
                f.write(json.dumps(r) + "\n")
        os.replace(tmp, CRASH_JSONL)
        print(f"  wrote {len(combined)} record(s) → {CRASH_JSONL.name}", file=sys.stderr)
    except Exception as e:
        print(f"  failed to write JSONL: {e}", file=sys.stderr)
        return 1

    if args.truncate:
        try:
            CRASH_LOG.write_text("")
            print(f"  truncated {CRASH_LOG.name}", file=sys.stderr)
        except Exception as e:
            print(f"  WARNING: truncate failed (JSONL is still good): {e}", file=sys.stderr)

    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
