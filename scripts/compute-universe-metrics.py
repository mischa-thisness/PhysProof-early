#!/usr/bin/env python3
"""compute-universe-metrics.py — Compute self-referential metrics for the Computational Universe panel.

Measures the physics of proving physics: energy per proof, Kolmogorov density,
bootstrap chain completion, constructor theory flow, and more.

Usage:
    python3 scripts/compute-universe-metrics.py           # compute + push to dashboard
    python3 scripts/compute-universe-metrics.py --local    # print JSON, don't push
"""

import gzip
import json
import os
import re
import subprocess
import sys

try:
    import numpy as _np  # optional; a pure-Python fallback follows
except Exception:  # pragma: no cover - numpy absent
    _np = None

# `--no-numpy` forces the pure-Python path. A fallback nobody can run is a
# fallback nobody has tested — the same lesson the s859 self-test audit
# landed one layer up. Mirrors `scripts/build-proof-atlas.py`.
_FORCE_PURE_PY = "--no-numpy" in sys.argv

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.dirname(SCRIPT_DIR)
SORRY_DB = os.path.join(PROJECT_ROOT, ".sorry-db")
LEAN_DIR = os.path.join(PROJECT_ROOT, "PhysProof")

# ── Bootstrap chain: the self-referential loop ────────────────────────
# Each link maps to the files that must be sorry-free for that link to close.
BOOTSTRAP_CHAIN = [
    {"name": "BF Interpreter", "short": "BF", "files": [
        "Foundations/ItFromBit/Brainfuck.lean", "Foundations/ItFromBit/Interpreter.lean"]},
    {"name": "Turing Complete", "short": "TC", "files": [
        "Foundations/ItFromBit/TuringComplete.lean"]},
    {"name": "Gap Detection", "short": "GAP", "files": [
        "Foundations/ItFromBit/GapDetector.lean", "Foundations/ItFromBit/GapCorrectness.lean"]},
    {"name": "Kolmogorov K(x)", "short": "K(x)", "files": [
        "Foundations/AlgorithmicInfo/KolmogorovComplexity.lean"]},
    {"name": "Solomonoff Prior", "short": "SOL", "files": [
        "Foundations/AlgorithmicInfo/AlgorithmicProbability.lean"]},
    {"name": "Born Rule", "short": "BORN", "files": [
        "Foundations/Probability/BornRuleFromBits.lean"]},
    {"name": "Spectral Theory", "short": "SPEC", "files": [
        "Analysis/UnboundedOperator/SpectralTheorem.lean",
        "Analysis/SpectralTheory/PVMBridge.lean"]},
    {"name": "Stone's Theorem", "short": "STONE", "files": [
        "Analysis/UnboundedOperator/StonesTheorem.lean"]},
    {"name": "Wightman Axioms", "short": "W-AX", "files": [
        "Physics/QFT/Axioms/WightmanAxioms.lean"]},
    {"name": "Free Field", "short": "FREE", "files": [
        "Physics/QFT/FreeField/ScalarField.lean", "Physics/QFT/FreeField/FockSpace.lean"]},
    {"name": "Yang-Mills", "short": "YM", "files": [
        "Targets/YangMillsMassGap.lean"]},
    {"name": "It from Bit", "short": "IfB", "files": [
        "Targets/ItFromBitBridge.lean", "Targets/DigitalPhysicsBootstrap.lean"]},
]


def load_sorry_db():
    """Load sorry-db entries."""
    if not os.path.exists(SORRY_DB):
        return []
    with open(SORRY_DB) as f:
        data = json.load(f)
    if isinstance(data, dict):
        return data.get("sorrys", [])
    return data


def compute_bootstrap(entries):
    """Compute bootstrap chain completion from sorry-db."""
    # Map file paths to sorry counts
    file_sorrys = {}  # file -> {total, done}
    for e in entries:
        fp = e.get("file", "")
        # Normalize: strip leading PhysProof/
        fp = re.sub(r'^PhysProof/', '', fp)
        if fp not in file_sorrys:
            file_sorrys[fp] = {"total": 0, "done": 0}
        file_sorrys[fp]["total"] += 1
        if e.get("status") == "done":
            file_sorrys[fp]["done"] += 1

    links = []
    completed = 0
    for link in BOOTSTRAP_CHAIN:
        total = 0
        done = 0
        for f in link["files"]:
            s = file_sorrys.get(f, {"total": 0, "done": 0})
            total += s["total"]
            done += s["done"]
        ratio = done / total if total > 0 else 0
        status = "complete" if total > 0 and done == total else "partial" if done > 0 else "empty"
        if status == "complete":
            completed += 1
        links.append({
            "name": link["name"],
            "short": link["short"],
            "total": total,
            "done": done,
            "ratio": round(ratio, 3),
            "status": status,
        })
    return {"links": links, "completed": completed, "total": len(BOOTSTRAP_CHAIN)}


