#!/usr/bin/env python3
"""
pantograph-trace.py — Post-hoc Proof Trace Analysis.

Reads proof_trace data from .sorry-db entries (populated by pantograph-search.py)
and performs analysis:
  1. Builds readable proof search trees from JSON traces
  2. Detects eureka moments (steps where goal count collapsed > 50%)
  3. Detects recurring proof patterns across different sorrys
  4. Generates markdown for journal sections
  5. Updates .proof-patterns.json with newly discovered patterns

Usage:
  python3 scripts/pantograph-trace.py                     # analyze all traces
  python3 scripts/pantograph-trace.py --session 116       # filter to session
  python3 scripts/pantograph-trace.py --json              # machine-readable output
  python3 scripts/pantograph-trace.py --markdown           # journal-ready markdown
  python3 scripts/pantograph-trace.py --name sorry_name   # analyze specific sorry
"""

import argparse
import json
import os
import re
import sys
from collections import Counter, defaultdict
from datetime import datetime

# ---------------------------------------------------------------------------
# Paths
# ---------------------------------------------------------------------------

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")
PROOF_PATTERNS_FILE = os.path.join(PROJECT_DIR, ".proof-patterns.json")

# Eureka threshold: goal count reduction percentage
EUREKA_THRESHOLD = 0.50  # > 50% goal reduction in one step


# ---------------------------------------------------------------------------
# Data loading
# ---------------------------------------------------------------------------

def load_sorry_db() -> dict:
    with open(SORRY_DB) as f:
        return json.load(f)


def load_proof_patterns() -> dict:
    if not os.path.isfile(PROOF_PATTERNS_FILE):
        return {"generated": None, "pattern_count": 0, "patterns": []}
    try:
        with open(PROOF_PATTERNS_FILE) as f:
            return json.load(f)
    except (json.JSONDecodeError, IOError):
        return {"generated": None, "pattern_count": 0, "patterns": []}


def save_proof_patterns(data: dict) -> None:
    with open(PROOF_PATTERNS_FILE, "w") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write("\n")


def extract_traces(db: dict, session_filter: int | None = None,
                   name_filter: str | None = None) -> list[dict]:
    """Extract all sorrys that have proof_trace data.

    Returns list of dicts with sorry info + trace data.
    """
    results = []
    for sorry in db.get("sorrys", []):
        trace = sorry.get("proof_trace")
        if trace is None:
            continue

        if name_filter and sorry.get("decl_name") != name_filter:
            continue

        # Session filter: check trace timestamp against session journals
        if session_filter is not None:
            ts = trace.get("timestamp", "")
            # Also check attempt_history for session match
            has_session = False
            for attempt in sorry.get("attempt_history", []):
                if attempt.get("session") == session_filter:
                    has_session = True
                    break
            if not has_session and not ts:
                continue

        results.append({
            "name": sorry.get("decl_name", "?"),
            "full_name": sorry.get("name", sorry.get("decl_name", "?")),
            "file": sorry.get("file", "?"),
            "status": sorry.get("status", "?"),
            "difficulty": sorry.get("difficulty", "unknown"),
            "trace": trace,
            "tactics_tried": sorry.get("tactics_tried"),
            "dead_ends": sorry.get("dead_ends"),
            "elapsed": sorry.get("elapsed"),
        })

    return results


# ---------------------------------------------------------------------------
# Tree reconstruction
# ---------------------------------------------------------------------------

def reconstruct_tree(trace: dict) -> dict | None:
    """Reconstruct a readable tree structure from proof_trace.

    The trace may contain a full tree_summary, proof_tactics sequence,
    or a nested nodes dict from the search tree.
    """
    tree_summary = trace.get("tree_summary", {})
    proof_tactics = trace.get("proof_tactics", [])
    proof_sources = trace.get("proof_sources", [])
    proof_term = trace.get("proof_term", "")
    result = trace.get("result", "failed")

    tree = {
        "result": result,
        "nodes_explored": trace.get("nodes_explored", 0),
        "elapsed": trace.get("elapsed", 0),
        "max_depth": tree_summary.get("maxDepth", 0),
        "successful_tactics": tree_summary.get("successful", 0),
        "failed_tactics": tree_summary.get("failed", 0),
        "source_breakdown": tree_summary.get("sourceBreakdown", {}),
    }

    if proof_tactics:
        tree["proof_path"] = [
            {"tactic": t, "source": s}
            for t, s in zip(proof_tactics, proof_sources)
        ]
        tree["proof_depth"] = len(proof_tactics)
    else:
        tree["proof_path"] = []
        tree["proof_depth"] = 0

    if proof_term:
        tree["proof_term"] = proof_term

    best = trace.get("best_progress")
    if best:
        tree["best_progress"] = best

    return tree


