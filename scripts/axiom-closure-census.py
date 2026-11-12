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
Lean executable privately imports `PhysProof` and walks every constant attributed to a module
rooted at `PhysProof`: the first module, in import order, whose own constant list
declares it (including global names and extensions of other namespaces;
including private and generated internal constants). A project re-declaration
of a constant first declared upstream is not scanned; its body is checked by the
table cross-check instead. It answers each with Lean's `collectAxioms`
(reproduced over the tables read from module data, so no imported code runs),
and prints one TSV row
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
module: the parser refuses it. Module and declaration totals are checked again
against both sibling payloads before publication.

Sibling `.axiom-closure-pure.json` (gitignored):
{query_scope, lean_max_mtime, pure_names, pure_modules, binding, binding_sha256, census_id}.
The full portable inventory lives in this gitignored sibling. The tracked census
retains its content digest, not local paths or a multi-megabyte inventory.
The names remain a flat list;
genuine-closure-check.py and build-proof-atlas.py read it. Both files carry
query_scope = "declaring-module-v2-all-constants", invalidating older scans.

Validity: a versioned SHA-256 inventory binds the actual project Lean sources,
pins, dependency source and proof artifacts, effective toolchain binaries/libraries,
project proof artifacts, and census instrumentation. The pair shares a content ID.
The Lean query inventories all imported project modules and all their compiled
constants, including private and generated internal names. The imported module set
must equal the complete project source-module set; row/module counts and sibling
records must agree. A missing, malformed, old-schema or partial pair is unverified.
Both cache hits and queries re-inventory inputs before returning; queries refuse a
held build lock or stale/missing ileans. Mtimes are not content identity, but
stale/missing ileans remain a conservative refusal; a timestamp is not provenance.
`--status` is read-only; `--output-dir` supports owned evidence directories.

Root paths, HEAD/tree and executable locations are diagnostics excluded from the
portable digest. Metadata-only commits and exact copies can reuse an observation.
The inventory establishes stable content, NOT source-to-artifact correspondence.
A separate private rebuild receipt and selected external-kernel receipts are
required for release certification. Raw proof-form classifications stay distinct.

