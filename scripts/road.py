#!/usr/bin/env python3
"""road.py — first-class work objects for construction-shaped work (s887, R1).

WHY. The hardest theorems stopped being sorry-shaped: five of the seven open
sorrys are kernel-registered statement bugs blocked on missing CONSTRUCTIONS,
and every scheduling instrument (priority ranking, briefing objective, effort
ladder, regime detector, LAND size floor) sees only sorrys. The measured
consequences (s887 archaeology): a 47-session frozen tracked frontier, an
approved migration unexecuted for 55 sessions (prop-2026-08-08-005 — its own
memo names why: no partial credit, the loop banks by iteration, contained
debt loses ties, nobody decomposed to the salvage unit), and nine
consecutive declines of the ranked #1.

A **road** (the project's own word: "the retirement road", "the OS road") is:
  - a target claim + its s855 rung (1 as-written / 2 formula / 3 defined),
  - a missing-ingredient list, each ingredient a SALVAGE UNIT — individually
    shippable in one session, so the loop can bank a step and the LAND size
    floor is satisfiable mid-road,
  - non-degeneracy obligations (the s866 model-zoo discipline),
  - a named CONSUMER (island prevention: UnitaryBundleLift spent 22 sessions
    imported by nothing),
  - an authority line (what approved it), and
  - a reverified stamp (R4: a road record decays like any blocker record;
    `road.py reverify <id>` prints the s833 two-command staleness check and
    stamps the session).

SCOPE (governance): this file + `.roads.json` + the briefing section are the
blanket-L2 half of R1 — bookkeeping the operator reads. Making roads the
OBJECTIVE SOURCE (reclassifying refused-escape sorrys out of `attackable`,
size-floor credit for a landed unit) is the D2/L3 half — shipped dormant at
s887, APPROVED by Mischa s888 (prop-2026-08-26-001 D2: YES) and default-ON in
`scripts/_sorry_classify.py` (`PHYSPROOF_ROADS_RECLASSIFY=0` opts out).

Usage:
  python3 scripts/road.py list
  python3 scripts/road.py show <road-id>
  python3 scripts/road.py next                # the next open salvage unit per road
  python3 scripts/road.py land <road-id> <unit-id> [--session N] [--note "..."]
  python3 scripts/road.py reverify <road-id> [--session N]
  python3 scripts/road.py --briefing          # compact markdown for the composer
  python3 scripts/road.py --self-test
"""

from __future__ import annotations

import argparse
import datetime
import json
import sys
from pathlib import Path
from typing import Dict, List, Optional

REPO_ROOT = Path(__file__).resolve().parent.parent
ROADS_PATH = REPO_ROOT / ".roads.json"

VALID_ROAD_STATUS = {"open", "active", "landed", "superseded"}
VALID_UNIT_STATUS = {"open", "landed", "blocked", "superseded"}


def _now() -> str:
    return datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def _session() -> Optional[int]:
    try:
        return int((REPO_ROOT / ".session-number").read_text().strip())
    except (OSError, ValueError):
        return None


def load(path: Path = ROADS_PATH) -> Dict:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return {"version": 1, "roads": []}


def save(data: Dict, path: Path = ROADS_PATH) -> None:
    with open(path, "w", encoding="utf-8") as fh:
        json.dump(data, fh, indent=2, ensure_ascii=False)
        fh.write("\n")


def _find(data: Dict, road_id: str) -> Optional[Dict]:
    for r in data.get("roads", []):
        if r.get("id") == road_id:
            return r
    return None


def _staleness_banner(road: Dict, current: Optional[int]) -> str:
    rv = road.get("reverified_session")
    if current is None or rv is None:
        return "reverified: never — run `road.py reverify` before working it"
    age = current - int(rv)
    if age >= 20:
        return f"reverified s{rv} — {age} sessions ago, STALE (>=20): re-derive before trusting"
    return f"reverified s{rv} ({age} sessions ago)"


