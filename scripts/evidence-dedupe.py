#!/usr/bin/env python3
"""Remove byte-identical copies and Lean build binaries from the evidence archive.

The META/ and JOURNAL/ archives hold many files that git stores once but every
checkout writes several times (the same log saved as `fresh-build.log` and
`fresh-build-console.log`, identical before/after snapshots), plus compiled
Lean artifacts (.olean/.ilean) that are build products, not evidence.

This tool removes them from the tree without losing verifiability:

* A duplicate copy is removed only when nothing in the repository names it.
  A path counts as referenced when the full path, or any trailing part of it
  with two or more components (`integration/build.json`), occurs in any
  tracked text file, or when its bare file name occurs in a text file inside
  the same top-level `META/<record>/` (or `JOURNAL/`) directory. At least one
  copy of every group is always kept.
* .olean/.ilean files are removed regardless; they can be rebuilt.
* Every removed path is recorded in data/removed-evidence-manifest.json with
  its SHA-256, size, git blob id and the path of the identical copy that was
  kept. `git cat-file blob <git_blob> > <path>` restores a file from history.

Usage:
  python3 scripts/evidence-dedupe.py --plan     # report what would be removed
  python3 scripts/evidence-dedupe.py --apply    # git rm + update the manifest
  python3 scripts/evidence-dedupe.py --verify   # manifest still holds (CI)

History is not rewritten; the blobs stay in the pack until the owner decides
to run git-filter-repo or move the archive elsewhere.
"""
from __future__ import annotations

import argparse
import collections
import hashlib
import json
import os
import re
import subprocess
import sys
import threading
from pathlib import PurePosixPath

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MANIFEST = "data/removed-evidence-manifest.json"
# Only META/ is deduplicated. JOURNAL/ files are read by naming convention
# (session-NNN.svg / session-NNN.mobile.svg), which no text search can see.
ARCHIVES = ("META/",)
# Paths that code reads through a glob rather than by name. Never removed.
PROTECTED = (
    "META/*/publication-receipt.json",
    "META/claude-project/*.md",
    "META/openai-math-review-2026-10-06/receipts/*",
    "META/openai-math-review-2026-10-06/units/*/*.jsonl",
)
BINARY_SUFFIXES = (".olean", ".ilean")
# A text file naming more tracked paths than this is a tree inventory.
INVENTORY_LIMIT = int(os.environ.get("EVIDENCE_INVENTORY_LIMIT", "1000"))


def _git(*args: str, data: bytes | None = None) -> bytes:
    proc = subprocess.run(["git", *args], cwd=ROOT, input=data,
                          capture_output=True)
    if proc.returncode not in (0, 1) or (proc.returncode == 1 and proc.stderr):
        sys.stderr.write(proc.stderr.decode("utf-8", "replace"))
        raise RuntimeError("git " + " ".join(args[:3]) + " failed")
    return proc.stdout


def tracked_blobs() -> dict[str, tuple[str, int]]:
    """path -> (blob id, size) for every regular file in the index."""
    out = _git("ls-files", "-s", "-z")
    entries = {}
    for rec in out.split(b"\0"):
        if not rec:
            continue
        meta, path = rec.split(b"\t", 1)
        mode, blob, _stage = meta.split()
        if mode not in (b"100644", b"100755"):
            continue
        entries[path.decode("utf-8", "surrogateescape")] = blob.decode()
    sizes = {}
    batch = "".join(b + "\n" for b in set(entries.values())).encode()
    for line in _git("cat-file", "--batch-check", data=batch).decode().splitlines():
        blob, _typ, size = line.split()
        sizes[blob] = int(size)
    return {p: (b, sizes[b]) for p, b in entries.items()}


def is_protected(path: str) -> bool:
    """True when `path` matches a PROTECTED glob (`*` stays within one part)."""
    pure = PurePosixPath(path)
    return any(len(pure.parts) == len(PurePosixPath(g).parts) and pure.match(g)
               for g in PROTECTED)


def suffixes(path: str) -> list[str]:
    parts = PurePosixPath(path).parts
    return ["/".join(parts[i:]) for i in range(len(parts) - 1)]


def record_root(path: str) -> str:
    parts = path.split("/")
    return "/".join(parts[:2]) + "/" if parts[0] == "META" and len(parts) > 2 else parts[0] + "/"


_TOKEN = re.compile(rb"[A-Za-z0-9_.+@~/-]+")


def iter_blobs(blob_ids):
    """Stream (blob id, bytes) pairs from one `git cat-file --batch`."""
    proc = subprocess.Popen(["git", "cat-file", "--batch"], cwd=ROOT,
                            stdin=subprocess.PIPE, stdout=subprocess.PIPE)
    feeder = threading.Thread(target=lambda: (
        proc.stdin.write("".join(b + "\n" for b in blob_ids).encode()),
        proc.stdin.close()), daemon=True)
    feeder.start()
    out = proc.stdout
    for _ in blob_ids:
        header = out.readline().split()
        size = int(header[2])
        body = out.read(size)
        out.read(1)
        yield header[0].decode(), body
    out.close()
    proc.wait()


