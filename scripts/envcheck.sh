#!/bin/bash
# envcheck.sh — Environment replay via the toolchain's Lean kernel
#
# Replays the PhysProof environment through a fresh kernel to detect
# environment hacking (metaprogramming that corrupts the Environment).
# See: https://github.com/leanprover/lean4checker
#
# Prefer the bundled LeanChecker.replayFromImports implementation, invoked by
# a small adapter for bounded exact-module replay including private module data
# and orphan project artifacts. Imported environments are trusted; project/native
# axioms are permitted; unsafe/partial constants are skipped by upstream replay.
# This is not strict multi-kernel certification.
# Older toolchains without leanchecker retain the pinned helper fallback.
#
# ── Cost, and the three guards added in s803 ─────────────────────────
# The replay must load the FULL transitive environment (Mathlib's ~7.9k
# oleans / 5.5 GB) to verify PhysProof's ~370. Measured s803: ~360 s wall,
# 48 GB RSS + 10 GB swap on a 62 GB box, 19 min CPU across 12 threads. That
# was two thirds of the entire `make loop-start` runtime (548 s) — and it had
# no timeout at ANY call site, so a wedged replay presented as an indefinite
# hang rather than a failure (--summary exits 0 even when it counts errors,
# so the callers' `|| echo "(envcheck failed)"` branch was effectively dead).
#
#   1. ENVCHECK_TIMEOUT (default 1800s; 0 = unlimited) bounds every run.
#      A timeout reports TIMEOUT — never CLEAN, and never "N ERRORS" either,
#      which would be a false alarm. Not-verified is not verified-and-broken.
#   2. A fingerprint cache skips the replay when the verified artifacts are
#      byte-identical to the last COMPLETED run. A cached verdict says it is
#      cached, and carries the timestamp of the real run that produced it.
#      The fingerprint is sampled twice, before and after the replay, and is
#      locale-pinned; see compute_fingerprint and the mid-replay guard below
#      for why the s803 cut of this cache could never hit even once.
#   3. --async never blocks: on a cache hit it prints the verdict, on a miss
#      it spawns a detached replay and reports the previous verdict's age.
#      This is what keeps the replay off the `loop-start` critical path.
#
# Only a COMPLETED verdict about a STILL tree is ever cached. A TIMEOUT is not
# a result; neither is a verdict on artifacts that changed while the kernel was
# reading them. Both are reported, and neither populates the stamp — the next
# run retries from scratch.

set -euo pipefail

SUMMARY_MODE=false
ASYNC_MODE=false
FORCE=false
# --fingerprint (s920, R7 ii of META/s920-header-freshness/DESIGN.md): print
# the current artifact fingerprint (compute_fingerprint below, the same value
# a completed replay writes to line 1 of .envcheck-result) and exit. It runs
# no replay, installs nothing and writes nothing (~0.5 s); exit non-zero when
# the artifacts cannot be fingerprinted. build-progress-observatory.py
# compares it with the receipt to tell a current replay from a stale one.
FINGERPRINT_MODE=false
FINGERPRINT_JSON_MODE=false
for arg in "$@"; do
    case "$arg" in
        --summary) SUMMARY_MODE=true ;;
        --async)   ASYNC_MODE=true ;;
        --force)   FORCE=true ;;
        --fingerprint) FINGERPRINT_MODE=true ;;
        --fingerprint-json) FINGERPRINT_JSON_MODE=true ;;
        *) echo "ERROR: unknown envcheck argument: $arg" >&2; exit 2 ;;
    esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECKER_MODE=legacy
CHECKER_DIR=".lake/lean4checker"
CHECKER_BIN="$CHECKER_DIR/.lake/build/bin/lean4checker"
TOOLCHAIN=$(cat lean-toolchain 2>/dev/null || echo "unknown")
LEAN_BIN=$(elan which lean 2>/dev/null || true)
if [ -n "$LEAN_BIN" ] && [ -x "$(dirname "$LEAN_BIN")/leanchecker" ]; then
    CHECKER_MODE=bundled
    CHECKER_BIN="$(dirname "$LEAN_BIN")/leanchecker"
    CHECKER_REV="bundled:$TOOLCHAIN"
else
    CHECKER_REV=$(cat scripts/lean4checker-revision)
    if ! [[ "$CHECKER_REV" =~ ^[0-9a-f]{40}$ ]]; then
        echo "ERROR: invalid lean4checker revision pin" >&2
        exit 1
    fi
fi
STAMP_FILE=".lean4checker-stamp"

# Cache of the last completed replay: line 1 fingerprint, line 2 ISO
# timestamp, line 3 verdict text.
RESULT_FILE=".envcheck-result"
PID_FILE=".envcheck.pid"
LOCK_FILE=".envcheck.lock"
ASYNC_LOG=".envcheck.log"
ENVCHECK_TIMEOUT="${ENVCHECK_TIMEOUT:-1800}"
# Each checker worker loads a large imported environment. LEAN_NUM_THREADS
# does not control this separate pool. Keep one worker on the Mac seat and
# two on Linux as the conservative default (s932: 634 modules in 575s, 15 GiB
# RSS; 2026-10-31: 1,061 modules in 1,338.4s with ENVCHECK_WORKERS=6 on 24
# threads). Override explicitly with ENVCHECK_WORKERS (bounded 1..64).
if [ -z "${ENVCHECK_WORKERS:-}" ]; then
    case "$(uname -s)" in
        Linux) ENVCHECK_WORKERS=2 ;;
        *)     ENVCHECK_WORKERS=1 ;;
    esac