# ---------------------------------------------------------------------------
# Eureka detection
# ---------------------------------------------------------------------------

def detect_eurekas(traces: list[dict]) -> list[dict]:
    """Detect eureka moments: steps where goal count collapsed > 50%.

    A eureka is a tactic step within a proof path where the number of
    remaining goals decreased by more than EUREKA_THRESHOLD relative to
    the goals before that step.

    Since we may not have per-step goal counts in the trace, we infer them
    from the tree_summary when available, or flag proofs that went from
    N goals to 0 in a small number of steps (high compression ratio).
    """
    eurekas = []

    for entry in traces:
        trace = entry.get("trace", {})
        tree_summary = trace.get("tree_summary", {})
        proof_tactics = trace.get("proof_tactics", [])

        if trace.get("result") != "proved" or not proof_tactics:
            continue

        # Heuristic: if proof is 1-2 steps and initial goal was complex,
        # the first tactic was a eureka
        nodes_explored = trace.get("nodes_explored", 0)
        failed = tree_summary.get("failed", 0)

        if len(proof_tactics) <= 2 and nodes_explored > 5:
            # Found the proof quickly but tried many things first -- eureka
            eurekas.append({
                "sorry_name": entry["name"],
                "file": entry["file"],
                "tactic": proof_tactics[0],
                "source": trace.get("proof_sources", ["?"])[0] if trace.get("proof_sources") else "?",
                "proof_depth": len(proof_tactics),
                "nodes_explored": nodes_explored,
                "failed_before": failed,
                "eureka_type": "needle_in_haystack",
                "description": (
                    f"Found proof with '{proof_tactics[0]}' after {failed} failed attempts "
                    f"-- the right tactic was hiding among {nodes_explored} explored nodes"
                ),
            })

        # Compression ratio eureka: proof is much shorter than exploration suggests
        if nodes_explored > 20 and len(proof_tactics) <= 3:
            compression = nodes_explored / max(len(proof_tactics), 1)
            if compression > 10:
                eurekas.append({
                    "sorry_name": entry["name"],
                    "file": entry["file"],
                    "tactic": proof_tactics[-1],
                    "source": trace.get("proof_sources", ["?"])[-1] if trace.get("proof_sources") else "?",
                    "compression_ratio": round(compression, 1),
                    "eureka_type": "high_compression",
                    "description": (
                        f"Compression {compression:.0f}x: {nodes_explored} nodes explored "
                        f"but proof is only {len(proof_tactics)} steps"
                    ),
                })

    return eurekas


# ---------------------------------------------------------------------------
# Pattern detection
# ---------------------------------------------------------------------------