def compute_kolmogorov():
    """Compute Kolmogorov density: compressed bytes per theorem for each module."""
    modules = []
    for root, dirs, files in os.walk(LEAN_DIR):
        for fname in files:
            if not fname.endswith(".lean"):
                continue
            fpath = os.path.join(root, fname)
            rel = os.path.relpath(fpath, PROJECT_ROOT)
            with open(fpath, 'rb') as f:
                raw = f.read()
            raw_size = len(raw)
            compressed = gzip.compress(raw, compresslevel=9)
            comp_size = len(compressed)
            # Count theorem/lemma/def declarations
            text = raw.decode('utf-8', errors='replace')
            decls = len(re.findall(r'^(theorem|lemma|def|instance)\s', text, re.MULTILINE))
            if decls == 0:
                continue
            density = round(comp_size / decls, 1)
            mod_name = rel.replace("PhysProof/", "").replace("/", ".").replace(".lean", "")
            modules.append({
                "name": mod_name,
                "raw": raw_size,
                "compressed": comp_size,
                "declarations": decls,
                "density": density,  # compressed bytes per declaration
                "ratio": round(comp_size / raw_size, 3) if raw_size > 0 else 1,
            })
    # Sort by density (most information-dense first = lowest bytes/decl)
    modules.sort(key=lambda m: m["density"])
    avg = round(sum(m["density"] for m in modules) / len(modules), 1) if modules else 0
    total_raw = sum(m["raw"] for m in modules)
    total_comp = sum(m["compressed"] for m in modules)
    return {
        "modules": modules,  # all modules for per-node lookup
        "all_count": len(modules),
        "avg_density": avg,
        "total_raw": total_raw,
        "total_compressed": total_comp,
        "overall_ratio": round(total_comp / total_raw, 3) if total_raw > 0 else 1,
    }


def compute_constructor(entries):
    """Constructor theory view: tasks as possible/impossible."""
    total = len(entries)
    possible = sum(1 for e in entries if e.get("status") == "done")
    impossible = total - possible
    # Compute rate from session history (approximate from entries with session info)
    sessions_with_proofs = set()
    for e in entries:
        if e.get("status") == "done" and e.get("proved_session"):
            sessions_with_proofs.add(e["proved_session"])
    rate = round(possible / len(sessions_with_proofs), 1) if sessions_with_proofs else 0
    return {
        "total_tasks": total,
        "possible": possible,
        "impossible": impossible,
        "conversion_pct": round(possible / total * 100, 1) if total > 0 else 0,
        "rate_per_session": rate,
        "sessions_counted": len(sessions_with_proofs),
    }


def compute_critical_path(entries):
    """Find the longest blocked_by chain (critical path through proof dependency graph)."""
    by_name = {}
    for e in entries:
        name = e.get("name", "")
        if name:
            by_name[name] = e

    # BFS/DFS to find longest chain from any entry following blocked_by
    memo = {}

    def chain_depth(name, visited=None):
        if name in memo:
            return memo[name]
        if visited is None:
            visited = set()
        if name in visited:
            return 0  # cycle
        visited.add(name)
        e = by_name.get(name)
        if not e:
            memo[name] = 0
            return 0
        blockers = e.get("blocked_by", [])
        if not blockers:
            memo[name] = 0
            return 0
        max_d = 0
        for b in blockers:
            d = chain_depth(b, visited.copy()) + 1
            if d > max_d:
                max_d = d
        memo[name] = max_d
        return max_d

    max_depth = 0
    deepest = ""
    for name in by_name:
        d = chain_depth(name)
        if d > max_depth:
            max_depth = d
            deepest = name

    # Reconstruct the chain
    chain = []
    current = deepest
    while current and current in by_name:
        chain.append(current)
        blockers = by_name[current].get("blocked_by", [])
        if not blockers:
            break
        # Follow the deepest blocker
        best = ""
        best_d = -1
        for b in blockers:
            d = memo.get(b, 0)
            if d > best_d:
                best_d = d
                best = b
        if best == current:
            break
        current = best

    return {
        "depth": max_depth,
        "deepest": deepest,
        "chain": chain[:10],  # cap display
    }