fi
if ! [[ "$ENVCHECK_WORKERS" =~ ^[1-9][0-9]*$ ]] || [ "$ENVCHECK_WORKERS" -gt 64 ]; then
    echo "ERROR: ENVCHECK_WORKERS must be a positive integer between 1 and 64" >&2
    exit 1
fi
if ! [[ "$ENVCHECK_TIMEOUT" =~ ^[0-9]+$ ]]; then
    echo "ERROR: ENVCHECK_TIMEOUT must be a non-negative integer" >&2
    exit 1
fi

# ── Install lean4checker if needed ──────────────────────────────────
install_checker() {
    echo "Installing lean4checker for toolchain $TOOLCHAIN..." >&2

    if [ -d "$CHECKER_DIR" ]; then
        rm -rf "$CHECKER_DIR"
    fi

    git init -q "$CHECKER_DIR"
    git -C "$CHECKER_DIR" remote add origin https://github.com/leanprover/lean4checker
    git -C "$CHECKER_DIR" fetch --depth 1 origin "$CHECKER_REV"
    git -C "$CHECKER_DIR" checkout --detach "$CHECKER_REV"

    # Set the toolchain to match our project
    echo "$TOOLCHAIN" > "$CHECKER_DIR/lean-toolchain"

    # Build lean4checker
    (cd "$CHECKER_DIR" && LAKE_NO_EMIT=1 bash "$SCRIPT_DIR/lake-build.sh" lean4checker 2>&1 | tail -5 | sed 's/^/  /') >&2

    if [ -f "$CHECKER_BIN" ]; then
        echo "$TOOLCHAIN" > "$STAMP_FILE"
        echo "lean4checker installed successfully." >&2
    else
        echo "ERROR: lean4checker build failed." >&2
        return 1
    fi
}

# ── Fingerprint of everything the replay's verdict depends on ────────
# PhysProof's oleans are hashed by CONTENT — they are the artifacts actually
# verified, and a rebuild that reproduces identical bytes should not force a
# six-minute re-replay. Dependency oleans (5.5 GB) are hashed by metadata
# only; content hashing them would cost more than it saves, and they change
# so rarely that size+mtime is a sufficient tripwire.
#
# Python sorting is locale-independent. Unlike GNU stat/find flags it also
# works on macOS. Include split server/private artifacts: replay loads these
# parts as well as exported declarations. The version tag invalidates older
# fingerprints that silently omitted dependencies or private proof bodies.
compute_fingerprint() {
    python3 - "$CHECKER_BIN" "$TOOLCHAIN" "$CHECKER_MODE" "$CHECKER_REV" "$LEAN_BIN" "$SCRIPT_DIR" <<'PY'
import hashlib
import json
import os
from pathlib import Path
import sys

digest = hashlib.sha256()
def record(value):
    digest.update(json.dumps(value, ensure_ascii=True, separators=(",", ":")).encode() + b"\n")

def metadata(path):
    stat = path.stat()
    return [stat.st_size, stat.st_mtime_ns, stat.st_ctime_ns]

def walk_error(error):
    raise error

record(["envcheck-fingerprint-v5-bundled-complete-parts", sys.argv[2], sys.argv[3]])
record(["checker_revision", sys.argv[4]])
checker = Path(sys.argv[1])
def file_hash(path):
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()
record(["checker", str(checker.resolve()), file_hash(checker) if checker.exists() else "missing"])
if sys.argv[3] == "bundled":
    lean = Path(sys.argv[5])
    record(["lean", str(lean.resolve()), file_hash(lean)])
    # The executables dynamically load the kernel/runtime from these libraries.
    runtime = lean.parent.parent / "lib" / "lean"
    for path in sorted(runtime.glob("*.so*")) + sorted(runtime.glob("*.dylib")):
        record(["runtime", str(path.resolve()), file_hash(path)])
    for module in ["LeanChecker", "Lean/Replay"]:
        for suffix in [".olean", ".olean.server", ".olean.private", ".ir", ".ir.sig"]:
            path = runtime / (module + suffix)
            if path.is_file():
                record(["checker_library", str(path.resolve()), file_hash(path)])
    for path in sorted(runtime.rglob("*.olean*")):
        record(["toolchain_import", str(path), metadata(path)])
if not Path("lean-toolchain").is_file() or not sys.argv[2].strip() or sys.argv[2] == "unknown":
    raise FileNotFoundError("Cannot fingerprint missing or empty lean-toolchain")
# Vendored sources are compiled into the package and replayed with it; their
# roots come from the shared list scripts/_lean_sources.py.
import importlib.util
_spec = importlib.util.spec_from_file_location("_lean_sources", Path(sys.argv[6]) / "_lean_sources.py")
_lean_sources = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_lean_sources)
for path in [Path("lean-toolchain"), Path("lakefile.toml"), Path("lake-manifest.json"),
             Path(sys.argv[6]) / "envcheck.sh", Path(sys.argv[6]) / "EnvcheckCoverage.lean",
             Path(sys.argv[6]) / "_lean_sources.py",
             Path("PhysProof.lean"), *sorted(Path("PhysProof").rglob("*.lean")),
             *(p.relative_to(Path.cwd().resolve()) for p in _lean_sources.vendored_sources(Path.cwd().resolve()))]:
    if path.is_file():
        record(["input", str(path), file_hash(path)])
