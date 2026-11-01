#!/usr/bin/env python3
"""Compare every tracked project Lean file with the public source endpoint.

Read-only toward the repository and service; writes only the requested receipt.
Run from the fixed source checkout, not a concurrently edited checkout.
"""
import argparse
import concurrent.futures
import datetime
import hashlib
import json
import subprocess
import urllib.parse
from pathlib import Path


def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--url", default="https://physproof.thisness.us")
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--jobs", type=int, default=8)
    args = parser.parse_args()
    root = Path(subprocess.check_output(["git", "rev-parse", "--show-toplevel"], text=True).strip())
    revision = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=root, text=True).strip()
    if subprocess.run(["git", "diff", "--quiet", "HEAD", "--", "PhysProof.lean", "PhysProof/"], cwd=root).returncode:
        parser.error("Tracked Lean source differs from HEAD; use a fixed source checkout.")
    paths = subprocess.check_output(["git", "ls-files", "-z", "PhysProof.lean", "PhysProof/"], cwd=root).decode().split("\0")
    paths = sorted(p for p in paths if p.endswith(".lean"))
    started = now()

    def compare(path):
        local = (root / path).read_bytes()
        row = {"path": path, "local_sha256": hashlib.sha256(local).hexdigest(), "local_bytes": len(local)}
        try:
            url = args.url.rstrip("/") + "/api/file?path=" + urllib.parse.quote(path, safe="")
            # Match the original audit's transport. This service rejects the
            # default urllib client with 403 while its public curl GET succeeds.
            response = subprocess.run(["curl", "--compressed", "--fail-with-body", "--max-time", "35", "-sS", "--write-out", "\n%{http_code}", url], capture_output=True)
            public, _, status = response.stdout.rpartition(b"\n")
            row.update(http=status.decode(), exit=response.returncode, public_sha256=hashlib.sha256(public).hexdigest(), public_bytes=len(public), matches=response.returncode == 0 and status == b"200" and local == public, error=response.stderr.decode(errors="replace"))
        except Exception as error:
            row.update(http=None, exit=1, public_sha256=None, public_bytes=None, matches=False, error=str(error))
        return row

    with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as executor:
        rows = list(executor.map(compare, paths))
    matching = sum(row["matches"] for row in rows)
    receipt = {"started_at": started, "completed_at": now(), "source_revision": revision,
               "summary": {"files": len(rows), "matches": matching, "mismatches": len(rows)-matching}, "rows": rows}
    args.output.write_text(json.dumps(receipt, indent=2) + "\n")
    print(json.dumps(receipt["summary"]))
    return 0 if matching == len(rows) else 1


if __name__ == "__main__":
    raise SystemExit(main())
