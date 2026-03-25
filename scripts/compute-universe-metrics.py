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


def compute_energy_estimate(entries):
    """Estimate energy metrics from known session data."""
    # We can't read live RAPL here, but we can estimate from session count
    # The dashboard will compute live energy from sysmetrics samples
    possible = sum(1 for e in entries if e.get("status") == "done")
    # Average watts during a session ≈ 45W, average session ≈ 3 hours
    est_session_joules = 45 * 3 * 3600  # 486 kJ per session estimate
    # Landauer minimum: kT ln(2) per bit. At 300K: 2.87e-21 J/bit
    # Average proof term ≈ 50KB compressed = 400K bits
    landauer_per_proof = 2.87e-21 * 400000
    est_joules_per_proof = est_session_joules / 3.7 if possible > 0 else 0  # ~3.7 proofs/session avg
    return {
        "est_joules_per_proof": round(est_joules_per_proof),
        "landauer_per_proof": landauer_per_proof,
        "landauer_ratio": round(est_joules_per_proof / landauer_per_proof, 1) if landauer_per_proof > 0 else 0,
        "landauer_per_proof_sci": f"{landauer_per_proof:.2e}",
        "total_proofs": possible,
    }


def compute_entropy():
    """Compute proof term entropy from .lean file token distribution."""
    from collections import Counter
    all_tokens = Counter()
    for root, dirs, files in os.walk(LEAN_DIR):
        for fname in files:
            if not fname.endswith(".lean"):
                continue
            fpath = os.path.join(root, fname)
            with open(fpath) as f:
                text = f.read()
            # Tokenize on whitespace and punctuation
            tokens = re.findall(r'[a-zA-Z_]\w*|[^\s\w]', text)
            all_tokens.update(tokens)

    total = sum(all_tokens.values())
    if total == 0:
        return {"entropy": 0, "unique_tokens": 0, "total_tokens": 0}

    import math
    entropy = 0
    for count in all_tokens.values():
        p = count / total
        if p > 0:
            entropy -= p * math.log2(p)

    return {
        "entropy": round(entropy, 3),
        "unique_tokens": len(all_tokens),
        "total_tokens": total,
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

    host = dash_url.replace("https://", "").split("/")[0]
    resolve_opt = []
    try:
        ip = subprocess.check_output(
            ["dig", "+short", host, "@1.1.1.1"],
            timeout=3, text=True, stderr=subprocess.DEVNULL
        ).strip().split("\n")[0]
        if ip:
            resolve_opt = ["--resolve", f"{host}:443:{ip}"]
    except Exception:
        pass

    data = json.dumps(metrics, separators=(",", ":"))
    try:
        r = subprocess.run(
            ["curl", "-s"] + resolve_opt + [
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


def main():
    import datetime
    entries = load_sorry_db()

    print("Computing universe metrics...", file=sys.stderr)

    bootstrap = compute_bootstrap(entries)
    kolmogorov = compute_kolmogorov()
    constructor = compute_constructor(entries)
    critical = compute_critical_path(entries)
    energy = compute_energy_estimate(entries)
    entropy = compute_entropy()

    metrics = {
        "computed_at": datetime.datetime.now().isoformat(),
        "bootstrap": bootstrap,
        "kolmogorov": kolmogorov,
        "constructor": constructor,
        "critical_path": critical,
        "energy": energy,
        "entropy": entropy,
    }

    if "--local" in sys.argv:
        print(json.dumps(metrics, indent=2))
    else:
        print(json.dumps(metrics, indent=2))
        push_to_dashboard(metrics)


if __name__ == "__main__":
    main()
