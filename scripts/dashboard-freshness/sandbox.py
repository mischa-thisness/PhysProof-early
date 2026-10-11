"""Sandbox for the fresh column of check-dashboard-freshness.py (s920 DESIGN §3.3).

The fresh column re-runs producers. They write their stores in place, so they
must never run in the real tree. This module builds a private copy of the
inputs and runs commands in it:

* Copy, never link. Files are copied with ``cp -a --reflink=always`` when the
  sandbox is on the same filesystem as the root (btrfs: metadata only), and
  with a plain byte copy otherwise (``--reflink=auto``; /tmp is tmpfs). When
  the ``cp`` on PATH has no GNU ``--reflink`` option (BSD cp, the macOS
  default), the copy is made by Python (``shutil.copytree`` / ``copy2``,
  symlinks kept as links, mtimes kept). Never hardlinks: a producer writes
  its store in place, and a hardlink would write through to the real tree. After copying, every symlink in the sandbox that
  resolves into the real root is refused, except the deliberate read-only
  ``.lake`` link (oleans and ileans are read, never written, by the fresh
  producers; ``lake`` and ``lean`` are shimmed to fail).
* Git without the real repository's index. The sandbox gets its own ``.git``
  whose object store borrows the real one through ``objects/info/alternates``
  (read-only), with ``main`` at the real HEAD. Producers that ask git for the
  revision, the PhysProof tree or a dirty flag get the real answers, and git
  writes (index refresh, new objects) land in the sandbox.
* No network, no Lean, no credentials. ``lake``, ``lean``, ``curl`` and
  ``wget`` are shimmed to exit 97; ``.env`` is never copied and the sync
  variables are removed from the environment.
* Confinement when available. On Linux with bubblewrap, each command runs
  with the real root bind-mounted read-only, so a write into the real tree
  fails instead of landing. The isolation hash (``hash_set``) is the
  independent check and runs either way.
"""
from __future__ import annotations

import fnmatch
import hashlib
import os
import shutil
import stat
import subprocess
import tempfile
import time
from pathlib import Path

SHIM_EXIT = 97
SHIMMED = ("lake", "lean", "curl", "wget")
DROP_ENV = ("PHYSPROOF_SYNC_KEY", "PHYSPROOF_DASH_URL", "SYNC_KEY", "DASH_URL")


class SandboxError(Exception):
    """The sandbox could not be built or used: an instrument failure."""


def _same_device(a: Path, b: Path) -> bool:
    try:
        return a.stat().st_dev == b.stat().st_dev
    except OSError:
        return False


def gnu_cp_available(scratch: Path) -> bool:
    """Whether the cp on PATH takes GNU's ``-a --reflink=auto`` (BSD cp rejects
    long options). Probed with one real copy inside ``scratch``."""
    src, dst = scratch / ".cp-probe", scratch / ".cp-probe.copy"
    try:
        src.write_bytes(b"probe")
        r = subprocess.run(["cp", "-a", "--reflink=auto", "--", str(src), str(dst)], capture_output=True)
        return r.returncode == 0 and dst.is_file()
    except OSError:
        return False
    finally:
        for p in (src, dst):
            try:
                p.unlink()
            except OSError:
                pass


def _py_copy(src: Path, dst: Path) -> None:
    """``cp -a`` without GNU cp: symlinks copied as links, mtimes and modes
    kept (copy2), every file a new inode (never a hardlink)."""
    def special(dirpath, names):
        # sockets and FIFOs carry no store; opening a FIFO to copy it would block
        out = []
        for n in names:
            try:
                mode = os.lstat(os.path.join(dirpath, n)).st_mode
            except OSError:
                continue
            if not (stat.S_ISREG(mode) or stat.S_ISDIR(mode) or stat.S_ISLNK(mode)):
                out.append(n)
        return out
    if src.is_symlink():
        os.symlink(os.readlink(src), dst)
    elif src.is_dir():
        shutil.copytree(src, dst, symlinks=True, copy_function=shutil.copy2, ignore=special)
    else:
        shutil.copy2(src, dst, follow_symlinks=False)