def detect_new_patterns(traces: list[dict], existing_patterns: list[dict]) -> list[dict]:
    """Detect recurring tactic sequences across different sorrys.

    A "new pattern" is a shared tactic prefix or complete sequence that
    appears in 2+ different sorry proofs and isn't already in .proof-patterns.json.
    """
    # Collect all proved tactic sequences
    proved_sequences = []
    for entry in traces:
        trace = entry.get("trace", {})
        if trace.get("result") != "proved":
            continue
        tactics = trace.get("proof_tactics", [])
        sources = trace.get("proof_sources", [])
        if tactics:
            proved_sequences.append({
                "name": entry["name"],
                "file": entry["file"],
                "difficulty": entry.get("difficulty", "unknown"),
                "tactics": tactics,
                "sources": sources,
            })

    if len(proved_sequences) < 2:
        return []

    # Extract all n-grams of length 1-3
    ngram_map: dict[tuple, list[dict]] = defaultdict(list)
    for seq in proved_sequences:
        tactics = seq["tactics"]
        for n in range(1, min(4, len(tactics) + 1)):
            for i in range(len(tactics) - n + 1):
                ngram = tuple(tactics[i:i + n])
                ngram_map[ngram].append(seq)

    # Filter to patterns appearing in 2+ different sorrys
    existing_tactic_sets = set()
    for p in existing_patterns:
        existing_tactic_sets.add(tuple(sorted(p.get("tactics", []))))

    new_patterns = []
    seen_ngrams = set()

    for ngram, members in sorted(ngram_map.items(), key=lambda x: -len(x[1])):
        # Unique sorrys (not the same sorry appearing multiple times)
        unique_names = set(m["name"] for m in members)
        if len(unique_names) < 2:
            continue

        # Skip if this is a sub-ngram of an already found pattern
        if ngram in seen_ngrams:
            continue

        # Check if this pattern already exists
        if tuple(sorted(ngram)) in existing_tactic_sets:
            continue

        seen_ngrams.add(ngram)

        # Build pattern entry
        files = sorted(set(m["file"] for m in members))
        difficulties = Counter(m["difficulty"] for m in members)

        pattern = {
            "name": _auto_name_pattern(list(ngram)),
            "tactics": list(ngram),
            "frequency": len(unique_names),
            "examples": sorted(unique_names)[:5],
            "files": files[:5],
            "difficulties": dict(difficulties),
            "description": _auto_describe_pattern(list(ngram), unique_names),
            "discovered": datetime.now().isoformat(),
        }
        new_patterns.append(pattern)

    # Sort by frequency, then by length (prefer longer shared sequences)
    new_patterns.sort(key=lambda p: (-p["frequency"], -len(p["tactics"])))

    return new_patterns[:20]  # cap


def _auto_name_pattern(tactics: list[str]) -> str:
    """Generate a human-readable name for a tactic pattern."""
    abbrevs = {
        "exact?": "exact",
        "apply?": "apply",
        "simp": "simp",
        "norm_num": "norm",
        "ring": "ring",
        "omega": "omega",
        "aesop": "aesop",
        "decide": "decide",
        "linarith": "lin",
        "positivity": "pos",
        "field_simp": "fsim",
        "push_neg": "pneg",
        "ext": "ext",
        "funext": "fext",
        "constructor": "ctor",
        "contradiction": "contra",
    }
    parts = []
    for t in tactics[:4]:
        # Get base tactic name
        base = t.split()[0] if " " in t else t
        parts.append(abbrevs.get(base, base[:6]))
    return "_".join(parts)


def _auto_describe_pattern(tactics: list[str], examples: set[str]) -> str:
    """Generate a description of when to use this pattern."""
    return (
        f"Shared tactic sequence [{' -> '.join(tactics)}] "
        f"used in {len(examples)} proofs: {', '.join(sorted(examples)[:3])}"
    )


# ---------------------------------------------------------------------------
# Elegance metrics
# ---------------------------------------------------------------------------

def compute_elegance(traces: list[dict]) -> list[dict]:
    """Compute elegance metrics for proved sorrys.

    Elegance ratio = nodes_explored / proof_depth
    Lower ratio = more elegant (found proof efficiently).
    """
    metrics = []
    for entry in traces:
        trace = entry.get("trace", {})
        if trace.get("result") != "proved":
            continue

        proof_depth = len(trace.get("proof_tactics", []))
        nodes = trace.get("nodes_explored", 0)
        elapsed = trace.get("elapsed", 0)
        dead_ends = trace.get("tree_summary", {}).get("failed", 0)

        if proof_depth == 0:
            continue

        elegance_ratio = nodes / proof_depth if proof_depth > 0 else float("inf")
        dead_end_ratio = dead_ends / max(nodes, 1)

        metrics.append({
            "name": entry["name"],
            "file": entry["file"],
            "difficulty": entry.get("difficulty", "unknown"),
            "proof_depth": proof_depth,
            "nodes_explored": nodes,
            "elapsed": elapsed,
            "dead_ends": dead_ends,
            "elegance_ratio": round(elegance_ratio, 2),
            "dead_end_ratio": round(dead_end_ratio, 2),
            "tactics": trace.get("proof_tactics", []),
            "sources": trace.get("proof_sources", []),
        })

    metrics.sort(key=lambda m: m["elegance_ratio"])
    return metrics


# ---------------------------------------------------------------------------
# Markdown generation
# ---------------------------------------------------------------------------

