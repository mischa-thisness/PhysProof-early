#!/usr/bin/env python3
"""detect-warrant-empty.py — the missing honest-count axis (s887, reform R2).

THE GAP THIS CLOSES. A theorem whose transitive axiom closure contains a
KERNEL-REFUTED axiom establishes nothing: its warrant is void even though
its proof body does real work. Every existing detector is blind to this by
construction — the four proof-FORM detectors read the proof, `.contagion-db`
tracks only `sorryAx`, and `.audit-db` grades which axioms, never whether one
is known-false. s821 said it flatly: "A theorem whose closure contains a
refuted axiom is `genuine` to every detector the project runs." s826 named
the missing bucket and it stayed prose. This detector is the bucket's
measurement instrument.

WHAT IT DOES. Joins `.refuted-axioms.json` (the registry of currently-
declared, kernel-refuted axioms — each entry names its refutation theorem)
against `.axiom-closure-census.json` (the whole-environment `collectAxioms`
sweep). Output: every declaration carrying a registry axiom, split into
  - `carriers`             — all of them (raw blast radius), and
  - `headline_contamination` — the subset that is a `.sorry-db` done entry
                               classified `genuine` (the honest-count leak).
Machine copy: `.warrant-empty-report.json`.

REPORT-FORM ONLY — never a gate (the never-gate-on-first-run rule; wiring a
gate is part of the D3 taxonomy decision, `prop-2026-08-20-002` + sibling).
Exit 0 always except --self-test failures, missing/unreadable census or
registry files, and malformed raw census carrier/module-total records, which
exit 2 (cannot-tell is never compliant — the verify-docs-read convention).
Registry and sorry-db shapes and nonoperational census metadata are not fully
validated by this consumer. A structurally readable STALE census is still
reported, under a banner, as retained observations rather than current evidence.
Current status requires the strict content-bound census and pure sibling; mtime
agreement is diagnostic only. This report does not establish a source rebuild,
external-kernel acceptance or physical truth.

DENOMINATORS (s788: report the denominator or the numerator is meaningless):
census age, declarations scanned, registry size are all printed and recorded.

s905 additions (prop-2026-08-12-014, the parts its closure half did not cover):
These describe the historical instrument; timestamp freshness is now only a
diagnostic alongside strict content-bound status.
  - FRESHNESS BY MTIME. The age rule alone missed the s905 instrument
    finding: a 9-day-old census, predating that day's deletions, listed ten
    deleted declarations as live carriers under no banner at all. The census
    now counts as fresh only when its `lean_max_mtime` equals the tree's (the
    census's own cache key, read via axiom-closure-census.lean_max_mtime).
    Otherwise a STALE banner prints and `census_fresh` is recorded as false.
  - BY MODULE (fraction). Actionable carriers / all declarations of the
    module (census `module_totals`), ranked by fraction. The denominator is
    reported unavailable, never fabricated, when the census predates it.
  - REGISTRY CONSISTENCY (advisory; never edits the registry). It is read off
    the CENSUS, not a grep, because a retired axiom's name can survive in a
    docstring (ScalarField.lean). A STALE MEMBER is an active registry name
    that is no census self-carrier. An UNREGISTERED CANDIDATE is a census
    `*_yields_false` / `*_refuted` name whose stem (after stripping
    `_hypothesis`, `_general`, `_axiom`), or the stem + `_axiom`, is a declared
    axiom (a census self-carrier) that the registry does not list.

Refutation theorems themselves legitimately carry the axiom (they refute it
in hypothesis form and are `assert_not_axiom`-pinned, s800) — they are
listed under `carriers` but tagged `is_refutation_artifact` by name match
against the registry's `refutation` text, so the actionable count excludes
them without hiding them.

Usage:
  python3 scripts/detect-warrant-empty.py            # report
  python3 scripts/detect-warrant-empty.py --json     # machine output to stdout
  python3 scripts/detect-warrant-empty.py --self-test
"""

from __future__ import annotations

import argparse
import datetime
import importlib.util
import json
import sys
from pathlib import Path
from typing import Dict, Iterable, List, Optional, Set, Tuple

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _warrant_lib import (  # noqa: E402  (shared with classify-proof-kind.py, s888)
    axiom_matches, carrier_map, module_contamination, registry_axiom_names)

REPO_ROOT = Path(__file__).resolve().parent.parent

REGISTRY_PATH = REPO_ROOT / ".refuted-axioms.json"
CENSUS_PATH = REPO_ROOT / ".axiom-closure-census.json"
PURE_PATH = REPO_ROOT / ".axiom-closure-pure.json"
SORRY_DB_PATH = REPO_ROOT / ".sorry-db"
REPORT_PATH = REPO_ROOT / ".warrant-empty-report.json"