for root, content in [(Path(".lake/build/lib/lean"), True), (Path(".lake/packages"), False)]:
    if not root.is_dir():
        raise FileNotFoundError(f"Cannot fingerprint missing artifact directory: {root}")
    files = []
    seen = set()
    for directory, dirs, names in os.walk(root, onerror=walk_error, followlinks=True):
        directory_stat = Path(directory).stat()
        identity = (directory_stat.st_dev, directory_stat.st_ino)
        if identity in seen:
            dirs[:] = []
            continue
        seen.add(identity)
        # Follow linked package roots, but visit any physical directory once.
        # Sorting before traversal makes alias selection deterministic.
        dirs.sort()
        files.extend(Path(directory) / name for name in names
                     if name.endswith((".olean", ".olean.server", ".olean.private")))
    if content and not any(path.name.endswith(".olean") for path in files):
        raise RuntimeError(f"Cannot fingerprint empty project artifacts: {root}")
    record([str(root), len(files)])
    for path in sorted(files):
        if content:
            record([str(path), file_hash(path)])
        else:
            record([str(path), metadata(path)])
print(digest.hexdigest())
PY
}

if $FINGERPRINT_MODE; then
    compute_fingerprint
    exit $?
fi

if $FINGERPRINT_JSON_MODE; then
    FP=$(compute_fingerprint)
    python3 - "$FP" "$CHECKER_MODE" "$CHECKER_REV" "$TOOLCHAIN" "$ENVCHECK_WORKERS" "$ENVCHECK_TIMEOUT" <<'PY'
import json
import sys

fp, checker_mode, checker_rev, toolchain, workers_s, timeout_s = sys.argv[1:]
payload = {
    "schema_version": 1,
    "fingerprint_algorithm": "envcheck-fingerprint-v5-bundled-complete-parts",
    "fingerprint": fp,
    "checker_mode": checker_mode,
    "checker_revision": checker_rev,
    "toolchain": toolchain,
    "workers": int(workers_s),
    "timeout_seconds": int(timeout_s),
    "scope": {
        "project_artifacts": {
            "root": ".lake/build/lib/lean",
            "hash_mode": "content_sha256",
            "parts": [".olean", ".olean.server", ".olean.private"],
        },
        "dependency_artifacts": {
            "root": ".lake/packages",
            "hash_mode": "metadata_size_mtime_ctime",
            "parts": [".olean", ".olean.server", ".olean.private"],
        },
        "source_and_config_inputs": [
            "lean-toolchain",
            "lakefile.toml",
            "lake-manifest.json",
            "scripts/envcheck.sh",
            "scripts/EnvcheckCoverage.lean",
            "scripts/_lean_sources.py",
            "PhysProof.lean",
            "PhysProof/**/*.lean",
            "vendor/lean-quantuminfo/ClassicalInfo/**/*.lean",
            "vendor/lean-quantuminfo/QuantumInfo/**/*.lean",
        ],
        "read_only": True,
        "strict_multi_kernel_certification": False,
    },
}
print(json.dumps(payload, indent=2))
PY
    exit $?
fi

cached_fingerprint() { sed -n '1p' "$RESULT_FILE" 2>/dev/null || true; }
cached_timestamp()   { sed -n '2p' "$RESULT_FILE" 2>/dev/null || true; }
cached_verdict()     { sed -n '3p' "$RESULT_FILE" 2>/dev/null || true; }

# Is a replay alive right now?
#
# A replay holds an exclusive flock on LOCK_FILE for its whole run, so this is
# a non-blocking probe of that lock rather than a pidfile check. The kernel
# releases the lock when the holder dies, so a killed replay cannot leave a
# stale "in progress" behind — and, unlike a pidfile, no other process can
# clobber it. (The first cut of this script did use a pidfile; a concurrent
# --force run overwrote and then removed it, leaving a live 48 GB replay
# invisible to the next caller, which would happily have started a second one.
# Two concurrent replays is an OOM on this box, not a slowdown.)
replay_running() {
    [ -e "$LOCK_FILE" ] || return 1
    ! flock -n "$LOCK_FILE" -c true 2>/dev/null
}

emit_verdict() {
    # $1 = verdict line. In summary mode that one line IS the output; in full
    # mode it is wrapped in the report banner by the caller.
    echo "$1"
}

