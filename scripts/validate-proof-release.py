#!/usr/bin/env python3
"""Admit retained proof evidence; never build, replay, regenerate or publish.

Evidence paths are relative to --bundle; --manifest is relative to --root.
Evidence is read from the explicit roots. The running Python interpreter, its
libraries and host /usr/bin and /bin utilities remain trusted; this is not an OS
sandbox. Subprocesses receive a minimal environment, and Lean is selected only
from the hash-checked explicit toolchain prefix. A successful admission checks consistency and
freshness of trusted execution/review records, not their authors' identity or
the truth of a physical interpretation. It is not a new kernel execution.
"""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import importlib.util
import json
import os
from pathlib import Path, PurePosixPath
import re
import subprocess
import sys

# Validation must not create Python bytecode/cache state in the release tree.
sys.dont_write_bytecode = True

CHECKERS = {"Lean paranoid": "leanchecker-paranoid", "lean4lean": "lean4lean",
            "nanoda": "nanoda_bin", "con-leche": "con-leche", "con-ron": "con-ron",
            "Lean default": "leanchecker"}
STANDARD_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
HEX = re.compile(r"[0-9a-f]{64}\Z")
NAME = re.compile(r"(?:[^\W\d]|_)(?:\w|')*(?:\.(?:[^\W\d]|_)(?:\w|')*)*\Z")
UNSET = object()


class Invalid(ValueError):
    pass


def require(condition, message):
    if not condition:
        raise Invalid(message)


def unique_pairs(pairs):
    result = {}
    for key, value in pairs:
        require(key not in result, f"Duplicate JSON key: {key}")
        result[key] = value
    return result


def decode(text):
    return json.loads(text, object_pairs_hook=unique_pairs,
                      parse_constant=lambda value: (_ for _ in ()).throw(Invalid(f"Invalid number: {value}")))


