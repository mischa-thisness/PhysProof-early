#!/usr/bin/env python3
"""
pantograph-scan.py — Sorry-DB Goal State Extraction via Pantograph.

For each open sorry in .sorry-db, uses Pantograph's `goal.start {"copyFrom": ...}`
to extract the exact goal state (type signature as Lean sees it). Merges results
back into .sorry-db as `goal_state` fields. Also extracts tactic invocations from
proved declarations and writes them to .tactic-invocations.json.

Approach:
  1. Read .sorry-db for open sorrys, grouped by file
  2. For each unique file, start a Pantograph session importing that module
  3. For each sorry in that file, try `goal.start {"copyFrom": "FQN"}`
  4. If found, extract goal state via `goal.print`
  5. Also inspect proved declarations for value/proof structure
  6. Merge goal_state into .sorry-db
  7. Write tactic invocations to .tactic-invocations.json

Usage:
  python3 scripts/pantograph-scan.py               # full scan
  python3 scripts/pantograph-scan.py --dry-run      # show what would be done
  python3 scripts/pantograph-scan.py --file FILE    # scan single file
  python3 scripts/pantograph-scan.py --timeout 90   # per-file timeout in seconds
"""

import argparse
import json
import os
import re
import subprocess
import sys
import time
from pathlib import Path

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")
INVOKE_SCRIPT = os.path.join(PROJECT_DIR, "scripts", "pantograph-invoke.sh")
TACTIC_INVOCATIONS_FILE = os.path.join(PROJECT_DIR, ".tactic-invocations.json")

# Timeout per file (seconds) — loading Mathlib-heavy modules can be slow
DEFAULT_TIMEOUT = 120


def file_to_module(file_path: str) -> str:
    """Convert a file path like PhysProof/Foo/Bar.lean to module name PhysProof.Foo.Bar."""
    return file_path.replace("/", ".").removesuffix(".lean")


def parse_namespaces_from_file(file_path: str) -> list[str]:
    """Parse namespace declarations from a Lean source file.

    Returns a list of namespace prefixes that declarations in this file
    might be qualified under. Tracks namespace open/end to build the
    stack at each point in the file.

    For example, if a file has:
      namespace PhysProof
      namespace BoundedSelfAdjoint
    Then declarations inside could be PhysProof.BoundedSelfAdjoint.X
    """
    full_path = os.path.join(PROJECT_DIR, file_path)
    if not os.path.isfile(full_path):
        return ["PhysProof"]

    namespaces = set()
    stack = []

    try:
        with open(full_path) as f:
            for line in f:
                stripped = line.strip()

                # Match `namespace Foo`
                m = re.match(r'^namespace\s+(\S+)', stripped)
                if m:
                    stack.append(m.group(1))
                    ns = ".".join(stack)
                    namespaces.add(ns)
                    continue

                # Match `end Foo` or bare `end`
                m = re.match(r'^end(?:\s+(\S+))?\s*$', stripped)
                if m:
                    if stack:
                        stack.pop()
                    continue

                # Match `section Foo` (sections don't create namespaces but
                # we track them for completeness)
                # Actually sections DO NOT create namespace prefixes, skip
    except IOError:
        pass

    # Always include PhysProof as a fallback
    namespaces.add("PhysProof")

    return sorted(namespaces, key=len, reverse=True)  # longest first


# Cache parsed namespaces per file
_namespace_cache: dict[str, list[str]] = {}


def get_namespaces(file_path: str) -> list[str]:
    """Get namespaces for a file (cached)."""
    if file_path not in _namespace_cache:
        _namespace_cache[file_path] = parse_namespaces_from_file(file_path)
    return _namespace_cache[file_path]


def build_fqn_candidates(decl_name: str, file_path: str = "") -> list[str]:
    """Generate fully-qualified name candidates for a declaration.

    The sorry-db stores short names. We try namespace prefixes parsed from
    the source file, plus common patterns.
    """
    candidates = []
    seen = set()

    def add(name: str):
        if name not in seen:
            candidates.append(name)
            seen.add(name)

    # If we have the file, try all namespace prefixes
    if file_path:
        namespaces = get_namespaces(file_path)
        for ns in namespaces:
            add(f"{ns}.{decl_name}")

    # Always try PhysProof.declName
    add(f"PhysProof.{decl_name}")

    # Try direct name
    add(decl_name)

    # Try _root_.declName for private things (won't work but doesn't hurt)
    add(f"_root_.{decl_name}")

    return candidates


