#!/usr/bin/env python3
"""join.py: dry-run impact of landing the s919 degenerate witnesses (s1062 wave 4).

Reads, never writes, the repository's records:

  census.out (this directory)        output of LandingImpactCensus.lean (lean-check.sh)
  <main>/.sorry-db                   proof records and their cached axiom evidence
  <main>/PhysProof/Validation/HeadlineScopeLedger.lean   the 26 headline pins
  <main>/.axiom-closure-census.json  the cached per-declaration collectAxioms census
  <main>/.axiom-stratification.json  axiom levels and node trust (cached)
  <main>/.axiom-discharge-report.json, <main>/.conclusion-defeq-report.json
  <main>/META/s1062-degenerate-witness-reverify/receipt.json and
  <main>/META/s1062-transfer-sqrt-reverify/receipt.json  (witness closures, cited)
  <main>/scripts/axiom-stratification.py  (imported for its functions; main() is not run)

Writes impact.json next to this file (or --out) and prints a plain-text report.

Two landing readings are reported:
  A (additive): each witness lands as a new theorem beside its axiom. No existing
    declaration's closure moves; the new typeCheck_sound witness itself rests on IsDefEq.
  B (replacement): each axiom of L becomes a theorem (a def for the data axiom
    OSHamiltonian_axiom) of the same name and type, proved by its witness. A declaration's
    non-standard closure becomes walk(c) minus L, given that every witness's own closure lies
    inside its axiom's type closure (checked below from the cited receipts). The census numbers
    hold today's constant set fixed; constants a landing adds are not counted.

The transfer-matrix witness is the s1062 port (META/s1062-transfer-sqrt-reverify), because
the s919 file no longer compiles on Lean 4.36; the other six are the s919 witnesses.
"""
from __future__ import annotations

import argparse
import hashlib
import importlib.util
import json
import os
import re
import sys
from collections import Counter

KERNEL3 = {"propext", "Classical.choice", "Quot.sound"}
WITNESS = {  # register entry -> (receipt, witness constant), cited from sibling receipts
    "compact_simple_classification":
        ("META/s1062-degenerate-witness-reverify/receipt.json",
         "PhysProof.S919LieGutCSC.compact_simple_classification_as_stated"),
    "typeCheck_sound":
        ("META/s1062-degenerate-witness-reverify/receipt.json",
         "S919.TargetsMeta.typeCheck_sound_free"),
    "transferMatrix_spectral_square_root_exists":
        ("META/s1062-transfer-sqrt-reverify/receipt.json",
         "PhysProof.S1062TransferSqrt.transferMatrix_spectral_square_root_exists_proved"),
    "wightman_forward_tube_analyticity_axiom":
        ("META/s1062-degenerate-witness-reverify/receipt.json",
         "S919QFT.wightman_forward_tube_analyticity_provable"),
    "OSHamiltonian_axiom":
        ("META/s1062-degenerate-witness-reverify/receipt.json", "S919QFT.osHamiltonian_model"),
    "mathlib_debt_limit_cluster_decomposition":
        ("META/s1062-degenerate-witness-reverify/receipt.json",
         "S919QFT.cluster_decomposition_provable"),
    "mathlib_debt_limit_temperedness":
        ("META/s1062-degenerate-witness-reverify/receipt.json", "S919QFT.temperedness_provable"),
}