def _cp(src: Path, dst: Path, reflink: str) -> None:
    dst.parent.mkdir(parents=True, exist_ok=True)
    if reflink == "python":
        try:
            _py_copy(src, dst)
        except (OSError, shutil.Error) as exc:
            raise SandboxError(f"copy {src} -> {dst} failed: {exc}")
        return
    r = subprocess.run(["cp", "-a", f"--reflink={reflink}", "--", str(src), str(dst)],
                       capture_output=True, text=True)
    if r.returncode != 0:
        raise SandboxError(f"copy {src} -> {dst} failed: {r.stderr.strip()[-300:]}")


def _root_files(root: Path, spec: dict) -> list[Path]:
    """Regular top-level files selected by spec["root_files"]."""
    rf = spec.get("root_files") or {}
    exclude = rf.get("exclude", [])
    max_bytes = int(rf.get("max_bytes", 16 * 1024 * 1024))
    out = []
    for p in sorted(root.iterdir()):
        # A linked worktree uses a regular .git pointer. Copying it would
        # make sandbox Git commands operate on the source worktree's index.
        if p.name == ".git":
            continue
        if p.is_symlink() or not p.is_file():
            continue
        if any(fnmatch.fnmatch(p.name, pat) for pat in exclude):
            continue
        try:
            if p.stat().st_size > max_bytes:
                continue
        except OSError:
            continue
        out.append(p)
    return out


