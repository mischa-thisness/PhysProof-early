#!/usr/bin/env python3
"""Shared build-status derivation (s920 design R12).

One function decides what the dashboard's build pill, `session-vitals.py` and
the post-publish freshness check say about the whole-tree build. It reads only
evidence that `scripts/lake-build.sh` leaves on disk and never runs Lean:

  .last-build-output          full log of the latest attempt
  .last-build-output.target   target argument of that attempt ('' = whole tree)
  .last-build-output.exit     exit code, written after the attempt finished
  .build-clean-stamp          touched only after a clean whole-tree build

It answers only {'clean', 'broken', 'unknown'}, the set the client documents
(client-app.js renders a pill only for clean/broken):

* 'unknown' when an attempt is running or was interrupted (log or target newer
  than the exit sidecar, or no sidecar), when the sidecar is junk, when no
  clean stamp exists, when a build input is missing, or when any build input
  (.lean under PhysProof/, PhysProof.lean, lakefile.*, lake-manifest.json,
  lean-toolchain, and the vendored .lean sources) is newer than the evidence
  being reported. The source roots come from scripts/_lean_sources.py. The last rule is
  applied to a failing sidecar too (new in R12): an edit after a failed build
  may have fixed it, so the failure is no longer evidence about this tree.
* 'broken' when the latest completed attempt failed, is at least as new as the
  clean stamp, and no build input changed after it.
* 'clean' when the clean stamp is newer than every build input and no newer
  failure overrides it. A failure older than the stamp (for example a stale
  root sidecar beside superend's private-log clean build) does not override.

The same input set answers the lifecycle's "is .build-clean-stamp still
current?" question (inputs_newer_than / --newer-than). Before 2026-10-11 the
shell callers kept their own `find PhysProof/ ...` lists, which left out
PhysProof.lean and lake-manifest.json, so a root-only edit (an added import:
the newly imported module has never been compiled) still read as a cache hit.

Usage:
  python3 scripts/_build_status.py [--root DIR] [--json]
  python3 scripts/_build_status.py [--root DIR] --newer-than FILE
      Print the build inputs (repo-relative, one per line) whose mtime is
      after FILE's; print nothing when FILE is still current. Exit 2 when
      FILE cannot be read: callers treat that as "changed".
"""
import argparse
import importlib.util
import json
import re
import sys
import time
from pathlib import Path

_spec = importlib.util.spec_from_file_location(
    '_lean_sources', Path(__file__).resolve().with_name('_lean_sources.py'))
_lean_sources = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_lean_sources)

STATUSES = ('clean', 'broken', 'unknown')
_REQUIRED = ('PhysProof.lean', 'lake-manifest.json', 'lean-toolchain')
_LAKEFILES = ('lakefile.lean', 'lakefile.toml')


def _build_inputs(root):
    """Every file whose change invalidates build evidence (the shared list)."""
    return _lean_sources.build_inputs(root)


def _newest_input_mtime(root):
    newest = 0.0
    for path in _build_inputs(root):
        try:
            newest = max(newest, path.stat().st_mtime)
        except FileNotFoundError:
            continue
    return newest


def inputs_newer_than(root, reference):
    """Build inputs (repo-relative, sorted) whose mtime is after `reference`'s.

    The comparison get_build_status() makes against the clean stamp, applied
    file by file so a caller can name what moved. Raises OSError when
    `reference` cannot be stat'ed.
    """
    root = Path(root)
    verified = Path(reference).stat().st_mtime
    newer = []
    for path in _build_inputs(root):
        try:
            if path.stat().st_mtime > verified:
                newer.append(path.relative_to(root).as_posix())
        except FileNotFoundError:
            continue
    return sorted(newer)


def get_build_status(root, now=None):
    """Return (status, age_seconds) for the tree at `root`.

    `age_seconds` is the age of the evidence the status rests on (0 when there
    is none). Any read error answers ('unknown', 0): this never guesses.
    """
    root = Path(root)
    if now is None:
        now = time.time()
    try:
        stamp = root / '.build-clean-stamp'
        verified = stamp.stat().st_mtime if stamp.is_file() else None
        log = root / '.last-build-output'
        target = root / '.last-build-output.target'
        result = root / '.last-build-output.exit'
        attempts = [p.stat().st_mtime for p in (log, target, result) if p.is_file()]
        latest = max(attempts, default=0)
        age = max(0, int(now - latest)) if latest else 0
        if attempts:
            if not result.is_file():
                return 'unknown', age  # running or interrupted: not a success
            completed = result.stat().st_mtime
            code = result.read_text().strip()
            if completed < latest or not re.fullmatch(r'[0-9]+', code) or int(code) > 255:
                return 'unknown', age
            if int(code) != 0 and (verified is None or completed >= verified):
                # R12: a build input edited after the failure makes the failure
                # stale evidence; say unknown rather than broken.
                if _newest_input_mtime(root) > completed:
                    return 'unknown', max(0, int(now - completed))
                return 'broken', max(0, int(now - completed))
        if verified is None:
            return 'unknown', age
        age = max(0, int(now - verified))
        if (not (root / 'PhysProof').is_dir()
                or not all((root / name).is_file() for name in _REQUIRED)
                or not any((root / name).is_file() for name in _LAKEFILES)):
            return 'unknown', age
        if _newest_input_mtime(root) > verified:
            return 'unknown', age
        return 'clean', age
    except (OSError, ValueError):
        return 'unknown', 0


def build_status(root):
    """Status string only; always one of STATUSES."""
    status, _ = get_build_status(root)
    return status if status in STATUSES else 'unknown'


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split('\n\n', 1)[0])
    ap.add_argument('--root', type=Path, default=Path(__file__).resolve().parents[1])
    ap.add_argument('--json', action='store_true')
    ap.add_argument('--newer-than', type=Path, metavar='FILE',
                    help='print the build inputs newer than FILE (exit 2 if FILE is unreadable)')
    args = ap.parse_args(argv)
    if args.newer_than is not None:
        try:
            newer = inputs_newer_than(args.root, args.newer_than)
        except OSError as exc:
            print(f'cannot read {args.newer_than}: {exc}', file=sys.stderr)
            return 2
        for rel in newer:
            print(rel)
        return 0
    status, age = get_build_status(args.root)
    if args.json:
        print(json.dumps({'build_status': status, 'evidence_age_s': age}))
    else:
        print(status)
    return 0


if __name__ == '__main__':
    sys.exit(main())