def _read_session_count():
    """Authoritative session count. .session-number is the lifecycle-maintained
    source of truth; fall back to counting JOURNAL session files, then 0."""
    sn_path = os.path.join(PROJECT_ROOT, ".session-number")
    try:
        with open(sn_path) as f:
            return int(f.read().strip())
    except (OSError, ValueError):
        pass
    try:
        import glob
        return len(glob.glob(os.path.join(PROJECT_ROOT, "JOURNAL", "session-*.md")))
    except Exception:
        return 0


def compute_energy_estimate(stats):
    """Model energy per published tracked-sorry closure, using the header cohort.

    The session identifier is a workload proxy: its gaps are not measured run
    time. Power and duration are assumptions, not an electrical measurement.
    """
    possible = stats.get("done")
    if not isinstance(possible, int) or isinstance(possible, bool) or possible < 0:
        raise ValueError("Energy estimate requires canonical sorry_db.stats.done")
    session_count = _read_session_count()
    # Cumulative model: total session energy / total proofs == per-session
    # energy / (proofs per session). Both axes are live, so the number tracks
    # throughput as sessions and proofs accrue.
    #   Average watts during a session ≈ 45W, average session ≈ 3 hours.
    est_session_joules = 45 * 3 * 3600  # 486 kJ per session estimate
    proofs_per_session = (possible / session_count) if session_count > 0 else 0.0
    # Landauer minimum: kT ln(2) per bit. At 300K: 2.87e-21 J/bit.
    # Average proof term ≈ 50KB compressed = 400K bits.
    landauer_per_proof = 2.87e-21 * 400000
    est_joules_per_proof = (est_session_joules / proofs_per_session) if proofs_per_session > 0 else 0
    return {
        "est_joules_per_proof": round(est_joules_per_proof),
        "proofs_per_session": round(proofs_per_session, 2),
        "session_count": session_count,                      # provenance for the per-proof figure
        "est_session_joules": est_session_joules,            # 45W * 3h, the per-session budget
        "landauer_per_proof": landauer_per_proof,
        "landauer_ratio": round(est_joules_per_proof / landauer_per_proof, 1) if landauer_per_proof > 0 else 0,
        "landauer_per_proof_sci": f"{landauer_per_proof:.2e}",
        "total_proofs": possible,
        "proof_count_source": "sorry_db.stats.done (published tracked-sorry closures)",
        "session_basis": ".session-number (identifier used as a workload proxy, not journal count)",
        "estimated": True,
    }


def compute_entropy():
    """Compute proof term entropy from .lean file token distribution."""
    from collections import Counter
    all_tokens = Counter()
    per_file_tokens = {}  # file -> Counter
    for root, dirs, files in os.walk(LEAN_DIR):
        for fname in files:
            if not fname.endswith(".lean"):
                continue
            fpath = os.path.join(root, fname)
            rel = os.path.relpath(fpath, PROJECT_ROOT)
            with open(fpath) as f:
                text = f.read()
            tokens = re.findall(r'[a-zA-Z_]\w*|[^\s\w]', text)
            file_counter = Counter(tokens)
            per_file_tokens[rel] = file_counter
            all_tokens.update(tokens)

    total = sum(all_tokens.values())
    if total == 0:
        return {"entropy": 0, "unique_tokens": 0, "total_tokens": 0, "per_node": {}}

    import math
    entropy = 0
    for count in all_tokens.values():
        p = count / total
        if p > 0:
            entropy -= p * math.log2(p)

    # Per-node entropy
    per_node = {}
    for rel, counter in per_file_tokens.items():
        ftotal = sum(counter.values())
        if ftotal < 10:
            continue
        h = 0
        for count in counter.values():
            p = count / ftotal
            if p > 0:
                h -= p * math.log2(p)
        unique = len(counter)
        max_h = math.log2(unique) if unique > 1 else 1
        per_node[rel] = {
            "entropy": round(h, 3),
            "unique": unique,
            "total": ftotal,
            "efficiency": round(h / max_h, 3) if max_h > 0 else 0,
        }

    return {
        "entropy": round(entropy, 3),
        "unique_tokens": len(all_tokens),
        "total_tokens": total,
        "per_node": per_node,
    }


# ── Spectral metrics: λ₂, von Neumann entropy, graph energy ─────────

