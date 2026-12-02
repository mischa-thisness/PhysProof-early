#!/usr/bin/env python3
"""Keep personal and operational records out of this public repository.

Two checks, both offline:

1. Deny list of paths. Nothing under these paths may be added or modified:
       META/migrated-context/     imported agent memories and chat digests
       JOURNAL/activity-archive/  rotated daemon activity logs
       .claude/sessions/          per-machine agent session logs
       report.html                local usage report
   They are also listed in .gitignore; this check catches `git add -f`.

2. Private network addresses. Lines being added must not contain an RFC 1918
   IPv4 address (10/8, 172.16/12, 192.168/16) or a shared-address-space one
   (100.64/10, used for tailnet and CGNAT hosts). Write `<lan-ip>` instead.

Usage:
  python3 scripts/check-private-paths.py            # staged changes (pre-commit)
  python3 scripts/check-private-paths.py --tree     # every tracked path (CI)

Exit 0 when clean, 1 on a finding, 2 when git could not be queried.
Bypass, for a deliberate and reviewed exception only:
  SKIP_PRIVATE_PATH_CHECK=1     skips both checks
  SKIP_PRIVATE_ADDRESS_CHECK=1  skips the address check only
"""
from __future__ import annotations

import os
import re
import subprocess
import sys

DENIED_PREFIXES = (
    "META/migrated-context/",
    "JOURNAL/activity-archive/",
    ".claude/sessions/",
)
DENIED_FILES = ("report.html",)

# Four dotted octets in a private range, not embedded in a longer dotted
# number or identifier (so `v10.1.2.3` and `1.10.0.0.1` do not match).
_PRIVATE_RE = re.compile(
    r"(?<![\w.])"
    r"(?:10\.\d{1,3}|192\.168|172\.(?:1[6-9]|2\d|3[01])"
    r"|100\.(?:6[4-9]|[7-9]\d|1[01]\d|12[0-7]))"
    r"\.\d{1,3}\.\d{1,3}"
    r"(?![\w]|\.\d)"
)
# Shared-address-space (100.64/10) addresses that are the same on every
# tailnet and identify nothing (the MagicDNS resolver).
_PUBLIC_SERVICE_ADDRESSES = frozenset({".".join(["100"] * 4)})


def is_denied_path(path: str) -> bool:
    """True when `path` (repo-relative, forward slashes) is on the deny list."""
    path = path.replace("\\", "/").lstrip("/")
    if path.startswith("./"):
        path = path[2:]
    return path in DENIED_FILES or path.startswith(DENIED_PREFIXES)


def denied_paths(paths) -> list[str]:
    return sorted({p for p in paths if p and is_denied_path(p)})


def find_private_addresses(text: str) -> list[str]:
    """Private-range IPv4 addresses in `text` (octets validated to 0-255)."""
    found = []
    for m in _PRIVATE_RE.finditer(text):
        if m.group(0) in _PUBLIC_SERVICE_ADDRESSES:
            continue
        if all(int(octet) <= 255 for octet in m.group(0).split(".")):
            found.append(m.group(0))
    return found


def scan_added_lines(diff_text: str) -> list[tuple[str, int]]:
    """(path, line number) for each added line of a unified diff that holds a
    private address. The address itself is never returned or printed."""
    hits: list[tuple[str, int]] = []
    path = None
    lineno = 0
    old_left = new_left = 0  # lines still owed by the current hunk
    # Split on "\n" only: str.splitlines() also breaks on form feeds and other
    # separators that can sit inside one diff line.
    for line in diff_text.split("\n"):
        line = line.rstrip("\r")
        if old_left > 0 or new_left > 0:
            # Hunk body. Content such as "++ xs" or "-- note" shows up here as
            # "+++ xs" / "--- note" and must not be read as a file header.
            if line.startswith("+"):
                if path is not None and find_private_addresses(line[1:]):
                    hits.append((path, lineno))
                lineno += 1
                new_left -= 1
            elif line.startswith("-"):
                old_left -= 1
            elif line.startswith(" "):
                lineno += 1
                old_left -= 1
                new_left -= 1
            # "\ No newline at end of file" counts for neither side.
            continue
        if line.startswith("+++ "):
            target = line[4:].strip().strip('"')
            path = None if target == "/dev/null" else (
                target[2:] if target.startswith("b/") else target)
            continue
        m = re.match(r"@@ -\d+(?:,(\d+))? \+(\d+)(?:,(\d+))? @@", line)
        if m:
            old_left = int(m.group(1)) if m.group(1) is not None else 1
            lineno = int(m.group(2))
            new_left = int(m.group(3)) if m.group(3) is not None else 1
    return hits


def _git(*args: str) -> str:
    proc = subprocess.run(["git", *args], capture_output=True)
    if proc.returncode != 0:
        sys.stderr.write(proc.stderr.decode("utf-8", "replace"))
        raise RuntimeError("git " + " ".join(args) + " failed")
    return proc.stdout.decode("utf-8", "replace")


def main(argv: list[str]) -> int:
    if os.environ.get("SKIP_PRIVATE_PATH_CHECK") == "1":
        print("private-path check: skipped (SKIP_PRIVATE_PATH_CHECK=1)")
        return 0
    tree = "--tree" in argv
    try:
        if tree:
            paths = _git("ls-files", "-z").split("\0")
            diff = ""
        else:
            paths = _git("diff", "--cached", "--name-only", "-z",
                         "--diff-filter=ACMR").split("\0")
            diff = ""
            if os.environ.get("SKIP_PRIVATE_ADDRESS_CHECK") != "1":
                diff = _git("diff", "--cached", "-U0", "--no-color",
                            "--no-ext-diff", "--diff-filter=ACMR")
    except (RuntimeError, OSError) as exc:
        print(f"private-path check: cannot query git ({exc})", file=sys.stderr)
        return 2

    bad_paths = denied_paths(paths)
    bad_lines = scan_added_lines(diff)
    if not bad_paths and not bad_lines:
        return 0

    out = sys.stderr
    print("private-path check FAILED: this repository is public.", file=out)
    if bad_paths:
        print("  Paths that must not be tracked (see .gitignore):", file=out)
        for p in bad_paths[:20]:
            print(f"    {p}", file=out)
        if len(bad_paths) > 20:
            print(f"    ... and {len(bad_paths) - 20} more", file=out)
        print("  Unstage them: git restore --staged <path>", file=out)
    if bad_lines:
        print("  Added lines containing a private network address "
              "(write <lan-ip> instead):", file=out)
        for p, n in bad_lines[:20]:
            print(f"    {p}:{n}", file=out)
        if len(bad_lines) > 20:
            print(f"    ... and {len(bad_lines) - 20} more", file=out)
        print("  False positive? SKIP_PRIVATE_ADDRESS_CHECK=1 git commit ...",
              file=out)
    return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
