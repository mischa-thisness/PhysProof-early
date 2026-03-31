#!/usr/bin/env python3
"""
pantograph-trace.py — Post-hoc Proof Trace Analysis.

Reads proof_trace data from .sorry-db entries (populated by pantograph-search.py)
and performs analysis:
  1. Builds readable proof search trees from JSON traces
  2. Detects eureka moments (steps where goal count collapsed > 50%)
  3. Detects recurring proof patterns across different sorrys
  4. Generates comprehensive journal sections showing agent intelligence:
     - Goal evolution: step-by-step goal transformation for proved sorrys
     - Tactic traces: per-sorry tactic table with source attribution
     - Dead-end analysis: why failed tactics failed, with auto-derived lessons
     - Lemma discovery: external search hits, what was used vs discarded
     - Cross-sorry connections: shared tactics/patterns across proofs
     - Proof metrics: elegance ratios, calibration data
     - Mathlib modules touched: which Mathlib areas were leveraged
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

# Unicode arrow for goal evolution display
_DOWN_ARROW = "\u2193"  # ↓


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
# Goal evolution analysis
# ---------------------------------------------------------------------------

def compute_goal_evolution(traces: list[dict]) -> list[dict]:
    """Build step-by-step goal transformation for proved sorrys.

    For each proved sorry with proof_tactics, reconstruct how the goal
    changed at each tactic step.  When full goalTexts are available (from
    the search tree), we show the exact goal at each step.  Otherwise we
    synthesize a readable summary from the tactic sequence.

    Returns a list of dicts, one per proved sorry, each with:
      - name, file, elapsed, depth
      - steps: [{tactic, source, goal_before, goal_after, eureka, char_reduction}]
    """
    results = []
    for entry in traces:
        trace = entry.get("trace", {})
        if trace.get("result") != "proved":
            continue

        tactics = trace.get("proof_tactics", [])
        sources = trace.get("proof_sources", [])
        if not tactics:
            continue

        # Try to extract goalTexts from tree_summary or embedded nodes
        # The search tree may store per-node goalTexts, but these are
        # typically only in the full JSON output, not the saved trace.
        # We reconstruct what we can.
        tree_summary = trace.get("tree_summary", {})
        goal_texts = trace.get("goal_texts", [])  # if saved

        steps = []
        for i, tactic in enumerate(tactics):
            source = sources[i] if i < len(sources) else "?"
            step: dict = {
                "tactic": tactic,
                "source": source,
                "step_num": i + 1,
            }

            # If we have per-step goal texts
            if goal_texts and i < len(goal_texts):
                step["goal_before"] = goal_texts[i]
                if i + 1 < len(goal_texts):
                    step["goal_after"] = goal_texts[i + 1]
                    # Detect eureka: large character reduction
                    before_len = len(goal_texts[i])
                    after_len = len(goal_texts[i + 1])
                    if before_len > 0:
                        reduction = (before_len - after_len) / before_len
                        step["char_reduction"] = round(reduction * 100)
                        if reduction > 0.4:
                            step["eureka"] = True
                elif i == len(tactics) - 1:
                    step["goal_after"] = "(QED)"

            steps.append(step)

        elapsed = trace.get("elapsed", 0)
        results.append({
            "name": entry["name"],
            "file": entry["file"],
            "elapsed": elapsed,
            "depth": len(tactics),
            "steps": steps,
            "has_goal_texts": bool(goal_texts),
        })

    return results


# ---------------------------------------------------------------------------
# Dead-end analysis
# ---------------------------------------------------------------------------

ERROR_LESSON_MAP = {
    "type mismatch": "wrong type",
    "application type mismatch": "wrong argument types",
    "unknown identifier": "lemma not in scope",
    "unknown tactic": "tactic not available",
    "no progress": "ineffective",
    "no goals": "already solved",
    "unsolved goals": "incomplete",
    "timeout": "too complex",
    "tactic failed": "inapplicable",
    "maximum recursion depth": "infinite loop",
    "declaration has metavariables": "incomplete proof",
    "expected token": "syntax error",
    "simp made no progress": "no matching simp lemma",
    "omega failed": "not linear arithmetic",
    "linarith failed": "not linear arithmetic",
    "ring failed": "not a ring identity",
    "norm_num failed": "not numeric normalization",
    "aesop failed": "beyond aesop scope",
    "exact? failed": "no exact match found",
    "apply? failed": "no applicable lemma found",
    "function expected": "not a function",
    "invalid field": "wrong field name",
    "ambiguous": "multiple interpretations",
}


def _derive_lesson(error: str) -> str:
    """Auto-derive a lesson from an error message."""
    if not error:
        return "unknown"
    error_lower = error.lower()
    for pattern, lesson in ERROR_LESSON_MAP.items():
        if pattern in error_lower:
            return lesson
    # Fallback: extract the first useful phrase
    if len(error) > 60:
        return error[:57] + "..."
    return error


def compute_dead_ends(traces: list[dict]) -> list[dict]:
    """Analyze dead ends: why failed tactics failed.

    For each sorry with trace data, extract failed tactic attempts
    from the search tree summary.  When individual node errors are
    available, classify them.  Otherwise, summarize from aggregate
    data (tree_summary.failed count, source breakdown).

    Returns a list of dicts, one per sorry with dead-end data.
    """
    results = []
    for entry in traces:
        trace = entry.get("trace", {})
        tree_summary = trace.get("tree_summary", {})
        total_failed = tree_summary.get("failed", 0)
        source_breakdown = tree_summary.get("sourceBreakdown", {})

        if total_failed == 0 and not entry.get("dead_ends"):
            continue

        # Try to extract individual dead-end records from trace
        # (These come from the search tree nodes that were not successful)
        dead_end_details = trace.get("dead_end_details", [])

        # Also check the sorry-level dead_ends field
        sorry_dead_ends = entry.get("dead_ends")
        if isinstance(sorry_dead_ends, int):
            sorry_dead_ends = None  # just a count, no details

        individual_ends = []
        if dead_end_details:
            for de in dead_end_details[:20]:
                individual_ends.append({
                    "tactic": de.get("tactic", "?"),
                    "source": de.get("source", "?"),
                    "error": de.get("error", ""),
                    "lesson": _derive_lesson(de.get("error", "")),
                })
        elif isinstance(sorry_dead_ends, list):
            for de in sorry_dead_ends[:20]:
                if isinstance(de, dict):
                    individual_ends.append({
                        "tactic": de.get("tactic", "?"),
                        "source": de.get("source", "?"),
                        "error": de.get("error", ""),
                        "lesson": _derive_lesson(de.get("error", "")),
                    })

        # Compute patterns from the dead ends
        lesson_counts: dict[str, int] = Counter()
        source_fail_counts: dict[str, int] = Counter()
        for de in individual_ends:
            lesson_counts[de["lesson"]] += 1
            source_fail_counts[de["source"]] += 1

        # Also derive source-level failure counts from sourceBreakdown
        # (sourceBreakdown has total per source, not just failures)
        proof_sources = trace.get("proof_sources", [])
        proof_source_counts = Counter(proof_sources)

        results.append({
            "name": entry["name"],
            "file": entry["file"],
            "total_failed": total_failed,
            "source_breakdown": source_breakdown,
            "individual_ends": individual_ends,
            "lesson_counts": dict(lesson_counts),
            "source_fail_counts": dict(source_fail_counts),
            "result": trace.get("result", "failed"),
        })

    return results


# ---------------------------------------------------------------------------
# Lemma discovery analysis
# ---------------------------------------------------------------------------

def compute_lemma_discovery(traces: list[dict]) -> list[dict]:
    """Analyze which external searches were made and what was used.

    For proved sorrys, identify which tactics came from external search
    (loogle, leansearch) vs the built-in battery.  For all sorrys,
    collect search queries and their outcomes.

    Returns a list of discovery records.
    """
    discoveries = []
    for entry in traces:
        trace = entry.get("trace", {})
        tactics = trace.get("proof_tactics", [])
        sources = trace.get("proof_sources", [])
        tree_summary = trace.get("tree_summary", {})
        source_breakdown = tree_summary.get("sourceBreakdown", {})

        # Find external-source tactics in the proof path
        external_in_proof = []
        for i, (tactic, source) in enumerate(zip(tactics, sources)):
            if source in ("loogle", "leansearch", "tactic_index"):
                external_in_proof.append({
                    "tactic": tactic,
                    "source": source,
                    "step": i + 1,
                    "used": True,
                    "verdict": "closing lemma" if i == len(tactics) - 1 else "intermediate step",
                })

        # Count how many external attempts were made overall (from source breakdown)
        loogle_total = source_breakdown.get("loogle", 0)
        leansearch_total = source_breakdown.get("leansearch", 0)
        index_total = source_breakdown.get("tactic_index", 0)
        loogle_used = sum(1 for s in sources if s == "loogle")
        leansearch_used = sum(1 for s in sources if s == "leansearch")
        index_used = sum(1 for s in sources if s == "tactic_index")

        # Build rejected attempts (tried but not in proof path)
        rejected = []
        dead_end_details = trace.get("dead_end_details", [])
        for de in dead_end_details:
            if de.get("source") in ("loogle", "leansearch", "tactic_index"):
                rejected.append({
                    "tactic": de.get("tactic", "?"),
                    "source": de.get("source", "?"),
                    "error": de.get("error", ""),
                    "used": False,
                    "verdict": _derive_lesson(de.get("error", "")),
                })

        if external_in_proof or rejected or loogle_total > 0 or leansearch_total > 0:
            discoveries.append({
                "name": entry["name"],
                "file": entry["file"],
                "result": trace.get("result", "failed"),
                "external_in_proof": external_in_proof,
                "rejected": rejected[:10],
                "search_stats": {
                    "loogle": {"tried": loogle_total, "used": loogle_used},
                    "leansearch": {"tried": leansearch_total, "used": leansearch_used},
                    "tactic_index": {"tried": index_total, "used": index_used},
                },
            })

    return discoveries


# ---------------------------------------------------------------------------
# Cross-sorry connections
# ---------------------------------------------------------------------------

def compute_cross_sorry_connections(traces: list[dict],
                                    proof_patterns: list[dict]) -> list[dict]:
    """Find lemmas/tactics that appeared across multiple proofs.

    Cross-references:
    1. Tactics that appear in 2+ proof paths
    2. Patterns from .proof-patterns.json matched to current traces
    3. Shared lemma names (extracted from exact/apply/rw tactics)

    Returns list of connection records.
    """
    # Collect all tactics from proved sorrys
    tactic_to_sorrys: dict[str, list[str]] = defaultdict(list)
    lemma_to_sorrys: dict[str, list[str]] = defaultdict(list)

    for entry in traces:
        trace = entry.get("trace", {})
        if trace.get("result") != "proved":
            continue
        name = entry["name"]
        for tactic in trace.get("proof_tactics", []):
            tactic_to_sorrys[tactic].append(name)
            # Extract lemma names from tactics like "exact foo", "apply bar",
            # "rw [baz]", "simp [qux]"
            lemmas = _extract_lemma_names(tactic)
            for lemma in lemmas:
                lemma_to_sorrys[lemma].append(name)

    connections = []

    # Shared tactics (appear in 2+ different proofs)
    for tactic, sorrys in sorted(tactic_to_sorrys.items(),
                                  key=lambda x: -len(set(x[1]))):
        unique = sorted(set(sorrys))
        if len(unique) >= 2:
            connections.append({
                "type": "shared_tactic",
                "tactic": tactic,
                "sorrys": unique,
                "count": len(unique),
            })

    # Shared lemmas
    for lemma, sorrys in sorted(lemma_to_sorrys.items(),
                                 key=lambda x: -len(set(x[1]))):
        unique = sorted(set(sorrys))
        if len(unique) >= 2:
            connections.append({
                "type": "shared_lemma",
                "lemma": lemma,
                "sorrys": unique,
                "count": len(unique),
            })

    # Match proof patterns from .proof-patterns.json
    for pattern in proof_patterns:
        pattern_tactics = set(pattern.get("tactics", []))
        if not pattern_tactics:
            continue
        matching_sorrys = []
        for entry in traces:
            trace = entry.get("trace", {})
            if trace.get("result") != "proved":
                continue
            proof_set = set(trace.get("proof_tactics", []))
            if pattern_tactics & proof_set:
                matching_sorrys.append(entry["name"])
        if len(matching_sorrys) >= 2:
            connections.append({
                "type": "known_pattern",
                "pattern_name": pattern.get("name", "?"),
                "tactics": pattern.get("tactics", []),
                "sorrys": matching_sorrys,
                "count": len(matching_sorrys),
            })

    # Deduplicate: prefer shared_lemma over shared_tactic for the same group
    seen_groups = set()
    deduped = []
    for conn in connections:
        key = (conn["type"], tuple(conn["sorrys"]))
        if key not in seen_groups:
            seen_groups.add(key)
            deduped.append(conn)

    # Sort by count descending
    deduped.sort(key=lambda c: -c["count"])
    return deduped[:30]


def _extract_lemma_names(tactic: str) -> list[str]:
    """Extract lemma/theorem names from a tactic string.

    Examples:
      "exact foo_bar"      -> ["foo_bar"]
      "apply Foo.bar"      -> ["Foo.bar"]
      "rw [foo, bar]"      -> ["foo", "bar"]
      "simp [foo, bar]"    -> ["foo", "bar"]
      "simp only [a, b]"   -> ["a", "b"]
      "have := foo"        -> ["foo"]
      "intro x"            -> []
      "constructor"        -> []
    """
    names = []
    tactic = tactic.strip()

    # exact/apply: everything after the keyword is the lemma
    for prefix in ("exact ", "apply ", "refine "):
        if tactic.startswith(prefix):
            rest = tactic[len(prefix):].strip()
            # Take the first token (may have arguments after it)
            name = rest.split()[0] if rest else ""
            if name and not name.startswith("(") and not name.startswith("?"):
                names.append(name)
            return names

    # rw/simp/simp only: extract from brackets
    bracket_match = re.search(r'\[([^\]]+)\]', tactic)
    if bracket_match:
        items = bracket_match.group(1).split(",")
        for item in items:
            item = item.strip().lstrip("+-<>").strip()
            # Filter out non-name tokens
            if item and not item.startswith("(") and not item[0].isdigit():
                name = item.split()[0]
                if re.match(r'^[a-zA-Z_]', name):
                    names.append(name)

    return names


# ---------------------------------------------------------------------------
# Mathlib modules touched
# ---------------------------------------------------------------------------

def compute_mathlib_modules(traces: list[dict]) -> list[dict]:
    """Aggregate which Mathlib modules were referenced in proofs.

    Derives module names from lemma names in proof tactics.  Mathlib
    naming convention: `Foo.Bar.baz_qux` -> module `Foo.Bar`.

    Returns a list of module records sorted by usage count.
    """
    module_lemmas: dict[str, set[str]] = defaultdict(set)
    module_sorrys: dict[str, set[str]] = defaultdict(set)

    for entry in traces:
        trace = entry.get("trace", {})
        if trace.get("result") != "proved":
            continue
        name = entry["name"]
        for tactic in trace.get("proof_tactics", []):
            lemmas = _extract_lemma_names(tactic)
            for lemma in lemmas:
                module = _infer_module(lemma)
                if module:
                    module_lemmas[module].add(lemma)
                    module_sorrys[module].add(name)

    # Also check key_symbols from sorry-db for additional module info
    # (These are populated by pantograph-scan.py)

    results = []
    for module in sorted(module_lemmas.keys()):
        results.append({
            "module": module,
            "lemmas": sorted(module_lemmas[module]),
            "lemma_count": len(module_lemmas[module]),
            "sorrys": sorted(module_sorrys[module]),
            "sorry_count": len(module_sorrys[module]),
        })

    results.sort(key=lambda r: -r["lemma_count"])
    return results


def _infer_module(lemma_name: str) -> str | None:
    """Infer a Mathlib module path from a lemma name.

    Heuristic: names with dots like `Set.subset_def` suggest module `Set`.
    Names with CamelCase prefixes like `IsSelfAdjoint.real_of_mem` suggest
    module related to the prefix.  Single-word names like `trivial` or
    `rfl` don't map to a specific module.

    Returns a module name or None if not inferrable.
    """
    if not lemma_name or lemma_name in ("trivial", "rfl", "rfl'"):
        return None

    # Skip tactic-like names
    if lemma_name in ("constructor", "contradiction", "ext", "funext"):
        return None

    parts = lemma_name.split(".")
    if len(parts) >= 2:
        # Check if the prefix looks like a hypothesis name (lowercase, short)
        # e.g., "hsa.real_of_mem" is a method call on hypothesis `hsa`,
        # not a Mathlib module reference.
        prefix = parts[0]
        if prefix[0].islower() and len(prefix) <= 5:
            return None

        # E.g., "Set.subset_def" -> "Set"
        # "InnerProductSpace.adjoint_eq" -> "InnerProductSpace"
        return ".".join(parts[:-1])

    # Single-part name with underscores: harder to infer
    # E.g., "spectrum_nonempty" might be from Spectrum module
    # We use a heuristic: if it starts with a known prefix, use that
    if "_" in lemma_name:
        prefix = lemma_name.split("_")[0]
        if prefix[0].isupper() and len(prefix) > 2:
            return prefix

    return None


# ---------------------------------------------------------------------------
# Markdown generation
# ---------------------------------------------------------------------------

def generate_markdown(traces: list[dict], eurekas: list[dict],
                      new_patterns: list[dict],
                      elegance: list[dict],
                      goal_evolution: list[dict] | None = None,
                      dead_ends: list[dict] | None = None,
                      lemma_discovery: list[dict] | None = None,
                      cross_connections: list[dict] | None = None,
                      mathlib_modules: list[dict] | None = None) -> str:
    """Generate journal-ready markdown sections.

    Section order:
      1. ## Goal evolution (new)
      2. ## Tactic traces (existing)
      3. ## Dead-end analysis (new)
      4. ## Lemma discovery (new)
      5. ## Cross-sorry connections (new)
      6. ## Proof metrics (existing)
      7. ## Mathlib modules touched (new)
    """
    lines = []

    # ===================================================================
    # 1. Goal evolution
    # ===================================================================
    lines.append("## Goal evolution")
    lines.append("")

    if goal_evolution:
        for evo in goal_evolution:
            name = evo["name"]
            elapsed = _format_elapsed(evo["elapsed"])
            depth = evo["depth"]
            lines.append(f"### {name} ({elapsed}, {depth} tactic{'s' if depth != 1 else ''})")
            lines.append("")

            if evo["has_goal_texts"]:
                # Full goal evolution with before/after
                for step in evo["steps"]:
                    if step.get("goal_before"):
                        # Indent the goal text, truncate long goals
                        goal_preview = step["goal_before"].strip()
                        if len(goal_preview) > 120:
                            goal_preview = goal_preview[:117] + "..."
                        lines.append(f"```")
                        lines.append(goal_preview)
                        lines.append(f"```")

                    eureka_marker = ""
                    if step.get("eureka"):
                        reduction = step.get("char_reduction", 0)
                        eureka_marker = f"  **eureka: {reduction}% reduction**"

                    source_marker = ""
                    if step["source"] not in ("battery", "?"):
                        source_marker = f"  [{step['source']}]"

                    lines.append(f"  {_DOWN_ARROW} `{step['tactic']}`{source_marker}{eureka_marker}")
                    lines.append("")

                lines.append("QED")
            else:
                # Compact display: just the tactic sequence
                for step in evo["steps"]:
                    source_marker = ""
                    if step["source"] not in ("battery", "?"):
                        source_marker = f"  [{step['source']}]"
                    lines.append(f"  {step['step_num']}. `{step['tactic']}`{source_marker}")
                lines.append(f"  QED")

            lines.append("")
    else:
        lines.append("No proved traces with tactic sequences available.")
        lines.append("")

    # ===================================================================
    # 2. Tactic traces (existing)
    # ===================================================================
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
                    f"- `{name}` -- {nodes} nodes, {elapsed}, "
                    f"best: {best.get('goalsReduced', 0)} goals reduced "
                    f"via `{best.get('tactic', '?')}` [{best.get('source', '?')}]"
                )
            else:
                lines.append(f"- `{name}` -- {nodes} nodes, {elapsed}, no progress")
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

    # ===================================================================
    # 3. Dead-end analysis (new)
    # ===================================================================
    lines.append("## Dead-end analysis")
    lines.append("")

    if dead_ends:
        for de_entry in dead_ends:
            name = de_entry["name"]
            total = de_entry["total_failed"]
            result_str = "proved" if de_entry["result"] == "proved" else "failed"
            lines.append(f"### {name} -- {total} dead end{'s' if total != 1 else ''} ({result_str})")
            lines.append("")

            individual = de_entry.get("individual_ends", [])
            if individual:
                lines.append("| Tactic | Source | Error | Lesson |")
                lines.append("|--------|--------|-------|--------|")
                for de in individual[:15]:
                    tactic = de["tactic"]
                    if len(tactic) > 40:
                        tactic = tactic[:37] + "..."
                    error = de["error"]
                    if len(error) > 40:
                        error = error[:37] + "..."
                    lines.append(
                        f"| `{tactic}` | {de['source']} "
                        f"| {error} | {de['lesson']} |"
                    )
                lines.append("")

            # Pattern summary
            lesson_counts = de_entry.get("lesson_counts", {})
            if lesson_counts:
                total_with_lessons = sum(lesson_counts.values())
                top_lessons = sorted(lesson_counts.items(), key=lambda x: -x[1])[:3]
                lesson_summary = ", ".join(
                    f"{count}/{total_with_lessons} {lesson}" for lesson, count in top_lessons
                )
                lines.append(f"**Pattern:** {lesson_summary}")
                lines.append("")
            elif total > 0:
                # No individual details, just the aggregate
                source_breakdown = de_entry.get("source_breakdown", {})
                if source_breakdown:
                    src_parts = [f"{src}: {count}" for src, count in
                                 sorted(source_breakdown.items(), key=lambda x: -x[1])]
                    lines.append(f"**Source breakdown:** {', '.join(src_parts)}")
                    lines.append("")
    else:
        lines.append("No dead-end data available.")
        lines.append("")

    # ===================================================================
    # 4. Lemma discovery (new)
    # ===================================================================
    lines.append("## Lemma discovery")
    lines.append("")

    if lemma_discovery:
        has_any_data = False
        for disc in lemma_discovery:
            external = disc.get("external_in_proof", [])
            rejected = disc.get("rejected", [])
            stats = disc.get("search_stats", {})

            # Check if there's anything interesting to report
            any_external_tried = any(
                s.get("tried", 0) > 0 for s in stats.values()
            )
            if not external and not rejected and not any_external_tried:
                continue

            has_any_data = True
            name = disc["name"]
            result_str = "proved" if disc["result"] == "proved" else "failed"
            lines.append(f"### {name} ({result_str})")
            lines.append("")

            all_items = []
            for ext in external:
                all_items.append({
                    "tactic": ext["tactic"],
                    "source": ext["source"],
                    "used": True,
                    "verdict": ext["verdict"],
                })
            for rej in rejected:
                all_items.append({
                    "tactic": rej["tactic"],
                    "source": rej["source"],
                    "used": False,
                    "verdict": rej["verdict"],
                })

            if all_items:
                lines.append("| Tactic | Source | Used? | Verdict |")
                lines.append("|--------|--------|-------|---------|")
                for item in all_items[:12]:
                    tactic = item["tactic"]
                    if len(tactic) > 45:
                        tactic = tactic[:42] + "..."
                    used = "**yes**" if item["used"] else "no"
                    lines.append(
                        f"| `{tactic}` | {item['source']} "
                        f"| {used} | {item['verdict']} |"
                    )
                lines.append("")

            # Search stats summary
            stat_parts = []
            for src, s in stats.items():
                tried = s.get("tried", 0)
                used = s.get("used", 0)
                if tried > 0:
                    stat_parts.append(f"{src}: {used}/{tried} used")
            if stat_parts:
                lines.append(f"Search efficiency: {', '.join(stat_parts)}")
                lines.append("")

        if not has_any_data:
            lines.append("No external search data available (all tactics from built-in battery).")
            lines.append("")
    else:
        lines.append("No lemma discovery data available.")
        lines.append("")

    # ===================================================================
    # 5. Cross-sorry connections (new)
    # ===================================================================
    lines.append("## Cross-sorry connections")
    lines.append("")

    if cross_connections:
        for conn in cross_connections[:15]:
            conn_type = conn["type"]
            sorrys = conn["sorrys"]
            count = conn["count"]
            sorry_list = ", ".join(f"`{s}`" for s in sorrys[:4])
            if len(sorrys) > 4:
                sorry_list += f" (+{len(sorrys) - 4} more)"

            if conn_type == "shared_tactic":
                lines.append(
                    f"- `{conn['tactic']}`: used in {count} proofs -- {sorry_list}"
                )
            elif conn_type == "shared_lemma":
                lines.append(
                    f"- `{conn['lemma']}` lemma: used in {count} proofs -- {sorry_list}"
                )
            elif conn_type == "known_pattern":
                tactic_seq = " -> ".join(conn.get("tactics", []))
                lines.append(
                    f"- **{conn['pattern_name']}** pattern (`{tactic_seq}`): "
                    f"matched {count} proofs -- {sorry_list}"
                )

        lines.append("")
    else:
        lines.append("No cross-sorry connections found (need 2+ proved sorrys with shared tactics).")
        lines.append("")

    # ===================================================================
    # 6. Proof metrics (existing)
    # ===================================================================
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

    # ===================================================================
    # 7. Mathlib modules touched (new)
    # ===================================================================
    lines.append("## Mathlib modules touched")
    lines.append("")

    if mathlib_modules:
        lines.append("| Module | Lemmas used | Sorrys helped |")
        lines.append("|--------|-------------|---------------|")

        for mod in mathlib_modules[:20]:
            module_name = mod["module"]
            if len(module_name) > 40:
                module_name = module_name[:37] + "..."
            lemma_list = ", ".join(f"`{l}`" for l in mod["lemmas"][:3])
            if mod["lemma_count"] > 3:
                lemma_list += f" (+{mod['lemma_count'] - 3})"
            lines.append(
                f"| {module_name} | {lemma_list} | {mod['sorry_count']} |"
            )

        lines.append("")

        # Summary
        total_modules = len(mathlib_modules)
        total_lemmas = sum(m["lemma_count"] for m in mathlib_modules)
        lines.append(f"Total: {total_lemmas} lemma{'s' if total_lemmas != 1 else ''} "
                      f"from {total_modules} module{'s' if total_modules != 1 else ''}")
        lines.append("")
    else:
        lines.append("No Mathlib module data available (no proved sorrys with external lemma references).")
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
                  elegance: list[dict],
                  goal_evolution: list[dict] | None = None,
                  dead_ends: list[dict] | None = None,
                  lemma_discovery: list[dict] | None = None,
                  cross_connections: list[dict] | None = None,
                  mathlib_modules: list[dict] | None = None) -> dict:
    """Generate structured JSON output."""
    result = {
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
    if goal_evolution is not None:
        result["goal_evolution"] = goal_evolution
    if dead_ends is not None:
        result["dead_ends"] = dead_ends
    if lemma_discovery is not None:
        result["lemma_discovery"] = lemma_discovery
    if cross_connections is not None:
        result["cross_connections"] = cross_connections
    if mathlib_modules is not None:
        result["mathlib_modules"] = mathlib_modules
    return result


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main():
    parser = argparse.ArgumentParser(
        description="Post-hoc proof trace analysis from Pantograph search results",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Analysis outputs:
  - Goal evolution: step-by-step goal transformation for proved sorrys
  - Tactic traces: per-sorry tactic table with source attribution
  - Dead-end analysis: why failed tactics failed, with auto-derived lessons
  - Lemma discovery: external search hits, what was used vs discarded
  - Cross-sorry connections: shared tactics/patterns across proofs
  - Proof metrics: elegance ratios, calibration data
  - Mathlib modules touched: which Mathlib areas were leveraged
  - Eureka moments: steps where progress was dramatic
  - New patterns: shared tactic sequences across sorrys

Examples:
  python3 scripts/pantograph-trace.py --markdown > journal_section.md
  python3 scripts/pantograph-trace.py --json | jq '.goal_evolution'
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
        proved_count = sum(1 for t in traces if t.get("trace", {}).get("result") == "proved")
        print(f"  Proved: {proved_count}")
        print(f"  Failed: {len(traces) - proved_count}")

    # Run all analyses
    eurekas = detect_eurekas(traces)
    existing_patterns_data = load_proof_patterns()
    existing_patterns = existing_patterns_data.get("patterns", [])
    new_patterns = detect_new_patterns(traces, existing_patterns)
    elegance = compute_elegance(traces)

    # New analyses
    goal_evolution = compute_goal_evolution(traces)
    dead_ends = compute_dead_ends(traces)
    lemma_discovery = compute_lemma_discovery(traces)
    cross_connections = compute_cross_sorry_connections(traces, existing_patterns)
    mathlib_modules = compute_mathlib_modules(traces)

    if args.verbose:
        print(f"  Eureka moments: {len(eurekas)}")
        print(f"  New patterns: {len(new_patterns)}")
        print(f"  Elegance metrics: {len(elegance)} proved sorrys")
        print(f"  Goal evolutions: {len(goal_evolution)}")
        print(f"  Dead-end analyses: {len(dead_ends)}")
        print(f"  Lemma discoveries: {len(lemma_discovery)}")
        print(f"  Cross-sorry connections: {len(cross_connections)}")
        print(f"  Mathlib modules: {len(mathlib_modules)}")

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
        output = generate_json(
            traces, eurekas, new_patterns, elegance,
            goal_evolution=goal_evolution,
            dead_ends=dead_ends,
            lemma_discovery=lemma_discovery,
            cross_connections=cross_connections,
            mathlib_modules=mathlib_modules,
        )
        print(json.dumps(output, indent=2))
    elif args.markdown:
        md = generate_markdown(
            traces, eurekas, new_patterns, elegance,
            goal_evolution=goal_evolution,
            dead_ends=dead_ends,
            lemma_discovery=lemma_discovery,
            cross_connections=cross_connections,
            mathlib_modules=mathlib_modules,
        )
        print(md)
    else:
        # Default: human-readable summary
        print(f"\nProof Trace Analysis")
        print(f"{'=' * 60}")
        proved = [t for t in traces if t.get("trace", {}).get("result") == "proved"]
        failed = [t for t in traces if t.get("trace", {}).get("result") != "proved"]

        print(f"  Total traces: {len(traces)}")
        print(f"  Proved: {len(proved)}")
        print(f"  Failed: {len(failed)}")

        if goal_evolution:
            print(f"\n  Goal evolutions ({len(goal_evolution)}):")
            for evo in goal_evolution[:3]:
                depth = evo["depth"]
                elapsed = _format_elapsed(evo["elapsed"])
                steps = [s["tactic"] for s in evo["steps"][:4]]
                steps_str = " -> ".join(steps)
                if depth > 4:
                    steps_str += " -> ..."
                print(f"    {evo['name']}: {steps_str} ({elapsed})")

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

        if dead_ends:
            total_de = sum(de["total_failed"] for de in dead_ends)
            print(f"\n  Dead ends: {total_de} total across {len(dead_ends)} sorrys")

        if lemma_discovery:
            external_used = sum(
                len(d.get("external_in_proof", [])) for d in lemma_discovery
            )
            print(f"\n  Lemma discovery: {external_used} external lemmas used in proofs")

        if cross_connections:
            print(f"\n  Cross-sorry connections ({len(cross_connections)}):")
            for conn in cross_connections[:3]:
                if conn["type"] == "shared_lemma":
                    print(f"    {conn['lemma']}: {conn['count']} proofs")
                elif conn["type"] == "shared_tactic":
                    print(f"    {conn['tactic']}: {conn['count']} proofs")

        if mathlib_modules:
            total_lemmas = sum(m["lemma_count"] for m in mathlib_modules)
            print(f"\n  Mathlib modules: {len(mathlib_modules)} modules, {total_lemmas} lemmas")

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

        print(f"{'=' * 60}")

        # Hint about markdown/json modes
        if not args.json and not args.markdown:
            print("\nTip: Use --markdown for journal-ready output, --json for programmatic access")


if __name__ == "__main__":
    main()