def _build_adjacency(sorry_db_path):
    """Build adjacency matrix from .sorry-db nodes (blockedBy edges)."""
    if not os.path.exists(sorry_db_path):
        return [], {}, []
    with open(sorry_db_path) as f:
        data = json.load(f)
    nodes = data.get("nodes", [])
    if not nodes:
        return [], {}, []
    # Build ID -> index map
    id_to_idx = {}
    for i, n in enumerate(nodes):
        nid = n.get("id", "")
        if nid:
            id_to_idx[nid] = i
    n = len(nodes)
    # Build adjacency matrix (symmetric: if A blocks B, edge between them)
    adj = [[0] * n for _ in range(n)]
    for i, node in enumerate(nodes):
        for dep in node.get("blockedBy", []):
            j = id_to_idx.get(dep)
            if j is not None and j != i:
                adj[i][j] = 1
                adj[j][i] = 1
        for dep in node.get("blocks", []):
            j = id_to_idx.get(dep)
            if j is not None and j != i:
                adj[i][j] = 1
                adj[j][i] = 1
    return adj, id_to_idx, nodes


# An optimisation with no instrumentation cannot be known to work. Measured
# s860: the cache below had gone SIXTEEN consecutive sessions without a hit —
# 32 entries at 16 distinct matrix dimensions, two per session, node count
# marching 370 -> 397 — because a session that adds a dashboard node changes
# the matrix size, hence the key. It was a write-only cache costing eviction
# bookkeeping and saving nothing, and nothing was counting. These stats are
# printed on every run so the next reader does not have to reconstruct that
# from the cache file's dimension histogram.
_EIG_STATS = {"hits": 0, "misses": 0}

_EIG_CACHE_PATH = os.path.join(
    os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
    ".universe-eig-cache.json")


def _matrix_key(matrix):
    """Content hash of a matrix — the cache key."""
    import hashlib
    h = hashlib.sha256()
    for row in matrix:
        h.update(",".join(repr(v) for v in row).encode())
        h.update(b";")
    return h.hexdigest()


def _eigenvalues_symmetric(matrix):
    """Eigenvalues of a real symmetric matrix, cached on the matrix content.

    s750: the two calls in `compute_spectral` (Laplacian, then adjacency) were
    together ~10 minutes of every `make end` / loop cycle, because the Jacobi
    routine below is pure Python and the node count is now 352 — and the cost
    grows with the project. The eigenvalues are a pure function of the matrix,
    so a content-keyed cache is exact by construction: same matrix in, same
    numbers out, no tolerance argument required.

    The dependency graph changes rarely (only when a node's blocks/blockedBy
    move), so nearly every cycle is a hit. A miss costs exactly what it cost
    before.
    """
    if not matrix:
        return []
    key = _matrix_key(matrix)
    cache = {}
    try:
        with open(_EIG_CACHE_PATH) as f:
            cache = json.load(f)
    except Exception:
        cache = {}
    hit = cache.get(key)
    if hit is not None:
        _EIG_STATS["hits"] += 1
        return hit
    _EIG_STATS["misses"] += 1
    eigs = _eigenvalues_symmetric_uncached(matrix)
    cache[key] = eigs
    if len(cache) > 32:
        cache = dict(list(cache.items())[-32:])
    try:
        tmp = _EIG_CACHE_PATH + ".tmp"
        with open(tmp, "w") as f:
            json.dump(cache, f)
        os.replace(tmp, _EIG_CACHE_PATH)
    except Exception:
        pass
    return eigs


def _eigenvalues_symmetric_uncached(matrix):
    """Eigenvalues of a real symmetric matrix, ascending.

    numpy's LAPACK path when available, the pure-Python Jacobi iteration
    below otherwise (and under `--no-numpy`).

    Measured s860 on the live 397x397 Laplacian: **28 ms** against roughly
    seven minutes per matrix for the Jacobi routine, and `compute_spectral`
    calls this twice. Agreement is not assumed — it was checked against the
    cached Jacobi output for the same matrix: max |difference| over all 397
    eigenvalues 2.9e-13, and both published numbers, the spectral gap
    (0.055105112982) and the von Neumann entropy (7.715200308792), identical
    to twelve decimal places.

    The Jacobi routine stays as the fallback rather than being deleted: it is
    the only path in a numpy-less environment, and `--no-numpy` keeps it
    runnable so it does not rot unexercised.
    """
    if _np is not None and not _FORCE_PURE_PY:
        if not matrix:
            return []
        return sorted(
            float(x) for x in _np.linalg.eigvalsh(
                _np.array(matrix, dtype=float)).tolist())
    return _eigenvalues_symmetric_jacobi(matrix)