Honesty note: `carriers` includes `sorryAx` and any generated
`*._native.native_decide.ax_*` axioms — the two classes docs/AXIOM-LEDGER.md
says fell between the source-level and escape-site censuses. They are
deliberately NOT filtered out here.
"""
from __future__ import annotations

import argparse
import fcntl
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _honesty_binding import (capture_binding, digest_json, expected_modules,
                              pair_id, sha256_file, declaration_evidence, binding_content, binding_digest)

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
CENSUS_PATH = os.path.join(PROJECT_DIR, ".axiom-closure-census.json")
# The pure-kernel name list (~15k names, ~700 KB) lives in a separate,
# gitignored sibling so the tracked census stays small; consumers that need
# to distinguish "pure" from "name not found" read both.
PURE_PATH = os.path.join(PROJECT_DIR, ".axiom-closure-pure.json")
KERNEL_THREE = {"propext", "Classical.choice", "Quot.sound"}
QUERY_SCOPE = "declaring-module-v2-all-constants"
# Build outputs the census is measured from (s920 R1).
ILEAN_ROOT = os.path.join(PROJECT_DIR, ".lake", "build", "lib", "lean")
ROOT_MODULE = os.path.join(PROJECT_DIR, "PhysProof.lean")
BUILD_LOCK = os.path.join(PROJECT_DIR, ".lake-build.lock")
REFUSED_EXIT = 2          # default mode: refusal / query failure
PUBLISH_REFUSED_EXIT = 4  # --publish-mode: "this tree cannot be measured"
PUBLISH_TIMEOUT = 600     # --publish-mode default query bound (DESIGN §5.2)
# Version of the table-free cross-check carried in `table_check`; a census
# without it, or with any disagreement, is not current (leanprover/lean4#15226).
TABLE_CHECK_METHOD = "kernel-reverse-walk-v4"

QUERY = r'''import Lean

open Lean

/-- State of `Lean.CollectAxioms.collect`, which is private to Lean. -/
structure CensusCollect where
  seen   : NameMap (Array Name) := {}
  axioms : NameSet := {}

/-- `Lean.CollectAxioms.collect` as Lean 4.36.0-rc2 writes it, with the same
table lookup, sentinel and edges. It is reproduced because the census must not
load environment extensions (that would run imported `initialize` code), and
`collectAxioms` reads its tables from an extension. -/
partial def censusCollect (env : Environment) (extFind? : Name → Option (Array Name))
    (c : Name) : StateM CensusCollect Unit := do
  if let some axs := extFind? c then
    modify fun s => { s with axioms := axs.foldl (·.insert ·) s.axioms, seen := s.seen.insert c axs }
    return
  let s ← get
  if let some axs := s.seen.find? c then
    modify fun s => { s with axioms := axs.foldl (·.insert ·) s.axioms }
    return
  let savedAxioms := s.axioms
  modify fun s => { s with axioms := {}, seen := s.seen.insert c #[] }
  let collectExpr (e : Expr) : StateM CensusCollect Unit :=
    e.getUsedConstants.forM (censusCollect env extFind?)
  match env.find? c with
  | some (.axiomInfo v)  =>
      modify fun s => { s with axioms := s.axioms.insert c }
      collectExpr v.type
  | some (.defnInfo v)   => collectExpr v.type *> collectExpr v.value
  | some (.thmInfo v)    => collectExpr v.type *> collectExpr v.value
  | some (.opaqueInfo v) => collectExpr v.type *> collectExpr v.value
  | some (.quotInfo _)   => pure ()
  | some (.ctorInfo v)   => collectExpr v.type
  | some (.recInfo v)    => collectExpr v.type
  | some (.inductInfo v) => collectExpr v.type *> v.ctors.forM (censusCollect env extFind?)
  | none                 => pure ()
  let result := (← get).axioms.toArray.qsort Name.lt
  modify fun s => { s with seen := s.seen.insert c result,
                           axioms := result.foldl (·.insert ·) savedAxioms }

unsafe def main : IO Unit := do
  Lean.initSearchPath (← Lean.findSysroot)
  -- No imported code runs in this process: initializers stay disabled and
  -- environment extensions are not loaded. A project `initialize` could
  -- otherwise rewrite this output before a row is printed (adversarial review,
  -- 2026-11-09). `collectAxioms` reads only the export tables, which the
  -- import keeps either way.
  let env ← importModules #[{module := `PhysProof}] {}
    (trustLevel := 1024) (loadExts := false) (level := .private)
  let upstream : List Name := [`Init, `Std, `Lean, `Mathlib, `Batteries, `Aesop, `Qq,
    `ProofWidgets, `Plausible, `ImportGraph, `LeanSearchClient, `Cli, `Lake]
  -- Attribute each constant to the first module, in import order, whose own
  -- constant list declares it. `getModuleIdxFor?` also answers for
  -- compiler-internal names (`_redArg`, `_boxed`, ...) that an earlier module
  -- registered, so a project declaration given such a name was attributed to
  -- that module and never scanned (adversarial review, 2026-11-09). A constant
  -- also declared outside the upstream roots is never treated as upstream.
  let mut declModMut : Std.HashMap Name Nat := {}
  let mut outsideMut : NameSet := {}
  -- Every module that declares a name (realized lemmas can be declared by
  -- several); used to check that each module's table speaks only for its own.
  let mut declaredInMut : Std.HashMap Name (Array Nat) := {}
  for i in [0:env.header.moduleData.size] do
    let up := upstream.contains env.header.moduleNames[i]!.getRoot
    for n in env.header.moduleData[i]!.constNames do
      unless declModMut.contains n do declModMut := declModMut.insert n i
      unless up do outsideMut := outsideMut.insert n
      declaredInMut := declaredInMut.alter n fun | some a => some (a.push i) | none => some #[i]
  let declMod := declModMut
  let declaredOutside := outsideMut
  let declaredIn := declaredInMut
  -- The per-module axiom tables `collectAxioms` reads, taken from the module
  -- data, and Lean's lookup into them (`ExportedAxiomsState.find?`): the module
  -- `getModuleIdxFor?` names, then a binary search of its sorted table. A module
  -- outside the upstream roots that declares constants but carries no table
  -- would make the comparison below compare the walk with itself; it is counted.
  -- Lean keeps the LAST record of an extension when a module carries several
  -- (`setImportedEntries`), so the census reads the last too, and refuses a
  -- module that carries more than one, or whose table speaks for a name the
  -- module does not declare (third adversarial review, 2026-11-09: a build-time
  -- `#eval` can push a second record). A module with no record counts only if
  -- it declares a non-private constant; an all-private module exports nothing.
  let isAxiomTable : Name → Bool := fun n =>
    n.toString == "_private.Lean.Util.CollectAxioms.0.Lean.exportedAxiomsExt"
  let mut tblMut : Array (Array (Name × Array Name)) := #[]
  let mut tablesMissing := 0
  let mut duplicateTables := 0
  let mut foreignEntries := 0
  for i in [0:env.header.moduleData.size] do
    let d := env.header.moduleData[i]!
    let records := d.entries.filter (isAxiomTable ·.1)
    if records.size > 1 then duplicateTables := duplicateTables + 1
    match records.back? with
    | some (_, es) =>
      let table : Array (Name × Array Name) := unsafeCast es
      for (n, _) in table do
        unless (declaredIn.getD n #[]).contains i do foreignEntries := foreignEntries + 1
      tblMut := tblMut.push table
    | none =>
      tblMut := tblMut.push #[]
      if d.constNames.any (fun n => !isPrivateName n) && !upstream.contains env.header.moduleNames[i]!.getRoot then
        tablesMissing := tablesMissing + 1
  let tbls := tblMut
  let extFind? : Name → Option (Array Name) := fun c =>
    match env.getModuleIdxFor? c with
    | some idx =>
      if h : idx.toNat < tbls.size then
        (tbls[idx.toNat].binSearch (c, #[]) (fun a b => Name.quickLt a.1 b.1)).map (·.2)
      else none
    | none => none
  let privateEnv := env.setExporting false
  let modOf : Name → Name := fun n => match declMod.get? n with
    | some i => env.header.moduleNames[i]!
    | none => Name.anonymous
  let rows ← IO.mkRef (#[] : Array String)
  -- A name whose printed form holds a tab, newline or carriage return could
  -- split a row or forge one (a «…» identifier may hold any of them), so it is
  -- never printed. It is counted instead, and any count refuses the census.
  -- The banned set is every character Python's str.splitlines() breaks on,
  -- plus the comma that separates axiom lists.
  let printable : Name → Bool := fun n =>
    !(n.toString.any fun c => c.val < 0x20 || c.val == 0x7f || c.val == 0x85 ||
      c.val == 0x2028 || c.val == 0x2029 || c == ',')
  let unprintable ← IO.mkRef (0 : Nat)
  let scanned ← IO.mkRef (0 : Nat)
  let pure ← IO.mkRef (0 : Nat)
  let tables ← IO.mkRef ({} : Std.HashMap Name (Array Name))
  for modName in env.header.moduleNames do
    if modName.getRoot == `PhysProof then
      if printable modName then rows.modify (·.push s!"MODULE\t{modName}")
      else unprintable.modify (· + 1)
  let unattributed ← IO.mkRef (0 : Nat)
  env.constants.map₁.forM fun name _info => do
    -- Scope by provenance: project modules also declare global theorems
    -- and extend namespaces owned by Mathlib.
    unless declMod.contains name do unattributed.modify (· + 1)
    let modName := modOf name
    unless modName.getRoot == `PhysProof do return
    -- Include private and generated internal constants: coverage is compiled,
    -- not a source-name heuristic.
    scanned.modify (· + 1)
    -- Exactly what `collectAxioms name` returns: a fresh state per declaration.
    let axioms := ((censusCollect privateEnv extFind? name).run {}).2.seen.find? name |>.getD #[]
    -- Unsafe axioms (`lcProof`, reached through `unsafeCast`) are left out on
    -- both sides: only unsafe declarations reach them, and the walk does not
    -- seed them (third adversarial review, 2026-11-09: a false alarm).
    let isUnsafeAxiom (a : Name) : Bool := (privateEnv.find? a).any (·.isUnsafe)
    let extra := axioms.filter fun a =>
      !(a == ``propext || a == ``Classical.choice || a == ``Quot.sound) && !isUnsafeAxiom a
    tables.modify (·.insert name extra)
    unless printable name && printable modName && extra.all printable do
      unprintable.modify (· + 1)
      return
    if extra.isEmpty then
      pure.modify (· + 1)
      rows.modify (·.push s!"PURE_NAME\t{name}\t{modName}")
    else
      let axs := ",".intercalate (extra.toList.map toString)
      rows.modify (·.push s!"{name}\t{modName}\t{axs}")
  -- Table-free cross-check (leanprover/lean4#15226). Since v4.30 `collectAxioms`
  -- answers imported constants from per-module tables written at export time,
  -- and a cycle sentinel between an inductive and its constructors can leave
  -- an inductive's entry without its constructors' axioms; every importer then
  -- under-reports. Re-derive each scanned constant's non-standard closure from
  -- the kernel constants alone, with the edges of `CollectAxioms.collect`, by
  -- reverse reachability from each non-standard axiom. Upstream libraries are
  -- left out of the graph, which is sound only while nothing non-standard can
  -- sit inside them, so three things are checked instead of walked: an
  -- upstream axiom other than the standard three and `sorryAx` (foreign), an
  -- upstream constant that uses `sorryAx` itself, and an upstream-rooted
  -- module that imports a module outside the upstream roots. The last catches
  -- a project file compiled under an upstream root name, which would
  -- otherwise be trusted unseen.
  let mut breach : Array Name := #[]
  for i in [0:env.header.moduleNames.size] do
    let m := env.header.moduleNames[i]!
    if upstream.contains m.getRoot then
      for imp in env.header.moduleData[i]!.imports do
        unless upstream.contains imp.module.getRoot do
          unless breach.contains m do breach := breach.push m
  let refsSorry (e : Expr) : Bool := (e.find? (·.isConstOf ``sorryAx)).isSome
  let refsSorryCI (ci : ConstantInfo) : Bool := match ci with
    | .defnInfo v => refsSorry v.type || refsSorry v.value
    | .thmInfo v => refsSorry v.type || refsSorry v.value
    | .opaqueInfo v => refsSorry v.type || refsSorry v.value
    | _ => refsSorry ci.type
  let isStandard (n : Name) : Bool := n == ``propext || n == ``Classical.choice || n == ``Quot.sound
  -- The upstream checks read what each upstream-rooted module itself declares,
  -- not the merged view: a project copy of an upstream name must not switch
  -- them off (third adversarial review, 2026-11-09).
  let mut foreign : Array Name := #[]
  let mut upSorry : Array Name := #[]
  for i in [0:env.header.moduleData.size] do
    unless upstream.contains env.header.moduleNames[i]!.getRoot do continue
    for ci in env.header.moduleData[i]!.constants do
      let n := ci.name
      if ci.isUnsafe || n == ``sorryAx then continue
      if ci matches .axiomInfo _ then
        unless isStandard n || foreign.contains n do foreign := foreign.push n
      else if refsSorryCI ci then
        unless upSorry.contains n do upSorry := upSorry.push n
  let mut rev : Std.HashMap Name (Array Name) := {}
  let mut seeds : Array Name := #[``sorryAx]
  let mut nodes := 0
  for (n, ci) in env.constants.map₁.toList do
    let root := (modOf n).getRoot
    if upstream.contains root && !declaredOutside.contains n then continue
    nodes := nodes + 1
    if ci matches .axiomInfo _ && !isStandard n && !ci.isUnsafe then
      seeds := seeds.push n
    let deps := match ci with
      | .axiomInfo v => v.type.getUsedConstants
      | .defnInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
      | .thmInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
      | .opaqueInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
      | .quotInfo _ => #[]
      | .ctorInfo v => v.type.getUsedConstants
      | .recInfo v => v.type.getUsedConstants
      | .inductInfo v => v.type.getUsedConstants ++ v.ctors.toArray
    for d in deps do
      rev := rev.alter d fun | some a => some (a.push n) | none => some #[n]
  let mut walked : Std.HashMap Name (Array Name) := {}
  for s in seeds do
    let mut seen : NameSet := NameSet.empty.insert s
    let mut todo : Array Name := #[s]
    while !todo.isEmpty do
      let c := todo.back!
      todo := todo.pop
      for p in rev.getD c #[] do
        unless seen.contains p do
          seen := seen.insert p
          todo := todo.push p
    for c in seen do
      walked := walked.alter c fun | some a => some (a.push s) | none => some #[s]
  let mut compared := 0
  let mut printedMismatches := 0
  for (name, tbl) in (← tables.get).toList do
    compared := compared + 1
    let w := walked.getD name #[]
    let missing := w.filter fun a => !tbl.contains a
    let surplus := tbl.filter fun a => !w.contains a
    unless missing.isEmpty && surplus.isEmpty do
      let csv (xs : Array Name) := ",".intercalate (xs.toList.map toString)
      if printable name && missing.all printable && surplus.all printable then
        rows.modify (·.push s!"TABLE_MISMATCH\t{name}\t{csv missing}\t{csv surplus}")
        printedMismatches := printedMismatches + 1
      else unprintable.modify (· + 1)
  -- A project module's own copy of a constant that the environment attributes
  -- to another module (Lean accepts a re-declaration it subsumes) is not
  -- scanned. Its own body is checked here instead: it must reach no
  -- non-standard axiom (third adversarial review, 2026-11-09: a `sorry` proof
  -- under a Mathlib theorem's name was neither scanned nor checked).
  let seedSet := seeds.foldl (·.insert ·) ({} : NameSet)
  let mut redeclared : Array Name := #[]
  for i in [0:env.header.moduleData.size] do
    unless env.header.moduleNames[i]!.getRoot == `PhysProof do continue
    for ci in env.header.moduleData[i]!.constants do
      -- Attributed to this module, or to another project module (a realized
      -- lemma declared by several): scanned there.
      if let some j := declMod.get? ci.name then
        if j == i || env.header.moduleNames[j]!.getRoot == `PhysProof then continue
      -- Attributed outside the project. If the environment holds this very
      -- body, it is a walk node (declared outside the upstream roots) and its
      -- walked closure says whether it is impure; otherwise its own body is
      -- checked, dependency by dependency.
      let same := match ci, env.find? ci.name with
        | .thmInfo a, some (.thmInfo b) => a.type == b.type && a.value == b.value
        | .defnInfo a, some (.defnInfo b) => a.type == b.type && a.value == b.value
        | .opaqueInfo a, some (.opaqueInfo b) => a.type == b.type && a.value == b.value
        | a, some b => a.type == b.type && a.isAxiom == b.isAxiom
        | _, none => false
      if same then
        unless (walked.getD ci.name #[]).isEmpty || redeclared.contains ci.name do
          redeclared := redeclared.push ci.name
        continue
      let deps := match ci with
        | .axiomInfo v => #[ci.name] ++ v.type.getUsedConstants
        | .defnInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
        | .thmInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
        | .opaqueInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
        | .inductInfo v => v.type.getUsedConstants ++ v.ctors.toArray
        | _ => ci.type.getUsedConstants
      let impure := deps.any fun d =>
        (seedSet.contains d && !isStandard d) || !(walked.getD d #[]).isEmpty ||
          foreign.contains d || upSorry.contains d
      if impure && !redeclared.contains ci.name then redeclared := redeclared.push ci.name
  -- Each list prints only its printable names; the rest join the count.
  let mut csvs : Array String := #[]
  for xs in [foreign, upSorry, breach, redeclared] do
    unprintable.modify (· + (xs.filter (!printable ·)).size)
    csvs := csvs.push (",".intercalate ((xs.filter printable).toList.map toString))
  rows.modify (·.push s!"TABLE_CHECK\t{nodes}\t{seeds.size}\t{compared}\t{csvs[0]!}\t{csvs[1]!}\t{csvs[2]!}\t{← unprintable.get}\t{← unattributed.get}\t{printedMismatches}\t{tablesMissing}\t{duplicateTables}\t{foreignEntries}\t{csvs[3]!}")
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


def ilean_freshness(root=None):
    """(stale, missing): project .lean files newer than their .ilean, and
    those with no .ilean at all. The same test as build-proof-atlas.py's
    stage 1 (:376-392), plus the root module PhysProof.lean, whose import
    list decides which modules the census's `import PhysProof` sees."""
    project = PROJECT_DIR if root is None else os.fspath(root)
    lean_dir = LEAN_DIR if root is None else os.path.join(project, "PhysProof")
    root_module = ROOT_MODULE if root is None else os.path.join(project, "PhysProof.lean")
    ilean_root = ILEAN_ROOT if root is None else os.path.join(project, ".lake/build/lib/lean")
    stale, missing = [], []
    sources = [root_module] if os.path.isfile(root_module) else []
    for directory, _dirs, files in os.walk(lean_dir):
        sources.extend(os.path.join(directory, f) for f in files if f.endswith(".lean"))
    for src in sorted(sources):
        rel = os.path.relpath(src, project)
        ilean = os.path.join(ilean_root, rel[:-5] + ".ilean")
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


