#!/bin/bash
# Refresh source-derived dashboard inputs before a state/atlas snapshot is made.
# Usage: bash scripts/refresh-dashboard-metrics.sh /absolute/path/universe.json
# No credentials, network requests, or Lean builds. The caller owns the output.
# (The axiom census may run its read-only `lake env lean` query on a cache
# miss; it never builds, and refuses an unbuilt or building tree.)
#
# s920 (META/s920-header-freshness/DESIGN.md §1.4): this is the single
# regeneration funnel. Every write of a KV key the dashboard header reads goes
# through scripts/push-dashboard.sh, which calls this helper unconditionally;
# deploy-dashboard.sh calls it again before the atlas. So every store the
# header reads is regenerated here, in dependency order, before anything is
# shipped. tests/push-dashboard-prerequisites.py pins the order and the
# fail-closed stops; check-dashboard-freshness.py re-derives each header stat
# independently of this file after every publish.
set -euo pipefail

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
    echo "Usage: refresh-dashboard-metrics.sh OUTPUT_UNIVERSE_JSON [--if-needed] [--force|--force-refresh]"
    (return 0 2>/dev/null) && return 0 || exit 0
fi
if [ "$#" -lt 1 ] || [ -z "$1" ] || [[ "$1" == -* ]]; then
    echo "Usage: refresh-dashboard-metrics.sh OUTPUT_UNIVERSE_JSON [--if-needed] [--force|--force-refresh]" >&2
    exit 2
fi
METRICS_OUTPUT="$1"
IF_NEEDED=0
FORCE_REFRESH=0
for _arg in "${@:2}"; do
    case "$_arg" in
        --if-needed) IF_NEEDED=1 ;;
        --force|--force-refresh) FORCE_REFRESH=1 ;;
        *)
            echo "Usage: refresh-dashboard-metrics.sh OUTPUT_UNIVERSE_JSON [--if-needed] [--force|--force-refresh]" >&2
            exit 2
            ;;
    esac
done
if [ "${FORCE_METRICS_REFRESH:-0}" = "1" ]; then
    FORCE_REFRESH=1