# A census older than this many days gets a loud staleness banner (it is
# still used — a stale measurement beats none — but the banner is mandatory).
CENSUS_STALE_DAYS = 14

REFUTATION_SUFFIXES = ("_yields_false", "_refuted")
STEM_STRIP = ("_hypothesis", "_general", "_axiom")


def _load_json(path: Path):
    with open(path, encoding="utf-8") as fh:
        return json.load(fh)


def census_freshness(census: Dict, tree_mtime: Optional[float]) -> Optional[bool]:
    """Legacy timestamp comparison only; never establishes current evidence."""
    if not isinstance(census, dict):
        return None
    cm = census.get("lean_max_mtime")
    if cm is None or not tree_mtime:
        return None
    try:
        return abs(float(cm) - float(tree_mtime)) < 1e-6
    except (TypeError, ValueError, OverflowError):
        return None


def _unverified(reason: str) -> Dict:
    return {"current": False, "status": "unverified", "reasons": [reason]}


def _status_or_unverified(status) -> Dict:
    if (not isinstance(status, dict) or type(status.get("current")) is not bool
            or status.get("status") != ("current" if status["current"] else "unverified")
            or not isinstance(status.get("reasons"), list)
            or not all(isinstance(reason, str) for reason in status["reasons"])
            or status["current"] and status["reasons"]):
        return _unverified("strict census status is unavailable or malformed")
    return status


def _reportable_census(census) -> bool:
    """A legacy raw census may be reported, but malformed counts are not zeros."""
    if not isinstance(census, dict) or not isinstance(census.get("impure"), dict):
        return False
    if not all(isinstance(name, str) and name and isinstance(row, dict)
               and isinstance(row.get("axioms"), list)
               and all(isinstance(ax, str) and ax for ax in row["axioms"])
               and (row.get("module") is None or isinstance(row["module"], str))
               for name, row in census["impure"].items()):
        return False
    totals = census.get("module_totals")
    return totals is None or (isinstance(totals, dict) and all(
        isinstance(name, str) and isinstance(row, dict)
        and all(type(row.get(key)) is int and row[key] >= 0 for key in ("pure", "impure"))
        for name, row in totals.items()))


def refutation_stem(short: str) -> Optional[str]:
    """`X_hypothesis_yields_false` → `X`; None when not refutation-shaped."""
    for suf in REFUTATION_SUFFIXES:
        if short.endswith(suf) and len(short) > len(suf):
            stem = short[:-len(suf)]
            break
    else:
        return None
    changed = True
    while changed:
        changed = False
        for s in STEM_STRIP:
            if stem.endswith(s) and len(stem) > len(s):
                stem = stem[:-len(s)]
                changed = True
    return stem


def registry_consistency(registry: Dict, census: Dict,
                         pure_names: Optional[Iterable[str]],
                         pure_note: str = "") -> Dict:
    """Advisory registry-vs-census check. `pure_names=None` means the pure
    half cannot be read: impure names are still checked, and the result says
    'cannot tell' for the rest instead of reporting a silent zero."""
    impure = census.get("impure", {}) or {}
    # An axiom carries itself; no theorem does. Self-carriers are the
    # census's declared axioms.
    self_carriers: Dict[str, List[str]] = {}
    for decl, rec in impure.items():
        if decl in (rec.get("axioms") or []):
            self_carriers.setdefault(decl.split(".")[-1], []).append(decl)
    all_self = [d for ds in self_carriers.values() for d in ds]
    active = registry_axiom_names(registry)
    stale = [n for n in active if not any(axiom_matches(d, n) for d in all_self)]
    registered = {n.split(".")[-1] for n in active}

    names = list(impure) + list(pure_names or [])
    seen: Set[Tuple[str, str]] = set()
    candidates: List[Dict] = []
    for full in sorted(names):
        stem = refutation_stem(full.split(".")[-1])
        if stem is None:
            continue
        for cand in (stem, stem + "_axiom"):
            if cand in self_carriers and cand not in registered \
                    and (full, cand) not in seen:
                seen.add((full, cand))
                candidates.append({"refutation": full, "axiom": cand,
                                   "axiom_decls": sorted(self_carriers[cand])})
    return {
        "stale_members": stale,
        "unregistered_candidates": candidates,
        "pure_names_available": pure_names is not None,
        "pure_note": pure_note,
        "names_checked": len(names),
    }