def _eigenvalues_symmetric_jacobi(matrix):
    """Compute eigenvalues of a real symmetric matrix. Pure Python Jacobi iteration."""
    import math
    n = len(matrix)
    if n == 0:
        return []
    # Copy
    a = [row[:] for row in matrix]
    max_iter = 100 * n * n
    for _ in range(max_iter):
        # Find largest off-diagonal
        p, q, mx = 0, 1, 0
        for i in range(n):
            for j in range(i + 1, n):
                if abs(a[i][j]) > mx:
                    mx = abs(a[i][j])
                    p, q = i, j
        if mx < 1e-10:
            break
        # Compute rotation
        if abs(a[p][p] - a[q][q]) < 1e-15:
            theta = math.pi / 4
        else:
            theta = 0.5 * math.atan2(2 * a[p][q], a[p][p] - a[q][q])
        c, s = math.cos(theta), math.sin(theta)
        # Apply rotation IN PLACE (s750). A Jacobi rotation in the (p,q)
        # plane touches only rows/columns p and q, so the previous
        # `new_a = [row[:] for row in a]` allocated and copied a whole n x n
        # matrix per rotation for nothing. The old values the update reads are
        # snapshotted instead — that is all the copy was actually providing.
        # Arithmetic is unchanged; the emitted metrics are byte-identical.
        col_p = [a[i][p] for i in range(n)]
        col_q = [a[i][q] for i in range(n)]
        old_pp, old_qq, old_pq = a[p][p], a[q][q], a[p][q]
        for i in range(n):
            if i != p and i != q:
                new_ip = c * col_p[i] + s * col_q[i]
                new_iq = -s * col_p[i] + c * col_q[i]
                a[i][p] = new_ip
                a[p][i] = new_ip
                a[i][q] = new_iq
                a[q][i] = new_iq
        a[p][p] = c * c * old_pp + 2 * s * c * old_pq + s * s * old_qq
        a[q][q] = s * s * old_pp - 2 * s * c * old_pq + c * c * old_qq
        a[p][q] = 0
        a[q][p] = 0
    return sorted(a[i][i] for i in range(n))


def compute_spectral(sorry_db_path):
    """Compute spectral gap λ₂, von Neumann entropy, and graph energy."""
    import math
    adj, id_to_idx, nodes = _build_adjacency(sorry_db_path)
    n = len(adj)
    if n < 3:
        return {"spectral_gap": 0, "von_neumann_entropy": 0, "graph_energy": 0,
                "node_count": n, "edge_count": 0, "eigenvalues": []}

    # Degree matrix and Laplacian L = D - A
    degrees = [sum(adj[i]) for i in range(n)]
    edge_count = sum(degrees) // 2
    laplacian = [[0] * n for _ in range(n)]
    for i in range(n):
        for j in range(n):
            if i == j:
                laplacian[i][j] = degrees[i]
            else:
                laplacian[i][j] = -adj[i][j]

    # Eigenvalues of Laplacian
    eigs = _eigenvalues_symmetric(laplacian)

    # Spectral gap = smallest nonzero eigenvalue
    spectral_gap = 0
    for e in eigs:
        if e > 1e-8:
            spectral_gap = e
            break

    # Von Neumann entropy: ρ = L / tr(L), S = -tr(ρ log ρ)
    tr_l = sum(eigs)
    vn_entropy = 0
    if tr_l > 1e-10:
        for e in eigs:
            p = e / tr_l
            if p > 1e-15:
                vn_entropy -= p * math.log2(p)

    # Graph energy = sum |eigenvalues of adjacency matrix|
    adj_eigs = _eigenvalues_symmetric(adj)
    graph_energy = sum(abs(e) for e in adj_eigs)

    # Max possible von Neumann entropy (complete graph)
    max_vn = math.log2(n) if n > 1 else 1

    # Per-node degree centrality: ε = deg / ⟨deg⟩ (1.0 = average connectivity).
    # This is a degree proxy for each node's share of the graph energy — NOT a
    # true spectral centrality (which would need the Fiedler eigenvector).
    mean_deg = sum(degrees) / n if n > 0 else 1
    per_node_energy = {}
    for i, node in enumerate(nodes):
        nid = node.get("id", "")
        if nid and mean_deg > 0:
            per_node_energy[nid] = round(degrees[i] / mean_deg, 3)

    # Connected-component count (cheap BFS, no eigensolve). Equals the number of
    # zero Laplacian eigenvalues; tells the reader how fragmented the graph is.
    seen = [False] * n
    component_count = 0
    for start in range(n):
        if seen[start]:
            continue
        component_count += 1
        stack = [start]
        seen[start] = True
        while stack:
            v = stack.pop()
            for w in range(n):
                if adj[v][w] and not seen[w]:
                    seen[w] = True
                    stack.append(w)

    # Top hubs by degree — the load-bearing modules / likely articulation points.
    # Surfaced so the modal's "near-star" narrative reads from live data instead
    # of hardcoded module names that would go stale.
    hub_idx = sorted(range(n), key=lambda i: degrees[i], reverse=True)[:6]
    top_hubs = []
    for i in hub_idx:
        node = nodes[i]
        top_hubs.append({
            "id": node.get("id", ""),
            "label": node.get("label", node.get("id", "")),
            "file": re.sub(r'^PhysProof/', '', node.get("file", "")),
            "degree": degrees[i],
            "centrality": round(degrees[i] / mean_deg, 1) if mean_deg > 0 else 0,
        })

    return {
        "spectral_gap": round(spectral_gap, 6),
        "von_neumann_entropy": round(vn_entropy, 3),
        "von_neumann_max": round(max_vn, 3),
        "von_neumann_ratio": round(vn_entropy / max_vn, 3) if max_vn > 0 else 0,
        "graph_energy": round(graph_energy, 2),
        "node_count": n,
        "edge_count": edge_count,
        "mean_degree": round(mean_deg, 2),
        "component_count": component_count,
        "max_degree": max(degrees) if degrees else 0,
        "top_hubs": top_hubs,
        "per_node_energy": per_node_energy,
        # Largest Laplacian eigenvalues, descending (μ_max first). These come
        # from L = D − A (line ~412), NOT the adjacency matrix; graph_energy is
        # the only adjacency-derived scalar in this payload.
        "laplacian_eigs_top": [round(e, 4) for e in reversed(eigs[-5:])],
        "top_eigenvalues": [round(e, 4) for e in reversed(eigs[-5:])],
    }


