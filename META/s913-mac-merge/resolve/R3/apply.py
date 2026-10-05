#!/usr/bin/env python3
"""UNIT R3 apply script: the two merged journal files and the staged record inputs.

DRY RUN (default; requires --out DIR, a scratch directory):
    python3 apply.py --out /some/scratch/dir
  writes DIR/JOURNAL/session-912.md, DIR/JOURNAL/mac-continuation-912-2026-09-28.md,
  DIR/META/s913-mac-merge/continuity-inputs/* and DIR/APPLY-PLAN.txt. Touches nothing else.

APPLY:
    python3 apply.py --apply --worktree /home/mischa/projects/.physproof-merge-s913
  writes the same three things into the merge worktree. It refuses the main checkout, refuses
  when the two journal files are in a state it does not recognise, and is idempotent.

What it never does: it runs no repository script, submits no continuity record, never calls
git add/commit/fetch/push, never emits. The journal bytes are re-derived at run time from the
git blobs (blob ids checked) plus the two authored texts in journal-src/; record inputs are
copied from records/ after a schema re-read (no recorded_at; author; session_id 917).

Options:
  --event-form selector|by-id   which correction set to stage as the default (selector = 05..07,
                                one per session id; by-id = a1..a6, one per public event id).
                                The other set is staged under not-default/. Never submit both.
  --no-ids                      strip "id" from staged inputs (the tool then assigns a uuid).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import build_journals as bj  # noqa: E402  (read-only git plumbing + shape proofs)

MAIN_CHECKOUT = Path('/home/mischa/projects/PhysProof')
J912 = 'JOURNAL/session-912.md'
JCONT = 'JOURNAL/mac-continuation-912-2026-09-28.md'
STAGE = 'META/s913-mac-merge/continuity-inputs'
AUTHOR_PREFIX = 'Claude Fable'


def blob_id(data: bytes) -> str:
    return hashlib.sha1(b'blob %d\0' % len(data) + data).hexdigest()


def load_inputs(event_form: str, no_ids: bool):
    rec = HERE / 'records'
    default = sorted(rec.glob('0[1-4]-*.input.json'))
    selector = sorted(rec.glob('0[5-7]-*.input.json'))
    byid = sorted((rec / 'alt-event-by-id').glob('*.input.json'))
    optional = sorted((rec / 'optional').glob('*.input.json'))
    assert (len(default), len(selector), len(byid), len(optional)) == (4, 3, 6, 1), 'unexpected record input set'
    chosen, other = (selector, byid) if event_form == 'selector' else (byid, selector)
    out = {}
    for group, paths in (('', default + chosen), ('not-default/', other), ('optional/', optional)):
        for p in paths:
            r = json.loads(p.read_text())
            if 'recorded_at' in r:
                sys.exit(f'REFUSE: {p.name} carries recorded_at (would backdate)')
            if not r['author'].startswith(AUTHOR_PREFIX) or r['session_id'] != '917' or r['schema_version'] != 1:
                sys.exit(f'REFUSE: {p.name} has unexpected author/session/schema')
            if no_ids:
                r.pop('id', None)
            out[group + p.name] = (json.dumps(r, ensure_ascii=False, indent=2) + '\n').encode()
    return out


def submit_text(inputs, worktree: str) -> str:
    names = [n for n in inputs if '/' not in n]
    ev = sorted({e['path'] for n in names for e in json.loads(inputs[n])['evidence'] if 'path' in e})
    lines = [
        '# Submit commands for the continuity records of the merge (unit R3). NOT run by apply.py.',
        '# Run from the merge worktree, after: MERGE-RECORD.md is final, heartbeats.md carries the',
        '# six "Provenance (merged s917, 2026-10-05)" lines, and the Lean files are the merged ones.',
        '# Evidence files that must exist in the worktree (the tool rejects the add otherwise):',
        *[f'#   {p}' for p in ev],
        '# Order matters only for reading: 01 (the investigation) first.',
        f'cd {worktree}',
    ]
    for n in names:
        lines.append(f'python3 scripts/session-record.py add --file {STAGE}/{n}')
    lines += [
        'python3 scripts/session-record.py check --session 916   # expect {"ok": true, ...}',
        '# check --session 917 exits 1 with "Missing authored session capsule for 917" until the',
        '# session-917 close-out authors its capsule: expected, not a defect of these records.',
        'python3 scripts/build-session-continuity.py             # rewrites .session-continuity.json',
        f'git add JOURNAL/continuity .session-continuity.json {STAGE}',
    ]
    return '\n'.join(lines) + '\n'


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--out', type=Path, help='scratch directory for the dry run')
    ap.add_argument('--apply', action='store_true')
    ap.add_argument('--worktree', type=Path)
    ap.add_argument('--event-form', choices=('selector', 'by-id'), default='selector')
    ap.add_argument('--no-ids', action='store_true')
    a = ap.parse_args()
    if a.apply:
        if not a.worktree or a.out:
            sys.exit('--apply needs --worktree and no --out')
        root = a.worktree.resolve()
        if root == MAIN_CHECKOUT.resolve():
            sys.exit('REFUSE: the main checkout is live; apply only to the merge worktree')
        top = subprocess.run(['git', '-C', str(root), 'rev-parse', '--show-toplevel'], capture_output=True, text=True)
        if top.returncode != 0 or Path(top.stdout.strip()).resolve() != root:
            sys.exit('REFUSE: --worktree is not the top level of a git worktree')
        gd = subprocess.check_output(['git', '-C', str(root), 'rev-parse', '--git-dir', '--git-common-dir'], text=True).split()
        if Path(gd[0]).resolve() == (root / gd[1]).resolve() or gd[0] == gd[1]:
            sys.exit('REFUSE: --worktree is a main checkout, not a linked worktree')
    else:
        if not a.out or a.worktree:
            sys.exit('dry run needs --out DIR (and no --worktree); nothing written')
        root = a.out.resolve()
        inside = subprocess.run(['git', '-C', str(root if root.exists() else root.parent), 'rev-parse', '--show-toplevel'],
                                capture_output=True, text=True)
        if inside.returncode == 0:
            print(f'NOTE: --out is inside the git worktree {inside.stdout.strip()} (allowed for a dry run; nothing is run there)')

    b = bj.build()  # proves the three-way shape again, at run time, from the live refs
    targets = {J912: b['merged912'], JCONT: b['mergedcont']}
    # states the apply recognises for each journal file in the worktree
    ok_before = {J912: {blob_id(b['theirs']): 'THEIRS2 blob (as staged by the merge)', blob_id(b['codex']): 'CODEX blob',
                        blob_id(b['merged912']): 'already the R3 merged file'},
                 JCONT: {None: 'absent', blob_id(b['cont']): 'CODEX blob', blob_id(b['mergedcont']): 'already the R3 merged file'}}
    inputs = load_inputs(a.event_form, a.no_ids)
    plan = [f'mode: {"APPLY" if a.apply else "DRY RUN"}   root: {root}',
            f'event-form: {a.event_form}   ids: {"stripped (tool assigns uuid)" if a.no_ids else "supplied in input"}']
    if a.apply:
        for rel, states in ok_before.items():
            p = root / rel
            cur = blob_id(p.read_bytes()) if p.is_file() else None
            if cur not in states:
                sys.exit(f'REFUSE: {rel} in the worktree is blob {cur}, not one of {sorted(map(str, states))}')
            plan.append(f'{rel}: before = {states[cur]}')
    root.mkdir(parents=True, exist_ok=True)
    for rel, data in targets.items():
        p = root / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(data)
        plan.append(f'wrote {rel}  {data.count(bytes([10]))} lines  blob {blob_id(data)}')
    stage = root / STAGE
    for name, data in inputs.items():
        p = stage / name
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(data)
        plan.append(f'staged {STAGE}/{name}')
    wt = str(root) if a.apply else '/home/mischa/projects/.physproof-merge-s913'
    (stage / 'SUBMIT-COMMANDS.txt').write_text(submit_text(inputs, wt))
    plan.append(f'staged {STAGE}/SUBMIT-COMMANDS.txt (not run)')
    plan += ['', 'NOT done by this script (orchestrator):',
             f'  git -C {wt} add {J912} {JCONT} {STAGE}',
             '  submit the records (SUBMIT-COMMANDS.txt), rebuild .session-continuity.json, stage both',
             '  LANDING-STEPS.md (the session-917 art move in the main checkout, BEFORE the merge lands there)']
    text = '\n'.join(plan) + '\n'
    if not a.apply:
        (root / 'APPLY-PLAN.txt').write_text(text)
    print(text, end='')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