def analyze(registry: Dict, census: Dict, sorry_db: Optional[Dict],
            tree_mtime: Optional[float] = None,
            pure_names: Optional[Iterable[str]] = None,
            pure_note: str = "",
            strict_status: Optional[Dict] = None) -> Dict:
    reg_names = [a["name"] for a in registry.get("axioms", []) if a.get("name")]

    # Carrier computation + artifact tagging live in scripts/_warrant_lib.py
    # (shared with classify-proof-kind.py's warrant_empty bucket, s888 D3a).
    # The s887 prose-substring artifact rule mis-tagged `integralBounded` (a
    # real carrier, mentioned in the prose) and missed the actual refutation
    # theorems; the registry now names them structurally (`refutation_decls`
    # / `refutation_namespaces`).
    carriers: List[Dict] = [
        {"decl": decl, **rec}
        for decl, rec in carrier_map(registry, census).items()
    ]
    carriers.sort(key=lambda c: c["decl"])

    # Join against the honest count. Since the s888 taxonomy landing the
    # classifier itself buckets these as `warrant_empty`, so the join accepts
    # BOTH `genuine` (a new leak — the tripwire this report becomes) and
    # `warrant_empty` (the bucketed population, reported for continuity).
    # Refutation artifacts are excluded — a refutation theorem legitimately
    # carries the axiom and its warrant is NOT empty.
    headline: List[Dict] = []
    if sorry_db:
        genuine_done: Dict[str, Dict] = {}
        for s in sorry_db.get("sorrys", []):
            if s.get("status") == "done" and \
                    s.get("proof_kind") in ("genuine", "warrant_empty"):
                for key in ("decl_name", "name"):
                    n = str(s.get(key) or "").strip()
                    n = n.split()[-1] if n else n  # strip 'theorem ' prefixes
                    if n:
                        genuine_done[n] = s
        for c in carriers:
            if c["is_refutation_artifact"]:
                continue
            short = c["decl"].split(".")[-1]
            if short in genuine_done:
                headline.append({
                    "decl": c["decl"],
                    "sorry_db_name": genuine_done[short].get("name"),
                    "proof_kind": genuine_done[short].get("proof_kind"),
                    "refuted_axioms": c["refuted_axioms"],
                })

    actionable = [c for c in carriers if not c["is_refutation_artifact"]]
    mtime_fresh = census_freshness(census, tree_mtime)
    strict_status = _status_or_unverified(strict_status)
    fresh_val = strict_status["current"] is True
    status_label = strict_status["status"]
    status_reasons = strict_status["reasons"]
    return {
        "generated": datetime.datetime.now(datetime.timezone.utc)
                     .strftime("%Y-%m-%dT%H:%M:%SZ"),
        "registry_size": len(reg_names),
        "registry_axioms": reg_names,
        "census_generated": census.get("generated"),
        "census_scanned": census.get("scanned"),
        "census_lean_max_mtime": census.get("lean_max_mtime"),
        "tree_lean_max_mtime": tree_mtime,
        "census_fresh": fresh_val,
        "census_mtime_matches": mtime_fresh,
        "census_status": status_label,
        "census_reasons": status_reasons,
        "count_scope": "recorded census observations; current only when census_fresh is true",
        "source_to_artifact_correspondence": "not-established-by-census",
        "carrier_count": len(carriers),
        "actionable_count": len(actionable),
        "headline_contamination_count": len(headline),
        "headline_contamination": headline,
        "module_totals_available": isinstance(census.get("module_totals"), dict),
        "by_module": module_contamination(registry, census),
        "registry_consistency": registry_consistency(registry, census,
                                                     pure_names, pure_note),
        "carriers": carriers,
    }


def _census_age_days(census: Dict) -> Optional[float]:
    gen = census.get("generated")
    if not gen:
        return None
    try:
        ts = datetime.datetime.fromisoformat(str(gen).replace("Z", "+00:00"))
        now = datetime.datetime.now(datetime.timezone.utc)
        return (now - ts).total_seconds() / 86400.0
    except (TypeError, ValueError, OverflowError):
        return None


def _census_module():
    try:
        spec = importlib.util.spec_from_file_location(
            "axiom_closure_census",
            Path(__file__).resolve().parent / "axiom-closure-census.py")
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        return mod
    except Exception:  # noqa: BLE001 — cannot-tell, reported as such
        return None


def _tree_lean_max_mtime() -> Optional[float]:
    """The census's own cache key, computed by the census script itself
    (imported, as build-proof-atlas.py does), so the two cannot drift."""
    mod = _census_module()
    if mod is None:
        return None
    try:
        return mod.lean_max_mtime() or None
    except Exception:  # noqa: BLE001 — cannot-tell, reported as such
        return None


def _strict_census_status(census, pure=None) -> Dict:
    mod = _census_module()
    if mod is None or not hasattr(mod, "census_status"):
        return _unverified("census_status evaluator is unavailable")
    try:
        # Explicit None is missing input, never permission to reload another file.
        return _status_or_unverified(mod.census_status(census, pure, root=REPO_ROOT))
    except Exception:  # noqa: BLE001
        return _unverified("census_status evaluation failed")


