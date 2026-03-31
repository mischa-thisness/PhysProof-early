#!/usr/bin/env python3
"""
pantograph-inspect.py — Symbol Resolution for Top Sorrys.

Reads .sorry-db, picks the top N open sorrys by dependency score (count of
`blocks` field), and for each:
  1. Extracts key type names from the goal_state (if available from pantograph-scan)
  2. Uses Pantograph `env.inspect {"name": "..."}` to resolve each symbol
  3. Writes `suggested_imports[]` and `key_symbols[]` back to .sorry-db

This helps proof agents know which Mathlib modules to import and which
symbols are critical for each proof target.

Usage:
  python3 scripts/pantograph-inspect.py            # top 20 by dependency score
  python3 scripts/pantograph-inspect.py --max 50   # top 50
  python3 scripts/pantograph-inspect.py --name X   # inspect specific sorry
"""

import argparse
import json
import os
import re
import subprocess
import sys
import time
from collections import defaultdict
from pathlib import Path

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")
INVOKE_SCRIPT = os.path.join(PROJECT_DIR, "scripts", "pantograph-invoke.sh")

DEFAULT_MAX = 20
DEFAULT_TIMEOUT = 120


def file_to_module(file_path: str) -> str:
    """Convert file path to Lean module name."""
    return file_path.replace("/", ".").removesuffix(".lean")


def run_pantograph_session(module_name: str, commands: list[str],
                           timeout: int = DEFAULT_TIMEOUT) -> list[dict]:
    """Run a Pantograph session with given commands, return parsed responses."""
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
        return [{"error": "timeout", "desc": f"Timed out after {timeout}s"}]
    except Exception as e:
        return [{"error": "exception", "desc": str(e)}]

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


def extract_symbol_names(text: str) -> list[str]:
    """Extract potential Lean symbol names from a type/goal string.

    Looks for capitalized identifiers, dotted names, and known Mathlib
    prefixes that are likely importable symbols.
    """
    symbols = set()

    # Match dotted identifiers like PhysProof.Foo.bar or Mathlib.Foo
    dotted = re.findall(r'\b([A-Z][A-Za-z0-9_]+(?:\.[A-Za-z0-9_]+)+)\b', text)
    symbols.update(dotted)

    # Match standalone capitalized identifiers (type constructors, classes)
    caps = re.findall(r'\b([A-Z][A-Za-z0-9_]{2,})\b', text)
    # Filter out very common/noise terms
    noise = {
        "Type", "Prop", "Sort", "True", "False", "Fin", "Nat", "Int",
        "Real", "Complex", "Bool", "Unit", "String", "List", "Option",
        "Sum", "Prod", "And", "Or", "Not", "Iff", "Eq", "HEq",
        "Exists", "Sigma", "Subtype",
    }
    for c in caps:
        if c not in noise:
            symbols.add(c)

    return sorted(symbols)


def inspect_symbols(module_name: str, symbol_names: list[str],
                    timeout: int = DEFAULT_TIMEOUT) -> dict:
    """Use Pantograph env.inspect to resolve symbols.

    Returns a dict mapping symbol_name -> inspection result (or None if not found).
    """
    results = {}
    if not symbol_names:
        return results

    # Build inspect commands
    commands = []
    name_map = {}

    for sym in symbol_names:
        # Try the symbol as-is (might be fully qualified)
        idx = len(commands)
        commands.append(f'env.inspect {{"name": "{sym}"}}')
        name_map[idx] = sym

    responses = run_pantograph_session(module_name, commands, timeout)

    for i, resp in enumerate(responses):
        if i not in name_map:
            continue
        sym = name_map[i]
        if "error" not in resp and "type" in resp:
            results[sym] = {
                "module": resp.get("module", ""),
                "type": resp.get("type", {}).get("pp", ""),
                "isUnsafe": resp.get("isUnsafe", False),
            }
        else:
            results[sym] = None

    return results


def derive_imports(symbol_info: dict) -> list[str]:
    """Derive suggested import statements from resolved symbol info.

    Maps module names to import statements.
    """
    imports = set()

    for sym, info in symbol_info.items():
        if info is None:
            continue
        module = info.get("module", "")
        if not module:
            continue

        # Convert module to import path
        if module.startswith("Mathlib."):
            imports.add(f"import {module}")
        elif module.startswith("PhysProof."):
            imports.add(f"import {module}")
        elif module.startswith("Init.") or module.startswith("Lean."):
            pass  # Init/Lean are auto-imported
        else:
            imports.add(f"import {module}")

    return sorted(imports)