# ── Quantum Darwinism redundancy ─────────────────────────────────────

def compute_darwinism(sorry_db_path):
    """Compute Darwinian redundancy: how many independent modules witness each node."""
    if not os.path.exists(sorry_db_path):
        return {"per_node": {}, "avg_redundancy": 0, "max_redundancy": 0}
    with open(sorry_db_path) as f:
        data = json.load(f)
    nodes = data.get("nodes", [])
    if not nodes:
        return {"per_node": {}, "avg_redundancy": 0, "max_redundancy": 0}

    # Build forward map: node_id -> set of nodes that directly depend on it
    witnesses = {}
    for n in nodes:
        nid = n.get("id", "")
        if nid:
            witnesses[nid] = set()
    for n in nodes:
        for dep in n.get("blockedBy", []):
            if dep in witnesses:
                witnesses[dep].add(n.get("id", ""))

    # Transitive witnesses: BFS from each node through blocks
    id_to_node = {n.get("id"): n for n in nodes if n.get("id")}
    per_node = {}
    for nid in witnesses:
        # BFS: all nodes transitively downstream
        visited = set()
        queue = list(witnesses.get(nid, []))
        while queue:
            cur = queue.pop(0)
            if cur in visited:
                continue
            visited.add(cur)
            for downstream in witnesses.get(cur, []):
                if downstream not in visited:
                    queue.append(downstream)
        direct = len(witnesses.get(nid, []))
        transitive = len(visited)
        # Redundancy = direct witnesses (independent first-order observers)
        per_node[nid] = {
            "direct": direct,
            "transitive": transitive,
            "redundancy": direct,
        }

    redundancies = [v["redundancy"] for v in per_node.values()]
    avg = round(sum(redundancies) / len(redundancies), 2) if redundancies else 0
    mx = max(redundancies) if redundancies else 0

    # Classify: R >= 5 = "classical", 2-4 = "decoherent", 0-1 = "quantum"
    classical = sum(1 for r in redundancies if r >= 5)
    decoherent = sum(1 for r in redundancies if 2 <= r < 5)
    quantum = sum(1 for r in redundancies if r < 2)

    # Most-classical declarations (highest redundancy). Surfaced so the modal's
    # drilldown — which reads dw.top_classical — actually renders (it never had
    # data to render before).
    ranked = sorted(per_node.items(), key=lambda kv: kv[1]["redundancy"], reverse=True)
    top_classical = []
    for nid, v in ranked[:10]:
        node = id_to_node.get(nid, {})
        top_classical.append({
            "id": nid,
            "file": re.sub(r'^PhysProof/', '', node.get("file", "")),
            "R": v["redundancy"],
            "transitive": v["transitive"],
        })

    return {
        "per_node": per_node,
        "avg_redundancy": avg,
        "max_redundancy": mx,
        "classical_count": classical,
        "decoherent_count": decoherent,
        "quantum_count": quantum,
        "top_classical": top_classical,
    }


