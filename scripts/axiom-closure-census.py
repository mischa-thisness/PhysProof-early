#!/usr/bin/env python3
"""axiom-closure-census.py — per-declaration `collectAxioms` census (session 849).

The one primitive two honesty questions share, computed ONCE and cached:

  * "which declarations carry axiom A?"  → `carriers` (axiom → decl names),
    the batch/JSON form of the in-Lean `#axiom_carriers` / `#axiom_carrier_census`
    commands (PhysProof/Util/AxiomCarriers.lean), which until s849 existed only
    one axiom at a time inside a Lean file and were never exported — so the
    dashboard's /axiom-simulator "dependents" panel had nothing to read.
  * "which `genuine`-classified declarations have a NON-kernel axiom closure?"
    → consumed by `scripts/genuine-closure-check.py`. `classify-proof-kind.py`
    never calls Lean: its `genuine` bucket is the residual of four SOURCE-PATTERN
    detectors, so a theorem reaching a project axiom three lemmas down is
    `genuine` to it. This census is the kernel-truth side of that join.

Method (same harness as generate-guards.py's kernel-sorry query): a scratch
Lean file `import PhysProof`, walks every constant declared by a module rooted
at `PhysProof` (including global names and extensions of other namespaces;
non-internal, with private names checked via `privateToUserName?`), runs
`Lean.collectAxioms`, and prints one TSV row
per declaration whose closure contains anything beyond the three kernel axioms
(propext, Classical.choice, Quot.sound). Rows carry the declaring module so
Python-side joins can disambiguate short names by file.

Output: `.axiom-closure-census.json`
  { query_scope, generated, lean_max_mtime, scanned, pure, impure_count,
    impure: { "<full.decl.name>": {"module": "...", "axioms": [...]}, ... },
    carriers: { "<axiom full name>": [decl, ...], ... },
    module_totals: { "<module>": {"pure": n, "impure": m}, ... } }

`module_totals` (prop-2026-08-12-014, s905) is the per-module denominator for
warrant-empty contamination fractions (`_warrant_lib.module_contamination`).
The Lean query prints the declaring module on every PURE_NAME row, so the
pure half is attributed by the kernel's own module index, not guessed from a
name. A PURE_NAME row with no module column is NOT attributed to a placeholder
module: it stays uncounted, and the self-test invariant sum(pure) == pure then
fails. That is what makes a dropped module column visible.

Sibling `.axiom-closure-pure.json` (gitignored):
{query_scope, lean_max_mtime, pure_names}. The names remain a flat list;
genuine-closure-check.py and build-proof-atlas.py read it. Both files carry
query_scope = "declaring-module-v1", invalidating older namespace-only scans.

Cache: keyed on the max mtime of PhysProof.lean and PhysProof/**/*.lean
AND on the build it measured (s920, R1 of META/s920-header-freshness/DESIGN.md).
The census content comes from the oleans on disk (`lake env lean` links
against whatever .olean is there and does not fail on a stale one), so a
key over the .lean text alone could stamp a census of pre-edit oleans with
the post-edit key and keep serving it after the next build. A cache hit
therefore also requires the recorded `olean_max_mtime` (the newest
`.lake/build/lib/lean/PhysProof**/*.olean` when the query ran) to equal the
current one; a census written before s920 has no such field and is accepted
only when its `generated` stamp is at or after the newest olean.
A cache hit requires both the census and its pure-name sibling to be current
and internally consistent. A missing or malformed sibling is a cache miss,
as is a census without `module_totals` (written before s905).
`--force` re-runs.

Refusals (the tree cannot be measured; the cache is left untouched): any
`PhysProof.lean` or `PhysProof/**/*.lean` newer than its `.ilean`, or with
no `.ilean` (the build-proof-atlas.py stage-1 test); `.lake-build.lock` held
(a build is rewriting oleans); the Lean query failing or timing out; and the
.lean tree, the oleans or the ileans moving while the query ran. Exit 2 by
default. `--publish-mode` (the dashboard refresh helper) exits 4 on every
refusal or query failure, and also when a cached census exists but the
ileans are stale (the cached census then does not describe this source
tree). Exit 0 in publish mode means `census_status()["current"]`, the same
predicate classify-proof-kind.py records as `census_current`.

Honesty note: `carriers` includes `sorryAx` and any generated
`*._native.native_decide.ax_*` axioms — the two classes docs/AXIOM-LEDGER.md
says fell between the source-level and escape-site censuses. They are
deliberately NOT filtered out here.
"""
from __future__ import annotations

