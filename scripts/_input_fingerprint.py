#!/usr/bin/env python3
"""_input_fingerprint.py — input fingerprints for skip-if-unchanged producers (s920).

Two functions, one module, so every caller computes the same digest:

``fingerprint(spec, root=None)``
    The input fingerprint a slow producer records as ``inputs_fingerprint``
    in its output (DESIGN §1.3, META/s920-header-freshness/DESIGN.md). A
    producer run with ``--if-stale`` compares the fingerprint of its current
    inputs with the one recorded in its last output and exits 0 without
    writing when they are equal. Two kinds of input go in:

    * files, by metadata: ``(relative path, size, mtime_ns)`` for every path
      matched by ``spec["globs"]`` and for every path in ``spec["files"]``
      (a missing explicit file is recorded as missing, so deleting it moves
      the digest);
    * JSON stores, by content: sha256 of the canonical JSON of each store in
      ``spec["stores"]``, after the volatile stamp keys in ``VOLATILE_KEYS``
      are removed at every depth. A store entry may carry a ``project``
      callable that reduces the parsed store to the part the producer
      actually reads (for example the node edges of ``.sorry-db``), so a
      rewrite that changes nothing the producer reads does not trigger it.

    Metadata, not content, is hashed for files on purpose: it costs one
    ``stat`` per file. A checkout or a merge that bumps mtimes without
    changing bytes therefore re-runs the producer. That errs on the safe
    side: the fingerprint can trigger when nothing changed, but it cannot
    stay equal when an input changed in place (mtime_ns moves on every
    write that changes the bytes).

``tree_fingerprint(root)``
    The shared-interface digest that ``push-dashboard.sh`` records in
    ``.dashboard-last-sync.json`` (``tree_fingerprint``) and that
    ``check-dashboard-freshness.py`` recomputes to decide whether the tree
    moved between a ship and a check: sha256 over the sorted
    ``(path, size, mtime_ns)`` of ``PhysProof/**/*.lean``, ``ROADMAP.md``,
    ``heartbeats.md``, ``JOURNAL/continuity/*.json`` and
    ``docs/pillar-criteria.json``, plus the root module, build configuration,
    receipt-reader implementation and indexed build receipts with retained logs.

Both metadata digests are seat-local by construction (they contain mtimes).
They say "these are the inputs this seat measured", never "this is the revision".

Content-addressed companions (``content_fingerprint``, ``fingerprint`` with
``spec["mode"] == "content"``, and ``content_tree_fingerprint``) replace
``(size, mtime_ns)`` with Git index blob OIDs (``git ls-files -s``) for clean
tracked files and streaming SHA-256 (``hashlib.file_digest``) for modified or
untracked files, making them invariant under ``os.utime``, ``cp --reflink``,
and worktree checkout mtime shifts while moving on any 1-byte edit.

CLI (for shell callers):
    python3 scripts/_input_fingerprint.py tree [ROOT]          # print metadata tree_fingerprint
    python3 scripts/_input_fingerprint.py content-tree [ROOT]  # print content_tree_fingerprint
    python3 scripts/_input_fingerprint.py --self-test
Python callers import it:
    python3 -c 'import sys; sys.path.insert(0, "scripts"); \\
                from _input_fingerprint import tree_fingerprint; \\
                print(tree_fingerprint("."))'
"""
from __future__ import annotations

import hashlib
import importlib.util
import json
import os
import subprocess
import sys
from functools import lru_cache
from pathlib import Path
from typing import Any, Callable, Iterable

PROJECT_DIR = Path(__file__).resolve().parent.parent

# Stamp keys that change on every regeneration without changing content.
VOLATILE_KEYS = frozenset({"generated", "generated_at", "updated", "timestamp",
                           "computed_at"})

# The shared-interface tree fingerprint (DESIGN §2.3 P6 / §3.1 INCONCLUSIVE).
TREE_GLOBS = ("PhysProof/**/*.lean", "JOURNAL/continuity/*.json")
TREE_FILES = ("ROADMAP.md", "heartbeats.md", "docs/pillar-criteria.json")

FORMAT_TAG = "input-fingerprint-v1"
CONTENT_FORMAT_TAG = "input-fingerprint-content-v1"


@lru_cache(maxsize=1)
def validation_build_reader():
    """Share the catalogue's receipt reader without building its catalogue."""
    path = Path(__file__).with_name('build-unified-validation.py')
    spec = importlib.util.spec_from_file_location('_validation_build_reader', path)
    reader = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(reader)
    return reader


