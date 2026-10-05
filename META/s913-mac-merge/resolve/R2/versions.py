#!/usr/bin/env python3
"""R2 version matrix. READ-ONLY: git rev-parse / git hash-object (no -w) / git ls-files.

For every in-scope path prints the blob id at BASE, OURS, THEIRS2, CODEX, the
hash of the main checkout's working file, and the merge worktree's index entry.
Scope = non-code tracked files that differ between OURS and THEIRS2, or are dirty
in the main checkout, or were changed by OURS / CODEX since BASE, minus the
exclusion list of the unit brief.

  python3 versions.py > versions.tsv
"""
import os, re, subprocess, sys

R = "/home/mischa/projects/PhysProof"
W = "/home/mischa/projects/.physproof-merge-s913"
BASE, OURS, THEIRS2, CODEX = "93871365e", "fa82c1040", "39e63df19", "d9a7e1e9b"
EXC = re.compile(
    r"^(PhysProof/|PhysProof\.lean$|scripts/|dashboard/|tests/|docs/|heartbeats\.md$|"
    r"\.heartbeat-signals\.json$|JOURNAL/session-|JOURNAL/continuity/|JOURNAL/events/|"
    r"README\.md$|ROADMAP\.md$|CLAUDE\.md$|AGENTS\.md$|DIRECTIVES\.md$|OPERATIONS\.md$|META/)"
)


def git(repo, *a):
    return subprocess.run(["git", "-C", repo, *a], capture_output=True, text=True)


def names(*a):
    return [l for l in git(R, *a).stdout.splitlines() if l]


def blob(ref, f):
    p = git(R, "rev-parse", "--short=10", f"{ref}:{f}")
    return p.stdout.strip() if p.returncode == 0 else "-"


scope = set(names("diff", "--name-only", OURS, THEIRS2))
scope |= set(names("diff", "--name-only", BASE, OURS))
scope |= set(names("diff", "--name-only", BASE, CODEX))
dirty = set(l[3:] for l in git(R, "status", "--porcelain=v1", "--untracked-files=no").stdout.splitlines() if l)
scope |= dirty
scope = sorted(f for f in scope if not EXC.match(f))

print("path\tBASE\tOURS\tTHEIRS2\tCODEX\tMAIN_WT\tmain_dirty\tWORKTREE_INDEX")
for f in scope:
    wt = os.path.join(R, f)
    d = git(R, "hash-object", wt).stdout.strip()[:10] if os.path.isfile(wt) else "-"
    idx = " ".join(
        (l.split()[1][:10] + ("" if l.split()[2] == "0" else "#" + l.split()[2]))
        for l in git(W, "ls-files", "-s", "--", f).stdout.splitlines()
    ) or "-"
    print("\t".join([f, blob(BASE, f), blob(OURS, f), blob(THEIRS2, f), blob(CODEX, f), d,
                     "DIRTY" if f in dirty else "clean", idx]))