def generate_markdown(traces: list[dict], eurekas: list[dict],
                      new_patterns: list[dict],
                      elegance: list[dict]) -> str:
    """Generate journal-ready markdown sections."""
    lines = []

    # --- Tactic traces ---
    lines.append("## Tactic traces")
    lines.append("")

    proved = [t for t in traces if t.get("trace", {}).get("result") == "proved"]
    failed = [t for t in traces if t.get("trace", {}).get("result") != "proved"]

    if proved:
        lines.append(f"**Proved: {len(proved)}**")
        lines.append("")
        lines.append("| Sorry | Depth | Nodes | Time | Tactics | Source |")
        lines.append("|-------|-------|-------|------|---------|--------|")

        for entry in proved:
            trace = entry["trace"]
            name = entry["name"]
            if len(name) > 35:
                name = name[:32] + "..."
            depth = len(trace.get("proof_tactics", []))
            nodes = trace.get("nodes_explored", 0)
            elapsed = _format_elapsed(trace.get("elapsed", 0))
            tactics = " -> ".join(trace.get("proof_tactics", [])[:4])
            if len(trace.get("proof_tactics", [])) > 4:
                tactics += " -> ..."
            # Dominant source
            sources = trace.get("proof_sources", [])
            dominant = Counter(sources).most_common(1)
            src = dominant[0][0] if dominant else "?"

            lines.append(f"| `{name}` | {depth} | {nodes} | {elapsed} | {tactics} | {src} |")

        lines.append("")

    if failed:
        lines.append(f"**Failed: {len(failed)}** (best partial progress)")
        lines.append("")
        for entry in failed:
            trace = entry["trace"]
            name = entry["name"]
            nodes = trace.get("nodes_explored", 0)
            elapsed = _format_elapsed(trace.get("elapsed", 0))
            best = trace.get("best_progress")
            if best:
                lines.append(
                    f"- `{name}` — {nodes} nodes, {elapsed}, "
                    f"best: {best.get('goalsReduced', 0)} goals reduced "
                    f"via `{best.get('tactic', '?')}` [{best.get('source', '?')}]"
                )
            else:
                lines.append(f"- `{name}` — {nodes} nodes, {elapsed}, no progress")
        lines.append("")

    if not proved and not failed:
        lines.append("No proof traces found in .sorry-db.")
        lines.append("")

    # --- Eureka moments ---
    if eurekas:
        lines.append("### Eureka moments")
        lines.append("")
        for e in eurekas:
            lines.append(f"- **{e['sorry_name']}** ({e.get('eureka_type', '?')}): {e['description']}")
        lines.append("")

    # --- Proof metrics ---
    lines.append("## Proof metrics")
    lines.append("")

    if elegance:
        lines.append("| Sorry | Difficulty | Depth | Nodes | Elegance | Dead-end % | Time |")
        lines.append("|-------|-----------|-------|-------|----------|-----------|------|")

        for m in elegance[:15]:
            name = m["name"]
            if len(name) > 30:
                name = name[:27] + "..."
            de_pct = f"{m['dead_end_ratio'] * 100:.0f}%"
            elapsed = _format_elapsed(m["elapsed"])
            lines.append(
                f"| `{name}` | {m['difficulty']} | {m['proof_depth']} "
                f"| {m['nodes_explored']} | {m['elegance_ratio']} "
                f"| {de_pct} | {elapsed} |"
            )

        lines.append("")

        # Summary stats
        avg_elegance = sum(m["elegance_ratio"] for m in elegance) / len(elegance)
        avg_dead = sum(m["dead_end_ratio"] for m in elegance) / len(elegance)
        avg_depth = sum(m["proof_depth"] for m in elegance) / len(elegance)
        lines.append(f"Average elegance ratio: {avg_elegance:.1f} (lower = more efficient search)")
        lines.append(f"Average dead-end ratio: {avg_dead * 100:.0f}%")
        lines.append(f"Average proof depth: {avg_depth:.1f} tactics")
        lines.append("")
    else:
        lines.append("No proved traces with metrics available.")
        lines.append("")

    # --- New patterns ---
    if new_patterns:
        lines.append("### New proof patterns discovered")
        lines.append("")
        for p in new_patterns[:10]:
            tactic_seq = " -> ".join(p["tactics"])
            lines.append(f"- **{p['name']}** ({p['frequency']}x): `{tactic_seq}`")
            lines.append(f"  Examples: {', '.join(f'`{e}`' for e in p['examples'][:3])}")
        lines.append("")

    # --- Calibration data ---
    if elegance:
        lines.append("### Calibration data (from traces)")
        lines.append("")

        # Group by difficulty and compute average metrics
        by_diff = defaultdict(list)
        for m in elegance:
            by_diff[m["difficulty"]].append(m)

        lines.append("| Difficulty | Count | Avg depth | Avg nodes | Avg time | Avg elegance |")
        lines.append("|-----------|-------|-----------|-----------|----------|-------------|")

        for diff in ["trivial", "easy", "medium", "hard", "very-hard"]:
            if diff not in by_diff:
                continue
            ms = by_diff[diff]
            avg_d = sum(m["proof_depth"] for m in ms) / len(ms)
            avg_n = sum(m["nodes_explored"] for m in ms) / len(ms)
            avg_t = sum(m["elapsed"] for m in ms) / len(ms)
            avg_e = sum(m["elegance_ratio"] for m in ms) / len(ms)
            lines.append(
                f"| {diff} | {len(ms)} | {avg_d:.1f} | {avg_n:.0f} "
                f"| {_format_elapsed(int(avg_t))} | {avg_e:.1f} |"
            )
        lines.append("")

    return "\n".join(lines)


