#!/usr/bin/env python3
"""Surface statement repairs and check their existing Lean regression evidence."""
import argparse
import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--check", action="store_true", help="check registry wiring, not Lean validity")
    ap.add_argument("--build", action="store_true", help="compile both guarded regression modules")
    args = ap.parse_args()
    data = json.loads((ROOT / "docs/statement-repairs.json").read_text())
    projects = sorted(data["projects"], key=lambda p: p["priority"])
    errors = []
    for p in projects:
        src = ROOT / (p["module"].replace(".", "/") + ".lean")
        body = src.read_text() if src.is_file() else ""
        for guard in p["guards"]:
            if guard not in body.splitlines():
                errors.append(f"{p['id']}: missing {guard}")
        if not (ROOT / p["plan"]).is_file():
            errors.append(f"{p['id']}: missing plan")
    if errors:
        print("\n".join(errors))
        return 1
    if args.build:
        return subprocess.call(["bash", "scripts/lake-build.sh"] + [p["module"] for p in projects], cwd=ROOT)
    if args.check:
        print(f"Statement repair registry: {len(projects)} projects linked to existing guards (Lean build still required)")
    else:
        print(data["scope"])
        for p in projects:
            print(f"\n{p['priority']}. {p['id']} — {p['status']} ({p['decision_id']})")
            print(p["problem"] + " Next: " + p["next_step"])
            print("Evidence limit: " + p["evidence_limit"])
        print("\nAcceptance gates: docs/STATEMENT-REPAIRS.md. Do not retry the refuted live pair or close the collapsed OS gap by triviality.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