def run_pantograph_session(module_name: str, commands: list[str],
                           timeout: int = DEFAULT_TIMEOUT) -> list[dict]:
    """Run a Pantograph session with given commands, return parsed responses.

    Each command is a single-line JSON string. Returns a list of parsed
    JSON responses (one per command). Skips the initial "ready." line.
    """
    input_text = "\n".join(commands) + "\n"

    try:
        result = subprocess.run(
            ["bash", INVOKE_SCRIPT, module_name],
            input=input_text,
            capture_output=True,
            text=True,
            timeout=timeout,
            cwd=PROJECT_DIR,
        )
    except subprocess.TimeoutExpired:
        return [{"error": "timeout", "desc": f"Pantograph timed out after {timeout}s"}]
    except Exception as e:
        return [{"error": "exception", "desc": str(e)}]

    # Parse response lines, skipping "ready."
    responses = []
    for line in result.stdout.strip().split("\n"):
        line = line.strip()
        if not line or line == "ready.":
            continue
        try:
            responses.append(json.loads(line))
        except json.JSONDecodeError:
            responses.append({"error": "parse", "desc": f"Bad JSON: {line[:200]}"})

    return responses


def extract_goal_for_sorry(module_name: str, decl_name: str,
                           file_path: str = "",
                           timeout: int = DEFAULT_TIMEOUT) -> dict | None:
    """Try to extract the goal state for a single sorry'd declaration.

    Tries multiple FQN candidates. Returns a dict with goal_state info
    or None if all attempts fail.
    """
    candidates = build_fqn_candidates(decl_name, file_path)

    # Build commands: try each candidate with goal.start + goal.print
    commands = []
    for fqn in candidates:
        commands.append(f'goal.start {{"copyFrom": "{fqn}"}}')

    responses = run_pantograph_session(module_name, commands, timeout)

    # Find the first successful goal.start (returns stateId)
    for i, resp in enumerate(responses):
        if "stateId" in resp:
            state_id = resp["stateId"]
            fqn = candidates[i] if i < len(candidates) else candidates[0]

            # Now get the goal print
            print_commands = [
                f'goal.start {{"copyFrom": "{fqn}"}}',
                f'goal.print {{"stateId": 0, "goals": true}}',
            ]
            print_responses = run_pantograph_session(module_name, print_commands, timeout)

            for pr in print_responses:
                if "goals" in pr and pr["goals"]:
                    goal = pr["goals"][0]
                    target_pp = goal.get("target", {}).get("pp", "")
                    variables = []
                    for v in goal.get("vars", []):
                        variables.append({
                            "name": v.get("name", ""),
                            "type": v.get("type", {}).get("pp", ""),
                        })
                    return {
                        "fqn": fqn,
                        "goal_state": target_pp,
                        "variables": variables,
                    }

            # If goal.print failed but goal.start succeeded, return partial
            return {
                "fqn": fqn,
                "goal_state": f"(goal.start succeeded for {fqn} but goal.print failed)",
                "variables": [],
            }

    return None


def batch_extract_goals(module_name: str, decl_names: list[str],
                        file_path: str = "",
                        timeout: int = DEFAULT_TIMEOUT) -> dict:
    """Extract goals for multiple sorrys in a single Pantograph session.

    More efficient than one session per sorry. Returns a dict mapping
    decl_name -> goal info dict (or None if not found).

    Strategy: send all goal.start commands at once, then goal.print for
    those that succeeded.
    """
    results = {}

    # Phase 1: Try goal.start for each decl
    commands = []
    fqn_map = {}  # command_index -> (decl_name, fqn)

    for decl_name in decl_names:
        candidates = build_fqn_candidates(decl_name, file_path)
        for fqn in candidates:
            idx = len(commands)
            commands.append(f'goal.start {{"copyFrom": "{fqn}"}}')
            fqn_map[idx] = (decl_name, fqn)

    if not commands:
        return results

    responses = run_pantograph_session(module_name, commands, timeout)

    # Find successful starts
    successful = {}  # decl_name -> (state_id, fqn)
    for i, resp in enumerate(responses):
        if i not in fqn_map:
            continue
        decl_name, fqn = fqn_map[i]
        if decl_name in successful:
            continue  # already found
        if "stateId" in resp:
            successful[decl_name] = (resp["stateId"], fqn)

    # Phase 2: For each successful start, get goal.print in a new session
    # (state IDs are session-local, so we need individual sessions for print)
    for decl_name, (_, fqn) in successful.items():
        print_commands = [
            f'goal.start {{"copyFrom": "{fqn}"}}',
            f'goal.print {{"stateId": 0, "goals": true}}',
        ]
        print_responses = run_pantograph_session(module_name, print_commands, timeout)

        goal_found = False
        for pr in print_responses:
            if "goals" in pr and pr["goals"]:
                goal = pr["goals"][0]
                target_pp = goal.get("target", {}).get("pp", "")
                variables = []
                for v in goal.get("vars", []):
                    variables.append({
                        "name": v.get("name", ""),
                        "type": v.get("type", {}).get("pp", ""),
                    })
                results[decl_name] = {
                    "fqn": fqn,
                    "goal_state": target_pp,
                    "variables": variables,
                }
                goal_found = True
                break

        if not goal_found:
            results[decl_name] = {
                "fqn": fqn,
                "goal_state": "(goal.start succeeded but goal.print failed)",
                "variables": [],
            }

    # Mark failures
    for decl_name in decl_names:
        if decl_name not in results:
            results[decl_name] = None

    return results


