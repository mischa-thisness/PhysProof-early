#!/usr/bin/env python3
"""Mirror an already-reserved canonical counter, never allocate a session.

Reads canonical shared state and public GET endpoints. Writes only this owned
worktree's counter and evidence. No lifecycle/emitter or generated-report tool
is called. Re-running records a fresh observation and requires fresh review.
"""
import datetime
import hashlib
import json
from pathlib import Path
import re
import subprocess
import urllib.request

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
CANONICAL = Path("/home/mischa/projects/PhysProof")
URL = "https://physproof.thisness.us/api/state?include=sessions,events"


def sha(data):
    return hashlib.sha256(data).hexdigest()


def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()


def observation(path):
    first = path.stat()
    data = path.read_bytes()
    second = path.stat()
    assert (first.st_size, first.st_mtime_ns, first.st_ino) == (
        second.st_size, second.st_mtime_ns, second.st_ino)
    return data, {"path": str(path), "observed_utc": now(), "sha256": sha(data),
                  "bytes": len(data), "mtime_ns": first.st_mtime_ns,
                  "text": data.decode(), "stable_read": True}


before, source = observation(CANONICAL / ".session-number")
assert re.fullmatch(rb"[0-9]+\n?", before)
active = int(before.strip())
registry_raw = subprocess.check_output(["python3", "scripts/coordination.py", "status"], cwd=ROOT)
registry = json.loads(registry_raw)
rows = registry["tasks"]
rows = list(rows.values()) if isinstance(rows, dict) else rows
claims = [r for r in rows if r.get("state") != "released"
          and str(r.get("session_id")) == str(active)]
assert claims, "No registry corroboration of the already-reserved session; review before copying"
journals = sorted((int(m.group(1)), p) for p in (CANONICAL / "JOURNAL").glob("session-*.md")
                  if (m := re.fullmatch(r"session-(\d+)\.md", p.name)))
number, journal_path = journals[-1]
journal_bytes, journal = observation(journal_path)
journal.pop("text")
journal["number"] = number

# Observe public project state without publishing or claiming render fidelity.
request = urllib.request.Request(URL, headers={"User-Agent": "PhysProof-runtime-observation/1"})
with urllib.request.urlopen(request, timeout=30) as response:
    body = response.read()
    response_headers = {k: response.headers.get(k) for k in ("Date", "ETag", "Content-Type")}
    status = response.status
public = json.loads(body)
scratch = HERE / "scratch"
scratch.mkdir(exist_ok=True)
(scratch / "public-state.json").write_bytes(body)

after, source_after = observation(CANONICAL / ".session-number")
assert after == before and source_after["mtime_ns"] == source["mtime_ns"], (
    "Canonical counter changed during observation; do not mirror an inconsistent snapshot")
old = (ROOT / ".session-number").read_bytes()
(ROOT / ".session-number").write_bytes(before)
assert (ROOT / ".session-number").read_bytes() == before
state = public.get("state", {})
session_ids = [str(s.get("id")) for s in public.get("sessions", [])]
start_events = [{k: e[k] for k in ("type", "session_id", "timestamp", "event_id",
                                  "git_hash", "attribution") if k in e}
                for e in public.get("events", []) if e.get("type") == "session_start"]
public_summary = {"top_level_keys": list(public), "state_keys": list(state),
                  "state_sorry_db_session": state.get("sorry_db", {}).get("session"),
                  "state_git_hash": state.get("git_hash"),
                  "state_synced_at": state.get("synced_at"),
                  "existing_session_ids": session_ids,
                  "session_start_events": start_events}
result = {"recorded_utc": now(), "base": "cd9f673ae089ff001c0457acfecdafbd165461af",
          "task": "axiom-release-runtime-observation-2026-10-22", "assigned_session": None,
          "canonical_counter": source, "canonical_counter_after": source_after,
          "mirrored_counter": {"text": before.decode(), "sha256": sha(before),
                               "previous_worker_text": old.decode()},
          "latest_existing_journal": journal,
          "active_and_completed_are_distinct": active != number,
          "registry_observed_utc": now(), "registry_sha256": sha(registry_raw),
          "matching_session_claims": claims,
          "public_project_state": {"url": URL, "http_status": status, "headers": response_headers,
                                   "body_sha256": sha(body), "body_bytes": len(body),
                                   "observation": public_summary},
          "canonical_writes": False, "session_reserved_or_incremented": False,
          "note": "Counter is an observation of another seat's existing reservation, not worker attribution or completed-session evidence."}
(HERE / "observation.json").write_text(json.dumps(result, indent=2) + "\n")
print(json.dumps({"counter": active, "latest_journal": number,
                  "canonical_sha256": source["sha256"], "registry_claims": len(claims),
                  "public_keys": list(public), "state_sorry_db_session": public_summary["state_sorry_db_session"]}, indent=2))
