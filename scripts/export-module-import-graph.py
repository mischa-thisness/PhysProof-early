#!/usr/bin/env python3
"""
export-module-import-graph.py — PhysProof module-level import DAG.

Walks `PhysProof/**/*.lean`, extracts each file's `import X.Y.Z` directives,
and emits a dependency-graph JSON in the shape that
`PhysProof/Foundations/Metatheory/SheafOfSorries.lean`'s `ModuleDAG` talks
about abstractly. The output is the missing concrete half of the paper's
promise (*The In-Verse Elephant, Compiled*, §6 closing paragraph):

    "... the dependency graph is available as a JSON file served at
     /api/intelligence. The cohomological content is conjectural."

Session 306 landed the Lean-side skeleton (`ModuleDAG`, `ImportLE`, 5
research-direction axioms). This script lands the data side: an actual
JSON file the dashboard can mount at `/api/intelligence`.

## What it emits

`.module-import-graph.json` with:

- `generated`: ISO timestamp
- `modules`: list of every PhysProof module found
- `edges`: list of `{from, to}` project-internal import edges
- `externals`: distinct non-PhysProof (Mathlib, Lean, Std, …) imports
- `stats`: node/edge counts, per-subarea distribution, leaves/roots,
  size in bytes, max fan-in / fan-out
- `subareas`: per top-level directory (Foundations, Physics, ...)
  counts

Not emitted (deliberately, to keep payload small):
- Full per-module external-import lists — only distinct externals
- Transitive closure — re-derive at consumer time via BFS

## Usage

    python3 scripts/export-module-import-graph.py                # write
    python3 scripts/export-module-import-graph.py --stats        # just the stats block
    python3 scripts/export-module-import-graph.py --markdown     # briefing snippet
    python3 scripts/export-module-import-graph.py --no-write     # stdout only

## Integration

- Consumed by `push-dashboard.sh` (adds `intelligence.module_graph`).
- Feeds the `SheafOfSorriesAgenda.graph` Lean-side record whenever a
  future Tier-4 session promotes the research-direction axioms to
  theorems (see `PhysProof/Foundations/Metatheory/SheafOfSorries.lean`).

Added session 308 to close session-306 carry-forward #16.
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
PHYSPROOF_DIR = os.path.join(PROJECT_DIR, "PhysProof")
OUTPUT_PATH = os.path.join(PROJECT_DIR, ".module-import-graph.json")

IMPORT_RE = re.compile(r"^\s*import\s+([A-Za-z][A-Za-z0-9_.]*)")


def path_to_module(path: str) -> str:
    """PhysProof/Foundations/Awareness/Core.lean -> PhysProof.Foundations.Awareness.Core."""
    rel = os.path.relpath(path, PROJECT_DIR)
    if rel.endswith(".lean"):
        rel = rel[: -len(".lean")]
    return rel.replace(os.sep, ".")


def extract_imports(path: str) -> list[str]:
    """Return ordered list of `import X.Y.Z` targets. Handles block comments
    (including the `/- @dashboard ... -/` header PhysProof files start with).

    Strategy: track block-comment depth across lines. On each line, first
    decide whether the line *starts* inside a block comment; if so, process
    the depth delta and skip. Otherwise check for an import; if the line is
    the first non-import, non-comment, non-blank content line, we stop.

    Lean 4 forbids imports after top-level declarations, so the scan window
    is bounded and cheap."""
    out: list[str] = []
    depth = 0  # open block-comment depth on entry to the current line
    with open(path, "r", encoding="utf-8", errors="replace") as fh:
        for line in fh:
            stripped = line.lstrip()
            opens = stripped.count("/-")
            closes = stripped.count("-/")

            if depth > 0:
                # Continuing a multi-line comment — just update depth.
                opens = stripped.count("/-")
                closes = stripped.count("-/")
                depth = max(depth + opens - closes, 0)
                continue

            # depth == 0 at line start.
            if stripped.startswith("--"):
                continue
            if stripped.startswith("/-"):
                # Opens a block. Does it close on the same line?
                opens = stripped.count("/-")
                closes = stripped.count("-/")
                new_depth = opens - closes
                depth = max(new_depth, 0)
                continue
            # Strip trailing `--` line comment outside block comments so `-- /-` does not open a block comment
            code_part = line.split("--", 1)[0]
            stripped = code_part.lstrip()
            if stripped == "":
                continue
            opens = stripped.count("/-")
            closes = stripped.count("-/")
            m = IMPORT_RE.match(code_part)
            if m:
                out.append(m.group(1))
                # Imports may have a `/- … -/` inline comment; update depth.
                depth = max(depth + opens - closes, 0)
                continue
            # First real content line: imports section is done.
            break
    return out


def walk_physproof() -> list[str]:
    """Every .lean file under PhysProof/, in sorted order for stable output."""
    files = []
    for dirpath, _, filenames in os.walk(PHYSPROOF_DIR):
        for fn in filenames:
            if fn.endswith(".lean"):
                files.append(os.path.join(dirpath, fn))
    files.sort()
    return files


def subarea_of(module: str) -> str:
    """PhysProof.Foundations.X.Y -> Foundations; PhysProof.X -> X; root -> root."""
    parts = module.split(".")
    if len(parts) < 2:
        return "root"
    if parts[0] != "PhysProof":
        return "external"
    if len(parts) == 2:
        return "root"
    return parts[1]


def build_graph() -> dict:
    """Walk the tree and assemble the JSON payload."""
    files = walk_physproof()
    modules: list[str] = []
    module_sizes: dict[str, int] = {}
    module_imports: dict[str, list[str]] = {}
    all_external: set[str] = set()

    for path in files:
        mod = path_to_module(path)
        modules.append(mod)
        try:
            module_sizes[mod] = os.path.getsize(path)
        except OSError:
            module_sizes[mod] = 0
        module_imports[mod] = extract_imports(path)

    module_set = set(modules)

    # Project-internal edges only; collect external imports separately.
    edges: list[dict] = []
    fan_out: Counter = Counter()
    fan_in: Counter = Counter()
    internal_deps: dict[str, list[str]] = defaultdict(list)

    for mod, imports in module_imports.items():
        for imp in imports:
            if imp in module_set:
                edges.append({"from": mod, "to": imp})
                fan_out[mod] += 1
                fan_in[imp] += 1
                internal_deps[mod].append(imp)
            else:
                all_external.add(imp)

    # Roots = no one imports them. Leaves = they import nothing project-internal.
    roots = [m for m in modules if fan_in[m] == 0]
    leaves = [m for m in modules if fan_out[m] == 0]

    # Subarea distribution.
    subareas = Counter(subarea_of(m) for m in modules)

    # External-import top-40 by frequency.
    external_freq: Counter = Counter()
    for mod, imports in module_imports.items():
        for imp in imports:
            if imp not in module_set:
                external_freq[imp] += 1

    # Per-module condensed record for stats; full list lives as `modules`.
    total_bytes = sum(module_sizes.values())

    payload = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "schema": "module-import-graph-v1",
        "modules": modules,
        "edges": edges,
        "stats": {
            "node_count": len(modules),
            "edge_count": len(edges),
            "external_count": len(all_external),
            "total_bytes": total_bytes,
            "avg_bytes_per_module": round(total_bytes / max(len(modules), 1), 1),
            "root_count": len(roots),
            "leaf_count": len(leaves),
            "max_fan_in": fan_in.most_common(1)[0][1] if fan_in else 0,
            "max_fan_out": fan_out.most_common(1)[0][1] if fan_out else 0,
            "subareas": dict(subareas),
            "top_external_imports": external_freq.most_common(40),
            "top_fan_in": fan_in.most_common(20),
            "top_fan_out": fan_out.most_common(20),
        },
        "roots": roots,
        "leaves": leaves,
    }
    return payload


def markdown_summary(payload: dict) -> str:
    s = payload["stats"]
    lines: list[str] = []
    lines.append("## Module import graph (PhysProof internal)")
    lines.append("")
    lines.append(
        f"- **Nodes:** {s['node_count']}  |  **Edges (internal):** {s['edge_count']}"
    )
    lines.append(
        f"- **External deps:** {s['external_count']} distinct modules "
        f"(Mathlib + Lean + Std)"
    )
    lines.append(
        f"- **Total source bytes:** {s['total_bytes']:,} "
        f"(avg {s['avg_bytes_per_module']:,} per module)"
    )
    lines.append(
        f"- **Roots (no imports by others):** {s['root_count']}  |  "
        f"**Leaves (no project-internal deps):** {s['leaf_count']}"
    )
    lines.append(
        f"- **Max fan-in:** {s['max_fan_in']}  |  **Max fan-out:** {s['max_fan_out']}"
    )
    lines.append("")
    lines.append("### Subareas")
    lines.append("")
    lines.append("| Subarea | Modules |")
    lines.append("|---------|--------:|")
    for sa, count in sorted(s["subareas"].items(), key=lambda kv: -kv[1]):
        lines.append(f"| `{sa}` | {count} |")
    lines.append("")
    lines.append("### Top-5 most-imported-by (fan-in)")
    lines.append("")
    lines.append("| Module | Incoming edges |")
    lines.append("|--------|---------------:|")
    for mod, fan in s["top_fan_in"][:5]:
        lines.append(f"| `{mod}` | {fan} |")
    return "\n".join(lines)


def compact_stats(payload: dict) -> str:
    s = payload["stats"]
    return (
        f"module-graph: {s['node_count']} nodes, {s['edge_count']} internal edges, "
        f"{s['external_count']} external deps, "
        f"fan-in≤{s['max_fan_in']} fan-out≤{s['max_fan_out']}"
    )


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    ap.add_argument("--stats", action="store_true", help="one-line compact stats")
    ap.add_argument("--markdown", action="store_true", help="markdown briefing snippet")
    ap.add_argument("--no-write", action="store_true", help="skip writing .module-import-graph.json")
    ap.add_argument("--output", default=OUTPUT_PATH, help="output path (default: .module-import-graph.json)")
    args = ap.parse_args()

    payload = build_graph()

    if args.markdown:
        print(markdown_summary(payload))
    elif args.stats:
        print(compact_stats(payload))
    else:
        print(compact_stats(payload))

    if not args.no_write:
        sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
        from _atomic_json import write_json
        write_json(args.output, payload, indent=2, default=str)
        bytesize = os.path.getsize(args.output)
        print(f"  wrote {args.output} ({bytesize:,} bytes)", file=sys.stderr)

    return 0


if __name__ == "__main__":
    sys.exit(main())