fi
case "$METRICS_OUTPUT" in
    /*) ;;
    *) METRICS_OUTPUT="$PWD/$METRICS_OUTPUT" ;;
esac
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# Content-addressed refresh receipt (.git/physproof-metrics-refresh.receipt).
# Uses `command python3` (and subprocess git inside Python) so shell-function
# probes in tests/push-dashboard-prerequisites.py and check-dashboard-freshness.py
# continue to observe the exact 26-step producer sequence.
refresh_receipt_op() {
    command python3 - "$1" "$METRICS_OUTPUT" <<'RECEIPT_PY'
import datetime
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

mode = sys.argv[1]
metrics_out = Path(sys.argv[2])

WATCHED = [
    "PhysProof",
    "PhysProof.lean",
    "scripts",
    "data",
    "docs",
    "JOURNAL",
    "heartbeats.md",
    "ROADMAP.md",
    ".session-number",
    "tests/honesty-fraud-corpus",
    "lakefile.toml",
    "lakefile.lean",
    "lean-toolchain",
    "lake-manifest.json",
]

# Root registries, honesty/census stores, and build stamps (including gitignored
# files omitted by `git status` / `git ls-files`). Hashed directly from disk.
EXPLICIT_FILES = [
    ".refuted-axioms.json",
    ".conditional-form-allowlist.json",
    ".axiom-closure-census.json",
    ".axiom-closure-pure.json",
    ".degenerate-statements.json",
    ".inhabitation-only.json",
    ".refused-escapes.json",
    ".compiler-trust-registry.json",
    ".nolint-registry",
    ".signature-registry",
    ".sorry-db",
    ".kernel-sorry-db",
    ".contagion-db",
    ".proposals.json",
    ".roads.json",
    ".emission-compliance.json",
    ".retrospective.json",
    ".lake-build-stamp",
    ".build-clean-stamp",
    ".last-build-output.exit",
    ".envcheck-result",
    ".publication-receipt.json",
    ".state/publication-receipt.json",
    ".state/build-receipts/index.json",
    ".lake/envcheck-coverage.json",
]

REQUIRED_STORES = [
    ".sorry-db",
    ".proof-kind-summary.json",
    ".trust-weighted.json",
    ".effort-summary.json",
    ".rigor-suite.json",
    ".honesty-self-test.json",
    ".progress-observatory.json",
    ".session-continuity.json",
]


def is_ignored_telemetry(rel: str) -> bool:
    if rel == "JOURNAL/activity.log" or rel.startswith("JOURNAL/activity.log."):
        return True
    if "/__pycache__/" in f"/{rel}" or rel.endswith((".pyc", ".pyo")):
        return True
    return False


def git_bytes(*args: str) -> tuple[int, bytes]:
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    env["GIT_OPTIONAL_LOCKS"] = "0"
    try:
        r = subprocess.run(["git", *args], env=env, capture_output=True, timeout=30)
        return r.returncode, r.stdout
    except Exception:
        return 1, b""


def hash_disk_path(p: Path) -> str | None:
    try:
        if p.is_symlink():
            raw = os.readlink(p).encode("utf-8", errors="surrogateescape")
            return "symlink:" + hashlib.sha256(raw).hexdigest()
        if not p.is_file():
            return None
        with p.open("rb") as fh:
            return "sha256:" + hashlib.file_digest(fh, "sha256").hexdigest()
    except (OSError, ValueError):
        return None


rc, gd_raw = git_bytes("rev-parse", "--git-dir")
if rc != 0:
    raise SystemExit(1 if mode == "check" else 0)
git_dir = Path(gd_raw.decode("utf-8", errors="replace").strip())
if not git_dir.is_dir():
    raise SystemExit(1 if mode == "check" else 0)
receipt_path = git_dir / "physproof-metrics-refresh.receipt"


def compute_digests() -> tuple[str, str, str, bool]:
    rc_h, h_raw = git_bytes("rev-parse", "HEAD")
    head = h_raw.decode("utf-8", errors="replace").strip() if rc_h == 0 else "UNBORN"

    rc_s, st_raw = git_bytes("status", "--porcelain", "-z", "-uall", "--", *WATCHED)
    if rc_s != 0:
        raise RuntimeError("git status failed")

    tokens = st_raw.split(b"\0")
    status_records: list[tuple[str, str]] = []
    candidate_paths: set[str] = set()
    idx = 0
    while idx < len(tokens):
        tok = tokens[idx]
        idx += 1
        if not tok:
            continue
        xy = tok[:2].decode("latin1")
        rel = tok[3:].decode("utf-8", errors="surrogateescape")
        if xy[0] in ("R", "C") and idx < len(tokens):
            orig = tokens[idx].decode("utf-8", errors="surrogateescape")
            idx += 1
            if not is_ignored_telemetry(orig):
                status_records.append((xy + ":from", orig))
        if is_ignored_telemetry(rel):
            continue
        status_records.append((xy, rel))
        candidate_paths.add(rel)

    # Discover all tracked and untracked non-ignored paths under WATCHED, then
    # hash actual working-tree bytes directly from disk (never trusting cached
    # `git ls-files -s` index OIDs over working-tree disk bytes).
    rc_ls, ls_raw = git_bytes(
        "ls-files", "-z", "--cached", "--others", "--exclude-standard", "--", *WATCHED
    )
    if rc_ls != 0:
        raise RuntimeError("git ls-files failed")
    for entry in ls_raw.split(b"\0"):
        if not entry:
            continue
        rel = entry.decode("utf-8", errors="surrogateescape")
        if not is_ignored_telemetry(rel):
            candidate_paths.add(rel)

    effective: dict[str, str] = {}
    for rel in sorted(candidate_paths):
        digest_val = hash_disk_path(Path(rel))
        if digest_val is not None:
            effective[rel] = digest_val

    # Hash explicit root/gitignored registries, stores, and stamps (recording
    # MISSING so creating or deleting any of them invalidates the receipt).
    for rel in EXPLICIT_FILES:
        digest_val = hash_disk_path(Path(rel))
        effective[f"explicit:{rel}"] = digest_val if digest_val is not None else "MISSING"

    # Hash META/*/publication-receipt.json and .state/build-receipts/**/* if present.
    meta_dir = Path("META")
    if meta_dir.is_dir():
        for p in sorted(meta_dir.glob("*/publication-receipt.json")):
            dv = hash_disk_path(p)
            if dv is not None:
                effective[f"pub:{p.as_posix()}"] = dv
    br_dir = Path(".state/build-receipts")
    if br_dir.is_dir():
        for p in sorted(br_dir.rglob("*")):
            if p.is_file() or p.is_symlink():
                dv = hash_disk_path(p)
                if dv is not None:
                    effective[f"build_receipt:{p.as_posix()}"] = dv

    # Hash Lean build state (.olean, .ilean, .trace under .lake/build/lib/lean/PhysProof*).
    lean_lib = Path(".lake/build/lib/lean")
    if lean_lib.is_dir():
        lean_artifacts: list[Path] = []
        for ext in ("olean", "ilean", "trace"):
            root_art = lean_lib / f"PhysProof.{ext}"
            if root_art.exists() or root_art.is_symlink():
                lean_artifacts.append(root_art)
            pkg_dir = lean_lib / "PhysProof"
            if pkg_dir.is_dir():
                lean_artifacts.extend(pkg_dir.rglob(f"*.{ext}"))
        for p in sorted(lean_artifacts, key=lambda x: x.as_posix()):
            dv = hash_disk_path(p)
            if dv is not None:
                effective[f"lean_build:{p.as_posix()}"] = dv

    content_hasher = hashlib.sha256()
    for key in sorted(effective):
        content_hasher.update(f"{key}:{effective[key]}\0".encode("utf-8", errors="surrogateescape"))
    content_hex = content_hasher.hexdigest()

    state_hasher = hashlib.sha256()
    state_hasher.update(f"head:{head}\n".encode("utf-8"))
    for xy, rel in sorted(status_records):
        state_hasher.update(f"status:{xy}:{rel}\0".encode("utf-8", errors="surrogateescape"))
    state_hasher.update(f"content:{content_hex}\n".encode("utf-8"))

    # Also check git status on tracked root files outside WATCHED (e.g. .refuted-axioms.json)
    rc_sr, sr_raw = git_bytes(
        "status", "--porcelain", "-z", "-uno", "--",
        *[f for f in EXPLICIT_FILES if not f.startswith(".lake/") and not f.startswith(".state/")]
    )
    extra_dirty = bool(sr_raw.strip(b"\0")) if rc_sr == 0 else False
    is_dirty = bool(status_records) or extra_dirty
    return head, state_hasher.hexdigest(), content_hex, is_dirty