def validation_build_receipt_inputs(root):
    return validation_build_reader().receipt_input_paths(Path(root))


def validation_build_inputs(root):
    """Build evidence inputs shared by the ship key and freshness checker."""
    root = Path(root)
    reader = validation_build_reader()
    return sorted(set(validation_build_receipt_inputs(root)) |
                  {str(p.relative_to(root)) for p in reader.build_inputs(root)} |
                  {'scripts/build-unified-validation.py', 'scripts/_input_fingerprint.py'})


def strip_volatile(obj: Any) -> Any:
    """``obj`` with every VOLATILE_KEYS key removed, at every depth."""
    if isinstance(obj, dict):
        return {k: strip_volatile(v) for k, v in obj.items()
                if k not in VOLATILE_KEYS}
    if isinstance(obj, list):
        return [strip_volatile(v) for v in obj]
    return obj


def canonical_json(obj: Any) -> str:
    return json.dumps(obj, sort_keys=True, separators=(",", ":"),
                      ensure_ascii=False, default=str)


def _rel(root: Path, path: Path) -> str:
    try:
        return path.relative_to(root).as_posix()
    except ValueError:
        return path.as_posix()


def _glob(root: Path, pattern: str) -> list[Path]:
    return [p for p in root.glob(pattern) if p.is_file()]


def _stat_row(root: Path, path: Path) -> list:
    try:
        st = path.stat()
    except OSError:
        return [_rel(root, path), None, None]
    return [_rel(root, path), st.st_size, st.st_mtime_ns]


def _metadata_rows(root: Path, globs: Iterable[str], files: Iterable[str]) -> list:
    paths: dict[str, Path] = {}
    for pattern in globs:
        for p in _glob(root, pattern):
            paths[_rel(root, p)] = p
    for rel in files:
        paths.setdefault(Path(rel).as_posix(), root / rel)
    return [_stat_row(root, paths[k]) for k in sorted(paths)]


def _pathspec_roots(globs: Iterable[str], files: Iterable[str]) -> list[str] | None:
    """Top-level path prefixes for scoping ``git ls-files`` / ``git diff``.

    Returns ``[]`` when no file inputs were requested, ``None`` when a pattern
    has a root-level wildcard or parent traversal (requiring an unscoped query),
    or a sorted list of literal top-level pathspecs relative to ``root``.
    """
    roots: set[str] = set()
    saw_any = False
    for pat in globs:
        saw_any = True
        norm = Path(pat).as_posix().lstrip("./")
        if not norm or norm.startswith(".."):
            return None
        first = norm.split("/", 1)[0]
        if any(ch in first for ch in "*?["):
            return None
        roots.add(first)
    for rel in files:
        saw_any = True
        norm = Path(rel).as_posix().lstrip("./")
        if not norm or norm.startswith("..") or any(ch in norm.split("/", 1)[0] for ch in "*?["):
            return None
        roots.add(norm.split("/", 1)[0])
    if not saw_any:
        return []
    return sorted(roots)


def _git_clean_blobs(root: Path, globs: Iterable[str], files: Iterable[str]) -> dict[str, str]:
    """Map relative POSIX path -> Git index blob OID for clean tracked regular files."""
    ps_roots = _pathspec_roots(globs, files)
    if ps_roots == []:
        return {}
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    env["GIT_OPTIONAL_LOCKS"] = "0"
    tail = ("--", *ps_roots) if ps_roots is not None else ()
    try:
        ls = subprocess.run(
            ["git", "-C", str(root), "ls-files", "-s", "-z", *tail],
            env=env,
            capture_output=True,
            timeout=30,
        )
        if ls.returncode != 0 or not ls.stdout:
            return {}
        df = subprocess.run(
            ["git", "-c", "core.fsmonitor=false", "-C", str(root),
             "diff", "--relative", "--no-renames", "--name-only", "-z", *tail],
            env=env,
            capture_output=True,
            timeout=30,
        )
        if df.returncode != 0:
            return {}
    except (OSError, subprocess.SubprocessError):
        return {}

    dirty: set[str] = set()
    for raw_name in df.stdout.split(b"\0"):
        if raw_name:
            try:
                dirty.add(raw_name.decode("utf-8"))
            except UnicodeDecodeError:
                return {}

    blobs: dict[str, str] = {}
    unmerged: set[str] = set()
    for entry in ls.stdout.split(b"\0"):
        if not entry:
            continue
        meta_bytes, sep, path_bytes = entry.partition(b"\t")
        if not sep:
            continue
        try:
            meta = meta_bytes.decode("ascii").split()
            rel = path_bytes.decode("utf-8")
        except UnicodeDecodeError:
            continue
        if len(meta) != 3:
            continue
        mode, oid, stage = meta
        if stage != "0":
            unmerged.add(rel)
            blobs.pop(rel, None)
            continue
        if rel in dirty or rel in unmerged:
            continue
        if mode in ("100644", "100755"):
            blobs[rel] = oid
    return blobs


