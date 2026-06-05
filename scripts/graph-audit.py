#!/usr/bin/env python3
"""Structural drift audit for the dashboard graph dependency view.

The project already audits the graph's *prose* (scripts/narrative-audit.py)
and its *numeric counts* (scripts/check-doc-freshness.py). Nothing audited the
graph's *structure*: the hardcoded critical-path id arrays, the Recency "now"
reference, the curated-vs-real edge ratio, or whether an overlay would render
empty. Session 612's graph overhaul (META/graph-view-audit-2026-06-04.md) closed
several honesty gaps in that view; this linter keeps them closed.

Checks:
  1. MILESTONE INTEGRITY (error) — every id in the hardcoded CRITICAL_PATH*
     arrays in shell.js still resolves to a real node in .sorry-db. A dangling
     id means the "milestone" overlay points at a ghost.
  2. RECENCY WIRING (error) — the Recency color mode reads a live "now"
     reference, not a stale constant. Verifies: .session-number exists;
     push-dashboard.sh injects sorry_db['session']; shell.js has _recencyNow
     and no longer carries the old buggy `appData.state.session) || 253`.
  3. EDGE PROVENANCE (info) — curated edge resolution (blocks/blockedBy refs
     that resolve to a real node) vs the real import-DAG edge count. Surfaces
     the phantom-edge reality (curated refs are mostly category labels).
  4. EMPTY OVERLAY (warn) — flags overlays that would render nothing today
     (Contagion: 0 tainted audit nodes AND all transitive cascades 0), so the
     honest empty-state messaging stays load-bearing.
  5. IMPORT MAPPING COVERAGE (warn) — fraction of real import edges whose
     endpoints map to graph nodes via file->module. The Imports overlay depends
     on this; a drop catches a rename that would silently break it.

Usage:
  python3 scripts/graph-audit.py [--strict] [--json]
  python3 scripts/graph-audit.py --self-test

Exit codes:
  0 — clean (no errors; no warnings unless --strict)
  1 — one or more errors (or warnings under --strict)
  2 — self-test failure
"""
from __future__ import annotations

import argparse
import json
import re
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SHELL_JS = ROOT / "dashboard" / "src" / "html" / "shell.js"
SORRY_DB = ROOT / ".sorry-db"
SESSION_NUMBER = ROOT / ".session-number"
MODULE_GRAPH = ROOT / ".module-import-graph.json"
AUDIT_DB = ROOT / ".audit-db"
CONTAGION_HEATMAP = ROOT / ".contagion-heatmap.json"

IMPORT_COVERAGE_THRESHOLD = 0.95  # warn if < 95% of import edges map to nodes


def _load_json(path: Path) -> dict:
    try:
        return json.loads(path.read_text())
    except (FileNotFoundError, json.JSONDecodeError):
        return {}


def _read_text(path: Path) -> str:
    try:
        return path.read_text()
    except FileNotFoundError:
        return ""


def file_to_module(file_field: str) -> str:
    """node.file ('PhysProof/A/B.lean' or 'A/B.lean') -> 'PhysProof.A.B'."""
    m = re.sub(r"\.lean$", "", file_field).replace("/", ".")
    if not m.startswith("PhysProof."):
        m = "PhysProof." + m
    return m


def extract_critical_path_ids(shell_src: str) -> set[str]:
    """Pull every id out of the hardcoded CRITICAL_PATH* arrays + manual edge."""
    ids: set[str] = set()
    for m in re.finditer(r"var\s+CRITICAL_PATH\w*\s*=\s*\[([^\]]*)\]", shell_src):
        ids.update(re.findall(r'"([^"]+)"', m.group(1)))
    for m in re.finditer(r'CRITICAL_EDGES\["(\w+)->(\w+)"\]', shell_src):
        ids.add(m.group(1))
        ids.add(m.group(2))
    return ids


# ── individual checks (each returns a list of (level, message)) ──────────────

