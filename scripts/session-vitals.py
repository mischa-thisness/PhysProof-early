#!/usr/bin/env python3
"""Collect session metrics and output JSON.

Usage: python3 scripts/session-vitals.py
"""

import json
import os
import re
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
CLAUDE_PROJECT_DIR = Path.home() / ".claude" / "projects" / (
    "-" + str(PROJECT_ROOT).replace("/", "-").lstrip("-")
)
SORRY_DB = PROJECT_ROOT / ".sorry-db"
CONTAGION_DB = PROJECT_ROOT / ".contagion-db"
ACTIVITY_LOG = PROJECT_ROOT / "JOURNAL" / "activity.log"
JOURNAL_DIR = PROJECT_ROOT / "JOURNAL"
BUILD_TRACE = PROJECT_ROOT / ".lake" / "build" / "lib" / "lean" / "PhysProof.trace"
BUILD_STATUS_FILE = PROJECT_ROOT / ".build-status"
CONTEXT_LIMIT = 1_000_000


def find_current_session():
    """Find the most recently modified .jsonl in the Claude project dir."""
    if not CLAUDE_PROJECT_DIR.is_dir():
        return None, None
    jsonls = list(CLAUDE_PROJECT_DIR.glob("*.jsonl"))
    if not jsonls:
        return None, None
    newest = max(jsonls, key=lambda p: p.stat().st_mtime)
    session_id = newest.stem
    return session_id, newest


def count_agents(session_id):
    """Count active (modified <30min) and total sub-agents for a session."""
    if not session_id:
        return 0, 0
    subagent_dir = CLAUDE_PROJECT_DIR / session_id / "subagents"
    if not subagent_dir.is_dir():
        return 0, 0
    now = time.time()
    agent_jsonls = list(subagent_dir.glob("agent-*.jsonl"))
    total = len(agent_jsonls)
    active = sum(1 for f in agent_jsonls if (now - f.stat().st_mtime) < 1800)
    return active, total


def count_session_proofs():
    """Count proved events since last session_start in activity.log."""
    if not ACTIVITY_LOG.is_file():
        return 0
    try:
        lines = ACTIVITY_LOG.read_text().splitlines()
    except Exception:
        return 0
    # Find the last session_start, then count proved events after it
    last_start_idx = -1
    for i, line in enumerate(lines):
        if "session_start" in line:
            last_start_idx = i
    if last_start_idx < 0:
        return 0
    count = 0
    for line in lines[last_start_idx + 1:]:
        # Format: [HH:MM:SS] proved | target | message
        if re.match(r'\[[\d:]+\]\s+proved\s+\|', line):
            count += 1
    return count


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


def get_build_status():
    """Report verified whole-tree evidence, never infer success from a trace.

    The wrapper removes its exit sidecar when starting and refreshes the clean
    stamp only after a successful full build. A targeted success cannot renew
    that certificate; a newer failure or incomplete attempt overrides it.
    """
    try:
        stamp = PROJECT_ROOT / '.build-clean-stamp'
        verified = stamp.stat().st_mtime if stamp.is_file() else None
        log = PROJECT_ROOT / '.last-build-output'
        target = PROJECT_ROOT / '.last-build-output.target'
        result = PROJECT_ROOT / '.last-build-output.exit'
        attempts = [p.stat().st_mtime for p in (log, target, result) if p.is_file()]
        latest = max(attempts, default=0)
        age = max(0, int(time.time() - latest)) if latest else 0
        if attempts:
            if not result.is_file():
                return 'unknown', age  # running or interrupted: not a success
            completed = result.stat().st_mtime
            code = result.read_text().strip()
            if completed < latest or not re.fullmatch(r'[0-9]+', code) or int(code) > 255:
                return 'unknown', age
            if int(code) != 0 and (verified is None or completed >= verified):
                return 'broken', max(0, int(time.time() - completed))
        if verified is None:
            return 'unknown', age
        age = max(0, int(time.time() - verified))
        required = [PROJECT_ROOT / name for name in
                    ('PhysProof.lean', 'lake-manifest.json', 'lean-toolchain')]
        if (not (PROJECT_ROOT / 'PhysProof').is_dir()
                or not all(p.is_file() for p in required)
                or not any((PROJECT_ROOT / name).is_file() for name in
                           ('lakefile.lean', 'lakefile.toml'))):
            return 'unknown', age
        sources = list((PROJECT_ROOT / 'PhysProof').rglob('*.lean'))
        sources += [PROJECT_ROOT / name for name in
                    ('PhysProof.lean', 'lakefile.lean', 'lakefile.toml',
                     'lake-manifest.json', 'lean-toolchain')]
        if any(p.is_file() and p.stat().st_mtime > verified for p in sources):
            return 'unknown', age
        return 'clean', age
    except (OSError, ValueError):
        return 'unknown', 0


def sum_output_tokens(session_id, main_jsonl):
    """Sum output_tokens from main + subagent JSONLs for the session."""
    total = 0
    files_to_scan = []
    if main_jsonl and main_jsonl.is_file():
        files_to_scan.append(main_jsonl)
    if session_id:
        subagent_dir = CLAUDE_PROJECT_DIR / session_id / "subagents"
        if subagent_dir.is_dir():
            files_to_scan.extend(subagent_dir.glob("agent-*.jsonl"))
    for fpath in files_to_scan:
        try:
            with open(fpath) as f:
                for line in f:
                    try:
                        obj = json.loads(line)
                        if obj.get("type") == "assistant" and "message" in obj:
                            usage = obj["message"].get("usage", {})
                            total += usage.get("output_tokens", 0)
                    except (json.JSONDecodeError, KeyError):
                        continue
        except Exception:
            continue
    return total