# ── Bekenstein ratio per module ──────────────────────────────────────

def compute_bekenstein(sorry_db_path):
    """Bekenstein ratio: information content vs boundary surface per node."""
    import math
    if not os.path.exists(sorry_db_path):
        return {"per_node": {}}
    with open(sorry_db_path) as f:
        data = json.load(f)
    nodes = data.get("nodes", [])
    if not nodes:
        return {"per_node": {}}

    # Count edges (boundary surface) per node
    edge_counts = {}
    for n in nodes:
        nid = n.get("id", "")
        if not nid:
            continue
        incoming = len(n.get("blockedBy", []))
        outgoing = len(n.get("blocks", []))
        edge_counts[nid] = incoming + outgoing

    # Get file sizes for information content
    per_node = {}
    for n in nodes:
        nid = n.get("id", "")
        fpath = n.get("file", "")
        if not nid or not fpath:
            continue
        full_path = os.path.join(PROJECT_ROOT, fpath)
        if not os.path.exists(full_path):
            continue
        raw_size = os.path.getsize(full_path)
        info_bits = raw_size * 8
        boundary = edge_counts.get(nid, 0) + 1  # +1 to avoid div by zero
        # Bekenstein ratio: information / boundary^2 (holographic scaling)
        ratio = info_bits / (boundary * boundary)
        per_node[nid] = {
            "info_bits": info_bits,
            "boundary": boundary - 1,
            "ratio": round(ratio, 2),
        }

    ratios = [v["ratio"] for v in per_node.values()]
    avg = round(sum(ratios) / len(ratios), 2) if ratios else 0
    mx = round(max(ratios), 2) if ratios else 0

    return {
        "per_node": per_node,
        "avg_ratio": avg,
        "max_ratio": mx,
    }


# ── Proof temperature per module ─────────────────────────────────────

def compute_temperature(entries):
    """Proof temperature: rate of sorry elimination per module over recent sessions."""
    # Group proofs by file and session (from attempt_history success entries)
    file_sessions = {}  # file -> {session -> count_proved}
    for e in entries:
        if e.get("status") != "done":
            continue
        fpath = e.get("file", "")
        if not fpath:
            continue
        fpath = re.sub(r'^PhysProof/', '', fpath)
        # Find the success session from attempt_history
        session = None
        for h in e.get("attempt_history", []):
            if isinstance(h, dict) and h.get("result") == "success":
                session = h.get("session")
                break
        if not session:
            continue
        if fpath not in file_sessions:
            file_sessions[fpath] = {}
        file_sessions[fpath][session] = file_sessions[fpath].get(session, 0) + 1

    per_node = {}
    all_sessions = set()
    for fs in file_sessions.values():
        all_sessions.update(fs.keys())
    if not all_sessions:
        return {"per_node": {}, "global_temp": 0}

    max_session = max(all_sessions)
    recent_window = 20  # last 20 sessions

    for fpath, sessions in file_sessions.items():
        recent = sum(v for s, v in sessions.items() if s > max_session - recent_window)
        total = sum(sessions.values())
        temp = round(recent / recent_window, 3)  # proofs per session in window
        per_node[fpath] = {
            "temperature": temp,
            "recent_proofs": recent,
            "total_proofs": total,
            "peak_session": max(sessions, key=sessions.get),
        }

    temps = [v["temperature"] for v in per_node.values() if v["temperature"] > 0]
    global_temp = round(sum(temps) / len(temps), 3) if temps else 0
    hottest = max(per_node, key=lambda k: per_node[k]["temperature"]) if per_node else ""
    hot_count = sum(1 for v in per_node.values() if v["temperature"] > 0)
    cold_count = sum(1 for v in per_node.values() if v["temperature"] == 0)

    return {
        "per_node": per_node,
        "global_temp": global_temp,
        "hottest": hottest,
        "hot_count": hot_count,
        "cold_count": cold_count,
    }