def extract_proved_invocations(module_name: str, decl_names: list[str],
                               file_path: str = "",
                               timeout: int = DEFAULT_TIMEOUT) -> list[dict]:
    """Extract type/value info for proved declarations to analyze proof patterns.

    Uses env.inspect with value=true to see proof term structure.
    """
    invocations = []

    # Build inspect commands for all proved decls
    commands = []
    name_map = {}

    for decl_name in decl_names:
        candidates = build_fqn_candidates(decl_name, file_path)
        for fqn in candidates:
            idx = len(commands)
            commands.append(
                f'env.inspect {{"name": "{fqn}", "source": true, "value": true}}'
            )
            name_map[idx] = (decl_name, fqn)

    if not commands:
        return invocations

    responses = run_pantograph_session(module_name, commands, timeout)

    seen = set()
    for i, resp in enumerate(responses):
        if i not in name_map:
            continue
        decl_name, fqn = name_map[i]
        if decl_name in seen:
            continue

        if "type" in resp and "error" not in resp:
            seen.add(decl_name)
            value_pp = resp.get("value", {}).get("pp", "")
            type_pp = resp.get("type", {}).get("pp", "")

            # Extract tactic names from value (heuristic: look for known patterns)
            tactics_used = extract_tactics_from_value(value_pp)

            invocations.append({
                "name": decl_name,
                "fqn": fqn,
                "module": resp.get("module", module_name),
                "type": type_pp,
                "value_snippet": value_pp[:500] if value_pp else "",
                "tactics": tactics_used,
                "source_start": resp.get("sourceStart", {}),
                "source_end": resp.get("sourceEnd", {}),
            })

    return invocations


def extract_tactics_from_value(value_pp: str) -> list[str]:
    """Heuristic extraction of tactic names from a proof term pretty-print.

    This is approximate — proof terms don't directly show tactic names,
    but we can identify common Lean proof term patterns that correspond
    to specific tactics.
    """
    tactics = []

    # Common proof term patterns -> likely tactic
    patterns = {
        r"\bsorry\b": "sorry",
        r"\btrivial\b": "trivial",
        r"\brfl\b": "rfl",
        r"\bEq\.mpr\b": "rw/simp",
        r"\bEq\.subst\b": "subst",
        r"\bAnd\.intro\b": "constructor/and_iff",
        r"\bOr\.inl\b": "left",
        r"\bOr\.inr\b": "right",
        r"\bExists\.intro\b": "use/exact ⟨...⟩",
        r"\bFunext\b": "funext/ext",
        r"\bpropext\b": "ext",
        r"\bClassical\.choice\b": "classical",
        r"\bAbsurd\b": "absurd/contradiction",
        r"\bNot\.elim\b": "contradiction",
        r"\bDecidable\.decide\b": "decide",
        r"\bnative_decide\b": "native_decide",
        r"\bNorm_num\b": "norm_num",
        r"\bSiNorm\b": "simp/norm",
        r"\bOmega\b": "omega",
    }

    for pattern, tactic in patterns.items():
        if re.search(pattern, value_pp):
            tactics.append(tactic)

    return tactics


def load_sorry_db() -> dict:
    """Load .sorry-db."""
    with open(SORRY_DB) as f:
        return json.load(f)


def save_sorry_db(db: dict) -> None:
    """Save .sorry-db."""
    with open(SORRY_DB, "w") as f:
        json.dump(db, f, indent=2, ensure_ascii=False)
        f.write("\n")


