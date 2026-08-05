#!/usr/bin/env python3
"""proof-chain-lint.py — Verify proof chain DAG matches sorry-db reality.

Checks that the ProofStatus in ConstructiveProofChain.lean is not an
OVER-claim relative to the honest-count classifier.

Session 789 rewrite. This script used to infer "reality: proved" from
`open_sorrys == 0` alone, and on that basis reported five Yang-Mills steps —
including the Mass Gap capstone — as understating themselves. That inference
is the exact fallacy the honest-count framework exists to prevent, and acting
on it would have published a claim that the Yang-Mills mass gap is proved.
Three corrections:

  1. `proved` now requires the step's keyResult to be GENUINE, not merely
     sorry-free. Conditional-form and axiom-discharged declarations are done
     but not proofs.
  2. The unit of judgement is the step's own `keyResult`, not every
     declaration in its file. Bakry-Emery's module carries two unrelated
     axiom-discharged theorems; that says nothing about `bakryEmeryCurvature_SUN`.
  3. Only OVER-claims are defects. A step that is more modest than its token
     count is exercising judgement the tokens cannot see — Cluster Expansion
     is sorry-free yet honestly `.partiallyDone`, because (per the s648 audit)
     its keyResult proves a finite pressure-surrogate bound and not KP
     convergence. `millennium` is never upgraded at all: it is a claim about
     the mathematics, not about the file.

Under-claims and axiom-backed `proved` steps are reported as ADVISORIES.

Exit code: 0 if no over-claims, 1 if any.

Usage:
  python3 scripts/proof-chain-lint.py               # full report
  python3 scripts/proof-chain-lint.py --summary      # one-line summary
"""

import json
import re
import sys
import os

CHAIN_FILE = "PhysProof/Targets/ConstructiveProofChain.lean"
SORRY_DB = ".sorry-db"
AXIOM_STRAT = ".axiom-stratification.json"


def parse_chain_steps(path):
    """Parse ProofStep entries from ConstructiveProofChain.lean.

    Extracts modulePath, status and keyResult from each step definition.
    Returns list of (name, modulePath, status, keyResult) tuples.
    """
    if not os.path.exists(path):
        print(f"ERROR: {path} not found", file=sys.stderr)
        sys.exit(2)

    with open(path, "r") as f:
        content = f.read()

    steps = []

    # Match ProofStep struct literals: { name := "...", modulePath := "...", status := .XXX, ... }
    # Handle multi-line string concatenation with ++
    pattern = re.compile(
        r'name\s*:=\s*"([^"]+)".*?'
        r'modulePath\s*:=\s*\n?\s*"([^"]+)".*?'
        r'status\s*:=\s*\.(\w+).*?'
        r'keyResult\s*:=\s*\n?\s*"([^"]+)"',
        re.DOTALL,
    )

    for m in pattern.finditer(content):
        name = m.group(1)
        module_path = m.group(2)
        status_raw = m.group(3)
        key_result = m.group(4)

        # Map Lean status names to canonical strings
        status_map = {
            "proved": "proved",
            "partiallyDone": "partial",
            "sorryD": "sorry",
            "millennium": "millennium",
        }
        status = status_map.get(status_raw, status_raw)
        steps.append((name, module_path, status, key_result))

    return steps


def module_to_file(module_path):
    """Convert a Lean module path like 'Physics.QFT.Constructive.LatticeGaugeTheory'
    to a file path like 'PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean'.
    """
    return "PhysProof/" + module_path.replace(".", "/") + ".lean"


NON_GENUINE_KINDS = ("specified", "axiom_discharged", "vacuous")


def load_sorry_db(path):
    """Load sorry-db and index entries by file path.

    Also records the per-file proof-kind split and the file's dashboard node
    ids, because a token count alone cannot say whether a module is proved.
    """
    if not os.path.exists(path):
        print(f"ERROR: {path} not found", file=sys.stderr)
        sys.exit(2)

    with open(path, "r") as f:
        db = json.load(f)

    by_file = {}

    def slot(fpath):
        return by_file.setdefault(
            fpath,
            {"open": 0, "done": 0, "total": 0, "non_genuine": 0,
             "kinds": {}, "nodes": [], "axioms": []},
        )

    for entry in db.get("sorrys", []):
        s = slot(entry.get("file", ""))
        s["total"] += 1
        if entry.get("status") == "done":
            s["done"] += 1
            kind = entry.get("proof_kind")
            if kind:
                s["kinds"][kind] = s["kinds"].get(kind, 0) + 1
            if kind in NON_GENUINE_KINDS:
                s["non_genuine"] += 1
        else:
            s["open"] += 1

    for node in db.get("nodes", []):
        nid, fpath = node.get("id"), node.get("file")
        if nid and fpath:
            slot(fpath)["nodes"].append(nid)

    # Declaration-level index: the chain names a specific keyResult, and that
    # is the claim to judge. DB names carry a leading kind ("theorem foo").
    by_decl = {}
    for entry in db.get("sorrys", []):
        bare = (entry.get("name") or "").split()[-1]
        if bare:
            by_decl.setdefault(bare, []).append(entry)

    return by_file, by_decl


