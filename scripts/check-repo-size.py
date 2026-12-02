#!/usr/bin/env python3
"""Keep bulk build output out of the tracked evidence archive.

The META/ and JOURNAL/ archives make up most of the repository's size, mainly
full build logs, console captures, gzip bundles and Lean build products. This
check rejects NEW files of those kinds; files already tracked are untouched.

Rejected when added (not when modified or renamed):
  *.olean, *.ilean                   anywhere (Lean build products)
  *.log, *.console, *.gz             under META/ or JOURNAL/
  any file over 1 MiB                under META/ or JOURNAL/

Keep the evidence small instead: record the command, exit code, the final
lines that matter and the SHA-256 of the full log in the receipt, and keep
the full log outside git. A path that genuinely must be tracked can be added
to scripts/repo-size-allowlist.txt (one glob per line, `*` matches across
directories, `#` starts a comment) in a reviewed commit.

Usage:
  python3 scripts/check-repo-size.py                  # staged changes (pre-commit)
  python3 scripts/check-repo-size.py --range A..B     # files added in A..B (CI)

Exit 0 when clean, 1 on a finding, 2 when git could not be queried.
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
    if not path.startswith(ARCHIVES):
        return None
    if lower.endswith(ARCHIVE_SUFFIXES):
        return "bulk log/archive under " + path.split("/", 1)[0] + "/"
    if size > MAX_BYTES:
        return f"{size / 2**20:.1f} MiB under " + path.split("/", 1)[0] + "/"
    return None


def parse_raw(raw: bytes) -> list[tuple[str, str]]:
    """(path, new blob id) for each added file in `git diff --raw -z` output."""
    fields = raw.split(b"\0")
    added, i = [], 0
    while i < len(fields) - 1:
        meta = fields[i].decode()
        if not meta.startswith(":"):
            i += 1
            continue
        parts = meta[1:].split()
        status = parts[4]
        if status[0] in "RC":
            i += 3
            continue
        path = fields[i + 1].decode("utf-8", "surrogateescape")
        i += 2
        if status == "A" and parts[1] != "160000":
            added.append((path, parts[3]))
    return added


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
        if len(parts) == 3:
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
    added = parse_raw(raw)
    sizes = blob_sizes([b for _, b in added])
    bad = []
    for path, blob in added:
        why = violation(path, sizes.get(blob, 0))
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