def _stream_sha256(path: Path) -> str | None:
    try:
        if path.is_symlink() or not path.is_file():
            # Follow non-directory regular files; reject missing/directory paths.
            if not path.is_file():
                return None
        with path.open("rb") as fh:
            return hashlib.file_digest(fh, "sha256").hexdigest()
    except (OSError, ValueError):
        return None


def _content_row(root: Path, path: Path, clean_blobs: dict[str, str]) -> list:
    rel = _rel(root, path)
    oid = clean_blobs.get(rel)
    if oid is not None:
        try:
            if not path.is_symlink() and path.is_file():
                return [rel, "git:" + oid]
        except OSError:
            return [rel, None]
    digest = _stream_sha256(path)
    if digest is None:
        return [rel, None]
    return [rel, "sha256:" + digest]


def _content_rows(root: Path, globs: Iterable[str], files: Iterable[str]) -> list:
    globs_list = list(globs)
    files_list = list(files)
    paths: dict[str, Path] = {}
    for pattern in globs_list:
        for p in _glob(root, pattern):
            paths[_rel(root, p)] = p
    for rel in files_list:
        paths.setdefault(Path(rel).as_posix(), root / rel)
    if not paths:
        return []
    clean_blobs = _git_clean_blobs(root, globs_list, files_list)
    return [_content_row(root, paths[k], clean_blobs) for k in sorted(paths)]


def store_digest(path: Path, project: Callable[[Any], Any] | None = None) -> str:
    """sha256 of a JSON store's canonical form, volatile keys removed.

    A missing store digests to ``missing``; a store that does not parse is
    digested from its raw bytes under an ``unparseable`` tag, so a corrupted
    store still moves the fingerprint instead of reading as unchanged.
    """
    try:
        raw = path.read_bytes()
    except OSError:
        return "missing"
    try:
        data = json.loads(raw)
    except (ValueError, UnicodeDecodeError):
        return "unparseable:" + hashlib.sha256(raw).hexdigest()
    if project is not None:
        data = project(data)
    return hashlib.sha256(canonical_json(strip_volatile(data)).encode()).hexdigest()


def content_fingerprint(spec: dict, root: str | os.PathLike | None = None) -> str:
    """Content-addressed input fingerprint of ``spec`` under ``root``.

    Identical to ``fingerprint(spec, root)`` on JSON ``stores``, while hashing
    ``globs`` and ``files`` by content (``git ls-files -s`` blob OIDs for clean
    tracked regular files and streaming SHA-256 for modified or untracked files)
    so mtime-only operations (``os.utime``, ``git checkout``, ``cp --reflink``)
    preserve the digest and any 1-byte edit or missing explicit file moves it.
    """
    base = Path(root if root is not None else spec.get("root", PROJECT_DIR)).resolve()
    h = hashlib.sha256()

    def record(value):
        h.update(canonical_json(value).encode() + b"\n")

    record([CONTENT_FORMAT_TAG, spec.get("tag", "")])
    for row in _content_rows(base, spec.get("globs", ()), spec.get("files", ())):
        record(["file", *row])
    for entry in spec.get("stores", ()):
        if isinstance(entry, str):
            rel, project = entry, None
        else:
            rel, project = entry["path"], entry.get("project")
        record(["store", Path(rel).as_posix(), store_digest(base / rel, project)])
    return h.hexdigest()


def fingerprint(spec: dict, root: str | os.PathLike | None = None) -> str:
    """Input fingerprint of ``spec`` under ``root`` (default: the project).

    spec keys (all optional):
      tag     str            mixed into the digest (producer name + version)
      mode    str            ``"metadata"`` (default) or ``"content"``
      globs   [str]          patterns relative to root, ``**`` recursive
      files   [str]          explicit relative paths (hashed by metadata or content)
      stores  [str | {"path": str, "project": callable}]
                             JSON stores hashed by canonical content
    """
    if spec.get("mode") == "content":
        return content_fingerprint(spec, root=root)
    base = Path(root if root is not None else spec.get("root", PROJECT_DIR)).resolve()
    h = hashlib.sha256()

    def record(value):
        h.update(canonical_json(value).encode() + b"\n")

    record([FORMAT_TAG, spec.get("tag", "")])
    for row in _metadata_rows(base, spec.get("globs", ()), spec.get("files", ())):
        record(["file", *row])
    for entry in spec.get("stores", ()):
        if isinstance(entry, str):
            rel, project = entry, None
        else:
            rel, project = entry["path"], entry.get("project")
        record(["store", Path(rel).as_posix(), store_digest(base / rel, project)])
    return h.hexdigest()


