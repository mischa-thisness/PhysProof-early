#!/usr/bin/env python3
"""Sandboxed six-checker replay of explicit theorem closures, with a source receipt.

Rebuilds selected module import closures from source without project/dependency
build caches, then checks named theorem closures. Output must be a new directory
outside the checkout. The installed Lean toolchain remains a trusted input.
"""
from __future__ import annotations

import argparse
import contextlib
import datetime as dt
import fcntl
import hashlib
import json
import math
import os
from pathlib import Path
import platform
import re
import shutil
import signal
import subprocess
import time

ROOT = Path(__file__).resolve().parent.parent
CHECKERS = {
    "Lean paranoid": "leanchecker-paranoid", "lean4lean": "lean4lean",
    "nanoda": "nanoda_bin", "con-leche": "con-leche", "con-ron": "con-ron",
    "Lean default": "leanchecker",
}
# Reviewed source-output exception: Lake hashes this retained, tracked target even
# when its tracked trace is current. Re-review the target rule on a pin change.
SOURCE_HASH_SIDECARS = {
    "proofwidgets": ("17137fad38a2cc782ff00b323a13c3a991d085ab",
                     ("widget/package-lock.json",)),
}
NAME = re.compile(r"(?:[^\W\d]|_)(?:\w|')*(?:\.(?:[^\W\d]|_)(?:\w|')*)*\Z")


def utc():
    return dt.datetime.now(dt.timezone.utc).isoformat()