import argparse
import fcntl
import json
import os
import re
import subprocess
import sys
import tempfile
from datetime import datetime, timezone

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
CENSUS_PATH = os.path.join(PROJECT_DIR, ".axiom-closure-census.json")
# The pure-kernel name list (~15k names, ~700 KB) lives in a separate,
# gitignored sibling so the tracked census stays small; consumers that need
# to distinguish "pure" from "name not found" read both.
PURE_PATH = os.path.join(PROJECT_DIR, ".axiom-closure-pure.json")
KERNEL_THREE = {"propext", "Classical.choice", "Quot.sound"}
QUERY_SCOPE = "declaring-module-v1"
# Build outputs the census is measured from (s920 R1).
ILEAN_ROOT = os.path.join(PROJECT_DIR, ".lake", "build", "lib", "lean")
ROOT_MODULE = os.path.join(PROJECT_DIR, "PhysProof.lean")
BUILD_LOCK = os.path.join(PROJECT_DIR, ".lake-build.lock")
REFUSED_EXIT = 2          # default mode: refusal / query failure
PUBLISH_REFUSED_EXIT = 4  # --publish-mode: "this tree cannot be measured"
PUBLISH_TIMEOUT = 600     # --publish-mode default query bound (DESIGN §5.2)

QUERY = r'''import PhysProof

open Lean in
#eval show Lean.CoreM Unit from do
  let env ← getEnv
  let rows ← IO.mkRef (#[] : Array String)
  let scanned ← IO.mkRef (0 : Nat)
  let pure ← IO.mkRef (0 : Nat)
  env.constants.map₁.forM fun name _info => do
    -- Scope by provenance: project modules also declare global theorems
    -- and extend namespaces owned by Mathlib.
    let modName := match env.getModuleIdxFor? name with
      | some idx => env.header.moduleNames[idx.toNat]!
      | none => Name.anonymous
    unless modName.getRoot == `PhysProof do return
    -- Keep private declarations while excluding generated internal names.
    let userName := (privateToUserName? name).getD name
    if userName.isInternal then return
    scanned.modify (· + 1)
    let axioms ← Lean.collectAxioms name
    let extra := axioms.filter fun a =>
      !(a == ``propext || a == ``Classical.choice || a == ``Quot.sound)
    if extra.isEmpty then
      pure.modify (· + 1)
      rows.modify (·.push s!"PURE_NAME\t{name}\t{modName}")
    else
      let axs := ",".intercalate (extra.toList.map toString)
      rows.modify (·.push s!"{name}\t{modName}\t{axs}")
  IO.println "CENSUS_START"
  IO.println s!"SCANNED\t{← scanned.get}"
  IO.println s!"PURE\t{← pure.get}"
  for r in (← rows.get) do
    IO.println r
  IO.println "CENSUS_END"
'''


def lean_max_mtime() -> float:
    m = 0.0
    try:
        m = os.path.getmtime(ROOT_MODULE)
    except OSError:
        pass
    for root, _dirs, files in os.walk(LEAN_DIR):
        for f in files:
            if f.endswith(".lean"):
                try:
                    m = max(m, os.path.getmtime(os.path.join(root, f)))
                except OSError:
                    pass
    return m