def sha256(path: str) -> str:
    with open(path, "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()


def split_csv(s: str) -> list[str]:
    return [x for x in s.split(",") if x]


def parse_census(path: str) -> dict[str, list[list[str]]]:
    rows: dict[str, list[list[str]]] = {}
    for line in open(path, encoding="utf-8"):
        line = line.rstrip("\n")
        m = re.match(r"^([A-Z_]+)\t", line)
        if not m:
            continue
        rows.setdefault(m.group(1), []).append(line.split("\t"))
    return rows


def short(n: str) -> str:
    return n.rsplit(".", 1)[-1]


def parse_ledger(path: str) -> dict[str, list[str]]:
    """The 26 ledger lines (first occurrence of each name; the negative controls come later)."""
    text = open(path, encoding="utf-8").read()
    pins: dict[str, list[str]] = {}
    for m in re.finditer(r"^headline_scope (\S+)(.*?)\(axioms := \[(.*?)\]\)", text,
                         re.S | re.M):
        name, axs = m.group(1), re.findall(r'"([^"]+)"', m.group(3))
        if name not in pins:
            pins[name] = sorted(axs)
    return pins


def parse_ledger_controls(path: str) -> list[dict]:
    """The #guard_msgs negative controls: the declaration and the axiom list each one writes."""
    text = open(path, encoding="utf-8").read()
    out = []
    for m in re.finditer(r"#guard_msgs \(whitespace := lax\) in\nheadline_scope (\S+)(.*?)"
                         r"\(axioms := \[(.*?)\]\)", text, re.S):
        out.append({"decl": m.group(1), "written": sorted(re.findall(r'"([^"]+)"', m.group(3))),
                    "grade_whole": "(grade := whole)" in m.group(2)})
    return out


def file_to_module(f: str) -> str:
    return f[:-5].replace("/", ".") if f.endswith(".lean") else f


def load_strat_module(main: str):
    spec = importlib.util.spec_from_file_location(
        "_strat", os.path.join(main, "scripts", "axiom-stratification.py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def trust_stats(ts: list[dict]) -> dict:
    n = len(ts)
    return {"nodes_total": n,
            "avg_node_trust_level": round(sum(t["trust_level"] for t in ts) / n, 2) if n else 0,
            "nodes_at_level_0_1": sum(1 for t in ts if t["trust_level"] <= 1),
            "nodes_at_level_3_plus": sum(1 for t in ts if t["trust_level"] >= 3),
            "by_trust_level": dict(sorted(Counter(t["trust_level"] for t in ts).items()))}


def main() -> int:
    ap = argparse.ArgumentParser()
    here = os.path.dirname(os.path.abspath(__file__))
    ap.add_argument("--main", default="/home/mischa/projects/PhysProof")
    ap.add_argument("--census", default=os.path.join(here, "census.out"))
    ap.add_argument("--out", default=os.path.join(here, "impact.json"))
    args = ap.parse_args()
    M = args.main
    rows = parse_census(args.census)
    checks: list[tuple[str, bool, str]] = []

    def check(name: str, ok: bool, detail: str = "") -> None:
        checks.append((name, ok, detail))

    # ---- 1. The register and the seven axioms (MetaM census) ----
    reg = rows["REGISTER"][0]
    items = reg[2].split(",")
    excluded = rows["EXCLUDED"][0][1].split(",")
    check("register has 9 entries", int(reg[1]) == 9 and len(items) == 9, reg[1])
    item = {r[1]: {"full": r[2], "module": r[3], "sort": r[4], "uparams": int(r[5]),
                   "type_axioms": split_csv(r[6]), "own_cached": split_csv(r[7])}
            for r in rows["ITEM"]}
    check("7 items resolved", len(item) == 7 and set(item) == set(items) - set(excluded))
    L = {v["full"] for v in item.values()}
    for s, v in item.items():
        check(f"{s}: cached own closure = itself + type closure",
              set(v["own_cached"]) == {v["full"]} | set(v["type_axioms"]))
    homonyms = rows.get("HOMONYM", [])

    # ---- 2. Witness closures (cited) inside each type closure ----
    witness = {}
    for s, (rel, wname) in WITNESS.items():
        rp = os.path.join(M, rel)
        rec = json.load(open(rp))
        ax = rec["axioms"][wname]
        ax = ax["axioms"] if isinstance(ax, dict) else ax
        extra = sorted(set(ax) - KERNEL3)
        inside = set(extra) <= set(item[s]["type_axioms"])
        witness[s] = {"witness": wname, "receipt": rel, "receipt_sha256": sha256(rp),
                      "receipt_base": rec.get("base"), "toolchain": rec.get("toolchain"),
                      "closure": ax, "non_standard": extra,
                      "inside_type_closure": inside}
        check(f"witness of {s}: non-standard closure inside the axiom's type closure", inside,
              ",".join(extra))

    # ---- 3. Walk vs cache ----
    mt = rows["MISMATCH_TOTAL"][0]
    check("walk = collectAxioms on every node", mt[1] == "0", f"{mt[1]} of {mt[3]} nodes")
    reach = {r[1]: {"walk": int(r[2]), "cache": int(r[3]), "walk_only": split_csv(r[4]),
                    "cache_only": split_csv(r[5])} for r in rows["REACH"]}
    for a, v in reach.items():
        check(f"reach({short(a)}): walk = cache", v["walk"] == v["cache"] and
              not v["walk_only"] and not v["cache_only"], f'{v["walk"]}/{v["cache"]}')
    g = rows["GRAPH"][0]
    graph = {"nodes": int(g[1]), "project_constants": int(g[2]), "seeds": int(g[3]),
             "edges": int(g[4])}

    # ---- 4. Dependents and the landing arithmetic ----
    deps = {}
    for r in rows["DEP"]:
        w, c = split_csv(r[4]), split_csv(r[5])
        post = [a for a in w if a not in L]
        deps[r[1]] = {"module": r[2], "kind": r[3], "walk": w, "cached": c, "post": post,
                      "in_L": r[1] in L, "reaches": sorted(set(w) & L)}
        check(f"DEP {r[1]}: walk = cache", w == c)
    others = {n: d for n, d in deps.items() if not d["in_L"]}
    by_axiom = {a: sorted(n for n, d in others.items() if a in d["reaches"]) for a in sorted(L)}
    for a in sorted(L):
        check(f"DEP rows reaching {short(a)} = REACH count", len(by_axiom[a]) == reach[a]["walk"])
    become_pure = sorted(n for n, d in others.items() if not d["post"])
    shrink = sorted(n for n, d in others.items() if d["post"])
    l_after = {n: d["post"] for n, d in deps.items() if d["in_L"]}
    census_row = rows["CENSUS"][0]
    census = {"project_constants": int(census_row[1]), "pure_before": int(census_row[2]),
              "impure_before": int(census_row[3]), "pure_after_B": int(census_row[4]),
              "impure_after_B": int(census_row[5])}
    check("census delta = pure dependents + L axioms with empty type closure",
          census["pure_after_B"] - census["pure_before"] ==
          len(become_pure) + sum(1 for v in l_after.values() if not v))
    other_axioms_shrinking = sorted(n for n, d in others.items() if d["kind"] == "axiom")

    # ---- 5. Cached census (.axiom-closure-census.json) vs the walk ----
    cc = json.load(open(os.path.join(M, ".axiom-closure-census.json")))
    cached_census = {"generated": cc.get("generated"), "scanned": cc.get("scanned"),
                     "pure": cc.get("pure"), "impure_count": cc.get("impure_count"),
                     "table_check_mismatches": len(cc.get("table_check", {}).get("mismatches", [])),
                     "carriers": {}}
    for a in sorted(L):
        car = set(cc["carriers"].get(a, []))
        mine = set(by_axiom[a]) | {a}
        cached_census["carriers"][a] = {"cached": len(car), "walk_incl_axiom": len(mine),
                                        "cached_only": sorted(car - mine),
                                        "walk_only": sorted(mine - car)}
        check(f"cached census carriers({short(a)}) = walk", car == mine,
              f"{len(car)} vs {len(mine)}")

    # ---- 6. Headline scope ledger ----
    ledger_path = os.path.join(M, "PhysProof/Validation/HeadlineScopeLedger.lean")
    pins = parse_ledger(ledger_path)
    check("ledger has 26 pinned lines", len(pins) == 26, str(len(pins)))
    heads = {r[1]: {"walk": split_csv(r[2]), "cached": split_csv(r[3])} for r in rows["HEADLINE"]}
    check("HEADLINE rows = ledger names", set(heads) == set(pins))
    headline = {}
    for h, pin in pins.items():
        w = heads[h]["walk"]
        check(f"pin {short(h)} = walk = cache", sorted(w) == pin and heads[h]["cached"] == w)
        post = sorted(a for a in w if a not in L)
        headline[h] = {"pinned": pin, "walk": w, "post_B": post,
                       "must_edit_under_B": bool(set(pin) & L)}
    split = lambda key: (sum(1 for v in headline.values() if not v[key]),  # noqa: E731
                         sum(1 for v in headline.values() if v[key]))
    distinct = lambda key: sorted({a for v in headline.values() for a in v[key]})  # noqa: E731
    controls = []
    for c in parse_ledger_controls(ledger_path):
        w = heads[c["decl"]]["walk"]
        post = sorted(a for a in w if a not in L)
        before_msg = ("footprint" if sorted(w) != c["written"] else
                      ("whole" if c["grade_whole"] and w else "none"))
        after_msg = ("footprint" if post != c["written"] else
                     ("whole" if c["grade_whole"] and post else "none"))
        # The footprint message prints the closure and both differences; it is unchanged
        # exactly when the closure and the written list are unchanged.
        changes = (before_msg != after_msg) or (w != post)
        controls.append({"decl": c["decl"], "written": c["written"], "closure_before": w,
                         "closure_after_B": post, "error_before": before_msg,
                         "error_after_B": after_msg, "expected_message_changes": changes})

    # ---- 7. .sorry-db ----
    db = json.load(open(os.path.join(M, ".sorry-db")))
    entries = db["sorrys"]
    by_mod_short: dict[tuple[str, str], list[str]] = {}
    for n, d in deps.items():
        by_mod_short.setdefault((d["module"], short(n)), []).append(n)
    sorry_rows = []
    joined = set()
    for e in entries:
        ex = sorted(e.get("proof_evidence_extra_axioms") or [])
        key = (file_to_module(e.get("file", "")), e.get("decl_name", ""))
        hit = by_mod_short.get(key, [])
        if not (set(ex) & L) and not hit:
            continue
        dn = hit[0] if len(hit) == 1 else None
        joined.update(hit)
        post = sorted(a for a in ex if a not in L)
        sorry_rows.append({
            "name": e["name"], "file": e.get("file"), "status": e.get("status"),
            "proof_kind": e.get("proof_kind"), "provenance": e.get("provenance"),
            "evidence_status": e.get("proof_evidence_status"), "extra_axioms": ex,
            "decl": dn, "walk": deps[dn]["walk"] if dn else None,
            "evidence_matches_walk": (deps[dn]["walk"] == ex) if dn else None,
            "extra_after_B": post,
            "evidence_flips_to_pure_under_B": bool(ex) and not post})
    for r in sorry_rows:
        check(f"sorry-db {r['name']}: joined to one DEP row", r["decl"] is not None)
        check(f"sorry-db {r['name']}: cached evidence = walk", bool(r["evidence_matches_walk"]))
    ev_before = Counter(e.get("proof_evidence_status") for e in entries)
    flips = [r for r in sorry_rows if r["evidence_flips_to_pure_under_B"]]
    ev_after = Counter(ev_before)
    for r in flips:
        ev_after[r["evidence_status"]] -= 1
        ev_after["pure-kernel-census"] += 1
    kinds_flips = Counter(r["proof_kind"] for r in flips)
    stale_now_axiom = [r for r in sorry_rows if r["provenance"] == "axiomatized"]
    dis = json.load(open(os.path.join(M, ".axiom-discharge-report.json")))
    dis_L = [f for f in dis["findings"] if f["axiom"].rsplit(".", 1)[-1] in item]
    cdf = json.load(open(os.path.join(M, ".conclusion-defeq-report.json")))
    cdf_L = [{"theorem": f.get("theorem"), "severity": f.get("severity"),
              "axioms": f.get("axiom")} for f in cdf.get("findings", [])
             if any(p in item for p in str(f.get("axiom", "")).split("+"))]
    unjoined_deps = sorted(n for n in others if n not in joined)

    # ---- 8. Stratification and node trust (functions of scripts/axiom-stratification.py) ----
    strat_cached = json.load(open(os.path.join(M, ".axiom-stratification.json")))
    cwd = os.getcwd()
    try:
        os.chdir(M)
        mod = load_strat_module(M)
        raw = mod.find_all_axioms()
        classified = []
        for ax in raw:
            level, reason = mod.classify_axiom(ax)
            classified.append({"name": ax["name"], "file": ax["file"], "level": level,
                               "reason": reason})
        nodes, sorrys = mod.load_sorry_db()
        ts0 = mod.compute_trust_scores(nodes, classified, sorrys)
        post_cls = [a for a in classified if a["name"] not in item]
        ts1 = mod.compute_trust_scores(nodes, post_cls, sorrys)
    finally:
        os.chdir(cwd)
    lvl = lambda cl: dict(sorted(Counter(str(a["level"]) for a in cl).items()))  # noqa: E731
    proj_axioms = sorted(r[1] for r in rows["PROJECT_AXIOM"])
    check("PROJECT_AXIOMS count = rows", int(rows["PROJECT_AXIOMS"][0][1]) == len(proj_axioms))
    # Source names are as declared (namespace omitted); each must be the dotted suffix of
    # exactly one kernel name, and the two lists must have the same length.
    suffix_hits = {a["name"]: [k for k in proj_axioms if k == a["name"] or
                               k.endswith("." + a["name"])] for a in classified}
    names_agree = (len(classified) == len(proj_axioms) and
                   all(len(v) == 1 for v in suffix_hits.values()) and
                   len({v[0] for v in suffix_hits.values()}) == len(proj_axioms))
    strat = {
        "source_regex_axioms": len(classified), "kernel_project_axioms": len(proj_axioms),
        "names_agree": names_agree,
        "by_level_before": lvl(classified), "by_level_after_B": lvl(post_cls),
        "avg_axiom_level_before": round(sum(a["level"] for a in classified) /
                                        len(classified), 2),
        "avg_axiom_level_after_B": round(sum(a["level"] for a in post_cls) / len(post_cls), 2),
        "levels_of_L": {a["name"]: a["level"] for a in classified if a["name"] in item},
        "cached_by_level": strat_cached["stats"]["by_level"],
        "trust_before": trust_stats(ts0), "trust_after_B": trust_stats(ts1),
        "cached_trust": {k: strat_cached["stats"][k] for k in
                         ("nodes_total", "avg_node_trust_level", "nodes_at_level_0_1",
                          "nodes_at_level_3_plus")},
        "nodes_changing_trust": sorted(
            (a["node_id"], a["trust_level"], b["trust_level"])
            for a, b in zip(ts0, ts1) if a["trust_level"] != b["trust_level"]),
    }
    check("source census and kernel census name the same project axioms", strat["names_agree"])
    check("recomputed by_level = cached", strat["by_level_before"] == strat["cached_by_level"])
    check("recomputed trust = cached",
          all(strat["trust_before"][k] == strat["cached_trust"][k]
              for k in strat["cached_trust"]))

    # ---- 9. Planted control rows and the two real landed twins ----
    planted = [r[1:] for r in rows.get("PLANTED", [])]
    twins = [{"axiom": r[1], "twin": r[2], "predicted": split_csv(r[3]),
              "landed": split_csv(r[4])} for r in rows.get("TWIN", [])]
    for t in twins:
        check(f"real twin of {short(t['axiom'])}: predicted = landed",
              t["predicted"] == t["landed"] == item[short(t["axiom"])]["type_axioms"])
    check("two real twins", len(twins) == 2)

    # ---- 10. In-tree ledgers (lengths now; lengths if the L names leave the live lists) ----
    ledgers = {}
    for r in rows.get("LEDGER", []):
        members = split_csv(r[3])
        live_list = r[1] not in ("retiredMathlibDebtItems", "mathlibDebtItems",
                                 "frontierResearchItems")
        after = int(r[2]) - (len(members) if live_list else 0)
        if r[1] == "retiredMathlibDebtItems":
            # Repository convention for a retired Mathlib-debt axiom (MathLibDebt.lean:2069):
            # it moves from the active to the retired list; mathlibDebtItems keeps the string.
            after = int(r[2]) + len([m for m in split_csv(
                next(x for x in rows["LEDGER"] if x[1] == "activeMathlibDebtItems")[3])])
        ledgers[r[1]] = {"length": int(r[2]), "L_members": members, "length_after_B": after}
    check("ledger allLiveAxiomItems lists all 7", len(ledgers["allLiveAxiomItems"]["L_members"])
          == 7)

    impact = {
        "decision": "s919-degenerate-restatement-queue",
        "L": sorted(L), "excluded": excluded, "items": item, "homonyms": homonyms,
        "graph": graph, "reach": reach, "witness_closures_cited": witness,
        "dependents": deps, "dependents_by_axiom": by_axiom,
        "B": {
            "project_axioms": {"before": len(proj_axioms),
                               "after": len(set(proj_axioms) - L),
                               "native_decide_auxiliaries": int(rows["PROJECT_AXIOMS"][0][2])},
            "L_axioms_closure_after": l_after,
            "dependents_total": len(others),
            "dependents_by_module": dict(sorted(Counter(d["module"] for d in
                                                        others.values()).items())),
            "dependents_by_kind": dict(sorted(Counter(d["kind"] for d in others.values()).items())),
            "dependents_becoming_pure": become_pure,
            "dependents_shrinking": {n: others[n]["post"] for n in shrink},
            "other_axioms_whose_closure_shrinks": other_axioms_shrinking,
            "census": census,
            "headline": {
                "split_pure_vs_axiom_before": split("pinned"),
                "split_pure_vs_axiom_after": split("post_B"),
                "distinct_axioms_before": distinct("pinned"),
                "distinct_axioms_after": distinct("post_B"),
                "lines_to_edit": sorted(h for h, v in headline.items()
                                        if v["must_edit_under_B"]),
                "negative_controls": controls,
            },
            "sorry_db": {
                "rows": sorry_rows,
                "evidence_status_before": dict(ev_before),
                "evidence_status_after": dict(ev_after),
                "flips_by_proof_kind": dict(kinds_flips),
                "stale_now_axiom_entries": [r["name"] for r in stale_now_axiom],
                "axiom_discharge_findings_naming_L": dis_L,
                "conclusion_defeq_findings_naming_L": cdf_L,
                "dependents_without_sorry_db_entry": unjoined_deps,
            },
            "stratification": strat,
        },
        "headline_lines": headline,
        "cached_census": cached_census,
        "planted": planted, "real_twins": twins, "ledgers": ledgers,
        "checks": [{"check": c, "ok": ok, "detail": d} for c, ok, d in checks],
        "inputs": {p: sha256(os.path.join(M, p)) for p in (
            ".sorry-db", ".axiom-closure-census.json", ".axiom-stratification.json",
            ".axiom-discharge-report.json", ".conclusion-defeq-report.json",
            "PhysProof/Validation/HeadlineScopeLedger.lean",
            "PhysProof/Axioms/DegenerateStatements.lean")} | {
            "census.out": sha256(args.census)},
    }
    with open(args.out, "w", encoding="utf-8") as f:
        json.dump(impact, f, indent=1, sort_keys=True)
        f.write("\n")

    # ---- report ----
    bad = [c for c in checks if not c[1]]
    print(f"checks: {len(checks)} run, {len(bad)} failed")
    for c in bad:
        print(f"  FAILED {c[0]} {c[2]}")
    print(f"graph: {graph}")
    print(f"walk vs collectAxioms: {mt[1]} mismatches over {mt[3]} nodes")
    for a in sorted(L):
        print(f"  {a}: {len(by_axiom[a])} dependents; type closure "
              f"{item[short(a)]['type_axioms'] or '[]'}")
    print(f"B: project axioms {impact['B']['project_axioms']}")
    print(f"B: {len(others)} dependents; {len(become_pure)} become kernel-pure; "
          f"{len(shrink)} keep other axioms")
    print(f"B: census pure {census['pure_before']} -> {census['pure_after_B']}, "
          f"impure {census['impure_before']} -> {census['impure_after_B']}")
    hb = impact["B"]["headline"]
    print(f"B: headline split (pure, axiom) {hb['split_pure_vs_axiom_before']} -> "
          f"{hb['split_pure_vs_axiom_after']}; distinct {len(hb['distinct_axioms_before'])} -> "
          f"{len(hb['distinct_axioms_after'])}; lines to edit {len(hb['lines_to_edit'])}; "
          f"controls whose expected message changes "
          f"{sum(1 for c in controls if c['expected_message_changes'])} of {len(controls)}")
    print(f"B: sorry-db rows touched {len(sorry_rows)}; evidence flips to pure {len(flips)} "
          f"{dict(kinds_flips)}; evidence {dict(ev_before)} -> {dict(ev_after)}")
    print(f"B: stratification by_level {strat['by_level_before']} -> "
          f"{strat['by_level_after_B']}; trust {strat['trust_before']} -> "
          f"{strat['trust_after_B']}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
