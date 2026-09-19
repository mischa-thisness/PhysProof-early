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
Lean file `import PhysProof`, walks every constant whose user-facing root namespace
is `PhysProof` (non-internal; private declarations included via
`privateToUserName?` — a bare `getRoot` check would drop all of them, which
is exactly the blind spot the s849 first run measured: 64 unresolved names), runs `Lean.collectAxioms`, and prints one TSV row
per declaration whose closure contains anything beyond the three kernel axioms
(propext, Classical.choice, Quot.sound). Rows carry the declaring module so
Python-side joins can disambiguate short names by file.

Output: `.axiom-closure-census.json`
  { generated, lean_max_mtime, scanned, pure, impure_count,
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

Sibling `.axiom-closure-pure.json` (gitignored): {lean_max_mtime, pure_names}.
Its format is unchanged (names only); genuine-closure-check.py and
build-proof-atlas.py read it.

Cache: keyed on the max mtime of PhysProof/**/*.lean (like .kernel-sorry-db).
A cached census without `module_totals` (written before s905) is a cache miss.
`--force` re-runs. Requires a successful `lake build` (stale oleans → the
`lake env lean` call fails; the script then exits 2 without touching the cache).

Honesty note: `carriers` includes `sorryAx` and any generated
`*._native.native_decide.ax_*` axioms — the two classes docs/AXIOM-LEDGER.md
says fell between the source-level and escape-site censuses. They are
deliberately NOT filtered out here.
"""
from __future__ import annotations

import argparse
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

QUERY = r'''import PhysProof

open Lean in
#eval show Lean.CoreM Unit from do
  let env ← getEnv
  let rows ← IO.mkRef (#[] : Array String)
  let scanned ← IO.mkRef (0 : Nat)
  let pure ← IO.mkRef (0 : Nat)
  env.constants.map₁.forM fun name _info => do
    -- Project-scoped: `PhysProof.*` OR a private name whose user-facing
    -- form is `PhysProof.*` (mangled `_private.<Module>.0.PhysProof.foo`;
    -- `getRoot` alone would silently drop every private declaration).
    let userName := (privateToUserName? name).getD name
    unless userName.getRoot == `PhysProof do return
    if userName.isInternal then return
    scanned.modify (· + 1)
    let axioms ← Lean.collectAxioms name
    let extra := axioms.filter fun a =>
      !(a == ``propext || a == ``Classical.choice || a == ``Quot.sound)
    let modName := match env.getModuleIdxFor? name with
      | some idx => toString (env.header.moduleNames[idx.toNat]!)
      | none => "?"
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
    for root, _dirs, files in os.walk(LEAN_DIR):
        for f in files:
            if f.endswith(".lean"):
                try:
                    m = max(m, os.path.getmtime(os.path.join(root, f)))
                except OSError:
                    pass
    return m


def load_pure():
    try:
        with open(PURE_PATH) as fh:
            return json.load(fh)
    except (OSError, json.JSONDecodeError):
        return None


def load_cache():
    try:
        with open(CENSUS_PATH) as fh:
            return json.load(fh)
    except (OSError, json.JSONDecodeError):
        return None


def run_query(timeout: int):
    with tempfile.NamedTemporaryFile(mode="w", suffix=".lean", delete=False,
                                     dir="/tmp") as f:
        f.write(QUERY)
        tmp = f.name
    try:
        res = subprocess.run(["lake", "env", "lean", tmp], cwd=PROJECT_DIR,
                             capture_output=True, text=True, timeout=timeout)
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
    return {"generated": datetime.now(timezone.utc).isoformat(),
            "lean_max_mtime": lean_max_mtime(),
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


def cache_usable(census, cur_mtime: float) -> bool:
    """A cached census is reused only when it measured THIS tree and carries
    module_totals. One written before s905 lacks the key and is a cache miss."""
    return (census is not None
            and abs(census.get("lean_max_mtime", -1) - cur_mtime) < 1e-6
            and "module_totals" in census)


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
    if cache_usable(stale, 5.0):
        fails.append("(h6) a cached census without module_totals was reused")
    if not cache_usable(dict(stale, module_totals={}), 5.0):
        fails.append("(h7) a current census with module_totals was not reused")
    if cache_usable(dict(stale, module_totals={}), 6.0):
        fails.append("(h8) a census of a different tree was reused")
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
    ap.add_argument("--timeout", type=int, default=900)
    ap.add_argument("--self-test", action="store_true",
                    help="two-sided control against the live tree: (a) every "
                         "name in .kernel-sorry-db poisoned_full is a sorryAx "
                         "carrier here; (b) a known assert_pure_kernel anchor "
                         "(PhysProof.it_from_bit) is pure; (c) a known-impure "
                         "anchor (yang_mills_existence_and_mass_gap carries "
                         "compact_simple_classification per docs/AXIOM-LEDGER.md) "
                         "is impure with that axiom; (d) module_totals sum to "
                         "pure and scanned, and each module's impure count "
                         "matches its impure records; (h) hermetic parser / "
                         "invariant / cache-rule fixtures. Exit 1 on any failure.")
    args = ap.parse_args()

    census = None if args.force else load_cache()
    cur = lean_max_mtime()
    if cache_usable(census, cur):
        src = "cached"
    else:
        census = run_query(args.timeout)
        if census is None:
            return 2
        pure_names = census.pop("_pure_names", [])
        with open(PURE_PATH, "w") as fh:
            json.dump({"lean_max_mtime": census["lean_max_mtime"],
                       "pure_names": pure_names}, fh)
        with open(CENSUS_PATH, "w") as fh:
            json.dump(census, fh, indent=1)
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
              f"module_totals over {len(mt)} modules sum to pure "
              f"{census['pure']} and scanned {census['scanned']}; "
              f"hermetic fixtures h1-h10 pass")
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
