#!/bin/bash
# lean-check-worktree.sh — check ONE Lean file of a worktree that has no .lake of
# its own, against the oleans of a built checkout, under the build's own options.
#
# A sparse worker worktree carries lakefile.toml and lake-manifest.json but no
# .lake, so scripts/lean-check-file.sh refuses there (`lake env` would clone
# every dependency). This script runs lean directly, from the worktree:
#     LEAN_PATH=<path> lean <flags> --root=. FILE
#   - <flags> come only from `scripts/lean-check-file.sh --print-flags --root
#     <worktree>`: the worktree lakefile's [leanOptions] (and package-level
#     weakLeanArgs and moreLeanArgs), with every refusal that script states.
#     There is no option list in this file.
#   - <path> is the worktree's overlay when one exists (see --olean), then
#     <build-root>/.lake/build/lib/lean, then each package's .lake/build/lib/lean
#     in the order of <build-root>/lake-manifest.json. A package whose lib
#     directory does not exist, because nothing built it, is left out.
# It REFUSES (exit 2, before lean runs) when
#   - options: the worktree's flags differ from those the same derivation gives
#     for the build root's lakefile.toml, or from the -D options Lake recorded
#     when it last built the build root's root module (the "options" entry of
#     <build-root>/.lake/build/lib/lean/PhysProof.trace), or that trace or entry
#     is missing;
#   - toolchain: lean-toolchain differs between worktree and build root; the
#     commit that `lean -g` reports for the lean that would run differs from the
#     commit in the header of the build root's PhysProof.olean; or, for a
#     toolchain written <org>/lean4:v<version>, the header's version is not
#     <version>;
#   - manifest: the worktree's lake-manifest.json lists other packages, types,
#     revisions or path directories than the build root's, or a package
#     directory it lists is missing under the build root;
#   - the overlay is stale (below), or the usage is wrong.
# --olean also writes FILE's .olean and .ilean into the worktree's overlay, so a
# second file of the same worktree that imports this one can be checked next.
# Lean takes all modules of a package from the FIRST LEAN_PATH entry holding the
# package's root directory (Lean.SearchPath.findRootWithExt in Lean 4.36), so the
# overlay is a full mirror: real directories and one symlink for each import
# artifact (.olean, .olean.server, .olean.private, .ir, .ir.sig) of the build
# root's PhysProof tree. There is one overlay per worktree, named by the
# worktree's directory name and a hash of its path, under --overlay-root.
#   - Locks. A run with --olean or --reset-overlay holds an exclusive flock on
#     <overlay-root>/<name>.lock from before it reads or creates the overlay until
#     lean's outputs are in place; every other run holds a shared lock on it
#     until lean exits. So, among runs of this script, two writers of one overlay
#     never overlap and a reader never runs while a writer works; overlays of
#     different worktrees have different locks. The lock file lies beside the
#     overlay, not in it, so --reset-overlay can replace the directory under the
#     lock. Locks are taken overlay first and slot second, so a slot holder never
#     waits for an overlay lock and the two cannot deadlock.
#   - Atomic outputs. Lean writes into a fresh temporary directory beside the
#     target. When lean exits 0 each output is renamed into place (rename(2) is
#     atomic per file) and a part this compile did not produce is removed.
#     Lean 4.36.0-rc2 itself writes each -o part to <part>.tmp.<pid> and renames
#     it, so it never writes through a link and never leaves a partial olean; it
#     writes the -i .ilean in place, following a link; on a failed compile it
#     writes nothing (traced in session 1062). The temporary directory does not guard
#     the build root against lean; it tells this compile's outputs from older
#     ones (an exit 0 without an olean is caught) and does not depend on how lean
#     writes. On any other exit FILE's parts are removed from the overlay, mirror
#     links included, so no importer reads an olean of an older FILE. Removed
#     links stay removed: --reset-overlay deletes the overlay, and the next
#     --olean run recreates the mirror. A reader that bypasses the locks (another
#     tool) sees a file that existed before the run either old or new, never
#     absent or partial, while a successful run swaps it; for a module-system
#     file (several parts) the parts are swapped one by one, so only a locked
#     reader is sure to see them together.
#   - Stale-build refusal. The overlay records a fingerprint of the build it
#     mirrors: the build root's path, the commit in its PhysProof.olean header,
#     and the relative path, size, mtime and inode of every mirrored file. Every
#     run that would use the overlay recomputes the fingerprint and refuses when
#     it differs, because a rebuild, an added or removed module, or another
#     toolchain makes the mirror and every olean compiled against it stale.
#     --reset-overlay deletes the overlay with the oleans compiled into it; the
#     next --olean run recreates it. The build root's git HEAD is recorded too,
#     but a moved HEAD alone prints a warning and is not refused: commits that
#     touch no Lean file move HEAD without changing any olean (in session 1062 the
#     main checkout moved from 2bba46ffd to dbdf44b2b on two such commits while
#     wave 4 ran, with its build untouched).
# Slots and timeout. A counting semaphore of flock'd files <slot-dir>/slot<i>.lock,
# i < --slots, caps concurrent lean processes on the host. The file names are
# those of the loop's scratch wrapper, so a --slot-dir pointing at its sem/
# directory shares one cap with it. Lean runs under `timeout -k 10 SECONDS`; on
# a timeout the exit status is 124 and a message says so.
# LIMITS. Valid only for a change confined to ONE file (s904), as with
# lean-check-file.sh: FILE is elaborated against the build root's oleans, so an
# edit to a module FILE imports is invisible unless that module was compiled into
# the overlay with --olean first. On a checkout with a built .lake, check a
# change spanning files with `bash scripts/lake-build.sh <Module>`. A pass speaks
# for the worktree's branch only while the build root's oleans match that
# branch's base: the fingerprint shows that the build did not change after the
# overlay was made, not that it matches any commit. The checks run before lean
# starts, so a rebuild of the build root during the run goes undetected. Options
# reach lean as -D flags, not through Lake's --setup file, with the scope
# lean-check-file.sh documents; the trace comparison covers the -D options only,
# and weakLeanArgs or moreLeanArgs are compared only between the two lakefiles.
# The mirror covers the PhysProof tree, the one [[lean_lib]] of lakefile.toml.
# Not a gate; read by no detector. The loop's scratch wrapper is separate.
# Usage:
#   bash scripts/lean-check-worktree.sh [OPTIONS] FILE.lean
#   bash scripts/lean-check-worktree.sh [OPTIONS] --reset-overlay
#   --olean             also write FILE's olean into the worktree's overlay
#   --reset-overlay     delete the overlay first (with no FILE, only that)
#   --worktree DIR      the worktree (default: the checkout holding this script)
#   --build-root DIR    the built checkout whose oleans are used (default: the
#                       checkout whose .git is the worktree's git common dir)
#   --overlay-root DIR  where overlays live (default: $LEAN_CHECK_OVERLAY_ROOT,
#                       else ${XDG_CACHE_HOME:-~/.cache}/physproof-lean-check-worktree/overlays)
#   --slot-dir DIR      semaphore slot files (default: $LEAN_CHECK_SLOT_DIR,
#                       else ${XDG_CACHE_HOME:-~/.cache}/physproof-lean-check-worktree/slots)
#   --slots N           concurrent lean processes (default: $LEAN_CHECK_SLOTS, else 10)
#   --timeout S         seconds before lean is stopped (default: $LEAN_CHECK_TIMEOUT, else 900)
#   -h, --help          show this header
# FILE is a .lean file inside the worktree, absolute or relative to the current
# directory. Environment: LEAN_CHECK_WORKTREE_LEAN names the lean executable
# (default: lean, which elan resolves from the worktree's lean-toolchain);
# LEAN_CHECK_SLOT_POLL is the pause between slot scans, a positive decimal number
# of seconds (default 3).
# Exit status: lean's; 124 for a timeout; 2 for a refusal, or when an --olean
# run's lean exits 0 without writing the olean or its outputs cannot be moved.

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WT="$SCRIPT_DIR/.."
BUILD=""
STATE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/physproof-lean-check-worktree"
OVERLAY_ROOT="${LEAN_CHECK_OVERLAY_ROOT:-$STATE_DIR/overlays}"
SLOT_DIR="${LEAN_CHECK_SLOT_DIR:-$STATE_DIR/slots}"
SLOTS="${LEAN_CHECK_SLOTS:-10}"
TIMEOUT="${LEAN_CHECK_TIMEOUT:-900}"
POLL="${LEAN_CHECK_SLOT_POLL:-3}"
LEAN="${LEAN_CHECK_WORKTREE_LEAN:-lean}"
OLEAN=0
RESET=0
FILE=""
TMP=""