class Sandbox:
    def __init__(self, root: Path, spec: dict, parent: Path | None = None,
                 confine: str = "auto", keep: bool = False):
        self.root = Path(root).resolve()
        self.spec = spec or {}
        self.keep = keep
        if parent is None:
            cache = Path(os.environ.get("XDG_CACHE_HOME") or (Path.home() / ".cache"))
            parent = cache / "physproof-freshness"
        parent = Path(parent).resolve()
        parent.mkdir(parents=True, exist_ok=True)
        if parent == self.root or self.root in parent.parents:
            raise SandboxError(f"sandbox parent {parent} is inside the real root {self.root}; "
                               "git and relative paths would reach the real tree")
        self.dir = Path(tempfile.mkdtemp(prefix="sandbox-", dir=parent))
        self.shim_dir = self.dir.parent / (self.dir.name + ".bin")
        self.links: list[str] = []
        try:
            self.reflink, self.copy_mode = self._pick_copy_mode(parent)
            self.confine = self._pick_confinement(confine)
        except BaseException:
            # the caller never receives this object, so nothing else would
            # remove the directory just made
            shutil.rmtree(self.dir, ignore_errors=True)
            raise

    # ── construction ──
    def _pick_copy_mode(self, parent: Path):
        """Reflink when this filesystem can clone across root -> sandbox (btrfs,
        XFS); a byte copy otherwise (tmpfs, ext4, another device). Probed
        with one real clone, since sharing a device does not imply support.
        Without GNU cp, a Python copy (see the module docstring)."""
        if not gnu_cp_available(self.dir):
            return "python", "python copy (the cp on PATH has no GNU -a --reflink)"
        if not _same_device(parent, self.root):
            return "auto", "byte copy (different filesystem)"
        probe_src = next((p for p in (self.root / "PhysProof.lean", self.root / "ROADMAP.md")
                          if p.is_file()), None)
        if probe_src is None:
            probe_src = next((p for p in sorted(self.root.iterdir()) if p.is_file() and not p.is_symlink()), None)
        if probe_src is None:
            return "auto", "byte copy (nothing to probe)"
        dst = self.dir / ".reflink-probe"
        r = subprocess.run(["cp", "--reflink=always", "--", str(probe_src), str(dst)], capture_output=True)
        try:
            dst.unlink()
        except OSError:
            pass
        if r.returncode == 0:
            return "always", "reflink"
        return "auto", "byte copy (filesystem cannot clone)"

    def _pick_confinement(self, confine: str) -> str:
        if confine == "none":
            return "none"
        have = shutil.which("bwrap") is not None
        if confine == "bwrap" and not have:
            raise SandboxError("--confine bwrap requested but bubblewrap is not installed")
        if not have:
            return "none"
        probe = subprocess.run(["bwrap", "--dev-bind", "/", "/", "--ro-bind", str(self.root), str(self.root),
                                "true"], capture_output=True, text=True)
        if probe.returncode != 0:
            if confine == "bwrap":
                raise SandboxError(f"bubblewrap cannot run here: {probe.stderr.strip()[-200:]}")
            return "none"
        return "bwrap"

    def build(self) -> dict:
        t0 = time.time()
        copied = []
        for rel in self.spec.get("dirs", []):
            src = self.root / rel
            if src.is_dir():
                _cp(src, self.dir / rel, self.reflink)
                copied.append(rel + "/")
        for pattern in self.spec.get("globs", []):
            for src in sorted(self.root.glob(pattern)):
                if src.is_file() and not src.is_symlink():
                    rel = src.relative_to(self.root).as_posix()
                    _cp(src, self.dir / rel, self.reflink)
                    copied.append(rel)
        for src in _root_files(self.root, self.spec):
            _cp(src, self.dir / src.name, self.reflink)
            copied.append(src.name)
        for name in self.spec.get("collectors", []):
            fn = COLLECTORS.get(name)
            if fn is None:
                raise SandboxError(f"unknown sandbox collector '{name}'")
            for rel in fn(self.root):
                dst = self.dir / rel
                if dst.exists() or dst.is_symlink():
                    continue
                _cp(self.root / rel, dst, self.reflink)
                copied.append(rel)
        for rel in self.spec.get("link_readonly", []):
            src = self.root / rel
            if src.exists():
                dst = self.dir / rel
                if dst.exists() or dst.is_symlink():
                    raise SandboxError(f"{rel} was copied and is also declared link_readonly")
                dst.parent.mkdir(parents=True, exist_ok=True)
                os.symlink(src, dst)
                self.links.append(rel)
        self._refuse_leaking_links()
        self._init_git()
        self._write_shims()
        return {"dir": str(self.dir), "copy_mode": self.copy_mode, "confinement": self.confine,
                "entries": len(copied), "readonly_links": list(self.links),
                "build_s": round(time.time() - t0, 2)}

    def _refuse_leaking_links(self) -> None:
        allowed = {(self.dir / rel) for rel in self.links}
        for dirpath, dirnames, filenames in os.walk(self.dir):
            for name in dirnames + filenames:
                p = Path(dirpath) / name
                if not p.is_symlink() or p in allowed:
                    continue
                try:
                    target = p.resolve()
                except OSError:
                    continue
                if target == self.root or self.root in target.parents:
                    raise SandboxError(f"copied symlink {p.relative_to(self.dir)} points into the real tree "
                                       f"({target}); a producer write through it would reach the real tree")
            # do not descend into the deliberate read-only links
            dirnames[:] = [d for d in dirnames if (Path(dirpath) / d) not in allowed]

    def _git(self, *args, check=True):
        r = subprocess.run(["git", "-C", str(self.dir), *args], capture_output=True, text=True,
                           env=dict(os.environ, GIT_OPTIONAL_LOCKS="0"))
        if check and r.returncode != 0:
            raise SandboxError(f"git {' '.join(args)} in sandbox failed: {r.stderr.strip()[-300:]}")
        return r.stdout.strip()

    def _init_git(self) -> None:
        real = subprocess.run(["git", "-C", str(self.root), "rev-parse", "--git-common-dir"],
                              capture_output=True, text=True)
        head = subprocess.run(["git", "-C", str(self.root), "rev-parse", "--verify", "-q", "HEAD"],
                              capture_output=True, text=True)
        if real.returncode != 0 or head.returncode != 0:
            self.git = None  # not a git checkout (fixtures): producers see no repository
            return
        common = Path(real.stdout.strip())
        if not common.is_absolute():
            common = (self.root / common).resolve()
        marker = self.dir / ".git"
        if marker.exists() or marker.is_symlink():
            raise SandboxError("sandbox must create a private Git directory; "
                               "a copied .git marker is not allowed")
        self._git("init", "-q")
        alt = self.dir / ".git" / "objects" / "info" / "alternates"
        alt.write_text(str(common / "objects") + "\n")
        sha = head.stdout.strip()
        self._git("update-ref", "refs/heads/main", sha)
        self._git("symbolic-ref", "HEAD", "refs/heads/main")
        self._git("read-tree", "HEAD")
        # Stat-refresh the index against the copied work tree, so a status over
        # a copied path reports the real tree's dirtiness (copies keep mtimes).
        self._git("update-index", "-q", "--refresh", check=False)
        self.git = sha

    def _write_shims(self) -> None:
        self.shim_dir.mkdir(parents=True, exist_ok=True)
        for name in SHIMMED:
            p = self.shim_dir / name
            p.write_text("#!/bin/sh\necho \"freshness sandbox: '" + name +
                         "' is not available to fresh producers (no Lean, no network)\" >&2\nexit "
                         + str(SHIM_EXIT) + "\n")
            p.chmod(0o755)

    # ── use ──
    def env(self) -> dict:
        env = {k: v for k, v in os.environ.items() if k not in DROP_ENV}
        env["PATH"] = str(self.shim_dir) + os.pathsep + env.get("PATH", "")
        env["PYTHONDONTWRITEBYTECODE"] = "1"
        env["GIT_OPTIONAL_LOCKS"] = "0"
        env["PHYSPROOF_FRESHNESS_SANDBOX"] = "1"
        env.pop("GIT_DIR", None)
        env.pop("GIT_WORK_TREE", None)
        return env

    def wrap(self, cmd: list[str]) -> list[str]:
        if self.confine != "bwrap":
            return list(cmd)
        return ["bwrap", "--dev-bind", "/", "/", "--ro-bind", str(self.root), str(self.root),
                "--die-with-parent", "--chdir", str(self.dir), "--", *cmd]

    def popen(self, cmd: list[str], **kw) -> subprocess.Popen:
        return subprocess.Popen(self.wrap(cmd), cwd=str(self.dir), env=self.env(),
                                stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, **kw)

    def path(self, rel: str) -> Path:
        return self.dir / rel

    def cleanup(self) -> None:
        if self.keep:
            return
        shutil.rmtree(self.dir, ignore_errors=True)
        shutil.rmtree(self.shim_dir, ignore_errors=True)


