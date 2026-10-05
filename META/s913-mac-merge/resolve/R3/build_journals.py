#!/usr/bin/env python3
"""Assemble the two merged journal files of unit R3 and prove their shape.

Reads git blobs (read-only `git show` / `git rev-parse`) and the two authored
texts in journal-src/. Writes ONLY into the directory given by --out
(default: this unit directory). No network, no repository script is run.

  session-912.merged.md
      = CODEX blob of JOURNAL/session-912.md, byte for byte
        (= THEIRS2 blob, 610 lines, + the CODEX branch's 30 appended lines)
      + journal-src/session-912.note-2026-10-05.md

  mac-continuation-912-2026-09-28.merged.md
      = journal-src/mac-continuation.banner-2026-10-05.md
      + CODEX blob of JOURNAL/mac-continuation-912-2026-09-28.md, byte for byte
"""
from __future__ import annotations

import argparse
import difflib
import hashlib
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = '/home/mischa/projects/PhysProof'
BASE, OURS, THEIRS2, CODEX = '93871365e', 'fa82c1040', '39e63df19', 'd9a7e1e9b'
J912 = 'JOURNAL/session-912.md'
JCONT = 'JOURNAL/mac-continuation-912-2026-09-28.md'
# Blob ids measured on 2026-10-05; the script fails if a ref no longer gives them.
EXPECT = {
    (BASE, J912): '9776bfc144fd2c616028ddb791aefd5c3df2dd36',
    (OURS, J912): '9776bfc144fd2c616028ddb791aefd5c3df2dd36',
    (THEIRS2, J912): '2fb9328d40c02df0682af9e23f4cde273cd2d5e7',
    (CODEX, J912): '6bf02bd484c44783cd9e544528ccfd5e3bf49d66',
    (CODEX, JCONT): '2efb59cd345e5432ebb6d20ac1e1b4d1c0efd441',
}


def git(*args: str) -> bytes:
    return subprocess.check_output(['git', '-C', REPO, *args])


def blob(ref: str, path: str) -> bytes:
    got = git('rev-parse', f'{ref}:{path}').decode().strip()
    want = EXPECT[(ref, path)]
    if got != want:
        sys.exit(f'REFUSE: {ref}:{path} is blob {got}, expected {want}')
    return git('show', f'{ref}:{path}')


def git_blob_id(data: bytes) -> str:
    return hashlib.sha1(b'blob %d\0' % len(data) + data).hexdigest()


def udiff(a: bytes, b: bytes, la: str, lb: str, n: int = 3) -> str:
    return ''.join(difflib.unified_diff(a.decode().splitlines(True), b.decode().splitlines(True), la, lb, n=n))