def olean_max_mtime() -> float:
    """Newest mtime over the project's own oleans (PhysProof.olean and
    PhysProof/**/*.olean under ILEAN_ROOT). 0.0 when nothing is built."""
    m = 0.0
    try:
        m = os.path.getmtime(os.path.join(ILEAN_ROOT, "PhysProof.olean"))
    except OSError:
        pass
    for root, _dirs, files in os.walk(os.path.join(ILEAN_ROOT, "PhysProof")):
        for f in files:
            if f.endswith(".olean"):
                try:
                    m = max(m, os.path.getmtime(os.path.join(root, f)))
                except OSError:
                    pass
    return m


def ilean_freshness():
    """(stale, missing): project .lean files newer than their .ilean, and
    those with no .ilean at all. The same test as build-proof-atlas.py's
    stage 1 (:376-392), plus the root module PhysProof.lean, whose import
    list decides which modules the census's `import PhysProof` sees."""
    stale, missing = [], []
    sources = [ROOT_MODULE] if os.path.isfile(ROOT_MODULE) else []
    for root, _dirs, files in os.walk(LEAN_DIR):
        sources.extend(os.path.join(root, f) for f in files if f.endswith(".lean"))
    for src in sorted(sources):
        rel = os.path.relpath(src, PROJECT_DIR)
        ilean = os.path.join(ILEAN_ROOT, rel[:-5] + ".ilean")
        try:
            im = os.path.getmtime(ilean)
        except OSError:
            missing.append(rel)
            continue
        try:
            if im < os.path.getmtime(src):
                stale.append(rel)
        except OSError:
            pass
    return stale, missing


def build_lock_held() -> bool:
    """True when another process holds `.lake-build.lock` (lake-build.sh's
    exclusive flock). A missing lock file means no build: it is not created
    here, and a held probe is released at once (never held across a query,
    which would make a concurrent lake-build.sh wait or exit 75)."""
    if not os.path.exists(BUILD_LOCK):
        return False
    try:
        fd = os.open(BUILD_LOCK, os.O_RDONLY)
    except OSError:
        return False
    try:
        fcntl.flock(fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        return True
    except OSError:
        return False
    else:
        fcntl.flock(fd, fcntl.LOCK_UN)
        return False
    finally:
        os.close(fd)


def _iso_epoch(value):
    try:
        dt = datetime.fromisoformat(str(value).replace("Z", "+00:00"))
    except (TypeError, ValueError):
        return None
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)
    return dt.timestamp()


def olean_current(census, olean_mtime: float) -> bool:
    """Whether the census was measured from the oleans now on disk."""
    if not isinstance(census, dict):
        return False
    rec = census.get("olean_max_mtime")
    if type(rec) in (int, float):
        try:
            return abs(rec - olean_mtime) < 1e-6
        except (TypeError, OverflowError):
            return False
    # Pre-s920 census: no recorded olean key; the design's rule applies.
    gen = _iso_epoch(census.get("generated"))
    return gen is not None and gen >= olean_mtime


def load_pure():
    try:
        with open(PURE_PATH) as fh:
            return json.load(fh)
    except (OSError, json.JSONDecodeError):
        return None


def _atomic_write_json(path, obj, **dump_kw) -> None:
    """Write `obj` as JSON to `path` through a temporary file in the same
    directory and `os.replace`, keeping the old file's permission bits (a
    new file gets the umask default, as a plain `open("w")` would)."""
    path = os.fspath(path)
    directory = os.path.dirname(os.path.abspath(path))
    try:
        mode = os.stat(path).st_mode & 0o7777
    except OSError:
        umask = os.umask(0)
        os.umask(umask)
        mode = 0o666 & ~umask
    fd, tmp = tempfile.mkstemp(prefix="." + os.path.basename(path) + ".",
                               suffix=".tmp", dir=directory)
    try:
        with os.fdopen(fd, "w") as fh:
            json.dump(obj, fh, **dump_kw)
        os.chmod(tmp, mode)
        os.replace(tmp, path)
    except BaseException:
        try:
            os.unlink(tmp)
        except OSError:
            pass
        raise


