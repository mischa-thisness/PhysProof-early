#!/usr/bin/env python3
"""
pantograph-fast-audit.py — Fast comprehensive audit using persistent sessions.

Groups sorrys by module, uses one persistent Pantograph session per module,
and tries a quick tactic battery on each sorry. Much faster than spawning
a new process per sorry.

Usage:
    python3 scripts/pantograph-fast-audit.py                    # full sweep
    python3 scripts/pantograph-fast-audit.py --emit             # emit to dashboard
    python3 scripts/pantograph-fast-audit.py --tactic-timeout 30 # per-tactic timeout
"""

import argparse
import json
import os
import select
import subprocess
import sys
import time
from datetime import datetime, timezone

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")
AUDIT_FILE = os.path.join(PROJECT_DIR, ".pantograph-audit.json")
INVOKE_SCRIPT = os.path.join(PROJECT_DIR, "scripts", "pantograph-invoke.sh")
EMIT_SCRIPT = os.path.join(PROJECT_DIR, "scripts", "emit.sh")

# Fast tactic battery — ordered by speed (fast closers first)
FAST_BATTERY = [
    "rfl",
    "trivial",
    "contradiction",
    "omega",
    "norm_num",
    "ring",
    "simp",
    "linarith",
    "positivity",
    "decide",
    "aesop",
    "exact?",
    "apply?",
    "field_simp",
    "ext",
    "constructor",
]

# Two-step combos
COMBOS = [
    ["simp", "ring"],
    ["push_neg", "simp"],
    ["ext", "simp"],
    ["intro _", "exact?"],
    ["field_simp", "ring"],
    ["push_neg", "omega"],
    ["simp", "linarith"],
    ["constructor", "exact?"],
]