# Summary callers consume status text, while synchronous integrity gates must
# fail closed on cached failures as well as failures from a fresh replay.
verdict_exit() {
    if $SUMMARY_MODE; then return 0; fi
    case "$1" in
        "Environment replay: CLEAN ("*)
            case "$1" in *"NOT a verdict"*) return 1 ;; esac
            return 0 ;;
        *) return 1 ;;
    esac
}

# ── --async: never block the caller ──────────────────────────────────
# The replay is a deep integrity gate, not something a briefing needs
# synchronously. Cache hit → verdict now. Cache miss → detached replay, and
# the verdict lands in .envcheck-result for the NEXT reader.
if $ASYNC_MODE; then
    FP=$(compute_fingerprint)
    if ! $FORCE && [ "$FP" = "$(cached_fingerprint)" ] && [ -n "$(cached_verdict)" ]; then
        emit_verdict "$(cached_verdict) [cached $(cached_timestamp) — oleans unchanged since]"
        verdict_exit "$(cached_verdict)"
        exit $?
    fi
    if replay_running; then
        HOLDER=""
        if [ -f "$PID_FILE" ]; then
            HOLDER=" (pid $(cat "$PID_FILE" 2>/dev/null), started $({ stat -c '%y' "$PID_FILE" 2>/dev/null || stat -t '%Y-%m-%d %H:%M:%S' -f%Sm "$PID_FILE" 2>/dev/null; } | cut -d. -f1))"
        fi
        emit_verdict "Environment replay: IN PROGRESS${HOLDER} — NOT verified this session"
        exit 0
    fi
    # Python detaches portably (macOS has no setsid command) and reports exec
    # failures before we claim STARTED. Close inherited lock descriptors,
    # including session-loop's fd 8. Keep full child diagnostics: --summary
    # would discard the checker's actual rejection text even with a log.
    PREV=$(cached_verdict)
    PREV_TIME=$(cached_timestamp)
    if ! ASYNC_PID=$(python3 - "$0" "$FORCE" "$ASYNC_LOG" <<'PY'
import subprocess
import sys

log = None
try:
    log = open(sys.argv[3], "ab", buffering=0)
    command = ["bash", sys.argv[1]]
    if sys.argv[2] == "true":
        command.append("--force")
    child = subprocess.Popen(command, stdin=subprocess.DEVNULL,
                             stdout=log, stderr=subprocess.STDOUT,
                             start_new_session=True, close_fds=True)
    print(child.pid)
except OSError as error:
    message = f"Environment replay launch failed: {error}\n"
    sys.stderr.write(message)
    if log is not None:
        log.write(message.encode())
    sys.exit(1)
finally:
    if log is not None:
        log.close()
PY
    ); then
        emit_verdict "Environment replay: LAUNCH FAILED — NOT verified (diagnostics: $ASYNC_LOG)"
        exit 1
    fi
    if [ -n "$PREV" ]; then
        emit_verdict "Environment replay: STARTED IN BACKGROUND (pid $ASYNC_PID; diagnostics: $ASYNC_LOG) — last completed verdict: $PREV [$PREV_TIME]"
    else
        emit_verdict "Environment replay: STARTED IN BACKGROUND (pid $ASYNC_PID; diagnostics: $ASYNC_LOG) — no previous verdict on record"
    fi
    exit 0
fi

# ── Synchronous path ─────────────────────────────────────────────────

# Check if we need to (re)install
NEED_INSTALL=false
if [ "$CHECKER_MODE" = bundled ]; then
    : # Binary identity comes from the resolved toolchain and its content hash.
elif [ "$(git -C "$CHECKER_DIR" rev-parse HEAD 2>/dev/null || true)" != "$CHECKER_REV" ]; then
    NEED_INSTALL=true
elif [ ! -f "$CHECKER_BIN" ]; then
    NEED_INSTALL=true
elif [ -f "$STAMP_FILE" ]; then
    INSTALLED_TC=$(cat "$STAMP_FILE")
    if [ "$INSTALLED_TC" != "$TOOLCHAIN" ]; then
        echo "Toolchain changed ($INSTALLED_TC → $TOOLCHAIN), rebuilding lean4checker..." >&2
        NEED_INSTALL=true
    fi
else
    NEED_INSTALL=true
fi

if $NEED_INSTALL; then
    if ! install_checker; then
        if $SUMMARY_MODE; then
            echo "Environment replay: SKIPPED (lean4checker install failed)"
        else
            echo "ERROR: Could not install lean4checker. Environment replay skipped."
        fi
        exit 1
    fi
fi

FP=$(compute_fingerprint)

# Cache hit — the artifacts are byte-identical to the last completed run.
if ! $FORCE && [ "$FP" = "$(cached_fingerprint)" ] && [ -n "$(cached_verdict)" ]; then
    VERDICT="$(cached_verdict) [cached $(cached_timestamp) — oleans unchanged since]"
    if $SUMMARY_MODE; then
        echo "$VERDICT"
        exit 0
    fi
    echo "============================================================"
    echo "  Environment Replay (lean4checker)"
    echo "============================================================"
    echo ""
    echo "  $VERDICT"
    echo ""
    echo "  Re-run the real replay with: make envcheck-force"
    echo ""
    verdict_exit "$VERDICT"
    exit $?
