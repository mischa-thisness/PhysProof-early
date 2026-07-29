#!/usr/bin/env python3
"""prune-stale-oleans.py — remove build artifacts whose source no longer exists.

Why this exists (2026-07-28 audit)
----------------------------------
`lean4checker` — the environment replay behind `make envcheck`, the deepest
verification gate the project has — enumerates **oleans**, not sources. A probe
module deleted from `PhysProof/` leaves its `.olean` (plus `.ilean`, `.c`,
`.setup.json`, hash and trace siblings) behind in `.lake/build/`, and the
checker faithfully replays it.

That is not hypothetical. The audit found `PhysProof.Scratch747` — a session-747
probe whose source was long gone — still holding a definition of
`BorelPVM.pushforward`, which had since landed for real in `PVMBridge.lean`.
Replaying both produced:

    uncaught exception: (kernel) constant has already been declared
                        'PhysProof.BorelPVM.pushforward'

so `make integrity` was red on a kernel error caused entirely by a file that no
longer existed. 28 stale modules were live at the time; a full sweep across
`.lake/build/lib/lean` and `.lake/build/ir` found 101 source-less modules and
312 artifact files, most of them residue from a `Validation/` directory
reorganisation that moved files into subdirectories.

`lake clean` also fixes this, at the cost of a full rebuild. This is surgical.

Usage
-----
    python3 scripts/prune-stale-oleans.py            # report
    python3 scripts/prune-stale-oleans.py --count    # number, for shell guards
    python3 scripts/prune-stale-oleans.py --prune    # delete them
"""
from __future__ import annotations

import argparse
import os
import pathlib
import sys

# Longest-first: `.setup.json` must be tried before `.json`, `.c.hash` before
# `.hash`, `.olean.trace` before `.olean` — otherwise the module stem is
# recovered wrongly and a LIVE module can look source-less.
ARTIFACT_SUFFIXES = (
    ".setup.json",
    ".olean.trace",
    ".olean.hash",
    ".ilean.hash",
    ".c.hash",
    ".olean",
    ".ilean",
    ".trace",
    ".hash",
    ".json",
    ".c",
)

BUILD_DIRS = (".lake/build/lib/lean", ".lake/build/ir")


def module_stem(rel: str) -> str | None:
    """Recover `PhysProof/Foo/Bar` from `PhysProof/Foo/Bar.<artifact-suffix>`."""
    for suf in ARTIFACT_SUFFIXES:
        if rel.endswith(suf):
            return rel[: -len(suf)]
    return None


def find_stale(root: pathlib.Path) -> list[tuple[pathlib.Path, str]]:
    stale: list[tuple[pathlib.Path, str]] = []
    for bd_name in BUILD_DIRS:
        bd = root / bd_name
        if not bd.is_dir():
            continue
        for p in bd.rglob("*"):
            if p.is_dir():
                continue
            rel = str(p.relative_to(bd))
            # Only reason about this project's own modules; dependency oleans
            # live here too and have no source in this tree by construction.
            if not rel.startswith("PhysProof"):
                continue
            stem = module_stem(rel)
            if stem is None:
                continue
            if not (root / (stem + ".lean")).exists():
                stale.append((p, stem))
    return stale


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--prune", action="store_true", help="delete the stale artifacts")
    ap.add_argument("--count", action="store_true",
                    help="print only the number of stale MODULES (for shell guards)")
    args = ap.parse_args()

    root = pathlib.Path(__file__).resolve().parent.parent
    stale = find_stale(root)
    modules = sorted({stem for _, stem in stale})

    if args.count:
        print(len(modules))
        return 0

    if not stale:
        print("stale-oleans: none — every build artifact has a source file")
        return 0

    if args.prune:
        for p, _ in stale:
            try:
                os.remove(p)
            except OSError as e:
                print(f"  could not remove {p}: {e}", file=sys.stderr)
        print(f"stale-oleans: pruned {len(stale)} artifact file(s) "
              f"across {len(modules)} source-less module(s)")
        return 0

    print(f"stale-oleans: {len(stale)} artifact file(s) across "
          f"{len(modules)} source-less module(s)")
    for m in modules:
        print(f"  {m}")
    print("\nRun with --prune to remove them (or `lake clean` for the blunt fix).")
    return 1


if __name__ == "__main__":
    sys.exit(main())