def score_sorry(sorry: dict) -> float:
    """Compute a dependency-weighted score for prioritization.

    Higher score = more other sorrys depend on this one.
    """
    blocks = sorry.get("blocks", [])
    blocked_by = sorry.get("blocked_by", [])

    # blocks count is the primary signal (how many things does this unblock?)
    # Subtract blocked_by as a tiebreaker (less blocked = more actionable)
    return len(blocks) * 10 - len(blocked_by)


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
        description="Resolve symbols for top priority sorrys via Pantograph"
    )
    parser.add_argument(
        "--max", type=int, default=DEFAULT_MAX,
        help=f"Maximum number of sorrys to inspect (default: {DEFAULT_MAX})",
    )
    parser.add_argument(
        "--name", type=str, default=None,
        help="Inspect a specific sorry by decl_name",
    )
    parser.add_argument(
        "--timeout", type=int, default=DEFAULT_TIMEOUT,
        help=f"Per-file Pantograph timeout in seconds (default: {DEFAULT_TIMEOUT})",
    )
    parser.add_argument(
        "--verbose", action="store_true",
        help="Detailed output",
    )
    args = parser.parse_args()

    # Verify pantograph-invoke.sh
    if not os.path.isfile(INVOKE_SCRIPT):
        print(f"ERROR: {INVOKE_SCRIPT} not found", file=sys.stderr)
        sys.exit(1)

    db = load_sorry_db()
    sorrys = db.get("sorrys", [])

    # Select target sorrys
    if args.name:
        targets = [s for s in sorrys if s["decl_name"] == args.name and s["status"] == "open"]
        if not targets:
            print(f"ERROR: No open sorry named '{args.name}'", file=sys.stderr)
            sys.exit(1)
    else:
        open_sorrys = [s for s in sorrys if s["status"] == "open"]
        open_sorrys.sort(key=score_sorry, reverse=True)
        targets = open_sorrys[:args.max]

    print(f"Inspecting {len(targets)} sorrys for symbol resolution")

    # Group targets by file for efficient Pantograph sessions
    by_file: dict[str, list[dict]] = {}
    for s in targets:
        by_file.setdefault(s["file"], []).append(s)

    total_symbols_resolved = 0
    total_imports_suggested = 0

    for file_path, file_targets in sorted(by_file.items()):
        module_name = file_to_module(file_path)
        print(f"\n--- {module_name} ({len(file_targets)} targets) ---")

        for sorry in file_targets:
            decl_name = sorry["decl_name"]
            goal_state = sorry.get("goal_state", "")
            type_info = sorry.get("description", "")

            # Combine goal_state and description for symbol extraction
            text_to_search = f"{goal_state} {type_info}"

            # Also check the type signature via env.inspect if we have fqn
            fqn = sorry.get("pantograph_fqn", "")
            if fqn:
                inspect_cmds = [
                    f'env.inspect {{"name": "{fqn}", "source": true, "value": true}}'
                ]
                inspect_resp = run_pantograph_session(module_name, inspect_cmds,
                                                     timeout=args.timeout)
                for r in inspect_resp:
                    if "type" in r and "error" not in r:
                        type_pp = r.get("type", {}).get("pp", "")
                        text_to_search += f" {type_pp}"
                        break

            # Extract symbol candidates
            symbols = extract_symbol_names(text_to_search)

            if not symbols:
                print(f"  {decl_name}: no symbols to inspect")
                continue

            if args.verbose:
                print(f"  {decl_name}: inspecting {len(symbols)} symbols: "
                      f"{', '.join(symbols[:5])}...")

            # Resolve symbols via Pantograph
            resolved = inspect_symbols(module_name, symbols, timeout=args.timeout)

            # Build results
            key_symbols = []
            for sym, info in resolved.items():
                if info is not None:
                    total_symbols_resolved += 1
                    key_symbols.append({
                        "name": sym,
                        "module": info["module"],
                        "type_preview": info["type"][:100],
                    })

            suggested_imports = derive_imports(resolved)
            total_imports_suggested += len(suggested_imports)

            # Update sorry-db entry
            for s in sorrys:
                if s["decl_name"] == decl_name and s["file"] == file_path:
                    s["key_symbols"] = key_symbols
                    s["suggested_imports"] = suggested_imports
                    break

            # Report
            found = sum(1 for v in resolved.values() if v is not None)
            missed = sum(1 for v in resolved.values() if v is None)
            print(f"  {decl_name}: {found} resolved, {missed} not found, "
                  f"{len(suggested_imports)} imports suggested")

            if args.verbose and key_symbols:
                for ks in key_symbols[:5]:
                    print(f"    {ks['name']} <- {ks['module']}")
            if args.verbose and suggested_imports:
                for imp in suggested_imports[:5]:
                    print(f"    {imp}")

    # Save
    save_sorry_db(db)
    print(f"\nUpdated {SORRY_DB}")
    print(f"  Symbols resolved: {total_symbols_resolved}")
    print(f"  Imports suggested: {total_imports_suggested}")


if __name__ == "__main__":
    main()