die() { echo "lean-check-worktree: $*" >&2; exit 2; }
note() { echo "lean-check-worktree: $*" >&2; }
usage() { sed -n '2,/^$/{s/^# \{0,1\}//;p}' "${BASH_SOURCE[0]}"; }
positive_int() {
    case "$2" in ''|*[!0-9]*) die "$1 must be a positive integer (got '$2')" ;; esac
    [ "$((10#$2))" -ge 1 ] || die "$1 must be a positive integer (got '$2')"
}

while [ $# -gt 0 ]; do
    arg="$1"; shift
    case "$arg" in
        --worktree=*|--build-root=*|--overlay-root=*|--slot-dir=*|--slots=*|--timeout=*)
            set -- "${arg%%=*}" "${arg#*=}" "$@"; continue ;;
    esac
    case "$arg" in
        --olean) OLEAN=1 ;;
        --reset-overlay) RESET=1 ;;
        --worktree|--build-root|--overlay-root|--slot-dir|--slots|--timeout)
            [ $# -ge 1 ] || die "$arg needs a value"
            val="$1"; shift
            case "$arg" in
                --worktree) WT="$val" ;;
                --build-root) BUILD="$val" ;;
                --overlay-root) OVERLAY_ROOT="$val" ;;
                --slot-dir) SLOT_DIR="$val" ;;
                --slots) SLOTS="$val" ;;
                --timeout) TIMEOUT="$val" ;;
            esac ;;
        -h|--help) usage; exit 0 ;;
        -*) die "unknown option '$arg'" ;;
        *) [ -z "$FILE" ] || die "one file at a time (got '$FILE' and '$arg')"
           FILE="$arg" ;;
    esac
