#!/usr/bin/env python3
"""Lint ratchet: a change may not add ruff or shellcheck findings.

The tooling predates any linter, so a clean run over the whole tree is not a
useful gate. The baseline is instead the base revision itself: for every
Python and shell file the range adds, modifies or renames, the findings per
rule code are counted at the base and at HEAD, and the check fails only when
a count rises. Untouched files are never linted, and fixing old findings is
always allowed.

Rules come from [tool.ruff] in pyproject.toml and from .shellcheckrc;
shellcheck runs at --severity=warning. Paths excluded by [tool.ruff] are
skipped for Python.

Usage:
  python3 scripts/lint-ratchet.py --range BASE..HEAD   # CI: HEAD^1..HEAD on a PR
  python3 scripts/lint-ratchet.py                      # staged changes vs HEAD

Tools: `ruff` and `shellcheck` on PATH, or the RUFF and SHELLCHECK variables.
A missing tool is an error (exit 2) unless --skip-missing is given, which is
meant for local use only. Exit 0 when no count rose, 1 when one did.
"""
from __future__ import annotations

import argparse
import json
import os
import shlex
import shutil
import subprocess
import sys
import tempfile
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SHELL_SEVERITY = "warning"


def git(*args: str, text: bool = True) -> str | bytes:
    return subprocess.run(["git", *args], cwd=ROOT, check=True, capture_output=True, text=text).stdout


def changed_files(rng: str | None) -> list[tuple[str | None, str]]:
    """(old path or None, new path) for files added, modified, copied or renamed."""
    args = ["diff", "--name-status", "-z", "-M", "--diff-filter=ACMR"]
    args += [rng] if rng else ["--cached"]
    fields = git(*args).split("\0")
    out: list[tuple[str | None, str]] = []
    i = 0
    while i < len(fields) and fields[i]:
        status = fields[i]
        if status[0] in "RC":
            old, new = fields[i + 1], fields[i + 2]
            out.append((old if status[0] == "R" else None, new))
            i += 3
        else:
            path = fields[i + 1]
            out.append((None if status[0] == "A" else path, path))
            i += 2
    return out


def blob(rev: str | None, path: str) -> bytes | None:
    """File contents at `rev`, or the index when rev is None; None if absent."""
    spec = f"{rev}:{path}" if rev else f":{path}"
    try:
        return git("show", spec, text=False)
    except subprocess.CalledProcessError:
        return None


def kind(path: str, data: bytes) -> str | None:
    if path.endswith(".py"):
        return "python"
    if path.endswith((".sh", ".bash")):
        return "shell"
    first = data.split(b"\n", 1)[0]
    if first.startswith(b"#!"):
        if b"python" in first:
            return "python"
        if any(s in first for s in (b"/sh", b"bash", b"env sh")):
            return "shell"
    return None


def ruff_counts(tool: list[str], files: dict[str, Path]) -> dict[str, Counter]:
    """Findings per rule code, keyed by repository path."""
    if not files:
        return {}
    by_real = {str(p.resolve()): rel for rel, p in files.items()}
    proc = subprocess.run(
        [*tool, "check", "--no-cache", "--exit-zero", "--output-format=json",
         "--config", str(ROOT / "pyproject.toml"), *[str(p) for p in files.values()]],
        cwd=ROOT, capture_output=True, text=True)
    if proc.returncode != 0:
        raise RuntimeError(f"ruff failed: {proc.stderr.strip()}")
    counts: dict[str, Counter] = {rel: Counter() for rel in files}
    for item in json.loads(proc.stdout or "[]"):
        rel = by_real.get(str(Path(item["filename"]).resolve()))
        if rel is not None:
            counts[rel][item.get("code") or "syntax-error"] += 1
    return counts


def shellcheck_counts(tool: list[str], files: dict[str, Path]) -> dict[str, Counter]:
    counts: dict[str, Counter] = {}
    for rel, path in files.items():
        # One file per call so a parse failure is attributed to its file.
        proc = subprocess.run(
            [*tool, "--format=json1", f"--severity={SHELL_SEVERITY}", str(path)],
            cwd=ROOT, capture_output=True, text=True)
        if proc.returncode not in (0, 1):
            raise RuntimeError(f"shellcheck failed on {rel}: {proc.stderr.strip()}")
        c: Counter = Counter()
        for item in json.loads(proc.stdout or '{"comments": []}').get("comments", []):
            c[f"SC{item['code']}"] += 1
        counts[rel] = c
    return counts


