#!/usr/bin/env python3
"""Which Lean source a dashboard publish was derived from (2026-10-11).

Every publish records `physproof_tree`, the git tree object HEAD:PhysProof.
dashboard-autosync.sh compares it with HEAD to decide "the tree moved,
republish", and freshness-watchdog.py to decide "the dashboard is behind
HEAD". That tree object covers PhysProof/** only. The root module
PhysProof.lean lies outside it, yet its import list decides which modules are
built and censused (axiom-closure-census.py keys the census on it). So a
commit whose only Lean change is to the root, as in d1c135eb8 and d9c07b698,
left HEAD:PhysProof unchanged and looked already published, while the live
census still omitted the newly imported module. The dirty flag had the same
gap: `git status --porcelain -- PhysProof` does not match PhysProof.lean.

Publishes now also record `physproof_root`, the blob HEAD:PhysProof.lean, and
`source_dirty`, a dirty flag over PhysProof/ and PhysProof.lean. `tree_dirty`
keeps its old meaning (PhysProof/ only) because the deployed client words it
as "under PhysProof/" and data reaches the live site without a code deploy;
the client prefers source_dirty when a publish carries it. The producer
(push-dashboard.sh) and both consumers take these from this one module, so
they cannot drift apart again.

  publish_fields(root)         physproof_tree, physproof_root, tree_dirty and
                               source_dirty for a new publish
  behind_reason(record, root)  why HEAD is not what `record` shipped, or None

A record written before physproof_root existed is judged by the root module at
its git_hash_full. When neither is available, the root it shipped is unknown
and behind_reason says so: republishing is the safe answer, "current" is not.

CLI (dashboard-autosync.sh):
  python3 scripts/_tree_identity.py behind RECORD [--root DIR]
      exit 0 and print the reason when HEAD is not what RECORD shipped;
      exit 3 when it is; exit 4 when HEAD:PhysProof cannot be read. Python
      itself exits 1 on a crash and 2 when it cannot open this file or parse
      the arguments, so neither can be mistaken for "current" or for "no
      verdict".
"""
import argparse
import json
import subprocess
import sys
from pathlib import Path

ROOT_MODULE = 'PhysProof.lean'
SOURCE_PATHS = ('PhysProof', ROOT_MODULE)
CURRENT_EXIT = 3
HEAD_UNREADABLE_EXIT = 4


def _git(root, *args, timeout=20):
    try:
        r = subprocess.run(['git', '-C', str(root), *args], capture_output=True,
                           text=True, timeout=timeout)
    except (OSError, subprocess.SubprocessError):
        return None
    return r.stdout.strip() if r.returncode == 0 else None


def head_ids(root):
    """(HEAD:PhysProof tree, HEAD:PhysProof.lean blob); None where unreadable."""
    return _git(root, 'rev-parse', 'HEAD:PhysProof'), _git(root, 'rev-parse', 'HEAD:' + ROOT_MODULE)


def dirty(root, *paths):
    """Uncommitted changes under `paths`; None (unknown, never clean) when git fails."""
    out = _git(root, 'status', '--porcelain', '--', *paths, timeout=60)
    return None if out is None else bool(out)


def publish_fields(root):
    tree, blob = head_ids(root)
    return {'physproof_tree': tree, 'physproof_root': blob,
            'tree_dirty': dirty(root, 'PhysProof'),
            'source_dirty': dirty(root, *SOURCE_PATHS)}


def shipped_root(record, root):
    """The PhysProof.lean blob `record` shipped, or None when it cannot be known."""
    if 'physproof_root' in record:
        return record.get('physproof_root')
    commit = record.get('git_hash_full')
    if isinstance(commit, str) and commit:
        return _git(root, 'rev-parse', f'{commit}:{ROOT_MODULE}')
    return None


def behind_reason(record, root):
    """Why HEAD's Lean source is not what `record` shipped; None when it is,
    or when HEAD:PhysProof cannot be read (no verdict either way)."""
    head_tree, head_root = head_ids(root)
    if head_tree is None:
        return None
    shipped_tree = record.get('physproof_tree')
    if head_tree != shipped_tree:
        return (f'HEAD:PhysProof {head_tree[:10]} differs from the shipped tree '
                f'{str(shipped_tree or "")[:10]}')
    shipped = shipped_root(record, root)
    if head_root != shipped:
        if shipped is None:
            return (f'the publish record does not say which {ROOT_MODULE} it shipped '
                    f'(HEAD has {str(head_root)[:10]})')
        return (f'HEAD:{ROOT_MODULE} {str(head_root)[:10]} differs from the shipped root '
                f'module {shipped[:10]}')
    return None


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split('\n\n', 1)[0])
    sub = ap.add_subparsers(dest='cmd', required=True)
    behind = sub.add_parser('behind', help='is HEAD behind a publish record?')
    behind.add_argument('record', type=Path)
    behind.add_argument('--root', type=Path, default=Path(__file__).resolve().parents[1])
    args = ap.parse_args(argv)
    if head_ids(args.root)[0] is None:
        return HEAD_UNREADABLE_EXIT
    try:
        record = json.loads(args.record.read_text())
        if not isinstance(record, dict):
            raise ValueError('not a JSON object')
    except (OSError, ValueError) as exc:
        print(f'publish record {args.record.name} unreadable ({exc})')
        return 0
    reason = behind_reason(record, args.root)
    if reason is None:
        return CURRENT_EXIT
    print(reason)
    return 0


if __name__ == '__main__':
    sys.exit(main())