def check_milestone_integrity(shell_src: str, node_ids: set[str]) -> list[tuple[str, str]]:
    crit_ids = extract_critical_path_ids(shell_src)
    if not crit_ids:
        return [("warn", "no CRITICAL_PATH* arrays found in shell.js (overlay removed or regex stale?)")]
    if not node_ids:
        return [("warn", "could not load .sorry-db nodes; skipping milestone-integrity check")]
    dangling = sorted(crit_ids - node_ids)
    if dangling:
        return [("error",
                 "milestone overlay references %d id(s) absent from .sorry-db nodes: %s"
                 % (len(dangling), ", ".join(dangling)))]
    return [("info", "milestone integrity: all %d CRITICAL_PATH* ids resolve to live nodes" % len(crit_ids))]


def check_recency_wiring(shell_src: str, push_src: str) -> list[tuple[str, str]]:
    out: list[tuple[str, str]] = []
    sess_raw = _read_text(SESSION_NUMBER).strip()
    if not sess_raw.isdigit() or int(sess_raw) <= 0:
        out.append(("error", ".session-number missing or non-positive — Recency 'now' has no live source"))
    if "sorry_db['session']" not in push_src and 'sorry_db["session"]' not in push_src:
        out.append(("error", "push-dashboard.sh does not inject sorry_db['session'] — Recency payload field absent"))
    if "_recencyNow" not in shell_src:
        out.append(("error", "shell.js missing _recencyNow() — Recency 'now' helper not wired"))
    # The OLD buggy pattern read the (never-shipped) appData.state.session and fell
    # straight to 253. The safe last-resort constant (maxSess || 253) is fine.
    if re.search(r"appData\.state\.session\)\s*\|\|\s*253", shell_src):
        out.append(("error", "shell.js still contains the stale 'appData.state.session) || 253' Recency fallback"))
    if not out:
        out.append(("info", "recency wiring: live session source + payload injection + _recencyNow all present"))
    return out


def check_edge_provenance(nodes: list[dict], node_ids: set[str], mg: dict) -> list[tuple[str, str]]:
    curated_refs = 0
    curated_resolved = 0
    for n in nodes:
        for key in ("blocks", "blockedBy"):
            for ref in (n.get(key) or []):
                curated_refs += 1
                if ref in node_ids:
                    curated_resolved += 1
    edges = mg.get("edges", [])
    pct = (100.0 * curated_resolved / curated_refs) if curated_refs else 0.0
    return [("info",
             "edge provenance: %d curated node-refs, %d resolve to a node (%.0f%%) — these are CONCEPTUAL "
             "adjacencies, not real imports; the real import DAG has %d extracted edges"
             % (curated_refs, curated_resolved, pct, len(edges)))]


def check_empty_overlays(audit: dict, heatmap: dict) -> list[tuple[str, str]]:
    out: list[tuple[str, str]] = []
    tainted = sum(1 for an in (audit.get("nodes") or []) if an.get("tainted"))
    hm_nodes = heatmap.get("nodes") or []
    max_cascade = max((hn.get("cascade", 0) for hn in hm_nodes), default=0)
    if tainted == 0 and max_cascade == 0:
        out.append(("info",
                    "Contagion overlay renders EMPTY (0 tainted audit nodes, all transitive cascades 0) — "
                    "the clean state; the honest 'no active contamination' empty-state is load-bearing"))
    else:
        out.append(("info", "Contagion overlay has data: %d tainted, max cascade %d" % (tainted, max_cascade)))
    return out