def find_references(blobs, multi: set[str], by_root: dict[str, set[str]]):
    """Scan every tracked text file once for path-like tokens.

    Returns (multi-component paths/suffixes named anywhere,
             {record root: bare file names named inside that record})."""
    referenced: set[str] = set()
    named: dict[str, set[str]] = collections.defaultdict(set)
    paths_of = collections.defaultdict(list)
    for path, (blob, _size) in blobs.items():
        paths_of[blob].append(path)
    for blob, body in iter_blobs(sorted(paths_of)):
        if b"\0" in body[:8000]:
            continue  # binary
        roots = {record_root(p) for p in paths_of[blob]}
        local = set().union(*(by_root.get(r, ()) for r in roots))
        found: set[str] = set()
        found_named: set[tuple[str, str]] = set()
        full_paths = 0
        for token in set(_TOKEN.findall(body)):
            text = token.decode("utf-8", "replace").strip(".")
            if text in blobs:
                full_paths += 1
            parts = text.split("/")
            for i in range(len(parts)):
                s = "/".join(parts[i:])
                if s in multi:
                    found.add(s)
                elif i == len(parts) - 1 and s in local:
                    for r in roots:
                        if s in by_root.get(r, ()):
                            found_named.add((r, s))
        if full_paths > INVENTORY_LIMIT:
            # A whole-tree hash snapshot (clone-fingerprints-*.json and the
            # like) records an earlier commit; it does not depend on the
            # path still existing.
            continue
        referenced |= found
        for r, s in found_named:
            named[r].add(s)
    return referenced, named


def plan(blobs: dict[str, tuple[str, int]]):
    groups = collections.defaultdict(list)
    for path, (blob, size) in blobs.items():
        if size and path.startswith(ARCHIVES):
            groups[blob].append(path)
    removal: dict[str, str | None] = {}
    binaries = [p for p in blobs if p.endswith(BINARY_SUFFIXES)]
    dup_groups = {b: sorted(ps) for b, ps in groups.items() if len(ps) > 1}

    multi = set()
    by_root = collections.defaultdict(set)
    for paths in dup_groups.values():
        for p in paths:
            multi.add(p)
            multi.update(suffixes(p)[1:])
            by_root[record_root(p)].add(PurePosixPath(p).name)
    referenced, named = find_references(blobs, multi, by_root)

    def is_referenced(p: str) -> bool:
        if is_protected(p):
            return True
        if PurePosixPath(p).name in named.get(record_root(p), ()):
            return True
        return p in referenced or any(s in referenced for s in suffixes(p)[1:])

    for blob, paths in dup_groups.items():
        live = [p for p in paths if p not in binaries]
        if not live:
            continue
        keep = [p for p in live if is_referenced(p)]
        if not keep:
            keep = [min(live, key=lambda p: (p.count("/"), len(p), p))]
        for p in live:
            if p not in keep:
                removal[p] = keep[0]
    for p in binaries:
        removal[p] = None
    return removal


def load_manifest() -> dict:
    path = os.path.join(ROOT, MANIFEST)
    if not os.path.exists(path):
        return {"schema_version": 1, "removed": []}
    with open(path, encoding="utf-8") as fh:
        return json.load(fh)


def write_manifest(manifest: dict) -> None:
    removed = sorted(manifest.pop("removed"), key=lambda r: r["path"])
    manifest["count"] = len(removed)
    manifest["bytes"] = sum(r["size"] for r in removed)
    manifest["removed"] = removed
    os.makedirs(os.path.dirname(os.path.join(ROOT, MANIFEST)), exist_ok=True)
    with open(os.path.join(ROOT, MANIFEST), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(manifest, fh, indent=1, ensure_ascii=False)
        fh.write("\n")


def verify(blobs: dict[str, tuple[str, int]]) -> list[str]:
    problems = []
    manifest = load_manifest()
    for row in manifest.get("removed", []):
        if row["path"] in blobs:
            problems.append(f"{row['path']}: removed path is tracked again")
        kept = row.get("kept_copy")
        if kept is not None:
            if kept not in blobs:
                problems.append(f"{row['path']}: kept copy {kept} is gone")
            elif blobs[kept][0] != row["git_blob"]:
                problems.append(f"{row['path']}: kept copy {kept} no longer matches")
    return problems


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument("--plan", action="store_true")
    mode.add_argument("--apply", action="store_true")
    mode.add_argument("--verify", action="store_true")
    args = ap.parse_args(argv)
    blobs = tracked_blobs()
    if args.verify:
        problems = verify(blobs)
        for p in problems[:50]:
            print(p, file=sys.stderr)
        print(f"evidence manifest: {len(problems)} problem(s)")
        return 1 if problems else 0

    removal = plan(blobs)
    total = sum(blobs[p][1] for p in removal)
    print(f"{len(removal)} files, {total / 2**20:.1f} MiB removable "
          f"({sum(1 for k in removal.values() if k is None)} Lean binaries)")
    if args.plan:
        for p, kept in sorted(removal.items()):
            print(f"  {p}  ->  {kept or '(build product)'}")
        return 0

    digest = {blob: hashlib.sha256(body).hexdigest()
              for blob, body in iter_blobs(sorted({blobs[p][0] for p in removal}))}
    manifest = load_manifest()
    manifest.setdefault("about", (
        "Files removed from the working tree by scripts/evidence-dedupe.py. "
        "Each kept_copy is byte-identical to the removed path; Lean build "
        "binaries have none. Restore with: git cat-file blob <git_blob> > <path>"))
    manifest["removed"] = [r for r in manifest["removed"] if r["path"] not in removal]
    for p, kept in sorted(removal.items()):
        blob, size = blobs[p]
        manifest["removed"].append({
            "path": p, "sha256": digest[blob],
            "size": size, "git_blob": blob, "kept_copy": kept,
            "reason": "lean-build-binary" if kept is None else "duplicate"})
    paths = sorted(removal)
    for i in range(0, len(paths), 200):
        _git("rm", "-q", "--cached", "--", *paths[i:i + 200])
    for p in paths:
        try:
            os.remove(os.path.join(ROOT, p))
        except FileNotFoundError:
            pass  # outside the sparse checkout
    write_manifest(manifest)
    _git("add", "--", MANIFEST)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
