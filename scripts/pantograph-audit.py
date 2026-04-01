#!/usr/bin/env python3
"""
pantograph-audit.py — Sweep all open sorrys with Pantograph exact? search.

Runs pantograph-search.py on every open sorry in .sorry-db, records which
auto-prove and which don't. Outputs .pantograph-audit.json and optionally
emits live dashboard events.

Usage:
    python3 scripts/pantograph-audit.py                    # full sweep
    python3 scripts/pantograph-audit.py --timeout 60       # 60s per sorry
    python3 scripts/pantograph-audit.py --emit             # emit to dashboard
    python3 scripts/pantograph-audit.py --max 20           # only first 20
    python3 scripts/pantograph-audit.py --apply            # auto-apply proofs
"""

import argparse
import json
import os
import subprocess
import sys
import time
from datetime import datetime, timezone

SORRY_DB = ".sorry-db"
AUDIT_FILE = ".pantograph-audit.json"
SEARCH_SCRIPT = "scripts/pantograph-search.py"
EMIT_SCRIPT = "./scripts/emit.sh"


def load_sorry_db():
    with open(SORRY_DB) as f:
        return json.load(f)


def run_search(name, timeout):
    """Run pantograph-search.py on a single sorry. Returns result dict."""
    cmd = [
        "python3", SEARCH_SCRIPT,
        "--name", name,
        "--timeout", str(timeout),
        "--json",
    ]
    try:
        result = subprocess.run(
            cmd, capture_output=True, text=True,
            timeout=timeout + 30,  # extra buffer
            cwd=os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
        )
        stdout = result.stdout.strip()
        if stdout:
            # Search script mixes progress text with JSON — extract the JSON object
            idx = stdout.find("{")
            if idx >= 0:
                json_str = stdout[idx:]
                parsed = json.loads(json_str)
                # Result is nested under "result" key
                if "result" in parsed:
                    r = parsed["result"]
                    r["searchTree"] = parsed.get("searchTree")
                    return r
                return parsed
        return {"status": "error", "error": result.stderr.strip()[:200]}
    except subprocess.TimeoutExpired:
        return {"status": "timeout"}
    except json.JSONDecodeError as e:
        return {"status": "error", "error": f"invalid JSON: {str(e)[:100]}"}
    except Exception as e:
        return {"status": "error", "error": str(e)[:200]}


def emit(event_type, target, message):
    """Emit to live dashboard."""
    try:
        subprocess.run(
            [EMIT_SCRIPT, event_type, target, message],
            capture_output=True, timeout=10,
        )
    except Exception:
        pass


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--timeout", type=int, default=60)
    parser.add_argument("--max", type=int, default=0, help="Max sorrys to try (0=all)")
    parser.add_argument("--emit", action="store_true")
    parser.add_argument("--apply", action="store_true", help="Auto-apply proved sorrys")
    args = parser.parse_args()

    db = load_sorry_db()
    open_sorrys = [s for s in db["sorrys"] if s.get("status") == "open"]

    if args.max > 0:
        open_sorrys = open_sorrys[:args.max]

    total = len(open_sorrys)
    print(f"Pantograph audit: {total} open sorrys, {args.timeout}s timeout each")
    print(f"Estimated time: {total * args.timeout // 60} minutes\n")

    results = {
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "total": total,
        "proved": [],
        "failed": [],
        "error": [],
        "timeout": [],
    }

    proved_count = 0
    start_time = time.time()

    for i, sorry in enumerate(open_sorrys, 1):
        name = sorry["name"]
        file = sorry.get("file", "?").split("/")[-1]
        elapsed_total = time.time() - start_time
        eta = (elapsed_total / i) * (total - i) if i > 0 else 0

        print(f"  [{i}/{total}] {name} ({file})...", end=" ", flush=True)

        result = run_search(name, args.timeout)
        status = result.get("status", "error")

        if status == "proved":
            proved_count += 1
            tactics = result.get("proofTactics", [])
            term = str(result.get("proofTerm", ""))[:200]
            print(f"PROVED! ({', '.join(tactics)})")
            results["proved"].append({
                "name": name,
                "file": sorry.get("file", ""),
                "tactics": tactics,
                "proofTerm": term,
                "elapsed": result.get("elapsed", 0),
            })
            if args.emit:
                emit("proved", name, f"[pantograph-audit] auto-proved via {', '.join(tactics)}")
        elif status == "timeout":
            print("timeout")
            results["timeout"].append(name)
        elif status == "error":
            err = result.get("error", "unknown")[:80]
            print(f"error: {err}")
            results["error"].append({"name": name, "error": err})
        else:
            print(f"failed ({result.get('nodesExplored', 0)} nodes)")
            results["failed"].append({
                "name": name,
                "nodesExplored": result.get("nodesExplored", 0),
            })

        # Progress report every 10
        if i % 10 == 0:
            rate = proved_count / i * 100
            print(f"\n  --- Progress: {i}/{total}, {proved_count} proved ({rate:.0f}%), "
                  f"ETA: {eta/60:.0f} min ---\n")

    elapsed = time.time() - start_time

    # Summary
    print(f"\n{'=' * 60}")
    print(f"  Pantograph Audit Complete")
    print(f"  Time: {elapsed/60:.1f} minutes")
    print(f"  Total: {total}")
    print(f"  Proved: {len(results['proved'])} ({len(results['proved'])/total*100:.0f}%)")
    print(f"  Failed: {len(results['failed'])}")
    print(f"  Error (FQN): {len(results['error'])}")
    print(f"  Timeout: {len(results['timeout'])}")
    print(f"{'=' * 60}")

    if results["proved"]:
        print(f"\n  Auto-provable sorrys:")
        for p in results["proved"]:
            print(f"    {p['name']} — {', '.join(p['tactics'])}")

    # Save results
    results["elapsed_seconds"] = round(elapsed, 1)
    with open(AUDIT_FILE, "w") as f:
        json.dump(results, f, indent=2)
    print(f"\n  Results saved to {AUDIT_FILE}")

    if args.emit:
        emit("milestone", "pantograph-audit",
             f"Audit complete: {len(results['proved'])}/{total} auto-provable "
             f"({len(results['proved'])/total*100:.0f}%)")


if __name__ == "__main__":
    main()