def cmd_list(data: Dict) -> int:
    roads = data.get("roads", [])
    if not roads:
        print("no roads registered (.roads.json empty)")
        return 0
    cur = _session()
    for r in roads:
        units = r.get("ingredients", [])
        landed = sum(1 for u in units if u.get("status") == "landed")
        print(f"{r.get('id')}  [{r.get('status','open'):9s}]  rung {r.get('rung','?')}  "
              f"units {landed}/{len(units)}  — {r.get('title','')}")
        print(f"    authority: {r.get('authority','?')} · consumer: {r.get('consumer','?')}")
        print(f"    {_staleness_banner(r, cur)}")
    return 0


def cmd_show(data: Dict, road_id: str) -> int:
    r = _find(data, road_id)
    if not r:
        print(f"no such road: {road_id}", file=sys.stderr)
        return 1
    print(json.dumps(r, indent=2, ensure_ascii=False))
    return 0


def cmd_next(data: Dict) -> int:
    cur = _session()
    any_out = False
    for r in data.get("roads", []):
        if r.get("status") not in ("open", "active"):
            continue
        nxt = next((u for u in r.get("ingredients", [])
                    if u.get("status") == "open"), None)
        if nxt:
            any_out = True
            print(f"{r.get('id')} → {nxt.get('id')}: {nxt.get('what','')}")
            print(f"    verify-by: {nxt.get('verify','(none recorded)')}")
            print(f"    {_staleness_banner(r, cur)}")
    if not any_out:
        print("no open salvage units on any open road")
    return 0


def cmd_land(data: Dict, road_id: str, unit_id: str,
             session: Optional[int], note: str) -> int:
    r = _find(data, road_id)
    if not r:
        print(f"no such road: {road_id}", file=sys.stderr)
        return 1
    for u in r.get("ingredients", []):
        if u.get("id") == unit_id:
            u["status"] = "landed"
            u["landed_session"] = session if session is not None else _session()
            if note:
                u["notes"] = (u.get("notes", "") + " | " + note).strip(" |")
            if all(x.get("status") in ("landed", "superseded")
                   for x in r.get("ingredients", [])):
                r["status"] = "landed"
            save(data)
            print(f"landed {road_id}/{unit_id} (s{u['landed_session']})"
                  + (f" — road COMPLETE" if r["status"] == "landed" else ""))
            return 0
    print(f"no such unit: {unit_id} on {road_id}", file=sys.stderr)
    return 1


def cmd_reverify(data: Dict, road_id: str, session: Optional[int]) -> int:
    r = _find(data, road_id)
    if not r:
        print(f"no such road: {road_id}", file=sys.stderr)
        return 1
    print("The s833 two-command staleness check — run BOTH, then stamp:")
    print("  1. re-measure the members:  (collectAxioms / #print / read the "
          "declarations the road's units name — are they still as recorded?)")
    print(f"  2. git log -S \"{road_id}\" --oneline   (and -S each unit's key "
          "name: has someone already executed part of this?)")
    r["reverified_session"] = session if session is not None else _session()
    r["reverified_at"] = _now()
    save(data)
    print(f"stamped {road_id} reverified at s{r['reverified_session']}")
    return 0


def cmd_briefing(data: Dict) -> int:
    roads = [r for r in data.get("roads", [])
             if r.get("status") in ("open", "active")]
    if not roads:
        print("_(no open roads)_")
        return 0
    cur = _session()
    for r in roads:
        units = r.get("ingredients", [])
        landed = sum(1 for u in units if u.get("status") == "landed")
        nxt = next((u for u in units if u.get("status") == "open"), None)
        print(f"- **{r.get('id')}** ({landed}/{len(units)} units) — {r.get('title','')}")
        if nxt:
            print(f"  - next unit: `{nxt.get('id')}` — {nxt.get('what','')}")
        print(f"  - {_staleness_banner(r, cur)} · authority: {r.get('authority','?')}")
    return 0