def load_cache():
    try:
        with open(CENSUS_PATH) as fh:
            return json.load(fh)
    except (OSError, json.JSONDecodeError):
        return None


def run_query(timeout: int, key: float | None = None):
    """Run the Lean query. `key` is the .lean max mtime sampled BEFORE the
    query (main() passes it), so an edit landing mid-query cannot stamp the
    pre-edit measurement with the post-edit key; main() then re-checks."""
    with tempfile.NamedTemporaryFile(mode="w", suffix=".lean", delete=False,
                                     dir="/tmp") as f:
        f.write(QUERY)
        tmp = f.name
    try:
        res = subprocess.run(["lake", "env", "lean", tmp], cwd=PROJECT_DIR,
                             capture_output=True, text=True, timeout=timeout)
    except subprocess.TimeoutExpired:
        sys.stderr.write(f"axiom-closure-census: Lean query timed out after "
                         f"{timeout} s\n")
        return None
    except OSError as exc:
        sys.stderr.write(f"axiom-closure-census: Lean query could not start: {exc}\n")
        return None
    finally:
        try:
            os.unlink(tmp)
        except OSError:
            pass
    if res.returncode != 0 or "CENSUS_START" not in res.stdout:
        sys.stderr.write("axiom-closure-census: Lean query failed "
                         "(stale build / missing .olean?)\n")
        sys.stderr.write((res.stderr or "")[:800] + "\n")
        return None
    return {"query_scope": QUERY_SCOPE,
            "generated": datetime.now(timezone.utc).isoformat(),
            "lean_max_mtime": lean_max_mtime() if key is None else key,
            **parse_query_output(res.stdout)}


def parse_query_output(stdout: str) -> dict:
    """The census body from the Lean query's stdout. It is a pure function, so
    the self-test drives it with synthetic output."""
    scanned = pure = 0
    impure = {}
    pure_names = []
    pure_by_module: dict[str, int] = {}
    inside = False
    for line in stdout.splitlines():
        if line.startswith("CENSUS_START"):
            inside = True
            continue
        if line.startswith("CENSUS_END"):
            break
        if not inside or not line.strip():
            continue
        parts = line.rstrip("\n").split("\t")
        if parts[0] == "SCANNED":
            scanned = int(parts[1])
        elif parts[0] == "PURE":
            pure = int(parts[1])
        elif parts[0] == "PURE_NAME":
            pure_names.append(parts[1])
            # No module column → not attributed (see the module docstring).
            if len(parts) >= 3 and parts[2]:
                pure_by_module[parts[2]] = pure_by_module.get(parts[2], 0) + 1
        elif len(parts) == 3:
            name, mod, axs = parts
            impure[name] = {"module": mod,
                            "axioms": sorted(a for a in axs.split(",") if a)}
    carriers: dict[str, list[str]] = {}
    for name, rec in impure.items():
        for a in rec["axioms"]:
            carriers.setdefault(a, []).append(name)
    for a in carriers:
        carriers[a].sort()
    module_totals: dict[str, dict[str, int]] = {
        m: {"pure": n, "impure": 0} for m, n in pure_by_module.items()}
    for rec in impure.values():
        module_totals.setdefault(rec["module"], {"pure": 0, "impure": 0})
        module_totals[rec["module"]]["impure"] += 1
    return {
        "scanned": scanned,
        "pure": pure,
        "impure_count": len(impure),
        "_pure_names": sorted(pure_names),
        "impure": dict(sorted(impure.items())),
        "carriers": dict(sorted(carriers.items(),
                                key=lambda kv: (-len(kv[1]), kv[0]))),
        "module_totals": dict(sorted(module_totals.items())),
    }