def atomic_write_json(target: Path, payload: dict) -> None:
    target.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp_name = tempfile.mkstemp(dir=str(target.parent), prefix=target.name + ".", suffix=".tmp")
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as fh:
            json.dump(payload, fh, indent=2, sort_keys=True)
            fh.write("\n")
        os.replace(tmp_name, target)
    except Exception:
        try:
            os.unlink(tmp_name)
        except OSError:
            pass
        raise


try:
    head, digest, content_digest, is_dirty = compute_digests()
except Exception:
    raise SystemExit(1 if mode == "check" else 0)

if mode == "check":
    if not receipt_path.is_file():
        raise SystemExit(1)
    try:
        rec = json.loads(receipt_path.read_text(encoding="utf-8"))
    except Exception:
        raise SystemExit(1)
    if not isinstance(rec, dict) or rec.get("schema_version") != 1:
        raise SystemExit(1)
    universe = rec.get("universe_metrics")
    if not isinstance(universe, dict):
        raise SystemExit(1)
    for store in REQUIRED_STORES:
        if not Path(store).is_file():
            raise SystemExit(1)
    if Path("heartbeats.md").is_file() and not Path("heartbeats.json").is_file():
        raise SystemExit(1)

    exact_hit = rec.get("digest") == digest
    post_commit_hit = (
        bool(rec.get("dirty"))
        and not is_dirty
        and head != "UNBORN"
        and rec.get("content_digest") == content_digest
    )
    if not (exact_hit or post_commit_hit):
        raise SystemExit(1)

    out_universe = dict(universe)
    prov = out_universe.get("provenance")
    if isinstance(prov, dict) and head != "UNBORN":
        prov = dict(prov)
        prov["source_revision"] = head
        out_universe["provenance"] = prov
    atomic_write_json(metrics_out, out_universe)

    if post_commit_hit:
        updated = dict(rec)
        updated["head"] = head
        updated["digest"] = digest
        updated["dirty"] = False
        updated["universe_metrics"] = out_universe
        try:
            atomic_write_json(receipt_path, updated)
        except Exception:
            pass
    raise SystemExit(0)

