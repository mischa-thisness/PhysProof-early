#!/usr/bin/env python3
"""genuine-closure-check.py — kernel-truth audit of the `genuine` bucket (s849).

`classify-proof-kind.py` never calls Lean. Its `genuine` bucket is the residual
of four SOURCE-PATTERN detectors (conditional-form, axiom-discharge,
exfalso, conclusion-defeq): a theorem whose proof reaches a project axiom
three lemmas down — or a `sorry`, or a generated `native_decide` axiom — is
`genuine` to it. `assert_pure_kernel` closes that gap one declaration at a
time, by hand; this script closes it in bulk, by joining the `.sorry-db`
`proof_kind == genuine` set against `.axiom-closure-census.json`
(`scripts/axiom-closure-census.py`, a real `Lean.collectAxioms` sweep).

For every genuine-classified DONE declaration it reports the non-kernel axiom
closure, bucketed:
  sorry            closure contains `sorryAx`
  native_decide    closure contains a generated `*._native.native_decide.ax_*`
  project-axiom    closure contains a project `axiom` (levelled via
                   .axiom-stratification.json when the short name resolves)

REPORT FORM ONLY (`make genuine-closure-check`). No `--gate` yet, per the
house rule that a new detector's first run measures the DETECTOR: read the
hits against source before deciding what, if anything, should gate. What
this does NOT claim: that a genuine theorem carrying a project axiom is
dishonest — the honest-count taxonomy files axiom use under `axiom_discharged`
only when the axiom IS the body; a downstream axiom is disclosed by
`#print axioms`, not by proof form. The point of the report is that the
dashboard's headline `genuine` count is a proof-FORM verdict, and readers
routinely hear it as an axiom-FREE one. This is the number that separates
the two readings.

Name resolution: `.sorry-db` names are `<kind> <short.name>`; the census
carries fully-qualified names + declaring module. A sorry-db entry matches a
census entry when the census name ends with `.<short>` (or equals it) AND the
census module equals the entry's file as a module path. Unresolvable entries
are reported separately (`unresolved`), never silently counted as pure.

Output: `.genuine-closure-report.json` + a stderr summary.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys
from collections import Counter, defaultdict
from datetime import datetime, timezone

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")
CENSUS = os.path.join(PROJECT_DIR, ".axiom-closure-census.json")
PURE = os.path.join(PROJECT_DIR, ".axiom-closure-pure.json")
STRAT = os.path.join(PROJECT_DIR, ".axiom-stratification.json")
REPORT = os.path.join(PROJECT_DIR, ".genuine-closure-report.json")

KIND_RE = re.compile(r"^(?:theorem|lemma|def|instance|abbrev|structure|"
                     r"class|noncomputable def|opaque|axiom)\s+")


def load(path):
    try:
        with open(path) as fh:
            return json.load(fh)
    except (OSError, json.JSONDecodeError):
        return None


def file_to_module(path: str) -> str:
    p = path.replace("\\", "/")
    if p.endswith(".lean"):
        p = p[:-5]
    return p.replace("/", ".")


def short_name(name: str) -> str:
    return KIND_RE.sub("", name.strip())


def bucket_axiom(ax: str) -> str:
    if ax == "sorryAx":
        return "sorry"
    if "._native." in ax or "native_decide" in ax or ax == "Lean.ofReduceBool":
        return "native_decide"
    return "project-axiom"


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--summary", action="store_true", help="counts only")
    ap.add_argument("--json", action="store_true", help="print report JSON")
    ap.add_argument("--top", type=int, default=25)
    args = ap.parse_args()

    db = load(SORRY_DB)
    census = load(CENSUS)
    pure = load(PURE) or {}
    strat = load(STRAT) or {}
    if not db or not census:
        print("genuine-closure-check: missing .sorry-db or "
              ".axiom-closure-census.json (run scripts/axiom-closure-census.py)",
              file=sys.stderr)
        return 2
    if pure and abs(pure.get("lean_max_mtime", -1)
                    - census.get("lean_max_mtime", -2)) > 1e-6:
        print("genuine-closure-check: WARNING .axiom-closure-pure.json is out "
              "of step with the census; unresolved-vs-pure will be unreliable",
              file=sys.stderr)
    pure_names = set(pure.get("pure_names", []))
    impure = census.get("impure", {})

    # axiom short-name → stratification level (best effort)
    level_of = {}
    for a in strat.get("axioms", []):
        level_of[a.get("name", "")] = a.get("level")

    # index census by (module, short suffix)
    by_module: dict[str, list[str]] = defaultdict(list)
    for full, rec in impure.items():
        by_module[rec.get("module", "")].append(full)
    pure_by_module: dict[str, list[str]] = defaultdict(list)
    for full in pure_names:
        # module unknown for pure names; index by root guess later
        pass

    def resolve(short: str, module: str):
        """Return ('impure', full) | ('pure', full) | ('unresolved', None)."""
        cands = [f for f in by_module.get(module, [])
                 if f == short or f.endswith("." + short)]
        if cands:
            # prefer the shortest (least-nested) match
            cands.sort(key=len)
            return "impure", cands[0]
        # any-module fallback for impure (namespace/file mismatch)
        cands = [f for f in impure if f == short or f.endswith("." + short)]
        if len(cands) == 1:
            return "impure", cands[0]
        pc = [f for f in pure_names if f == short or f.endswith("." + short)]
        if pc:
            pc.sort(key=len)
            return "pure", pc[0]
        return "unresolved", None

    findings = []
    counts = Counter()
    unresolved = []
    axiom_hits = Counter()
    genuine_total = 0
    for e in db.get("sorrys", []):
        if e.get("proof_kind") != "genuine" or e.get("status") != "done":
            continue
        genuine_total += 1
        short = short_name(e.get("name", ""))
        module = file_to_module(e.get("file", ""))
        kind, full = resolve(short, module)
        if kind == "unresolved":
            unresolved.append({"name": e.get("name"), "file": e.get("file")})
            counts["unresolved"] += 1
            continue
        if kind == "pure":
            counts["pure"] += 1
            continue
        axs = impure[full]["axioms"]
        buckets = sorted({bucket_axiom(a) for a in axs})
        for a in axs:
            axiom_hits[a] += 1
        levels = {}
        for a in axs:
            sn = a.split(".")[-1]
            if sn in level_of:
                levels[a] = level_of[sn]
        findings.append({
            "name": e.get("name"), "file": e.get("file"),
            "line": e.get("line"), "full_name": full,
            "axioms": axs, "buckets": buckets, "levels": levels,
        })
        for b in buckets:
            counts["bucket:" + b] += 1
        counts["impure"] += 1

    findings.sort(key=lambda f: (-len(f["axioms"]), f["name"]))
    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "genuine_done_total": genuine_total,
        "pure": counts["pure"],
        "impure": counts["impure"],
        "unresolved": counts["unresolved"],
        "impure_by_bucket": {k.split(":", 1)[1]: v for k, v in counts.items()
                             if k.startswith("bucket:")},
        "axiom_hits": dict(axiom_hits.most_common()),
        "findings": findings,
        "unresolved_entries": unresolved,
    }
    with open(REPORT, "w") as fh:
        json.dump(report, fh, indent=1)

    if args.json:
        print(json.dumps(report, indent=1))
        return 0
    ep = lambda *a: print(*a, file=sys.stderr)
    ep(f"genuine-closure-check: {genuine_total} genuine-classified done "
       f"declarations — {counts['pure']} pure-kernel, {counts['impure']} carry a "
       f"non-kernel axiom, {counts['unresolved']} unresolved (name→constant)")
    ep(f"  impure by bucket: " + ", ".join(
        f"{k}={v}" for k, v in report["impure_by_bucket"].items()) or "  (none)")
    if not args.summary:
        ep(f"  Top axioms reached from 'genuine' proofs:")
        for a, n in list(axiom_hits.most_common())[:args.top]:
            ep(f"    {n:4d}  {a}")
        ep(f"  Findings (first {args.top}):")
        for f in findings[:args.top]:
            ep(f"    {f['name']}  ({f['file']})  [{', '.join(f['buckets'])}]  "
               f"{len(f['axioms'])} axiom(s)")
    ep(f"Report: {os.path.relpath(REPORT, PROJECT_DIR)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
