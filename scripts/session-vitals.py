#!/usr/bin/env python3
"""Collect session metrics and output JSON.

Usage: python3 scripts/session-vitals.py
"""

import json
import re
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _session_clock import read_clock

PROJECT_ROOT = Path(__file__).resolve().parent.parent
SORRY_DB = PROJECT_ROOT / ".sorry-db"
CONTAGION_DB = PROJECT_ROOT / ".contagion-db"
ACTIVITY_LOG = PROJECT_ROOT / "JOURNAL" / "activity.log"
JOURNAL_DIR = PROJECT_ROOT / "JOURNAL"
BUILD_TRACE = PROJECT_ROOT / ".lake" / "build" / "lib" / "lean" / "PhysProof.trace"
BUILD_STATUS_FILE = PROJECT_ROOT / ".build-status"


def get_sorry_counts():
    """Read .sorry-db and return (source-backed open work, done) counts."""
    if not SORRY_DB.is_file():
        return 0, 0
    try:
        with open(SORRY_DB) as f:
            db = json.load(f)
        stats = db.get("stats", {})
        # total already excludes permanent admissions, but includes orphan DB rows.
        total_open = max(0, stats.get("total", 0) - stats.get("orphaned", 0))
        done = stats.get("done", 0)
        return total_open, done
    except Exception:
        return 0, 0


def _load_build_status_module():
    """Load scripts/_build_status.py by path (works from tests/ and scripts/)."""
    import importlib.util
    path = Path(__file__).resolve().parent / '_build_status.py'
    spec = importlib.util.spec_from_file_location('_physproof_build_status', path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


_BUILD_STATUS = _load_build_status_module()


def get_build_status():
    """Report verified whole-tree evidence, never infer success from a trace.

    The derivation lives in scripts/_build_status.py (s920 design R12) so the
    dashboard's build pill (push-dashboard.sh) and these vitals agree. The
    wrapper removes its exit sidecar when starting and refreshes the clean
    stamp only after a successful full build. A targeted success cannot renew
    that certificate; a newer failure or incomplete attempt overrides it; a
    build input edited after a failure turns that failure into 'unknown'.
    """
    return _BUILD_STATUS.get_build_status(PROJECT_ROOT, now=time.time())


def get_contagion_count():
    """Read .contagion-db and count sorry definition entries."""
    if not CONTAGION_DB.is_file():
        return 0
    try:
        with open(CONTAGION_DB) as f:
            db = json.load(f)
        return db.get("stats", {}).get("sorry_definitions", 0)
    except Exception:
        return 0


def get_sorry_trajectory():
    """Extract open sorry counts from the last 10 session journals."""
    journal_files = sorted(JOURNAL_DIR.glob("session-*.md"),
                           key=lambda p: _session_num(p.name))
    # Take last 10
    journal_files = journal_files[-10:]
    trajectory = []
    for jf in journal_files:
        try:
            content = jf.read_text()
        except Exception:
            continue
        # Try patterns: "NNN open" (most common), "Open: NNN", "Scanner: NNN open"
        matches = re.findall(r'(\d+)\s+open', content)
        if matches:
            # Take the last occurrence (usually the final count)
            trajectory.append(int(matches[-1]))
        else:
            # Try "Open: NNN"
            m = re.search(r'Open:\s*(\d+)', content, re.IGNORECASE)
            if m:
                trajectory.append(int(m.group(1)))
    return trajectory


def _session_num(filename):
    """Extract session number from filename like session-118.md."""
    m = re.search(r'session-(\d+)', filename)
    return int(m.group(1)) if m else 0


def collect_vitals(*, now=None, selected=None):
    clock = read_clock(PROJECT_ROOT, selected=selected, now=now)
    elapsed = clock['session_elapsed_min']
    proofs = clock['session_proofs']
    velocity = round(proofs / (elapsed / 60), 1) if proofs is not None and elapsed else None
    sorrys_open, sorrys_done = get_sorry_counts()
    build_status, build_age = get_build_status()
    # A project session is not a Claude conversation. No available harness
    # binding establishes which transcript or agents belong to this session.
    result = {
        "schema_version": 2,
        **clock,
        "active_agents": None,
        "total_agents": None,
        "tokens_per_proof": None,
        "proof_velocity_h": velocity,
        "max_agent_ctx_pct": None,
        "max_agent_name": None,
        "compressions": None,
        "harness_metrics_status": "unverified",
        "harness_metrics_reason": "No session-bound harness metrics source",
        "sorrys_open": sorrys_open,
        "sorrys_done": sorrys_done,
        "build_status": build_status,
        "build_age_s": build_age,
        "contagion_count": get_contagion_count(),
        "sorry_trajectory": get_sorry_trajectory(),
    }
    return result


def main():
    json.dump(collect_vitals(), sys.stdout, indent=2)
    print()


if __name__ == "__main__":
    main()