def push_to_dashboard(metrics):
    """Push metrics to dashboard KV via API."""
    env_path = os.path.join(PROJECT_ROOT, ".env")
    dash_url = os.environ.get("PHYSPROOF_DASH_URL", "")
    sync_key = os.environ.get("PHYSPROOF_SYNC_KEY", "")
    if not dash_url and os.path.exists(env_path):
        for line in open(env_path):
            line = line.strip()
            if line.startswith("PHYSPROOF_DASH_URL="):
                dash_url = line.split("=", 1)[1]
            elif line.startswith("PHYSPROOF_SYNC_KEY="):
                sync_key = line.split("=", 1)[1]
    if not dash_url or not sync_key:
        print("No dashboard credentials found", file=sys.stderr)
        return False

    data = json.dumps(metrics, separators=(",", ":"))
    try:
        r = subprocess.run(
            ["curl", "-s"] + [
                "-X", "POST", f"{dash_url}/api/universe-metrics",
                "-H", "Content-Type: application/json",
                "-H", f"X-Sync-Key: {sync_key}",
                "-d", "@-",
                "--max-time", "10",
            ],
            input=data, timeout=15, capture_output=True, text=True,
        )
        if r.returncode == 0:
            print(f"Pushed universe metrics to dashboard ({len(data)} bytes)", file=sys.stderr)
            return True
        else:
            print(f"Push failed: {r.stderr}", file=sys.stderr)
    except Exception as e:
        print(f"Push error: {e}", file=sys.stderr)
    return False


def _git(*args):
    try:
        r = subprocess.run(["git", "-C", PROJECT_ROOT, *args], capture_output=True,
                           text=True, timeout=30)
    except (OSError, subprocess.SubprocessError):
        return None
    return r.stdout.strip() if r.returncode == 0 else None


def compute_provenance():
    """What these numbers were measured from (s920 R6).

    source_revision: full HEAD; physproof_tree: `git rev-parse HEAD:PhysProof`;
    tree_dirty: `git status --porcelain -- PhysProof` is non-empty (the
    working tree, not HEAD, is what was measured); deflate: the zlib runtime
    behind gzip.compress, because K/decl differs between zlib-ng and classic
    zlib for the same tree (795.1 vs 793.9, s920 verify-physics-signature);
    seat: the hostname. A field git cannot answer is null, never guessed.
    """
    import socket
    import zlib
    status = _git("status", "--porcelain", "--", "PhysProof")
    return {
        "source_revision": _git("rev-parse", "HEAD"),
        "physproof_tree": _git("rev-parse", "HEAD:PhysProof"),
        "tree_dirty": None if status is None else bool(status),
        "deflate": getattr(zlib, "ZLIB_RUNTIME_VERSION", None) or zlib.ZLIB_VERSION,
        "seat": socket.gethostname(),
    }


def main():
    import datetime
    entries = load_sorry_db()

    print("Computing universe metrics...", file=sys.stderr)

    bootstrap = compute_bootstrap(entries)
    kolmogorov = compute_kolmogorov()
    constructor = compute_constructor(entries)
    critical = compute_critical_path(entries)
    with open(SORRY_DB) as fh:
        energy = compute_energy_estimate(json.load(fh).get("stats", {}))
    entropy = compute_entropy()
    spectral = compute_spectral(SORRY_DB)
    darwinism = compute_darwinism(SORRY_DB)
    bekenstein = compute_bekenstein(SORRY_DB)
    temperature = compute_temperature(entries)

    print(f"  Spectral gap λ₂ = {spectral['spectral_gap']}", file=sys.stderr)
    print(f"  Von Neumann entropy = {spectral['von_neumann_entropy']} bits", file=sys.stderr)
    print(f"  Graph energy = {spectral['graph_energy']}", file=sys.stderr)
    print(f"  Darwinian redundancy avg = {darwinism['avg_redundancy']}", file=sys.stderr)
    print(f"  Bekenstein avg ratio = {bekenstein['avg_ratio']}", file=sys.stderr)
    _eng = ("pure-python jacobi" if (_np is None or _FORCE_PURE_PY)
            else "numpy eigvalsh")
    print(f"  eigensolver = {_eng} · cache "
          f"{_EIG_STATS['hits']} hit / {_EIG_STATS['misses']} miss",
          file=sys.stderr)

    metrics = {
        # UTC, offset-aware (s920 R6): a naive local stamp read as UTC by the
        # client skewed the modal's age by the seat's UTC offset.
        "computed_at": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        "provenance": compute_provenance(),
        "bootstrap": bootstrap,
        "kolmogorov": kolmogorov,
        "constructor": constructor,
        "critical_path": critical,
        "energy": energy,
        "entropy": entropy,
        "spectral": spectral,
        "darwinism": darwinism,
        "bekenstein": bekenstein,
        "temperature": temperature,
    }

    if "--local" in sys.argv:
        print(json.dumps(metrics, indent=2))
    else:
        print(json.dumps(metrics, indent=2))
        push_to_dashboard(metrics)


if __name__ == "__main__":
    main()
