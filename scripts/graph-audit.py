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
  6. SOURCE MODULE COVERAGE (error) — every PhysProof/**/*.lean file has a
     dashboard node and every source-backed node resolves to a live file.
     This checks the source tree directly, including isolated modules that
     an edge-coverage percentage or stale import graph cannot see.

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
# Session 764: the graph client was extracted from shell.js into
# client-app.js on 2026-07-29 (shell.js kept only the template wrapper).
# This audit kept greping shell.js, so its two headline checks — milestone
# integrity and recency wiring — were silently vacuous for a day: the
# CRITICAL_PATH* arrays and _recencyNow() were healthy but unfindable.
# The audit now reads BOTH files and concatenates, so a future re-merge
# or second extraction keeps the checks alive either way.
SHELL_JS = ROOT / "dashboard" / "src" / "html" / "shell.js"
CLIENT_APP_JS = ROOT / "dashboard" / "src" / "html" / "client-app.js"
SORRY_DB = ROOT / ".sorry-db"
SESSION_NUMBER = ROOT / ".session-number"
MODULE_GRAPH = ROOT / ".module-import-graph.json"
AUDIT_DB = ROOT / ".audit-db"
CONTAGION_HEATMAP = ROOT / ".contagion-heatmap.json"
ATLAS_DIR = ROOT / ".proof-atlas"                # Proof Atlas artefacts (gitignored)
ATLAS_REGIONS = ROOT / "scripts" / "atlas-regions.json"

IMPORT_COVERAGE_THRESHOLD = 0.95  # warn if < 95% of import edges map to nodes
ATLAS_MANIFEST_WARN_BYTES = 120 * 1024  # the manifest is fetched before the first frame draws