def tree_fingerprint(root: str | os.PathLike = PROJECT_DIR) -> str:
    """sha256 over sorted (path, size, mtime_ns) of the header-input tree.

    Covers PhysProof/**/*.lean, ROADMAP.md, heartbeats.md,
    JOURNAL/continuity/*.json, docs/pillar-criteria.json and validation build
    evidence inputs (including indexed retained logs) under ``root``.
    One canonical JSON line per path, sorted by relative POSIX path; a
    missing fixed file is recorded as ``[path, null, null]``.
    """
    base = Path(root).resolve()
    h = hashlib.sha256()
    h.update(canonical_json(["tree-fingerprint-v2"]).encode() + b"\n")
    for row in _metadata_rows(base, TREE_GLOBS, (*TREE_FILES, *validation_build_inputs(base))):
        h.update(canonical_json(row).encode() + b"\n")
    return h.hexdigest()


def content_tree_fingerprint(root: str | os.PathLike = PROJECT_DIR) -> str:
    """Content-addressed sha256 over the header-input tree under ``root``.

    Covers the exact same path set as ``tree_fingerprint(root)``, replacing
    ``[path, size, mtime_ns]`` with ``[path, "git:<oid>" | "sha256:<hex>" | null]``.
    """
    base = Path(root).resolve()
    h = hashlib.sha256()
    h.update(canonical_json(["tree-fingerprint-content-v1"]).encode() + b"\n")
    for row in _content_rows(base, TREE_GLOBS, (*TREE_FILES, *validation_build_inputs(base))):
        h.update(canonical_json(row).encode() + b"\n")
    return h.hexdigest()