def _format_elapsed(seconds: int | float) -> str:
    """Format seconds into human-readable duration."""
    seconds = int(seconds)
    if seconds == 0:
        return "-"
    if seconds < 60:
        return f"{seconds}s"
    if seconds < 3600:
        m = seconds // 60
        s = seconds % 60
        return f"{m}m{s}s" if s else f"{m}m"
    h = seconds // 3600
    m = (seconds % 3600) // 60
    return f"{h}h{m}m" if m else f"{h}h"


# ---------------------------------------------------------------------------
# JSON output
# ---------------------------------------------------------------------------

def generate_json(traces: list[dict], eurekas: list[dict],
                  new_patterns: list[dict],
                  elegance: list[dict]) -> dict:
    """Generate structured JSON output."""
    return {
        "generated": datetime.now().isoformat(),
        "trace_count": len(traces),
        "proved": sum(1 for t in traces if t.get("trace", {}).get("result") == "proved"),
        "failed": sum(1 for t in traces if t.get("trace", {}).get("result") != "proved"),
        "eurekas": eurekas,
        "new_patterns": new_patterns,
        "elegance_metrics": elegance,
        "traces": [
            {
                "name": t["name"],
                "file": t["file"],
                "status": t["status"],
                "difficulty": t.get("difficulty", "unknown"),
                "tree": reconstruct_tree(t["trace"]),
            }
            for t in traces
        ],
    }


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main():
    parser = argparse.ArgumentParser(
        description="Post-hoc proof trace analysis from Pantograph search results",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Analysis outputs:
  - Tactic traces: per-sorry tactic table with source attribution
  - Eureka moments: steps where progress was dramatic
  - Proof metrics: elegance ratios, calibration data
  - New patterns: shared tactic sequences across sorrys

Examples:
  python3 scripts/pantograph-trace.py --markdown > journal_section.md
  python3 scripts/pantograph-trace.py --json | jq '.eurekas'
  python3 scripts/pantograph-trace.py --name myTheorem
  python3 scripts/pantograph-trace.py --update-patterns
""",
    )
    parser.add_argument(
        "--session", type=int, default=None,
        help="Filter traces to a specific session number",
    )
    parser.add_argument(
        "--name", type=str, default=None,
        help="Analyze a specific sorry by decl_name",
    )
    parser.add_argument(
        "--json", action="store_true",
        help="Output machine-readable JSON",
    )
    parser.add_argument(
        "--markdown", action="store_true",
        help="Output journal-ready markdown",
    )
    parser.add_argument(
        "--update-patterns", action="store_true",
        help="Merge new patterns into .proof-patterns.json",
    )
    parser.add_argument(
        "--verbose", "-v", action="store_true",
        help="Verbose output",
    )
    args = parser.parse_args()

    # Load data
    db = load_sorry_db()
    traces = extract_traces(db, session_filter=args.session, name_filter=args.name)

    if not traces:
        if args.json:
            print(json.dumps({"trace_count": 0, "message": "No proof traces found"}))
        else:
            print("No proof traces found in .sorry-db.")
            print("Run `python3 scripts/pantograph-search.py --name X --save-trace` to generate traces.")
        return

    if args.verbose:
        print(f"Found {len(traces)} sorrys with proof traces")
        proved = sum(1 for t in traces if t.get("trace", {}).get("result") == "proved")
        print(f"  Proved: {proved}")
        print(f"  Failed: {len(traces) - proved}")

    # Run analysis
    eurekas = detect_eurekas(traces)
    existing_patterns_data = load_proof_patterns()
    existing_patterns = existing_patterns_data.get("patterns", [])
    new_patterns = detect_new_patterns(traces, existing_patterns)
    elegance = compute_elegance(traces)

    if args.verbose:
        print(f"  Eureka moments: {len(eurekas)}")
        print(f"  New patterns: {len(new_patterns)}")
        print(f"  Elegance metrics: {len(elegance)} proved sorrys")

    # Update patterns file if requested
    if args.update_patterns and new_patterns:
        all_patterns = existing_patterns + new_patterns
        # Deduplicate by name
        seen = set()
        deduped = []
        for p in all_patterns:
            if p["name"] not in seen:
                seen.add(p["name"])
                deduped.append(p)
        existing_patterns_data["patterns"] = deduped
        existing_patterns_data["pattern_count"] = len(deduped)
        existing_patterns_data["generated"] = datetime.now().isoformat()
        save_proof_patterns(existing_patterns_data)
        print(f"Updated .proof-patterns.json: {len(deduped)} patterns "
              f"(+{len(new_patterns)} new)")

    # Output
    if args.json:
        output = generate_json(traces, eurekas, new_patterns, elegance)
        print(json.dumps(output, indent=2))
    elif args.markdown:
        md = generate_markdown(traces, eurekas, new_patterns, elegance)
        print(md)
    else:
        # Default: human-readable summary
        print(f"\nProof Trace Analysis")
        print(f"{'=' * 50}")
        proved = [t for t in traces if t.get("trace", {}).get("result") == "proved"]
        failed = [t for t in traces if t.get("trace", {}).get("result") != "proved"]

        print(f"  Total traces: {len(traces)}")
        print(f"  Proved: {len(proved)}")
        print(f"  Failed: {len(failed)}")

        if eurekas:
            print(f"\n  Eureka moments ({len(eurekas)}):")
            for e in eurekas:
                print(f"    - {e['sorry_name']}: {e['description']}")

        if proved:
            print(f"\n  Proved sorrys:")
            for entry in proved:
                trace = entry["trace"]
                tactics = trace.get("proof_tactics", [])
                tactic_str = " -> ".join(tactics[:5])
                if len(tactics) > 5:
                    tactic_str += " -> ..."
                elapsed = _format_elapsed(trace.get("elapsed", 0))
                print(f"    {entry['name']}: {tactic_str} ({elapsed})")

        if failed:
            print(f"\n  Failed (best progress):")
            for entry in failed:
                trace = entry["trace"]
                best = trace.get("best_progress")
                nodes = trace.get("nodes_explored", 0)
                if best:
                    print(f"    {entry['name']}: {best.get('goalsReduced', 0)} goals via "
                          f"'{best.get('tactic', '?')}' ({nodes} nodes explored)")
                else:
                    print(f"    {entry['name']}: no progress ({nodes} nodes)")

        if new_patterns:
            print(f"\n  New patterns ({len(new_patterns)}):")
            for p in new_patterns[:5]:
                print(f"    {p['name']} ({p['frequency']}x): "
                      f"{' -> '.join(p['tactics'])}")

        if elegance:
            avg_el = sum(m["elegance_ratio"] for m in elegance) / len(elegance)
            print(f"\n  Average elegance ratio: {avg_el:.1f}")
            if elegance[0]["elegance_ratio"] < avg_el * 0.5:
                print(f"  Most elegant: {elegance[0]['name']} "
                      f"(ratio {elegance[0]['elegance_ratio']})")

        print(f"{'=' * 50}")

        # Hint about markdown/json modes
        if not args.json and not args.markdown:
            print("\nTip: Use --markdown for journal-ready output, --json for programmatic access")


if __name__ == "__main__":
    main()
