"""Content inventories for honesty evidence; never build or repair the checkout.

These hashes detect changed inputs and transplanted artifacts. They do NOT prove
that an artifact was compiled from the inventoried source. Release certification
must additionally require an independently checked private rebuild receipt.
"""
from __future__ import annotations

import copy
import hashlib
import json
import os
import re
from pathlib import Path
import subprocess

BINDING_SCHEMA = "physproof-honesty-inputs-v2"
PROOF_SUFFIXES = (".olean", ".olean.private", ".olean.server", ".ilean")
PIN_NAMES = ("lean-toolchain", "lakefile.toml", "lakefile.lean", "lake-manifest.json")


def digest_json(value):
    return hashlib.sha256(json.dumps(value, sort_keys=True, separators=(",", ":"),
                                     ensure_ascii=False, allow_nan=False).encode()).hexdigest()


def sha256_file(path):
    h = hashlib.sha256()
    with Path(path).open("rb") as stream:
        before = os.fstat(stream.fileno())
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            h.update(block)
        after = os.fstat(stream.fileno())
    # A later full inventory protects across the query; this protects each read.
    if (before.st_size, before.st_mtime_ns, before.st_ctime_ns) != (
            after.st_size, after.st_mtime_ns, after.st_ctime_ns):
        raise ValueError(f"file changed while hashing: {path}")
    return h.hexdigest()


def _command(root, *args, command_env=None):
    result = subprocess.run(args, cwd=root, capture_output=True, text=True,
                            timeout=30, check=False, env=command_env)
    if result.returncode:
        # Do not expose process output: Git hooks/config may contain secrets.
        raise ValueError(f"read-only command failed ({args[0]}, exit {result.returncode})")
    return result.stdout.strip()


def _files(base, paths):
    return {p.relative_to(base).as_posix(): sha256_file(p) for p in sorted(set(paths))}


def source_paths(root):
    paths = list((root / "PhysProof").rglob("*.lean"))
    if (root / "PhysProof.lean").is_file():
        paths.append(root / "PhysProof.lean")
    return sorted(paths)


def _proof_paths(base):
    if not base.is_dir():
        return []
    return sorted(p for p in base.rglob("*") if p.is_file()
                  and any(p.name.endswith(s) for s in PROOF_SUFFIXES))


def _dependency_files(base):
    # Include actual Lean text, even untracked/ignored input; skip only Git and
    # Lake's compiled/cache tree, whose proof artifacts are inventoried below.
    paths = []
    for directory, dirs, files in os.walk(base):
        dirs[:] = [d for d in dirs if d not in (".git", ".lake", "node_modules")]
        for name in files:
            if name.endswith(".lean") or name in PIN_NAMES:
                paths.append(Path(directory) / name)
    return _files(base, paths)


def toolchain_inventory(root, *, toolchain_prefix=None, command_env=None):
    """Resolve elan's effective toolchain without invoking Lake/build/configure."""
    if toolchain_prefix is None:
        lean = Path(_command(root, "elan", "which", "lean", command_env=command_env)).resolve(strict=True)
        prefix = lean.parent.parent
    else:
        prefix = Path(toolchain_prefix).resolve(strict=True)
        lean = (prefix / "bin/lean").resolve(strict=True)
        if not lean.is_relative_to(prefix):
            raise ValueError("Lean executable escapes explicit toolchain prefix")
    version = _command(root, str(lean), "--version", command_env=command_env)
    pin = (root / "lean-toolchain").read_text().strip()
    identity = re.fullmatch(r"Lean \(version ([^,]+), [^,]+, commit ([0-9a-f]{40}), [^)]+\)", version)
    if (not identity or not pin.startswith("leanprover/lean4:")
            or pin.split(":", 1)[1].removeprefix("v") != identity[1]):
        raise ValueError("effective Lean executable does not match lean-toolchain")
    binaries = {}
    for path in (lean, prefix / "bin" / "lake"):
        if not path.is_file():
            raise ValueError(f"missing toolchain executable: {path.name}")
        binaries[path.name] = {"path": str(path), "sha256": sha256_file(path)}
    library = prefix / "lib" / "lean"
    proofs = _proof_paths(library)
    if not proofs:
        raise ValueError("missing toolchain proof artifacts")
    return {"prefix": str(prefix), "pin": pin, "version": version,
            "lean": {"version": identity[1], "githash": identity[2]}, "executables": binaries,
            "proof_artifacts": _files(library, proofs),
            "runtime_libraries": _files(prefix, [p for p in (prefix / "lib").rglob("*")
                if p.is_file() and (p.suffix in (".so", ".dylib", ".dll")
                                    or ".so." in p.name)])}