class PersistentSession:
    """A persistent Pantograph REPL session for a single module."""

    def __init__(self, module: str, tactic_timeout: int = 30):
        self.module = module
        self.tactic_timeout = tactic_timeout
        self.proc = None
        self.state_counter = 0

    def start(self) -> bool:
        try:
            self.proc = subprocess.Popen(
                ["bash", INVOKE_SCRIPT, self.module],
                stdin=subprocess.PIPE,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True,
                cwd=PROJECT_DIR,
            )
            line = self._read_line(timeout=120)
            if line and "ready." in line:
                return True
            return False
        except Exception as e:
            print(f"    [session] Failed to start for {self.module}: {e}", file=sys.stderr)
            return False

    def send(self, cmd_json: str) -> dict:
        if self.proc is None:
            return {"error": "not_started"}
        try:
            self.proc.stdin.write(cmd_json + "\n")
            self.proc.stdin.flush()
            line = self._read_line(timeout=self.tactic_timeout)
            if line is None:
                return {"error": "timeout"}
            return json.loads(line)
        except BrokenPipeError:
            return {"error": "broken_pipe"}
        except json.JSONDecodeError:
            return {"error": "bad_json"}
        except Exception as e:
            return {"error": str(e)}

    def _read_line(self, timeout: int = 30) -> str | None:
        if self.proc is None:
            return None
        try:
            ready, _, _ = select.select([self.proc.stdout], [], [], timeout)
            if ready:
                line = self.proc.stdout.readline()
                return line.strip() if line else None
            return None
        except Exception:
            return None

    def close(self):
        if self.proc:
            try:
                self.proc.stdin.close()
                self.proc.terminate()
                self.proc.wait(timeout=5)
            except Exception:
                try:
                    self.proc.kill()
                except Exception:
                    pass
            self.proc = None

    def reset(self):
        """Reset state counter."""
        resp = self.send('reset {}')
        self.state_counter = 0
        return resp

    def try_sorry(self, fqn: str, decl_name: str = "", all_sorry_names: set = None,
                  verbose: bool = False) -> dict:
        """Try to prove a sorry using the tactic battery.

        Filters out circular proofs where exact?/apply? find the sorry'd
        declaration itself or other sorry'd declarations.

        Returns:
            {"status": "proved", "tactics": [...], "suggestion": str, "elapsed": float}
            {"status": "circular", "tactics": [...], "suggestion": str, "elapsed": float}
            {"status": "failed", "nodesExplored": int, "elapsed": float}
            {"status": "error", "error": str, "elapsed": float}
            {"status": "no_goals", "elapsed": float}
        """
        start = time.time()
        if all_sorry_names is None:
            all_sorry_names = set()

        # Reset state
        self.reset()

        # Start goal
        resp = self.send(f'goal.start {{"copyFrom": "{fqn}"}}')
        if "error" in resp:
            return {"status": "error", "error": resp.get("desc", resp.get("error", "?")), "elapsed": time.time() - start}

        root_state = resp.get("stateId", 0)

        # Try sorry to check if there's actually a goal
        resp = self.send(f'goal.tactic {{"stateId": {root_state}, "goalId": 0, "tactic": "sorry"}}')
        if "error" in resp:
            # No goal to solve
            return {"status": "no_goals", "elapsed": time.time() - start}

        nodes_explored = 0

        def _is_circular(resp_data: dict, tactic: str) -> tuple[bool, str]:
            """Check if a tactic result uses circular references.

            Returns (is_circular, suggestion_text).
            """
            suggestion = ""
            messages = resp_data.get("messages", [])
            for m in messages:
                data = m.get("data", "")
                if "Try this" in data:
                    suggestion = data
                    break

            if not suggestion:
                # For non-suggestion tactics (simp, ring, etc.), check hasSorry
                has_sorry = resp_data.get("hasSorry", False)
                return (has_sorry, "")

            # Check if suggestion references any sorry'd declaration
            # Match against FQN last component and full decl name
            fqn_last = fqn.split(".")[-1]
            if fqn_last in suggestion or decl_name in suggestion:
                return (True, suggestion)

            # Check against ALL sorry'd names (cross-sorry circularity)
            for sorry_name in all_sorry_names:
                if sorry_name in suggestion:
                    return (True, suggestion)

            return (False, suggestion)

        # Phase 1: Single tactics
        for tactic in FAST_BATTERY:
            # Reset and start fresh for each tactic
            self.reset()
            resp = self.send(f'goal.start {{"copyFrom": "{fqn}"}}')
            if "error" in resp:
                continue

            state_id = resp.get("stateId", 0)
            resp = self.send(f'goal.tactic {{"stateId": {state_id}, "goalId": 0, "tactic": {json.dumps(tactic)}}}')
            nodes_explored += 1

            if "error" not in resp and resp.get("goals") is not None:
                goals = resp.get("goals", [])
                has_sorry = resp.get("hasSorry", False)
                if len(goals) == 0:
                    circular, suggestion = _is_circular(resp, tactic)
                    if circular:
                        if verbose:
                            print(f"      {tactic} → CIRCULAR: {suggestion[:100]}")
                        continue  # Skip circular, try other tactics
                    if not has_sorry:
                        elapsed = time.time() - start
                        return {"status": "proved", "tactics": [tactic],
                                "suggestion": suggestion, "elapsed": elapsed}
                if verbose and len(goals) < 1:
                    print(f"      {tactic} → {len(goals)} goals")

        # Phase 2: Two-step combos
        for combo in COMBOS:
            self.reset()
            resp = self.send(f'goal.start {{"copyFrom": "{fqn}"}}')
            if "error" in resp:
                continue

            state_id = resp.get("stateId", 0)
            success = True
            for step_idx, step in enumerate(combo):
                resp = self.send(f'goal.tactic {{"stateId": {state_id}, "goalId": 0, "tactic": {json.dumps(step)}}}')
                nodes_explored += 1
                if "error" in resp or resp.get("goals") is None:
                    success = False
                    break
                goals = resp.get("goals", [])
                has_sorry = resp.get("hasSorry", False)
                if len(goals) == 0:
                    circular, suggestion = _is_circular(resp, step)
                    if circular:
                        success = False
                        break
                    if not has_sorry:
                        elapsed = time.time() - start
                        return {"status": "proved", "tactics": combo[:step_idx+1],
                                "suggestion": suggestion, "elapsed": elapsed}
                state_id = resp.get("nextStateId", state_id + 1)

        elapsed = time.time() - start
        return {"status": "failed", "nodesExplored": nodes_explored, "elapsed": elapsed}


