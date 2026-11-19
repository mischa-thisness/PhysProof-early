#!/bin/bash
# lean-check-file.sh — check ONE Lean file with the lakefile's own [leanOptions].
#
# `lake env lean FILE` runs lean in Lake's environment (LEAN_PATH over the
# workspace's built .olean directories, and similar variables) and nothing
# more. It applies none of lakefile.toml's [leanOptions], so a bare
# single-file check runs with Lean's defaults where the build does not. All
# six options in the lakefile differ from those defaults (Lean 4.36 source):
#   - pp.unicode.fun false instead of true (functions print as `fun a => b`
#     rather than `fun a ↦ b`; this changes messages, and so pass/fail only
#     where a file compares printed output, as `#guard_msgs` does);
#   - maxHeartbeats 200000 instead of 500000 (s904: deterministic heartbeat
#     timeouts in long-green code that the build accepts);
#   - autoImplicit / relaxedAutoImplicit true instead of false (an auto-bound
#     implicit elaborates here and is an error in the build);
#   - maxSynthPendingDepth 1 instead of 3 (nested instance problems the build
#     solves can fail here);
#   - weak.linter.mathlibStandardSet unset (a linter set is off unless set).
#     In session 1061 a single-file check that passed the other five options
#     but not this one let a 103-character line through with exit 0; the build
#     reports such lines, because Mathlib's longLine linter is a member of that
#     set (a warning, not an error).
#
# This script reads the package-level `leanOptions` (table or array form) with
# Python's tomllib, flattens nested keys the way Lake's decodeLeanOptions does
# (`pp.unicode.fun = true` becomes `-Dpp.unicode.fun=true`), and runs
#     lake env lean <flags> FILE
# from the project root, so Lean derives FILE's module name from its path the
# way the build names it.
#
# LIMIT (s904): valid only for a change confined to ONE file. `lake env` builds
# nothing, so FILE is elaborated against whatever .olean files are on disk. If
# you edited a module that FILE imports, this checks FILE against the OLD
# olean; an "unknown constant" for something you just defined upstream is that
# trap, not a naming error. For a change spanning files, build them with
# `bash scripts/lake-build.sh <Module>`.
#
# Scope. The build hands options to lean in a module setup file (`--setup`,
# which also carries the package id and pre-resolved import artifacts); this
# script passes the same options as -D flags. Lean merges both into one option
# set and resolves it after the imports load (Lean.Language.Lean.reparseOptions),
# which strips a `weak.` prefix and drops a weak option nothing registered, so a
# weak option whose linter is not imported is ignored here as in the build.
# Package-level weakLeanArgs and moreLeanArgs are passed too, in Lake's order
# (weak first), followed by the -D flags; buildType = "debug" adds
# -DdebugAssertions=true as Lake does. The script REFUSES (exit 2) rather than
# guess when the lakefile sets any of the following, which it does not model:
# per-target ([[lean_lib]] or [[lean_exe]]) leanOptions, moreLeanArgs,
# weakLeanArgs or buildType; non-empty plugins or dynlibs, or precompileImports
# other than false, at package or target level; precompileModules other than
# false at package or [[lean_lib]] level, or precompileLibrary other than false
# on a [[lean_lib]] (these change what lean loads as native code: Lake 4.36's
# precompileModules implies precompileImports, and a library with
# precompileLibrary is loaded into every module of another library that
# imports it); srcDir other than "." at package or target level (the build
# names a module by its path below srcDir, this script by its path below the
# project root); a quoted key containing a dot; an option value other than a
# string, boolean or non-negative integer (Lake rejects those too); or a
# lakefile.lean beside the default lakefile.toml. Not applied and not refused,
# because they do not reach lean's elaboration: moreServerOptions (editor
# only), the compile and link settings (backend, moreLeancArgs, weakLeancArgs,
# moreLinkObjs, moreLinkLibs, moreLinkArgs, weakLinkArgs,
# platformIndependent), and requiresModuleSystem / allowNonModules, whose
# import warnings Lake itself prints in the build and this check therefore
# does not show. These two lists cover every field of Lake 4.36's LeanConfig,
# which the package, [[lean_lib]] and [[lean_exe]] share. Of the fields only
# the package, a library or an executable has, precompileModules,
# precompileLibrary and srcDir are refused as above; the others (output
# directories, roots and globs, metadata and the like) were not traced field
# by field, and the script neither applies nor refuses them.
# Before running it also refuses when lake-manifest.json or any package
# directory it lists is missing, because loading the workspace would then try
# to clone the dependencies. Not a gate; read by no detector.
#
# Usage:
#   bash scripts/lean-check-file.sh [--lakefile PATH] [--root DIR] FILE.lean [-- LEAN_ARGS...]
#   bash scripts/lean-check-file.sh --print-flags [--lakefile PATH] [--root DIR]
#
#   --print-flags    print the lean arguments derived from the lakefile, one per
#                    line, and exit 0 without running anything
#   --lakefile PATH  read the options from PATH instead of <root>/lakefile.toml
#                    (`lake env` still runs in <root>)
#   --root DIR       project root to run `lake env` in (default: the repository
#                    that contains this script)
#   -h, --help       show this header
#
# LEAN_ARGS after `--` go to lean after the lakefile's flags and before FILE;
# a later -D for the same option name replaces the earlier one, so a LEAN_ARGS
# -D overrides the lakefile here (`lake lean FILE -- ARGS` would keep the
# lakefile's value, because Lean lets setup-file options win).
# Environment: LEAN_CHECK_FILE_LAKE names the lake executable (default: lake).
# Exit status: lean's, or 2 for a usage or configuration refusal.

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
LAKEFILE=""
PRINT_FLAGS=0
FILE=""
EXTRA=()