def main():
    parser = argparse.ArgumentParser(
        description="Extract goal states from Pantograph for open sorrys"
    )
    parser.add_argument(
        "--dry-run", action="store_true",
        help="Show what would be done without running Pantograph",
    )
    parser.add_argument(
        "--file", type=str, default=None,
        help="Scan only sorrys in this file (e.g. PhysProof/Analysis/...lean)",
    )
    parser.add_argument(
        "--timeout", type=int, default=DEFAULT_TIMEOUT,
        help=f"Per-file Pantograph timeout in seconds (default: {DEFAULT_TIMEOUT})",
    )
    parser.add_argument(
        "--skip-invocations", action="store_true",
        help="Skip extracting tactic invocations from proved declarations",
    )
    args = parser.parse_args()

    # Verify pantograph-invoke.sh exists
    if not os.path.isfile(INVOKE_SCRIPT):
        print(f"ERROR: {INVOKE_SCRIPT} not found", file=sys.stderr)
        sys.exit(1)

    # Load sorry-db
    db = load_sorry_db()
    sorrys = db.get("sorrys", [])

    # Group sorrys by file
    open_by_file: dict[str, list[dict]] = {}
    done_by_file: dict[str, list[dict]] = {}

    for s in sorrys:
        f = s["file"]
        if args.file and f != args.file:
            continue
        if s["status"] == "open":
            open_by_file.setdefault(f, []).append(s)
        elif s["status"] == "done":
            done_by_file.setdefault(f, []).append(s)

    total_open = sum(len(v) for v in open_by_file.values())
    total_files = len(open_by_file)

    print(f"Pantograph scan: {total_open} open sorrys across {total_files} files")

    if args.dry_run:
        print("\n[DRY RUN] Would scan:")
        for f, ss in sorted(open_by_file.items()):
            module = file_to_module(f)
            print(f"  {module} ({len(ss)} sorrys)")
            for s in ss:
                print(f"    - {s['decl_name']} (line {s['line']})")
        return

    # Process each file
    all_invocations = []
    goals_found = 0
    goals_failed = 0
    files_skipped = 0

    for file_path in sorted(open_by_file.keys()):
        file_sorrys = open_by_file[file_path]
        module_name = file_to_module(file_path)
        decl_names = [s["decl_name"] for s in file_sorrys]

        print(f"\n--- {module_name} ({len(decl_names)} open sorrys) ---")

        # Extract goals for open sorrys
        start = time.time()
        results = batch_extract_goals(module_name, decl_names,
                                      file_path=file_path, timeout=args.timeout)
        elapsed = time.time() - start

        # Check for timeout/crash
        if len(results) == 0 and len(decl_names) > 0:
            print(f"  SKIP: Pantograph session failed ({elapsed:.1f}s)")
            files_skipped += 1
            continue

        for decl_name, goal_info in results.items():
            if goal_info is not None:
                goals_found += 1
                gs = goal_info["goal_state"]
                fqn = goal_info["fqn"]
                preview = gs[:80].replace("\n", " ")
                print(f"  OK  {decl_name} -> {preview}...")

                # Merge into sorry-db
                for s in sorrys:
                    if s["decl_name"] == decl_name and s["file"] == file_path:
                        s["goal_state"] = gs
                        s["pantograph_fqn"] = fqn
                        if goal_info.get("variables"):
                            s["goal_variables"] = goal_info["variables"]
                        break
            else:
                goals_failed += 1
                print(f"  MISS {decl_name} (symbol not found — may be private)")

        # Extract tactic invocations from proved declarations
        if not args.skip_invocations and file_path in done_by_file:
            done_decls = [s["decl_name"] for s in done_by_file[file_path]]
            if done_decls:
                invocs = extract_proved_invocations(
                    module_name, done_decls,
                    file_path=file_path, timeout=args.timeout
                )
                if invocs:
                    all_invocations.extend(invocs)
                    print(f"  Invocations: {len(invocs)} proved decls inspected")

        print(f"  ({elapsed:.1f}s)")

    # Save updated sorry-db
    save_sorry_db(db)
    print(f"\nUpdated {SORRY_DB}")
    print(f"  Goals found: {goals_found}")
    print(f"  Goals missed: {goals_failed} (private/inaccessible)")
    print(f"  Files skipped: {files_skipped} (timeout/crash)")

    # Save tactic invocations
    if all_invocations:
        # Merge with existing if present
        existing = []
        if os.path.isfile(TACTIC_INVOCATIONS_FILE):
            try:
                with open(TACTIC_INVOCATIONS_FILE) as f:
                    existing = json.load(f)
            except (json.JSONDecodeError, IOError):
                pass

        # Deduplicate by name
        existing_names = {inv["name"] for inv in existing}
        for inv in all_invocations:
            if inv["name"] not in existing_names:
                existing.append(inv)
                existing_names.add(inv["name"])

        with open(TACTIC_INVOCATIONS_FILE, "w") as f:
            json.dump(existing, f, indent=2, ensure_ascii=False)
            f.write("\n")
        print(f"\nWrote {len(existing)} invocations to {TACTIC_INVOCATIONS_FILE}")
    elif not args.skip_invocations:
        print("\nNo tactic invocations extracted (no proved declarations inspected)")


if __name__ == "__main__":
    main()
