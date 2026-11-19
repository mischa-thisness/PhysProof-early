#!/usr/bin/env python3
"""node_trust_dryrun.py: the s918 node-trust dry run, from the kernel census.

Informs the open decision `s918-node-trust-kernel-census`
(JOURNAL/continuity/500f4476-e401-497a-a27d-9eda14e9ecbd.json): should the per-node
trust level of `.axiom-stratification.json` be computed from the kernel closure census
(`.axiom-closure-census.json`, per-module union) instead of from the `.sorry-db`
`blockedBy` metadata graph?

This script changes nothing. It answers "what would change" by putting the two
computations side by side on the same inputs:

* metadata trust: `compute_trust_scores` imported UNCHANGED from
  `scripts/axiom-stratification.py` through importlib, run on the `.sorry-db` nodes with
  the axiom classification produced by the same file's `find_all_axioms` and
  `classify_axiom` (the steps of its `main()`, without its write of
  `.axiom-stratification.json`);
* census level: for a node whose `file` is `PhysProof/A/B.lean`, the union of the
  kernel axiom closures of every declaration the census attributes to module
  `PhysProof.A.B` (the census lists only declarations whose closure goes beyond
  propext, Classical.choice and Quot.sound). Each axiom in that union is given the
  stratifier's own level for that axiom; `sorryAx` is level 6 (the stratifier's "Open
  Sorry"); a `native_decide` auxiliary axiom has no stratifier level, so it is reported
  as a LOWER BOUND of 2 (it is a non-kernel axiom, and the stratifier's L1 means "no
  project axiom"), never as a chosen level.

The census level is an UPPER envelope per node: the union covers every declaration of
the node's module, not only the node's headline theorem. A node whose own theorem is
kernel-pure but which shares its module with an impure declaration is counted impure.
The script reports, per flagged node, how many of the module's declarations are impure.

Each impure row carries a `mechanism` list, derived per row from the row's own data:

* "project axiom reached by import, not by blockedBy" only when some project axiom of the
  union is absent from the metadata closure (`omitted_project_axioms` non-empty). The
  closure already holds every axiom declared in the node's own file and in the files of
  its `blockedBy` ancestors, so an omitted one is declared elsewhere and reached by import;
* "project axioms also in metadata closure" when some project axiom of the union is
  listed by the closure (`listed_project_axioms` non-empty); both can hold for one row;
* "... node status 'done' skips the stratifier's sorry test" only when the node is `done`
  AND the stratifier's test would otherwise fire for it (`sorry_count > 0`, or a
  non-`done` sorry record on its file); a `done` node without such a record gets "no open
  sorry record for the node or its file, so the status gate hides nothing".

Outputs (only into --out-dir): dryrun.json and TABLE.md. With --self-test it runs a
synthetic fixture through the real `compute_trust_scores` and seven planted mutants of
this script's own join, each of which must be caught by the named check.

Usage:
  python3 node_trust_dryrun.py [--root DIR] [--out-dir DIR]
  python3 node_trust_dryrun.py --self-test
"""
from __future__ import annotations

import argparse
import copy
import glob
import hashlib
import importlib.util
import json
import os
import re
import subprocess
import sys
from collections import Counter, defaultdict

MAIN_ROOT = "/home/mischa/projects/PhysProof"
HERE = os.path.dirname(os.path.abspath(__file__))
KERNEL_THREE = {"propext", "Classical.choice", "Quot.sound"}
NATIVE_RE = re.compile(r"\._native\.native_decide\.ax_[0-9_]+$")
NATIVE_LOWER_BOUND = 2
SORRY_LEVEL = 6
MUTANTS = ("module-keeps-suffix", "native-as-kernel", "plain-names",
           "exact-name-only", "census-walks-dag", "coarse-project-label",
           "coarse-sorry-label")
MECH_PROJECT_IMPORT = "project axiom reached by import, not by blockedBy"
MECH_PROJECT_LISTED = "project axioms also in metadata closure"
MECH_SORRY_GATE = "sorryAx in module; node status 'done' skips the stratifier's sorry test"
MECH_SORRY_NO_GATE = ("sorryAx in module; no open sorry record for the node or its file, "
                      "so the status gate hides nothing")