def classify_key_result(key_result, by_decl):
    """Classify the step's OWN key result.

    Returns (verdict, detail). Verdicts:
      'open'      — the declaration still carries a sorry
      'genuine'   — done and classified genuine
      <kind>      — done but specified / axiom_discharged / vacuous
      'untracked' — absent from sorry-db, i.e. it never carried a sorry.
                    Evidence of health, not proof of it; never a defect.
    """
    hits = by_decl.get(key_result, [])
    if not hits:
        return "untracked", "not sorry-tracked (never carried a sorry)"
    if any(h.get("status") != "done" for h in hits):
        return "open", "keyResult still carries an open sorry"
    kinds = {h.get("proof_kind") for h in hits if h.get("proof_kind")}
    for k in NON_GENUINE_KINDS:
        if k in kinds:
            return k, f"keyResult is classified `{k}`, not genuine"
    return "genuine", "keyResult is classified genuine"


def attach_axiom_closures(by_file, path=AXIOM_STRAT):
    """Annotate each file with the axioms its dashboard nodes stand on.

    A module can be sorry-free and still rest entirely on project axioms —
    that is precisely what the trust stratification exists to record.
    """
    try:
        with open(path, "r") as f:
            strat = json.load(f)
    except (OSError, json.JSONDecodeError):
        return  # advisory signal only; absence must not break the lint

    by_node = {t.get("node_id"): t for t in strat.get("trust_scores", [])}
    for stats in by_file.values():
        seen = set()
        # A file with no node in trust_scores yields an empty closure, which
        # would read as "axiom-free" when it actually means "unmeasured".
        # Record coverage so classify_module can refuse to claim `proved`.
        stats["closure_known"] = any(nid in by_node for nid in stats["nodes"])
        for nid in stats["nodes"]:
            for ax in by_node.get(nid, {}).get("axioms_in_closure", []):
                # "[open sorry in x]" pseudo-entries are not axioms.
                if not ax.startswith("["):
                    seen.add(ax)
        stats["axioms"] = sorted(seen)


def classify_module(file_stats):
    """Determine reality status from sorry-db counts AND proof kinds AND axioms.

    Session 789 correction. This returned 'proved' whenever `open == 0`, which
    is exactly the fallacy the honest-count framework exists to prevent: a
    module can be sorry-free and still be conditional-form, axiom-discharged,
    or standing wholly on physics axioms. On that inference the linter reported
    the Yang-Mills Mass Gap capstone as "reality: proved" and asked the chain to
    stop saying `millennium` — see YangMillsMassGap.lean:27, which spells out
    that "the axioms, not proofs, carry the millennium content".

    Three signals now, in order of severity:
      'sorry'       — open sorrys, none done
      'partial'     — open sorrys, some done
      'conditional' — sorry-free, but some done declarations are specified /
                      axiom-discharged / vacuous
      'axiom-backed'— sorry-free and all-genuine, but the node's axiom closure
                      is non-empty
      'proved'      — sorry-free, all-genuine, empty axiom closure
    """
    if file_stats is None:
        return "unknown"
    if file_stats["open"] > 0:
        return "partial" if file_stats["done"] > 0 else "sorry"
    if file_stats["non_genuine"] > 0:
        return "conditional"
    if file_stats["axioms"]:
        return "axiom-backed"
    if not file_stats.get("closure_known"):
        # No trust-score node covers this file, so its axiom closure is
        # unmeasured, not empty. Never upgrade on absence of evidence.
        return "closure-unknown"
    return "proved"