def _load_pure_names(census: Dict) -> Tuple[Optional[List[str]], str, Optional[Dict]]:
    try:
        pure = _load_json(PURE_PATH)
    except (OSError, ValueError):
        return None, f"{PURE_PATH.name} absent or unreadable", _strict_census_status(census, None)
    if not isinstance(pure, dict):
        return None, f"{PURE_PATH.name} malformed (expected object)", _unverified("pure sibling is not an object")
    strict = _strict_census_status(census, pure)
    if strict["current"] is not True:
        reasons = "; ".join(strict.get("reasons") or ["unverified"])
        return None, f"{PURE_PATH.name} unverified ({reasons})", strict
    names = pure.get("pure_names")
    if not isinstance(names, list) or not all(isinstance(n, str) and n for n in names) or len(set(names)) != len(names):
        return None, f"{PURE_PATH.name} malformed names", _unverified("pure names are malformed")
    return list(names), f"{PURE_PATH.name} current content-bound pair", strict


def _utc(ts: Optional[float]) -> str:
    if not ts:
        return "unknown"
    try:
        return datetime.datetime.fromtimestamp(float(ts), datetime.timezone.utc) \
            .strftime("%Y-%m-%d %H:%M UTC")
    except (TypeError, ValueError, OverflowError, OSError):
        return "unknown"


def run(json_out: bool) -> int:
    try:
        registry = _load_json(REGISTRY_PATH)
    except (OSError, ValueError) as e:
        print(f"warrant-empty: cannot read {REGISTRY_PATH.name}: {e}", file=sys.stderr)
        return 2
    try:
        census = _load_json(CENSUS_PATH)
    except (OSError, ValueError) as e:
        print(f"warrant-empty: cannot read {CENSUS_PATH.name}: {e} — "
              "cannot-tell is not compliant", file=sys.stderr)
        return 2
    if not _reportable_census(census):
        print("warrant-empty: malformed census carrier/count schema — cannot tell", file=sys.stderr)
        return 2
    try:
        sorry_db = _load_json(SORRY_DB_PATH)
    except (OSError, ValueError):
        sorry_db = None  # degraded: raw carriers still reported

    pure_names, pure_note, strict_status = _load_pure_names(census)
    report = analyze(registry, census, sorry_db, tree_mtime=_tree_lean_max_mtime(),
                     pure_names=pure_names, pure_note=pure_note,
                     strict_status=strict_status)
    try:
        with open(REPORT_PATH, "w", encoding="utf-8") as fh:
            json.dump(report, fh, indent=2)
            fh.write("\n")
    except OSError as e:
        print(f"warrant-empty: could not write report: {e}", file=sys.stderr)

    if json_out:
        print(json.dumps(report, indent=2))
        return 0

    age = _census_age_days(census)
    age_s = f"{age:.1f}d old" if age is not None else "age unknown"
    stale = age is not None and age > CENSUS_STALE_DAYS
    print(f"warrant-empty: registry {report['registry_size']} axiom(s) × census "
          f"{report['census_scanned']} decls ({age_s}"
          f"{' — STALE, re-run make axiom-carriers' if stale else ''})")
    if report["census_fresh"] is False:
        print("  UNVERIFIED CENSUS: " + "; ".join(report["census_reasons"]) +
              ". Counts below are retained census observations, not current evidence; "
              "re-run `make axiom-carriers`.")
    elif report["census_fresh"] is None:
        print("  census freshness: cannot tell (no lean_max_mtime in the census, "
              "or the tree mtime is unreadable)")
    print(f"  carriers: {report['carrier_count']} "
          f"({report['actionable_count']} actionable + "
          f"{report['carrier_count'] - report['actionable_count']} refutation artifacts)")
    print(f"  headline contamination (done+genuine in .sorry-db): "
          f"{report['headline_contamination_count']}")
    for h in report["headline_contamination"]:
        print(f"    - {h['decl']}  [{', '.join(h['refuted_axioms'])}]")
    if report["carrier_count"] and not report["headline_contamination_count"]:
        print("  (no tracked done+genuine entry carries a refuted axiom; the "
              "actionable carriers are untracked declarations — the census "
              "list in .warrant-empty-report.json is the work queue)")

    if report["by_module"]:
        print("  by module (fraction = actionable carriers / module declarations):")
        for r in report["by_module"]:
            frac = "    n/a" if r["fraction"] is None else f"{r['fraction']:7.3f}"
            den = "?" if r["total_decls"] is None else str(r["total_decls"])
            art = (f"  (+{r['artifact_carriers']} refutation artifact"
                   f"{'s' if r['artifact_carriers'] != 1 else ''})"
                   if r["artifact_carriers"] else "")
            print(f"    {frac}  {r['actionable_carriers']:>3}/{den:<5} {r['module']}{art}")
        if not report["module_totals_available"]:
            print("    (denominator unavailable: the census predates module_totals "
                  "— re-run `make axiom-carriers`)")

    rc = report["registry_consistency"]
    print("  registry consistency (advisory; this detector never edits the registry):")
    print(f"    stale members (registered, not a declared axiom in the census): "
          f"{', '.join(rc['stale_members']) or 'none'}")
    cands = rc["unregistered_candidates"]
    scope = ("" if rc["pure_names_available"] else
             f"  [pure-kernel names: CANNOT TELL — {rc['pure_note']}; "
             f"impure names only]")
    print(f"    unregistered refutation candidates: {len(cands) or 'none'}{scope}")
    for c in cands:
        print(f"      - {c['axiom']} is declared and unregistered; "
              f"refutation-shaped: {c['refutation']}")
    return 0


