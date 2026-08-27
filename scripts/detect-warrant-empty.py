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
Exit 0 always except --self-test failures and a missing/stale census, which
exit 2 (cannot-tell is never compliant — the verify-docs-read convention).

DENOMINATORS (s788: report the denominator or the numerator is meaningless):
census age, declarations scanned, registry size are all printed and recorded.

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
import json
import sys
from pathlib import Path
from typing import Dict, List, Optional, Set

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _warrant_lib import carrier_map  # noqa: E402  (shared with classify-proof-kind.py, s888)

REPO_ROOT = Path(__file__).resolve().parent.parent

REGISTRY_PATH = REPO_ROOT / ".refuted-axioms.json"
CENSUS_PATH = REPO_ROOT / ".axiom-closure-census.json"
SORRY_DB_PATH = REPO_ROOT / ".sorry-db"
REPORT_PATH = REPO_ROOT / ".warrant-empty-report.json"

# A census older than this many days gets a loud staleness banner (it is
# still used — a stale measurement beats none — but the banner is mandatory).
CENSUS_STALE_DAYS = 14


def _load_json(path: Path):
    with open(path, encoding="utf-8") as fh:
        return json.load(fh)


def analyze(registry: Dict, census: Dict, sorry_db: Optional[Dict]) -> Dict:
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
    return {
        "generated": datetime.datetime.now(datetime.timezone.utc)
                     .strftime("%Y-%m-%dT%H:%M:%SZ"),
        "registry_size": len(reg_names),
        "registry_axioms": reg_names,
        "census_generated": census.get("generated"),
        "census_scanned": census.get("scanned"),
        "carrier_count": len(carriers),
        "actionable_count": len(actionable),
        "headline_contamination_count": len(headline),
        "headline_contamination": headline,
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
    except ValueError:
        return None


def run(json_out: bool) -> int:
    try:
        registry = _load_json(REGISTRY_PATH)
    except (OSError, json.JSONDecodeError) as e:
        print(f"warrant-empty: cannot read {REGISTRY_PATH.name}: {e}", file=sys.stderr)
        return 2
    try:
        census = _load_json(CENSUS_PATH)
    except (OSError, json.JSONDecodeError) as e:
        print(f"warrant-empty: cannot read {CENSUS_PATH.name}: {e} — "
              "cannot-tell is not compliant", file=sys.stderr)
        return 2
    try:
        sorry_db = _load_json(SORRY_DB_PATH)
    except (OSError, json.JSONDecodeError):
        sorry_db = None  # degraded: raw carriers still reported

    report = analyze(registry, census, sorry_db)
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

    print(f"  {'all fixtures pass' if not failures else str(failures) + ' fixture(s) FAILED'}")
    return 1 if failures else 0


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