done

positive_int --slots "$SLOTS"; SLOTS=$((10#$SLOTS))
positive_int --timeout "$TIMEOUT"; TIMEOUT=$((10#$TIMEOUT))
# A value sleep rejects, or zero, would turn the slot wait into a busy loop.
if ! [[ "$POLL" =~ ^[0-9]+(\.[0-9]+)?$ ]] || [[ "$POLL" =~ ^0+(\.0+)?$ ]]; then
    die "LEAN_CHECK_SLOT_POLL must be a positive number of seconds, such as 3 or 0.5 (got '$POLL')"
fi
if [ -z "$FILE" ]; then
    [ "$RESET" -eq 1 ] || { usage >&2; die "no FILE given"; }
    [ "$OLEAN" -eq 0 ] || die "--olean needs a FILE"
fi
case "$FILE" in ''|/*) ;; *) FILE="$PWD/$FILE" ;; esac

[ -d "$WT" ] || die "no such worktree: $WT"
WT="$(cd "$WT" && pwd -P)" || die "cannot enter the worktree"
if [ -z "$BUILD" ]; then
    common="$(env -u GIT_DIR -u GIT_WORK_TREE -u GIT_COMMON_DIR \
        git -C "$WT" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" \
        || die "cannot find the git common dir of $WT; pass --build-root"
    [ "$(basename "$common")" = ".git" ] \
        || die "the git common dir $common is not a checkout's .git; pass --build-root"
    BUILD="$(dirname "$common")"
fi
[ -d "$BUILD" ] || die "no such build root: $BUILD"
BUILD="$(cd "$BUILD" && pwd -P)" || die "cannot enter the build root"

# The Python half reads the lakefiles (through lean-check-file.sh), the build
# trace, the toolchain, the manifests and the olean header, and builds mirrors.
IFS= read -r -d '' PY <<'PY' || true
import hashlib, json, os, re, subprocess, sys

PROG = "lean-check-worktree"
LIB = "PhysProof"  # the one [[lean_lib]] of lakefile.toml
# What lean reads when it imports a module (Lean 4.36 Environment.lean: the
# .olean, its .server and .private parts, and .ir.sig and .ir).
IMPORT_SUFFIXES = (".olean", ".olean.server", ".olean.private", ".ir", ".ir.sig")
GIT_ENV = {k: v for k, v in os.environ.items()
           if k not in ("GIT_DIR", "GIT_WORK_TREE", "GIT_COMMON_DIR", "GIT_INDEX_FILE")}


def die(msg):
    print(f"{PROG}: {msg}", file=sys.stderr)
    sys.exit(2)


def build_lib(build):
    return os.path.join(build, ".lake", "build", "lib", "lean")


def olean_header(path):
    # Lean 4.36's header: "olean", a format byte (2), a flags byte, the version
    # string NUL-padded to offset 40, the 40-character commit at 40..80.
    try:
        with open(path, "rb") as fh:
            head = fh.read(80)
    except OSError as exc:
        die(f"cannot read {path}: {exc}")
    if len(head) < 80 or head[:5] != b"olean":
        die(f"{path} does not start with an olean header")
    if head[5] != 2:
        die(f"{path} has olean header format {head[5]}; this script reads format 2")
    version = head[7:40].split(b"\0", 1)[0].decode("ascii", "replace")
    commit = head[40:80].split(b"\0", 1)[0].decode("ascii", "replace")
    return version, commit


def import_files(build):
    """Sorted paths, relative to the build's lib dir, of the import artifacts of LIB."""
    lib = build_lib(build)
    found = [n for n in os.listdir(lib)
             if n.startswith(LIB + ".") and n.endswith(IMPORT_SUFFIXES)]
    for dirpath, dirnames, filenames in os.walk(os.path.join(lib, LIB)):
        dirnames.sort()
        for name in filenames:
            if name.endswith(IMPORT_SUFFIXES):
                found.append(os.path.relpath(os.path.join(dirpath, name), lib))
    return sorted(found)


def fingerprint(build, commit, files):
    lib = build_lib(build)
    digest = hashlib.sha256()
    for rel in files:
        try:
            st = os.stat(os.path.join(lib, rel))
        except FileNotFoundError:
            die(f"{rel} vanished from {lib} during the scan; is a build running?")
        digest.update(f"{rel}\0{st.st_size}\0{st.st_mtime_ns}\0{st.st_ino}\n".encode())
    return f"root={build} lean={commit} files={len(files)} sha256={digest.hexdigest()[:32]}"


def head_of(build):
    try:
        r = subprocess.run(["git", "-C", build, "rev-parse", "HEAD"], capture_output=True,
                           text=True, env=GIT_ENV, timeout=60)
    except (OSError, subprocess.SubprocessError):
        return "none"
    return r.stdout.strip() if r.returncode == 0 and r.stdout.strip() else "none"


def flags_of(checker, root):
    r = subprocess.run(["bash", checker, "--print-flags", "--root", root],
                       capture_output=True, text=True)
    if r.returncode != 0:
        sys.stderr.write(r.stderr)
        die(f"lean-check-file.sh --print-flags refused {root}/lakefile.toml (exit {r.returncode})")
    return r.stdout.splitlines()


def options_in_trace(node):
    """The ["options", [[flag, hash], ...]] entry of a Lake .trace file, if any."""
    if isinstance(node, dict):
        for value in node.values():
            found = options_in_trace(value)
            if found is not None:
                return found
    elif isinstance(node, list):
        if (len(node) == 2 and node[0] == "options" and isinstance(node[1], list)
                and all(isinstance(e, list) and e and isinstance(e[0], str) for e in node[1])):
            return [entry[0] for entry in node[1]]
        for value in node:
            found = options_in_trace(value)
            if found is not None:
                return found
    return None


def unquote(flag):
    # Lake's trace label quotes a string value (-Dname="v"); lean -D takes the raw string.
    name, sep, value = flag.partition("=")
    if len(value) >= 2 and value.startswith('"') and value.endswith('"'):
        value = value[1:-1]
    return f"{name}{sep}{value}"


def load_json(path):
    try:
        with open(path) as fh:
            return json.load(fh)
    except (OSError, ValueError) as exc:
        die(f"cannot read {path}: {exc}")


def manifest_packages(root):
    data = load_json(os.path.join(root, "lake-manifest.json"))
    packages = data.get("packages") if isinstance(data, dict) else None
    if not isinstance(packages, list) or not all(isinstance(p, dict) for p in packages):
        die(f"{root}/lake-manifest.json has no list of packages")
    return data.get("packagesDir") or ".lake/packages", packages


def package_key(p):
    return (p.get("name"), p.get("type"), p.get("rev"),
            p.get("dir") if p.get("type") == "path" else None)


def preflight(checker, wt, build, lean, file):
    for path in (wt, build):
        if "\n" in path or ":" in path:
            die(f"path {path!r} contains a newline or ':' (LEAN_PATH separator)")
        for name in ("lakefile.toml", "lean-toolchain", "lake-manifest.json"):
            if not os.path.isfile(os.path.join(path, name)):
                die(f"no {name} in {path}")
    lib = build_lib(build)
    root_olean = os.path.join(lib, LIB + ".olean")
    if not os.path.isfile(root_olean):
        die(f"{build} has no built {LIB}.olean in {lib}; is it a built checkout?")

    rel = None
    if file:
        real = os.path.realpath(file)
        if not os.path.isfile(real):
            die(f"no such file: {file}")
        rel = os.path.relpath(real, wt)
        if rel == os.pardir or rel.startswith(os.pardir + os.sep):
            die(f"{file} is not inside the worktree {wt}")
        if not rel.endswith(".lean") or "\n" in rel:
            die(f"{file} is not a .lean file")

    with open(os.path.join(wt, "lean-toolchain")) as fh:
        toolchain = fh.read().strip()
    with open(os.path.join(build, "lean-toolchain")) as fh:
        build_toolchain = fh.read().strip()
    if toolchain != build_toolchain:
        die(f"toolchain mismatch: the worktree pins {toolchain!r}, the build root "
            f"{build_toolchain!r}; the build root's oleans cannot check this branch")

    pkg_dir, packages = manifest_packages(build)
    _, wt_packages = manifest_packages(wt)
    if [package_key(p) for p in wt_packages] != [package_key(p) for p in packages]:
        differ = sorted({str(k[0]) for k in set(map(package_key, wt_packages))
                         ^ set(map(package_key, packages))}) or ["(order)"]
        die("manifest mismatch: lake-manifest.json differs from the build root's in "
            + ", ".join(differ))
    lean_path = [lib]
    for p in packages:
        if p.get("type") == "path":
            rel_dir = p.get("dir")
        else:
            rel_dir = os.path.join(pkg_dir, str(p.get("name")))
        pkg = os.path.normpath(os.path.join(build, str(rel_dir)))
        if not os.path.isdir(pkg):
            die(f"the build root lacks the package directory {pkg}")
        pkg_lib = os.path.join(pkg, ".lake", "build", "lib", "lean")
        if os.path.isdir(pkg_lib):
            if ":" in pkg_lib or "\n" in pkg_lib:
                die(f"path {pkg_lib!r} contains a newline or ':'")
            lean_path.append(pkg_lib)

    flags = flags_of(checker, wt)
    build_flags = flags_of(checker, build)
    if flags != build_flags:
        die("options mismatch: the worktree's lakefile.toml gives "
            f"{' '.join(flags) or '(none)'}; the build root's gives "
            f"{' '.join(build_flags) or '(none)'}")
    trace = os.path.join(lib, LIB + ".trace")
    if not os.path.isfile(trace):
        die(f"no {trace}; cannot tell which options the build used")
    recorded = options_in_trace(load_json(trace))
    if recorded is None:
        die(f"{trace} has no options record; cannot tell which options the build used")
    built = sorted(unquote(f) for f in recorded)
    wanted = sorted(f for f in flags if f.startswith("-D"))
    if built != wanted:
        die("options mismatch: the build used " + (" ".join(built) or "(none)")
            + f" ({trace}), the worktree's lakefile.toml gives " + (" ".join(wanted) or "(none)"))

    version, commit = olean_header(root_olean)
    m = re.fullmatch(r"[^/\s]+/lean4:v(\S+)", toolchain)
    if m is None:
        print(f"{PROG}: warning: cannot read a version from the toolchain {toolchain!r}; "
              "only the lean commit is compared", file=sys.stderr)
    elif m.group(1) != version:
        die(f"toolchain mismatch: {root_olean} was written by Lean {version}, "
            f"the toolchain is {toolchain!r}")
    try:
        r = subprocess.run([lean, "-g"], cwd=wt, capture_output=True, text=True, timeout=300)
    except OSError as exc:
        die(f"cannot run lean ({lean!r}): {exc}")
    except subprocess.TimeoutExpired:
        die(f"`{lean} -g` did not answer within 300 s")
    if r.returncode != 0:
        die(f"`{lean} -g` exited {r.returncode}: {r.stderr.strip()}")
    if r.stdout.strip() != commit:
        die(f"toolchain mismatch: the lean that would run is commit {r.stdout.strip()!r}, "
            f"the build root's oleans were written by commit {commit!r}")

    out = []
    if rel is not None:
        out.append(f"rel={rel}")
    out += [f"flag={f}" for f in flags]
    out += [f"path={p}" for p in lean_path]
    out.append(f"state={fingerprint(build, commit, import_files(build))}")
    out.append(f"head={head_of(build)}")
    print("\n".join(out))


def mirror(build, new, head):
    lib = build_lib(build)
    _, commit = olean_header(os.path.join(lib, LIB + ".olean"))
    files = import_files(build)
    os.makedirs(new)
    for rel in files:
        target = os.path.join(new, rel)
        os.makedirs(os.path.dirname(target), exist_ok=True)
        os.symlink(os.path.join(lib, rel), target)
    with open(os.path.join(new, ".stamp"), "w") as fh:
        fh.write(f"state={fingerprint(build, commit, files)}\nhead={head}\n")


if sys.argv[1] == "preflight":
    preflight(*sys.argv[2:7])
elif sys.argv[1] == "mirror":
    mirror(*sys.argv[2:5])
else:
    die(f"internal: unknown mode {sys.argv[1]!r}")
PY

pre="$(python3 -I -c "$PY" preflight "$SCRIPT_DIR/lean-check-file.sh" \
    "$WT" "$BUILD" "$LEAN" "$FILE")" || exit 2
REL=""; LPATH=""; STATE_NOW=""; HEAD_NOW=""; FLAGS=()
while IFS= read -r line; do
    case "$line" in
        rel=*) REL="${line#rel=}" ;;
        flag=*) FLAGS+=("${line#flag=}") ;;
        path=*) LPATH="${LPATH:+$LPATH:}${line#path=}" ;;
        state=*) STATE_NOW="${line#state=}" ;;
        head=*) HEAD_NOW="${line#head=}" ;;
        *) die "internal: unexpected preflight line '$line'" ;;
    esac
done <<< "$pre"
[ -n "$STATE_NOW" ] && [ -n "$LPATH" ] || die "internal: incomplete preflight output"

mkdir -p -- "$OVERLAY_ROOT" "$SLOT_DIR" || die "cannot create $OVERLAY_ROOT or $SLOT_DIR"
OVERLAY_ROOT="$(cd "$OVERLAY_ROOT" && pwd -P)" || die "cannot enter $OVERLAY_ROOT"
case "$OVERLAY_ROOT" in
    *:*) die "the overlay root $OVERLAY_ROOT contains ':' (LEAN_PATH separator)" ;;
esac
KEY="$(basename "$WT")-$(printf '%s' "$WT" | sha256sum | cut -c1-12)"
OV="$OVERLAY_ROOT/$KEY"
LOCKFILE="$OVERLAY_ROOT/$KEY.lock"
trap '[ -z "$TMP" ] || rm -rf -- "$TMP"' EXIT

# Overlay lock first, slot second (see the header).
exec 8>>"$LOCKFILE" || die "cannot open $LOCKFILE"
if [ "$OLEAN" -eq 1 ] || [ "$RESET" -eq 1 ]; then LOCK_MODE=-x; else LOCK_MODE=-s; fi
if ! flock -n "$LOCK_MODE" 8; then
    note "waiting for the overlay lock $LOCKFILE"
    flock "$LOCK_MODE" 8 || die "flock failed on $LOCKFILE"
fi

if [ "$RESET" -eq 1 ]; then
    rm -rf -- "$OV" "$OVERLAY_ROOT/.$KEY".new.* || die "cannot remove the overlay $OV"
    note "removed the overlay $OV"
    [ -n "$FILE" ] || exit 0
fi
if [ "$OLEAN" -eq 1 ] && [ ! -d "$OV" ]; then
    NEW="$OVERLAY_ROOT/.$KEY.new.$$"
    rm -rf -- "$NEW"
    python3 -I -c "$PY" mirror "$BUILD" "$NEW" "$HEAD_NOW" \
        || { rm -rf -- "$NEW"; die "could not create the overlay $OV"; }
    mv -T -- "$NEW" "$OV" || { rm -rf -- "$NEW"; die "cannot move the new overlay to $OV"; }
    note "created the overlay $OV"
fi

if [ -d "$OV" ]; then
    [ -f "$OV/.stamp" ] || die "the overlay $OV has no .stamp; rerun with --reset-overlay"
    saved_state="$(sed -n 's/^state=//p' "$OV/.stamp")"
    saved_head="$(sed -n 's/^head=//p' "$OV/.stamp")"
    if [ "$saved_state" != "$STATE_NOW" ]; then
        die "stale overlay $OV: the build root changed after the overlay was made
  recorded: $saved_state
  now:      $STATE_NOW
The mirror and every olean compiled into it no longer match the build. Rerun with
--reset-overlay, then recompile with --olean each worktree file that others import."
    fi
    [ "$saved_head" = "$HEAD_NOW" ] || note "warning: the build root's HEAD moved from" \
        "$saved_head to $HEAD_NOW after the overlay was made; its oleans are unchanged" \
        "(same fingerprint), so the overlay is used"
    LPATH="$OV:$LPATH"
fi

OUTARGS=()
if [ "$OLEAN" -eq 1 ]; then
    stem="${REL%.lean}"
    DEST="$OV/$(dirname "$stem")"
    BASE="$(basename "$stem")"
    mkdir -p -- "$DEST" || die "cannot create $DEST"
    case "$(cd "$DEST" && pwd -P)/" in
        "$OV"/*) ;;
        *) die "$DEST resolves outside the overlay $OV" ;;
    esac
    rm -rf -- "$DEST/.lean-check-tmp.$BASE".*  # left by a killed writer; we hold the lock
    TMP="$(mktemp -d "$DEST/.lean-check-tmp.$BASE.XXXXXX")" \
        || die "cannot create a temporary directory in $DEST"
    OUTARGS=(-o "$TMP/$BASE.olean" -i "$TMP/$BASE.ilean")
fi

start=$SECONDS
while :; do
    got=""
    for ((i = 0; i < SLOTS; i++)); do
        exec 9>>"$SLOT_DIR/slot$i.lock" || die "cannot open $SLOT_DIR/slot$i.lock"
        if flock -n 9; then got=$i; break; fi
        exec 9>&-
    done
    [ -n "$got" ] && break
    sleep "$POLL"
done
waited=$((SECONDS - start))
[ "$waited" -gt 0 ] && note "got slot $got after ${waited}s"

cd "$WT" || die "cannot enter $WT"
LEAN_PATH="$LPATH" timeout -k 10 "$TIMEOUT" "$LEAN" "${FLAGS[@]}" --root=. "${OUTARGS[@]}" "$REL"
rc=$?
flock -u 9; exec 9>&-
case "$rc" in
    124) note "TIMEOUT: lean stopped after ${TIMEOUT}s (split the file or the proof)" ;;
    137) note "lean was killed (SIGKILL: the timeout's -k 10, or the kernel's OOM killer)" ;;
esac

if [ "$OLEAN" -eq 1 ]; then
    if [ "$rc" -eq 0 ] && [ ! -f "$TMP/$BASE.olean" ]; then
        note "lean exited 0 but wrote no $BASE.olean"; rc=2
    fi
    for part in olean olean.server olean.private ir ir.sig ilean; do
        if [ "$rc" -eq 0 ] && [ -e "$TMP/$BASE.$part" ]; then
            mv -fT -- "$TMP/$BASE.$part" "$DEST/$BASE.$part" \
                || { note "cannot move $BASE.$part into $DEST"; rc=2; }
        else
            rm -f -- "$DEST/$BASE.$part"
        fi
    done
    if [ "$rc" -eq 0 ]; then
        note "wrote ${stem}.olean into the overlay $OV"
    else  # also after a failed move, so no mix of old and new parts remains
        rm -f -- "$DEST/$BASE".{olean,olean.server,olean.private,ir,ir.sig,ilean}
        note "removed ${stem}'s olean from the overlay (exit $rc)"
    fi
fi
exit "$rc"