def build() -> dict:
    base, ours = blob(BASE, J912), blob(OURS, J912)
    theirs, codex = blob(THEIRS2, J912), blob(CODEX, J912)
    note = (HERE / 'journal-src/session-912.note-2026-10-05.md').read_bytes()
    banner = (HERE / 'journal-src/mac-continuation.banner-2026-10-05.md').read_bytes()
    cont = blob(CODEX, JCONT)

    # --- the three-way shape, proved rather than asserted in prose -----------
    assert base == ours, 'local line changed session-912.md after BASE'
    assert codex.startswith(theirs), 'CODEX is not THEIRS2 plus an append'
    codex_tail = codex[len(theirs):]
    assert codex_tail.count(b'\n') == 30, codex_tail.count(b'\n')
    assert note.startswith(b'\n---\n') and note.endswith(b'\n') and not note.endswith(b'\n\n')
    assert banner.startswith(b'> **Provenance (merged 2026-10-05).**') and banner.endswith(b'\n\n')
    assert banner.count(b'\n') == 2, 'banner must be one paragraph plus one blank line'

    merged912 = codex + note
    mergedcont = banner + cont

    bl, tl = base.decode().splitlines(True), theirs.decode().splitlines(True)
    sm = difflib.SequenceMatcher(None, bl, tl, autojunk=False)
    removed = [l for tag, i1, i2, _, _ in sm.get_opcodes() if tag in ('replace', 'delete') for l in bl[i1:i2]]
    added_n = sum(j2 - j1 for tag, _, _, j1, j2 in sm.get_opcodes() if tag in ('replace', 'insert'))
    # Every line the Mac seat removed from the closed journal is quoted verbatim in the note.
    note_text = note.decode()
    quoted = [l[2:] if l.startswith('> ') else l for l in note_text.splitlines(True)]
    missing = [l for l in removed if l not in quoted]
    assert not missing, ('removed BASE lines not quoted verbatim in the note', missing)
    # Nothing of THEIRS2 or CODEX is lost or altered: both are byte prefixes.
    assert merged912.startswith(theirs) and merged912.startswith(codex)
    assert mergedcont.endswith(cont) and mergedcont[len(banner):] == cont

    return dict(base=base, theirs=theirs, codex=codex, note=note, banner=banner, cont=cont,
                merged912=merged912, mergedcont=mergedcont, removed=removed, added_n=added_n,
                codex_tail=codex_tail)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--out', type=Path, default=HERE)
    args = ap.parse_args()
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=True)
    b = build()
    (out / 'session-912.merged.md').write_bytes(b['merged912'])
    (out / 'mac-continuation-912-2026-09-28.merged.md').write_bytes(b['mergedcont'])
    tw = out / 'three-way'
    tw.mkdir(exist_ok=True)
    (tw / '1-BASE_to_THEIRS2.diff').write_text(udiff(b['base'], b['theirs'], f'BASE {BASE} (= OURS {OURS})', f'THEIRS2 {THEIRS2}'))
    (tw / '2-THEIRS2_to_CODEX.diff').write_text(udiff(b['theirs'], b['codex'], f'THEIRS2 {THEIRS2}', f'CODEX {CODEX}'))
    (tw / '3-CODEX_to_MERGED.diff').write_text(udiff(b['codex'], b['merged912'], f'CODEX {CODEX}', 'MERGED (R3)'))
    (tw / '4-BASE_to_MERGED.diff').write_text(udiff(b['base'], b['merged912'], f'BASE {BASE}', 'MERGED (R3)'))
    (tw / 'removed-by-mac-seat.BASE-lines.txt').write_text(''.join(b['removed']))
    (tw / 'codex-appended-30-lines.txt').write_bytes(b['codex_tail'])
    (tw / 'continuation-CODEX_to_MERGED.diff').write_text(udiff(b['cont'], b['mergedcont'], f'CODEX {CODEX}', 'MERGED (R3)'))
    lines = lambda x: x.count(b'\n')
    summary = [
        f'session-912.md  BASE/OURS {lines(b["base"])} lines  THEIRS2 {lines(b["theirs"])}  CODEX {lines(b["codex"])}  MERGED {lines(b["merged912"])}',
        f'  BASE -> THEIRS2: {len(b["removed"])} lines removed, {b["added_n"]} lines added',
        f'  THEIRS2 -> CODEX: pure append of {lines(b["codex_tail"])} lines (CODEX starts with THEIRS2 byte for byte)',
        f'  CODEX -> MERGED: pure append of {lines(b["note"])} lines (the 2026-10-05 note)',
        f'  every one of the {len(b["removed"])} removed BASE lines is quoted verbatim in the note: yes',
        f'  merged blob id {git_blob_id(b["merged912"])}  sha256 {hashlib.sha256(b["merged912"]).hexdigest()}',
        f'mac-continuation-912-2026-09-28.md  CODEX {lines(b["cont"])} lines  MERGED {lines(b["mergedcont"])} (banner: 1 paragraph + 1 blank line)',
        f'  merged blob id {git_blob_id(b["mergedcont"])}  sha256 {hashlib.sha256(b["mergedcont"]).hexdigest()}',
    ]
    (tw / 'SUMMARY.txt').write_text('\n'.join(summary) + '\n')
    print('\n'.join(summary))
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