def head_matches_files(root, files_sha256, commit=None, *, command_env=None):
    """Compare inventoried production-source/pin bytes with one Git commit.

    Shared contract with proof-declaration-audit.input_binding: exact path set,
    regular Git blob modes, actual bytes and Git object-format hashing. Neither
    index stat caches nor assume-unchanged flags establish this correspondence.
    """
    root = Path(root)
    commit = commit or _command(root, "git", "rev-parse", "HEAD", command_env=command_env)
    algorithm = _command(root, "git", "rev-parse", "--show-object-format", command_env=command_env)
    if algorithm not in ("sha1", "sha256"):
        raise ValueError("unsupported Git object hash format")
    expected = {}
    records = _command(root, "git", "ls-tree", "-rz", commit, "--", "PhysProof", "PhysProof.lean", *PIN_NAMES, command_env=command_env)
    for record in records.split("\0"):
        if not record:
            continue
        metadata, name = record.split("\t", 1)
        mode, kind, oid = metadata.split()
        if name.endswith(".lean") or name in PIN_NAMES:
            expected[name] = (mode, kind, oid)
    if set(expected) != set(files_sha256):
        return False
    for name, expected_sha in files_sha256.items():
        path = root / name
        if path.is_symlink() or not path.is_file():
            return False
        data = path.read_bytes()
        if hashlib.sha256(data).hexdigest() != expected_sha:
            return False
        blob = hashlib.new(algorithm, b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()
        mode, kind, oid = expected[name]
        if mode not in ("100644", "100755") or kind != "blob" or oid != blob:
            return False
    return True


def capture_binding(root, *, toolchain_prefix=None, command_env=None):
    """A deterministic content snapshot, or an explicit incomplete snapshot.

    No status, install, fetch, build or generation commands run here. Complete
    refers to this inventory only; it is not source-to-artifact correspondence.
    """
    root = Path(root).resolve()
    errors = []
    binding = {"schema": BINDING_SCHEMA, "root": str(root),
               "source_to_artifact_correspondence": "not-established-by-census"}
    try:
        commit = _command(root, "git", "rev-parse", "HEAD", command_env=command_env)
        binding["source"] = {
            "commit": commit,
            "tree": _command(root, "git", "rev-parse", commit + "^{tree}", command_env=command_env),
            "files": _files(root, source_paths(root))}
        if "PhysProof.lean" not in binding["source"]["files"]:
            errors.append("missing root source PhysProof.lean")
        binding["pins"] = _files(root, [root / p for p in PIN_NAMES if (root / p).is_file()])
        binding["source"]["worktree_matches_head"] = head_matches_files(
            root, {**binding["source"]["files"], **binding["pins"]}, commit=commit, command_env=command_env)
        if not all(p in binding["pins"] for p in ("lean-toolchain", "lake-manifest.json")):
            errors.append("missing toolchain or manifest pin")
        if not any(p in binding["pins"] for p in ("lakefile.toml", "lakefile.lean")):
            errors.append("missing Lake configuration")
        manifest = json.loads((root / "lake-manifest.json").read_text())
        packages = manifest.get("packages")
        if not isinstance(packages, list):
            raise ValueError("manifest packages is not a list")
        package_root = root / manifest.get("packagesDir", ".lake/packages")
        dependencies = {}
        for package in packages:
            name = package.get("name")
            if not isinstance(name, str) or not name or name in dependencies:
                raise ValueError("invalid/duplicate dependency name")
            if package.get("type") != "git":
                raise ValueError(f"unsupported unpinned dependency: {name}")
            base = package_root / name
            revision = _command(base, "git", "rev-parse", "HEAD", command_env=command_env)
            if revision != package.get("rev"):
                errors.append(f"dependency revision differs from pin: {name}")
            files = _dependency_files(base)
            if not files:
                errors.append(f"empty dependency source inventory: {name}")
            artifact_root = base / ".lake/build/lib/lean"
            artifacts = _files(artifact_root, _proof_paths(artifact_root))
            # A pinned tooling-only package can be unused by this import and
            # legitimately have no compiled library. Record the empty inventory;
            # the actual Lean import must still succeed, and later additions or
            # removals change the binding.
            dependencies[name] = {"revision": revision, "pin": package.get("rev"),
                                  "source_files": files, "artifacts": artifacts}
        binding["dependencies"] = dependencies
        artifact_root = root / ".lake/build/lib/lean"
        artifacts = [p for p in _proof_paths(artifact_root)
                     if p.relative_to(artifact_root).parts[0] == "PhysProof"
                     or p.name.startswith("PhysProof.") and p.parent == artifact_root]
        binding["artifacts"] = _files(artifact_root, artifacts)
        for source in binding["source"]["files"]:
            for extension in (".olean", ".ilean"):
                expected = source[:-5] + extension
                if expected not in binding["artifacts"]:
                    errors.append(f"missing project artifact: {expected}")
        binding["toolchain"] = toolchain_inventory(root, toolchain_prefix=toolchain_prefix, command_env=command_env)
        binding["instrument"] = _files(root, [root / "scripts" / name for name in (
            "axiom-closure-census.py", "_honesty_binding.py")])
        # An ambient search-path override can resolve artifacts outside the
        # pinned package roots. Unknown is safer than silently ignoring it.
        if (os.environ if command_env is None else command_env).get("LEAN_PATH"):
            errors.append("ambient LEAN_PATH override is not supported by the binding")
    except (OSError, ValueError, TypeError, KeyError, subprocess.SubprocessError) as exc:
        errors.append(f"input inventory failed: {exc}")
    binding["complete"] = not errors
    binding["errors"] = errors
    return binding


def binding_content(binding):
    """Portable content identity; local paths and Git metadata are diagnostics.

    Identical source/artifact bytes can carry the same *observation* to another
    checkout. Neither portability nor content identity proves compiler provenance.
    Unknown fields remain included so future evidence is not silently discarded.
    """
    value = copy.deepcopy(binding)
    value.pop("root", None)
    source = value.get("source", {})
    for key in ("commit", "tree", "worktree_matches_head"):
        source.pop(key, None)
    toolchain = value.get("toolchain", {})
    toolchain.pop("prefix", None)
    for executable in toolchain.get("executables", {}).values():
        executable.pop("path", None)
    return value


def binding_digest(binding):
    return digest_json(binding_content(binding))


def expected_modules(binding):
    return sorted(path[:-5].replace("/", ".")
                  for path in binding.get("source", {}).get("files", {}))


def pair_id(census, pure):
    return digest_json({"census": {k: v for k, v in census.items() if k != "census_id"},
                        "pure": {k: v for k, v in pure.items() if k != "census_id"}})


def declaration_evidence(census, pure, full_name):
    """Exact-name extra-axiom policy, not a complete standard-axiom listing.

    The query records only axioms beyond propext/Classical.choice/Quot.sound.
    Callers must establish census_status.current first. An empty extra list says
    standard-only, not axiom-free; the full standard closure remains unknown.
    """
    if full_name in census.get("impure", {}):
        row = census["impure"][full_name]
        return {"status": "impure", "module": row["module"], "axioms": None,
                "extra_axioms": row["axioms"], "axiom_policy": "contains-nonstandard"}
    module = pure.get("pure_modules", {}).get(full_name)
    if module is not None:
        return {"status": "pure", "module": module, "axioms": None,
                "extra_axioms": [], "axiom_policy": "standard-only"}
    return {"status": "unknown", "module": None, "axioms": None,
            "extra_axioms": None, "axiom_policy": "unknown"}


def resolve_entry(entry, census, pure, *, root):
    """Resolve a tracked entry without borrowing another module's constant.

    Prefer an explicit compiled name, then a unique module/name match. For
    ambiguous or scanner-generated instance names, a content-bound .ilean
    declaration range may disambiguate. Historical line numbers that no longer
    select the correct declaration remain unknown; there is no nearest-line or
    fuzzy-name fallback. Ranges are Lean's zero-based LSP positions.
    """
    unknown = {"status": "unknown", "name": None, "extra_axioms": None,
               "resolution": "missing-or-ambiguous-declaration"}
    file = entry.get("file", "")
    if not isinstance(file, str) or not file.endswith(".lean"):
        return unknown
    relative = Path(file)
    if relative.is_absolute() or ".." in relative.parts:
        return unknown
    module = file[:-5].replace("/", ".")
    rows = {name: [] for name, mod in pure.get("pure_modules", {}).items() if mod == module}
    rows.update({name: rec["axioms"] for name, rec in census.get("impure", {}).items()
                 if rec["module"] == module})
    raw = entry.get("decl_name") or entry.get("name", "")
    short = raw.split()[-1] if raw else ""
    explicit = entry.get("compiled_name")
    if explicit and (not isinstance(explicit, str) or not short
                     or not (explicit == short or explicit.endswith("." + short))):
        return unknown
    hits = ([explicit] if isinstance(explicit, str) and explicit in rows else []) if explicit else [
        name for name in rows if name == short or name.endswith("." + short)]
    method = "exact-compiled-name" if explicit else "unique-module-name"
    if len(hits) != 1 and not explicit:
        recorded = pure.get("binding", census.get("binding", {}))
        artifact = file[:-5] + ".ilean"
        try:
            source = (Path(root) / file).read_bytes()
            raw_ilean = (Path(root) / ".lake/build/lib/lean" / artifact).read_bytes()
            if (hashlib.sha256(source).hexdigest() != recorded["source"]["files"][file]
                    or hashlib.sha256(raw_ilean).hexdigest() != recorded["artifacts"][artifact]):
                return unknown
            data = json.loads(raw_ilean)
            if data.get("version") != 5 or data.get("module") != module:
                return unknown
            line = entry.get("line")
            if type(line) is not int or line <= 0:
                return unknown
            synthetic = short.startswith("inst_") and (
                entry.get("kind") == "instance" or entry.get("name", "").startswith("instance "))
            candidates = []
            for name, span in data["decls"].items():
                if (name not in rows or not isinstance(span, list) or len(span) != 8
                        or any(type(x) is not int or x < 0 for x in span)
                        or not span[0] <= line - 1 <= span[2]):
                    continue
                if name not in hits:
                    if not synthetic:
                        continue
                    # A generated scanner name is not a Lean declaration name.
                    # Require the declaration's name range to sit on an instance
                    # command; a historical line landing on a theorem is no match.
                    from _lean_comments import strip_comments_and_strings
                    header = strip_comments_and_strings(source.decode()).splitlines()[span[4]][:span[5]]
                    if not re.match(r"^\s*(?:(?:noncomputable|private|protected)\s+)*instance(?:\s|$)", header):
                        continue
                candidates.append(name)
            hits = candidates
            method = "bound-ilean-declaration-range"
        except (OSError, ValueError, KeyError, TypeError, IndexError, UnicodeError):
            return unknown
    if len(hits) != 1:
        return unknown
    name = hits[0]
    return {"status": "impure" if rows[name] else "pure", "name": name,
            "extra_axioms": rows[name], "resolution": method}