die() { echo "lean-check-file: $*" >&2; exit 2; }
usage() { sed -n '2,/^$/{s/^# \{0,1\}//;p}' "${BASH_SOURCE[0]}"; }
abspath() { case "$1" in /*) printf '%s\n' "$1" ;; *) printf '%s\n' "$PWD/$1" ;; esac; }

while [ $# -gt 0 ]; do
    case "$1" in
        --print-flags) PRINT_FLAGS=1; shift ;;
        --lakefile) [ $# -ge 2 ] || die "--lakefile needs a path"; LAKEFILE="$(abspath "$2")"; shift 2 ;;
        --lakefile=*) LAKEFILE="$(abspath "${1#*=}")"; shift ;;
        --root) [ $# -ge 2 ] || die "--root needs a directory"; ROOT="$2"; shift 2 ;;
        --root=*) ROOT="${1#*=}"; shift ;;
        -h|--help) usage; exit 0 ;;
        --) shift; EXTRA=("$@"); break ;;
        -*) die "unknown option '$1' (pass lean arguments after --)" ;;
        *) [ -z "$FILE" ] || die "one file at a time (got '$FILE' and '$1')"
           FILE="$(abspath "$1")"; shift ;;
    esac
done

[ -d "$ROOT" ] || die "no such project root: $ROOT"
ROOT_ARG="$ROOT"
ROOT="$(cd "$ROOT_ARG" && pwd)" || die "cannot enter project root $ROOT_ARG"
if [ -z "$LAKEFILE" ]; then
    LAKEFILE="$ROOT/lakefile.toml"
    [ -f "$ROOT/lakefile.lean" ] && die "$ROOT has a lakefile.lean; this script reads lakefile.toml only"
fi
[ -f "$LAKEFILE" ] || die "no lakefile at $LAKEFILE"

# Flags, one per line. The Python half is the whole TOML interpretation.
flags_out="$(python3 -I - "$LAKEFILE" <<'PY'
import sys

path = sys.argv[1]


def die(msg):
    print(f"lean-check-file: {path}: {msg}", file=sys.stderr)
    sys.exit(2)


try:
    import tomllib
except ModuleNotFoundError:
    die("needs Python 3.11 or later (tomllib)")

try:
    with open(path, "rb") as fh:
        cfg = tomllib.load(fh)
except tomllib.TOMLDecodeError as exc:
    die(f"invalid TOML: {exc}")


def as_cli_value(name, value):
    # Lake's LeanOptionValue: string, boolean or non-negative integer only.
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, int) and value >= 0:
        return str(value)
    if isinstance(value, str):
        return value  # lean -D takes the raw string; Lake's trace label quotes it
    die(f"option {name}: expected string, boolean, or nonnegative integer, "
        f"got {type(value).__name__} {value!r} (Lake rejects it too)")


options = {}  # name -> value; a repeated name keeps the last value, as Lake's NameMap does


def add(name, value):
    if not isinstance(name, str) or not name:
        die(f"option name {name!r} is not a non-empty string")
    options[name] = as_cli_value(name, value)


def flatten(prefix, table):
    for key, value in table.items():
        if "." in key:
            die(f"leanOptions key {key!r} is a quoted key containing '.'; Lake reads it "
                "as one name component, which this script does not model")
        name = f"{prefix}.{key}" if prefix else key
        if isinstance(value, dict):
            flatten(name, value)
        else:
            add(name, value)


build_type = cfg.get("buildType", "release")
if build_type not in ("debug", "relWithDebInfo", "minSizeRel", "release"):
    die(f"buildType {build_type!r} is not one of debug, relWithDebInfo, minSizeRel, release")
if build_type == "debug":
    add("debugAssertions", True)  # BuildType.leanOptions; package options override it

lean_options = cfg.get("leanOptions", {})
if isinstance(lean_options, dict):
    flatten("", lean_options)
elif isinstance(lean_options, list):
    for entry in lean_options:
        if isinstance(entry, list) and len(entry) == 2:
            add(entry[0], entry[1])
        elif isinstance(entry, dict) and "name" in entry and "value" in entry:
            add(entry["name"], entry["value"])
        else:
            die(f"leanOptions entry {entry!r} is neither [name, value] nor {{name, value}}")
else:
    die("leanOptions must be a table or an array")

PRECOMPILE = {
    "precompileImports": "the build then loads the imports as native libraries "
                         "and this script does not",
    "precompileModules": "the build then loads the imports as native libraries "
                         "(precompileModules implies precompileImports) and this script does not",
    "precompileLibrary": "the build then loads this library as a native library into every "
                         "module of another library that imports it, and this script does not",
}


def refuse_loaders(where, table, precompile_keys):
    # Settings that change what lean loads while elaborating: LeanConfig's plugins,
    # dynlibs and precompileImports; precompileModules (package and [[lean_lib]]) and
    # precompileLibrary ([[lean_lib]]).
    for key in ("plugins", "dynlibs"):
        if table.get(key):
            die(f"{where} sets {key}; the build passes them to lean (--plugin or "
                "--load-dynlib) and this script does not")
    for key in precompile_keys:
        if table.get(key, False) is not False:
            die(f"{where} sets {key}; {PRECOMPILE[key]}")


def refuse_src_dir(where, table):
    # Lake names a module by its path below srcDir (its docs: srcDir is lean's -R).
    if table.get("srcDir", ".") != ".":
        die(f"{where} sets srcDir = {table['srcDir']!r}; the build names a module by its "
            "path below srcDir, and this script by its path below the project root")


refuse_loaders("the package", cfg, ("precompileImports", "precompileModules"))
refuse_src_dir("the package", cfg)
TARGET_PRECOMPILE = {  # precompileModules and precompileLibrary are LeanLibConfig fields
    "lean_lib": ("precompileImports", "precompileModules", "precompileLibrary"),
    "lean_exe": ("precompileImports",),
}
for kind in ("lean_lib", "lean_exe"):  # both extend Lake's LeanConfig
    targets = cfg.get(kind, [])
    if not isinstance(targets, list) or not all(isinstance(t, dict) for t in targets):
        die(f"{kind} must be an array of tables ([[{kind}]])")
    for lib in targets:
        for key in ("leanOptions", "moreLeanArgs", "weakLeanArgs", "buildType"):
            if key in lib:
                die(f"[[{kind}]] {lib.get('name')!r} sets {key}; this script applies "
                    "package-level settings only and would diverge from the build")
        refuse_loaders(f"[[{kind}]] {lib.get('name')!r}", lib, TARGET_PRECOMPILE[kind])
        refuse_src_dir(f"[[{kind}]] {lib.get('name')!r}", lib)


def string_list(key):
    value = cfg.get(key, [])
    if not isinstance(value, list) or not all(isinstance(v, str) for v in value):
        die(f"{key} must be an array of strings")
    return value


args = string_list("weakLeanArgs") + string_list("moreLeanArgs")
args += [f"-D{name}={value}" for name, value in options.items()]
for arg in args:
    if "\n" in arg:
        die(f"argument {arg!r} contains a newline")
print("\n".join(args))
PY
)" || exit 2

FLAGS=()
[ -n "$flags_out" ] && mapfile -t FLAGS <<< "$flags_out"

if [ "$PRINT_FLAGS" -eq 1 ]; then
    [ ${#FLAGS[@]} -gt 0 ] && printf '%s\n' "${FLAGS[@]}"
    exit 0
fi

[ -n "$FILE" ] || { usage >&2; die "no FILE given"; }
[ -f "$FILE" ] || die "no such file: $FILE"

# `lake env` loads the workspace, and loading it clones any dependency the
# manifest lists but the packages directory lacks. Refuse instead.
python3 -I - "$ROOT" <<'PY' || exit 2
import json, os, sys

root = sys.argv[1]
manifest = os.path.join(root, "lake-manifest.json")
if not os.path.isfile(manifest):
    sys.exit(f"lean-check-file: no {manifest}; `lake env` would resolve and clone "
             "every dependency. Run this from a checkout with a built .lake.")
with open(manifest) as fh:
    data = json.load(fh)
pkg_dir = data.get("packagesDir") or ".lake/packages"
missing = []
for pkg in data.get("packages", []):
    rel = pkg.get("dir") if pkg.get("type") == "path" else os.path.join(pkg_dir, pkg["name"])
    if not os.path.isdir(os.path.join(root, rel)):
        missing.append(rel)
if missing:
    sys.exit(f"lean-check-file: {root} lacks {', '.join(missing)}; `lake env` would "
             "clone them. Run this from a checkout with a built .lake.")
PY

cd "$ROOT" || die "cannot enter $ROOT"
exec "${LEAN_CHECK_FILE_LAKE:-lake}" env lean "${FLAGS[@]}" "${EXTRA[@]}" "$FILE"
