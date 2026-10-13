#!/usr/bin/env python3
"""Read-only public checks; write the adjacent receipt only after every check passes.

Run only after the coordinator declares deployment ready. The commit/nonce
identify synchronized data, not an independently stamped Worker revision.
"""

import datetime
import gzip
import hashlib
import json
import math
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time
from urllib.parse import urlencode
from urllib.request import Request, urlopen


ROOT = Path("/home/mischa/projects/PhysProof")
BASE = "https://physproof.thisness.us"
CANDIDATE = "9c6b0b0c6fc9bfd0437e34a0807e040e06f88a1a"
USER_AGENT = "PhysProof-session-readback/1.0"
RECEIPT = Path(__file__).resolve().with_suffix(".json")
SOURCE_PATHS = (
    "PhysProof/Physics/Quantum/MargolusLevitinFinite.lean",
    "PhysProof/Physics/QFT/Constructive/WilsonLinkReflectionBounds.lean",
)
RETIRED = (
    "PhysProof/Validation/QuantumSpeedLimitTest.lean",
    "PhysProof/Physics/Quantum/CloningOptimality.lean",
)
REVIEWED_NAMES = (
    "margolus_levitin_saturation_coefficient",
    "bcs_gap_ratio",
    "buzek_hillery_universal_1to2_ceiling",
    "lamas_linares_photon_cloning_fidelity",
)
EXPERIMENT_PROJECTION_FIELDS = (
    "display_name", "name", "source_path", "source_file", "domain",
    "pass", "sorry_free", "year", "lab", "doi", "unit",
    "value", "uncertainty", "theory_bound_name", "theory_bound",
)


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True).strip()