MECH_SORRY_NOT_DONE = "sorryAx in module"
S918_FALSE_PURE = [  # META/s918-scope/ym-closure-audit/false_pure_nodes.out
    "bf_gap_correctness", "causal_mixin", "gap_corr_computation", "gap_corr_frames",
    "gap_corr_structure", "gap_corr_structure_native", "gap_corr_structure_scan_checks",
    "mass_gap_os", "schrodinger", "spectral_thm"]


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def load_stratifier(path):
    """Import scripts/axiom-stratification.py by path (its name has dashes)."""
    spec = importlib.util.spec_from_file_location("_axiom_stratification", path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def classify_all(strat):
    """Step 1 of the stratifier's main(), minus its output write."""
    out = []
    for ax in strat.find_all_axioms():
        level, reason = strat.classify_axiom(ax)
        out.append({"name": ax["name"], "file": ax["file"], "line": ax["line"],
                    "level": level, "reason": reason})
    return out


def qualified(classified):
    """Same records with name := file::name, so closures are unambiguous."""
    q = []
    for ax in classified:
        r = dict(ax)
        r["name"] = f"{ax['file']}::{ax['name']}"
        q.append(r)
    return q


def file_to_module(path, mutant=None):
    if mutant == "module-keeps-suffix":
        return path.replace("/", ".")
    if not path.endswith(".lean"):
        return None
    return path[:-len(".lean")].replace("/", ".")


def module_to_file(module):
    return module.replace(".", "/") + ".lean"


def map_census_axiom(name, census, classified, mutant=None):
    """Classify one axiom name from census `carriers` / `impure[*].axioms`.

    Returns {"class", "level", "key", "lower_bound"}; key is file::name for a
    project axiom matched to the stratifier's record.
    """
    if name in KERNEL_THREE:
        return {"class": "kernel", "level": 0, "key": None, "lower_bound": False}
    if name == "sorryAx":
        return {"class": "sorry", "level": SORRY_LEVEL, "key": None, "lower_bound": False}
    if NATIVE_RE.search(name):
        if mutant == "native-as-kernel":
            return {"class": "kernel", "level": 0, "key": None, "lower_bound": False}
        return {"class": "native_decide", "level": NATIVE_LOWER_BOUND, "key": None,
                "lower_bound": True}
    rec = census["impure"].get(name)
    module = rec.get("module") if rec else None
    if module:
        f = module_to_file(module)
        cands = []
        for ax in classified:
            if ax["file"] != f:
                continue
            if mutant == "exact-name-only":
                ok = name in (ax["name"], "PhysProof." + ax["name"])
            else:
                ok = name == ax["name"] or name.endswith("." + ax["name"])
            if ok:
                cands.append(ax)
        if cands:
            best_len = max(len(a["name"]) for a in cands)
            best = [a for a in cands if len(a["name"]) == best_len]
            lvl = max(a["level"] for a in best)
            key = f"{best[0]['file']}::{best[0]['name']}"
            return {"class": "project", "level": lvl, "key": key, "lower_bound": False,
                    "ambiguous": len(best) > 1}
    return {"class": "unmapped", "level": NATIVE_LOWER_BOUND, "key": None,
            "lower_bound": True}


def module_unions(census):
    """Per module: axiom union, impure-declaration count, one carrier per axiom."""
    union = defaultdict(set)
    impure_decls = Counter()
    carrier = defaultdict(dict)
    for decl, rec in sorted(census["impure"].items()):
        m = rec.get("module")
        if not m:
            continue
        impure_decls[m] += 1
        for a in rec.get("axioms", []):
            if a in KERNEL_THREE:
                continue
            union[m].add(a)
            carrier[m].setdefault(a, decl)
    return union, impure_decls, carrier


def short(name):
    """Display form of a census axiom name."""
    m = re.match(r"_private\.[\w.]+?\.0\.(.*)$", name)
    s = m.group(1) if m else name
    return s[len("PhysProof."):] if s.startswith("PhysProof.") else s


def dry_run(nodes, sorrys, classified, census, strat, mutant=None):
    """The join. Returns per-node rows (dicts) keyed by node id."""
    trust_plain = strat.compute_trust_scores(nodes, classified, sorrys)
    trust_q = strat.compute_trust_scores(nodes, qualified(classified), sorrys)
    by_plain = {t["node_id"]: t for t in trust_plain}
    by_q = {t["node_id"]: t for t in trust_q}
    union, impure_decls, carrier = module_unions(census)
    totals = census.get("module_totals", {})
    covered = set((census.get("coverage") or {}).get("modules") or [])
    node_by_id = {n["id"]: n for n in nodes}
    # The stratifier's own open-sorry set (compute_trust_scores: status not 'done').
    open_sorry_files = {s.get("file", "") for s in sorrys if s.get("status") != "done"}
    amap = {}

    def cls(a):
        if a not in amap:
            amap[a] = map_census_axiom(a, census, classified, mutant)
        return amap[a]

    rows = {}
    for n in nodes:
        nid = n["id"]
        tp, tq = by_plain[nid], by_q[nid]
        assert tp["trust_level"] == tq["trust_level"], nid
        module = file_to_module(n.get("file", ""), mutant)
        row = {"node_id": nid, "file": n.get("file", ""), "module": module,
               "node_status": n.get("status"), "node_sorry_count": n.get("sorry_count", 0),
               "strat_level": tp["trust_level"],
               "strat_closure": tp["axioms_in_closure"]}
        row["strat_sorry_markers"] = [x for x in tp["axioms_in_closure"]
                                      if x.startswith("[")]
        if module is not None and module not in totals and module in covered:
            # The census imported the module but attributes no constant to it
            # (a command-only module: #print axioms, assert_*, example). Its
            # union is empty by construction, not by measurement.
            row.update({"census_status": "no-declarations", "census_level": None})
            rows[nid] = row
            continue
        if module is None or module not in totals:
            row.update({"census_status": "not-in-census", "census_level": None})
            rows[nid] = row
            continue
        mods = [module]
        if mutant == "census-walks-dag":
            seen, stack = {nid}, list(n.get("blockedBy", []))
            while stack:
                d = stack.pop()
                if d in seen or d not in node_by_id:
                    continue
                seen.add(d)
                stack.extend(node_by_id[d].get("blockedBy", []))
                dm = file_to_module(node_by_id[d].get("file", ""), mutant)
                if dm:
                    mods.append(dm)
        axs = set()
        for m in mods:
            axs |= union.get(m, set())
        classes = {a: cls(a) for a in axs}
        live = {a: c for a, c in classes.items() if c["class"] != "kernel"}
        level = max([1] + [c["level"] for c in live.values()])
        lower = any(c["lower_bound"] and c["level"] == level for c in live.values())
        if mutant == "plain-names":
            sclos = {x.split("::", 1)[-1] for x in tq["axioms_in_closure"]
                     if not x.startswith("[")}
            ckeys = {c["key"].split("::", 1)[-1] for c in live.values()
                     if c["class"] == "project"}
        else:
            sclos = {x for x in tq["axioms_in_closure"] if not x.startswith("[")}
            ckeys = {c["key"] for c in live.values() if c["class"] == "project"}
        strat_has_sorry = tp["trust_level"] >= SORRY_LEVEL
        omitted = sorted(ckeys - sclos)
        listed = sorted(ckeys & sclos)
        omitted_other = sorted(
            short(a) for a, c in live.items()
            if c["class"] in ("native_decide", "unmapped")
            or (c["class"] == "sorry" and not strat_has_sorry))
        # Would the stratifier's sorry test fire for this node if it were not 'done'?
        own_open_sorry = (n.get("sorry_count", 0) > 0
                          or n.get("file", "") in open_sorry_files)
        mech = []
        kinds = {c["class"] for c in live.values()}
        if "sorry" in kinds:
            if n.get("status") != "done":
                mech.append(MECH_SORRY_NOT_DONE)
            elif own_open_sorry or mutant == "coarse-sorry-label":
                mech.append(MECH_SORRY_GATE)
            else:
                mech.append(MECH_SORRY_NO_GATE)
        if "project" in kinds:
            if mutant == "coarse-project-label":
                mech.append(MECH_PROJECT_IMPORT)
            else:
                if omitted:
                    mech.append(MECH_PROJECT_IMPORT)
                if listed:
                    mech.append(MECH_PROJECT_LISTED)
        if "native_decide" in kinds:
            mech.append("native_decide auxiliary axiom (no stratifier level)")
        if "unmapped" in kinds:
            mech.append("axiom not matched to a stratifier record")
        row.update({
            "census_status": "pure" if not live else "impure",
            "mechanism": mech,
            "example_carrier": {short(a): short(carrier[module][a])
                                for a in sorted(live) if a in carrier.get(module, {})},
            "census_level": level,
            "census_level_is_lower_bound": lower,
            "census_axioms": sorted(short(a) for a in live),
            "census_classes": dict(Counter(c["class"] for c in live.values())),
            "module_impure_decls": impure_decls.get(module, 0),
            "module_decls": (totals[module].get("pure", 0)
                             + totals[module].get("impure", 0)),
            "omitted_project_axioms": omitted,
            "listed_project_axioms": listed,
            "own_open_sorry_record": own_open_sorry,
            "omitted_other": omitted_other,
            "extra_in_strat_closure": sorted(sclos - ckeys),
        })
        rows[nid] = row
    return rows, amap


def summarize(rows):
    table_a = sorted((r for r in rows.values()
                      if r["strat_level"] <= 1 and r.get("census_status") == "impure"),
                     key=lambda r: (-(r["census_level"] or 0), r["node_id"]))
    raised = sorted((r for r in rows.values()
                     if r["strat_level"] >= 2 and r.get("census_status") in ("pure", "impure")
                     and r["census_level"] > r["strat_level"]),
                    key=lambda r: r["node_id"])
    lowered = sorted((r for r in rows.values()
                      if r["strat_level"] >= 2 and r.get("census_status") in ("pure", "impure")
                      and r["census_level"] < r["strat_level"]),
                     key=lambda r: r["node_id"])
    omit_nonl1 = sorted((r for r in rows.values()
                         if r["strat_level"] >= 2 and r.get("census_status") == "impure"
                         and (r["omitted_project_axioms"] or r["omitted_other"])),
                        key=lambda r: r["node_id"])
    dist_meta, dist_census = Counter(), Counter()
    for r in rows.values():
        dist_meta[f"L{r['strat_level']}"] += 1
        c = r["census_level"]
        if c is None:
            dist_census[r["census_status"]] += 1
        else:
            lb = " (lower bound)" if r.get("census_level_is_lower_bound") else ""
            dist_census[f"L{c}{lb}"] += 1
    entering = sorted(r["node_id"] for r in rows.values()
                      if r["strat_level"] >= 2 and r["census_level"] == 1)
    cross = Counter()
    for r in rows.values():
        c = r["census_level"]
        cross[(r["strat_level"], r["census_status"] if c is None else c)] += 1
    return {"table_a": table_a, "raised": raised, "lowered": lowered,
            "dist_meta": dict(sorted(dist_meta.items())),
            "dist_census": dict(sorted(dist_census.items())),
            "entering_l1": entering,
            "omit_non_l1": omit_nonl1,
            "crosstab": {f"strat L{a} -> census {b}": v
                         for (a, b), v in sorted(cross.items(), key=str)},
            "not_in_census": sorted(r["node_id"] for r in rows.values()
                                    if r["census_status"] == "not-in-census"),
            "no_declarations": sorted(r["node_id"] for r in rows.values()
                                      if r["census_status"] == "no-declarations")}


# --------------------------------------------------------------------------- real run

def git_head(root):
    try:
        return subprocess.run(["git", "-C", root, "rev-parse", "HEAD"], check=True,
                              capture_output=True, text=True).stdout.strip()
    except (OSError, subprocess.CalledProcessError):
        return None


def published_census_id(root, rev="HEAD"):
    try:
        out = subprocess.run(["git", "-C", root, "show", f"{rev}:.axiom-closure-census.json"],
                             check=True, capture_output=True, text=True).stdout
        d = json.loads(out)
        return {"rev": rev, "census_id": d.get("census_id"), "generated": d.get("generated")}
    except (OSError, subprocess.CalledProcessError, ValueError):
        return None


def real_run(root, out_dir):
    strat_path = os.path.join(root, "scripts", "axiom-stratification.py")
    census_path = os.path.join(root, ".axiom-closure-census.json")
    sorry_path = os.path.join(root, ".sorry-db")
    pub_path = os.path.join(root, ".axiom-stratification.json")
    strat = load_stratifier(strat_path)
    assert os.path.samefile(strat.PROJECT_DIR, root), strat.PROJECT_DIR
    classified = classify_all(strat)
    with open(sorry_path, encoding="utf-8") as fh:
        db = json.load(fh)
    nodes, sorrys = db.get("nodes", []), db.get("sorrys", [])
    with open(census_path, encoding="utf-8") as fh:
        census = json.load(fh)
    with open(pub_path, encoding="utf-8") as fh:
        published = json.load(fh)

    rows, amap = dry_run(nodes, sorrys, classified, census, strat)
    summ = summarize(rows)

    # Control R1: the imported function reproduces the published trust_scores.
    pub_ts = {t["node_id"]: t for t in published.get("trust_scores", [])}
    lvl_mis = sorted(nid for nid, r in rows.items()
                     if nid not in pub_ts or pub_ts[nid]["trust_level"] != r["strat_level"])
    clo_mis = sorted(nid for nid, r in rows.items()
                     if nid in pub_ts
                     and pub_ts[nid]["axioms_in_closure"] != r["strat_closure"])
    extra_pub = sorted(set(pub_ts) - set(rows))
    pub_names = sorted(a["name"] for a in published.get("axioms", []))
    live_names = sorted(a["name"] for a in classified)

    # Control R2: census integrity fields.
    tc = census.get("table_check", {}) or {}
    cov = census.get("coverage", {}) or {}

    # Control R3: census project axioms vs stratifier records, both directions.
    census_axioms = sorted(census.get("carriers", {}))
    mapped = {a: map_census_axiom(a, census, classified) for a in census_axioms}
    census_keys = {m["key"] for m in mapped.values() if m["class"] == "project"}
    strat_keys = {f"{a['file']}::{a['name']}" for a in classified}
    unmapped = sorted(a for a, m in mapped.items() if m["class"] == "unmapped")
    ambiguous = sorted(a for a, m in mapped.items() if m.get("ambiguous"))

    # Staleness: modules on disk now that the census has no record of.
    lean_dir = os.path.join(root, "PhysProof")
    disk_modules = sorted(
        file_to_module(os.path.relpath(p, root))
        for p in glob.glob(os.path.join(lean_dir, "**", "*.lean"), recursive=True))
    totals = census.get("module_totals", {})
    covered = set((census.get("coverage") or {}).get("modules") or [])
    root_imports = set()
    with open(os.path.join(root, "PhysProof.lean"), encoding="utf-8") as fh:
        for line in fh:
            mm = re.match(r"^import\s+(PhysProof\.[\w.]+)\s*$", line)
            if mm:
                root_imports.add(mm.group(1))
    not_in_census_modules = [m for m in disk_modules if m not in covered]
    census_not_on_disk = sorted(m for m in covered if m != "PhysProof"
                                and m not in set(disk_modules))
    covered_without_decls = sorted(m for m in covered if m not in totals and m != "PhysProof")
    lean_mtimes = [os.path.getmtime(p) for p in
                   glob.glob(os.path.join(lean_dir, "**", "*.lean"), recursive=True)]

    # Control R5: the census's own source binding (gitignored pure sibling) vs the
    # files now on disk. A module whose source and imports are unchanged has the
    # closure the census measured; only a changed or new file can differ.
    pure_path = os.path.join(root, ".axiom-closure-pure.json")
    r5 = {"pure_sibling_present": os.path.exists(pure_path)}
    changed_files, new_files, changed_modules = [], [], []
    if r5["pure_sibling_present"]:
        with open(pure_path, encoding="utf-8") as fh:
            pure = json.load(fh)
        binding = pure.get("binding") or {}
        bfiles = (binding.get("source") or {}).get("files") or {}
        r5["pair_census_id_equal"] = pure.get("census_id") == census.get("census_id")
        r5["pair_binding_sha256_equal"] = (pure.get("binding_sha256")
                                           == census.get("binding_sha256"))
        r5["pins_equal"] = {k: (os.path.exists(os.path.join(root, k))
                                and sha256_file(os.path.join(root, k)) == v)
                            for k, v in (binding.get("pins") or {}).items()}
        for f, h in sorted(bfiles.items()):
            fp = os.path.join(root, f)
            if not os.path.exists(fp):
                changed_files.append(f + " (deleted)")
            elif sha256_file(fp) != h:
                changed_files.append(f)
        new_files = sorted(
            os.path.relpath(x, root) for x in
            glob.glob(os.path.join(lean_dir, "**", "*.lean"), recursive=True)
            if os.path.relpath(x, root) not in bfiles)
        changed_modules = [file_to_module(f) for f in changed_files
                           if not f.endswith("(deleted)")]
        r5["binding_files"] = len(bfiles)
        r5["changed_or_deleted_files"] = changed_files
        r5["new_files"] = len(new_files)
        r5["nodes_whose_module_changed"] = sorted(
            r["node_id"] for r in rows.values() if r["module"] in changed_modules)

    # Control R6: every row's mechanism labels agree with that row's data, with the
    # stratifier's open-sorry condition recomputed here from the sorry-db records.
    r6_open_files = {s.get("file", "") for s in sorrys if s.get("status") != "done"}
    r6_viol, r6_counts = [], Counter()
    for r in rows.values():
        m = r.get("mechanism")
        if m is None:
            continue
        r6_counts.update(m)
        gate = (r["node_status"] == "done" and "sorry" in r["census_classes"]
                and (r["node_sorry_count"] > 0 or r["file"] in r6_open_files))
        for label, want in ((MECH_PROJECT_IMPORT, bool(r["omitted_project_axioms"])),
                            (MECH_PROJECT_LISTED, bool(r["listed_project_axioms"])),
                            (MECH_SORRY_GATE, gate)):
            if (label in m) != want:
                r6_viol.append(f"{r['node_id']}: '{label}' present={label in m}, "
                               f"data says {want}")

    s918 = {nid: ({k: rows[nid].get(k) for k in
                   ("strat_level", "census_status", "census_level",
                    "census_level_is_lower_bound", "census_axioms")}
                  if nid in rows else "node absent from .sorry-db")
            for nid in S918_FALSE_PURE}

    result = {
        "instrument": "META/s1062-w4-node-trust-dryrun/node_trust_dryrun.py",
        "decision": "s918-node-trust-kernel-census",
        "inputs": {
            "root": root,
            "root_head": git_head(root),
            "stratifier": {"path": os.path.relpath(strat_path, root),
                           "sha256": sha256_file(strat_path),
                           "function": "compute_trust_scores (imported, unchanged)"},
            "census": {"path": ".axiom-closure-census.json (working copy)",
                       "sha256": sha256_file(census_path),
                       "census_id": census.get("census_id"),
                       "generated": census.get("generated"),
                       "query_scope": census.get("query_scope"),
                       "scanned": census.get("scanned"),
                       "impure_count": census.get("impure_count"),
                       "lean_max_mtime": census.get("lean_max_mtime")},
            "census_committed_at_root_head": published_census_id(root),
            "sorry_db": {"path": ".sorry-db (working copy)", "sha256": sha256_file(sorry_path),
                         "generated": db.get("generated"), "nodes": len(nodes),
                         "sorrys": len(sorrys)},
            "published_stratification": {
                "path": ".axiom-stratification.json (working copy)",
                "sha256": sha256_file(pub_path), "generated": published.get("generated"),
                "stats": published.get("stats")},
        },
        "controls": {
            "R1_reproduces_published": {
                "nodes_level_mismatch": lvl_mis, "nodes_closure_mismatch": clo_mis,
                "published_nodes_not_in_sorry_db": extra_pub,
                "axiom_names_equal": pub_names == live_names,
                "live_axioms": len(live_names), "published_axioms": len(pub_names)},
            "R2_census_integrity": {
                "table_check_method": tc.get("method"),
                "table_check_mismatches": tc.get("mismatches"),
                "coverage_complete": cov.get("complete"),
                "foreign_axioms": tc.get("foreign_axioms")},
            "R3_axiom_join": {
                "census_axioms": len(census_axioms),
                "classes": dict(Counter(m["class"] for m in mapped.values())),
                "unmapped": unmapped, "ambiguous_suffix_matches": ambiguous,
                "stratifier_axioms_without_census_record": sorted(strat_keys - census_keys),
                "census_project_axioms_without_stratifier_record": sorted(
                    census_keys - strat_keys)},
            "R5_source_binding": r5,
            "R6_mechanism_labels": {
                "rows_with_mechanism": sum(1 for r in rows.values() if "mechanism" in r),
                "label_counts": dict(sorted(r6_counts.items())),
                "violations": r6_viol},
            "R4_staleness": {
                "disk_modules": len(disk_modules),
                "census_coverage_modules": len(covered),
                "census_modules_with_declarations": len(totals),
                "census_covered_modules_without_declarations": covered_without_decls,
                "disk_modules_not_in_census": not_in_census_modules,
                "disk_modules_not_in_census_but_root_imported": sorted(
                    m for m in not_in_census_modules if m in root_imports),
                "census_modules_not_on_disk": census_not_on_disk,
                "disk_lean_max_mtime": max(lean_mtimes) if lean_mtimes else None},
        },
        "summary": {
            "nodes": len(rows),
            "strat_L_le_1": sum(1 for r in rows.values() if r["strat_level"] <= 1),
            "strat_L_le_1_kernel_impure_module": len(summ["table_a"]),
            "strat_L_le_1_kernel_pure_module": sum(
                1 for r in rows.values()
                if r["strat_level"] <= 1 and r["census_status"] == "pure"),
            "strat_L_le_1_not_in_census": sum(
                1 for r in rows.values()
                if r["strat_level"] <= 1 and r["census_status"] == "not-in-census"),
            "strat_L_le_1_command_only_module": sum(
                1 for r in rows.values()
                if r["strat_level"] <= 1 and r["census_status"] == "no-declarations"),
            "non_l1_raised": len(summ["raised"]), "non_l1_lowered": len(summ["lowered"]),
            "non_l1_with_omitted_kernel_axioms": len(summ["omit_non_l1"]),
            "not_in_census": len(summ["not_in_census"]),
            "no_declarations": len(summ["no_declarations"]),
            "crosstab": summ["crosstab"],
            "distribution_metadata": summ["dist_meta"],
            "distribution_census": summ["dist_census"],
            "graded_ge2_whose_census_level_is_1": len(summ["entering_l1"]),
        },
        "s918_false_pure_now": s918,
        "table_a_l1_in_kernel_impure_module": summ["table_a"],
        "non_l1_census_level_raised": summ["raised"],
        "non_l1_census_level_lowered": summ["lowered"],
        "non_l1_with_omitted_kernel_axioms": summ["omit_non_l1"],
        "nodes_not_in_census": summ["not_in_census"],
        "nodes_in_command_only_modules": summ["no_declarations"],
        "census_axiom_classes": {a: m["class"] for a, m in sorted(mapped.items())},
    }
    lean_inputs = {"census_id": census.get("census_id"),
                   "coverage_count": len(covered),
                   "unions": {m: sorted(v) for m, v in sorted(module_unions(census)[0].items())},
                   "new_modules": sorted(set(not_in_census_modules) & root_imports),
                   "changed_modules": sorted(m for m in changed_modules if m)}
    os.makedirs(out_dir, exist_ok=True)
    with open(os.path.join(out_dir, "dryrun.json"), "w", encoding="utf-8") as fh:
        json.dump(result, fh, indent=1, ensure_ascii=False, sort_keys=False)
        fh.write("\n")
    with open(os.path.join(out_dir, "TABLE.md"), "w", encoding="utf-8") as fh:
        fh.write(render_md(result))
    result["_lean_inputs"] = lean_inputs
    return result


def _fmt_axioms(r, limit=4):
    names = r["census_axioms"]
    s = ", ".join(f"`{x}`" for x in names[:limit])
    return s + (f" (+{len(names) - limit} more)" if len(names) > limit else "")


def render_md(res):
    i = res["inputs"]
    s = res["summary"]
    out = ["# Node trust dry run: metadata walk vs kernel census", "",
           "Generated by `node_trust_dryrun.py` (read-only). Decision: "
           "`s918-node-trust-kernel-census`.", "",
           f"* root HEAD `{i['root_head']}`; census `{i['census']['census_id']}` "
           f"(generated {i['census']['generated']}, working copy)",
           f"* `.sorry-db` generated {i['sorry_db']['generated']}, {s['nodes']} nodes; "
           f"published stratification generated {i['published_stratification']['generated']}",
           "", "## Summary", "",
           f"* nodes graded L<=1 by the metadata walk: **{s['strat_L_le_1']}**",
           f"* of those, module kernel-impure in the census: "
           f"**{s['strat_L_le_1_kernel_impure_module']}**; kernel-pure: "
           f"{s['strat_L_le_1_kernel_pure_module']}; command-only module (no declaration "
           f"to measure): {s['strat_L_le_1_command_only_module']}; module absent from "
           f"census: {s['strat_L_le_1_not_in_census']}",
           f"* nodes graded >=2 whose census level is higher: {s['non_l1_raised']}; "
           f"lower: {s['non_l1_lowered']}",
           f"* nodes graded >=2 whose own module carries a kernel axiom their closure omits: "
           f"{s['non_l1_with_omitted_kernel_axioms']}",
           f"* nodes graded >=2 whose census level is 1: "
           f"{s['graded_ge2_whose_census_level_is_1']}",
           f"* distribution now (metadata walk): {s['distribution_metadata']}",
           f"* distribution under the census rule: {s['distribution_census']}", "",
           "## Table A: graded L<=1, module kernel-impure", "",
           "Census level is the stratifier's level of the worst axiom in the module's union; "
           "`>=2` marks a lower bound from `native_decide` auxiliaries, which have no "
           "stratifier level. 'impure/decls' counts the module's declarations with a "
           "non-kernel closure. All listed axioms are absent from the node's metadata "
           "closure (an L<=1 node's closure is empty).", "",
           "| node | module | strat | census | impure/decls | census axioms | mechanism |",
           "|---|---|---|---|---|---|---|"]
    for r in res["table_a_l1_in_kernel_impure_module"]:
        lvl = f">={r['census_level']}" if r["census_level_is_lower_bound"] else \
            str(r["census_level"])
        out.append(f"| `{r['node_id']}` | `{r['module']}` | L{r['strat_level']} | {lvl} | "
                   f"{r['module_impure_decls']}/{r['module_decls']} | {_fmt_axioms(r)} | "
                   f"{'; '.join(r['mechanism'])} |")
    for title, key in (("Nodes graded >=2 whose census level is HIGHER",
                        "non_l1_census_level_raised"),
                       ("Nodes graded >=2 whose census level is LOWER",
                        "non_l1_census_level_lowered")):
        out += ["", f"## {title}", "",
                "Omitted: axioms of the node's own module union that its metadata closure "
                "does not list. Metadata-only: entries of the metadata closure that no "
                "declaration of the module carries (blockedBy inheritance). Sorry marker: "
                "the stratifier's `[open sorry in X]` entries.", "",
                "| node | strat | census | census axioms | omitted | metadata-only | "
                "sorry markers |", "|---|---|---|---|---|---|---|"]
        for r in res[key]:
            lvl = f">={r['census_level']}" if r.get("census_level_is_lower_bound") else \
                str(r["census_level"])
            om = [x.split("::")[-1] for x in r["omitted_project_axioms"]] + r["omitted_other"]
            out.append(f"| `{r['node_id']}` | L{r['strat_level']} | {lvl} | "
                       f"{_fmt_axioms(r, 3) or '(none)'} | "
                       f"{', '.join(f'`{x}`' for x in om) or '-'} | "
                       f"{len(r['extra_in_strat_closure'])} | "
                       f"{len(r['strat_sorry_markers'])} |")
    out += ["", "## Nodes graded >=2 whose own module carries an axiom the closure omits", ""]
    for r in res["non_l1_with_omitted_kernel_axioms"]:
        om = [x.split("::")[-1] for x in r["omitted_project_axioms"]] + r["omitted_other"]
        out.append(f"* `{r['node_id']}` (L{r['strat_level']} -> {r['census_level']}): "
                   + ", ".join(f"`{x}`" for x in om))
    out += ["", "## Nodes the census cannot grade", "",
            "Command-only modules (only `#print axioms`, `assert_*`, `example`): "
            + ", ".join(f"`{x}`" for x in res["nodes_in_command_only_modules"]) + ".",
            "", "Modules absent from the census: "
            + (", ".join(f"`{x}`" for x in res["nodes_not_in_census"]) or "none") + "."]
    out += ["", "## Crosstab (metadata level -> census level)", ""]
    for k, v in s["crosstab"].items():
        out.append(f"* {k}: {v}")
    out += ["", "## The ten s918 false-pure nodes today", ""]
    for nid, v in res["s918_false_pure_now"].items():
        if isinstance(v, str):
            out.append(f"* `{nid}`: {v}")
        else:
            out.append(f"* `{nid}`: strat L{v['strat_level']}, census {v['census_status']} "
                       f"level {v['census_level']}")
    out.append("")
    return "\n".join(out)


# --------------------------------------------------------------------------- Lean emitter

LEAN_DROP_MUTANT_MODULE = "PhysProof.Targets.MassGapFromOS"
LEAN_ADD_MUTANT_MODULE = "PhysProof.Physics.Classical.YangMillsClassical"
LEAN_PIN_AXIOM = "PhysProof.compact_simple_classification"


def _lean_str(x, indent):
    """A Lean string literal at `indent`, split with string gaps to stay under 100."""
    lit = json.dumps(x, ensure_ascii=False)
    width = 100 - indent - 2
    if len(lit) <= width:
        return " " * indent + lit
    parts, cur = [], ""
    for piece in re.split(r"(?<=\.)", x):
        if cur and len(cur) + len(piece) > width - 4:
            parts.append(cur)
            cur = ""
        cur += piece
    parts.append(cur)
    lines = [" " * indent + '"' + parts[0] + "\\"]
    for q in parts[1:-1]:
        lines.append(" " * (indent + 2) + q + "\\")
    lines.append(" " * (indent + 2) + parts[-1] + '"')
    return "\n".join(lines)


def _lean_list(xs, indent):
    if not xs:
        return "[]"
    return "[\n" + ",\n".join(_lean_str(x, indent) for x in xs) + "]"


LEAN_HEADER = """import PhysProof

/-!
# s1062: live re-measure of the census module unions behind the node-trust dry run

META evidence for the open decision `s918-node-trust-kernel-census` (not in the build, not
a gate, not a detector). GENERATED by `node_trust_dryrun.py --emit-lean` from the census
`{cid}`
(`.axiom-closure-census.json`, main checkout working copy). Do not edit by hand.

`node_trust_dryrun.py` grades each `.sorry-db` node by the union, over the declarations of
its module, of their kernel axiom closures as the census recorded them. This file measures
the same unions again in the live build that `lean-check.sh` elaborates against, by a
different code path: Lean's own `collectAxioms` on every constant whose first declaring
module in import order (the census's attribution rule) is that module, dropping `propext`,
`Classical.choice`, `Quot.sound` and unsafe axioms, as the census does.

Enforced (the file fails to elaborate otherwise):

* E1. For every imported `PhysProof` module that the census covered and whose source is
  unchanged since the census binding, the live union equals the census union (the empty
  union when the census lists no impure declaration of the module).
* E2. Every module of `censusUnions` is imported, and the imported `PhysProof` modules
  outside `newModules` number exactly `coverageCount`.
* E3. Mutants of the comparison are caught: one axiom dropped from the non-empty
  expectation of `{drop}`, one axiom added to the empty expectation of
  `{add}`, and the kernel filter switched off.
* E4. Positive pin: `collectAxioms` of `{pin}` contains
  that axiom.

Printed, not enforced: the live unions of the modules whose source changed since the census
(`changedModules`) and the non-empty live unions of the modules added since (`newModules`).

Not checked here: `collectAxioms` answers imported constants from per-module tables written
at export time. The census also ran a table-free kernel walk (leanprover/lean4#15226,
`table_check` with no mismatch) over the build it measured; this file does not repeat that
walk, so its values for changed and new modules rest on the tables alone. The file states
no theorem, and nothing here changes a statement, a label or a count.
-/

set_option autoImplicit false

namespace PhysProofMeta.NodeTrustLiveCheck

open Lean Elab Command

/-- The census this file re-measures (`census_id`). -/
def censusId : String :=
  "{cid}"

/-- Number of modules in the census's `coverage.modules`. -/
def coverageCount : Nat := {cov}

/-- The census union of every module with at least one impure declaration: the
non-kernel axioms in the closures of that module's declarations, as `toString` prints them. -/
def censusUnions : List (String × List String) := ["""

LEAN_BODY = """
/-- Root-imported modules on disk that the census does not cover (added since it ran). -/
def newModules : List String := {new}

/-- Covered modules whose source file changed since the census binding. -/
def changedModules : List String := {changed}

/-- The three axioms the census counts as kernel. -/
def kernelThree : List Name := [``propext, ``Classical.choice, ``Quot.sound]

/-- Each constant's first declaring module index, in import order (the census's rule). -/
def firstDeclarer (env : Environment) : Std.HashMap Name Nat := Id.run do
  let mut m : Std.HashMap Name Nat := {{}}
  for i in List.range env.header.moduleData.size do
    for n in env.header.moduleData[i]!.constNames do
      unless m.contains n do m := m.insert n i
  return m

/-- The live union of module `i`: `collectAxioms` over the constants attributed to it,
without unsafe axioms and, unless `filterKernel = false` (a mutant), without the kernel
three. Also returns the number of attributed constants. -/
def moduleUnion (decl : Std.HashMap Name Nat) (i : Nat) (filterKernel : Bool := true) :
    CoreM (List String × Nat) := do
  let env ← getEnv
  let priv := env.setExporting false
  let mut acc : Std.HashSet String := {{}}
  let mut n := 0
  for c in env.header.moduleData[i]!.constNames do
    unless decl.get? c == some i do continue
    n := n + 1
    for a in ← collectAxioms c do
      let isUnsafe := (priv.find? a).any (·.isUnsafe)
      unless isUnsafe || (filterKernel && kernelThree.contains a) do
        acc := acc.insert (toString a)
  return ((acc.toArray.qsort (· < ·)).toList, n)

/-- The names of `a` that are not in `b`. -/
def minus (a b : List String) : List String := a.filter (fun x => !b.contains x)

/-- Runs E1 to E4 and throws one error listing every failed enforced check. -/
def runCheck : CommandElabM Unit := do
  let env ← getEnv
  let decl := firstDeclarer env
  let mut fails : Array String := #[]
  let mut matched := 0
  let mut nonEmpty := 0
  let mut covered := 0
  let mut newSeen := 0
  let mut newImpure := 0
  let mut scanned := 0
  let mut seen : Std.HashSet String := {{}}
  for i in List.range env.header.moduleNames.size do
    let mod := env.header.moduleNames[i]!
    unless mod.getRoot == `PhysProof do continue
    let ms := toString mod
    seen := seen.insert ms
    let (got, n) ← liftCoreM <| moduleUnion decl i
    scanned := scanned + n
    if newModules.contains ms then
      newSeen := newSeen + 1
      unless got.isEmpty do
        newImpure := newImpure + 1
        logInfo m!"NEW {{ms}}: {{n}} constants, live union {{got}}"
      continue
    covered := covered + 1
    let want := (censusUnions.lookup ms).getD []
    let extra := minus got want
    let missing := minus want got
    if changedModules.contains ms then
      logInfo m!"CHANGED {{ms}}: {{n}} constants; live-only {{extra}}; census-only {{missing}}"
      continue
    if extra.isEmpty && missing.isEmpty then
      matched := matched + 1
      unless got.isEmpty do nonEmpty := nonEmpty + 1
    else
      fails := fails.push s!"E1 {{ms}}: live-only {{extra}}; census-only {{missing}}"
  for (m, _) in censusUnions do
    unless seen.contains m do fails := fails.push s!"E2 census module {{m}} is not imported"
  unless covered == coverageCount do
    fails := fails.push s!"E2 covered modules {{covered}} != census coverage {{coverageCount}}"
  unless newSeen == newModules.length do
    fails := fails.push s!"E2 imported new modules {{newSeen}} != listed {{newModules.length}}"
  -- E3: mutants of the comparison.
  let iDrop? := env.getModuleIdx? `{drop}
  let iAdd? := env.getModuleIdx? `{add}
  match iDrop?, iAdd? with
  | some iDrop, some iAdd =>
    let (gotD, _) ← liftCoreM <| moduleUnion decl iDrop.toNat
    let wantD := (censusUnions.lookup "{drop}").getD []
    let m1 := wantD.drop 1
    if (minus gotD m1).isEmpty && (minus m1 gotD).isEmpty then
      fails := fails.push "E3 drop-one mutant survived"
    else logInfo m!"E3 drop-one mutant killed: live-only {{minus gotD m1}}"
    let (gotA, _) ← liftCoreM <| moduleUnion decl iAdd.toNat
    let m2 := ["{pin}"]
    if (minus gotA m2).isEmpty && (minus m2 gotA).isEmpty then
      fails := fails.push "E3 add-one mutant survived"
    else logInfo m!"E3 add-one mutant killed: census-only {{minus m2 gotA}}"
    let (gotRaw, _) ← liftCoreM <| moduleUnion decl iDrop.toNat (filterKernel := false)
    if (minus gotRaw wantD).isEmpty && (minus wantD gotRaw).isEmpty then
      fails := fails.push "E3 unfiltered mutant survived"
    else logInfo m!"E3 unfiltered mutant killed: live-only {{minus gotRaw wantD}}"
  | _, _ => fails := fails.push "E3 mutant modules are not imported"
  -- E4: positive pin.
  let pin ← liftCoreM <| collectAxioms ``{pin}
  unless pin.contains ``{pin} do
    fails := fails.push "E4 pin: collectAxioms misses the axiom itself"
  unless fails.isEmpty do
    throwError "FAILED ({{fails.size}}):\\n{{"\\n".intercalate fails.toList}}"
  logInfo m!"E1 MATCH {{matched}} of {{covered}} covered modules ({{nonEmpty}} with a non-empty \\
    union; changed modules reported above); census {{censusId}}"
  logInfo m!"NEW {{newSeen}} modules added since the census, {{newImpure}} with a non-empty \\
    live union; {{scanned}} constants scanned in all"

run_cmd runCheck

end PhysProofMeta.NodeTrustLiveCheck
"""


def emit_lean(li, path):
    unions = li["unions"]
    assert unions.get(LEAN_DROP_MUTANT_MODULE), "drop mutant needs a non-empty expectation"
    assert LEAN_ADD_MUTANT_MODULE not in unions, "add mutant needs an empty expectation"
    assert LEAN_DROP_MUTANT_MODULE not in li["changed_modules"]
    assert LEAN_ADD_MUTANT_MODULE not in li["changed_modules"]
    fmt = {"cid": li["census_id"], "cov": li["coverage_count"],
           "drop": LEAN_DROP_MUTANT_MODULE, "add": LEAN_ADD_MUTANT_MODULE,
           "pin": LEAN_PIN_AXIOM}
    out = [LEAN_HEADER.format(**fmt)]
    entries = []
    for m, axs in unions.items():
        entries.append("  (" + json.dumps(m) + ", " + _lean_list(axs, 4) + ")")
    out.append("\n" + ",\n".join(entries) + "]\n")
    out.append(LEAN_BODY.format(new=_lean_list(li["new_modules"], 2),
                                changed=_lean_list(li["changed_modules"], 2), **fmt))
    text = "".join(out)
    long = [ln for ln in text.splitlines() if len(ln) > 100]
    assert not long, long[:3]
    with open(path, "w", encoding="utf-8") as fh:
        fh.write(text)


# --------------------------------------------------------------------------- self-test

def fixture():
    """A synthetic world with a known answer for every row the join can produce."""
    classified = [
        {"name": "X", "file": "PhysProof/F/AxDecl.lean", "line": 1, "level": 4},
        {"name": "placeholder", "file": "PhysProof/F/AxDecl.lean", "line": 2, "level": 5},
        {"name": "secret_axiom", "file": "PhysProof/F/AxDecl.lean", "line": 3, "level": 3},
        {"name": "Y", "file": "PhysProof/F/Other.lean", "line": 1, "level": 2},
        {"name": "placeholder", "file": "PhysProof/F/Other.lean", "line": 2, "level": 5},
    ]
    nodes = [
        {"id": "false_pure", "file": "PhysProof/F/UsesX.lean", "blockedBy": []},
        {"id": "pure", "file": "PhysProof/F/Pure.lean", "blockedBy": []},
        {"id": "native", "file": "PhysProof/F/Native.lean", "blockedBy": []},
        # A permanent admission in a 'done' node (the Table A sorry rows).
        {"id": "sorried", "file": "PhysProof/F/Sorried.lean", "blockedBy": [],
         "sorry_count": 1},
        {"id": "axdecl", "file": "PhysProof/F/Other.lean", "blockedBy": []},
        {"id": "dag", "file": "PhysProof/F/Downstream.lean", "blockedBy": ["axdecl"]},
        {"id": "mixed", "file": "PhysProof/F/Mixed.lean", "blockedBy": ["axdecl"]},
        {"id": "private", "file": "PhysProof/F/UsesSecret.lean", "blockedBy": []},
        {"id": "fresh", "file": "PhysProof/F/New.lean", "blockedBy": []},
        {"id": "audit", "file": "PhysProof/F/AuditOnly.lean", "blockedBy": ["axdecl"]},
        # sorryAx reached by import; the node's own records are all 'done', and its
        # project axiom is declared upstream along blockedBy (the wick_rotation shape).
        {"id": "sorry_import", "file": "PhysProof/F/SorryImport.lean",
         "blockedBy": ["axdecl"]},
    ]
    for n in nodes:
        n.setdefault("status", "done")
        n.setdefault("sorry_count", 0)
    sorrys = [{"file": "PhysProof/F/Sorried.lean", "status": "permanent"},
              {"file": "PhysProof/F/SorryImport.lean", "status": "done"}]
    priv = "_private.PhysProof.F.AxDecl.0.PhysProof.secret_axiom"
    native = "PhysProof.t._native.native_decide.ax_1_1"
    impure = {
        "PhysProof.X": {"module": "PhysProof.F.AxDecl", "axioms": ["PhysProof.X"]},
        "PhysProof.Foo.placeholder": {"module": "PhysProof.F.AxDecl",
                                      "axioms": ["PhysProof.Foo.placeholder"]},
        priv: {"module": "PhysProof.F.AxDecl", "axioms": [priv]},
        "PhysProof.Y": {"module": "PhysProof.F.Other", "axioms": ["PhysProof.Y"]},
        "PhysProof.Bar.placeholder": {"module": "PhysProof.F.Other",
                                      "axioms": ["PhysProof.Bar.placeholder"]},
        "PhysProof.usesX": {"module": "PhysProof.F.UsesX",
                            "axioms": ["PhysProof.X", "propext"]},
        "PhysProof.t": {"module": "PhysProof.F.Native", "axioms": [native]},
        native: {"module": "PhysProof.F.Native", "axioms": [native]},
        "PhysProof.s": {"module": "PhysProof.F.Sorried", "axioms": ["sorryAx"]},
        "PhysProof.m": {"module": "PhysProof.F.Mixed", "axioms": ["PhysProof.Foo.placeholder"]},
        "PhysProof.u": {"module": "PhysProof.F.UsesSecret", "axioms": [priv]},
        "PhysProof.si": {"module": "PhysProof.F.SorryImport",
                         "axioms": ["sorryAx", "PhysProof.Y"]},
    }
    totals = {m: {"pure": 3, "impure": 0} for m in
              ["PhysProof.F.AxDecl", "PhysProof.F.Other", "PhysProof.F.UsesX",
               "PhysProof.F.Pure", "PhysProof.F.Native", "PhysProof.F.Sorried",
               "PhysProof.F.Downstream", "PhysProof.F.Mixed", "PhysProof.F.UsesSecret",
               "PhysProof.F.SorryImport"]}
    carriers = defaultdict(list)
    for d, r in impure.items():
        for a in r["axioms"]:
            carriers[a].append(d)
    census = {"impure": impure, "module_totals": totals, "carriers": dict(carriers),
              "coverage": {"modules": sorted(totals) + ["PhysProof.F.AuditOnly"]}}
    return nodes, sorrys, classified, census


EXPECT = {
    # check name: (node, field, expected value)
    "C1 false-pure flagged at L4": ("false_pure", ("census_status", "census_level"),
                                    ("impure", 4)),
    "C2 pure node stays L1": ("pure", ("census_status", "census_level"), ("pure", 1)),
    "C3 native_decide is a lower bound 2": (
        "native", ("census_level", "census_level_is_lower_bound", "omitted_other"),
        (2, True, ["t._native.native_decide.ax_1_1"])),
    "C4 sorryAx raises to L6": ("sorried", ("census_level", "omitted_other"),
                                (6, ["sorryAx"])),
    "C5 DAG attribution is not a kernel axiom": (
        "dag", ("strat_level", "census_status", "extra_in_strat_closure"),
        (5, "pure", ["PhysProof/F/Other.lean::Y", "PhysProof/F/Other.lean::placeholder"])),
    "C6 same short name, different file": (
        "mixed", ("strat_level", "census_level", "omitted_project_axioms"),
        (5, 5, ["PhysProof/F/AxDecl.lean::placeholder"])),
    "C7 private axiom maps to its level": ("private", ("census_level", "census_status"),
                                           (3, "impure")),
    "C8 module absent from census": ("fresh", ("census_status",), ("not-in-census",)),
    "C9 declaring module agrees with itself": ("axdecl", ("strat_level", "census_level"),
                                               (5, 5)),
    "C11 command-only module is not measured": ("audit", ("strat_level", "census_status"),
                                                (5, "no-declarations")),
    "C12 own-file project axiom is not labelled 'by import'": (
        "axdecl", ("mechanism", "omitted_project_axioms"),
        ([MECH_PROJECT_LISTED], [])),
    "C13 sorryAx without an own open record is not a gate case": (
        "sorry_import",
        ("strat_level", "census_level", "own_open_sorry_record", "mechanism"),
        (5, 6, False, [MECH_SORRY_NO_GATE, MECH_PROJECT_LISTED])),
    "C14 omitted project axiom is labelled 'by import'": (
        "false_pure", ("mechanism", "listed_project_axioms"),
        ([MECH_PROJECT_IMPORT], [])),
    "C15 own permanent sorry under 'done' is a gate case": (
        "sorried", ("strat_level", "own_open_sorry_record", "mechanism"),
        (1, True, [MECH_SORRY_GATE])),
}
MUTANT_EXPECTED_KILL = {
    "module-keeps-suffix": "C1 false-pure flagged at L4",
    "native-as-kernel": "C3 native_decide is a lower bound 2",
    "plain-names": "C6 same short name, different file",
    "exact-name-only": "C7 private axiom maps to its level",
    "census-walks-dag": "C5 DAG attribution is not a kernel axiom",
    "coarse-project-label": "C12 own-file project axiom is not labelled 'by import'",
    "coarse-sorry-label": "C13 sorryAx without an own open record is not a gate case",
}


def run_checks(strat, mutant=None):
    nodes, sorrys, classified, census = fixture()
    rows, _ = dry_run(copy.deepcopy(nodes), sorrys, classified, census, strat, mutant)
    failed = []
    for name, (nid, fields, want) in EXPECT.items():
        got = tuple(rows[nid].get(f) for f in fields)
        if got != tuple(want):
            failed.append((name, got, tuple(want)))
    table_a = [r["node_id"] for r in summarize(rows)["table_a"]]
    want_a = ["sorried", "false_pure", "private", "native"]
    if table_a != want_a:
        failed.append(("C10 table A membership and order", table_a, want_a))
    return failed


def self_test(root):
    strat = load_stratifier(os.path.join(root, "scripts", "axiom-stratification.py"))
    ok = True
    base = run_checks(strat)
    print(f"baseline: {len(EXPECT) + 1} checks, {len(base)} failed")
    for f in base:
        print("  FAIL", f)
        ok = False
    for m in MUTANTS:
        try:
            failed = run_checks(strat, m)
        except Exception as e:  # a crash is not a kill
            print(f"mutant {m}: CRASHED ({type(e).__name__}: {e}) -> not a valid kill")
            ok = False
            continue
        names = [f[0] for f in failed]
        want = MUTANT_EXPECTED_KILL[m]
        verdict = "killed by intended check" if want in names else "NOT killed as intended"
        print(f"mutant {m}: {verdict}; failing checks {names}")
        for f in failed:
            if f[0] == want:
                print(f"    {f[0]}: got {f[1]!r}, want {f[2]!r}")
        ok = ok and want in names
    print("SELF-TEST", "PASS" if ok else "FAIL")
    return 0 if ok else 1


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
    ap.add_argument("--root", default=MAIN_ROOT,
                    help="checkout whose stratifier, census and .sorry-db are read")
    ap.add_argument("--out-dir", default=HERE)
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--emit-lean", metavar="PATH",
                    help="also write the live re-measure Lean file to PATH")
    args = ap.parse_args()
    root = os.path.abspath(args.root)
    if args.self_test:
        return self_test(root)
    res = real_run(root, os.path.abspath(args.out_dir))
    if args.emit_lean:
        emit_lean(res["_lean_inputs"], os.path.abspath(args.emit_lean))
    print(json.dumps({"inputs": res["inputs"]["census"], "summary": res["summary"],
                      "controls": {k: {kk: (vv if not isinstance(vv, list) else len(vv))
                                       for kk, vv in v.items()}
                                   for k, v in res["controls"].items()}},
                     indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main())