def _atlas_pathway_extractor():
    """The pipeline's own NAMED_PATHWAYS parser, imported lazily.

    scripts/build-proof-atlas.py writes manifest.pathways with this function; the audit
    reads client-app.js with the SAME function, so a drift finding always means the
    ARTEFACT is stale, never that two parsers disagree. Imported inside the check because
    build-proof-atlas.py imports this module (for extract_semantic_rules) the other way.
    """
    import importlib.util
    spec = importlib.util.spec_from_file_location(
        "build_proof_atlas_pw", str(ROOT / "scripts" / "build-proof-atlas.py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.extract_named_pathways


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


_RULE_RE = re.compile(
    r'\{ match: (?:new RegExp\("([^"]+)"\)|/\.\*/), sub_phase: (?:null|"[^"]*"), '
    r'track: (null|"[^"]*"), layer: (?:null|\d+), pillar: (?:null|"[^"]*"), cluster: "([^"]+)" \}')


def extract_semantic_rules(shell_src: str) -> list[tuple[str, str]]:
    """[(pattern-or-'.*', cluster), ...] in declaration order from the client source."""
    out = []
    for m in _RULE_RE.finditer(shell_src):
        out.append((m.group(1) if m.group(1) else ".*", m.group(3)))
    return out


def check_lens_categorization(shell_src: str, nodes: list[dict]) -> list[tuple[str, str]]:
    """Session-764 regression guards for the lens/filter axes.

    (a) TRACK-KEY COMPLETENESS (error) — every TRACK_NAMES key must appear in
        _TRACK_KEYS, else that whole track bands under "Unassigned" on the
        Track lens (the V-track bug: ~91 nodes mis-banded).
    (b) CATCH-ALL PRESSURE (warn) — nodes whose file matches only the final
        /.*/ rule of SEMANTIC_PATH_RULES are unassigned on 3 of 4 axes; a
        growing count means a new subtree landed with no route (the
        Wheeler/CyclicUniverse class).
    (c) DEAD FILTER (error) — the Axioms-only graph filter must key on
        axiom_count; keying on n.kind matches zero nodes (no sorry record
        carries kind 'axiom').
    """
    out: list[tuple[str, str]] = []
    # (a) track keys
    names_m = re.search(r"var TRACK_NAMES = \{([^}]*)\}", shell_src)
    keys_m = re.search(r"var _TRACK_KEYS = \{([^}]*)\}", shell_src)
    if names_m and keys_m:
        names = set(re.findall(r"([A-Z])\s*:", names_m.group(1)))
        keys = set(re.findall(r"([A-Z])\s*:", keys_m.group(1)))
        missing = sorted(names - keys)
        if missing:
            out.append(("error", "TRACK_NAMES key(s) %s missing from _TRACK_KEYS — that track bands as 'Unassigned' on the Track lens" % ", ".join(missing)))
        else:
            out.append(("info", "track lens: all %d TRACK_NAMES keys banded in _TRACK_KEYS" % len(names)))
    else:
        out.append(("warn", "could not locate TRACK_NAMES/_TRACK_KEYS in client source (refactor?)"))
    # (b) catch-all pressure
    rules = extract_semantic_rules(shell_src)
    if not rules or rules[-1][0] != ".*":
        out.append(("warn", "could not extract SEMANTIC_PATH_RULES (or final catch-all missing) — lens routing unauditable"))
    else:
        fallthrough = []
        for n in nodes:
            f = (n.get("file") or "")
            short = f[len("PhysProof/"):] if f.startswith("PhysProof/") else f
            full = "PhysProof/" + short
            for pat, cluster in rules:
                if pat == ".*" or re.search(pat, full) or re.search(pat, short):
                    if pat == ".*":
                        fallthrough.append(n.get("id"))
                    break
        if fallthrough:
            out.append(("warn", "%d node(s) fall through to the SEMANTIC_PATH_RULES catch-all (unassigned on 3 of 4 lens axes): %s"
                        % (len(fallthrough), ", ".join(sorted(filter(None, fallthrough))[:12]))))
        else:
            out.append(("info", "lens routing: 0 nodes on the catch-all rule — every node carries explicit track/layer/pillar/cluster"))
    # (c) axiomOnly filter keys on axiom_count — match the PREDICATE line
    # (`GRAPH_FILTERS.axiomOnly && ...`), not the anyFilter aggregation line.
    fm = re.search(r"GRAPH_FILTERS\.axiomOnly\s*&&[^\n]*", shell_src)
    if not fm:
        out.append(("warn", "axiomOnly filter predicate not found in client source (refactor?)"))
    elif "axiom_count" not in fm.group(0):
        out.append(("error", "axiomOnly filter does not key on axiom_count — with kind-based matching it selects zero nodes (dead filter)"))
    else:
        out.append(("info", "axiomOnly filter keys on axiom_count (live filter)"))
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


def check_import_graph_freshness(mg: dict) -> list[tuple[str, str]]:
    """Session 764: .module-import-graph.json had gone 41 days stale (303
    modules recorded vs 352 live) — the Imports overlay and the computed
    import critical path silently lost every module added since. The 100%
    'drawable' coverage figure was being measured against the stale graph.
    Compare module count against the live tree and flag drift."""
    mods = mg.get("modules") or []
    if not mods:
        return [("warn", ".module-import-graph.json has no modules — regenerate via scripts/export-module-import-graph.py")]
    live = len(list((ROOT / "PhysProof").rglob("*.lean")))
    missing = live - len(mods)
    msg = "import graph freshness: %d modules recorded vs %d live .lean files (generated %s)" % (
        len(mods), live, mg.get("generated", "?"))
    if missing > max(5, int(0.02 * live)):
        return [("warn", msg + " — regenerate via scripts/export-module-import-graph.py; the Imports overlay is missing %d module(s)" % missing)]
    return [("info", msg)]


def check_source_module_coverage(nodes: list[dict], lean_root: Path | None = None) -> list[tuple[str, str]]:
    """Require source-backed dashboard coverage across PhysProof/, not fallbacks.

    Multiple conceptual nodes may share a file. The root import aggregator
    PhysProof.lean is outside this view's PhysProof/**/*.lean module scope.
    Planned client-only fallback nodes are not part of the source-node cache.
    """
    lean_root = lean_root if lean_root is not None else ROOT / "PhysProof"
    modules = {file_to_module(p.relative_to(lean_root).as_posix())
               for p in lean_root.rglob("*.lean")}
    represented = {file_to_module(n["file"]) for n in nodes if n.get("file")}
    missing = sorted(modules - represented)
    ghosts = sorted(represented - modules)
    out: list[tuple[str, str]] = []
    if missing:
        out.append(("error", "source module coverage: %d live module(s) have no dashboard node: %s — "
                    "add source @dashboard metadata and rescan .sorry-db"
                    % (len(missing), ", ".join(missing))))
    if ghosts:
        out.append(("error", "source module coverage: %d node module(s) have no live source file: %s"
                    % (len(ghosts), ", ".join(ghosts))))
    if not out:
        out.append(("info", "source module coverage: all %d PhysProof source modules represented; no ghost files"
                    % len(modules)))
    return out


def check_atlas_report(atlas_dir: Path, regions_json: Path, client_src: str,
                       decl_index_path: Path | None = None,
                       narration_path: Path | None = None) -> list[tuple[str, str]]:
    """Proof Atlas (/atlas) artefact health — JSON-based, so it cannot be
    silently vacated by a client refactor (the s764 lesson). Reads
    .proof-atlas/report.json + manifest.json written by
    scripts/build-proof-atlas.py; the thresholds are the plan's acceptance
    numbers. Also asserts every SEMANTIC_PATH_RULES cluster maps to exactly
    one continent in scripts/atlas-regions.json (the region file's own
    catch-all guard) and that the atlas is still reachable from the SPA nav.
    """
    out: list[tuple[str, str]] = []
    # (a) regions.json covers every cluster the client rules can produce
    regions = _load_json(regions_json)
    if not regions:
        return [("warn", "atlas: scripts/atlas-regions.json missing or unreadable — /atlas cannot be built")]
    seen: dict[str, str] = {}
    dup = []
    for r in regions.get("regions", []):
        for c in r.get("clusters", []):
            if c in seen:
                dup.append(c)
            seen[c] = r.get("id", "?")
    js_clusters = {c for _, c in extract_semantic_rules(client_src)}
    extra = {rule.get("cluster") for grp in regions.get("extra_rules", []) for rule in grp.get("rules", [])}
    unmapped = sorted((js_clusters | extra) - set(seen))
    if dup:
        out.append(("error", "atlas: cluster(s) listed in more than one continent: %s" % ", ".join(sorted(set(dup)))))
    if unmapped:
        out.append(("error", "atlas: cluster(s) with no continent in scripts/atlas-regions.json: %s" % ", ".join(unmapped)))
    if not dup and not unmapped:
        out.append(("info", "atlas: %d clusters -> %d continents, complete" % (len(seen), len(regions.get("regions", [])))))
    # (b) the artefact and its self-report
    manifest = _load_json(atlas_dir / "manifest.json")
    report = _load_json(atlas_dir / "report.json")
    if not manifest or not report:
        out.append(("warn", "atlas: .proof-atlas/ has no manifest.json/report.json — run scripts/build-proof-atlas.py"))
    else:
        counts = manifest.get("counts") or {}
        gz = (manifest.get("bin") or {}).get("gzBytes")
        if isinstance(gz, int) and gz > 768 * 1024:
            out.append(("error", "atlas: bin.gz is %d bytes (> 768 KB budget)" % gz))
        jr = report.get("joinRate", report.get("join_rate"))
        if isinstance(jr, (int, float)) and jr < 0.95:
            out.append(("warn", "atlas: ilean->decl-index join rate %.3f < 0.95" % jr))
        orphan = report.get("orphanTargetRate", report.get("orphan_target_rate"))
        if isinstance(orphan, (int, float)) and orphan > 0.01:
            out.append(("warn", "atlas: orphan target rate %.3f > 1%%" % orphan))
        catch = report.get("catchAllFiles", report.get("catch_all_files"))
        if isinstance(catch, list) and catch:
            out.append(("error", "atlas: %d file(s) matched only the catch-all rule: %s" % (len(catch), ", ".join(catch[:5]))))
        scc = report.get("sccNontrivial", report.get("scc_nontrivial"))
        if isinstance(scc, int) and scc > 5:
            out.append(("warn", "atlas: %d non-trivial SCCs in the dependency graph (expected <= 5)" % scc))
        # freshness vs the ileans it was built from: the root module's
        # PhysProof.ilean as well, as build-proof-atlas.py's freshness_files
        # records it in sources.ileanMaxMtime (2026-10-11)
        try:
            lib = ROOT / ".lake/build/lib/lean"
            ileans = list((lib / "PhysProof").rglob("*.ilean"))
            if (lib / "PhysProof.ilean").is_file():
                ileans.append(lib / "PhysProof.ilean")
            newest = max(p.stat().st_mtime for p in ileans)
            src_m = (manifest.get("sources") or {}).get("ileanMaxMtime")
            try:
                src_m = float(src_m)
            except (TypeError, ValueError):
                src_m = None
            if src_m is not None and newest - src_m > 60:
                out.append(("warn", "atlas: artefact older than the newest .ilean by %.0f min — rebuild via scripts/build-proof-atlas.py" % ((newest - src_m) / 60)))
        except (ValueError, OSError):
            pass
        # decl count vs decl-index
        di = _load_json(decl_index_path or (ROOT / ".decl-index.json"))
        if di and counts.get("decls"):
            n_di = sum(len(o) for o in (di.get("o") or []))
            if n_di and abs(counts["decls"] - n_di) > 0.05 * n_di:
                out.append(("warn", "atlas: %d decl nodes vs %d decl-index declarations (>5%% apart)" % (counts["decls"], n_di)))
        # (b2) curated-pathway drift: client-app.js NAMED_PATHWAYS is the single source of
        # truth; a manifest that disagrees is a stale artefact and the route overlays would
        # draw arcs the SPA no longer has (or miss arcs it gained).
        try:
            extract = _atlas_pathway_extractor()
        except Exception as e:  # pragma: no cover - the pipeline script must be importable
            extract = None
            out.append(("warn", "atlas: pathway extractor unavailable (%s) — drift unchecked" % e))
        if extract is not None:
            src_pw = [p["id"] for p in extract(client_src)]
            man_pw = manifest.get("pathways")
            if man_pw is None:
                if src_pw:
                    out.append(("warn", "atlas: manifest carries no `pathways` while client-app.js "
                                        "defines %d — rebuild via scripts/build-proof-atlas.py" % len(src_pw)))
            else:
                got = [p.get("id") for p in man_pw]
                if got != src_pw:
                    out.append(("error", "atlas: NAMED_PATHWAYS drift — client-app.js has %d (%s), manifest has %d (%s); "
                                         "rebuild via scripts/build-proof-atlas.py"
                                % (len(src_pw), ", ".join(src_pw) or "-", len(got), ", ".join(x or "?" for x in got) or "-")))
                elif src_pw:
                    out.append(("info", "atlas: %d curated pathways match client-app.js NAMED_PATHWAYS" % len(src_pw)))
            # (b2b, s890 LEI-B A12) authored tour narration must key on a REAL
            # step id. The first draft of scripts/atlas-tour-narration.json
            # invented plausible names and 9 of its 10 keys matched nothing —
            # a silent no-op that reads exactly like a working feature, because
            # every stop falls back to the node desc. An unmatched key is
            # therefore an ERROR, not a warning: the failure is invisible on
            # the drawing and only a check can see it.
            try:
                narr_path = narration_path if narration_path is not None else ROOT / "scripts" / "atlas-tour-narration.json"
                if narr_path.exists():
                    narr = (json.loads(narr_path.read_text()) or {}).get("narration") or {}
                    real = set()
                    for p in extract(client_src):
                        real |= set(p.get("steps") or [])
                    orphan = sorted(set(narr) - real)
                    if orphan:
                        out.append(("error",
                                    "atlas: %d authored tour narration key(s) match no NAMED_PATHWAYS "
                                    "step id (%s) — they would silently fall back to the node desc"
                                    % (len(orphan), ", ".join(orphan[:6]))))
                    elif narr:
                        authored = sum(1 for p in extract(client_src)
                                       for s in (p.get("steps") or []) if s in narr)
                        total = sum(len(p.get("steps") or []) for p in extract(client_src))
                        out.append(("info", "atlas: tour narration authored for %d of %d stops "
                                            "(rest fall back to node desc)" % (authored, total)))
            except Exception as e:  # pragma: no cover
                out.append(("warn", "atlas: tour-narration check failed (%s)" % e))
        # (b4) the empirical layer (s888): the manifest's `validation` block carries the join rates and
        # the source stamps of the four inputs stage7b joined; a layer built from a stale slack report
        # or with an unjoined benchmark row is a mark on the wrong declaration, so say so.
        val = manifest.get("validation")
        bench_exists = (ROOT / "data" / "experiment-benchmark.json").exists()
        if val is None:
            if bench_exists and manifest.get("hash"):
                out.append(("warn", "atlas: manifest carries no `validation` block while data/experiment-benchmark.json "
                                    "exists — rebuild via scripts/build-proof-atlas.py"))
        elif isinstance(val, dict):
            for k, v in sorted((val.get("join") or {}).items()):
                if isinstance(v, (int, float)) and v < 0.95:
                    out.append(("warn", "atlas: empirical join rate %s = %.3f < 0.95" % (k, v)))
            if val.get("stale"):
                out.append(("warn", "atlas: the empirical layer was built from stale inputs: %s" % ", ".join(val["stale"])))
            drift = (report.get("validation") or {}).get("yamlDrift") or []
            if drift:
                out.append(("warn", "atlas: %d @experiment rows disagree with their Lean Measurement literal "
                                    "(report.validation.yamlDrift)" % len(drift)))
            roles = val.get("roles") or {}
            if roles:
                out.append(("info", "atlas: empirical layer — %s" % ", ".join("%s %s" % kv for kv in sorted(roles.items()))))
        # (b3) manifest weight — it is fetched before the first frame draws
        try:
            mbytes = (atlas_dir / "manifest.json").stat().st_size
            if mbytes > ATLAS_MANIFEST_WARN_BYTES:
                out.append(("warn", "atlas: manifest.json is %d bytes (> %d) — it blocks the first frame; "
                                    "move long prose into the detail shards" % (mbytes, ATLAS_MANIFEST_WARN_BYTES)))
        except OSError:
            pass
        if not any(l in ("error", "warn") and m.startswith("atlas:") and "bin.gz" not in m for l, m in out[1:]):
            out.append(("info", "atlas: artefact %s — %s decls, %s edges, %s star edges, gz %s bytes" % (
                manifest.get("hash", "?"), counts.get("decls", "?"), counts.get("edges", "?"), counts.get("starEdges", "?"), gz)))
    # (c) reachability from the SPA nav (More menu / Cmd-K)
    if "'/atlas'" not in client_src and '"/atlas"' not in client_src:
        out.append(("warn", "atlas: no '/atlas' link in client-app.js — the Proof Atlas is unreachable from the SPA nav"))
    return out


def run_audit() -> list[tuple[str, str]]:
    shell_src = _read_text(SHELL_JS) + "\n" + _read_text(CLIENT_APP_JS)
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
    findings += check_source_module_coverage(nodes)
    findings += check_lens_categorization(shell_src, nodes)
    findings += check_import_graph_freshness(mg)
    findings += check_atlas_report(ATLAS_DIR, ATLAS_REGIONS, _read_text(CLIENT_APP_JS))
    return findings


def self_test() -> int:
    """Synthetic shell.js with a dangling milestone id must be flagged."""
    # A single omitted source file used to pass both count-based freshness and
    # the 95% drawable-edge threshold. Even an isolated module needs a node.
    coverage_check = globals().get('check_source_module_coverage')
    assert callable(coverage_check), 'source-module completeness check is missing'
    with tempfile.TemporaryDirectory() as td:
        lean_root = Path(td) / 'PhysProof'
        (lean_root / 'Analysis').mkdir(parents=True)
        (lean_root / 'Analysis' / 'A.lean').write_text('')
        (lean_root / 'Analysis' / 'Isolated.lean').write_text('')
        good = [{'id': 'a', 'file': 'PhysProof/Analysis/A.lean'},
                {'id': 'isolated', 'file': 'Analysis/Isolated.lean'}]
        result = coverage_check(good[:1], lean_root)
        assert any(l == 'error' and 'PhysProof.Analysis.Isolated' in m for l, m in result), result
        result = coverage_check(good + [{'id': 'ghost', 'file': 'Analysis/Ghost.lean'}], lean_root)
        assert any(l == 'error' and 'PhysProof.Analysis.Ghost' in m for l, m in result), result
        result = coverage_check(good + [{'id': 'same-file', 'file': 'Analysis/A.lean'}], lean_root)
        assert not any(l == 'error' for l, _ in result), result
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
    # session-764 lens checks: missing V key, catch-all orphan, dead axiomOnly filter
    fake_bad = ('var TRACK_NAMES = {A: "Analysis", V: "Validation"};\n'
                'var _TRACK_KEYS = {A: 101};\n'
                'if (GRAPH_FILTERS.axiomOnly && (n.kind || "").toLowerCase() !== "axiom") pass = false;\n'
                '{ match: new RegExp("^(PhysProof/)?Analysis/"), sub_phase: null, track: "A", layer: 3, pillar: "yang_mills", cluster: "analysis" },\n'
                '{ match: /.*/, sub_phase: null, track: "V", layer: null, pillar: null, cluster: "other" }')
    fnodes = [{"id": "n1", "file": "PhysProof/Analysis/A.lean"},
              {"id": "orphan", "file": "PhysProof/Weird/B.lean"}]
    res_bad = check_lens_categorization(fake_bad, fnodes)
    assert any(l == "error" and "_TRACK_KEYS" in m for l, m in res_bad), "missing V key not flagged: %r" % res_bad
    assert any(l == "warn" and "catch-all" in m and "orphan" in m for l, m in res_bad), "catch-all orphan not flagged: %r" % res_bad
    assert any(l == "error" and "axiom_count" in m for l, m in res_bad), "dead axiomOnly filter not flagged: %r" % res_bad
    fake_ok = fake_bad.replace("{A: 101}", "{A: 101, V: 109}").replace(
        '(n.kind || "").toLowerCase() !== "axiom"', "!(n.axiom_count > 0)")
    res_ok = check_lens_categorization(fake_ok, [{"id": "n1", "file": "PhysProof/Analysis/A.lean"}])
    assert all(l != "error" for l, _ in res_ok), "false positive on healthy lens wiring: %r" % res_ok
    # atlas: a cluster missing from the continents file must be an error; a
    # complete file must not be
    with tempfile.TemporaryDirectory() as td:
        rj = Path(td) / "regions.json"
        rj.write_text(json.dumps({"regions": [{"id": "a", "clusters": ["analysis", "other"]}], "extra_rules": []}))
        res = check_atlas_report(Path(td) / "nope", rj, fake_ok, Path(td) / "nodi.json")
        assert not any(l == "error" and "no continent" in m for l, m in res), "false positive: %r" % res
        rj.write_text(json.dumps({"regions": [{"id": "a", "clusters": ["something-else"]}], "extra_rules": []}))
        res = check_atlas_report(Path(td) / "nope", rj, fake_ok, Path(td) / "nodi.json")
        assert any(l == "error" and "analysis" in m for l, m in res), "unmapped atlas cluster not flagged: %r" % res
        # atlas pathway drift: a source with two curated arcs against a manifest carrying one
        # must be flagged; the matching pair must not be.
        rj.write_text(json.dumps({"regions": [{"id": "a", "clusters": ["analysis", "other"]}], "extra_rules": []}))
        ad = Path(td) / "atlas"
        ad.mkdir()
        # Synthetic pathways must be checked against synthetic narration;
        # the live book's step IDs are unrelated and made this test fail.
        narration = Path(td) / "narration.json"
        narration.write_text(json.dumps({"narration": {}}))
        (ad / "report.json").write_text(json.dumps({"joinRate": 0.99}))
        pw_src = fake_ok + "\n" + (
            'var NAMED_PATHWAYS = [\n'
            '  { id: "one", label: "One", description: "first arc", color: "var(--coral)", steps: ["a", "b"] },\n'
            '  { id: "two", label: "Two", description: "second arc", color: "var(--phase-9)", steps: ["c"] }\n'
            '];\n')
        parsed = _atlas_pathway_extractor()(pw_src)
        assert [p["id"] for p in parsed] == ["one", "two"], "pathway extractor misread the source: %r" % parsed
        assert parsed[0]["steps"] == ["a", "b"] and parsed[1]["label"] == "Two", "pathway fields lost: %r" % parsed
        def _manifest(pathways):
            (ad / "manifest.json").write_text(json.dumps(
                {"counts": {"decls": 1}, "bin": {"gzBytes": 1}, "pathways": pathways}))
        _manifest([{"id": "one", "steps": ["A.lean"]}])
        res = check_atlas_report(ad, rj, pw_src, Path(td) / "nodi.json", narration)
        assert any(l == "error" and "NAMED_PATHWAYS drift" in m for l, m in res), \
            "stale manifest pathways not flagged: %r" % res
        _manifest([{"id": "one", "steps": ["A.lean"]}, {"id": "two", "steps": ["B.lean"]}])
        res = check_atlas_report(ad, rj, pw_src, Path(td) / "nodi.json", narration)
        assert not any(l == "error" for l, _ in res), "false positive on matching pathways: %r" % res
        assert any(l == "info" and "curated pathways match" in m for l, m in res), \
            "matching pathways not reported: %r" % res
        # the empirical layer (b4): a low join rate warns, a healthy block does not, an absent block
        # while the benchmark exists warns (the benchmark exists in this repo)
        (ad / "manifest.json").write_text(json.dumps(
            {"counts": {"decls": 1}, "bin": {"gzBytes": 1}, "hash": "abc",
             "pathways": [{"id": "one"}, {"id": "two"}],
             "validation": {"roles": {"measurement": 1}, "join": {"experiments": 0.5, "claims": 1.0}, "stale": []}}))
        res = check_atlas_report(ad, rj, pw_src, Path(td) / "nodi.json", narration)
        assert any(l == "warn" and "empirical join rate experiments" in m for l, m in res), \
            "low empirical join rate not flagged: %r" % res
        (ad / "manifest.json").write_text(json.dumps(
            {"counts": {"decls": 1}, "bin": {"gzBytes": 1}, "hash": "abc",
             "pathways": [{"id": "one"}, {"id": "two"}],
             "validation": {"roles": {"measurement": 1}, "join": {"experiments": 1.0, "claims": 1.0}, "stale": []}}))
        res = check_atlas_report(ad, rj, pw_src, Path(td) / "nodi.json", narration)
        assert not any(l == "warn" and "empirical" in m for l, m in res), "false positive on a healthy empirical block: %r" % res
        (ad / "manifest.json").write_text(json.dumps(
            {"counts": {"decls": 1}, "bin": {"gzBytes": 1}, "hash": "abc", "pathways": [{"id": "one"}, {"id": "two"}]}))
        res = check_atlas_report(ad, rj, pw_src, Path(td) / "nodi.json", narration)
        assert (not (ROOT / "data" / "experiment-benchmark.json").exists()) or \
            any(l == "warn" and "no `validation` block" in m for l, m in res), "absent validation block not flagged: %r" % res
        # manifest weight warning is two-sided
        assert not any("blocks the first frame" in m for _, m in res), "size warning fired on a tiny manifest: %r" % res
        (ad / "manifest.json").write_text(json.dumps(
            {"counts": {"decls": 1}, "bin": {"gzBytes": 1},
             "pathways": [{"id": "one"}, {"id": "two"}], "pad": "x" * (130 * 1024)}))
        res = check_atlas_report(ad, rj, pw_src, Path(td) / "nodi.json", narration)
        assert any(l == "warn" and "blocks the first frame" in m for l, m in res), \
            "oversize manifest not flagged: %r" % res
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
