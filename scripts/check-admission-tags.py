#!/usr/bin/env python3
"""check-admission-tags.py — bind the in-file admission markers to .sorry-db tags.

The s707 misroute (born s706): a paper-revision session wrote the in-file
permanent-admission markers (`HONEST_OPEN_GAP`, `DO NOT DISCHARGE`,
`Permanent sorry`) on two new sorrys but never applied the `.sorry-db`
tags (`permanent-by-design` etc.), so `_sorry_classify.py` routed both
into the attackable pool and the briefing made one the session objective.
docs/GOTCHAS.md PhysProof-5 names this exact regression class; heartbeat
423 names the general rule: conventions that pair an in-file marker with
an out-of-file record drift unless a linter binds them.

This checker scans `PhysProof/**/*.lean` for declarations whose trailing
comment block (within a few lines after a `sorry`) carries an admission
marker, and verifies the matching `.sorry-db` entry carries at least one
of the permanent tags AND status `permanent`. It also checks the reverse
direction: every `.sorry-db` entry tagged permanent should still carry an
in-file marker (guards against silent marker deletion).

Exit 0 = bound; exit 1 = at least one unbound admission (fail-closed for
integrity-suite use). Standalone advisory until wired into
`INTEGRITY_CHECKS` (proposal filed s707).

Usage:
    python3 scripts/check-admission-tags.py [--quiet]
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SORRY_DB = ROOT / ".sorry-db"
LEAN_ROOT = ROOT / "PhysProof"

# In-file marker vocabulary (case-insensitive), per the Sun.lean /
# ChiangTest.lean / HonestGaps.lean / GaiaSimulation.lean idiom.
MARKER_RE = re.compile(
    r"HONEST_OPEN_GAP|DO NOT DISCHARGE|permanent[- ]by[- ]design|Permanent sorry",
    re.IGNORECASE,
)

# .sorry-db tags that route an entry to the permanent class.
# s711: imported from the single owner (scripts/_sorry_classify.py) so the
# two sets can never diverge; the hand-synced copy was itself the drift
# class this checker exists to catch. Fallback literal only if the import
# breaks (e.g. corpus-mode from another cwd).
try:
    import sys as _sys
    from pathlib import Path as _Path
    _sys.path.insert(0, str(_Path(__file__).resolve().parent))
    from _sorry_classify import PERMANENT_TAGS  # type: ignore
except Exception:
    PERMANENT_TAGS = {
        "permanent-by-design",
        "honest-open-gap",
        "paper-admission",
        "in-verse-elephant-§8",
    }

DECL_RE = re.compile(r"^\s*(?:theorem|lemma)\s+([A-Za-z0-9_'.]+)")

# How many lines after a `sorry` token we look for the marker comment.
MARKER_WINDOW = 6


def find_marked_decls() -> dict[str, str]:
    """Return {decl_name: file} for every sorry carrying an admission marker."""
    marked: dict[str, str] = {}
    for path in LEAN_ROOT.rglob("*.lean"):
        try:
            lines = path.read_text(encoding="utf-8").splitlines()
        except OSError:
            continue
        current_decl: str | None = None
        for i, line in enumerate(lines):
            m = DECL_RE.match(line)
            if m:
                current_decl = m.group(1)
            if re.search(r"\bsorry\b", line) and current_decl:
                window = "\n".join(lines[i : i + MARKER_WINDOW])
                # Also look at the docstring above (up to 40 lines back)
                above = "\n".join(lines[max(0, i - 40) : i])
                if MARKER_RE.search(window) or (
                    MARKER_RE.search(above) and "sorry" in line
                ):
                    marked[current_decl] = str(path.relative_to(ROOT))
    return marked


def main() -> int:
    quiet = "--quiet" in sys.argv
    if not SORRY_DB.exists():
        print("check-admission-tags: no .sorry-db — run make scan first")
        return 1
    db = json.loads(SORRY_DB.read_text())
    entries = {e.get("name", ""): e for e in db.get("sorrys", [])}

    marked = find_marked_decls()
    failures: list[str] = []
    checked = 0

    # Direction 1: in-file marker ⇒ permanent tags in .sorry-db
    for decl, path in sorted(marked.items()):
        # sorry-db names carry the "theorem " prefix
        entry = entries.get(f"theorem {decl}") or entries.get(f"lemma {decl}")
        if entry is None:
            continue  # not tracked (e.g. done) — out of scope
        checked += 1
        tags = set(entry.get("tags") or [])
        status = entry.get("status", "")
        if status in ("done",):
            continue  # closed since; marker may be historical
        if not (tags & PERMANENT_TAGS) or status != "permanent":
            failures.append(
                f"  UNBOUND ADMISSION: {decl} ({path}) carries an in-file "
                f"admission marker but .sorry-db has tags={sorted(tags)} "
                f"status={status!r} — run update-sorry.py with the permanent "
                f"tag set (see GOTCHAS PhysProof-5 / s707 misroute)"
            )

    # Direction 2: permanent-tagged entry ⇒ in-file marker still present
    for name, entry in sorted(entries.items()):
        tags = set(entry.get("tags") or [])
        if not (tags & PERMANENT_TAGS):
            continue
        bare = name.removeprefix("theorem ").removeprefix("lemma ")
        if entry.get("status") == "permanent" and bare not in marked:
            failures.append(
                f"  MARKER MISSING: {name} is tagged permanent in .sorry-db "
                f"but no in-file admission marker was found near its sorry — "
                f"either the marker was deleted or the decl moved"
            )

    if failures:
        print(f"check-admission-tags: {len(failures)} finding(s) "
              f"({checked} marked sorrys checked, "
              f"{len(marked)} in-file markers found):")
        print("\n".join(failures))
        return 1
    if not quiet:
        print(f"check-admission-tags: OK — {checked} marked sorrys bound, "
              f"{len(marked)} in-file markers, both directions clean")
    return 0


if __name__ == "__main__":
    sys.exit(main())