def module_totals_violations(census: dict) -> list:
    """Sum invariants tying module_totals to the census's own totals. Empty
    means consistent. A dropped or misattributed module column breaks one."""
    mt = census.get("module_totals")
    if not isinstance(mt, dict):
        return ["module_totals missing"]
    fails = []
    sum_pure = sum(int(v.get("pure", 0)) for v in mt.values())
    sum_impure = sum(int(v.get("impure", 0)) for v in mt.values())
    if sum_pure != census.get("pure"):
        fails.append(f"sum(module pure) {sum_pure} != pure {census.get('pure')}")
    if sum_pure + sum_impure != census.get("scanned"):
        fails.append(f"sum(module pure+impure) {sum_pure + sum_impure} != "
                     f"scanned {census.get('scanned')}")
    records: dict[str, int] = {}
    for rec in (census.get("impure") or {}).values():
        records[rec.get("module")] = records.get(rec.get("module"), 0) + 1
    bad = sorted(m for m in set(records) | set(mt)
                 if records.get(m, 0) != int((mt.get(m) or {}).get("impure", 0)))
    if bad:
        fails.append(f"{len(bad)} module(s) whose impure count != their impure "
                     f"records: {bad[:5]}")
    return fails


def cache_usable(census, cur_mtime: float, olean_mtime: float | None = None) -> bool:
    """Legacy census freshness check; consumers need cache_pair_usable too.

    Current means: same .lean key AND measured from the oleans now on disk
    (`olean_current`). `olean_mtime` defaults to a fresh olean_max_mtime()."""
    if not isinstance(census, dict) or "module_totals" not in census:
        return False
    stamp = census.get("lean_max_mtime")
    if type(stamp) not in (int, float):
        return False
    try:
        if not abs(stamp - cur_mtime) < 1e-6:
            return False
    except (TypeError, OverflowError):
        return False
    return olean_current(census, olean_max_mtime() if olean_mtime is None else olean_mtime)


def cache_pair_usable(census, pure, cur_mtime: float,
                      olean_mtime: float | None = None) -> bool:
    """Whether both cache files describe a complete census of this tree.

    The pure sibling is gitignored, so a current tracked census alone cannot
    establish which declarations are pure. Reject malformed or inconsistent
    pairs before consumers can turn missing evidence into an uncensused label.
    """
    if not cache_usable(census, cur_mtime, olean_mtime) or not isinstance(pure, dict):
        return False
    if any(c.get("query_scope") != QUERY_SCOPE for c in (census, pure)):
        return False
    if (type(pure.get("lean_max_mtime")) not in (int, float)
            or pure["lean_max_mtime"] != census["lean_max_mtime"]):
        return False

    def valid_name(name):
        return isinstance(name, str) and bool(name.strip())

    def valid_names(names):
        return (isinstance(names, list) and all(valid_name(n) for n in names)
                and len(names) == len(set(names)))

    if any(type(census.get(k)) is not int or census[k] < 0
           for k in ("scanned", "pure", "impure_count")):
        return False
    names = pure.get("pure_names")
    impure = census.get("impure")
    mt = census.get("module_totals")
    carriers = census.get("carriers")
    if (not valid_names(names) or len(names) != census["pure"]
            or not isinstance(impure, dict) or not isinstance(mt, dict)
            or not isinstance(carriers, dict)):
        return False
    if (set(names).intersection(impure)
            or len(impure) != census["impure_count"]
            or census["scanned"] != census["pure"] + census["impure_count"]):
        return False
    expected_carriers: dict[str, set[str]] = {}
    for name, rec in impure.items():
        if (not valid_name(name) or not isinstance(rec, dict)
                or not valid_name(rec.get("module"))
                or not valid_names(rec.get("axioms")) or not rec["axioms"]):
            return False
        for axiom in rec["axioms"]:
            expected_carriers.setdefault(axiom, set()).add(name)
    for module, totals in mt.items():
        if (not valid_name(module) or not isinstance(totals, dict)
                or any(type(totals.get(k)) is not int or totals[k] < 0
                       for k in ("pure", "impure"))):
            return False
    if any(not valid_name(ax) or not valid_names(ns) for ax, ns in carriers.items()):
        return False
    if {ax: set(ns) for ax, ns in carriers.items()} != expected_carriers:
        return False
    return not module_totals_violations(census)


