#!/usr/bin/env python3
"""Sandboxed six-checker replay of explicit theorem closures, with a source receipt.

Requires already-built targets. This is selected-closure evidence, never a
whole-project verdict. Output must be a new directory outside the checkout.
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
    for package in manifest["packages"]:
        directory = (root / manifest["packagesDir"] / package["name"]).resolve()
        if root not in directory.parents or package.get("type") != "git":
            raise ValueError(f"Dependency must be an in-checkout pinned Git package: {package['name']}")
        if Path(git(directory, "rev-parse", "--show-toplevel")).resolve() != directory:
            raise ValueError(f"Missing dependency checkout: {package['name']}")
        actual = git(directory, "rev-parse", "HEAD")
        if actual != package.get("rev") or git(directory, "status", "--porcelain"):
            raise ValueError(f"Dirty or mismatched dependency: {package['name']}")
        rows.append({"name": package["name"], "url": package.get("url"), "revision": actual})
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


def clean_env(prefix, bwrap):
    # In particular, never inherit LAKE_CHECK_EXPORT, LEAN_PATH or LD_PRELOAD.
    return {"PATH": f"{prefix / 'bin'}:/usr/bin:/bin", "HOME": "/tmp",
            "LANG": "C.UTF-8", "LEAN_ABORT_ON_PANIC": "1", "COMPARATOR_BWRAP": str(bwrap)}


def sandbox(root, prefix, bwrap, command, writable_lake=False):
    args = [str(bwrap), "--ro-bind", "/", "/", "--tmpfs", "/home", "--tmpfs", "/root",
            "--tmpfs", "/run", "--tmpfs", "/var", "--tmpfs", "/tmp", "--dir", "/tmp/home",
            "--dev", "/dev", "--proc", "/proc", "--clearenv",
            "--ro-bind", str(root), str(root), "--ro-bind", str(prefix), str(prefix)]
    if writable_lake:
        args += ["--bind", str(root / ".lake"), str(root / ".lake")]
    env = clean_env(prefix, bwrap) | {"HOME": "/tmp/home", "LAKE_NO_LOCK": "1",
          "LAKE_NO_EMIT": "1", "LAKE_QUIET": "1", "LAKE_BUILD_LOG": "/tmp/freshness.log"}
    for key, value in env.items():
        args += ["--setenv", key, value]
    return args + ["--unshare-all", "--die-with-parent", "--new-session", "--chdir", str(root), "--", *command]


def run_stage(name, command, root, output, env, timeout, export=False):
    log = output / f"{name}.log"
    stdout = output / "selected.ndjson" if export else log
    row = {"name": name, "command": command, "started_at": utc(), "timed_out": False,
           "log": log.name}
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
    row.update(finished_at=utc(), log_sha256=sha(log))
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


def verify(root, manifest, output, timeout=1800, lock_timeout=600, allow_dirty=False):
    if output == root or root in output.parents:
        raise ValueError("Receipt directory must be outside the checkout")
    output.mkdir(parents=True, exist_ok=False)
    receipt = {"schema_version": 1, "started_at": utc(), "passed": False, "steps": [], "errors": [],
               "scope": "Only the explicitly selected theorem dependency closures; not the entire project",
               "source_binding": "Lake --no-build --rehash freshness plus unchanged source/artifact snapshots; not a clean rebuild",
               "sandbox": True, "required_checkers": CHECKERS, "platform": platform.platform()}
    try:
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
            if not (root / ".lake").is_dir() or (root / ".lake").is_symlink():
                raise ValueError("A private, built .lake directory is required")
            receipt["dependencies"] = dependencies(root)
            prefix, bins, receipt["toolchain"] = toolchain(root)
            env = clean_env(prefix, bins["bwrap"])
            commands = [
                ("freshness", sandbox(root, prefix, bins["bwrap"],
                    ["/bin/bash", "scripts/lake-build.sh", "--no-build", "--rehash", "--offline", *data["modules"]], True), False),
                ("export", sandbox(root, prefix, bins["bwrap"],
                    [str(bins["lake"]), "--offline", "env", str(bins["leanexport"]), *data["modules"], "--", *data["theorems"]]), True),
                ("paranoid", [str(bins["lake"]), "check", "--paranoid", f"--from-export={output / 'selected.ndjson'}"], False),
            ]
            for name, command, exporting in commands:
                row = run_stage(name, command, root, output, env, timeout, export=exporting)
                receipt["steps"].append(row)
                if row["exit_code"] != 0:
                    raise ValueError(f"{name} failed (exit {row['exit_code']}); see {row['log']}")
                if name == "freshness":
                    receipt["artifacts_before"] = artifact_snapshot(root)
                elif name == "export":
                    receipt["export"] = export_identity(output / "selected.ndjson", data["theorems"])
                    if receipt["export"]["metadata"].get("lean") != receipt["toolchain"]["lean"]:
                        raise ValueError("Export metadata does not match the selected Lean version and commit")
                else:
                    receipt["checker_acceptance"] = checker_verdict(output / "paranoid.log")
            if sha(output / "selected.ndjson") != receipt["export"]["sha256"]:
                raise ValueError("Export changed while checking")
            if artifact_snapshot(root) != receipt["artifacts_before"]:
                raise ValueError("Proof artifacts changed during export/checking")
            if source_snapshot(root) != receipt["source_before"] or sha(manifest) != receipt["manifest_sha256"]:
                raise ValueError("Source, HEAD or theorem manifest changed during verification")
            if dependencies(root) != receipt["dependencies"]:
                raise ValueError("Dependency revisions changed during verification")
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
    parser.add_argument("--timeout", type=float, default=1800, help="positive seconds per subprocess")
    parser.add_argument("--lock-timeout", type=float, default=600, help="nonnegative seconds")
    parser.add_argument("--allow-dirty", action="store_true", help="record working-tree hashes; never claim commit-bound evidence")
    args = parser.parse_args()
    if not math.isfinite(args.timeout) or not math.isfinite(args.lock_timeout) or args.timeout <= 0 or args.lock_timeout < 0:
        parser.error("Timeout must be positive; lock timeout must be nonnegative")
    return 0 if verify(args.root.resolve(), args.manifest.resolve(), args.output.resolve(),
                       args.timeout, args.lock_timeout, args.allow_dirty)["passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
