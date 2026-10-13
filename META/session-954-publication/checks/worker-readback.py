#!/usr/bin/env python3
"""Read deployed Worker bytes; execution performs one authenticated GET.

The recorded Git commit is local build provenance, not a provider commit stamp.
No credentials, request headers, response headers, or module bodies are printed.
"""

from datetime import datetime, timezone
from email import policy
from email.parser import BytesParser
import hashlib
import json
import os
from pathlib import Path
import shlex
import subprocess
import sys
import tempfile
import urllib.error
import urllib.request


ROOT = Path("/home/mischa/projects/PhysProof")
BUNDLE = ROOT / "dashboard/dist/index.js"
CREDENTIALS = Path.home() / ".config/physproof/deploy.env"
RECEIPT = Path(__file__).with_suffix(".json")
WORKER = "physproof-dash"
URL = (
    "https://api.cloudflare.com/client/v4/accounts/"
    "0e9177e2217d7e43ef702b28ef906314/workers/scripts/" + WORKER
)
MAX_RESPONSE_BYTES = 64 * 1024 * 1024


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def head():
    return subprocess.run(
        ["git", "rev-parse", "HEAD"], cwd=ROOT, check=True,
        capture_output=True, text=True,
    ).stdout.strip()


def api_token():
    # Parse the one needed assignment without sourcing or executing the file.
    for line in CREDENTIALS.read_text().splitlines():
        line = line.strip()
        if line.startswith("export "):
            line = line[7:].lstrip()
        key, sep, value = line.partition("=")
        if sep and key.strip() == "CF_API_TOKEN":
            fields = shlex.split(value, comments=True, posix=True)
            if len(fields) != 1 or not fields[0] or any(c.isspace() for c in fields[0]):
                raise ValueError("Invalid token assignment")
            return fields[0]
    raise ValueError("Required token assignment missing")


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        # Never forward the authenticated request to a redirect destination.
        return None


def write_receipt(receipt):
    fd, temporary = tempfile.mkstemp(prefix=RECEIPT.name + ".", dir=RECEIPT.parent)
    try:
        with os.fdopen(fd, "w") as stream:
            json.dump(receipt, stream, indent=2)
            stream.write("\n")
            stream.flush()
            os.fsync(stream.fileno())
        os.replace(temporary, RECEIPT)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)


def main():
    receipt = {
        "checked_at": datetime.now(timezone.utc).isoformat(),
        "provider": "Cloudflare", "worker": WORKER,
        "source_commit_role": "local_build_provenance",
        "exact_bundle_match": False,
        "claim": (
            "Authenticated provider readback compares deployed Worker module bytes "
            "to the locally built bundle; source commit is local build provenance, "
            "not a public Worker commit stamp."
        ),
    }
    try:
        commit = head()
        local = BUNDLE.read_bytes()
        receipt.update(source_commit=commit, local_bundle_sha256=sha256(local),
                       local_bundle_bytes=len(local))
        request = urllib.request.Request(
            URL, method="GET", headers={"Authorization": "Bearer " + api_token()},
        )
        with urllib.request.build_opener(NoRedirect()).open(request, timeout=45) as response:
            content_type = response.headers.get("Content-Type", "")
            receipt["etag"] = response.headers.get("ETag")
            raw = response.read(MAX_RESPONSE_BYTES + 1)
        if len(raw) > MAX_RESPONSE_BYTES:
            raise ValueError("Response exceeds size limit")
        message = BytesParser(policy=policy.default).parsebytes(
            b"MIME-Version: 1.0\r\nContent-Type: "
            + content_type.encode("ascii") + b"\r\n\r\n" + raw
        )
        receipt["content_type"] = message.get_content_type()
        if not message.is_multipart():
            raise ValueError("Expected multipart Worker response")
        matches = []
        receipt["parts"] = []
        for part in message.walk():
            if part.is_multipart():
                continue
            name = part.get_filename() or part.get_param("name", header="Content-Disposition")
            data = part.get_payload(decode=True)
            if not name or data is None:
                continue
            row = {"name": name, "sha256": sha256(data), "bytes": len(data)}
            if name == "index.js":
                row["matches_local_bundle"] = data == local
                matches.append(data)
            receipt["parts"].append(row)
        stable = head() == commit and BUNDLE.read_bytes() == local
        receipt["local_provenance_stable_during_readback"] = stable
        if len(matches) != 1:
            raise ValueError("Expected exactly one index.js module")
        if matches[0] != local:
            raise ValueError("Deployed index.js differs from local bundle")
        if not stable:
            raise ValueError("Local commit or bundle changed during readback")
        receipt["exact_bundle_match"] = True
    except Exception as exc:
        # Exception text and HTTP bodies may contain server-provided material.
        # Record only the exception class and numeric HTTP status, never headers.
        receipt["error_type"] = type(exc).__name__
        if isinstance(exc, urllib.error.HTTPError):
            receipt["http_status"] = exc.code
        write_receipt(receipt)
        print(f"FAIL: Worker readback was not verified; receipt: {RECEIPT}", file=sys.stderr)
        return 1
    write_receipt(receipt)
    print(f"PASS: deployed index.js exactly matches local bundle; receipt: {RECEIPT}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