fi

# ── Take the replay lock ─────────────────────────────────────────────
# A detached --async replay may already be burning 48 GB. Starting a second one
# concurrently is an OOM on this box, not a slowdown — wait for the one in
# flight and take its verdict rather than racing it.
WAIT_CAP="$ENVCHECK_TIMEOUT"
[ "$WAIT_CAP" = "0" ] && WAIT_CAP=3600
exec 9>"$LOCK_FILE"
if ! flock -n 9; then
    echo "Another replay is in flight; waiting up to ${WAIT_CAP}s for it..." >&2
    if flock -w "$WAIT_CAP" 9; then
        # It finished. If it verified the same artifacts, its verdict is ours.
        # Re-sample first: we may have sat here for the full WAIT_CAP, and the
        # fingerprint taken before the wait describes a tree that is no longer
        # necessarily the one on disk. Adopting another run's verdict against a
        # stale sample is exactly the mistake this file now guards against below.
        FP=$(compute_fingerprint)
        if [ "$FP" = "$(cached_fingerprint)" ] && [ -n "$(cached_verdict)" ]; then
            VERDICT="$(cached_verdict) [from the concurrent replay that finished $(cached_timestamp)]"
            if $SUMMARY_MODE; then
                echo "$VERDICT"; exit 0
            fi
            echo "  $VERDICT"
            verdict_exit "$VERDICT"
            exit $?
        fi
        # Different fingerprint, or it failed to record one — run it ourselves.
    else
        BUSY="Environment replay: BUSY — another replay held the lock for ${WAIT_CAP}s; NOT verified"
        if $SUMMARY_MODE; then
            echo "$BUSY"; exit 0
        fi
        echo "  !! $BUSY"
        exit 1
    fi
fi

# ── Run environment replay ──────────────────────────────────────────
echo "Replaying PhysProof environment through $CHECKER_MODE kernel checker (timeout ${ENVCHECK_TIMEOUT}s)..." >&2

# lean4checker checks all .olean files in the search path
# We point it at PhysProof modules specifically. The bundled mode below also
# replays the vendored ClassicalInfo/QuantumInfo modules that were compiled
# (scripts/_lean_sources.py), reported separately in the coverage receipt.
REPLAY_EXIT=0
# s711: the olean layout moved to .lake/build/lib/lean and the checker's
# --search-path handling changed — the old invocation failed with 'Could not
# resolve module: .lake/build/lib' on every run, and the 'error'-token grep
# saw nothing ("!! ERRORS DETECTED (0)" with exit 1). Run under `lake env`
# so LEAN_PATH carries the real search paths (project + deps).
#
# s803: bounded. `-k 30` because a 48 GB checker does not always die on TERM.
#
# The pidfile is written under the lock and is INFORMATIONAL ONLY — it names
# the holder for the "IN PROGRESS" message. Liveness is the lock, never this.
echo $$ > "$PID_FILE"
trap 'rm -f "$PID_FILE"' EXIT
REPLAY_COMMAND=(lake env "$CHECKER_BIN" "--num-workers=$ENVCHECK_WORKERS" PhysProof)
if [ "$CHECKER_MODE" = bundled ]; then
    # Bundled leanchecker ignores unknown flags, including --num-workers. Its
    # namespace mode launches a task for every module. Invoke the bundled
    # replayFromImports function across ENVCHECK_WORKERS strided workers
    # through the small adapter.
    BUNDLED_REPLAY_PY=$(cat <<'PY'
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys

checker, lean, helper, input_fingerprint, workers_str, timeout_str = sys.argv[1:]
workers = int(workers_str)
timeout_seconds = int(timeout_str)
toolchain_lib = Path(lean).resolve().parent.parent / "lib/lean"
checker_libraries = {}
for name in ["LeanChecker", "Lean/Replay"]:
    path = toolchain_lib / (name + ".olean")
    checker_libraries[name] = {"path": str(path.resolve()),
                               "sha256": hashlib.sha256(path.read_bytes()).hexdigest()}
# Lean normally puts LEAN_PATH before its built-in library. Keep every bundled
# helper import ahead of project/dependency paths, including during elaboration
# of the adapter, before its own runtime identity checks can execute.
helper_env = {**os.environ,
              "LEAN_PATH": os.pathsep.join([str(toolchain_lib), os.environ.get("LEAN_PATH", "")]),
              "PHYSPROOF_ENVCHECK_TOOLCHAIN_LIB": str(toolchain_lib),
              "PHYSPROOF_ENVCHECK_WORKERS": str(workers)}
root = Path(".lake/build/lib/lean").resolve()
paths = [root / "PhysProof.olean", *sorted((root / "PhysProof").rglob("*.olean"))]
if not paths[0].is_file():
    raise SystemExit("error: missing compiled root module PhysProof")
modules = {str(p.relative_to(root)).removesuffix(".olean").replace(os.sep, "."): p
           for p in paths}
for source in [Path("PhysProof.lean"), *Path("PhysProof").rglob("*.lean")]:
    module = str(source).removesuffix(".lean").replace(os.sep, ".")
    if module not in modules:
        raise SystemExit(f"error: missing compiled project module {module}; build before replay")
    if source.exists() and source.stat().st_mtime_ns > modules[module].stat().st_mtime_ns:
        raise SystemExit(f"error: source newer than compiled module {module}; build before replay")
# Vendored modules (shared source-root list). Lake compiles only those in the
# import closure, so a vendored source without an artifact is skipped; one that
# IS imported but missing fails the import check below. Artifacts without a
# source (left over from a deleted file) are not replayed.
import importlib.util
_spec = importlib.util.spec_from_file_location("_lean_sources", Path(helper).resolve().parent / "_lean_sources.py")
_lean_sources = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_lean_sources)
cwd = Path.cwd().resolve()
vendored_modules = []
for source in _lean_sources.vendored_sources(cwd):
    module = _lean_sources.module_name(cwd, source)
    artifact = root.joinpath(*module.split(".")).with_suffix(".olean")
    if not artifact.is_file():
        continue
    if source.stat().st_mtime_ns > artifact.stat().st_mtime_ns:
        raise SystemExit(f"error: source newer than compiled vendored module {module}; build before replay")
    modules[module] = artifact
    vendored_modules.append(module)
