#!/usr/bin/env python3
"""check-orphans.py — find scripts with no callers anywhere in the project.

Walks `scripts/` (excluding `scripts/archive/`) and for each script checks
whether its filename is referenced by any other file in the project. The
reference can be via:

- Direct call:           `bash scripts/foo.sh`, `python3 scripts/foo.py`
- Python subprocess:     `run_helper("foo.py", ...)`, `subprocess.run([...])`
- Conditional guard:     `if [ -f "$DIR/foo.py" ]; then ...`
- Dashboard/JS import:   `import ... from '..../foo.js'`
- Doc mention:           `scripts/foo.sh` in CLAUDE.md, docs/*.md
- Hook invocation:       .githooks/* calls

This is the multi-source checker that session 309's audit exercise
exposed as necessary: a naive grep-in-Makefile-only scan produced 8
false-positive "orphan" claims out of 13. The key realization was
that orphan-detection needs to search every file type, not just the
Makefile.

Usage:
    python3 scripts/check-orphans.py              # summary list
    python3 scripts/check-orphans.py --verbose    # also show callers
    python3 scripts/check-orphans.py --json       # machine-readable

Exit 0 always — orphans are information, not failures. Use for audits.
"""

from __future__ import annotations

import json
import os
import sys
from pathlib import Path

PROJECT_DIR = Path(__file__).resolve().parent.parent

SEARCH_EXTENSIONS = {
    ".py", ".sh", ".md", ".json", ".js", ".ts", ".toml",
    ".yaml", ".yml", ".bib", ".tex", ".html", ".mjs",
}
SEARCH_FILENAMES = {"Makefile", "makefile"}

EXCLUDE_DIRS = {
    "node_modules", ".git", "dist", ".lake", ".claude-cache",
    ".next", "__pycache__", ".pytest_cache", "scripts/archive",
}


def walk_scripts() -> list[Path]:
    """Every .py / .sh under scripts/, excluding archive/."""
    scripts_dir = PROJECT_DIR / "scripts"
    result: list[Path] = []
    for path in scripts_dir.rglob("*"):
        if not path.is_file():
            continue
        if "archive" in path.parts:
            continue
        if path.suffix in (".py", ".sh"):
            result.append(path)
    return sorted(result)


def walk_search_files() -> list[Path]:
    """Every file we should grep for references."""
    out: list[Path] = []
    for root, dirs, files in os.walk(PROJECT_DIR):
        rel_root = os.path.relpath(root, PROJECT_DIR)
        dirs[:] = [d for d in dirs if d not in EXCLUDE_DIRS]
        if any(excl in rel_root for excl in ("scripts/archive", "node_modules", ".lake")):
            continue
        for fname in files:
            fpath = Path(root) / fname
            if fpath.suffix in SEARCH_EXTENSIONS or fname in SEARCH_FILENAMES:
                out.append(fpath)
    return out


def find_callers(script: Path, search_files: list[Path]) -> list[Path]:
    """Return every file that references this script by name."""
    name = script.name
    rel = script.relative_to(PROJECT_DIR).as_posix()
    # Patterns — first match wins per file.
    needles = (name, rel, f"./{rel}")

    callers: list[Path] = []
    for f in search_files:
        if f == script:
            continue
        try:
            content = f.read_text(errors="ignore")
        except (IOError, OSError):
            continue
        if any(n in content for n in needles):
            callers.append(f)
    return callers


def main() -> int:
    verbose = "--verbose" in sys.argv
    as_json = "--json" in sys.argv

    scripts = walk_scripts()
    search_files = walk_search_files()

    results: list[dict] = []
    orphans: list[Path] = []
    for s in scripts:
        callers = find_callers(s, search_files)
        rel = s.relative_to(PROJECT_DIR).as_posix()
        info = {
            "script": rel,
            "caller_count": len(callers),
            "callers": [c.relative_to(PROJECT_DIR).as_posix() for c in callers[:5]],
        }
        results.append(info)
        if not callers:
            orphans.append(s)

    if as_json:
        print(json.dumps({
            "scripts_checked": len(scripts),
            "search_files": len(search_files),
            "orphans": [o.relative_to(PROJECT_DIR).as_posix() for o in orphans],
            "results": results,
        }, indent=2))
        return 0

    print(f"Checked {len(scripts)} scripts against {len(search_files)} files.")
    print()
    if orphans:
        print(f"Orphans ({len(orphans)}) — no references anywhere:")
        for o in orphans:
            print(f"  {o.relative_to(PROJECT_DIR).as_posix()}")
    else:
        print("No orphans found.")

    if verbose:
        print()
        print("Caller counts per script (non-orphans):")
        for r in sorted(results, key=lambda x: x["caller_count"]):
            if r["caller_count"] == 0:
                continue
            sample = ", ".join(r["callers"][:3])
            print(f"  {r['caller_count']:>3}  {r['script']}  ({sample})")

    return 0


if __name__ == "__main__":
    sys.exit(main())