def check_import_mapping(nodes: list[dict], mg: dict) -> list[tuple[str, str]]:
    edges = mg.get("edges", [])
    if not edges:
        return [("warn", ".module-import-graph.json has no edges — Imports overlay would be empty")]
    mod2id = {}
    for n in nodes:
        f = n.get("file")
        if f:
            mod2id[file_to_module(f)] = n.get("id")
    drawable = sum(1 for e in edges
                   if mod2id.get(e["from"]) and mod2id.get(e["to"]) and mod2id[e["from"]] != mod2id[e["to"]])
    frac = drawable / len(edges)
    msg = "import mapping coverage: %d/%d edges drawable (%.1f%%)" % (drawable, len(edges), 100 * frac)
    if frac < IMPORT_COVERAGE_THRESHOLD:
        return [("warn", msg + " — below %.0f%% threshold; a rename may have broken the Imports overlay"
                 % (100 * IMPORT_COVERAGE_THRESHOLD))]
    return [("info", msg)]


def run_audit() -> list[tuple[str, str]]:
    shell_src = _read_text(SHELL_JS)
    push_src = _read_text(ROOT / "scripts" / "push-dashboard.sh")
    sdb = _load_json(SORRY_DB)
    nodes = sdb.get("nodes", []) if isinstance(sdb, dict) else []
    node_ids = {n.get("id") for n in nodes if n.get("id")}
    mg = _load_json(MODULE_GRAPH)
    audit = _load_json(AUDIT_DB)
    heatmap = _load_json(CONTAGION_HEATMAP)

    findings: list[tuple[str, str]] = []
    findings += check_milestone_integrity(shell_src, node_ids)
    findings += check_recency_wiring(shell_src, push_src)
    findings += check_edge_provenance(nodes, node_ids, mg)
    findings += check_empty_overlays(audit, heatmap)
    findings += check_import_mapping(nodes, mg)
    return findings


def self_test() -> int:
    """Synthetic shell.js with a dangling milestone id must be flagged."""
    fake_shell = 'var CRITICAL_PATH = ["alive_node","ghost_node"];\nvar _recencyNow = 1;'
    ids = extract_critical_path_ids(fake_shell)
    assert ids == {"alive_node", "ghost_node"}, "extract_critical_path_ids failed: %r" % ids
    res = check_milestone_integrity(fake_shell, {"alive_node"})
    assert any(lvl == "error" and "ghost_node" in msg for lvl, msg in res), \
        "dangling milestone not flagged: %r" % res
    res_ok = check_milestone_integrity(fake_shell, {"alive_node", "ghost_node"})
    assert all(lvl != "error" for lvl, _ in res_ok), "false positive on healthy milestones: %r" % res_ok
    # file_to_module normalization
    assert file_to_module("PhysProof/A/B.lean") == "PhysProof.A.B"
    assert file_to_module("A/B.lean") == "PhysProof.A.B"
    # recency-wiring catches the old buggy pattern
    bad = 'var x = (window.appData.state.session) || 253;'
    assert any(lvl == "error" for lvl, _ in check_recency_wiring(bad, "")), "stale recency pattern not caught"
    print("self-test: PASS")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description="Structural drift audit for the dashboard graph view.")
    ap.add_argument("--strict", action="store_true", help="treat warnings as failures")
    ap.add_argument("--json", action="store_true", help="emit findings as JSON")
    ap.add_argument("--self-test", action="store_true", help="run the built-in self-test and exit")
    args = ap.parse_args()

    if args.self_test:
        try:
            return self_test()
        except AssertionError as e:
            print("self-test: FAIL — %s" % e)
            return 2

    findings = run_audit()
    errors = [f for f in findings if f[0] == "error"]
    warns = [f for f in findings if f[0] == "warn"]

    if args.json:
        print(json.dumps({"findings": [{"level": l, "message": m} for l, m in findings],
                          "errors": len(errors), "warnings": len(warns)}, indent=2))
    else:
        icon = {"error": "✗", "warn": "⚠", "info": "·"}
        print("graph-audit — %s (nodes audited from .sorry-db)" % SHELL_JS.relative_to(ROOT))
        for lvl, msg in findings:
            print("  %s %s" % (icon.get(lvl, " "), msg))
        print("  --- %d error(s), %d warning(s) ---" % (len(errors), len(warns)))

    if errors:
        return 1
    if args.strict and warns:
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