def ruff_excluded(tool: list[str], path: str) -> bool:
    """True when [tool.ruff] excludes `path` (ruff prints nothing for it)."""
    proc = subprocess.run(
        [*tool, "check", "--show-files", "--force-exclude", "--config", str(ROOT / "pyproject.toml"), path],
        cwd=ROOT, capture_output=True, text=True)
    return not proc.stdout.strip()


def find_tool(env: str, name: str) -> list[str] | None:
    """Command for a linter: $ENV (split like a shell word list) or `name` on PATH."""
    if os.environ.get(env):
        return shlex.split(os.environ[env])
    found = shutil.which(name)
    return [found] if found else None


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
    ap.add_argument("--range", help="BASE..HEAD; default: staged changes against HEAD")
    ap.add_argument("--skip-missing", action="store_true", help="skip a linter that is not installed")
    args = ap.parse_args(argv)

    if args.range:
        if ".." not in args.range:
            ap.error("--range must be BASE..HEAD")
        base, head = args.range.split("..", 1)
        head = head or "HEAD"
    else:
        base, head = "HEAD", None

    tools = {"python": find_tool("RUFF", "ruff"), "shell": find_tool("SHELLCHECK", "shellcheck")}
    for lang, tool in tools.items():
        if tool is None:
            name = "ruff" if lang == "python" else "shellcheck"
            if not args.skip_missing:
                print(f"lint-ratchet: {name} not found (set {name.upper()} or install it)", file=sys.stderr)
                return 2
            print(f"lint-ratchet: {name} not found, skipping {lang} files", file=sys.stderr)

    try:
        pairs = changed_files(args.range)
    except subprocess.CalledProcessError as exc:
        print(f"lint-ratchet: git diff failed: {exc.stderr.strip()}", file=sys.stderr)
        return 2

    rose: list[str] = []
    with tempfile.TemporaryDirectory(prefix="lint-ratchet-") as tmp:
        groups: dict[str, dict[str, tuple[Path, Path | None]]] = {"python": {}, "shell": {}}
        for old, new in pairs:
            data = blob(head, new)
            if data is None:
                continue
            lang = kind(new, data)
            if lang is None or tools[lang] is None:
                continue
            if lang == "python" and ruff_excluded(tools["python"], new):
                continue
            # Keep the repository-relative path (and file name) so rules that
            # depend on it behave the same at both revisions.
            head_path = Path(tmp, "head", new)
            head_path.parent.mkdir(parents=True, exist_ok=True)
            head_path.write_bytes(data)
            base_path = None
            old_data = blob(base, old) if old else None
            if old_data is not None:
                base_path = Path(tmp, "base", new)
                base_path.parent.mkdir(parents=True, exist_ok=True)
                base_path.write_bytes(old_data)
            groups[lang][new] = (head_path, base_path)

        for lang, files in groups.items():
            if not files:
                continue
            count = ruff_counts if lang == "python" else shellcheck_counts
            try:
                after = count(tools[lang], {rel: h for rel, (h, _) in files.items()})
                before = count(tools[lang], {rel: b for rel, (_, b) in files.items() if b is not None})
            except (RuntimeError, ValueError) as exc:
                print(f"lint-ratchet: {exc}", file=sys.stderr)
                return 2
            for rel in sorted(files):
                was, now = before.get(rel, Counter()), after.get(rel, Counter())
                for code in sorted(now):
                    if now[code] > was[code]:
                        rose.append(f"{rel}: {code} {was[code]} -> {now[code]}")

    if rose:
        print("lint-ratchet: new findings (run ruff / shellcheck on these files):")
        for line in rose:
            print(f"  {line}")
        return 1
    print(f"lint-ratchet: ok ({len(pairs)} changed file(s), no new findings)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