elif mode == "write":
    if not metrics_out.is_file():
        raise SystemExit(0)
    try:
        universe = json.loads(metrics_out.read_text(encoding="utf-8"))
    except Exception:
        raise SystemExit(0)
    if not isinstance(universe, dict):
        raise SystemExit(0)
    payload = {
        "schema_version": 1,
        "generated_at": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        "head": head,
        "digest": digest,
        "content_digest": content_digest,
        "dirty": is_dirty,
        "universe_metrics": universe,
    }
    try:
        atomic_write_json(receipt_path, payload)
    except Exception:
        pass
    raise SystemExit(0)
RECEIPT_PY
}

if [ "$IF_NEEDED" -eq 1 ] && [ "$FORCE_REFRESH" -eq 0 ]; then
    if refresh_receipt_op check; then
        (return 0 2>/dev/null) && return 0 || exit 0
    fi
fi

# Every step is fail-closed (`|| exit $?`, explicit so it holds even when the
# helper is sourced from a conditional context in a fixture), with exactly two
# disclosed exceptions, steps 2 and 17.

# 1. Scanner: .sorry-db.
bash scripts/sorry-scan.sh || exit $?

# 2. Kernel axiom census (R1). Exit 0: the census describes this tree (cached
#    or freshly measured). Exit 4: this tree cannot be measured (a .lean newer
#    than its .ilean, .lake-build.lock held, or the Lean query failed). That is
#    tolerated on purpose: make end never builds, so failing closed would block
#    every close-out push after an unbuilt edit. Step 7 then records
#    census_current=false and the header says "(census stale)". Anything else
#    stops the refresh.
census_rc=0
python3 scripts/axiom-closure-census.py --publish-mode > /dev/null || census_rc=$?
if [ "$census_rc" -eq 4 ]; then
    echo "WARN: axiom census not re-measured (tree unbuilt, building, or query failed);" \
         "sorry_transitive/warrant_empty use the last census and are published as census_current=false" >&2
elif [ "$census_rc" -ne 0 ]; then
    exit "$census_rc"
fi