vendored_modules.sort()
module_list = Path(".lake/envcheck-modules.txt")
module_list_text = "".join(name + "\n" for name in sorted(modules))
module_list.write_text(module_list_text)
module_list_hash = hashlib.sha256(module_list_text.encode()).hexdigest()
def invoke_helper(action):
    if module_list.read_text() != module_list_text:
        raise SystemExit("error: replay module list changed before helper invocation")
    result = subprocess.run([lean, "--json", helper], text=True, capture_output=True,
                            env={**helper_env, "PHYSPROOF_ENVCHECK_ACTION": action,
                                 "PHYSPROOF_ENVCHECK_MODULE_LIST": str(module_list.resolve())})
    if module_list.read_text() != module_list_text:
        raise SystemExit("error: replay module list changed during helper invocation")
    if result.returncode:
        print(f"error: bundled {action} helper failed (exit {result.returncode})")
        print(result.stdout, end="")
        print(result.stderr, end="", file=sys.stderr)
        raise SystemExit(result.returncode)
    rows = []
    for line in result.stdout.splitlines():
        envelope = json.loads(line)
        if envelope.get("severity") != "information":
            raise SystemExit("error: unexpected Lean helper diagnostic: " + line)
        rows.extend(json.loads(data) for data in envelope["data"].splitlines())
    return rows
headers = invoke_helper("headers")
graph = {}
all_imports = {}
module_parts = {}
for row in headers:
    name = row["module"]
    if name not in modules or name in graph or Path(row["path"]).resolve() != modules[name]:
        raise SystemExit(f"error: duplicate, unknown or shadowed module header: {name}")
    is_module = row.get("is_module")
    if type(is_module) is not bool:
        raise SystemExit(f"error: missing module-system flag for {name}")
    expected_parts = [modules[name]]
    if is_module:
        expected_parts += [Path(str(modules[name]) + suffix) for suffix in [".server", ".private"]]
    parts = row.get("parts")
    if not isinstance(parts, list) or not all(isinstance(path, str) for path in parts):
        raise SystemExit(f"error: invalid module parts for {name}")
    if [Path(path).resolve() for path in parts] != expected_parts or not all(path.is_file() for path in expected_parts):
        raise SystemExit(f"error: incomplete or mismatched module parts for {name}")
    module_parts[name] = {"is_module": is_module, "parts": [str(path) for path in expected_parts]}
    imports = row["imports"]
    if not isinstance(imports, list) or not all(isinstance(i, str) for i in imports):
        raise SystemExit(f"error: invalid imports for {name}")
    missing = [i for i in imports if _lean_sources.classify_module(i) is not None and i not in modules]
    if missing:
        raise SystemExit(f"error: missing project import artifacts: {missing}")
    graph[name] = set(imports) & modules.keys()
    all_imports[name] = imports
if graph.keys() != modules.keys():
    raise SystemExit("error: compiled header census did not cover every project artifact")
receipt = {"schema_version": 1, "mode": "bundled-project-module-replay",
           "fingerprint_algorithm": "envcheck-fingerprint-v5-bundled-complete-parts",
           "input_fingerprint": input_fingerprint, "modules": sorted(modules),
           "module_list_sha256": module_list_hash, "actions": ["headers", "replay"],
           "covered_module_count": len(modules), "compiled_imports": all_imports,
           "vendored_modules": vendored_modules,
           "project_module_count": len(modules) - len(vendored_modules),
           "module_parts": module_parts, "checker_libraries": checker_libraries,
           "completed_modules": [], "completed": False, "workers": workers,
           "timeout_seconds": timeout_seconds,
           "checker_path": str(Path(checker).resolve()),
           "checker_sha256": hashlib.sha256(Path(checker).read_bytes()).hexdigest(),
           "checker_entrypoint": "LeanChecker.replayFromImports",
           "adapter_path": str(Path(helper).resolve()),
           "adapter_sha256": hashlib.sha256(Path(helper).read_bytes()).hexdigest(),
           "claim": "Safe non-partial project and compiled vendored declarations replayed against trusted imported environments; "
                    "unsafe/partial constants skipped; project/native axioms permitted; "
                    "not strict multi-kernel certification"}