# ── self-test: planted fixtures, both directions + mutation controls ──────
def self_test() -> int:
    # Legacy registry shape (no refutation_decls): prose fallback governs.
    reg = {"axioms": [{"name": "bad_axiom",
                       "refutation": "bad_axiom_refuted (s000)"}]}
    census = {
        "generated": "2026-08-26T00:00:00+00:00",
        "scanned": 4,
        "impure": {
            "P.Q.carrier_theorem": {"module": "P.Q", "axioms": ["P.Q.bad_axiom"]},
            "P.Q.bad_axiom_refuted": {"module": "P.Q", "axioms": ["P.Q.bad_axiom"]},
            "P.Q.clean_theorem": {"module": "P.Q", "axioms": ["sorryAx"]},
            "P.Q.suffix_trap_notbad_axiom": {"module": "P.Q",
                                             "axioms": ["P.Q.notbad_axiom"]},
        },
    }
    sdb = {"sorrys": [
        {"name": "theorem carrier_theorem", "decl_name": "carrier_theorem",
         "status": "done", "proof_kind": "genuine"},
        {"name": "theorem clean_theorem", "decl_name": "clean_theorem",
         "status": "done", "proof_kind": "genuine"},
    ]}

    failures = 0

    def check(label: str, cond: bool, why: str):
        nonlocal failures
        failures += 0 if cond else 1
        print(f"  {'PASS' if cond else 'FAIL'}  {label:22s} ({why})")

    r = analyze(reg, census, sdb)
    check("planted-carrier", r["carrier_count"] == 2,
          "carrier + refutation artifact are found, suffix-trap is not")
    check("artifact-tagged", r["actionable_count"] == 1,
          "the refutation theorem is tagged, not hidden (prose fallback)")
    check("headline-join", r["headline_contamination_count"] == 1
          and r["headline_contamination"][0]["decl"] == "P.Q.carrier_theorem",
          "done+genuine carrier reaches the headline bucket; clean one does not")
    check("dot-boundary", all("suffix_trap" not in c["decl"] for c in r["carriers"]),
          "notbad_axiom must NOT match bad_axiom (dot-boundary suffix rule)")

    # ── s888 structured-registry fixtures (the integralBounded regression) ──
    # A carrier whose name is MENTIONED in the refutation prose must NOT be
    # tagged an artifact when the entry names its refutation decls
    # structurally; the actual refutation theorem, a namespace member, and
    # the registry axiom itself MUST be.
    reg2 = {"axioms": [{
        "name": "bad_axiom",
        "refutation": "bad_axiom_yields_false (s000) — the STATEMENT names core_def",
        "refutation_decls": ["bad_axiom_yields_false"],
        "refutation_namespaces": ["BadRefutation"],
    }]}
    census2 = {
        "generated": "2026-08-26T00:00:00+00:00",
        "scanned": 5,
        "impure": {
            "P.Q.core_def": {"module": "P.Q", "axioms": ["P.Q.bad_axiom"]},
            "P.Q.bad_axiom_yields_false": {"module": "P.Q",
                                           "axioms": ["P.Q.bad_axiom"]},
            "P.Q.BadRefutation.helper_eq_zero": {"module": "P.Q",
                                                 "axioms": ["P.Q.bad_axiom"]},
            "P.Q.bad_axiom": {"module": "P.Q", "axioms": ["P.Q.bad_axiom"]},
        },
    }
    sdb2 = {"sorrys": [
        {"name": "def core_def", "decl_name": "core_def",
         "status": "done", "proof_kind": "genuine"},
    ]}
    r2 = analyze(reg2, census2, sdb2)
    by_decl = {c["decl"]: c for c in r2["carriers"]}
    check("prose-mention-kept",
          not by_decl["P.Q.core_def"]["is_refutation_artifact"],
          "a carrier mentioned in prose is NOT an artifact when decls are structured")
    check("structured-artifacts",
          by_decl["P.Q.bad_axiom_yields_false"]["is_refutation_artifact"]
          and by_decl["P.Q.BadRefutation.helper_eq_zero"]["is_refutation_artifact"]
          and by_decl["P.Q.bad_axiom"]["is_refutation_artifact"],
          "refutation decl + namespace member + the axiom itself ARE artifacts")
    check("headline-excl-artifacts",
          r2["headline_contamination_count"] == 1
          and r2["headline_contamination"][0]["decl"] == "P.Q.core_def",
          "headline join keeps core_def, excludes the artifacts")

    # Mutation control (pexp-861-01 standard): with an empty registry the
    # detector must find nothing — proves the registry, not the census, is
    # the load-bearing input.
    r0 = analyze({"axioms": []}, census, sdb)
    check("mutation-empty-reg", r0["carrier_count"] == 0
          and r0["headline_contamination_count"] == 0,
          "empty registry ⇒ zero findings (the registry is load-bearing)")

    # ── s905: by-module fraction ranking (prop-2026-08-12-014) ──────────────
    # A = 2/8 is listed FIRST, B = 1/2. Fraction order puts B first; the
    # drop-sort (insertion order), count-sort and denominator=1 mutants all put
    # A first. C holds only a refutation artifact, so it contributes 0.
    reg3 = {"axioms": [{"name": "bad_axiom",
                        "refutation_decls": ["bad_axiom_yields_false"]}]}
    census3 = {
        "impure": {
            "A.x1": {"module": "A", "axioms": ["Z.bad_axiom"]},
            "A.x2": {"module": "A", "axioms": ["Z.bad_axiom"]},
            "B.y1": {"module": "B", "axioms": ["Z.bad_axiom"]},
            "C.bad_axiom_yields_false": {"module": "C", "axioms": ["Z.bad_axiom"]},
        },
        "module_totals": {"A": {"pure": 6, "impure": 2},
                          "B": {"pure": 1, "impure": 1},
                          "C": {"pure": 3, "impure": 1}},
    }
    bm = analyze(reg3, census3, None)["by_module"]
    check("rank-by-fraction",
          [(r["module"], r["actionable_carriers"], r["total_decls"]) for r in bm]
          == [("B", 1, 2), ("A", 2, 8), ("C", 0, 4)],
          f"1/2 outranks 2/8 though it has fewer carriers: "
          f"{[(r['module'], r['fraction']) for r in bm]}")
    c_row = next((r for r in bm if r["module"] == "C"), {})
    check("artifact-only-module",
          c_row.get("actionable_carriers") == 0 and c_row.get("fraction") == 0.0
          and c_row.get("artifact_carriers") == 1,
          "a module holding only a refutation artifact contributes 0")
    no_totals = {"impure": census3["impure"]}
    r_nt = analyze(reg3, no_totals, None)
    check("denominator-unavailable",
          not r_nt["module_totals_available"]
          and all(r["fraction"] is None and r["total_decls"] is None
                  for r in r_nt["by_module"]) and len(r_nt["by_module"]) == 3,
          "a census without module_totals gives fraction None, no crash, "
          "no fabricated denominator")

    # ── s905: mtime freshness (the tree mtime is a parameter) ───────────────
    check("mtime-equal", census_freshness({"lean_max_mtime": 100.0}, 100.0) is True,
          "timestamp diagnostic agrees; this alone is not freshness evidence")
    check("stale-newer-tree", census_freshness({"lean_max_mtime": 100.0}, 200.0) is False,
          "a Lean file changed after the census ⇒ stale")
    check("stale-deleted-newest",
          census_freshness({"lean_max_mtime": 100.0}, 50.0) is False,
          "the census's newest file is gone ⇒ stale")
    check("fresh-cannot-tell", census_freshness({}, 100.0) is None
          and census_freshness({"lean_max_mtime": 100.0}, None) is None,
          "no census mtime or no tree mtime ⇒ cannot tell, not fresh")
    no_status = analyze(reg3, dict(census3, lean_max_mtime=100.0), None, tree_mtime=100.0)
    check("mtime-not-evidence", no_status["census_fresh"] is False
          and no_status["census_status"] == "unverified"
          and no_status["census_mtime_matches"] is True,
          "timestamp equality remains diagnostic when strict status is absent")
    strict_res = analyze(
        reg3, dict(census3, lean_max_mtime=100.0), None, tree_mtime=100.0,
        strict_status={"current": False, "status": "unverified", "reasons": ["binding drift"]})
    check("strict-status-wired",
          strict_res["census_fresh"] is False
          and strict_res["census_status"] == "unverified"
          and strict_res["census_reasons"] == ["binding drift"],
          "strict census_status overrides mtime equality when unverified")

    # ── s905: registry-consistency advisory (census-based) ─────────────────
    reg4 = {"axioms": [{"name": "bad_axiom"}, {"name": "ghost_axiom"}]}
    census4 = {"impure": {
        # registered, declared (an axiom carries itself)
        "P.bad_axiom": {"module": "P", "axioms": ["P.bad_axiom"]},
        # the registered axiom's own refutation: never a candidate
        "P.bad_axiom_general_yields_false": {"module": "P", "axioms": ["P.bad_axiom"]},
        # declared, UNREGISTERED
        "P.X_axiom": {"module": "P", "axioms": ["P.X_axiom"]},
        # a THEOREM whose name ends in _axiom: carries sorryAx, not itself
        "P.Y_axiom": {"module": "P", "axioms": ["sorryAx"]},
        # a private declared, unregistered axiom with an axiom-form refutation
        "_private.P.0.P.Z_axiom": {"module": "P", "axioms": ["_private.P.0.P.Z_axiom"]},
        "P.Z_axiom_yields_false": {"module": "P", "axioms": ["_private.P.0.P.Z_axiom"]},
        # declared, unregistered: one per stem rule below
        "P.W_axiom": {"module": "P", "axioms": ["P.W_axiom"]},
        "P.V_axiom": {"module": "P", "axioms": ["P.V_axiom"]},
        "P.U": {"module": "P", "axioms": ["P.U"]},  # an axiom named WITHOUT _axiom
        "P.S_axiom": {"module": "P", "axioms": ["P.S_axiom"]},
    }}
    pure4 = [
        "P.X_hypothesis_yields_false",                     # positive (_hypothesis idiom)
        "P.W_refuted",                                     # positive (_refuted suffix)
        "P.V_general_yields_false",                        # positive (_general strip)
        "P.U_axiom_yields_false",                          # positive (_axiom strip → U)
        "P.S_hypothesis_general_yields_false",             # positive (strip repeats)
        "P.margolus_levitin_bare_positivity_yields_false",  # refutes a hypothesis, no axiom
        # ScalarField.lean: the stem axiom was deleted s904 and survives only
        # in a docstring, so it is no census self-carrier.
        "P.freeScalarField_fieldMap_map_add_yields_false",
        "P.Y_yields_false",                                 # stem names a non-axiom
    ]
    rc = analyze(reg4, census4, None, pure_names=pure4)["registry_consistency"]
    got = sorted((c["refutation"], c["axiom"]) for c in rc["unregistered_candidates"])
    check("advisory-positives",
          got == [("P.S_hypothesis_general_yields_false", "S_axiom"),
                  ("P.U_axiom_yields_false", "U"),
                  ("P.V_general_yields_false", "V_axiom"),
                  ("P.W_refuted", "W_axiom"),
                  ("P.X_hypothesis_yields_false", "X_axiom"),
                  ("P.Z_axiom_yields_false", "Z_axiom")],
          f"declared+unregistered axioms with refutation-shaped names: {got}")
    check("stale-member", rc["stale_members"] == ["ghost_axiom"],
          "a registered name that is no census self-carrier is a stale member")
    check("pure-available", rc["pure_names_available"] is True,
          "pure names given ⇒ both halves checked")
    rc_none = analyze(reg4, census4, None, pure_names=None,
                      pure_note="absent")["registry_consistency"]
    check("pure-cannot-tell",
          rc_none["pure_names_available"] is False
          and [c["axiom"] for c in rc_none["unregistered_candidates"]] == ["Z_axiom"],
          "no pure names ⇒ 'cannot tell' flagged, impure half still checked")

    _self_test_evidence(check)
    print(f"  {'all fixtures pass' if not failures else str(failures) + ' fixture(s) FAILED'}")
    return 1 if failures else 0