def validate(data: Dict) -> List[str]:
    errs: List[str] = []
    seen = set()
    for r in data.get("roads", []):
        rid = r.get("id", "?")
        if rid in seen:
            errs.append(f"duplicate road id {rid}")
        seen.add(rid)
        if r.get("status") not in VALID_ROAD_STATUS:
            errs.append(f"{rid}: bad status {r.get('status')}")
        for field in ("title", "target_claim", "consumer", "authority"):
            if not r.get(field):
                errs.append(f"{rid}: missing {field}")
        if r.get("rung") not in (1, 2, 3):
            errs.append(f"{rid}: rung must be 1/2/3")
        if not r.get("ingredients"):
            errs.append(f"{rid}: no salvage units — a road without units is a "
                        "monolith, the exact prop-005 failure")
        useen = set()
        for u in r.get("ingredients", []):
            uid = u.get("id", "?")
            if uid in useen:
                errs.append(f"{rid}/{uid}: duplicate unit id")
            useen.add(uid)
            if u.get("status") not in VALID_UNIT_STATUS:
                errs.append(f"{rid}/{uid}: bad unit status {u.get('status')}")
            if not u.get("what"):
                errs.append(f"{rid}/{uid}: missing 'what'")
            if not u.get("verify"):
                errs.append(f"{rid}/{uid}: missing 'verify' — a unit without a "
                            "verification command is a claim, not a task")
    return errs


def self_test() -> int:
    import copy
    failures = 0

    def check(label, cond, why):
        nonlocal failures
        failures += 0 if cond else 1
        print(f"  {'PASS' if cond else 'FAIL'}  {label:22s} ({why})")

    good = {"version": 1, "roads": [{
        "id": "road-test-001", "title": "t", "target_claim": "c",
        "consumer": "x", "authority": "a", "rung": 3, "status": "open",
        "ingredients": [{"id": "u1", "what": "w", "verify": "v",
                         "status": "open"}],
    }]}
    check("valid-road", validate(good) == [], "well-formed road validates")
    bad = copy.deepcopy(good)
    bad["roads"][0]["ingredients"] = []
    check("monolith-refused", any("monolith" in e for e in validate(bad)),
          "a road without salvage units is refused (the prop-005 shape)")
    bad2 = copy.deepcopy(good)
    del bad2["roads"][0]["consumer"]
    check("island-refused", any("consumer" in e for e in validate(bad2)),
          "a road without a consumer is refused (the UnitaryBundleLift shape)")
    bad3 = copy.deepcopy(good)
    del bad3["roads"][0]["ingredients"][0]["verify"]
    check("unverifiable-refused", any("verify" in e for e in validate(bad3)),
          "a unit without a verify command is refused")
    live = load()
    live_errs = validate(live) if live.get("roads") else []
    check("live-db-valid", live_errs == [],
          "the committed .roads.json validates" if live.get("roads")
          else "no live db yet — vacuous pass")
    for e in live_errs:
        print(f"        live error: {e}")
    print(f"  {'all fixtures pass' if not failures else str(failures) + ' fixture(s) FAILED'}")
    return 1 if failures else 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("command", nargs="?", default="list",
                    choices=["list", "show", "next", "land", "reverify", "validate"])
    ap.add_argument("args", nargs="*")
    ap.add_argument("--session", type=int)
    ap.add_argument("--note", default="")
    ap.add_argument("--briefing", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()

    if args.self_test:
        return self_test()
    data = load()
    if args.briefing:
        return cmd_briefing(data)
    if args.command == "list":
        return cmd_list(data)
    if args.command == "validate":
        errs = validate(data)
        for e in errs:
            print(f"  ✗ {e}")
        print("valid" if not errs else f"{len(errs)} error(s)")
        return 1 if errs else 0
    if args.command == "show":
        return cmd_show(data, args.args[0]) if args.args else 1
    if args.command == "next":
        return cmd_next(data)
    if args.command == "land":
        if len(args.args) < 2:
            print("land needs <road-id> <unit-id>", file=sys.stderr)
            return 1
        return cmd_land(data, args.args[0], args.args[1], args.session, args.note)
    if args.command == "reverify":
        return cmd_reverify(data, args.args[0], args.session) if args.args else 1
    return 1


if __name__ == "__main__":
    sys.exit(main())
