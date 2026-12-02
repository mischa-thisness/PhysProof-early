#!/usr/bin/env python3
"""Keep bulk build output out of the tracked evidence archive.

The META/ and JOURNAL/ archives make up most of the repository's size, mainly
full build logs, console captures, gzip bundles and Lean build products. This
check rejects NEW files of those kinds; files already tracked are untouched.

Rejected when added:
  *.olean, *.ilean                   anywhere (Lean build products)
  *.log, *.console, *.gz             under META/ or JOURNAL/
  any file over 1 MiB                under META/ or JOURNAL/
A rename or copy is rejected when its new path breaks a rule its old path did
not (moving a log into META/), and a modification under META/ or JOURNAL/ is
rejected when it grows a file past 1 MiB. Other changes to existing files pass.

Keep the evidence small instead: record the command, exit code, the final
lines that matter and the SHA-256 of the full log in the receipt, and keep
the full log outside git. A path that genuinely must be tracked can be added
to scripts/repo-size-allowlist.txt (one glob per line, `*` matches across
directories, `#` starts a comment) in a reviewed commit.

Usage:
  python3 scripts/check-repo-size.py                  # staged changes (pre-commit)
  python3 scripts/check-repo-size.py --range A..B     # files added in A..B (CI)

Exit 0 when clean, 1 on a finding, 2 when git could not be queried (including
a blob whose size cannot be read, so a missing object never passes as 0 bytes).
Bypass, for a deliberate and reviewed exception only:
  SKIP_REPO_SIZE_CHECK=1
"""
from __future__ import annotations

import fnmatch
import os
import subprocess
import sys

ARCHIVES = ("META/", "JOURNAL/")
ANYWHERE_SUFFIXES = (".olean", ".ilean")
ARCHIVE_SUFFIXES = (".log", ".console", ".gz")
MAX_BYTES = 1024 * 1024
ALLOWLIST = "scripts/repo-size-allowlist.txt"


def load_allowlist(text: str) -> list[str]:
    patterns = []
    for line in text.splitlines():
        line = line.split("#", 1)[0].strip()
        if line:
            patterns.append(line)
    return patterns


def allowed(path: str, patterns: list[str]) -> bool:
    return any(fnmatch.fnmatchcase(path, p) for p in patterns)


def violation(path: str, size: int) -> str | None:
    """Why adding `path` with `size` bytes is rejected, or None."""
    lower = path.lower()
    if lower.endswith(ANYWHERE_SUFFIXES):
        return "Lean build product"
    # Case-insensitive: `meta/x.log` lands in META/ on Windows and macOS.
    if not lower.startswith(tuple(a.lower() for a in ARCHIVES)):
        return None
    if lower.endswith(ARCHIVE_SUFFIXES):
        return "bulk log/archive under " + path.split("/", 1)[0] + "/"
    if size > MAX_BYTES:
        return f"{size / 2**20:.1f} MiB under " + path.split("/", 1)[0] + "/"
    return None


def parse_raw(raw: bytes) -> list[tuple[str, str, str, str, str]]:
    """(status letter, old path, new path, old blob, new blob) for each change
    in `git diff --raw -z` output; deletions and submodules are skipped."""
    fields = raw.split(b"\0")
    changes, i = [], 0
    while i < len(fields) - 1:
        meta = fields[i].decode()
        if not meta.startswith(":"):
            i += 1
            continue
        parts = meta[1:].split()
        status = parts[4][0]
        old = fields[i + 1].decode("utf-8", "surrogateescape")
        if status in "RC":
            new = fields[i + 2].decode("utf-8", "surrogateescape")
            i += 3
        else:
            new = old
            i += 2
        if status == "D" or parts[1] == "160000":
            continue
        changes.append((status, old, new, parts[2], parts[3]))
    return changes