def main():
    summary_mode = "--summary" in sys.argv

    steps = parse_chain_steps(CHAIN_FILE)
    sorry_by_file, by_decl = load_sorry_db(SORRY_DB)
    attach_axiom_closures(sorry_by_file)

    if not steps:
        print("ERROR: No ProofStep entries found in chain file", file=sys.stderr)
        sys.exit(2)

    mismatches = []
    advisories = []
    consistent = []

    for name, module_path, chain_status, key_result in steps:
        file_path = module_to_file(module_path)
        file_stats = sorry_by_file.get(file_path)
        reality = classify_module(file_stats)
        kr_verdict, kr_detail = classify_key_result(key_result, by_decl)

        # `millennium` is NOT a token-count claim — it marks a step whose
        # mathematics is an open problem. A millennium step can be sorry-free
        # (the Mass Gap has been since s250) and still be entirely open,
        # because its closure runs through named axioms rather than proofs.
        # It is the weakest claim available, so it cannot over-claim, and this
        # lint must never propose "upgrading" it.
        if chain_status == "millennium":
            consistent.append(name)
            continue

        issue = None

        # --- OVER-CLAIM: the only real defect class -------------------------
        if chain_status == "proved":
            if kr_verdict == "open":
                issue = f"status `proved` but {kr_detail} (`{key_result}`)"
            elif kr_verdict in NON_GENUINE_KINDS:
                issue = f"status `proved` but {kr_detail} (`{key_result}`)"
            elif file_stats and file_stats["axioms"]:
                # Not a defect: `proved` is documented as "no sorry, all
                # genuine" and does not assert axiom-freedom. Surface the
                # dependence so nobody reads it as unconditional.
                advisories.append({
                    "name": name,
                    "module": module_path,
                    "note": (
                        f"`proved` via genuine `{key_result}`, but the node's axiom "
                        f"closure holds {len(file_stats['axioms'])}: "
                        + ", ".join(file_stats["axioms"][:4])
                        + (" …" if len(file_stats["axioms"]) > 4 else "")
                    ),
                })

        # --- UNDER-CLAIM: advisory only -------------------------------------
        # A step may be deliberately more modest than its token count. Cluster
        # Expansion is the canonical case: sorry-free, yet honestly
        # `.partiallyDone` because (s648 audit) its keyResult proves a finite
        # pressure-surrogate bound, not KP convergence. Token counting cannot
        # see that, so it may report but must never demand an upgrade.
        elif chain_status in ("partial", "sorry") and kr_verdict == "genuine":
            if file_stats and file_stats["open"] == 0 and not file_stats["axioms"]:
                advisories.append({
                    "name": name,
                    "module": module_path,
                    "note": (
                        f"status `{chain_status}` while `{key_result}` is genuine, the "
                        f"file is sorry-free and the axiom closure is empty — confirm "
                        f"the modesty is about unproved CONTENT, not stale bookkeeping"
                    ),
                })

        if issue:
            mismatches.append({
                "name": name,
                "module": module_path,
                "chain": chain_status,
                "reality": reality,
                "key_result": key_result,
                "issue": issue,
                "open": file_stats["open"] if file_stats else 0,
                "done": file_stats["done"] if file_stats else 0,
            })
        else:
            consistent.append(name)

    # Output
    if summary_mode:
        adv = f", {len(advisories)} advisory" if advisories else ""
        if mismatches:
            print(
                f"proof-chain-lint: {len(mismatches)} mismatches, "
                f"{len(consistent)} consistent{adv}"
            )
        else:
            print(f"proof-chain-lint: all {len(consistent)} steps consistent{adv}")
        sys.exit(1 if mismatches else 0)

    print(f"=== Proof Chain Lint ({len(steps)} steps) ===\n")

    if mismatches:
        print(f"MISMATCHES ({len(mismatches)}):")
        print("-" * 72)
        for m in mismatches:
            print(f"  [OVER-CLAIM] {m['name']}")
            print(f"    Module: {m['module']}  (keyResult `{m['key_result']}`)")
            print(f"    Chain says: {m['chain']}, reality: {m['reality']}")
            print(f"    Issue: {m['issue']}")
            if m["open"] or m["done"]:
                print(f"    Sorry-db: {m['open']} open, {m['done']} done")
            print()
    else:
        print("No mismatches found.\n")

    if advisories:
        print(f"ADVISORIES ({len(advisories)}) — sorry-free and genuine, but axiom-backed:")
        print("-" * 72)
        for a in advisories:
            print(f"  {a['name']} ({a['module']})")
            print(f"    {a['note']}")
        print()

    print(f"CONSISTENT ({len(consistent)}):")
    for name in consistent:
        print(f"  {name}")

    print(
        f"\nTotal: {len(mismatches)} mismatches, {len(consistent)} consistent, "
        f"{len(advisories)} advisory"
    )
    sys.exit(1 if mismatches else 0)


if __name__ == "__main__":
    main()