def census_status(census=None, pure=None) -> dict:
    """Whether the census on disk describes THIS source tree and build.

    The single predicate behind `--publish-mode`'s exit 0 and behind
    classify-proof-kind.py's `census_current` (R2), so the header's
    "(census stale)" disclosure and the refresh helper cannot disagree.
    current = complete current pair (same .lean key, measured from the
    oleans now on disk) AND no project .lean newer than its .ilean.
    """
    if census is None:
        census = load_cache()
    if pure is None:
        pure = load_pure()
    stale, missing = ilean_freshness()
    reasons = []
    if stale or missing:
        reasons.append(f"{len(stale)} .lean newer than its .ilean, "
                       f"{len(missing)} without one (first: "
                       f"{(stale + missing)[:3]})")
    if not cache_pair_usable(census, pure, lean_max_mtime()):
        reasons.append("no complete census pair for this .lean tree and its oleans")
    return {"current": not reasons, "reasons": reasons,
            "generated": census.get("generated") if isinstance(census, dict) else None}


def _hermetic_checks() -> list:
    """Synthetic-output fixtures for the parser, the invariants and the cache
    rule. They need no Lean, so each branch is pinned even when the live
    census happens to be consistent."""
    fails = []
    good = ("CENSUS_START\nSCANNED\t4\nPURE\t2\n"
            "PURE_NAME\tPhysProof.a\tPhysProof.M\nPURE_NAME\tPhysProof.b\tPhysProof.N\n"
            "PhysProof.c\tPhysProof.M\tsorryAx\nPhysProof.d\tPhysProof.N\tPhysProof.ax\n"
            "CENSUS_END\n")
    c = parse_query_output(good)
    if c["module_totals"] != {"PhysProof.M": {"pure": 1, "impure": 1},
                              "PhysProof.N": {"pure": 1, "impure": 1}}:
        fails.append(f"(h1) module_totals mis-parsed: {c['module_totals']}")
    if module_totals_violations(c):
        fails.append(f"(h2) consistent fixture reported {module_totals_violations(c)}")
    if c["_pure_names"] != ["PhysProof.a", "PhysProof.b"]:
        fails.append(f"(h3) pure_names must stay names only: {c['_pure_names']}")
    # The drop-module-column shape: PURE_NAME rows without their module.
    dropped = re.sub(r"^(PURE_NAME\t[^\t\n]+)\t[^\n]*$", r"\1", good, flags=re.M)
    if "PURE_NAME\tPhysProof.a\n" not in dropped:
        fails.append("(h4) fixture construction failed to drop the module column")
    elif not module_totals_violations(parse_query_output(dropped)):
        fails.append("(h4) PURE_NAME rows without a module column passed the "
                     "invariants")
    # Sums agree but one impure decl is booked under the wrong module.
    misbooked = dict(c, module_totals={"PhysProof.M": {"pure": 1, "impure": 2},
                                       "PhysProof.N": {"pure": 1, "impure": 0}})
    if not module_totals_violations(misbooked):
        fails.append("(h5) a misattributed impure record passed the invariants")
    stale = {"lean_max_mtime": 5.0, "impure": {}}
    if cache_usable(stale, 5.0, olean_mtime=0.0):
        fails.append("(h6) a cached census without module_totals was reused")
    if not cache_usable(dict(stale, module_totals={}, olean_max_mtime=0.0), 5.0,
                        olean_mtime=0.0):
        fails.append("(h7) a current census with module_totals was not reused")
    if cache_usable(dict(stale, module_totals={}), 6.0, olean_mtime=0.0):
        fails.append("(h8) a census of a different tree was reused")
    # s920 R1: the build the census measured is part of the key.
    built = dict(stale, module_totals={}, olean_max_mtime=7.0)
    if not cache_usable(built, 5.0, olean_mtime=7.0):
        fails.append("(h11) a census of the current build was not reused")
    if cache_usable(built, 5.0, olean_mtime=8.0):
        fails.append("(h12) a census of an earlier build was reused after a rebuild")
    legacy = dict(stale, module_totals={}, generated="1970-01-01T00:00:10+00:00")
    if not cache_usable(legacy, 5.0, olean_mtime=9.0):
        fails.append("(h13) a pre-s920 census generated after the newest olean was refused")
    if cache_usable(legacy, 5.0, olean_mtime=11.0):
        fails.append("(h14) a pre-s920 census older than the newest olean was reused")
    # Each invariant alone: a PURE total that disagrees with its PURE_NAME rows
    # (only sum(pure) == pure sees it), and a SCANNED total that disagrees with
    # the rows (only sum(pure+impure) == scanned sees it).
    if not module_totals_violations(parse_query_output(good.replace("PURE\t2", "PURE\t3"))):
        fails.append("(h9) a PURE total that disagrees with its rows passed")
    if not module_totals_violations(parse_query_output(good.replace("SCANNED\t4", "SCANNED\t5"))):
        fails.append("(h10) a SCANNED total that disagrees with the rows passed")
    return fails


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--force", action="store_true", help="ignore the cache")
    ap.add_argument("--summary", action="store_true",
                    help="print the top carrier counts")
    ap.add_argument("--top", type=int, default=15)
    ap.add_argument("--timeout", type=int, default=None,
                    help="Lean query bound in seconds (default 900; 600 "
                         "with --publish-mode)")
    ap.add_argument("--publish-mode", action="store_true",
                    help="dashboard refresh mode (s920 R1): exit 0 only when "
                         "the census on disk describes this source tree and "
                         "build (cached or freshly measured); exit 4 on every "
                         "refusal or query failure, cache untouched")
    ap.add_argument("--self-test", action="store_true",
                    help="two-sided control against the live tree: (a) every "
                         "name in .kernel-sorry-db poisoned_full is a sorryAx "
                         "carrier here; (b) a known assert_pure_kernel anchor "
                         "(PhysProof.it_from_bit) is pure; (c) a known-impure "
                         "anchor (yang_mills_existence_and_mass_gap carries "
                         "compact_simple_classification per docs/AXIOM-LEDGER.md) "
                         "is impure with that axiom; (d) module_totals sum to "
                         "pure and scanned, and each module's impure count "
                         "matches its impure records; (e) a project theorem "
                         "declared globally (bells_theorem) is censused; "
                         "(h) hermetic parser / "
                         "invariant / cache-rule fixtures. Exit 1 on any failure.")
    args = ap.parse_args()

    publish = args.publish_mode
    refused = PUBLISH_REFUSED_EXIT if publish else REFUSED_EXIT
    timeout = args.timeout if args.timeout is not None else (
        PUBLISH_TIMEOUT if publish else 900)

    def refuse(why: str) -> int:
        sys.stderr.write(f"axiom-closure-census: REFUSED — {why}; the cache "
                         f"is left untouched (exit {refused})\n")
        return refused

    census = None if args.force else load_cache()
    cur = lean_max_mtime()
    olean0 = olean_max_mtime()
    stale, missing = ilean_freshness()
    unbuilt = stale + missing
    pair_ok = cache_pair_usable(census, None if args.force else load_pure(),
                                cur, olean0)
    if pair_ok and not (publish and unbuilt):
        src = "cached"
    else:
        # Measuring needs a still, fully built tree: the query reads oleans.
        if unbuilt:
            return refuse(f"{len(stale)} .lean file(s) newer than their .ilean "
                          f"and {len(missing)} without one, so the oleans do "
                          f"not describe this source tree (first: {unbuilt[:3]}); "
                          f"run scripts/lake-build.sh")
        if build_lock_held():
            return refuse(".lake-build.lock is held: a build is rewriting oleans")
        census = run_query(timeout, key=cur)
        if census is None:
            return refuse("the Lean query failed")
        moved = []
        if lean_max_mtime() != cur:
            moved.append("a .lean file changed")
        if olean_max_mtime() != olean0:
            moved.append("an olean was rewritten")
        if any(ilean_freshness()):
            moved.append("an .ilean went stale")
        if moved:
            return refuse("the tree moved while the query ran (" +
                          ", ".join(moved) + ")")
        census["olean_max_mtime"] = olean0
        pure_names = census.pop("_pure_names", [])
        # Each file is replaced whole (s920 review D5): a reader never sees a
        # half-written file, so a concurrent reader (the publish helper, or
        # a close-out census run) reads either the old census or the new one,
        # never an empty one. The census goes last. A reader that lands
        # between the two replaces gets the old census whole beside the new
        # pure file; the old census's .lean/olean key no longer matches the
        # tree that caused this re-measure, so `census_status` calls it not
        # current for that instant.
        _atomic_write_json(PURE_PATH, {"query_scope": census["query_scope"],
                                       "lean_max_mtime": census["lean_max_mtime"],
                                       "pure_names": pure_names})
        _atomic_write_json(CENSUS_PATH, census, indent=1)
        src = "fresh"

    if args.self_test:
        fails = []
        pure_names = set((load_pure() or {}).get("pure_names", []))
        ksd = None
        try:
            with open(os.path.join(PROJECT_DIR, ".kernel-sorry-db")) as fh:
                ksd = json.load(fh)
        except (OSError, json.JSONDecodeError):
            pass
        sorry_carriers = set(census["carriers"].get("sorryAx", []))
        if ksd is not None:
            missing = sorted(set(ksd.get("poisoned_full", [])) - sorry_carriers)
            if missing:
                fails.append(f"(a) {len(missing)} .kernel-sorry-db poisoned "
                             f"names not sorryAx carriers here: {missing[:5]}")
        else:
            print("  (a) skipped: no .kernel-sorry-db")
        anchor_pure = "PhysProof.it_from_bit"
        if anchor_pure not in pure_names:
            fails.append(f"(b) known-pure anchor {anchor_pure} not in pure set")
        anchor_impure = "PhysProof.yang_mills_existence_and_mass_gap"
        rec = census["impure"].get(anchor_impure)
        if not rec or not any(a.endswith("compact_simple_classification")
                              for a in rec["axioms"]):
            fails.append(f"(c) known-impure anchor {anchor_impure} does not "
                         f"carry compact_simple_classification here")
        # (d) module_totals sum invariants on the LIVE census (s905).
        fails.extend(f"(d) {v}" for v in module_totals_violations(census))
        anchor_global = "bells_theorem"
        if anchor_global not in pure_names and anchor_global not in census["impure"]:
            fails.append(f"(e) global project theorem {anchor_global} not censused")
        # (h) hermetic parser / invariant / cache-rule fixtures.
        fails.extend(_hermetic_checks())
        if fails:
            for f in fails:
                print(f"SELF-TEST FAIL {f}", file=sys.stderr)
            return 1
        mt = census["module_totals"]
        print(f"axiom-closure-census self-test PASS: kernel-sorry-db ⊆ "
              f"sorryAx carriers ({len(sorry_carriers)}); {anchor_pure} pure; "
              f"{anchor_impure} carries compact_simple_classification; "
              f"{anchor_global} censused; "
              f"module_totals over {len(mt)} modules sum to pure "
              f"{census['pure']} and scanned {census['scanned']}; "
              f"hermetic fixtures h1-h14 pass")
        return 0

    if args.summary or True:
        print(f"axiom-closure-census ({src}): scanned {census['scanned']} "
              f"PhysProof declarations — {census['pure']} pure-kernel, "
              f"{census['impure_count']} carry a non-kernel axiom; "
              f"{len(census['carriers'])} distinct axioms in closures")
        print(f"Top {args.top} axioms by carrier count:")
        for i, (ax, names) in enumerate(census["carriers"].items()):
            if i >= args.top:
                break
            print(f"  {len(names):5d}  {ax}")
        print(f"Report: {os.path.relpath(CENSUS_PATH, PROJECT_DIR)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