receipt_path = Path(".lake/envcheck-coverage.json")
def save():
    receipt_path.write_text(json.dumps(receipt, indent=2) + "\n")
save()
print(f"Coverage: {len(modules)} modules selected for project replay "
      f"({len(modules) - len(vendored_modules)} project + {len(vendored_modules)} vendored; {workers} worker(s))", flush=True)
replayed = invoke_helper("replay")
if replayed != [{"replayed": name} for name in sorted(modules)]:
    raise SystemExit("error: replay acknowledgements did not match the exact module census")
receipt["completed_modules"] = sorted(modules)
receipt["completed"] = True
save()
print(f"Completed replay: {len(modules)} modules covered; imports trusted", flush=True)
PY
)
    REPLAY_COMMAND=(lake env python3 -c "$BUNDLED_REPLAY_PY" "$CHECKER_BIN" "$LEAN_BIN" "$SCRIPT_DIR/EnvcheckCoverage.lean" "$FP" "$ENVCHECK_WORKERS" "$ENVCHECK_TIMEOUT")
fi
HEAVY_GUARD="$SCRIPT_DIR/heavy-job-guard.sh"
if [ -f "$HEAVY_GUARD" ] && { [ -n "${PHYSPROOF_HEAVY_RECEIPT:-}" ] || { [ "${PHYSPROOF_SKIP_HEAVY_GUARD:-}" != "1" ] && [ "${PHYSPROOF_HEAVY_JOB_HELD:-}" != "1" ]; }; }; then
    GUARD_RECEIPT_ARGS=()
    if [ -n "${PHYSPROOF_HEAVY_RECEIPT:-}" ]; then
        GUARD_RECEIPT_ARGS=(--receipt "$PHYSPROOF_HEAVY_RECEIPT")
    fi
    REPLAY_OUT=$(bash "$HEAVY_GUARD" \
        --task "envcheck:${PHYSPROOF_INVESTIGATION_ID:-replay}" \
        --workers "$ENVCHECK_WORKERS" \
        --timeout "$ENVCHECK_TIMEOUT" \
        --wait-timeout "$WAIT_CAP" \
        "${GUARD_RECEIPT_ARGS[@]}" \
        -- "${REPLAY_COMMAND[@]}" 2>&1) || REPLAY_EXIT=$?
    if [ "$REPLAY_EXIT" -eq 125 ] && grep -q "ERROR: heavy-job lock busy" <<< "$REPLAY_OUT"; then
        BUSY="Environment replay: BUSY — another heavy job held the lock for ${WAIT_CAP}s; NOT verified"
        if $SUMMARY_MODE; then
            echo "$BUSY"
            exit 0
        fi
        echo "  !! $BUSY"
        exit 1
    fi
elif [ "$ENVCHECK_TIMEOUT" != "0" ] && command -v timeout >/dev/null 2>&1; then
    REPLAY_OUT=$(timeout -k 30 "$ENVCHECK_TIMEOUT" "${REPLAY_COMMAND[@]}" 2>&1) || REPLAY_EXIT=$?
else
    REPLAY_OUT=$("${REPLAY_COMMAND[@]}" 2>&1) || REPLAY_EXIT=$?
fi

# A timeout is NOT a result. Report it as unverified, cache nothing, and let
# the next run start over — reporting CLEAN here would be a false all-clear on
# the project's deepest gate, and reporting "N ERRORS" would be a false alarm.
if [ "$REPLAY_EXIT" -eq 124 ] || [ "$REPLAY_EXIT" -eq 137 ]; then
    TIMEOUT_VERDICT="Environment replay: TIMEOUT after ${ENVCHECK_TIMEOUT}s — NOT verified (raise ENVCHECK_TIMEOUT or run 'make envcheck-force')"
    if $SUMMARY_MODE; then
        echo "$TIMEOUT_VERDICT"
        exit 0
    fi
    echo "============================================================"
    echo "  Environment Replay (lean4checker)"
    echo "============================================================"
    echo ""
    echo "  !! $TIMEOUT_VERDICT"
    echo ""
    exit 1
fi

# ── Did the tree move under the replay? ─────────────────────────────
# FP was sampled BEFORE a run that takes ~6 minutes. If anything rebuilt during
# that window the checker read a mix of two trees, and FP describes neither.
# Measured s804: a `lake build` rewrote PhysProof/Util/AxiomCarriers.olean four
# minutes into a seven-minute replay.
#
# Two consequences, and the second is the one that matters. The cache could
# never hit, so the replay stayed on the critical path this cache exists to
# clear it from. Worse, the verdict was filed under the PRE-replay fingerprint
# while the kernel had actually read something else — so a tree that later
# returned to that state would be handed a CLEAN it never earned, a false
# all-clear on the project's deepest gate.
#
# Same doctrine as TIMEOUT above: a verdict about a moving tree is not a
# result. Report it, say why, cache nothing.
FP_AFTER=$(compute_fingerprint)
TREE_MOVED=false
if [ "$FP" != "$FP_AFTER" ]; then
    TREE_MOVED=true