def build_lock_held(path=None) -> bool:
    """True when another process holds `.lake-build.lock` (lake-build.sh's
    exclusive flock). A missing lock file means no build: it is not created
    here, and a held probe is released at once (never held across a query,
    which would make a concurrent lake-build.sh wait or exit 75)."""
    path = BUILD_LOCK if path is None else path
    if not os.path.exists(path):
        return False
    try:
        fd = os.open(path, os.O_RDONLY)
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


def run_query(timeout: int, key: float | None = None, project_dir: str | None = None):
    """Run the Lean query. `key` is the .lean max mtime sampled BEFORE the
    query (main() passes it), so an edit landing mid-query cannot stamp the
    pre-edit measurement with the post-edit key; main() then re-checks.
    `project_dir` lets a fixture package (compiled-honesty-check.py) run the
    identical query against its own build."""
    with tempfile.NamedTemporaryFile(mode="w", suffix=".lean", delete=False,
                                     dir="/tmp") as f:
        f.write(QUERY)
        tmp = f.name
    try:
        res = subprocess.run(["lake", "env", "lean", "--run", tmp], cwd=project_dir or PROJECT_DIR,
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
        sys.stderr.write(((res.stderr or "") + "\n" + (res.stdout or ""))[:2400] + "\n")
        return None
    try:
        parsed = parse_query_output(res.stdout)
    except (ValueError, IndexError) as exc:
        sys.stderr.write(f"axiom-closure-census: malformed query output: {exc}\n")
        return None
    return {"query_scope": QUERY_SCOPE,
            "generated": datetime.now(timezone.utc).isoformat(),
            "lean_max_mtime": lean_max_mtime() if key is None else key,
            **parsed}


def parse_query_output(stdout: str) -> dict:
    """The census body from the Lean query's stdout. It is a pure function, so
    the self-test drives it with synthetic output."""
    scanned = pure = 0
    impure = {}
    pure_names = []
    pure_by_module: dict[str, int] = {}
    pure_modules = {}
    modules = []
    seen_names = set()
    inside = ended = False
    headers = set()
    table_check = None
    mismatches = []
    # The query writes only "\n" between rows, and its names cannot hold any
    # other line break, so split on "\n" alone; exactly one block, nothing after.
    if stdout.count("CENSUS_START") != 1 or stdout.count("CENSUS_END") != 1:
        raise ValueError("query output must hold exactly one census block")
    lines = stdout.split("\n")
    for index, line in enumerate(lines):
        if line == "CENSUS_START":
            if inside:
                raise ValueError("duplicate query start")
            inside = True
            continue
        if line == "CENSUS_END":
            if any(rest.strip() for rest in lines[index + 1:]):
                raise ValueError("output after the census block")
            ended = True
            break
        if not inside or not line.strip():
            continue
        parts = line.rstrip("\n").split("\t")
        if parts[0] in ("SCANNED", "PURE"):
            if parts[0] in headers or len(parts) != 2:
                raise ValueError("duplicate/malformed query count")
            headers.add(parts[0])
            if parts[0] == "SCANNED":
                scanned = int(parts[1])
            else:
                pure = int(parts[1])
        elif parts[0] == "MODULE":
            if len(parts) != 2 or parts[1] in modules:
                raise ValueError("duplicate/malformed query module")
            modules.append(parts[1])
        elif parts[0] == "TABLE_CHECK":
            if table_check is not None or len(parts) != 14:
                raise ValueError("duplicate/malformed axiom-table check")
            csv = lambda field: sorted(a for a in field.split(",") if a)
            table_check = {"method": TABLE_CHECK_METHOD, "nodes": int(parts[1]),
                           "seeds": int(parts[2]), "compared": int(parts[3]),
                           "foreign_axioms": csv(parts[4]),
                           "upstream_sorry": csv(parts[5]),
                           "upstream_imports_outside": csv(parts[6]),
                           "unprintable_names": int(parts[7]),
                           "unattributed_constants": int(parts[8]),
                           "printed_mismatches": int(parts[9]),
                           "modules_without_axiom_table": int(parts[10]),
                           "duplicate_axiom_tables": int(parts[11]),
                           "foreign_table_entries": int(parts[12]),
                           "redeclared_impure": csv(parts[13])}
        elif parts[0] == "TABLE_MISMATCH":
            if len(parts) != 4 or not parts[1] or parts[1] in {m["name"] for m in mismatches}:
                raise ValueError("duplicate/malformed axiom-table mismatch")
            mismatches.append({"name": parts[1],
                               "missing": sorted(a for a in parts[2].split(",") if a),
                               "surplus": sorted(a for a in parts[3].split(",") if a)})
        elif parts[0] == "PURE_NAME":
            if len(parts) != 3 or not parts[2] or parts[1] in seen_names:
                raise ValueError("duplicate/malformed pure declaration")
            seen_names.add(parts[1])
            pure_names.append(parts[1])
            pure_modules[parts[1]] = parts[2]
            # No module column → not attributed (see the module docstring).
            if len(parts) >= 3 and parts[2]:
                pure_by_module[parts[2]] = pure_by_module.get(parts[2], 0) + 1
        elif len(parts) == 3:
            name, mod, axs = parts
            if name in seen_names:
                raise ValueError("duplicate declaration")
            seen_names.add(name)
            impure[name] = {"module": mod,
                            "axioms": sorted(a for a in axs.split(",") if a)}
        else:
            raise ValueError("unrecognized query row")
    if not ended or headers != {"SCANNED", "PURE"}:
        raise ValueError("incomplete query output")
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
    if table_check is None:
        raise ValueError("query output lacks the axiom-table cross-check")
    if table_check.pop("printed_mismatches") != len(mismatches):
        raise ValueError("axiom-table mismatch rows do not match their printed count")
    table_check["mismatches"] = sorted(mismatches, key=lambda m: m["name"])
    return {
        "table_check": table_check,
        "scanned": scanned,
        "pure": pure,
        "impure_count": len(impure),
        "_pure_names": sorted(pure_names),
        "_pure_modules": dict(sorted(pure_modules.items())),
        "coverage": {"query_scope": QUERY_SCOPE, "modules": sorted(modules),
                     "declarations": scanned, "complete": False},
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


def table_check_reasons(census) -> list[str]:
    """Why the table-free cross-check does not vouch for this census.

    Empty means every scanned declaration's non-standard axioms, as read from
    Lean's stored tables, matched a walk of the kernel constants. A missing or
    partial check is unknown, not clean. A disagreement means a build-time
    `assert_pure_kernel` in an importing module may have passed wrongly."""
    check = census.get("table_check") if isinstance(census, dict) else None
    if not isinstance(check, dict) or check.get("method") != TABLE_CHECK_METHOD:
        return ["axiom-table cross-check missing (census predates it or the query omitted it)"]
    reasons = []
    mismatches = check.get("mismatches")
    if (type(check.get("compared")) is not int or check.get("compared") != census.get("scanned")
            or type(check.get("nodes")) is not int or check["nodes"] < check["compared"]
            or type(check.get("seeds")) is not int or check["seeds"] < 1
            or not isinstance(mismatches, list)):
        reasons.append("axiom-table cross-check incomplete")
    if check.get("foreign_axioms"):
        reasons.append("axiom-table cross-check cannot see upstream axioms "
                       f"{check['foreign_axioms'][:3]}")
    if any(not isinstance(check.get(k), list) or not all(isinstance(a, str) and a for a in check[k])
           for k in ("foreign_axioms", "upstream_sorry", "upstream_imports_outside", "redeclared_impure")):
        reasons.append("axiom-table cross-check incomplete (an upstream list is missing or malformed)")
    for key, what in (("duplicate_axiom_tables", "module(s) carry more than one axiom-table record, "
                       "and Lean reads only the last"),
                      ("foreign_table_entries", "axiom-table entr(y/ies) speak for a name the module "
                       "does not declare")):
        if type(check.get(key)) is not int or check[key] != 0:
            reasons.append(f"{check.get(key)} {what}")
    if check.get("redeclared_impure"):
        reasons.append("project modules re-declare constants the environment attributes elsewhere, "
                       "and their own bodies reach a non-standard axiom: "
                       f"{check['redeclared_impure'][:3]}")
    if (type(check.get("modules_without_axiom_table")) is not int
            or check["modules_without_axiom_table"] != 0):
        reasons.append(f"{check.get('modules_without_axiom_table')} non-upstream module(s) carry no "
                       "axiom table, so the cross-check would compare the walk with itself")
    if type(check.get("unattributed_constants")) is not int or check["unattributed_constants"] != 0:
        reasons.append(f"{check.get('unattributed_constants')} imported constant(s) are declared by no "
                       "module's constant list, so their provenance is unknown")
    if check.get("upstream_sorry"):
        reasons.append("axiom-table cross-check does not walk upstream libraries, and these "
                       f"upstream constants use sorryAx: {check['upstream_sorry'][:3]}")
    if check.get("upstream_imports_outside"):
        reasons.append("axiom-table cross-check trusts upstream-rooted modules unseen, and these "
                       "import modules outside the upstream roots: "
                       f"{check['upstream_imports_outside'][:3]}")
    if type(check.get("unprintable_names")) is not int or check["unprintable_names"] != 0:
        reasons.append(f"{check.get('unprintable_names')} name(s) hold a line break, a control "
                       "character or a comma and were not printed, so the query rows cannot be trusted")
    if isinstance(mismatches, list) and mismatches:
        names = [m.get("name") for m in mismatches if isinstance(m, dict)]
        reasons.append(f"Lean's axiom tables disagree with a kernel walk for {len(mismatches)} "
                       f"declaration(s), so a guard may have passed wrongly "
                       f"(leanprover/lean4#15226): {names[:3]}")
    return reasons


def content_pair_reasons(census, pure, binding) -> list[str]:
    """Strict content and compiled-coverage contract; old mtime caches fail closed."""
    reasons = []
    if not isinstance(census, dict) or not isinstance(pure, dict):
        return ["missing or malformed census/pure sibling"]
    # A census from the query always carries `table_check` (the parser refuses
    # output without it), and the binding pins this script's bytes, so a census
    # written before the check existed already fails on its instrument binding.
    if "table_check" in census:
        reasons.extend(table_check_reasons(census))
    try:
        if not binding.get("complete"):
            reasons.extend(binding.get("errors") or ["incomplete input inventory"])
        recorded = pure.get("binding", census.get("binding"))
        if (not isinstance(recorded, dict) or binding_content(recorded) != binding_content(binding)
                or census.get("binding_sha256") != binding_digest(binding)
                or pure.get("binding_sha256") != census.get("binding_sha256")):
            reasons.append("source/pins/dependencies/toolchain/artifact content binding differs or is absent")
        # The legacy check is retained for defensive schema/sum checks only.
        # Its mtime arguments come from the pair, not the current filesystem.
        if not cache_pair_usable(census, pure, census.get("lean_max_mtime"),
                                 census.get("olean_max_mtime")):
            reasons.append("invalid or inconsistent census/pure payload")
        if (not census.get("census_id") or census.get("census_id") != pure.get("census_id")
                or census.get("census_id") != pair_id(census, pure)):
            reasons.append("census sibling content ID mismatch")
        coverage = census.get("coverage", {})
        modules = expected_modules(binding)
        if (coverage.get("complete") is not True
                or coverage.get("query_scope") != QUERY_SCOPE
                or coverage.get("modules") != modules
                or coverage.get("declarations") != census.get("scanned")
                or type(census.get("scanned")) is not int or census["scanned"] <= 0):
            reasons.append("incomplete compiled declaration/module coverage")
        pure_modules = pure.get("pure_modules")
        if (not isinstance(pure_modules, dict)
                or sorted(pure_modules) != sorted(pure.get("pure_names", []))):
            reasons.append("pure declarations lack exact declaring modules")
        else:
            totals = {m: {"pure": 0, "impure": 0} for m in modules}
            for module in pure_modules.values():
                if module not in totals:
                    raise ValueError("pure declaration outside source module inventory")
                totals[module]["pure"] += 1
            for rec in census.get("impure", {}).values():
                if rec["module"] not in totals:
                    raise ValueError("impure declaration outside source module inventory")
                totals[rec["module"]]["impure"] += 1
            actual = {m: v for m, v in totals.items() if v["pure"] + v["impure"]}
            if census.get("module_totals") != actual:
                reasons.append("per-module declaration coverage differs from sibling records")
    except (ValueError, TypeError, KeyError, AttributeError, OverflowError) as exc:
        reasons.append(f"malformed census contract: {exc}")
    return reasons


_UNSET = object()


def census_status(census=_UNSET, pure=_UNSET, *, root=None, toolchain_prefix=None, command_env=None) -> dict:
    """Read-only strict evidence status. No cache generation, repair or build.

    `current` means stable, content-bound and complete compiled census coverage.
    It does not assert source-to-artifact correspondence or external-kernel
    acceptance. Release admission must separately check private rebuild evidence.
    """
    root = Path(PROJECT_DIR if root is None else root).resolve()
    census_path = Path(CENSUS_PATH) if root == Path(PROJECT_DIR).resolve() else root / ".axiom-closure-census.json"
    pure_path = Path(PURE_PATH) if root == Path(PROJECT_DIR).resolve() else root / ".axiom-closure-pure.json"
    def read(path):
        try:
            raw = path.read_bytes()
            return json.loads(raw), hashlib.sha256(raw).hexdigest()
        except (OSError, ValueError):
            return None, None
    census_from_disk, pure_from_disk = census is _UNSET, pure is _UNSET
    census_hash = pure_hash = None
    if census_from_disk:
        census, census_hash = read(census_path)
    if pure_from_disk:
        pure, pure_hash = read(pure_path)
    # Missing evidence is cheap to reject; no full artifact walk is necessary.
    capture_kwargs = {"toolchain_prefix": toolchain_prefix, "command_env": command_env}
    binding = (capture_binding(root, **capture_kwargs) if isinstance(census, dict) and isinstance(pure, dict)
               and isinstance(pure.get("binding", census.get("binding")), dict) else {})
    reasons = content_pair_reasons(census, pure, binding)
    if build_lock_held(root / ".lake-build.lock"):
        reasons.append("build lock is held")
    stale, missing = ilean_freshness(root)
    if stale or missing:
        reasons.append(f"{len(stale)} .lean newer than its .ilean, {len(missing)} missing .ileans")
    if not reasons:
        after = capture_binding(root, **capture_kwargs)
        if binding_content(after) != binding_content(binding) or build_lock_held(root / ".lake-build.lock"):
            reasons.append("inputs changed while census validity was checked")
    def file_hash(path):
        try:
            return sha256_file(path)
        except (OSError, ValueError):
            return None
    if (census_from_disk and file_hash(census_path) != census_hash
            or pure_from_disk and file_hash(pure_path) != pure_hash):
        reasons.append("census sibling files changed while read")
    return {"current": not reasons, "status": "unverified" if reasons else "current",
            "reasons": reasons,
            "generated": census.get("generated") if isinstance(census, dict) else None,
            "binding": binding, "binding_sha256": binding_digest(binding),
            "coverage": census.get("coverage") if isinstance(census, dict) and not reasons else {"complete": False},
            "census_path": str(census_path) if census_from_disk else None,
            "census_sha256": census_hash,
            "pure_path": str(pure_path) if pure_from_disk else None,
            "pure_sha256": pure_hash,
            "source_to_artifact_correspondence": "not-established-by-census"}


def _hermetic_checks() -> list:
    """Synthetic-output fixtures for the parser, the invariants and the cache
    rule. They need no Lean, so each branch is pinned even when the live
    census happens to be consistent."""
    fails = []
    good = ("CENSUS_START\nSCANNED\t4\nPURE\t2\n"
            "PURE_NAME\tPhysProof.a\tPhysProof.M\nPURE_NAME\tPhysProof.b\tPhysProof.N\n"
            "PhysProof.c\tPhysProof.M\tsorryAx\nPhysProof.d\tPhysProof.N\tPhysProof.ax\n"
            "TABLE_CHECK\t9\t2\t4\t\t\t\t0\t0\t0\t0\t0\t0\t\nCENSUS_END\n")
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
    else:
        try:
            parse_query_output(dropped)
            fails.append("(h4) missing module column was accepted")
        except ValueError:
            pass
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
    # (h15)-(h21) the table-free cross-check (leanprover/lean4#15226). Each
    # refusal branch is planted; a clean complete check is the control.
    def with_check(check_row, extra=""):
        return good.replace("TABLE_CHECK\t9\t2\t4\t\t\t\t0\t0\t0\t0\t0\t0\t\n", extra + check_row)
    if table_check_reasons(c):
        fails.append(f"(h15) a clean, complete table check was refused: {table_check_reasons(c)}")
    if not table_check_reasons({"scanned": 4}):
        fails.append("(h16) a census without the table check was vouched for")
    dropped_ax = parse_query_output(with_check(
        "TABLE_CHECK\t9\t2\t4\t\t\t\t0\t0\t1\t0\t0\t0\t\n", "TABLE_MISMATCH\tPhysProof.a\tsorryAx\t\n"))
    if not any("disagree" in r for r in table_check_reasons(dropped_ax)):
        fails.append("(h17) a table that dropped sorryAx was accepted")
    if not table_check_reasons(parse_query_output(with_check("TABLE_CHECK\t9\t2\t3\t\t\t\t0\t0\t0\t0\t0\t0\t\n"))):
        fails.append("(h18) a table check that compared fewer declarations than scanned was accepted")
    if not table_check_reasons(parse_query_output(with_check("TABLE_CHECK\t9\t2\t4\tMathlib.ax\t\t\t0\t0\t0\t0\t0\t0\t\n"))):
        fails.append("(h19) a table check blind to an upstream axiom was accepted")
    # (h22)-(h24) what the walk leaves unwalked must be shown to be empty
    # (adversarial review, 2026-11-09): sorry inside an upstream library, an
    # upstream-rooted module importing a module outside the upstream roots, and
    # a name that could split a row.
    for label, row in (("(h22) a sorry inside an upstream library",
                        "TABLE_CHECK\t9\t2\t4\t\tBatteries.Opq\t\t0\t0\t0\t0\t0\t0\t\n"),
                       ("(h23) an upstream-rooted module importing a project module",
                        "TABLE_CHECK\t9\t2\t4\t\t\tMathlib.Evil\t0\t0\t0\t0\t0\t0\t\n"),
                       ("(h24) an unprintable name",
                        "TABLE_CHECK\t9\t2\t4\t\t\t\t1\t0\t0\t0\t0\t0\t\n")):
        if not table_check_reasons(parse_query_output(with_check(row))):
            fails.append(f"{label} was accepted")
    # (h26)-(h30) v3 (second adversarial review, 2026-11-09): provenance, the
    # printed mismatch count, one block with nothing after it, strict lists.
    if not table_check_reasons(parse_query_output(with_check("TABLE_CHECK\t9\t2\t4\t\t\t\t0\t3\t0\t0\t0\t0\t\n"))):
        fails.append("(h26) constants with no declaring module were accepted")
    if not table_check_reasons(parse_query_output(with_check("TABLE_CHECK\t9\t2\t4\t\t\t\t0\t0\t0\t2\t0\t0\t\n"))):
        fails.append("(h31) project modules without an axiom table were accepted")
    # (h32)-(h34) v4 (third adversarial review, 2026-11-09).
    for label, row in (("(h32) a module with two axiom-table records",
                        "TABLE_CHECK\t9\t2\t4\t\t\t\t0\t0\t0\t0\t1\t0\t\n"),
                       ("(h33) a table entry for a name its module does not declare",
                        "TABLE_CHECK\t9\t2\t4\t\t\t\t0\t0\t0\t0\t0\t3\t\n"),
                       ("(h34) a project re-declaration whose own body uses sorry",
                        "TABLE_CHECK\t9\t2\t4\t\t\t\t0\t0\t0\t0\t0\t0\tMathlib.foo\n")):
        if not table_check_reasons(parse_query_output(with_check(row))):
            fails.append(f"{label} was accepted")
    loose = parse_query_output(good)
    loose["table_check"].pop("upstream_sorry")
    if not table_check_reasons(loose):
        fails.append("(h30) a table check without its upstream-sorry list was accepted")
    for label, text in (("(h27) a mismatch count that disagrees with the rows",
                         with_check("TABLE_CHECK\t9\t2\t4\t\t\t\t0\t0\t1\t0\t0\t0\t\n")),
                        ("(h28) output after the census block", good + "PURE_NAME\tPhysProof.x\tPhysProof.M\n"),
                        ("(h29) a second census block", good + good),
                        ("(h20) duplicate table check",
                         with_check("TABLE_CHECK\t9\t2\t4\t\t\t\t0\t0\t0\t0\t0\t0\t\nTABLE_CHECK\t9\t2\t4\t\t\t\t0\t0\t0\t0\t0\t0\t\n")),
                        ("(h21) query output without its table check", with_check("")),
                        ("(h25) a v1 table check without the upstream fields",
                         with_check("TABLE_CHECK\t9\t2\t4\t\n"))):
        try:
            parse_query_output(text)
            fails.append(f"{label} was accepted")
        except ValueError:
            pass
    return fails


def main() -> int:
    global CENSUS_PATH, PURE_PATH
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--force", action="store_true", help="ignore the cache")
    ap.add_argument("--output-dir", type=Path, help="store/read both census siblings here instead of the root")
    ap.add_argument("--status", action="store_true", help="read-only strict JSON status; no query or regeneration")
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
    if args.output_dir is not None:
        if not args.status:
            args.output_dir.mkdir(parents=True, exist_ok=True)
        CENSUS_PATH = str(args.output_dir / ".axiom-closure-census.json")
        PURE_PATH = str(args.output_dir / ".axiom-closure-pure.json")
    if args.status:
        status = census_status()
        print(json.dumps(status, sort_keys=True))
        return 0 if status["current"] else REFUSED_EXIT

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
    binding0 = capture_binding(Path(PROJECT_DIR))
    if not binding0.get("complete"):
        return refuse("; ".join(binding0.get("errors") or ["incomplete input binding"]))
    if build_lock_held():
        return refuse(".lake-build.lock is held: a build is rewriting artifacts")
    pair_ok = not content_pair_reasons(census, None if args.force else load_pure(), binding0)
    if pair_ok and not unbuilt:
        if binding_content(capture_binding(Path(PROJECT_DIR))) != binding_content(binding0) or build_lock_held():
            return refuse("inputs changed while cached census was checked")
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
        if binding_content(capture_binding(Path(PROJECT_DIR))) != binding_content(binding0):
            moved.append("content-bound inputs changed")
        if build_lock_held():
            moved.append("a build started")
        if moved:
            return refuse("the tree moved while the query ran (" +
                          ", ".join(moved) + ")")
        census["olean_max_mtime"] = olean0
        pure_names = census.pop("_pure_names", [])
        pure_modules = census.pop("_pure_modules", {})
        census.pop("binding", None)
        census["binding_storage"] = "pure-sibling-v1"
        census["binding_sha256"] = binding_digest(binding0)
        census.setdefault("coverage", {})["complete"] = True
        pure_payload = {"query_scope": census["query_scope"],
                        "lean_max_mtime": census["lean_max_mtime"],
                        "pure_names": pure_names, "pure_modules": pure_modules,
                        "binding": binding_content(binding0),
                        "binding_sha256": census["binding_sha256"]}
        census["census_id"] = pure_payload["census_id"] = pair_id(census, pure_payload)
        invalid = content_pair_reasons(census, pure_payload, binding0)
        if invalid:
            return refuse("; ".join(invalid))
        # Each file is replaced whole (s920 review D5): a reader never sees a
        # half-written file, so a concurrent reader (the publish helper, or
        # a close-out census run) reads either the old census or the new one,
        # never an empty one. The census goes last. A reader that lands
        # between the two replaces gets the old census whole beside the new
        # pure file; the old census's .lean/olean key no longer matches the
        # tree that caused this re-measure, so `census_status` calls it not
        # current for that instant.
        _atomic_write_json(PURE_PATH, pure_payload)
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
              f"hermetic fixtures h1-h34 pass")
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