def _continuity_evidence(root: Path) -> list[str]:
    """Local evidence files named by JOURNAL/continuity records.

    The continuity builder marks a record unverified when an evidence path is
    not a regular file (scripts/_session_continuity.py evidence_errors), and
    most evidence lives under META/, which the sandbox does not copy whole.
    Only regular files inside the root, reached without a symlink, qualify,
    the same rule the builder applies.
    """
    import json
    out = set()
    for rec in sorted((root / "JOURNAL" / "continuity").glob("*.json")):
        try:
            data = json.loads(rec.read_text())
        except (OSError, ValueError):
            continue
        evidence = data.get("evidence") if isinstance(data, dict) else None
        for e in evidence if isinstance(evidence, list) else []:
            path = e.get("path") if isinstance(e, dict) else None
            if not isinstance(path, str) or path.startswith("/") or ".." in Path(path).parts:
                continue
            p, ok = root, True
            for part in Path(path).parts:
                p = p / part
                if p.is_symlink():
                    ok = False
                    break
            if ok and p.is_file():
                out.add(Path(path).as_posix())
    return sorted(out)


def _validation_build_receipts(root: Path) -> list[str]:
    from _input_fingerprint import validation_build_receipt_inputs
    return [p for p in validation_build_receipt_inputs(root) if (root / p).is_file()]


COLLECTORS = {"continuity_evidence": _continuity_evidence,
              "validation_build_receipts": _validation_build_receipts}


def hash_set(root: Path, rels: list[str]) -> dict:
    """sha256 (or 'missing') of each path under root: the isolation fingerprint."""
    out = {}
    for rel in sorted(set(rels)):
        p = Path(root) / rel
        try:
            h = hashlib.sha256()
            with open(p, "rb") as fh:
                for chunk in iter(lambda: fh.read(1 << 20), b""):
                    h.update(chunk)
            out[rel] = h.hexdigest()
        except FileNotFoundError:
            out[rel] = "missing"
        except OSError as exc:
            out[rel] = f"unreadable:{exc.errno}"
    return out