def find_max_agent_context(session_id):
    """Find sub-agent with highest context usage from last assistant message."""
    if not session_id:
        return 0, ""
    subagent_dir = CLAUDE_PROJECT_DIR / session_id / "subagents"
    if not subagent_dir.is_dir():
        return 0, ""
    max_ctx = 0
    max_name = ""
    for fpath in subagent_dir.glob("agent-*.jsonl"):
        last_usage = None
        try:
            with open(fpath) as f:
                for line in f:
                    try:
                        obj = json.loads(line)
                        if obj.get("type") == "assistant" and "message" in obj:
                            usage = obj["message"].get("usage", {})
                            last_usage = usage
                    except (json.JSONDecodeError, KeyError):
                        continue
        except Exception:
            continue
        if last_usage:
            ctx = (last_usage.get("input_tokens", 0)
                   + last_usage.get("cache_read_input_tokens", 0)
                   + last_usage.get("cache_creation_input_tokens", 0))
            if ctx > max_ctx:
                max_ctx = ctx
                # Extract short ID from agent-aXXXXXXXXX.jsonl
                short = fpath.stem.replace("agent-", "")
                if len(short) > 12:
                    short = short[:12]
                max_name = short
    pct = int(100 * max_ctx / CONTEXT_LIMIT) if CONTEXT_LIMIT > 0 else 0
    return pct, max_name


def count_compressions(session_id, main_jsonl):
    """Count context size decreases between consecutive assistant messages."""
    files_to_scan = []
    if main_jsonl and main_jsonl.is_file():
        files_to_scan.append(main_jsonl)
    if session_id:
        subagent_dir = CLAUDE_PROJECT_DIR / session_id / "subagents"
        if subagent_dir.is_dir():
            files_to_scan.extend(subagent_dir.glob("agent-*.jsonl"))
    total_compressions = 0
    for fpath in files_to_scan:
        prev_ctx = None
        try:
            with open(fpath) as f:
                for line in f:
                    try:
                        obj = json.loads(line)
                        if obj.get("type") == "assistant" and "message" in obj:
                            usage = obj["message"].get("usage", {})
                            ctx = (usage.get("input_tokens", 0)
                                   + usage.get("cache_read_input_tokens", 0)
                                   + usage.get("cache_creation_input_tokens", 0))
                            if prev_ctx is not None and ctx < prev_ctx:
                                total_compressions += 1
                            prev_ctx = ctx
                    except (json.JSONDecodeError, KeyError):
                        continue
        except Exception:
            continue
    return total_compressions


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


def get_session_elapsed_min(main_jsonl):
    """Get elapsed minutes since the main JSONL was created."""
    if not main_jsonl or not main_jsonl.is_file():
        return 0
    try:
        # Use file creation time (birth) if available, else mtime of first entry
        # On Linux, st_ctime is metadata change time, not creation.
        # Parse first timestamp from JSONL instead.
        with open(main_jsonl) as f:
            for line in f:
                try:
                    obj = json.loads(line)
                    ts = obj.get("timestamp")
                    if ts:
                        # Parse ISO timestamp
                        dt = datetime.fromisoformat(ts.replace("Z", "+00:00"))
                        elapsed = datetime.now(timezone.utc) - dt
                        return max(0, int(elapsed.total_seconds() / 60))
                except (json.JSONDecodeError, KeyError, ValueError):
                    continue
    except Exception:
        pass
    # Fallback: use file stat
    try:
        age = time.time() - main_jsonl.stat().st_mtime
        # mtime is last write, not creation, so this overestimates freshness
        # but it's the best fallback
        return max(0, int(age / 60))
    except Exception:
        return 0


def main():
    session_id, main_jsonl = find_current_session()

    active_agents, total_agents = count_agents(session_id)
    session_proofs = count_session_proofs()
    sorrys_open, sorrys_done = get_sorry_counts()
    build_status, build_age = get_build_status()
    output_tokens = sum_output_tokens(session_id, main_jsonl)
    tokens_per_proof = int(output_tokens / session_proofs) if session_proofs > 0 else 0
    session_elapsed_min = get_session_elapsed_min(main_jsonl)
    session_elapsed_h = session_elapsed_min / 60.0 if session_elapsed_min > 0 else 0
    proof_velocity = round(session_proofs / session_elapsed_h, 1) if session_elapsed_h > 0 else 0
    max_ctx_pct, max_ctx_name = find_max_agent_context(session_id)
    compressions = count_compressions(session_id, main_jsonl)
    contagion_count = get_contagion_count()
    sorry_trajectory = get_sorry_trajectory()

    result = {
        "active_agents": active_agents,
        "total_agents": total_agents,
        "session_proofs": session_proofs,
        "sorrys_open": sorrys_open,
        "sorrys_done": sorrys_done,
        "build_status": build_status,
        "build_age_s": build_age,
        "tokens_per_proof": tokens_per_proof,
        "proof_velocity_h": proof_velocity,
        "max_agent_ctx_pct": max_ctx_pct,
        "max_agent_name": max_ctx_name,
        "compressions": compressions,
        "contagion_count": contagion_count,
        "sorry_trajectory": sorry_trajectory,
        "session_elapsed_min": session_elapsed_min,
        "ts": datetime.now().strftime("%Y-%m-%dT%H:%M:%S"),
    }

    json.dump(result, sys.stdout, indent=2)
    print()  # trailing newline


if __name__ == "__main__":
    main()