def _self_test() -> int:
    import tempfile
    import time
    fails = []
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        (root / "PhysProof" / "A").mkdir(parents=True)
        lean = root / "PhysProof" / "A" / "M.lean"
        lean.write_text("theorem t : True := trivial\n")
        (root / "store.json").write_text(json.dumps({"generated": "x", "v": 1,
                                                     "rows": [{"updated": 1, "k": 2}]}))
        spec = {"tag": "t", "globs": ["PhysProof/**/*.lean"], "files": ["absent.py"],
                "stores": ["store.json"]}
        base = fingerprint(spec, root)
        if fingerprint(spec, root) != base:
            fails.append("(1) fingerprint is not deterministic")
        (root / "store.json").write_text(json.dumps({"generated": "y", "v": 1,
                                                     "rows": [{"updated": 9, "k": 2}]}))
        if fingerprint(spec, root) != base:
            fails.append("(2) a volatile-key-only rewrite moved the fingerprint")
        (root / "store.json").write_text(json.dumps({"generated": "y", "v": 2,
                                                     "rows": [{"updated": 9, "k": 2}]}))
        moved = fingerprint(spec, root)
        if moved == base:
            fails.append("(3) a content change in a store did not move the fingerprint")
        st = lean.stat()
        os.utime(lean, ns=(st.st_atime_ns, st.st_mtime_ns + 1_000_000))
        if fingerprint(spec, root) == moved:
            fails.append("(4) an mtime change on a globbed .lean did not move it")
        before = fingerprint(spec, root)
        (root / "absent.py").write_text("x")
        if fingerprint(spec, root) == before:
            fails.append("(5) creating a listed-but-missing file did not move it")
        proj = dict(spec, stores=[{"path": "store.json", "project": lambda d: d.get("rows")}])
        p1 = fingerprint(proj, root)
        (root / "store.json").write_text(json.dumps({"v": 3, "rows": [{"k": 2}]}))
        if fingerprint(proj, root) != p1:
            fails.append("(6) a change outside the projection moved the fingerprint")
        (root / "store.json").write_text("{broken")
        if fingerprint(proj, root) == p1:
            fails.append("(7) an unparseable store read as unchanged")
        t1 = tree_fingerprint(root)
        (root / "JOURNAL" / "continuity").mkdir(parents=True)
        (root / "JOURNAL" / "continuity" / "r.json").write_text("{}")
        t2 = tree_fingerprint(root)
        if t2 == t1:
            fails.append("(8) a new continuity record did not move tree_fingerprint")
        (root / "other.txt").write_text("not a tree input")
        if tree_fingerprint(root) != t2:
            fails.append("(9) a non-input file moved tree_fingerprint")
        time.sleep(0.01)
        lean.write_text("theorem t : True := trivial -- edited\n")
        if tree_fingerprint(root) == t2:
            fails.append("(10) a .lean edit did not move tree_fingerprint")

    with tempfile.TemporaryDirectory() as gtmp:
        groot = Path(gtmp)
        genv = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
        genv.update(
            GIT_CONFIG_GLOBAL=os.devnull,
            GIT_CONFIG_NOSYSTEM="1",
            GIT_OPTIONAL_LOCKS="0",
            GIT_AUTHOR_NAME="selftest",
            GIT_AUTHOR_EMAIL="selftest@example.invalid",
            GIT_COMMITTER_NAME="selftest",
            GIT_COMMITTER_EMAIL="selftest@example.invalid",
        )
        subprocess.run(["git", "init", "-q"], cwd=groot, env=genv, check=True)
        (groot / "PhysProof" / "A").mkdir(parents=True)
        tracked = groot / "PhysProof" / "A" / "Tracked.lean"
        tracked.write_text("theorem k : True := trivial\n")
        untracked = groot / "PhysProof" / "A" / "Untracked.lean"
        untracked.write_text("theorem u : True := trivial\n")
        explicit = groot / "explicit.txt"
        explicit.write_text("alpha\n")
        subprocess.run(["git", "add", "PhysProof/A/Tracked.lean"], cwd=groot, env=genv, check=True)
        subprocess.run(["git", "commit", "-q", "-m", "init"], cwd=groot, env=genv, check=True)

        cspec = {
            "tag": "ct",
            "globs": ["PhysProof/**/*.lean"],
            "files": ["explicit.txt", "missing.txt"],
        }
        c0 = content_fingerprint(cspec, groot)
        cm0 = fingerprint({**cspec, "mode": "content"}, groot)
        ct0 = content_tree_fingerprint(groot)
        st_t = tracked.stat()
        st_u = untracked.stat()
        os.utime(tracked, ns=(st_t.st_atime_ns, st_t.st_mtime_ns + 5_000_000_000))
        os.utime(untracked, ns=(st_u.st_atime_ns, st_u.st_mtime_ns + 5_000_000_000))
        if (
            c0 != cm0
            or content_fingerprint(cspec, groot) != c0
            or fingerprint({**cspec, "mode": "content"}, groot) != c0
            or content_tree_fingerprint(groot) != ct0
        ):
            fails.append("(11) os.utime shifted content_fingerprint or content_tree_fingerprint")

        tracked.write_text("theorem k : True := triviaL\n")
        os.utime(tracked, ns=(st_t.st_atime_ns, st_t.st_mtime_ns))
        c1 = content_fingerprint(cspec, groot)
        ct1 = content_tree_fingerprint(groot)
        untracked.write_text("theorem u : True := triviaL\n")
        os.utime(untracked, ns=(st_u.st_atime_ns, st_u.st_mtime_ns))
        c2 = content_fingerprint(cspec, groot)
        if c1 == c0 or ct1 == ct0 or c2 == c1:
            fails.append("(12) a 1-byte content edit did not move content_fingerprint / content_tree_fingerprint")

        explicit.unlink()
        c3 = content_fingerprint(cspec, groot)
        (groot / "missing.txt").write_text("appeared\n")
        c4 = content_fingerprint(cspec, groot)
        if c3 == c2 or c4 == c3:
            fails.append("(13) deleting or creating an explicit file did not move content_fingerprint")

    for f in fails:
        print("SELF-TEST FAIL " + f, file=sys.stderr)
    if not fails:
        print("_input_fingerprint self-test PASS (13 checks)")
    return 1 if fails else 0


def main(argv: list[str]) -> int:
    if argv[:1] == ["--self-test"]:
        return _self_test()
    if argv[:1] == ["tree"]:
        print(tree_fingerprint(argv[1] if len(argv) > 1 else PROJECT_DIR))
        return 0
    if argv[:1] == ["content-tree"]:
        print(content_tree_fingerprint(argv[1] if len(argv) > 1 else PROJECT_DIR))
        return 0
    print(__doc__.split("\n\n")[0], file=sys.stderr)
    print("usage: _input_fingerprint.py tree [ROOT] | content-tree [ROOT] | --self-test", file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
