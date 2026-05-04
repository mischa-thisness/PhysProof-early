#!/usr/bin/env python3
"""
mathlib-contribution-tracker.py — Ledger for PhysProof's Mathlib upstream PRs (side-effect track).

The Yang-Mills construction charter (docs/YANG-MILLS-CONSTRUCTION.md, s397)
makes in-house construction the primary path; Mathlib upstreaming is a
**possible side effect** when a result PhysProof builds turns out to be
clearly more general than YM needs and clearly fits Mathlib's namespace
conventions. This ledger tracks those side-effect PRs without ever blocking
in-house work on their merge.

Several PhysProof axioms (e.g., weighted_stepFun_L2_convergence,
residue-theorem fragments) have in-house proofs (or planned in-house proofs)
that could land upstream as PRs. Upstreaming is welcomed; it is never the
retirement plan.

This script is the persistent ledger. Storage: `.mathlib-contributions.json`.

Usage:
  --add NAME --pr URL --linked-axioms "a,b,c" [--status filed]
                                 Add a new entry
  --update NAME --status STATUS  Update a tracked PR's status
                                 (drafted | filed | in-review | merged | closed)
  --status                       Print full ledger
  --json                         Emit JSON
  --linked-by AXIOM              Find PRs touching a given axiom
"""
from __future__ import annotations

import argparse
import datetime
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

PROJECT_DIR = Path(__file__).resolve().parent.parent
LEDGER_PATH = PROJECT_DIR / ".mathlib-contributions.json"

VALID_STATUSES = {"drafted", "filed", "in-review", "merged", "closed", "rejected"}


def _load() -> Dict[str, Any]:
    if not LEDGER_PATH.exists():
        return {"entries": [], "generated": _now()}
    try:
        return json.loads(LEDGER_PATH.read_text(encoding="utf-8"))
    except Exception as exc:
        sys.stderr.write(f"FATAL: cannot parse ledger: {exc}\n")
        sys.exit(2)


def _save(data: Dict[str, Any]) -> None:
    data["generated"] = _now()
    LEDGER_PATH.write_text(json.dumps(data, indent=2), encoding="utf-8")


def _now() -> str:
    return datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds")


def cmd_add(name: str, pr: str, linked: List[str], status: str) -> int:
    if status not in VALID_STATUSES:
        sys.stderr.write(f"invalid status '{status}' (valid: {sorted(VALID_STATUSES)})\n")
        return 2
    data = _load()
    if any(e.get("name") == name for e in data["entries"]):
        sys.stderr.write(f"entry '{name}' already exists; use --update\n")
        return 2
    entry = {
        "name": name,
        "pr": pr,
        "linked_axioms": linked,
        "status": status,
        "created": _now(),
        "updates": [{"at": _now(), "status": status, "note": "created"}],
    }
    data["entries"].append(entry)
    _save(data)
    print(f"added: {name} ({status}) → {pr}")
    return 0


def cmd_update(name: str, status: str, note: str = "") -> int:
    if status not in VALID_STATUSES:
        sys.stderr.write(f"invalid status '{status}'\n")
        return 2
    data = _load()
    for e in data["entries"]:
        if e.get("name") == name:
            e["status"] = status
            e.setdefault("updates", []).append({"at": _now(), "status": status, "note": note})
            _save(data)
            print(f"updated: {name} → {status}")
            return 0
    sys.stderr.write(f"no entry '{name}'\n")
    return 1


def cmd_status(as_json: bool) -> int:
    data = _load()
    entries = data.get("entries", [])
    if as_json:
        print(json.dumps(data, indent=2))
        return 0
    if not entries:
        print("Mathlib contribution ledger is empty.")
        print("Add an entry with: --add NAME --pr URL --linked-axioms 'a,b,c' --status filed")
        return 0
    by_status: Dict[str, int] = {}
    for e in entries:
        s = e.get("status", "?")
        by_status[s] = by_status.get(s, 0) + 1
    print(f"=== Mathlib Contribution Ledger ({len(entries)} entries) ===")
    for s in ("drafted", "filed", "in-review", "merged", "closed", "rejected"):
        if by_status.get(s):
            print(f"  {s}: {by_status[s]}")
    print()
    for e in entries:
        print(f"  [{e.get('status')}] {e.get('name')} → {e.get('pr')}")
        linked = e.get("linked_axioms") or []
        if linked:
            print(f"     unblocks: {', '.join(linked)}")
    return 0


def cmd_linked_by(axiom: str, as_json: bool) -> int:
    data = _load()
    matches = [e for e in data.get("entries", [])
               if axiom in (e.get("linked_axioms") or [])]
    if as_json:
        print(json.dumps(matches, indent=2))
    else:
        if not matches:
            print(f"no PRs linked to axiom '{axiom}'")
        else:
            print(f"=== PRs linked to '{axiom}' ===")
            for e in matches:
                print(f"  [{e.get('status')}] {e.get('name')} → {e.get('pr')}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0].strip())
    ap.add_argument("--add", metavar="NAME", help="Add a new PR entry")
    ap.add_argument("--pr", metavar="URL", help="PR URL (with --add)")
    ap.add_argument("--linked-axioms", metavar="LIST", default="",
                    help="Comma-separated axiom names this PR unblocks")
    ap.add_argument("--update", metavar="NAME", help="Update an existing entry's status")
    ap.add_argument("--status", action="store_true", help="Print ledger summary")
    ap.add_argument("--note", metavar="TEXT", default="", help="Note for --update")
    ap.add_argument("--linked-by", metavar="AXIOM", help="Find PRs linked to a given axiom")
    ap.add_argument("--set-status", metavar="STATUS", default="filed",
                    help="Status for --add or --update (filed/in-review/merged/closed/rejected/drafted)")
    ap.add_argument("--json", action="store_true", help="Emit JSON")
    args = ap.parse_args()

    if args.add:
        if not args.pr:
            sys.stderr.write("--add requires --pr URL\n")
            return 2
        linked = [s.strip() for s in args.linked_axioms.split(",") if s.strip()]
        return cmd_add(args.add, args.pr, linked, args.set_status)
    if args.update:
        return cmd_update(args.update, args.set_status, args.note)
    if args.linked_by:
        return cmd_linked_by(args.linked_by, args.json)
    if args.status:
        return cmd_status(args.json)
    ap.print_help()
    return 0


if __name__ == "__main__":
    sys.exit(main())