def main():
    os.chdir(ROOT)
    started = datetime.datetime.now(datetime.timezone.utc).isoformat()
    head = git("rev-parse", "HEAD")
    subprocess.run(
        ["git", "merge-base", "--is-ancestor", CANDIDATE, "HEAD"],
        cwd=ROOT, check=True,
    )
    snapshots = {}
    responses = {}

    def local_bytes(path):
        if path not in snapshots:
            snapshots[path] = (ROOT / path).read_bytes()
        return snapshots[path]

    def local_json(path):
        return json.loads(local_bytes(path))

    def fetch(endpoint, **params):
        params["_readback"] = str(time.time_ns())
        separator = "&" if "?" in endpoint else "?"
        request = Request(
            BASE + endpoint + separator + urlencode(params),
            headers={
                "User-Agent": USER_AGENT,
                "Cache-Control": "no-cache",
                "Pragma": "no-cache",
            },
        )
        with urlopen(request, timeout=60) as response:
            require(response.status == 200, f"HTTP {response.status}: {endpoint}")
            body = response.read()
        key = endpoint if "path" not in params else endpoint + "?path=" + params["path"]
        responses[key] = sha256(body)
        return body

    def get(path):
        return json.loads(fetch(path))

    record = local_json(".dashboard-last-sync.json")
    shipped = json.loads(gzip.decompress(local_bytes(".dashboard-last-payload.json.gz")))
    state_response = get("/api/state?include=")
    state = state_response["state"]
    intelligence = get("/api/intelligence")
    publish = state["sorry_db"]["publish"]
    require(publish == intelligence["publish"], "State/intelligence publish mismatch")
    require(publish == shipped["intelligence"]["publish"] == shipped["sorry_db"]["publish"],
            "Public identity differs from exact saved shipped payload")
    require(publish["nonce"] == record["nonce"], "Publish nonce differs from ship record")
    require(publish["git_hash_full"] == record["git_hash_full"] == head,
            "Published data commit differs from canonical HEAD or ship record")
    for key, ref in (("physproof_tree", "HEAD:PhysProof"),
                     ("physproof_root", "HEAD:PhysProof.lean")):
        require(publish[key] == record[key] == git("rev-parse", ref),
                f"Source identity mismatch: {key}")
    for key in ("tree_dirty", "source_dirty"):
        require(publish[key] is False and record[key] is False,
                f"Published source is dirty or unverified: {key}")
    short_hash = state["git_hash"]
    require(isinstance(short_hash, str) and len(short_hash) >= 7
            and head.startswith(short_hash), "State short commit mismatch")
    require(not git("status", "--porcelain", "--", "PhysProof", "PhysProof.lean"),
            "Canonical Lean source has uncommitted changes")

    catalogue = get("/api/unified-validation")
    require(catalogue == local_json("dashboard/src/data/unified-validation.json"),
            "Worker-bundled catalogue differs from local shipped catalogue")
    require(catalogue["schema_version"] == 1, "Unexpected catalogue schema")
    for key, expected in (("rows", 359), ("reviewed", 20), ("source_audited", 10)):
        require(catalogue["counts"][key] == expected, f"Unexpected catalogue count: {key}")
    rows = catalogue["rows"]
    require(len(rows) == 359, "Catalogue row length mismatch")
    require(sum(row["review_status"] == "reviewed_bound" for row in rows) == 20,
            "Reviewed row count mismatch")
    require(sum(bool(row.get("evidence_audit", {}).get("current")) for row in rows) == 10,
            "Current source-audit count mismatch")
    for name in REVIEWED_NAMES:
        matches = [row for row in rows if row["name"] == name]
        require(len(matches) == 1 and matches[0]["review_status"] == "reviewed_bound",
                f"Expected reviewed row missing or duplicated: {name}")
    derived = state["sorry_db"]["derived_bounds"]["count"]
    require(derived == 94, "Source-marked derivation count mismatch")
    benchmark = intelligence["experiment_benchmark"]
    require(benchmark["stats"]["total_experiments"] == 359,
            "Intelligence experiment count mismatch")
    require(benchmark == shipped["intelligence"]["experiment_benchmark"],
            "Intelligence benchmark differs from exact shipped projection")
    canonical_benchmark = local_json("data/experiment-benchmark.json")
    canonical_rows = canonical_benchmark["experiments"]
    require(benchmark["stats"] == canonical_benchmark["stats"],
            "Intelligence benchmark statistics differ from canonical source")
    require(benchmark["generated"] == canonical_benchmark["generated"],
            "Intelligence benchmark generation timestamp differs from canonical source")
    require(len(benchmark["experiments"]) == len(canonical_rows) == 359,
            "Intelligence or canonical benchmark row length mismatch")
    canonical_by_name = {row["name"]: row for row in canonical_rows}
    live_by_name = {row["name"]: row for row in benchmark["experiments"]}
    require(len(canonical_by_name) == len(live_by_name) == 359
            and canonical_by_name.keys() == live_by_name.keys(),
            "Intelligence benchmark names are missing, duplicated or changed")
    for name, live_row in live_by_name.items():
        full_row = canonical_by_name[name]
        # This is the producer's documented projection: blank/None optional
        # fields are omitted. Reference and lean_def are not shipped here.
        # Exact full catalogue equality above still verifies those full fields.
        expected = {key: full_row[key] for key in EXPERIMENT_PROJECTION_FIELDS
                    if key in full_row and full_row[key] not in (None, "")}
        require(live_row == expected,
                f"Scientific/source fields differ from canonical row: {name}")
        for key in ("value", "uncertainty"):
            value = live_row[key]
            require(isinstance(value, (int, float)) and not isinstance(value, bool)
                    and math.isfinite(value) and value == full_row[key],
                    f"Invalid or changed numeric field {key}: {name}")
        for key in ("source_path", "source_file", "unit", "theory_bound", "theory_bound_name"):
            require(isinstance(live_row[key], str) and live_row[key] == full_row[key],
                    f"Invalid or changed scientific/source field {key}: {name}")

    def ml(db):
        matches = [node for node in db["nodes"] if node["id"] == "margolus_levitin_finite"]
        require(len(matches) == 1, "Finite ML node missing or duplicated")
        return matches[0]

    live_ml, local_ml = ml(state["sorry_db"]), ml(local_json(".sorry-db"))
    for field in ("desc", "relevance"):
        require(live_ml[field] == local_ml[field], f"ML metadata differs: {field}")
        require(isinstance(live_ml[field], str) and live_ml[field].strip()
                and live_ml[field].strip() != ">-", f"Malformed ML metadata: {field}")

    narratives = get("/api/narratives")
    require(narratives == local_json(".narratives-db"), "Public narratives differ from local database")
    require(len(narratives["files"]) == 271, "Narrative count mismatch")
    for path in RETIRED:
        require(path not in narratives["files"], f"Retired narrative still public: {path}")

    session_response = get("/api/session/954")
    require(session_response["ok"] is True, "Session API did not confirm success")
    session = session_response["session"]
    session_hashes = {}
    for field, extension in (("markdown", "md"), ("svg", "svg"), ("svg_mobile", "mobile.svg")):
        path = f"JOURNAL/session-954.{extension}"
        body = session[field].encode("utf-8")
        require(body == local_bytes(path), f"Public journal/art differs: {field}")
        session_hashes[field] = sha256(body)
    require(session["sorrys_proved"] == 0, "Session incorrectly claims discharged sorrys")

    source_hashes = {}
    for path in SOURCE_PATHS:
        body = fetch("/api/file", path=path)
        require(body == local_bytes(path), f"Public Lean source differs: {path}")
        source_hashes[path] = sha256(body)

    require(git("rev-parse", "HEAD") == head, "Canonical HEAD changed during readback")
    for path, body in snapshots.items():
        require((ROOT / path).read_bytes() == body, f"Local reference changed during readback: {path}")

    receipt = {
        "status": "PASS",
        "started_at": started,
        "checked_at": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        "url": BASE,
        "root": str(ROOT),
        "user_agent": USER_AGENT,
        "accepted_candidate": CANDIDATE,
        "data_commit": head,
        "nonce": publish["nonce"],
        "physproof_tree": publish["physproof_tree"],
        "physproof_root": publish["physproof_root"],
        "last_sync": state_response.get("lastSync"),
        "counts": {"catalogue_rows": 359, "reviewed_rows": 20, "source_audits": 10,
                   "source_markers": derived, "narratives": 271, "sorrys_proved": 0},
        "catalogue_source_fingerprint": catalogue["source_fingerprint"],
        "catalogue_sha256": sha256(local_bytes("dashboard/src/data/unified-validation.json")),
        "shipped_payload_sha256": sha256(local_bytes(".dashboard-last-payload.json.gz")),
        "experiment_projection_fields": list(EXPERIMENT_PROJECTION_FIELDS),
        "experiment_projection_checked_rows": len(live_by_name),
        "narratives_sha256": sha256(local_bytes(".narratives-db")),
        "source_sha256": source_hashes,
        "session_954_sha256": session_hashes,
        "api_response_sha256": responses,
        "scope": "Public API/content equality against the canonical published checkout.",
        "worker_revision": None,
        "limitations": [
            "The data commit/nonce is not an independent Worker revision stamp.",
            "Full-tier freshness, deployment identity and rendered browser checks are separate receipts.",
            "The empirical popup failure is a separate UI issue; API projection equality does not resolve it.",
        ],
    }
    temporary = None
    try:
        with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=RECEIPT.parent,
                                         prefix=RECEIPT.name + ".", suffix=".tmp", delete=False) as output:
            temporary = Path(output.name)
            json.dump(receipt, output, ensure_ascii=False, separators=(",", ":"))
            output.write("\n")
            output.flush()
            os.fsync(output.fileno())
        os.replace(temporary, RECEIPT)
    finally:
        if temporary is not None and temporary.exists():
            temporary.unlink()
    print(json.dumps({"status": "PASS", "data_commit": head, "nonce": publish["nonce"],
                      "receipt": str(RECEIPT)}, separators=(",", ":")))


if __name__ == "__main__":
    try:
        main()
    except Exception as error:
        print(f"FAIL: {error}. No new success receipt written.", file=sys.stderr)
        sys.exit(1)