fi

# Parse results (uncaught exceptions and 'found a problem' lines are errors
# too — the old grep only matched the literal token 'error')
#
# audit 2026-07-28: the COUNT pattern and the DISPLAY pattern below had drifted
# apart — the count used this alternation while the display grepped bare
# 'error'. A lean4checker failure that says "found a problem" / "uncaught
# exception" (the actual shape of a duplicate-declaration failure) therefore
# printed "!! ERRORS DETECTED (2):" followed by NOTHING, and the project's
# deepest gate failed with a blank diagnostic. One pattern, defined once.
REPLAY_ERROR_RE='error|found a problem|uncaught exception'
ERROR_COUNT=$(echo "$REPLAY_OUT" | grep -cE "$REPLAY_ERROR_RE" 2>/dev/null || true)
DECL_COUNT=$(echo "$REPLAY_OUT" | grep -oE '[0-9]+ (declarations|modules)' | head -1 || true)
DECL_COUNT=${DECL_COUNT:-"? declarations"}

if [ "$REPLAY_EXIT" -eq 0 ] && [ "$ERROR_COUNT" -eq 0 ]; then
    if [ "$CHECKER_MODE" = bundled ]; then
        VERDICT="Environment replay: CLEAN ($DECL_COUNT covered; selected safe non-partial project declarations replayed; imports trusted; project/native axioms permitted)"
    else
        VERDICT="Environment replay: CLEAN ($DECL_COUNT verified)"
    fi
elif [ "$REPLAY_EXIT" -ne 0 ]; then
    # Process failure is not a count of rejected declarations. Preserve the
    # actual exit even when the checker produced no recognizable diagnostics.
    VERDICT="Environment replay: FAILED (process exit $REPLAY_EXIT; $ERROR_COUNT diagnosed errors) — NOT verified"
else
    VERDICT="Environment replay: $ERROR_COUNT ERRORS detected (process exit 0)"
fi

# An error count stands on its own — the checker really did reject something,
# and a concurrent build is no reason to soften that. A CLEAN, though, is a
# claim about a whole tree, and it is precisely the claim a moving tree cannot
# support.
if $TREE_MOVED; then
    VERDICT="$VERDICT — artifacts changed mid-replay; NOT a verdict on the current tree"
fi

# Cache the completed verdict against the fingerprint that produced it — only
# when that fingerprint still describes what is on disk.
if ! $TREE_MOVED; then
    {
        echo "$FP"
        date -u '+%Y-%m-%dT%H:%M:%SZ'
        echo "$VERDICT"
    } > "$RESULT_FILE" 2>/dev/null || true
fi

if $SUMMARY_MODE; then
    echo "$VERDICT"
    exit 0
fi

echo "============================================================"
echo "  Environment Replay (lean4checker)"
echo "============================================================"
echo ""

if [ "$REPLAY_EXIT" -eq 0 ] && [ "$ERROR_COUNT" -eq 0 ]; then
    echo "  CLEAN — selected safe non-partial project declarations accepted by Lean's kernel."
    echo "  $DECL_COUNT"
    if [ "$CHECKER_MODE" = bundled ]; then
        echo "  Imported environments remain trusted; project/native axioms are permitted."
        echo "  Upstream replay skips unsafe and partial constants."
        echo "  Coverage receipt: .lake/envcheck-coverage.json (not strict multi-kernel certification)."
    fi
    if $TREE_MOVED; then
        echo ""
        echo "  !! ...but the artifacts changed while the replay was running, so"
        echo "     this is NOT a verdict on the tree currently on disk, and it"
        echo "     was NOT cached. Re-run on a quiet tree: make envcheck-force"
    fi
else
    echo "  !! $VERDICT"
    if [ "$ERROR_COUNT" -gt 0 ]; then
        echo "  !! ERRORS DETECTED ($ERROR_COUNT diagnostic lines):"
    fi
    echo ""
    { echo "$REPLAY_OUT" | grep -E -A2 "$REPLAY_ERROR_RE" | sed 's/^/    /'; } || true
    # Fail loudly rather than silently when the alternation somehow still
    # matches nothing: a count with no text is the failure mode this fix
    # exists to remove, so never let it recur unannounced.
    # Herestring, not a pipe: `grep -q` exits on first match and `echo` can
    # then take SIGPIPE (141), which `set -o pipefail` propagates as pipeline
    # failure even though the match SUCCEEDED. See the long note in
    # dashboard-yaml-lint.sh — that is the bug that made this project's YAML
    # linter nondeterministic, and this guard would have inherited it.
    if ! grep -qE "$REPLAY_ERROR_RE" <<< "$REPLAY_OUT"; then
        echo "    (no matching diagnostic text — raw replay output follows)"
        echo "$REPLAY_OUT" | tail -20 | sed 's/^/    /'
    fi
fi
echo ""
verdict_exit "$VERDICT"
