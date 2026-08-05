#!/usr/bin/env python3
"""proof-chain-lint.py — Verify proof chain DAG matches sorry-db reality.

Checks that the ProofStatus in ConstructiveProofChain.lean matches the
actual sorry counts in each module's sorry-db entries.

Exit code: 0 if consistent, 1 if mismatches found.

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

    Extracts modulePath and status from each step definition.
    Returns list of (name, modulePath, status) tuples.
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
        r'status\s*:=\s*\.(\w+)',
        re.DOTALL,
    )

    for m in pattern.finditer(content):
        name = m.group(1)
        module_path = m.group(2)
        status_raw = m.group(3)

        # Map Lean status names to canonical strings
        status_map = {
            "proved": "proved",
            "partiallyDone": "partial",
            "sorryD": "sorry",
            "millennium": "millennium",
        }
        status = status_map.get(status_raw, status_raw)
        steps.append((name, module_path, status))

    return steps


def module_to_file(module_path):
    """Convert a Lean module path like 'Physics.QFT.Constructive.LatticeGaugeTheory'
    to a file path like 'PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean'.
    """
    return "PhysProof/" + module_path.replace(".", "/") + ".lean"


def load_sorry_db(path):
    """Load sorry-db and index entries by file path."""
    if not os.path.exists(path):
        print(f"ERROR: {path} not found", file=sys.stderr)
        sys.exit(2)

    with open(path, "r") as f:
        db = json.load(f)

    # Group by file
    by_file = {}
    for entry in db.get("sorrys", []):
        fpath = entry.get("file", "")
        if fpath not in by_file:
            by_file[fpath] = {"open": 0, "done": 0, "total": 0}
        by_file[fpath]["total"] += 1
        if entry.get("status") == "done":
            by_file[fpath]["done"] += 1
        else:
            by_file[fpath]["open"] += 1

    return by_file


def classify_module(file_stats):
    """Determine reality status from sorry-db counts.

    Returns: 'proved' (0 open sorrys), 'partial' (mix), 'sorry' (all open)
    """
    if file_stats is None:
        return "unknown"
    if file_stats["open"] == 0:
        return "proved"
    if file_stats["done"] > 0:
        return "partial"
    return "sorry"


def main():
    summary_mode = "--summary" in sys.argv

    steps = parse_chain_steps(CHAIN_FILE)
    sorry_by_file = load_sorry_db(SORRY_DB)

    if not steps:
        print("ERROR: No ProofStep entries found in chain file", file=sys.stderr)
        sys.exit(2)

    mismatches = []
    consistent = []

    for name, module_path, chain_status in steps:
        file_path = module_to_file(module_path)
        file_stats = sorry_by_file.get(file_path)
        reality = classify_module(file_stats)

        # millennium is treated as sorry for comparison
        effective_chain = "sorry" if chain_status == "millennium" else chain_status

        if file_stats is None:
            # No sorry-db entries means the file might be fully proved
            # or have no tracked declarations
            if effective_chain != "proved":
                mismatches.append({
                    "name": name,
                    "module": module_path,
                    "chain": chain_status,
                    "reality": "no-data",
                    "issue": "no sorry-db entries (may be fully proved or untracked)",
                    "open": 0,
                    "done": 0,
                })
            else:
                consistent.append(name)
            continue

        # Check for mismatches
        issue = None
        if effective_chain == "proved" and reality != "proved":
            issue = f"chain says proved but {file_stats['open']} open sorrys remain"
        elif effective_chain == "sorry" and reality == "proved":
            issue = f"chain says sorry/millennium but all {file_stats['done']} sorrys are done"
        elif effective_chain == "partial" and reality == "proved":
            issue = f"chain says partial but all {file_stats['done']} sorrys are done (upgrade to proved?)"
        elif effective_chain == "partial" and reality == "sorry" and file_stats["done"] == 0:
            issue = f"chain says partial but 0 done sorrys (all {file_stats['open']} open)"

        if issue:
            mismatches.append({
                "name": name,
                "module": module_path,
                "chain": chain_status,
                "reality": reality,
                "issue": issue,
                "open": file_stats["open"],
                "done": file_stats["done"],
            })
        else:
            consistent.append(name)

    # Output
    if summary_mode:
        if mismatches:
            print(f"proof-chain-lint: {len(mismatches)} mismatches, {len(consistent)} consistent")
        else:
            print(f"proof-chain-lint: all {len(consistent)} steps consistent")
        sys.exit(1 if mismatches else 0)

    print(f"=== Proof Chain Lint ({len(steps)} steps) ===\n")

    if mismatches:
        print(f"MISMATCHES ({len(mismatches)}):")
        print("-" * 72)
        for m in mismatches:
            severity = "STALE" if m["chain"] == "proved" else "UNDERSTATED"
            print(f"  [{severity}] {m['name']}")
            print(f"    Module: {m['module']}")
            print(f"    Chain says: {m['chain']}, reality: {m['reality']}")
            print(f"    Issue: {m['issue']}")
            if m["open"] or m["done"]:
                print(f"    Sorry-db: {m['open']} open, {m['done']} done")
            print()
    else:
        print("No mismatches found.\n")

    print(f"CONSISTENT ({len(consistent)}):")
    for name in consistent:
        print(f"  {name}")

    print(f"\nTotal: {len(mismatches)} mismatches, {len(consistent)} consistent")
    sys.exit(1 if mismatches else 0)


if __name__ == "__main__":
    main()