def sha(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def git(root, *args):
    return subprocess.check_output(["git", *args], cwd=root, text=True).strip()


def manifest_data(path):
    data = json.loads(path.read_text())
    if (not isinstance(data, dict) or set(data) != {"schema_version", "modules", "theorems"}
            or type(data["schema_version"]) is not int or data["schema_version"] != 1):
        raise ValueError("Manifest requires schema_version 1, modules and theorems only")
    for field in ("modules", "theorems"):
        items = data[field]
        if not isinstance(items, list) or not items:
            raise ValueError(f"Manifest {field} must be a nonempty list")
        if any(not isinstance(x, str) or not NAME.fullmatch(x) for x in items):
            raise ValueError(f"Invalid {field} name; use dotted Lean identifiers without quoting")
        if len(items) != len(set(items)):
            raise ValueError(f"Duplicate {field} name")
    return data


def source_snapshot(root):
    paths = subprocess.check_output(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"], cwd=root
    ).decode().split("\0")
    hashes = {}
    for rel in sorted(set(filter(None, paths))):
        path = root / rel
        if path.is_symlink():
            if path.suffix == ".lean" or rel in ("lean-toolchain", "lake-manifest.json", "lakefile.toml"):
                raise ValueError(f"Lean input symlinks are unsupported: {rel}")
            hashes[rel] = {"symlink": os.readlink(path)}
        else:
            hashes[rel] = sha(path) if path.is_file() else None
    return {"commit": git(root, "rev-parse", "HEAD"),
            "tree": git(root, "rev-parse", "HEAD^{tree}"), "files": hashes}


def dependencies(root):
    manifest = json.loads((root / "lake-manifest.json").read_text())
    rows = []
    if manifest["packagesDir"] != ".lake/packages":
        raise ValueError("Selected rebuild requires the standard .lake/packages layout")
    for package in manifest["packages"]:
        directory = (root / manifest["packagesDir"] / package["name"]).resolve()
        if root not in directory.parents or package.get("type") != "git":
            raise ValueError(f"Dependency must be an in-checkout pinned Git package: {package['name']}")
        if Path(git(directory, "rev-parse", "--show-toplevel")).resolve() != directory:
            raise ValueError(f"Missing dependency checkout: {package['name']}")
        actual = git(directory, "rev-parse", "HEAD")
        if actual != package.get("rev") or git(directory, "status", "--porcelain"):
            raise ValueError(f"Dirty or mismatched dependency: {package['name']}")
        rows.append({"name": package["name"], "url": package.get("url"), "revision": actual,
                     "directory": str(directory.relative_to(root))})
    return rows


def artifact_snapshot(root):
    """Hash proof artifacts, including split private/server bodies, not just mtimes."""
    hashes = {}
    for path in sorted((root / ".lake").rglob("*.olean*")):
        if path.is_file():
            if root not in path.resolve().parents:
                raise ValueError(f"External proof artifact: {path}")
            hashes[str(path.relative_to(root))] = sha(path)
    if not hashes:
        raise ValueError("No built proof artifacts; build selected modules through lake-build.sh first")
    return hashes


def copy_sources(source, destination, snapshot):
    """Copy only recorded source inputs; never carry cache metadata or compiled code."""
    destination.mkdir(parents=True, exist_ok=True)
    omitted = {}
    for rel, expected in snapshot["files"].items():
        path = Path(rel)
        if path.is_absolute() or ".." in path.parts or any(p in (".lake", ".git") for p in path.parts):
            raise ValueError(f"Unsupported source path: {rel}")
        if expected is None:
            continue
        if (path.suffix in (".olean", ".ilean", ".so", ".o", ".a")
                or any(part in path.name for part in (".olean.", ".ilean."))):
            omitted[rel] = expected
            continue
        target = destination / rel
        target.parent.mkdir(parents=True, exist_ok=True)
        if isinstance(expected, dict):
            target.symlink_to(expected["symlink"])
        else:
            shutil.copy2(source / rel, target)
            if sha(target) != expected:
                raise ValueError(f"Source changed while copying: {rel}")
    return omitted


def regular_private_path(root, rel):
    """Require a literal in-tree path with no symlink aliases, including parents."""
    path = Path(rel)
    if (not rel or path.is_absolute() or path.as_posix() != rel
            or ".." in path.parts or "\\" in rel):
        raise ValueError(f"Invalid generated sidecar path: {rel}")
    current = root
    for part in path.parts:
        current = current / part
        if current.is_symlink():
            raise ValueError(f"Symlink in generated sidecar path: {rel}")
    return current


def prepare_source_hashes(private, dependency_rows, receipt):
    """Create only reviewed empty hash sidecars; never trust a previous hash."""
    rows = receipt["generated_source_hashes"] = []
    for dependency in dependency_rows:
        policy = SOURCE_HASH_SIDECARS.get(dependency["name"])
        if policy is None:
            continue
        revision, targets = policy
        directory = dependency["directory"]
        if dependency["revision"] != revision or directory != f".lake/packages/{dependency['name']}":
            raise ValueError(f"Unreviewed source hash sidecar dependency: {dependency['name']}")
        snapshot = receipt["dependency_sources"][directory]
        for target in targets:
            sidecar = target + ".hash"
            rel = f"{directory}/{sidecar}"
            path = regular_private_path(private, rel)
            if sidecar in snapshot["files"] or path.exists():
                raise ValueError(f"Source/hash collision for generated sidecar: {rel}")
            inputs = {}
            for source in (target, target + ".trace"):
                source_path = regular_private_path(private, f"{directory}/{source}")
                expected = snapshot["files"].get(source)
                if (not isinstance(expected, str) or not source_path.is_file()
                        or sha(source_path) != expected):
                    raise ValueError(f"Unverified source target/trace for generated sidecar: {source}")
                inputs[source] = expected
            # The parent is already present and remains read-only in the sandbox.
            # Empty is not a valid Lake Hash, so fetchFileHash recomputes it.
            with path.open("xb"):
                pass
            rows.append({"dependency": dependency["name"], "revision": revision,
                         "source_inputs": inputs, "path": rel,
                         "mount": {"source": str(path), "destination": str(path),
                                   "writable_during": "rebuild only"},
                         "initial_sha256": sha(path)})
    return rows


def source_hash_snapshot(private, rows):
    hashes = {}
    for row in rows:
        path = regular_private_path(private, row["path"])
        if not path.is_file() or path.stat().st_nlink != 1:
            raise ValueError(f"Invalid generated hash sidecar: {row['path']}")
        hashes[row["path"]] = sha(path)
    return hashes


@contextlib.contextmanager
def private_sources(root, output, snapshot, dependency_rows, receipt):
    # Keep no project/dependency build caches. Tracked source traces are inputs.
    # Retained for inspection; CI archives should exclude this potentially large tree.
    private = output / "rebuild"
    private.mkdir()
    receipt["omitted_compiled_inputs"] = {".": copy_sources(root, private, snapshot)}
    (private / ".lake/packages").mkdir(parents=True)
    receipt["dependency_sources"] = {}
    for dependency in dependency_rows:
        rel = dependency["directory"]
        dep_snapshot = source_snapshot(root / rel)
        receipt["dependency_sources"][rel] = dep_snapshot
        receipt["omitted_compiled_inputs"][rel] = copy_sources(root / rel, private / rel, dep_snapshot)
        (private / rel / ".lake").mkdir()
    entries = []
    manifest = json.loads((root / "lake-manifest.json").read_text())
    for entry, dependency in zip(manifest["packages"], dependency_rows):
        directory = private / dependency["directory"]
        if entry.get("subDir"):
            directory = (directory / entry["subDir"]).resolve()
            if (private / dependency["directory"]) not in directory.parents:
                raise ValueError("Dependency subDir escapes its pinned source tree")
        entries.append({k: v for k, v in entry.items()
                        if k not in ("url", "rev", "inputRev", "subDir", "type")} |
                       {"type": "path", "dir": str(directory), "copy": False})
    overrides = private / ".kernel-packages.json"
    if overrides.exists():
        raise ValueError("Source contains reserved .kernel-packages.json")
    overrides.write_text(json.dumps({"version": "1.3.0", "packages": entries}, indent=2) + "\n")
    shutil.copy2(overrides, output / "packages.json")
    receipt["package_overrides"] = {"file": "packages.json", "sha256": sha(overrides),
                                    "purpose": "Map verified pinned dependencies to copied sources without Git metadata"}
    prepare_source_hashes(private, dependency_rows, receipt)
    yield private


def trusted_toolchain(prefix):
    """Hash installed binaries, runtime and precompiled standard-library inputs."""
    return {str(path.relative_to(prefix)): sha(path)
            for area in ("bin", "lib") for path in sorted((prefix / area).rglob("*"))
            if path.is_file()}


@contextlib.contextmanager
def build_lock(root, timeout):
    with (root / ".lake-build.lock").open("a") as lock:
        deadline = time.monotonic() + timeout
        while True:
            try:
                fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
                break
            except BlockingIOError:
                if time.monotonic() >= deadline:
                    raise TimeoutError("Build lock remained busy; no verification ran")
                time.sleep(min(0.1, max(0, deadline - time.monotonic())))
        try:
            yield
        finally:
            fcntl.flock(lock, fcntl.LOCK_UN)


def toolchain(root):
    lean = Path(subprocess.check_output(["elan", "which", "lean"], cwd=root, text=True).strip()).resolve()
    prefix = lean.parent.parent
    bins = {name: prefix / "bin" / name for name in ["lean", "lake", "leanexport", *CHECKERS.values()]}
    bwrap = shutil.which("bwrap")
    if platform.system() != "Linux" or not bwrap:
        raise ValueError("Linux and bubblewrap are required; there is no unsandboxed mode")
    bins["bwrap"] = Path(bwrap).resolve()
    for name, path in bins.items():
        if not path.is_file() or not os.access(path, os.X_OK):
            raise ValueError(f"Missing bundled executable: {name}")
    version = subprocess.check_output([str(lean), "--version"], text=True).strip()
    pin = (root / "lean-toolchain").read_text().strip()
    identity = re.fullmatch(r"Lean \(version ([^,]+), [^,]+, commit ([0-9a-f]{40}), [^)]+\)", version)
    if (not identity or not pin.startswith("leanprover/lean4:")
            or pin.split(":", 1)[1].removeprefix("v") != identity[1]):
        raise ValueError("Selected Lean binary does not match lean-toolchain")
    return prefix, bins, {"pin": pin, "version": version,
                          "lean": {"version": identity[1], "githash": identity[2]},
                          "binaries": {n: {"path": str(p), "sha256": sha(p)} for n, p in bins.items()}}


def clean_env(prefix, bwrap, threads=2):
    # In particular, never inherit LAKE_CHECK_EXPORT, LEAN_PATH or LD_PRELOAD.
    return {"PATH": f"{prefix / 'bin'}:/usr/bin:/bin", "HOME": "/tmp",
            "LANG": "C.UTF-8", "LEAN_ABORT_ON_PANIC": "1", "COMPARATOR_BWRAP": str(bwrap),
            "LAKE_ARTIFACT_CACHE": "false", "LAKE_NO_CACHE": "1", "LEAN_NUM_THREADS": str(threads)}


def sandbox(root, prefix, bwrap, command, writable_lake=False, package_dirs=(), threads=2, writable_files=()):
    args = [str(bwrap), "--ro-bind", "/", "/", "--tmpfs", "/home", "--tmpfs", "/root",
            "--tmpfs", "/run", "--tmpfs", "/var", "--tmpfs", "/tmp", "--dir", "/tmp/home",
            "--dev", "/dev", "--proc", "/proc", "--clearenv",
            "--ro-bind", str(root), str(root), "--ro-bind", str(prefix), str(prefix)]
    if writable_lake:
        args += ["--bind", str(root / ".lake"), str(root / ".lake"),
                 "--ro-bind", str(root / ".lake/packages"), str(root / ".lake/packages")]
        for rel in package_dirs:
            args += ["--bind", str(root / rel / ".lake"), str(root / rel / ".lake")]
        for rel in writable_files:
            path = regular_private_path(root, rel)
            if not path.is_file() or path.stat().st_nlink != 1:
                raise ValueError(f"Invalid writable hash sidecar: {rel}")
            args += ["--bind", str(path), str(path)]
    elif writable_files:
        raise ValueError("Generated source hashes may be writable only during rebuild")
    env = clean_env(prefix, bwrap, threads) | {"HOME": "/tmp/home", "LAKE_NO_LOCK": "1",
          "LAKE_NO_EMIT": "1", "LAKE_QUIET": "1", "LAKE_BUILD_LOG": "/tmp/rebuild.log"}
    for key, value in env.items():
        args += ["--setenv", key, value]
    return args + ["--unshare-all", "--die-with-parent", "--new-session", "--chdir", str(root), "--", *command]


def run_stage(name, command, root, output, env, timeout, export=False):
    log = output / f"{name}.log"
    stdout = output / "selected.ndjson" if export else log
    row = {"name": name, "command": command, "started_at": utc(), "timed_out": False,
           "log": log.name}
    started = time.monotonic()
    with stdout.open("xb") as out, (log.open("xb") if export else contextlib.nullcontext(out)) as err:
        try:
            proc = subprocess.Popen(command, cwd=root, env=env, stdout=out, stderr=err, start_new_session=True)
        except OSError as exc:
            err.write((str(exc) + "\n").encode())
            row["exit_code"] = 127
        else:
            try:
                row["exit_code"] = proc.wait(timeout=timeout)
            except subprocess.TimeoutExpired:
                row["timed_out"] = True
                os.killpg(proc.pid, signal.SIGKILL)
                proc.wait()
                row["exit_code"] = 124
            except BaseException:
                os.killpg(proc.pid, signal.SIGKILL)
                proc.wait()
                raise
    row.update(finished_at=utc(), elapsed_seconds=round(time.monotonic() - started, 3), log_sha256=sha(log))
    print(f"{name}: exit {row['exit_code']} ({log})", flush=True)
    return row


def export_identity(path, theorems):
    """Locate exact theorem records; the retained export contains their type DAGs."""
    names, selected, metadata = {0: ""}, {}, None
    requested = set(theorems)
    with path.open() as stream:
        for line in stream:
            record = json.loads(line)
            if "meta" in record:
                if metadata is not None:
                    raise ValueError("Duplicate export metadata")
                metadata = record["meta"]
            if "in" in record:
                index = record["in"]
                if index in names:
                    raise ValueError("Duplicate name index in export")
                part = record.get("str", record.get("num"))
                prefix = names[part["pre"]]
                component = str(part.get("str", part.get("i")))
                names[index] = f"{prefix}.{component}" if prefix else component
            if "thm" in record:
                decl = record["thm"]
                name = names[decl["name"]]
                if name in requested:
                    if name in selected:
                        raise ValueError(f"Duplicate selected theorem: {name}")
                    selected[name] = {"name": name, "declaration": decl}
    missing = requested - selected.keys()
    if missing or metadata is None:
        raise ValueError(f"Missing selected theorem records or metadata: {sorted(missing)}")
    return {"file": path.name, "sha256": sha(path), "metadata": metadata,
            "selected_theorems": [selected[n] for n in theorems],
            "type_reference": "declaration.type indexes the exact expression DAG in this retained NDJSON"}


def checker_verdict(log):
    lines = log.read_text(errors="replace").splitlines()
    result = {name: f"{name} kernel accepts the solution" in lines for name in CHECKERS}
    if not all(result.values()):
        raise ValueError(f"Missing acceptance from bundled checkers: {[n for n, ok in result.items() if not ok]}")
    if not any(line == "Uses no axioms" or line.startswith("Uses axioms: ") for line in lines):
        raise ValueError("Missing Lake axiom-policy result")
    return result


def verify(root, manifest, output, timeout=7200, lock_timeout=600, allow_dirty=False, threads=2):
    if output == root or root in output.parents:
        raise ValueError("Receipt directory must be outside the checkout")
    output.mkdir(parents=True, exist_ok=False)
    receipt = {"schema_version": 2, "started_at": utc(), "passed": False, "steps": [], "errors": [],
               "scope": "Only the explicitly selected theorem dependency closures; not the entire project",
               "source_binding": "Fresh private rebuild of selected module import closures from recorded sources; no project or dependency build caches",
               "trust_boundary": "Installed Lean compiler, runtime and standard-library artifacts; source-controlled build logic and exporter; host sandbox implementation",
               "resources": {"subprocess_timeout_seconds": timeout, "lean_num_threads": threads,
                             "lock_timeout_seconds": lock_timeout, "network": False, "artifact_cache": False},
               "sandbox": True, "required_checkers": CHECKERS, "platform": platform.platform()}
    try:
        if type(threads) is not int or threads < 1:
            raise ValueError("Threads must be a positive integer")
        with build_lock(root, lock_timeout):
            runner = Path(__file__).resolve()
            receipt["runner"] = {"path": str(runner), "sha256": sha(runner)}
            data = manifest_data(manifest)
            receipt["manifest"] = data
            receipt["manifest_sha256"] = sha(manifest)
            receipt["source_before"] = source_snapshot(root)
            receipt["initial_status"] = git(root, "status", "--porcelain")
            receipt["commit_bound"] = not bool(receipt["initial_status"])
            if not receipt["commit_bound"] and not allow_dirty:
                raise ValueError("Checkout is dirty; commit first or use --allow-dirty for a working-tree receipt")
            receipt["dependencies"] = dependencies(root)
            prefix, bins, receipt["toolchain"] = toolchain(root)
            receipt["trusted_toolchain_files"] = trusted_toolchain(prefix)
            env = clean_env(prefix, bins["bwrap"], threads)
            with private_sources(root, output, receipt["source_before"], receipt["dependencies"], receipt) as private:
                commands = [
                    ("rebuild", sandbox(private, prefix, bins["bwrap"],
                        ["/bin/bash", "scripts/lake-build.sh", "--offline", "--no-cache", "--packages=.kernel-packages.json", *data["modules"]],
                        True, receipt["dependency_sources"], threads,
                        [row["path"] for row in receipt.get("generated_source_hashes", [])]), False),
                    ("export", sandbox(private, prefix, bins["bwrap"],
                        [str(bins["lake"]), "--offline", "--packages=.kernel-packages.json", "env", str(bins["leanexport"]), *data["modules"], "--", *data["theorems"]], threads=threads), True),
                    ("paranoid", [str(bins["lake"]), "check", "--paranoid", f"--from-export={output / 'selected.ndjson'}"], False),
                ]
                for name, command, exporting in commands:
                    row = run_stage(name, command, private, output, env, timeout, export=exporting)
                    receipt["steps"].append(row)
                    if name == "rebuild":
                        receipt["generated_source_hashes_after_rebuild"] = source_hash_snapshot(
                            private, receipt.get("generated_source_hashes", []))
                    if row["exit_code"] != 0:
                        raise ValueError(f"{name} failed (exit {row['exit_code']}); see {row['log']}")
                    if name == "rebuild":
                        receipt["artifacts_before"] = artifact_snapshot(private)
                    elif name == "export":
                        receipt["export"] = export_identity(output / "selected.ndjson", data["theorems"])
                        if receipt["export"]["metadata"].get("lean") != receipt["toolchain"]["lean"]:
                            raise ValueError("Export metadata does not match the selected Lean version and commit")
                    else:
                        receipt["checker_acceptance"] = checker_verdict(output / "paranoid.log")
                if source_hash_snapshot(private, receipt.get("generated_source_hashes", [])) != receipt["generated_source_hashes_after_rebuild"]:
                    raise ValueError("Generated source hashes changed during export/checking")
                if sha(output / "selected.ndjson") != receipt["export"]["sha256"]:
                    raise ValueError("Export changed while checking")
                if artifact_snapshot(private) != receipt["artifacts_before"]:
                    raise ValueError("Rebuilt proof artifacts changed during export/checking")
                if sha(private / ".kernel-packages.json") != receipt["package_overrides"]["sha256"]:
                    raise ValueError("Generated package source mapping changed during verification")
                snapshots = {".": receipt["source_before"], **receipt["dependency_sources"]}
                for directory, snapshot in snapshots.items():
                    for rel, expected in snapshot["files"].items():
                        if rel in receipt["omitted_compiled_inputs"][directory]:
                            continue
                        path = private / directory / rel
                        actual = ({"symlink": os.readlink(path)} if path.is_symlink()
                                  else sha(path) if path.is_file() else None)
                        if actual != expected:
                            raise ValueError(f"Private source changed during rebuild: {directory}/{rel}")
            if source_snapshot(root) != receipt["source_before"] or sha(manifest) != receipt["manifest_sha256"]:
                raise ValueError("Source, HEAD or theorem manifest changed during verification")
            if dependencies(root) != receipt["dependencies"]:
                raise ValueError("Dependency revisions changed during verification")
            for rel, snapshot in receipt["dependency_sources"].items():
                if source_snapshot(root / rel) != snapshot:
                    raise ValueError(f"Dependency source changed during verification: {rel}")
            if trusted_toolchain(prefix) != receipt["trusted_toolchain_files"]:
                raise ValueError("Trusted toolchain runtime or library changed during verification")
            if any(sha(bins[n]) != row["sha256"] for n, row in receipt["toolchain"]["binaries"].items()):
                raise ValueError("Checker or toolchain binary changed during verification")
            if sha(runner) != receipt["runner"]["sha256"]:
                raise ValueError("Verification runner changed during verification")
            receipt["inputs_unchanged"] = True
            receipt["passed"] = True
    except (Exception, KeyboardInterrupt) as exc:
        receipt["errors"].append(f"{type(exc).__name__}: {exc}")
    receipt["finished_at"] = utc()
    (output / "receipt.json").write_text(json.dumps(receipt, indent=2, ensure_ascii=False) + "\n")
    (output / "receipt.sha256").write_text(sha(output / "receipt.json") + "  receipt.json\n")
    print(json.dumps({"passed": receipt["passed"], "errors": receipt["errors"], "receipt": str(output / 'receipt.json')}))
    return receipt


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--manifest", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--root", type=Path, default=ROOT)
    parser.add_argument("--timeout", type=float, default=7200, help="positive seconds per subprocess (default: 7200)")
    parser.add_argument("--lock-timeout", type=float, default=600, help="nonnegative seconds")
    parser.add_argument("--threads", type=int, default=2, help="positive Lean thread count (default: 2)")
    parser.add_argument("--allow-dirty", action="store_true", help="record working-tree hashes; never claim commit-bound evidence")
    args = parser.parse_args()
    if not math.isfinite(args.timeout) or not math.isfinite(args.lock_timeout) or args.timeout <= 0 or args.lock_timeout < 0:
        parser.error("Timeout must be positive; lock timeout must be nonnegative")
    if args.threads < 1:
        parser.error("Threads must be a positive integer")
    return 0 if verify(args.root.resolve(), args.manifest.resolve(), args.output.resolve(),
                       args.timeout, args.lock_timeout, args.allow_dirty, args.threads)["passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