def emit(event_type, target, message):
    try:
        subprocess.run(
            [EMIT_SCRIPT, event_type, target, message[:500]],
            capture_output=True, timeout=10, cwd=PROJECT_DIR,
        )
    except Exception:
        pass


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--tactic-timeout", type=int, default=30)
    parser.add_argument("--emit", action="store_true")
    parser.add_argument("--max", type=int, default=0)
    parser.add_argument("--verbose", action="store_true")
    args = parser.parse_args()

    with open(SORRY_DB) as f:
        db = json.load(f)

    open_sorrys = [s for s in db["sorrys"] if s.get("status") == "open"]
    if args.max > 0:
        open_sorrys = open_sorrys[:args.max]

    total = len(open_sorrys)

    # Group by module
    by_module = {}
    for s in open_sorrys:
        module = s["file"].replace("/", ".").removesuffix(".lean")
        by_module.setdefault(module, []).append(s)

    # Build set of ALL sorry'd declaration names for cross-circularity detection
    all_sorry_names = set()
    for s in db["sorrys"]:
        if s.get("status") == "open":
            all_sorry_names.add(s["decl_name"])
            fqn = s.get("pantograph_fqn", "")
            if fqn:
                # Add all suffixes of the FQN
                parts = fqn.split(".")
                for i in range(len(parts)):
                    all_sorry_names.add(".".join(parts[i:]))

    print(f"Fast Pantograph audit: {total} sorrys across {len(by_module)} modules")
    print(f"Tactic battery: {len(FAST_BATTERY)} single + {len(COMBOS)} combos")
    print(f"Circularity filter: {len(all_sorry_names)} sorry names tracked\n")

    results = {
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "total": total,
        "proved": [],
        "circular": [],
        "failed": [],
        "error": [],
        "timeout": [],
        "no_goals": [],
    }

    proved_count = 0
    processed = 0
    start_time = time.time()

    for module, sorrys in sorted(by_module.items()):
        print(f"\n  Module: {module} ({len(sorrys)} sorrys)")

        session = PersistentSession(module, tactic_timeout=args.tactic_timeout)
        if not session.start():
            print(f"    FAILED to start session")
            for s in sorrys:
                results["error"].append({"name": s["decl_name"], "error": "session_start_failed"})
                processed += 1
            continue

        for s in sorrys:
            processed += 1
            name = s["decl_name"]
            fqn = s.get("pantograph_fqn", "")

            if not fqn:
                print(f"    [{processed}/{total}] {name} — no FQN")
                results["error"].append({"name": name, "error": "no_fqn"})
                continue

            print(f"    [{processed}/{total}] {name}...", end=" ", flush=True)

            result = session.try_sorry(fqn, decl_name=name,
                                       all_sorry_names=all_sorry_names,
                                       verbose=args.verbose)
            status = result.get("status")
            elapsed = result.get("elapsed", 0)

            if status == "proved":
                proved_count += 1
                tactics = result.get("tactics", [])
                suggestion = result.get("suggestion", "")[:150]
                print(f"PROVED! ({', '.join(tactics)}) [{elapsed:.1f}s]")
                if suggestion:
                    print(f"      suggestion: {suggestion}")
                results["proved"].append({
                    "name": name,
                    "file": s.get("file", ""),
                    "tactics": tactics,
                    "suggestion": suggestion,
                    "elapsed": elapsed,
                })
                if args.emit:
                    emit("proved", name, f"[pantograph-audit] NON-CIRCULAR proof via {', '.join(tactics)}: {suggestion[:200]}")
            elif status == "no_goals":
                print(f"no_goals [{elapsed:.1f}s]")
                results["no_goals"].append({"name": name, "elapsed": elapsed})
            elif status == "failed":
                nodes = result.get("nodesExplored", 0)
                print(f"failed ({nodes} nodes) [{elapsed:.1f}s]")
                results["failed"].append({"name": name, "nodesExplored": nodes})
            elif status == "error":
                err = result.get("error", "?")[:80]
                print(f"error: {err} [{elapsed:.1f}s]")
                results["error"].append({"name": name, "error": err})
            else:
                print(f"unknown: {status} [{elapsed:.1f}s]")

            # Progress every 20
            if processed % 20 == 0:
                elapsed_total = time.time() - start_time
                rate = proved_count / processed * 100 if processed else 0
                eta = (elapsed_total / processed) * (total - processed) / 60 if processed else 0
                print(f"\n    --- Progress: {processed}/{total}, {proved_count} proved ({rate:.0f}%), ETA: {eta:.0f} min ---\n")

        session.close()

    elapsed_total = time.time() - start_time

    # Summary
    print(f"\n{'=' * 60}")
    print(f"  Fast Pantograph Audit Complete")
    print(f"  Time: {elapsed_total/60:.1f} minutes")
    print(f"  Total: {total}")
    print(f"  GENUINE proofs: {len(results['proved'])} ({len(results['proved'])/total*100:.0f}%)")
    print(f"  Failed (all tactics circular or wrong): {len(results['failed'])}")
    print(f"  No goals (def/instance sorry): {len(results['no_goals'])}")
    print(f"  Error: {len(results['error'])}")
    print(f"{'=' * 60}")

    if results["proved"]:
        print(f"\n  Auto-provable sorrys:")
        for p in results["proved"]:
            print(f"    {p['name']} — {', '.join(p['tactics'])}")

    if results["no_goals"]:
        print(f"\n  No-goal sorrys (def/instance with sorry in body, not type):")
        for ng in results["no_goals"]:
            print(f"    {ng['name']}")

    # Save
    results["elapsed_seconds"] = round(elapsed_total, 1)
    with open(AUDIT_FILE, "w") as f:
        json.dump(results, f, indent=2)
    print(f"\n  Results saved to {AUDIT_FILE}")

    if args.emit:
        emit("milestone", "pantograph-fast-audit",
             f"Audit complete: {len(results['proved'])}/{total} auto-provable "
             f"({len(results['proved'])/total*100:.0f}%), "
             f"{len(results['no_goals'])} no-goals (def/instance sorrys)")


if __name__ == "__main__":
    main()
