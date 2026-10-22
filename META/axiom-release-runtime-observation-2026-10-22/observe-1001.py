#!/usr/bin/env python3
"""Append a create-only runtime observation; preserve the submitted 1000 capsule."""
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
OUT = HERE / "observations/2026-10-22-session-1001"
PREDECESSOR = "996648077774cde6704b5f551259c295a0d5d54e"
URL = "https://physproof.thisness.us/api/state?include=sessions,events"


def sha(data):
    return hashlib.sha256(data).hexdigest()


def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()


def git(*args, root=ROOT):
    return subprocess.check_output(["git", *args], cwd=root)


def observe(path):
    first = path.stat()
    raw = path.read_bytes()
    last = path.stat()
    assert (first.st_size, first.st_mtime_ns, first.st_ino) == (
        last.st_size, last.st_mtime_ns, last.st_ino)
    return raw, {"path": str(path), "observed_utc": now(), "sha256": sha(raw),
                 "bytes": len(raw), "mtime_ns": first.st_mtime_ns, "stable_read": True}


def latest_journal(root):
    candidates = sorted((int(m.group(1)), p) for p in (root / "JOURNAL").glob("session-*.md")
                        if (m := re.fullmatch(r"session-(\d+)\.md", p.name)))
    number, path = candidates[-1]
    _, obs = observe(path)
    return {"number": number, **obs}


assert not OUT.exists(), "Historical capsules are immutable; choose a new observation path."
historical = {}
for name in git("ls-tree", "-r", "--name-only", PREDECESSOR, "--", str(HERE.relative_to(ROOT))).decode().splitlines():
    expected = git("show", PREDECESSOR + ":" + name)
    assert (ROOT / name).read_bytes() == expected
    historical[name] = sha(expected)
raw, counter = observe(CANONICAL / ".session-number")
assert re.fullmatch(rb"[0-9]+\n?", raw)
assert int(raw.strip()) == 1001, "Canonical advanced; create a fresh correctly named observation."
counter["text"] = raw.decode()
registry_raw = subprocess.check_output(["python3", "scripts/coordination.py", "status"], cwd=ROOT)
rows = json.loads(registry_raw)["tasks"]
rows = list(rows.values()) if isinstance(rows, dict) else rows
claims = [r for r in rows if r.get("state") != "released" and str(r.get("session_id")) == "1001"]
previous_claims = [r for r in rows if str(r.get("session_id")) == "1000"]
canonical_journal, worker_journal = latest_journal(CANONICAL), latest_journal(ROOT)
request = urllib.request.Request(URL, headers={"User-Agent": "PhysProof-runtime-observation/1"})
with urllib.request.urlopen(request, timeout=30) as response:
    body = response.read()
    headers = {k: response.headers.get(k) for k in ("Date", "ETag", "Content-Type")}
    status = response.status
public = json.loads(body)
state = public.get("state", {})
summary = {"state_sorry_db_session": state.get("sorry_db", {}).get("session"),
           "state_git_hash": state.get("git_hash"), "state_synced_at": state.get("synced_at"),
           "existing_session_ids": [str(s.get("id")) for s in public.get("sessions", [])],
           "session_start_events": [{k: e[k] for k in ("type", "session_id", "timestamp", "event_id", "git_hash", "attribution") if k in e}
                                    for e in public.get("events", []) if e.get("type") == "session_start"]}
final_raw, final_counter = observe(CANONICAL / ".session-number")
assert final_raw == raw and final_counter["mtime_ns"] == counter["mtime_ns"]
old = (ROOT / ".session-number").read_bytes()
assert old == b"1000\n", "Unexpected predecessor counter; review before writing."
OUT.mkdir(parents=True)
(OUT / "scratch").mkdir()
(OUT / "scratch/public-state.json").write_bytes(body)
(ROOT / ".session-number").write_bytes(raw)
assert (ROOT / ".session-number").read_bytes() == raw
for name, digest in historical.items():
    assert sha((ROOT / name).read_bytes()) == digest
receipt = {"recorded_utc": now(), "predecessor": PREDECESSOR, "assigned_session": None,
           "canonical_counter": counter, "canonical_counter_after": final_counter,
           "canonical_head": git("rev-parse", "HEAD", root=CANONICAL).decode().strip(),
           "origin_main": git("rev-parse", "origin/main").decode().strip(),
           "mirrored_counter": {"previous_text": old.decode(), "text": raw.decode(), "sha256": sha(raw)},
           "canonical_latest_journal": canonical_journal, "worker_latest_journal": worker_journal,
           "session_1001_nonreleased_claims": claims, "session_1000_claims": previous_claims,
           "registry_sha256": sha(registry_raw),
           "ownership_limit": "No session-1001 claim is invented. Empty matching claims means assignment not corroborated by registry at this observation.",
           "public_project_state": {"url": URL, "status": status, "headers": headers,
                                    "body_bytes": len(body), "body_sha256": sha(body), "observation": summary},
           "historical_1000_evidence_preserved": historical,
           "canonical_writes": False, "session_reserved_or_incremented": False,
           "note": "This mirrors already-reserved shared state; it does not copy Gemini's code/journal, assign this worker a session, or claim completion/publication."}
(OUT / "observation.json").write_text(json.dumps(receipt, indent=2) + "\n")
print(json.dumps({"recorded_utc": receipt["recorded_utc"], "counter": raw.decode(),
                  "canonical_latest_journal": canonical_journal["number"],
                  "worker_latest_journal": worker_journal["number"],
                  "registry_current_claims": len(claims), "public": summary}, indent=2))