def sha(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def relative(root, value, *, file=True):
    require(isinstance(value, str) and value and "\\" not in value, "Invalid relative evidence path")
    p = PurePosixPath(value)
    require(not p.is_absolute() and all(x not in ("", ".", "..") for x in value.split("/")),
            f"Path must be normalized and relative: {value}")
    path = root
    for part in p.parts:
        path = path / part
        require(not path.is_symlink(), f"Symlink evidence path: {value}")
    require(root == path.resolve() or root in path.resolve().parents, f"Escaping path: {value}")
    if file:
        require(path.is_file(), f"Missing regular evidence file: {value}")
    return path


class Reads:
    """Recheck all consumed bytes at the end; no receipt or cache is updated."""
    def __init__(self):
        self.files = {}

    def hash(self, path, expected=UNSET):
        digest = sha(path)
        require(expected is UNSET or isinstance(expected, str) and HEX.fullmatch(expected) and digest == expected,
                f"Hash mismatch: {path}")
        require(path not in self.files or self.files[path] == digest, f"Input changed while reading: {path}")
        self.files[path] = digest
        return digest

    def json(self, path):
        self.hash(path)
        require(path.stat().st_size <= 128 * 1024 * 1024, f"JSON evidence too large: {path}")
        value = decode(path.read_text())
        require(isinstance(value, dict), f"Expected JSON object: {path}")
        return value

    def stable(self):
        for path, expected in self.files.items():
            require(sha(path) == expected, f"Input changed during admission: {path}")


def execution_environment():
    """No caller PATH, shell hooks, elan overrides or dynamic-loader settings."""
    return {"PATH": "/usr/bin:/bin", "LANG": "C.UTF-8", "LC_ALL": "C.UTF-8", "TZ": "UTC",
            "PYTHONNOUSERSITE": "1", "PYTHONDONTWRITEBYTECODE": "1",
            "GIT_OPTIONAL_LOCKS": "0", "GIT_CONFIG_GLOBAL": "/dev/null", "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_TERMINAL_PROMPT": "0", "GIT_NO_REPLACE_OBJECTS": "1",
            "GIT_CONFIG_COUNT": "1", "GIT_CONFIG_KEY_0": "core.fsmonitor", "GIT_CONFIG_VALUE_0": "false"}


def git(root, *args):
    return subprocess.check_output(["/usr/bin/git", "-c", "core.fsmonitor=false", *args], cwd=root,
                                   env=execution_environment(), text=True, stderr=subprocess.PIPE).rstrip("\n")


def snapshot(root, reads):
    require(Path(git(root, "rev-parse", "--show-toplevel")).resolve() == root, "Root is not a Git checkout")
    require(git(root, "status", "--porcelain", "--untracked-files=all") == "", f"Dirty checkout: {root}")
    files = {}
    object_format = git(root, "rev-parse", "--show-object-format")
    require(object_format in ("sha1", "sha256"), "Unknown Git object format")
    for entry in filter(None, git(root, "ls-tree", "-r", "-z", "HEAD").split("\0")):
        info, rel = entry.split("\t", 1)
        mode, kind, object_id = info.split(" ")
        require(kind == "blob" and mode in ("100644", "100755", "120000"), f"Unsupported tracked object: {rel}")
        path = root / rel
        if path.is_symlink():
            require(mode == "120000", f"Working symlink differs from HEAD mode: {rel}")
            require(path.suffix != ".lean" and rel not in ("lean-toolchain", "lakefile.toml", "lake-manifest.json"),
                    f"Symlink proof input: {rel}")
            files[rel] = {"symlink": os.readlink(path)}
            content = os.readlink(path).encode()
            digest = hashlib.new(object_format, b"blob " + str(len(content)).encode() + b"\0" + content).hexdigest()
        else:
            require(mode != "120000" and path.is_file(), f"Working file differs from HEAD mode: {rel}")
            require(bool(path.stat().st_mode & 0o111) == (mode == "100755"), f"Executable mode differs from HEAD: {rel}")
            files[rel] = reads.hash(relative(root, rel))
            h = hashlib.new(object_format, b"blob " + str(path.stat().st_size).encode() + b"\0")
            with path.open("rb") as stream:
                for block in iter(lambda: stream.read(1024 * 1024), b""): h.update(block)
            digest = h.hexdigest()
        require(digest == object_id, f"Working bytes differ from exact HEAD blob: {rel}")
    proof_inputs = {p.relative_to(root).as_posix() for p in (root / "PhysProof").rglob("*.lean")}
    require(proof_inputs <= set(files), "Untracked/ignored production Lean input outside committed tree")
    return {"commit": git(root, "rev-parse", "HEAD"), "tree": git(root, "rev-parse", "HEAD^{tree}"), "files": files}


def manifest_check(data):
    require(set(data) == {"schema_version", "modules", "theorems"} and type(data["schema_version"]) is int
            and data["schema_version"] == 1, "Unsupported selected manifest schema")
    for field in ("modules", "theorems"):
        items = data[field]
        require(isinstance(items, list) and items and all(isinstance(x, str) and NAME.fullmatch(x) for x in items),
                f"Invalid manifest {field}")
        require(len(items) == len(set(items)), f"Duplicate manifest {field}")


def exported(path, selected, requested=None):
    """Inspect record identity/closure syntax; the six kernels remain the checkers."""
    names, levels, exprs = {0: ""}, {0: ("zero", None)}, set()
    offsets, constants = {}, set()
    declarations, theorems, axioms, metadata = set(), {}, set(), None
    requested = set(selected) | set(requested or [])
    retained = {}

    def index(n, table, what):
        require(type(n) is int and n in table, f"Missing {what} index {n}")

    def decl(d, kind):
        require(isinstance(d, dict), "Malformed declaration")
        index(d.get("name"), names, "name")
        name = names[d["name"]]
        require(name and name not in declarations, f"Duplicate/empty exported declaration: {name}")
        declarations.add(name)
        if name in requested: retained[name] = (kind, d)
        index(d.get("type"), exprs, "type expression")
        for p in d.get("levelParams", []):
            index(p, names, "universe name")
        if kind in ("thm", "def", "opaque"):
            index(d.get("value"), exprs, "value expression")
        if kind == "axiom":
            require(d.get("isUnsafe") is False, "Unsafe axiom in selected export")
            axioms.add(name)
        if kind == "thm" and name in selected:
            theorems[name] = {"name": name, "declaration": d}

    with path.open("rb") as stream:
        number = 0
        while True:
            offset = stream.tell(); line = stream.readline()
            if not line: break
            number += 1
            require(len(line) <= 64 * 1024 * 1024, f"Oversized export record {number}")
            r = decode(line)
            require(isinstance(r, dict), "Invalid export record")
            if set(r) == {"meta"}:
                require(metadata is None, "Duplicate export metadata")
                metadata = r["meta"]
                require(metadata.get("format", {}).get("version") == "3.1.0", "Unsupported export format")
            elif "in" in r:
                require(set(r) in ({"in", "str"}, {"in", "num"}), "Unknown name record")
                n = r["in"]; v = r.get("str", r.get("num"))
                require(type(n) is int and n > 0 and n not in names, "Duplicate name index")
                index(v.get("pre"), names, "prefix")
                component = v.get("str") if "str" in r else v.get("i")
                require(isinstance(component, str) if "str" in r else type(component) is int and component >= 0,
                        "Invalid name component")
                names[n] = (names[v["pre"]] + "." if names[v["pre"]] else "") + str(component)
            elif "il" in r:
                n = r["il"]; fields = set(r) - {"il"}
                require(type(n) is int and n > 0 and n not in levels and len(fields) == 1, "Invalid level record")
                kind = fields.pop(); v = r[kind]
                if kind == "param": index(v, names, "level parameter")
                elif kind == "succ": index(v, levels, "level")
                elif kind in ("max", "imax"):
                    require(isinstance(v, list) and len(v) == 2, "Invalid level pair")
                    for item in v: index(item, levels, "level")
                else: raise Invalid(f"Unknown level kind: {kind}")
                levels[n] = (kind, v)
            elif "ie" in r:
                n = r["ie"]; fields = set(r) - {"ie"}
                require(type(n) is int and n >= 0 and n not in exprs and len(fields) == 1, "Invalid expression record")
                kind = fields.pop(); v = r[kind]
                if kind == "sort": index(v, levels, "sort level")
                elif kind == "const":
                    index(v.get("name"), names, "constant name")
                    constants.add(names[v["name"]])
                    require(isinstance(v.get("us"), list), "Missing constant levels")
                    for u in v["us"]: index(u, levels, "constant level")
                elif kind in ("app", "lam", "forallE", "letE", "proj"):
                    fields = {"app": ("fn", "arg"), "lam": ("type", "body"),
                              "forallE": ("type", "body"), "letE": ("type", "value", "body"), "proj": ("struct",)}[kind]
                    for f in fields: index(v.get(f), exprs, "expression")
                    if kind == "proj": index(v.get("typeName"), names, "projection type")
                elif kind == "bvar":
                    require(type(v) is int and v >= 0, "Invalid natural expression")
                elif kind == "natVal":
                    require(isinstance(v, str) and re.fullmatch(r"0|[1-9][0-9]*", v), "Invalid natural literal")
                elif kind == "strVal": require(isinstance(v, str), "Invalid string expression")
                else: raise Invalid(f"Unknown expression kind: {kind}")
                exprs.add(n)
                offsets[n] = offset
            elif len(r) == 1 and next(iter(r)) in ("thm", "def", "opaque", "axiom", "quot"):
                kind = next(iter(r)); decl(r[kind], kind)
            elif set(r) == {"inductive"}:
                block = r["inductive"]
                require(set(block) == {"types", "ctors", "recs"}, "Malformed inductive block")
                for kind, rows in block.items():
                    require(isinstance(rows, list), "Invalid inductive records")
                    for d in rows:
                        decl(d, kind)
                        for rule in d.get("rules", []): index(rule.get("rhs"), exprs, "recursor rhs")
            else: raise Invalid(f"Unknown export record on line {number}")
    require(metadata is not None and set(theorems) == set(selected), "Selected theorem missing or wrong kind")
    require(set(retained) == requested, f"Contract definition missing from actual kernel export: {sorted(requested - set(retained))[:8]}")
    require(constants <= declarations, f"Export references undeclared constants: {sorted(constants - declarations)[:8]}")
    require(axioms <= STANDARD_AXIOMS, f"Nonstandard export axioms: {sorted(axioms - STANDARD_AXIOMS)}")
    type_hashes, identities = {}, {}
    for name in sorted(requested):
        kind, decl = retained[name]
        params = {n: i for i, n in enumerate(decl["levelParams"])}
        require(len(params) == len(decl["levelParams"]), "Duplicate universe parameter")
        def level(i):
            tag, value = levels[i]
            if tag == "zero": return ["zero"]
            if tag == "param":
                require(value in params, "Unbound universe parameter in selected type")
                return ["param", params[value]]
            if tag == "succ": return ["succ", level(value)]
            return [tag, *[level(j) for j in value]]
        def identifier(i):
            # The selected exporter currently supports unquoted identifiers.
            # Fail closed on names whose Lean escaping needs richer handling.
            n = names[i]
            require(all(part.isdecimal() or NAME.fullmatch(part) for part in n.split(".")),
                    f"Unsupported quoted identifier in selected type: {n}")
            return n
        hashes, binder_hashes, nodes = {}, {}, {}
        source = path.open("rb")
        def term_hash(root):
            stack = [(root, False)]
            while stack:
                i, finishing = stack.pop()
                if i in hashes: continue
                if not finishing:
                    source.seek(offsets[i]); row = decode(source.readline()); tag = (set(row) - {"ie"}).pop(); v = row[tag]
                    fields = {"app": ("fn", "arg"), "lam": ("type", "body"), "forallE": ("type", "body"),
                              "letE": ("type", "value", "body"), "proj": ("struct",)}.get(tag, ())
                    nodes[i] = (tag, v, fields); stack.append((i, True))
                    stack.extend((v[f], False) for f in reversed(fields) if v[f] not in hashes)
                    continue
                tag, v, fields = nodes.pop(i)
                children = [hashes[v[f]] for f in fields]
                if tag == "const": node = ["const", identifier(v["name"]), [level(u) for u in v["us"]]]
                elif tag == "sort": node = ["sort", level(v)]
                elif tag in ("lam", "forallE"):
                    info = {"default": "explicit", "implicit": "implicit", "strictImplicit": "strictImplicit", "instImplicit": "instance"}
                    require(v.get("binderInfo") in info, "Unknown binder information")
                    node = ["forall" if tag == "forallE" else "lam", info[v["binderInfo"]], *children]
                elif tag == "proj": node = ["proj", identifier(v["typeName"]), v["idx"], *children]
                elif tag in ("app", "letE"): node = ["let" if tag == "letE" else tag, *children]
                else: node = [{"natVal": "nat", "strVal": "string"}.get(tag, tag), int(v) if tag == "natVal" else v]
                hashes[i] = hashlib.sha256(json.dumps(node, ensure_ascii=False, separators=(",", ":")).encode()).hexdigest()
                erased = list(node)
                if fields:
                    erased[-len(fields):] = [binder_hashes[v[f]] for f in fields]
                if tag in ("lam", "forallE"): erased[1] = "binder"
                binder_hashes[i] = hashlib.sha256(json.dumps(erased, ensure_ascii=False, separators=(",", ":")).encode()).hexdigest()
            return hashes[root]
        try:
            type_hashes[name] = term_hash(decl["type"])
            value_hash = term_hash(decl["value"]) if kind in ("def", "opaque") else None
            mutual = lambda: [identifier(n) for n in decl.get("all", [])]
            if kind == "def":
                hint = decl.get("hints")
                if isinstance(hint, dict) and set(hint) == {"regular"}: hint = ["regular", hint["regular"]]
                require(hint in ("abbrev", "opaque") or isinstance(hint, list), "Unsupported definition hints")
                meta = {"mutual": mutual(), "hints": hint, "safety": "Lean.DefinitionSafety." + decl["safety"]}
            elif kind in ("thm", "opaque"): meta = {"mutual": mutual()}
            elif kind == "types":
                meta = {k: decl[k] for k in ("numParams", "numIndices", "numNested", "isRec", "isReflexive")}
                meta.update(mutual=mutual(), constructors=[identifier(n) for n in decl["ctors"]])
            elif kind == "ctors":
                meta = {"inductive": identifier(decl["induct"]), "constructorIndex": decl["cidx"],
                        "numParams": decl["numParams"], "numFields": decl["numFields"]}
            elif kind == "recs":
                meta = {k: decl[k] for k in ("numParams", "numIndices", "numMotives", "numMinors")}
                meta.update(mutual=mutual(), kReduction=decl["k"], rules=[
                    {"constructor": identifier(rule["ctor"]), "numFields": rule["nfields"], "rhsHash": term_hash(rule["rhs"])}
                    for rule in decl["rules"]])
            elif kind == "quot": meta = {"quotientKind": {"ctor": "constructor", "ind": "induction"}.get(decl["kind"], decl["kind"])}
            else: meta = {}
            identities[name] = {"kind": {"thm": "theorem", "def": "definition", "types": "inductive", "ctors": "constructor",
                                         "recs": "recursor", "quot": "quotient"}.get(kind, kind),
                "typeHash": type_hashes[name], "valueHash": value_hash, "universeCount": len(params),
                "typeExactNamesBinderErasedHash": binder_hashes[decl["type"]],
                "declarationMetadata": meta, "unsafe": decl.get("isUnsafe", decl.get("safety") == "unsafe"),
                "partial": decl.get("safety") == "partial"}
        finally: source.close()
    return {"metadata": metadata, "selected_theorems": [theorems[n] for n in selected],
            "axioms": sorted(axioms), "type_sha256": {n: type_hashes[n] for n in selected}, "declaration_identities": identities}


def checker_log(path, axioms):
    lines = path.read_text().splitlines()
    for name in CHECKERS:
        require(lines.count(f"{name} kernel accepts the solution") == 1, f"Missing/duplicate checker acceptance: {name}")
    policies = [s for s in lines if s == "Uses no axioms" or s.startswith("Uses axioms:")]
    require(len(policies) == 1, "Missing/duplicate axiom-policy result")
    if policies[0] == "Uses no axioms": actual = []
    else:
        require(policies[0].startswith("Uses axioms: "), "Malformed axiom-policy result")
        actual = policies[0][len("Uses axioms: "):].split(", ")
        require(actual and len(actual) == len(set(actual)), "Malformed axiom list")
    require(set(actual) == set(axioms) and set(actual) <= STANDARD_AXIOMS,
            "Log axiom policy disagrees with actual export")


def steps_check(receipt, base, reads, expected=None):
    steps = receipt.get("steps")
    require(isinstance(steps, list) and steps, "Missing execution steps")
    names = [s.get("name") for s in steps]
    require(len(names) == len(set(names)) and (expected is None or names == expected), "Missing/duplicate/wrong execution steps")
    for row in steps:
        require(type(row.get("exit_code")) is int and row["exit_code"] == 0 and row.get("timed_out", False) is False,
                f"Unsuccessful step: {row.get('name')}")
        reads.hash(relative(base, row.get("log")), row.get("log_sha256"))
    return {row["name"]: row for row in steps}


def kernel_commands_check(receipt, steps, manifest, export_name):
    """Check schema-2 producer argv, without following historical absolute paths.

    Relocation changes where we read retained bytes, never what a recorded command
    checked. Path identities inside the original command/receipt must still agree.
    """
    def absolute(value):
        require(isinstance(value, str) and value.startswith("/") and "\\" not in value
                and all(p not in ("", ".", "..") for p in value.split("/")[1:]), "Non-canonical recorded execution path")
        return PurePosixPath(value)
    bins = receipt["toolchain"]["binaries"]
    prefix = absolute(bins["lean"]["path"]).parent.parent
    for name in set(bins) - {"bwrap"}:
        require(absolute(bins[name]["path"]) == prefix / "bin" / name, "Recorded executable path disagrees with toolchain inventory")
    bwrap = absolute(bins["bwrap"]["path"])
    argv = steps["paranoid"].get("command", [])
    require(len(argv) == 4 and argv[:3] == [str(prefix / "bin/lake"), "check", "--paranoid"]
            and isinstance(argv[3], str) and argv[3].startswith("--from-export="), "Unexpected paranoid-check command")
    exported_path = absolute(argv[3][len("--from-export="):])
    require(exported_path.name == export_name == "selected.ndjson", "Paranoid command checked a different export")
    private = exported_path.parent / "rebuild"
    threads = receipt.get("resources", {}).get("lean_num_threads")
    require(type(threads) is int and threads > 0, "Missing exact rebuild thread resource")
    generated = receipt.get("generated_source_hashes", [])
    require(isinstance(generated, list), "Invalid generated-source exception list")
    writable = []
    for row in generated:
        rel = row.get("path")
        require(isinstance(rel, str) and not rel.startswith("/") and "\\" not in rel
                and all(p not in ("", ".", "..") for p in rel.split("/")), "Invalid writable source exception")
        require(rel not in writable, "Duplicate writable source exception")
        writable.append(rel)
    def sandbox(command, rebuild=False):
        argv = [str(bwrap), "--ro-bind", "/", "/", "--tmpfs", "/home", "--tmpfs", "/root",
                "--tmpfs", "/run", "--tmpfs", "/var", "--tmpfs", "/tmp", "--dir", "/tmp/home",
                "--dev", "/dev", "--proc", "/proc", "--clearenv",
                "--ro-bind", str(private), str(private), "--ro-bind", str(prefix), str(prefix)]
        if rebuild:
            argv += ["--bind", str(private / ".lake"), str(private / ".lake"),
                     "--ro-bind", str(private / ".lake/packages"), str(private / ".lake/packages")]
            for dep in receipt["dependencies"]:
                p = str(private / dep["directory"] / ".lake"); argv += ["--bind", p, p]
            for rel in writable:
                p = str(private / rel); argv += ["--bind", p, p]
        env = {"PATH": f"{prefix / 'bin'}:/usr/bin:/bin", "HOME": "/tmp/home", "LANG": "C.UTF-8",
               "LEAN_ABORT_ON_PANIC": "1", "COMPARATOR_BWRAP": str(bwrap), "LAKE_ARTIFACT_CACHE": "false",
               "LAKE_NO_CACHE": "1", "LEAN_NUM_THREADS": str(threads), "LAKE_NO_LOCK": "1",
               "LAKE_NO_EMIT": "1", "LAKE_QUIET": "1", "LAKE_BUILD_LOG": "/tmp/rebuild.log"}
        for key, value in env.items(): argv += ["--setenv", key, value]
        return argv + ["--unshare-all", "--die-with-parent", "--new-session", "--chdir", str(private), "--", *command]
    require(steps["rebuild"].get("command") == sandbox(["/bin/bash", "scripts/lake-build.sh", "--offline",
        "--no-cache", "--packages=.kernel-packages.json", *manifest["modules"]], True), "Rebuild command/sandbox/scope mismatch")
    require(steps["export"].get("command") == sandbox([str(prefix / "bin/lake"), "--offline",
        "--packages=.kernel-packages.json", "env", str(prefix / "bin/leanexport"), *manifest["modules"], "--", *manifest["theorems"]]),
        "Export command/sandbox/selected-theorem scope mismatch")
    return private


def kernel_check(root, bundle, receipt_path, manifest, manifest_sha, current, prefix, bwrap, reads, requested):
    r = reads.json(receipt_path); base = receipt_path.parent
    sidecar = relative(base, "receipt.sha256")
    reads.hash(sidecar)
    require(sidecar.read_text() == reads.hash(receipt_path) + "  receipt.json\n", "Kernel receipt sidecar mismatch")
    require(type(r.get("schema_version")) is int and r["schema_version"] == 2, "Kernel receipt must use schema 2")
    for key in ("passed", "commit_bound", "inputs_unchanged", "sandbox"):
        require(r.get(key) is True, f"Kernel receipt lacks {key}")
    require(r.get("errors") == [] and r.get("initial_status") == "", "Kernel receipt has errors/dirty state")
    require(r.get("source_before") == current, "Kernel source snapshot does not match clean release commit")
    require(r.get("manifest") == manifest and r.get("manifest_sha256") == manifest_sha, "Kernel manifest mismatch")
    require(r.get("required_checkers") == CHECKERS and set(r.get("checker_acceptance", {})) == set(CHECKERS)
            and all(v is True for v in r["checker_acceptance"].values()), "Incomplete six-checker mapping")
    require(r.get("resources", {}).get("network") is False and r["resources"].get("artifact_cache") is False,
            "Kernel receipt used network or artifact cache")
    reads.hash(relative(root, "scripts/verify-kernels.py"), r.get("runner", {}).get("sha256"))
    dependency_check(root, r, reads)
    tc = r.get("toolchain", {}); pin = relative(root, "lean-toolchain").read_text().strip()
    require(tc.get("pin") == pin and tc.get("lean", {}).get("version") == pin.split(":")[-1].removeprefix("v"),
            "Toolchain pin/version mismatch")
    binary_names = {"lean", "lake", "leanexport", "bwrap", *CHECKERS.values()}
    require(set(tc.get("binaries", {})) == binary_names, "Incomplete toolchain executable inventory")
    for name in binary_names:
        path = bwrap if name == "bwrap" else relative(prefix, "bin/" + name)
        reads.hash(path, tc["binaries"][name].get("sha256"))
    actual = {str(p.relative_to(prefix)): reads.hash(p) for area in ("bin", "lib")
              for p in sorted((prefix / area).rglob("*")) if p.is_file()}
    require(actual and actual == r.get("trusted_toolchain_files"), "Toolchain runtime/stdlib content inventory mismatch")
    steps = steps_check(r, base, reads, ["rebuild", "export", "paranoid"])
    ex = r.get("export", {}); export_path = relative(base, ex.get("file"))
    original_private = kernel_commands_check(r, steps, manifest, ex.get("file"))
    policies = local_module("verify-kernels.py").SOURCE_HASH_SIDECARS
    expected_generated = []
    for dep in r["dependencies"]:
        if dep["name"] not in policies: continue
        revision, targets = policies[dep["name"]]
        require(dep["revision"] == revision, "Unreviewed generated source-hash dependency revision")
        for target in targets:
            rel = dep["directory"] + "/" + target + ".hash"
            inputs = {p: r["dependency_sources"][dep["directory"]]["files"][p] for p in (target, target + ".trace")}
            expected_generated.append({"dependency": dep["name"], "revision": revision, "source_inputs": inputs,
                "path": rel, "mount": {"source": str(original_private / rel), "destination": str(original_private / rel),
                                        "writable_during": "rebuild only"},
                "initial_sha256": hashlib.sha256(b"").hexdigest()})
    require(r.get("generated_source_hashes") == expected_generated, "Unreviewed writable generated-source exception")
    generated_after = r.get("generated_source_hashes_after_rebuild", {})
    require(isinstance(generated_after, dict) and set(generated_after) == {r["path"] for r in expected_generated}
            and all(isinstance(h, str) and HEX.fullmatch(h) for h in generated_after.values()), "Missing generated-sidecar hashes")
    reads.hash(export_path, ex.get("sha256"))
    found = exported(export_path, manifest["theorems"], requested)
    require(found["metadata"] == ex.get("metadata") and found["metadata"].get("lean") == tc.get("lean"), "Export metadata mismatch")
    require(found["selected_theorems"] == ex.get("selected_theorems"), "Receipt declaration identities disagree with export")
    checker_log(relative(base, steps["paranoid"]["log"]), found["axioms"])
    artifacts = r.get("artifacts_before")
    require(isinstance(artifacts, dict) and artifacts and all(isinstance(k, str) and isinstance(v, str)
            and HEX.fullmatch(v) for k, v in artifacts.items()), "Missing rebuild artifact inventory")
    retained_build = base / "rebuild"
    require(not retained_build.is_symlink(), "Symlink rebuild tree")
    if retained_build.exists():
        require(retained_build.is_dir(), "Retained rebuild is not a directory")
        actual_artifacts = {str(p.relative_to(retained_build)): reads.hash(relative(retained_build, str(p.relative_to(retained_build))))
                            for p in sorted((retained_build / ".lake").rglob("*.olean*")) if p.is_file()}
        require(actual_artifacts == artifacts, "Retained rebuild artifacts incomplete or changed")
        for path, digest in generated_after.items(): reads.hash(relative(retained_build, path), digest)
    override = r.get("package_overrides")
    require(isinstance(override, dict), "Missing private rebuild package override descriptor")
    override_path = relative(base, override.get("file")); reads.hash(override_path, override.get("sha256"))
    packages = reads.json(relative(root, "lake-manifest.json"))["packages"]
    expected_packages = []
    for package, dep in zip(packages, r["dependencies"]):
        directory = original_private / dep["directory"]
        if package.get("subDir"):
            subdir = package["subDir"]
            require(isinstance(subdir, str) and not subdir.startswith("/")
                    and all(p not in ("", ".", "..") for p in subdir.split("/")), "Unsafe dependency subdirectory")
            directory /= subdir
        expected_packages.append({k: value for k, value in package.items() if k not in ("url", "rev", "inputRev", "subDir", "type")} |
                                 {"type": "path", "dir": str(directory), "copy": False})
    require(reads.json(override_path) == {"version": "1.3.0", "packages": expected_packages}, "Private package override differs from pinned sources")
    return r, {"status": "accepted", "scope": "selected theorem closures only", "theorems": manifest["theorems"],
               "axioms": found["axioms"], "receipt_sha256": reads.hash(receipt_path), "export_sha256": ex["sha256"],
               "type_sha256": found["type_sha256"], "fresh_kernel_execution": False,
               "declaration_identities": found["declaration_identities"],
               "authenticated_execution": False, "rebuild_artifacts_retained": retained_build.is_dir(),
               "rebuild_artifact_grade": "retained hashes checked" if retained_build.is_dir() else "not retained; execution provenance trusted"}


def dependency_check(root, receipt, reads):
    pins = reads.json(relative(root, "lake-manifest.json"))
    require(pins.get("packagesDir") == ".lake/packages" and isinstance(pins.get("packages"), list), "Unsupported dependency layout")
    rows = []; sources = {}
    for p in pins["packages"]:
        require(p.get("type") == "git" and isinstance(p.get("name"), str), "Unpinned dependency")
        rel = ".lake/packages/" + p["name"]
        directory = relative(root, rel, file=False)
        snap = snapshot(directory, reads)
        require(snap["commit"] == p.get("rev"), f"Dependency pin mismatch: {p['name']}")
        rows.append({"name": p["name"], "url": p.get("url"), "revision": p["rev"], "directory": rel})
        sources[rel] = snap
    require(len(rows) == len({p['name'] for p in rows}), "Duplicate dependency")
    require(rows == receipt.get("dependencies") and sources == receipt.get("dependency_sources"), "Dependency receipt mismatch")


def local_module(filename):
    """Load only the companion shipped beside this trusted validator, never bundle code."""
    path = Path(__file__).resolve().parent / filename
    spec = importlib.util.spec_from_file_location("proof_release_" + filename.replace("-", "_").replace(".", "_"), path)
    module = importlib.util.module_from_spec(spec)
    # Companion imports resolve only alongside this installed/reviewed script.
    directory = str(path.parent)
    sys.path.insert(0, directory)
    try:
        spec.loader.exec_module(module)
    finally:
        sys.path.remove(directory)
    return module


def instruments_check(root, reads):
    """Do not execute a companion that differs from the reviewed release source."""
    for filename in ("validate-proof-release.py", "verify-kernels.py", "axiom-closure-census.py", "_honesty_binding.py",
                     "proof-declaration-audit.py", "_lean_comments.py", "_lean_sources.py"):
        installed = Path(__file__).resolve().parent / filename
        reads.hash(installed, reads.hash(relative(root, "scripts/" + filename)))


def census_check(root, census_path, pure_path, selected, reads, prefix):
    census = reads.json(census_path); pure = reads.json(pure_path)
    status = local_module("axiom-closure-census.py").census_status(
        census, pure, root=root, toolchain_prefix=prefix, command_env=execution_environment())
    require(status.get("current") is True and status.get("coverage", {}).get("complete") is True,
            f"Census incomplete/stale: {status.get('reasons')}")
    for name in selected:
        require(name not in census.get("impure", {}) and name in pure.get("pure_modules", {}),
                f"Selected theorem missing or impure in compiled census: {name}")
    return ({"status": "current", "binding_sha256": status.get("binding_sha256"),
             "coverage": status["coverage"], "axiom_policy": "selected roots standard-only, not necessarily axiom-free",
             "source_to_artifact_correspondence": "not established for full census; selected contract cones checked separately"}, status["binding"])


def definition_correspondence(identities, rows, cone, selected, binder_hashes):
    require(cone == set(identities), "Kernel/contract definition-cone inventories disagree")
    differences = []
    for name in sorted(cone):
        actual = identities[name]; recorded = rows[name]
        fields = ("kind", "typeHash", "universeCount", "declarationMetadata", "unsafe", "partial")
        if actual["kind"] in ("definition", "opaque"): fields += ("valueHash",)
        for field in fields:
            if field == "typeHash" and actual[field] != recorded.get(field) and name not in selected \
                    and actual["kind"] == recorded.get("kind") == "theorem" \
                    and actual.get("typeExactNamesBinderErasedHash") == binder_hashes.get(name) \
                    and isinstance(binder_hashes.get(name), str) and HEX.fullmatch(binder_hashes[name]):
                # Pinned LeanExport interns Expr using BEq Expr = Expr.eqv,
                # which ignores binder annotations. Permit only this isolated
                # presentation difference on non-selected theorem helpers.
                # Constants, universes, types and data values remain exact.
                differences.append({"name": name, "snapshot_type_sha256": recorded[field],
                    "export_type_sha256": actual[field], "exact_names_binder_erased_sha256": binder_hashes[name],
                    "classification": "exporter binder-annotation loss; exact names and remaining structure preserved"})
                continue
            require(actual.get(field) == recorded.get(field), f"Contract definition differs from fresh kernel export: {name}.{field}")
    return differences


def contract_check(root, report_path, review_path, manifest_sha, selected, current, binding, kernel, evidence_hashes, reads,
                   baseline_input=None):
    r = reads.json(report_path); review = reads.json(review_path)
    require(type(r.get("schema_version")) is int and r["schema_version"] == 1
            and r.get("kind") == "proof-declaration-audit", "Unsupported contract report")
    require(r.get("status") in ("pass", "review_required") and r.get("violations") == []
            and r.get("unknown_reasons") == [] and r.get("coverage", {}).get("complete") is True,
            "Contract extraction/policy failed or unknown")
    source = r.get("source", {})
    require(source.get("commit") == current["commit"] and source.get("tree") == current["tree"], "Contract source commit mismatch")
    production = {p: h for p, h in current["files"].items()
                  if p == "PhysProof.lean" or p.startswith("PhysProof/") and p.endswith(".lean")
                  or p in ("lean-toolchain", "lakefile.toml", "lakefile.lean", "lake-manifest.json")}
    encoded = json.dumps(dict(sorted(production.items())), ensure_ascii=False, separators=(",", ":")).encode()
    require(source.get("files") == production and source.get("input_sha256") == hashlib.sha256(encoded).hexdigest(),
            "Contract production-input binding mismatch")
    require(source.get("toolchain_sha256") == reads.hash(relative(root, "lean-toolchain"))
            and source.get("manifest_sha256") == reads.hash(relative(root, "lake-manifest.json")), "Contract pin binding mismatch")
    require(r.get("selected_theorems") == selected, "Contract selected-name census mismatch")
    rows = r.get("contracts", [])
    require(isinstance(rows, list) and len(rows) == len(selected) and {x.get('name') for x in rows} == set(selected), "Incomplete/duplicate contract rows")
    require(all(x.get("status") in ("pass", "review_required") and x.get("violations") == [] for x in rows), "Failed contract row")
    for row in rows:
        require(row.get("type_sha256") == kernel["type_sha256"][row["name"]], "Contract type differs from kernel export")
    # Historical absolute paths are data only. Relocated bundles retain these
    # descriptors' basenames beside report.json; never follow external paths.
    def retained(desc):
        require(isinstance(desc, dict) and isinstance(desc.get("path"), str), "Missing contract artifact descriptor")
        p = relative(report_path.parent, Path(desc["path"]).name)
        reads.hash(p, desc.get("sha256")); return p
    snap = reads.json(retained(r.get("snapshot")))
    require(snap.get("source") == source and snap.get("coverage") == r.get("coverage")
            and snap.get("complete") is True, "Contract snapshot binding/coverage mismatch")
    bound = reads.json(retained(r.get("source_artifact_binding")))
    binding_api = local_module("_honesty_binding.py")
    require(binding_api.binding_digest(bound) == binding_api.binding_digest(binding),
            "Contract and census compiled-input bindings differ")
    require(snap.get("source_artifact_binding") == r.get("source_artifact_binding"), "Contract snapshot/report artifact descriptors differ")
    require(r["source_artifact_binding"].get("content_sha256") == hashlib.sha256(
        json.dumps(bound, sort_keys=True, ensure_ascii=False, separators=(",", ":")).encode()).hexdigest(), "Contract binding content hash mismatch")
    dep_sources = {name: {key: dep.get(key) for key in ("revision", "pin", "source_files")}
                   for name, dep in binding.get("dependencies", {}).items()}
    require(source.get("dependency_source_sha256") == hashlib.sha256(json.dumps(dep_sources, sort_keys=True,
        ensure_ascii=False, separators=(",", ":")).encode()).hexdigest(), "Contract dependency-source digest mismatch")
    module = local_module("proof-declaration-audit.py")
    contract_path = relative(root, "verification/proof-contracts.json")
    contracts = module.load_contracts(contract_path)
    raw = retained(snap.get("raw_export"))
    binder_hashes = {}
    with raw.open() as stream:
        for line in stream:
            raw_row = decode(line)  # reject duplicate keys before companion parsing
            if raw_row.get("record") == "declaration" and raw_row.get("kind") == "theorem":
                binder_hashes[raw_row["name"]] = module.dag_hash(raw_row["typeNodes"], raw_row["typeRoot"],
                                                               private=False, binder_info=False)
    imports = sorted({c["module"] for c in contracts})
    if snap["coverage"].get("mode") == "all_project_modules":
        all_modules = {p[:-5].replace("/", ".") for p in production if p.endswith(".lean")}
        imports = ["PhysProof", *sorted(all_modules - set(module.project_modules(root, ["PhysProof"])))]
    else:
        require(snap["coverage"].get("mode") == "selected", "Unknown contract coverage mode")
    require(snap["coverage"].get("requested_modules") == imports, "Contract import roots disagree with declared scope")
    expected_modules = module.project_modules(root, imports)
    require(snap["coverage"].get("exported_modules") == expected_modules, "Contract owning-module inventory differs from source")
    header, actual_rows = module.read_export(raw, expected_modules, imports)
    require(snap.get("declarations") == [actual_rows[n] for n in sorted(actual_rows)], "Contract snapshot does not match raw declarations")
    expected_instruments = ("scripts/ExportProofDeclarations.lean", "scripts/proof-declaration-audit.py",
                            "scripts/lake-build.sh", "scripts/build-status.py", "scripts/_honesty_binding.py", "scripts/_lean_comments.py")
    recorded = snap.get("instrument_sha256", {})
    require(set(recorded) == set(expected_instruments) and r.get("instrument_sha256") == recorded,
            "Missing contract instrumentation identity")
    for path, digest in recorded.items(): reads.hash(relative(root, path), digest)
    require(snap.get("exporter_sha256") == recorded["scripts/ExportProofDeclarations.lean"]
            and snap.get("audit_script_sha256") == recorded["scripts/proof-declaration-audit.py"], "Contract instrument aliases mismatch")
    for label in ("build", "export"):
        command = reads.json(relative(report_path.parent, label + ".command.json"))
        require(command == snap.get(label), f"Contract {label} command differs from reviewed snapshot")
        require(isinstance(command.get("cwd"), str) and Path(command["cwd"]).is_absolute()
                and command["cwd"] == bound.get("root"), "Contract command cwd differs from recorded input root")
        require(type(command.get("exit_code")) is int and command["exit_code"] == 0
                and command.get("timed_out", False) is False, "Contract command failed or timed out")
        reads.hash(relative(report_path.parent, label + ".log"), command.get("log_sha256"))
        argv = command.get("command", [])
        if label == "build":
            require(command == snap.get("build") and argv == ["bash", "scripts/lake-build.sh", *imports], "Contract build scope mismatch")
        else:
            require(len(argv) >= 6 and argv[:5] == ["lake", "env", "lean", "--run", "scripts/ExportProofDeclarations.lean"]
                    and Path(argv[5]).name == raw.name and argv[6:] == imports, "Contract exporter command scope mismatch")
    require(baseline_input is None or r.get("baseline"), "Explicit baseline supplied but contract report has no baseline")
    if r.get("baseline"):
        path = baseline_input if baseline_input is not None else retained(r["baseline"])
        reads.hash(path, r["baseline"].get("sha256")); baseline = reads.json(path)
    else: baseline = None
    recomputed = module.audit(snap, contracts, baseline)
    for key in ("status", "passed", "semantic_review_needed", "selected_theorems", "contracts", "violations", "unknown_reasons", "comparison"):
        require(r.get(key) == recomputed.get(key), f"Contract report disagrees with retained extraction: {key}")
    cone = set().union(*(set(row["definition_closure"]["project_declarations"]) for row in recomputed["contracts"]))
    binder_differences = definition_correspondence(kernel["declaration_identities"], actual_rows, cone, selected, binder_hashes)
    reads.hash(relative(root, "verification/proof-contracts.json"), r.get("contracts_sha256"))
    require(type(review.get("schema_version")) is int and review["schema_version"] == 1
            and review.get("kind") == "proof-release-review", "Missing explicit review attestation")
    require(review.get("source_commit") == current["commit"] and review.get("source_tree") == current["tree"]
            and review.get("contract_report_sha256") == reads.hash(report_path)
            and review.get("selected_manifest_sha256") == manifest_sha, "Review attestation binding mismatch")
    require(review.get("evidence_sha256") == evidence_hashes, "Review does not endorse this exact evidence bundle")
    execution = review.get("execution_review", {})
    require(execution.get("decision") == "accepted" and isinstance(execution.get("reviewer"), str)
            and execution["reviewer"].strip() and isinstance(execution.get("reason"), str) and execution["reason"].strip(),
            "Execution provenance requires explicit integrator/CI review")
    decisions = review.get("decisions", [])
    required_names = set(selected) | set((r.get("comparison") or {}).get("public_review_candidates", []))
    require(isinstance(decisions, list) and len(decisions) == len(required_names)
            and {x.get('name') for x in decisions} == required_names, "Missing/duplicate per-declaration review")
    require(all(x.get("decision") == "approved" and isinstance(x.get("reviewer"), str) and x["reviewer"].strip()
                and isinstance(x.get("reason"), str) and x["reason"].strip() for x in decisions), "Unapproved semantic review")
    empirical = review.get("empirical_review", {"status": "not_established"})
    # This interface records an explicit boundary; it cannot certify an empirical review.
    require(isinstance(empirical, dict) and empirical.get("status") in ("not_established", "not_applicable"),
            "Empirical evidence needs a separate validator; no inferred empirical approval")
    return {"status": "explicit_review_recorded", "report_status": r["status"], "review_sha256": reads.hash(review_path),
            "reviewer_identity_authenticated": False, "scientific_truth_established": False,
            "selected_definition_correspondence": {"status": "matched_fresh_export", "declarations": len(cone),
                "fields": "types, raw data-definition values, constructor/recursor metadata, safety and universes",
                "nonselected_helper_binder_presentation_differences": binder_differences,
                "scope": "selected contract project definition cones; no global semantic equivalence claim"}}, empirical


def validate(args):
    result = {"schema_version": 1, "kind": "proof-release-admission", "claim": args.claim, "passed": False,
              "authenticated_execution": False, "fresh_kernel_execution": False, "scientific_truth_established": False,
              "errors": [], "selected_certification": {"status": "not_established"},
              "compiled_census": {"status": "not_established"}, "semantic_review": {"status": "not_established"},
              "full_build": {"status": "not_established"}, "ordinary_envcheck": {"status": "not_established"},
              "public_clone": {"status": "not_established"}, "empirical_review": {"status": "not_established"},
              "trust_boundary": "Retained execution and explicit review provenance are trusted records, not authenticated identities; this validator reruns no kernel or build."}
    reads = Reads()
    try:
        root = args.root.resolve(); bundle = args.bundle.resolve(); prefix = args.toolchain_root.resolve()
        require(root.is_dir() and bundle.is_dir() and prefix.is_dir(), "Missing explicit input directory")
        require(bundle != root and root not in bundle.parents and bundle not in root.parents,
                "Evidence bundle and release checkout must be disjoint")
        bwrap = args.bubblewrap.resolve(); require(bwrap.is_file(), "Missing explicitly selected bubblewrap executable")
        current = snapshot(root, reads); result["source_commit"] = current["commit"]; result["source_tree"] = current["tree"]
        instruments_check(root, reads)
        manifest_path = relative(root, args.manifest)
        require(args.manifest in current["files"] and isinstance(current["files"][args.manifest], str),
                "Selected manifest must be a committed regular file")
        manifest = reads.json(manifest_path); manifest_check(manifest)
        manifest_sha = reads.hash(manifest_path)
        contract_preview = reads.json(relative(bundle, args.contracts))
        requested = set(manifest["theorems"])
        for row in contract_preview.get("contracts", []):
            names = row.get("definition_closure", {}).get("project_declarations")
            require(isinstance(names, list) and all(isinstance(n, str) and n for n in names), "Missing contract definition-cone inventory")
            requested.update(names)
        receipt, result["selected_certification"] = kernel_check(root, bundle, relative(bundle, args.kernel_receipt),
            manifest, manifest_sha, current, prefix, bwrap, reads, requested)
        census_path = relative(bundle, args.census); pure_path = relative(bundle, args.pure_census)
        result["compiled_census"], binding = census_check(root, census_path, pure_path, manifest["theorems"], reads, prefix)
        require(binding.get("toolchain", {}).get("lean") == receipt["toolchain"]["lean"]
                and Path(binding["toolchain"]["prefix"]).resolve() == prefix, "Census/kernel effective toolchain identity mismatch")
        evidence_hashes = {"kernel_receipt": reads.hash(relative(bundle, args.kernel_receipt)),
                           "export": receipt["export"]["sha256"], "census": reads.hash(census_path), "pure_census": reads.hash(pure_path)}
        if args.claim == "release" or args.checkout_receipt:
            for key in ("checkout_receipt", "envcheck_receipt", "envcheck_result", "envcheck_log", "public_provenance"):
                require(getattr(args, key, None), f"Release claim requires --{key.replace('_', '-')}")
                evidence_hashes[key] = reads.hash(relative(bundle, getattr(args, key)))
        result["semantic_review"], result["empirical_review"] = contract_check(root, relative(bundle, args.contracts),
            relative(bundle, args.review), manifest_sha, manifest["theorems"], current, binding,
            result["selected_certification"], evidence_hashes, reads,
            relative(bundle, args.baseline_snapshot) if getattr(args, "baseline_snapshot", None) else None)
        if args.claim == "release" or args.checkout_receipt:
            release_check(args, root, bundle, current, receipt, prefix, bwrap, reads, result)
        _, end_binding = census_check(root, census_path, pure_path, manifest["theorems"], reads, prefix)
        require(end_binding == binding, "Compiled census inputs changed during admission")
        require(snapshot(root, reads) == current, "Release checkout changed during admission")
        reads.stable()
        result["passed"] = True
        result["execution_environment"] = {"path": "/usr/bin:/bin", "ambient_environment_inherited": False,
            "scope": "validator subprocesses; the host Python interpreter and libraries remain trusted",
            "toolchain_prefix": str(prefix), "elan_lookup": False,
            "fingerprint_selector": "reviewed shell function supports only elan which lean; explicit prefix passed as argv",
            "host_utilities_and_python_trusted": True}
    except Exception as exc:
        result["errors"].append(f"{type(exc).__name__}: {exc}")
    result["checked_input_sha256"] = {str(p): v for p, v in reads.files.items()}
    result["finished_at"] = dt.datetime.now(dt.timezone.utc).isoformat()
    return result


def envcheck_fingerprint(root, prefix, reads, replay):
    """Invoke the reviewed wrapper's bounded read-only fingerprint API only."""
    wrapper = relative(root, "scripts/envcheck.sh")
    reads.hash(wrapper)
    env = execution_environment()
    workers, timeout = replay.get("workers"), replay.get("timeout_seconds")
    require(type(workers) is int and 1 <= workers <= 64 and type(timeout) is int and timeout > 0,
            "Replay receipt omits exact bounded resource configuration")
    env.update(ENVCHECK_WORKERS=str(workers), ENVCHECK_TIMEOUT=str(timeout))
    # The reviewed wrapper asks elan only for `which lean`. Resolve that exact
    # request without invoking ambient elan or its configuration. All other
    # requests fail; no untrusted string is interpolated into shell source.
    selector = '''admission_lean=$1; shift
elan() {
    if [ "$#" -eq 2 ] && [ "$1" = which ] && [ "$2" = lean ]; then
        printf '%s\\n' "$admission_lean"
    else
        return 64
    fi
}
source "$@"
'''
    process = subprocess.run(["/bin/bash", "--noprofile", "--norc", "-c", selector,
                              "proof-release-fingerprint", str(relative(prefix, "bin/lean")),
                              str(wrapper), "--fingerprint-json"], cwd=root,
                             env=env, text=True, capture_output=True, timeout=60)
    require(process.returncode == 0, "Read-only envcheck fingerprint API failed")
    data = decode(process.stdout)
    require(isinstance(data, dict) and type(data.get("schema_version")) is int
            and data["schema_version"] == 1
            and data.get("fingerprint_algorithm") == "envcheck-fingerprint-v5-bundled-complete-parts"
            and data.get("scope", {}).get("read_only") is True and data.get("checker_mode") == "bundled",
            "Unsupported/unsafe envcheck fingerprint API")
    require(isinstance(data.get("fingerprint"), str) and HEX.fullmatch(data["fingerprint"]), "Invalid replay fingerprint")
    require(type(data.get("workers")) is int and data["workers"] == workers
            and type(data.get("timeout_seconds")) is int and data["timeout_seconds"] == timeout,
            "Unknown replay resource configuration")
    scope = data["scope"]
    require(scope.get("strict_multi_kernel_certification") is False
            and scope.get("project_artifacts") == {"root": ".lake/build/lib/lean", "hash_mode": "content_sha256",
                "parts": [".olean", ".olean.server", ".olean.private"]}
            and scope.get("dependency_artifacts") == {"root": ".lake/packages", "hash_mode": "metadata_size_mtime_ctime",
                "parts": [".olean", ".olean.server", ".olean.private"]}, "Unknown replay fingerprint scope")
    require(data.get("toolchain") == (root / "lean-toolchain").read_text().strip(), "Replay API toolchain mismatch")
    require(data.get("checker_revision") == "bundled:" + data["toolchain"], "Replay API checker revision mismatch")
    require(scope.get("source_and_config_inputs") == ["lean-toolchain", "lakefile.toml", "lake-manifest.json",
        "scripts/envcheck.sh", "scripts/EnvcheckCoverage.lean", "scripts/_lean_sources.py", "PhysProof.lean",
        "PhysProof/**/*.lean", *(d + "/**/*.lean" for d in local_module("_lean_sources.py").vendored_dirs())],
        "Unknown replay source/config fingerprint scope")
    return data


def release_check(args, root, bundle, current, kernel, prefix, bwrap, reads, result):
    for key in ("checkout_receipt", "envcheck_receipt", "envcheck_result", "envcheck_log", "public_provenance", "public_url"):
        require(getattr(args, key, None), f"Release claim requires --{key.replace('_', '-')}")
    path = relative(bundle, args.checkout_receipt); r = reads.json(path)
    require(type(r.get("schema_version")) is int and r["schema_version"] == 1 and r.get("passed") is True
            and r.get("errors") == [] and r.get("initial_status") == "" and r.get("source_changed") is False,
            "Checkout verification failed, dirty, incomplete or unknown")
    require(r.get("commit") == current["commit"] and r.get("tree") == current["tree"], "Checkout receipt is for another release")
    expected = {p: hashlib.sha256(v["symlink"].encode()).hexdigest() if isinstance(v, dict) else v
                for p, v in current["files"].items()}
    require(r.get("input_sha256") == expected, "Checkout receipt source inventory mismatch")
    require(r.get("bootstrap") is True and r.get("preexisting_lake") is False, "Public checkout reused an existing build/bootstrap")
    steps = steps_check(r, path.parent, reads)
    required_steps = {"lean-version", "node-version", "npm-version", "python-version", "mathlib-cache",
        "dashboard-install", "tests-install", "build", "selected-kernels", "statement-regressions",
        "catalogue-scan", "catalogue-classification", "integrity", "tooling-tests", "replay-wrapper-tests",
        "bundled-replay-wrapper-tests", "native-trust-scanner-tests", "kernel-wrapper-tests", "docs-verifier",
        "state-policy", "dashboard-build", "dashboard-syntax", "glossary-readers", "dashboard-smoke"}
    require(required_steps <= set(steps), "Checkout receipt omits required verification steps")
    require(steps["build"].get("command") == ["bash", "scripts/lake-build.sh"], "Checkout build was targeted or not wrapper full build")
    nested = r.get("selected_kernel_verification", {})
    require(nested.get("requested") is True and nested.get("result") == kernel, "Checkout receipt does not contain admitted kernel result")
    require(relative(path.parent, nested.get("receipt")) == relative(bundle, args.kernel_receipt), "Checkout kernel receipt path mismatch")
    reads.hash(relative(bundle, args.kernel_receipt), nested.get("sha256"))
    deps = r.get("dependencies", [])
    require(isinstance(deps, list) and len(deps) == len(kernel["dependencies"]), "Checkout dependency census mismatch")
    by_name = {d.get("name"): d for d in deps}
    require(len(by_name) == len(deps), "Duplicate checkout dependency")
    for dep in kernel["dependencies"]:
        row = by_name.get(dep["name"], {})
        require(row.get("matches_pin") is True and row.get("dirty") is False and row.get("rev") == dep["revision"]
                and row.get("actual_rev") == dep["revision"] and row.get("url") == dep["url"], "Checkout dependency differs from release")
    result["full_build"] = {"status": "retained_full_build_accepted", "receipt_sha256": reads.hash(path)}

    env = reads.json(relative(bundle, args.envcheck_receipt))
    require(type(env.get("schema_version")) is int and env["schema_version"] == 1
            and env.get("mode") == "bundled-project-module-replay" and env.get("completed") is True,
            "Incomplete ordinary envcheck receipt")
    require(env.get("fingerprint_algorithm") == "envcheck-fingerprint-v5-bundled-complete-parts", "Unknown replay receipt fingerprint algorithm")
    require(env.get("actions") == ["headers", "replay"], "Replay receipt omits required phases")
    project_modules = sorted(p[:-5].replace("/", ".") for p in current["files"]
                             if p == "PhysProof.lean" or p.startswith("PhysProof/") and p.endswith(".lean"))
    # The bundled replay also covers the vendored modules Lake compiled (the
    # import closure; scripts/_lean_sources.py). Each must be a tracked vendored
    # source, and the closure is checked against compiled_imports below.
    lean_sources = local_module("_lean_sources.py")
    vendored_known = {m for m in (lean_sources.module_name(root, root / p) for p in current["files"]
                                  if p.endswith(".lean") and any(p.startswith(d + "/") for d in lean_sources.vendored_dirs()))
                      if m}
    vendored = env.get("vendored_modules", [])
    require(isinstance(vendored, list) and all(isinstance(m, str) for m in vendored)
            and vendored == sorted(set(vendored)) and set(vendored) <= vendored_known,
            "Vendored replay census names unknown or untracked modules")
    require(env.get("project_module_count", len(project_modules)) == len(project_modules),
            "Replay receipt project module count mismatch")
    modules = sorted(project_modules + vendored)
    require(project_modules and env.get("modules") == modules and env.get("completed_modules") == modules
            and type(env.get("covered_module_count")) is int and env["covered_module_count"] == len(modules),
            "Ordinary replay census incomplete or has orphan artifacts")
    require(env.get("module_list_sha256") == hashlib.sha256(("\n".join(modules) + "\n").encode()).hexdigest(), "Ordinary module-list hash mismatch")
    require(set(env.get("module_parts", {})) == set(modules) and set(env.get("compiled_imports", {})) == set(modules), "Replay header/part census missing")
    for name in modules:
        imports = env["compiled_imports"][name]
        require(isinstance(imports, list) and all(isinstance(i, str) for i in imports)
                and all(i in modules for i in imports if lean_sources.classify_module(i) is not None),
                f"Replay census omits a project or vendored import of {name}")
    for name in modules:
        part = env["module_parts"][name]
        require(type(part.get("is_module")) is bool, "Unknown module-system flag")
        artifact = root / ".lake/build/lib/lean" / (name.replace(".", "/") + ".olean")
        has_split = any(Path(str(artifact) + suffix).exists() for suffix in (".server", ".private"))
        require(part["is_module"] == has_split, f"Replay module parts mismatch with current artifact layout: {name}")
        expected_parts = [str(artifact)] + ([str(artifact) + s for s in (".server", ".private")] if part["is_module"] else [])
        require(part.get("parts") == expected_parts, f"Replay module parts mismatch: {name}")
        for p in expected_parts: reads.hash(relative(root, str(Path(p).relative_to(root))))
    reads.hash(relative(root, "scripts/EnvcheckCoverage.lean"), env.get("adapter_sha256"))
    reads.hash(relative(prefix, "bin/leanchecker"), env.get("checker_sha256"))
    require(env.get("checker_entrypoint") == "LeanChecker.replayFromImports", "Unknown ordinary checker entrypoint")
    for name in ("LeanChecker", "Lean/Replay"):
        reads.hash(relative(prefix, "lib/lean/" + name + ".olean"), env.get("checker_libraries", {}).get(name, {}).get("sha256"))
    live = envcheck_fingerprint(root, prefix, reads, env)
    fingerprint = live["fingerprint"]
    require(env.get("workers") == live["workers"], "Replay worker configuration differs from receipt")
    require(env.get("input_fingerprint") == fingerprint, "Ordinary replay fingerprint stale")
    result_path = relative(bundle, args.envcheck_result); reads.hash(result_path)
    lines = result_path.read_text().splitlines()
    require(len(lines) == 3 and lines[0] == fingerprint and lines[2] ==
        f"Environment replay: CLEAN ({len(modules)} modules covered; selected safe non-partial project declarations replayed; imports trusted; project/native axioms permitted)",
        "Ordinary replay result is missing or not the complete CLEAN verdict")
    dt.datetime.fromisoformat(lines[1].replace("Z", "+00:00"))
    replay_log = relative(bundle, args.envcheck_log); reads.hash(replay_log)
    replay_lines = replay_log.read_text().splitlines()
    summary_verdict = replay_lines.count(lines[2]) == 1
    full_verdict = (replay_lines.count("  CLEAN — selected safe non-partial project declarations accepted by Lean's kernel.") == 1
        and replay_lines.count(f"  {len(modules)} modules") == 1
        and "  Imported environments remain trusted; project/native axioms are permitted." in replay_lines
        and "  Upstream replay skips unsafe and partial constants." in replay_lines)
    require((summary_verdict or full_verdict) and not any("NOT verified" in line or "!!" in line or "TIMEOUT" in line for line in replay_lines),
            "Retained replay log lacks exact completed coverage/CLEAN verdict")
    result["ordinary_envcheck"] = {"status": "current_local_replay_receipt", "fingerprint": fingerprint,
        "modules": len(modules), "reported_workers": env.get("workers"), "timeout_seconds": env.get("timeout_seconds"),
        "fingerprint_scope": live["scope"],
        "scope": "safe non-partial project declarations; trusted imports; project/native axioms permitted"}

    provenance = reads.json(relative(bundle, args.public_provenance))
    require(type(provenance.get("schema_version")) is int and provenance["schema_version"] == 1
            and provenance.get("kind") == "public-clone-provenance", "Missing public-clone provenance")
    require(isinstance(args.public_url, str) and args.public_url.startswith("https://")
            and provenance.get("source_url") == args.public_url, "Public clone URL not the explicitly approved URL")
    require(provenance.get("source_commit") == current["commit"] and provenance.get("source_tree") == current["tree"]
            and provenance.get("checkout_receipt_sha256") == reads.hash(path), "Public provenance does not bind checkout receipt")
    for key in ("public_only", "git_config_isolated"):
        require(provenance.get(key) is True, f"Public provenance does not establish {key}")
    require(provenance.get("private_fetch_used") is False, "Private fetch contamination or unknown public provenance")
    log = provenance.get("clone_log", {})
    reads.hash(relative(bundle, log.get("path")), log.get("sha256"))
    require(isinstance(provenance.get("reviewer"), str) and provenance["reviewer"].strip(), "Public provenance lacks explicit reviewer")
    result["public_clone"] = {"status": "fresh_public_bootstrap_recorded", "url": args.public_url,
                              "off_lan_or_remote_ci_established": False,
                              "scope": "hash-bound execution/provenance records; no network re-execution by admission"}


def parser():
    p = argparse.ArgumentParser(description=__doc__)
    for name in ("root", "bundle", "toolchain-root", "bubblewrap", "output"):
        p.add_argument("--" + name, type=Path, required=True)
    p.add_argument("--kernel-receipt", default="receipt.json")
    p.add_argument("--manifest", required=True, help="checked-in manifest, relative to --root")
    for name in ("census", "pure-census", "contracts", "review"):
        p.add_argument("--" + name, required=True, help="relative to --bundle")
    p.add_argument("--baseline-snapshot", help="relative to --bundle; explicit retained baseline location when descriptor basenames collide")
    for name in ("checkout-receipt", "envcheck-receipt", "envcheck-result", "envcheck-log", "public-provenance"):
        p.add_argument("--" + name, help="relative to --bundle; required by --claim release")
    p.add_argument("--claim", choices=("selected", "release"), default="selected")
    p.add_argument("--public-url", help="explicit approved HTTPS repository URL; required for release")
    return p


def main():
    args = parser().parse_args()
    output = args.output.absolute(); root = args.root.resolve(); bundle = args.bundle.resolve()
    if output.exists() or output.is_symlink() or output.parent.resolve() == root or root in output.parent.resolve().parents \
            or output.parent.resolve() == bundle or bundle in output.parent.resolve().parents:
        print("Output must be a new file outside both checkout and evidence bundle", file=sys.stderr)
        return 2
    result = validate(args)
    with output.open("x") as stream:
        json.dump(result, stream, indent=2, ensure_ascii=False); stream.write("\n")
    print(json.dumps({"passed": result["passed"], "claim": args.claim, "errors": result["errors"], "report": str(output)}))
    return 0 if result["passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