def change_violation(change: tuple[str, str, str, str, str],
                     sizes: dict[str, int]) -> str | None:
    """Why this change is rejected, or None. `sizes` must cover its blobs."""
    status, old, new, old_blob, new_blob = change
    size = sizes[new_blob]
    why = violation(new, size)
    if status in "AT":
        return why
    if status in "RC":
        # Moving or copying a bulk file into the archive, or renaming a file
        # to a bulk suffix there, adds it to the archive.
        return why if why and violation(old, sizes[old_blob]) is None else None
    # Modified: only growth across the size limit inside the archive counts.
    if why and size > MAX_BYTES and sizes[old_blob] <= MAX_BYTES:
        return why + " (grew past 1 MiB)"
    return None


def _git(*args: str, data: bytes | None = None) -> bytes:
    proc = subprocess.run(["git", *args], input=data, capture_output=True)
    if proc.returncode != 0:
        sys.stderr.write(proc.stderr.decode("utf-8", "replace"))
        raise RuntimeError("git " + " ".join(args[:2]) + " failed")
    return proc.stdout


def blob_sizes(blobs: list[str]) -> dict[str, int]:
    if not blobs:
        return {}
    out = _git("cat-file", "--batch-check",
               data="".join(b + "\n" for b in blobs).encode())
    sizes = {}
    for line in out.decode().splitlines():
        parts = line.split()
        if len(parts) == 3 and parts[2].isdigit():
            sizes[parts[0]] = int(parts[2])
    return sizes


def main(argv: list[str]) -> int:
    if os.environ.get("SKIP_REPO_SIZE_CHECK") == "1":
        print("repo-size check: skipped (SKIP_REPO_SIZE_CHECK=1)")
        return 0
    try:
        if "--range" in argv:
            spec = argv[argv.index("--range") + 1]
            head = spec.split("..")[-1] or "HEAD"
            raw = _git("diff", "--raw", "-z", "-M", "--no-abbrev", spec)
            allow_text = subprocess.run(["git", "show", head + ":" + ALLOWLIST],
                                        capture_output=True).stdout
        else:
            raw = _git("diff", "--cached", "--raw", "-z", "-M", "--no-abbrev")
            # The staged allowlist is the one that counts, so an exception is
            # reviewed with the file it admits. Missing allowlist: no entries.
            allow_text = subprocess.run(["git", "show", ":" + ALLOWLIST],
                                        capture_output=True).stdout
    except (RuntimeError, OSError, IndexError) as exc:
        print(f"repo-size check: cannot query git ({exc})", file=sys.stderr)
        return 2

    patterns = load_allowlist(allow_text.decode("utf-8", "replace"))
    changes = parse_raw(raw)
    needed = sorted({b for c in changes for b in (c[3], c[4]) if b.strip("0")})
    try:
        sizes = blob_sizes(needed)
    except (RuntimeError, OSError) as exc:
        print(f"repo-size check: cannot query git ({exc})", file=sys.stderr)
        return 2
    missing = [b for b in needed if b not in sizes]
    if missing:
        # Never read an unavailable blob (partial clone, missing object) as
        # 0 bytes: that would let any large file through.
        print(f"repo-size check: cannot read the size of {len(missing)} "
              f"blob(s), e.g. {missing[0]}", file=sys.stderr)
        return 2
    sizes.update({b: 0 for c in changes for b in (c[3], c[4]) if not b.strip("0")})
    bad = []
    for change in changes:
        path = change[2]
        why = change_violation(change, sizes)
        if why and not allowed(path, patterns):
            bad.append((path, why))
    if not bad:
        return 0
    out = sys.stderr
    print("repo-size check FAILED: bulk files added to the tracked archive.", file=out)
    for path, why in bad[:30]:
        print(f"    {path}  ({why})", file=out)
    if len(bad) > 30:
        print(f"    ... and {len(bad) - 30} more", file=out)
    print("  Record the command, exit code, key lines and the log's SHA-256 in", file=out)
    print("  the receipt and keep the full log outside git; or add a reviewed", file=out)
    print(f"  glob to {ALLOWLIST}. Bypass: SKIP_REPO_SIZE_CHECK=1", file=out)
    return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