def _self_test_evidence(check) -> None:
    """Actual strict evaluator; synthetic bytes/discovery, no compiler execution.

    Reuse the isolated Git/content fixture already tested by the honesty suite.
    Only toolchain discovery is synthetic; no evaluator returns a planted True.
    All report paths below are inside that temporary fixture, never the project.
    """
    import contextlib
    import copy
    import io
    import os
    import types
    from unittest.mock import patch

    spec = importlib.util.spec_from_file_location(
        "_warrant_content_fixture", REPO_ROOT / "tests/test-honesty-evidence.py")
    fixtures = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(fixtures)
    fixture = fixtures.ContentEvidenceTests("test_valid_data_is_current_but_not_a_source_rebuild_or_kernel_certificate")
    try:
        fixture.setUp()
        root = fixture.root
        pure_path = root / ".axiom-closure-pure.json"
        census_path = root / ".axiom-closure-census.json"
        pure_path.write_text(json.dumps(fixture.p))
        with patch.dict(globals(), dict(REPO_ROOT=root, PURE_PATH=pure_path,
                            CENSUS_PATH=census_path, REGISTRY_PATH=root / "registry.json",
                            SORRY_DB_PATH=root / "sorry.json", REPORT_PATH=root / "report.json")):
            names, _, status = _load_pure_names(fixture.c)
            check("content-current", names == fixture.p["pure_names"] and status["current"] is True,
                  "actual strict evaluator accepts the complete synthetic byte-bound pair")
            result = analyze({"axioms": []}, fixture.c, None, tree_mtime=200,
                             pure_names=names, strict_status=status)
            check("mtime-no-veto", result["census_fresh"] is True and result["census_mtime_matches"] is False,
                  "timestamp diagnostics do not veto byte-current evidence")
            check("explicit-none", _strict_census_status(fixture.c, None)["current"] is False,
                  "explicit missing sibling cannot reload the available file")

            for value in (None, "null", "[]", '"scalar"', "{", "{}", '{"pure_names":"abc"}'):
                if value is None:
                    pure_path.unlink(missing_ok=True)
                else:
                    pure_path.write_text(value)
                names, _, status = _load_pure_names(fixture.c)
                check("sibling-" + str(value), names is None and status["current"] is False,
                      "missing or malformed sibling is unknown without AttributeError")
            pure_path.write_text(json.dumps(fixture.p))

            source = root / "PhysProof/A.lean"
            original, stamp = source.read_bytes(), source.stat()
            fixture.same_mtime_edit(source)
            names, _, status = _load_pure_names(fixture.c)
            check("same-mtime-drift", names is None and status["current"] is False,
                  "actual strict evaluator detects source-byte changes despite unchanged timestamps")
            source.write_bytes(original)
            os.utime(source, ns=(stamp.st_atime_ns, stamp.st_mtime_ns))

            for label, mutate in (
                ("corrupt-binding", lambda c, p: c.update(binding_sha256="0" * 64)),
                ("pair-mismatch", lambda c, p: p.update(census_id="0" * 64)),
                ("missing-binding", lambda c, p: (c.pop("binding", None), c.pop("binding_sha256", None))),
                ("legacy-schema", lambda c, p: c.update(query_scope="declaring-module-v1")),
            ):
                c, p = copy.deepcopy(fixture.c), copy.deepcopy(fixture.p)
                mutate(c, p); pure_path.write_text(json.dumps(p))
                names, _, status = _load_pure_names(c)
                check(label, names is None and status["current"] is False,
                      "strict pair/schema refusal has no timestamp fallback")
            pure_path.write_text(json.dumps(fixture.p))

            for label, evaluator in (
                ("no-evaluator", None), ("no-api", types.SimpleNamespace()),
                ("bad-status", types.SimpleNamespace(census_status=lambda *a, **kw: [])),
                ("truthy-current", types.SimpleNamespace(census_status=lambda *a, **kw:
                    {"current": 1, "status": "current", "reasons": []})),
                ("inconsistent-status", types.SimpleNamespace(census_status=lambda *a, **kw:
                    {"current": True, "status": "unverified", "reasons": []})),
            ):
                with patch.dict(globals(), {"_census_module": lambda: evaluator}):
                    names, _, status = _load_pure_names(fixture.c)
                    check(label, names is None and status["current"] is False,
                          "unavailable or malformed evaluator response cannot establish current evidence")

            def fail(*args, **kwargs):
                raise RuntimeError("fixture evaluator failure")
            with patch.dict(globals(), {"_census_module": lambda: types.SimpleNamespace(census_status=fail)}):
                names, _, status = _load_pure_names(fixture.c)
                check("failed-evaluator", names is None and status["current"] is False,
                      "evaluation failure is unknown")

            (root / "registry.json").write_text(json.dumps({"axioms": [{"name": "bad_axiom"}]}))
            for value in (None, [], "scalar", {}, {"impure": []}, {"impure": {"x": []}},
                          {"impure": {"x": {"axioms": "not-a-list"}}}):
                census_path.write_text(json.dumps(value))
                with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
                    code = run(True)
                check("census-shape-" + str(value), code == 2 and not (root / "report.json").exists(),
                      "malformed raw census refuses before writing a report")

            raw = {"lean_max_mtime": 1.0, "impure": {
                "Fixture.carrier": {"module": "PhysProof.A", "axioms": ["Fixture.bad_axiom"]}}}
            census_path.write_text(json.dumps(raw))
            pure_path.write_text("[]")
            with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
                code = run(True)
            report = json.loads((root / "report.json").read_text())
            check("raw-report-not-gate", code == 0 and report["carrier_count"] == 1
                  and report["actionable_count"] == 1 and report["census_fresh"] is False
                  and report["registry_consistency"]["pure_names_available"] is False,
                  "raw carrier observations remain reported under an unverified label, never a new gate")
    finally:
        fixture.doCleanups()


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()
    if args.self_test:
        return self_test()
    return run(args.json)


if __name__ == "__main__":
    sys.exit(main())