# 3-7. Classification must follow the scanner, the census and every detector:
#      raw scanner done counts are not the published headline.
python3 scripts/detect-conditional-form.py --summary || exit $?
python3 scripts/detect-axiom-discharge.py --summary || exit $?
python3 scripts/detect-exfalso-vacuous.py --summary || exit $?
python3 scripts/detect-conclusion-defeq-axiom.py --summary || exit $?
python3 scripts/classify-proof-kind.py --summary || exit $?
python3 scripts/effort-check.py --write-json .effort-summary.json || exit $?
python3 scripts/export-module-import-graph.py || exit $?
python3 scripts/extract-experiment-benchmark.py || exit $?
python3 scripts/axiom-stratification.py || exit $?
# 12. Pillar verdicts read .sorry-db (1) and the stratification (11); the
#     producer refuses to overwrite its store on a degenerate input (R3).
python3 scripts/pillar-progress.py > /dev/null || exit $?
python3 scripts/compute-trust-weighted.py --summary || exit $?
# Hand-authored PLAIN blocks and outline detector marks must see the same source
# and reports as the atlas that the deployment builds after this helper returns.
python3 scripts/scan-references.py || exit $?
python3 scripts/signature-registry.py --summary || exit $?
# 16. Rigor suite (R4): re-runs, in parallel, every one of the nine detectors
#     whose inputs moved (orphan-premise reads .sorry-db statuses, so after 1
#     and 7), then adds them up.
python3 scripts/rigor-summary.py --refresh-stale --summary || exit $?
# 17. Honesty self-test. Exit 1 means the report was written and the verdict
#     is red; a red verdict must still publish. But an uncaught Python
#     exception also exits 1, and the old report would then ship as if it
#     were current. So exit 0 or 1 is accepted only when
#     .honesty-self-test.json parses and carries a `generated` stamp other
#     than the one it had before the call (the script writes the report
#     before it picks its exit code). Any other exit code (2: corpus
#     missing), or exit 0/1 with the report unchanged, missing or half
#     written, stops the refresh. The stamp is read with `command python3`,
#     which bypasses the shell-function probe in
#     tests/push-dashboard-prerequisites.py, so its pinned call list holds.
honesty_stamp() {
    command python3 -c 'import json, sys
try:
    with open(sys.argv[1], encoding="utf-8") as fh:
        d = json.load(fh)
    g = d.get("generated") if isinstance(d, dict) else None
except Exception:
    g = None
print(g if isinstance(g, str) else "")' .honesty-self-test.json
}
hst_before=$(honesty_stamp) || exit $?
hst=0
python3 scripts/test-honesty-detectors.py --quiet || hst=$?
[ "$hst" -le 1 ] || exit "$hst"
hst_after=$(honesty_stamp) || exit $?
if [ -z "$hst_after" ] || [ "$hst_after" = "$hst_before" ]; then
    echo "ERROR: test-honesty-detectors.py exited $hst without writing a complete new" \
         ".honesty-self-test.json (an uncaught exception also exits 1);" \
         "stopping so the old report is not published as current" >&2
    exit 1
fi
python3 scripts/extract-literature.py --quiet || exit $?
python3 scripts/compute-universe-metrics.py --local > "$METRICS_OUTPUT" || exit $?
python3 scripts/build-decl-index.py || exit $?
# 21. Roadmap coverage reads the matrix; ~38 s when its inputs moved, skipped
#     when its input fingerprint is unchanged (R5).
python3 scripts/axiom-dependency-matrix.py --if-stale > /dev/null || exit $?
python3 scripts/build-progress-observatory.py --output .progress-observatory.json || exit $?
python3 scripts/build-session-continuity.py --output .session-continuity.json || exit $?
# 24. Heartbeats (moved here from push-dashboard.sh, now fail-closed): the
#     pill and ROADMAP AUTO-STATE read heartbeats.json.
if [ -f heartbeats.md ]; then
    python3 scripts/extract-heartbeats.py > /dev/null || exit $?
fi
# 25. Emission analytics for the tooltip. --no-backfill: the analytics script
#     otherwise runs `backfill-compliance.py --apply`, which rewrites the
#     published compliance history; that backfill is a gated owner decision
#     (DESIGN §2.8) and must not run on every publish.
python3 scripts/emission-analytics.py --summary --no-backfill > /dev/null || exit $?
# 26. LAST: ROADMAP.md AUTO-STATE markers read the stores above (1, 7, 10, 11,
#     21, 24). ROADMAP.md only: the bare form also rewrites README, CLAUDE.md
#     and docs/*, none of which feeds the header. It writes only when a value
#     changed.
python3 scripts/update-doc-state.py ROADMAP.md || exit $?
refresh_receipt_op write || true
