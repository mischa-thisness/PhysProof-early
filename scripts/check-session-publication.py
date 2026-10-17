#!/usr/bin/env python3
"""Read back selected public journals/heartbeats and compare authored content.

GET only; never invokes publishers, extracts stores to disk or reads credentials.
Examples:
  python3 scripts/check-session-publication.py --session 966 --heartbeat 1000
  python3 scripts/check-session-publication.py --session 966 --output NEW.json

The journal comparison covers id, complete Markdown and both companion SVGs.
Derived goal/count fields and server timestamps are outside that comparison.
Heartbeats use the canonical extractor and compare all its authored entry fields.
Newer entries, ordering and generation timestamps do not invalidate an older
selected record. Concurrent local heartbeat changes are re-parsed to confirm
that every selected reference still matches. These are per-response observations, not an atomic snapshot of
all endpoints or evidence of rendering, Lean verification or scientific truth.

Exit 0: every requested record matches. Exit 1: mismatch or missing public record.
Exit 2: invalid inputs, unavailable/malformed response, or receipt write failure.
Receipts are create-only; stdout always contains the JSON result on normal runs.
"""
from __future__ import annotations

import argparse
import gzip
import hashlib
from http.client import HTTPException
import importlib.util
import io
import json
import math
import os
from pathlib import Path
import re
import subprocess
import sys
import time
import zlib
from datetime import datetime, timezone
from urllib.error import HTTPError, URLError
from urllib.parse import quote, urlsplit
from urllib.request import HTTPRedirectHandler, Request, build_opener
from uuid import uuid4

ROOT = Path(__file__).resolve().parent.parent
sys.dont_write_bytecode = True
HEARTBEAT_FIELDS = (
    "n", "label", "subagent", "date", "time", "session", "title", "authorship",
    "body_md", "svg", "haiku", "plg", "svg_mobile",
)


def digest(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def canonical(value) -> bytes:
    return json.dumps(value, ensure_ascii=False, sort_keys=True,
                      separators=(",", ":"), allow_nan=False).encode("utf-8")


def utcnow() -> str:
    return datetime.now(timezone.utc).isoformat()


def strict_json(data: bytes):
    def pairs(items):
        result = {}
        for key, value in items:
            if key in result:
                raise ValueError("duplicate JSON key")
            result[key] = value
        return result

    def invalid_constant(value):
        raise ValueError("non-finite JSON number: " + value)

    return json.loads(data.decode("utf-8"), object_pairs_hook=pairs,
                      parse_constant=invalid_constant)


class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


class ReadbackError(Exception):
    def __init__(self, status, detail, observation=None):
        super().__init__(detail)
        self.status = status
        self.observation = observation or {}


def fetch_json(base: str, endpoint: str, timeout: float, max_bytes: int):
    # A unique query plus revalidation avoids accidentally verifying a browser's
    # cached response. It does not override KV consistency or guarantee origin.
    url = base + endpoint + "?readback=" + uuid4().hex
    observation = {"url": url, "started_at": utcnow()}
    request = Request(url, method="GET", headers={
        "Accept": "application/json", "Accept-Encoding": "identity",
        "Cache-Control": "no-cache", "User-Agent": "PhysProof-session-readback/1",
    })
    deadline = time.monotonic() + timeout
    try:
        with build_opener(NoRedirect()).open(request, timeout=timeout) as response:
            observation.update(http_status=response.status,
                               content_encoding=response.headers.get("Content-Encoding", "identity"))
            if response.status != 200:
                raise ReadbackError("unavailable", "expected HTTP 200", observation)
            chunks, size = [], 0
            while True:
                if time.monotonic() > deadline:
                    raise ReadbackError("unavailable", "response deadline exceeded", observation)
                chunk = response.read1(min(65536, max_bytes + 1 - size))
                if not chunk:
                    break
                chunks.append(chunk)
                size += len(chunk)
                if size > max_bytes:
                    raise ReadbackError("unavailable", "response exceeds byte limit", observation)
            wire = b"".join(chunks)
            observation.update(wire_bytes=len(wire), wire_sha256=digest(wire))
            encoding = observation["content_encoding"].strip().lower()
            if encoding == "gzip":
                with gzip.GzipFile(fileobj=io.BytesIO(wire)) as compressed:
                    data = compressed.read(max_bytes + 1)
                if len(data) > max_bytes:
                    raise ReadbackError("unavailable", "decoded response exceeds byte limit", observation)
            elif encoding in ("identity", ""):
                data = wire
            else:
                raise ReadbackError("unavailable", "unsupported response encoding", observation)
            observation.update(decoded_bytes=len(data), decoded_sha256=digest(data),
                               completed_at=utcnow())
            return strict_json(data), observation
    except HTTPError as exc:
        observation.update(http_status=exc.code, completed_at=utcnow())
        exc.close()
        raise ReadbackError("missing" if exc.code == 404 else "unavailable",
                            "HTTP " + str(exc.code), observation) from exc
    except ReadbackError:
        raise
    except (URLError, OSError, ValueError, EOFError, RecursionError, HTTPException, zlib.error) as exc:
        # No response body or environment values are exposed in diagnostics.
        observation["completed_at"] = utcnow()
        raise ReadbackError("unavailable", "transport/JSON error: " + type(exc).__name__,
                            observation) from exc


def source(path: Path, references: dict) -> str:
    resolved = path.resolve()
    raw = resolved.read_bytes()
    sha = digest(raw)
    previous = references.get(str(resolved))
    if previous is not None and previous.get("sha256") != sha:
        raise ValueError("reference changed between captures: " + str(resolved))
    references[str(resolved)] = {"path": str(resolved), "sha256": sha}
    # Match Python text-mode publication's universal newline decoding.
    return raw.decode("utf-8").replace("\r\n", "\n").replace("\r", "\n")


def load_heartbeat_parser(references: dict):
    # Import this tool's producer, not code in a user-supplied --root directory.
    for rel in ("scripts/extract-heartbeats.py", "scripts/_heartbeat_re.py", "scripts/plg_lib.py"):
        source(ROOT / rel, references)
    spec = importlib.util.spec_from_file_location("publication_heartbeat_parser",
                                                 ROOT / "scripts/extract-heartbeats.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module.parse


def compare(expected: dict, actual: dict) -> dict:
    changed = [key for key in sorted(set(expected) | set(actual))
               if key not in expected or key not in actual
               or canonical(expected[key]) != canonical(actual[key])]
    return {"status": "mismatch" if changed else "matched", "different_fields": changed,
            "expected_sha256": digest(canonical(expected)),
            "observed_sha256": digest(canonical(actual)),
            "compared_fields": sorted(set(expected) | set(actual))}


def journal_projection(payload) -> dict:
    if not isinstance(payload, dict) or payload.get("ok") is not True:
        raise ReadbackError("unavailable", "journal response lacks ok=true object")
    entry = payload.get("session")
    if not isinstance(entry, dict):
        raise ReadbackError("unavailable", "journal response lacks session object")
    if not isinstance(entry.get("id"), str) or not isinstance(entry.get("markdown"), str):
        raise ReadbackError("unavailable", "journal id/markdown must be strings")
    sid = entry["id"]
    # The public API deliberately deduplicates numeric aliases (079 and 79).
    normalized = str(int(sid)) if re.fullmatch(r"[0-9]+", sid) else sid
    result = {"id": normalized, "markdown": entry["markdown"]}
    for key in ("svg", "svg_mobile"):
        value = entry.get(key, "")
        if not isinstance(value, str):
            raise ReadbackError("unavailable", "journal artwork must be a string")
        result[key] = value
    return result


def selected_heartbeat(payload, label: str, subagent: str, local=False):
    if not isinstance(payload, list) or any(not isinstance(row, dict) for row in payload):
        raise ReadbackError("input_error" if local else "unavailable", "invalid heartbeat entries")
    matches = [row for row in payload if row.get("label") == label
               and row.get("subagent", "") == subagent]
    if len(matches) != 1:
        status = "input_error" if local else ("missing" if not matches else "mismatch")
        raise ReadbackError(status, "selected heartbeat has " + str(len(matches)) + " matches")
    return {k: matches[0][k] for k in HEARTBEAT_FIELDS if k in matches[0]}


def verify(args, fetcher=fetch_json) -> dict:
    references, checks, requests = {}, [], []
    prepared, heartbeat_reference, parse = [], None, None
    strict_reference_paths = set()
    report = {"schema_version": 1, "started_at": utcnow(), "base_url": args.url,
              "scope": "Selected authored journal Markdown/SVGs and canonical heartbeat entry fields; "
                       "not derived journal goal/counts, rendering, an atomic snapshot, or scientific validation.",
              "checks": checks, "requests": requests}
    try:
        source(Path(__file__), references)
        root = args.root.resolve()
        report["reference_root"] = str(root)
        try:
            report["reference_commit"] = subprocess.check_output(
                ["git", "--no-replace-objects", "-C", str(root), "rev-parse", "HEAD"],
                stderr=subprocess.DEVNULL, timeout=5, text=True,
                env={k: v for k, v in os.environ.items() if not k.startswith("GIT_")}).strip()
        except (OSError, subprocess.SubprocessError):
            report["reference_commit"] = None
        if args.session:
            sid = str(int(args.session))
            path = args.journal or root / "JOURNAL" / ("session-" + args.session + ".md")
            expected = {"id": sid, "markdown": source(path, references)}
            for key, suffix in (("svg", ".svg"), ("svg_mobile", ".mobile.svg")):
                art = path.with_suffix(suffix)
                exists = art.exists()
                expected[key] = source(art, references) if exists else ""
                if not exists:
                    references[str(art.resolve())] = {"path": str(art.resolve()), "absent": True}
            prepared.append(("journal", args.session, expected))
        if args.heartbeat:
            parse = load_heartbeat_parser(references)
            # One path may have multiple roles (explicit --journal can name any
            # Markdown). Heartbeat-only tolerance cannot relax another role.
            strict_reference_paths = set(references)
            heartbeat_reference = (args.heartbeats or root / "heartbeats.md").resolve()
            rows = parse(source(heartbeat_reference, references))
            for label in args.heartbeat:
                expected = selected_heartbeat(rows, label, args.subagent, local=True)
                prepared.append(("heartbeat", label, expected))
        heartbeat_response = None
        heartbeat_error = None
        for kind, selector, expected in prepared:
            check = {"kind": kind, "selector": selector}
            if kind == "heartbeat":
                check["subagent"] = args.subagent
            observation = None
            try:
                if kind == "journal":
                    payload, observation = fetcher(args.url, "/api/session/" + quote(selector, safe=""),
                                                   args.timeout, args.max_bytes)
                    requests.append(observation)
                    actual = journal_projection(payload)
                else:
                    if heartbeat_response is None and heartbeat_error is None:
                        try:
                            heartbeat_response = fetcher(args.url, "/api/heartbeats", args.timeout, args.max_bytes)
                            requests.append(heartbeat_response[1])
                        except ReadbackError as exc:
                            heartbeat_error = exc
                            requests.append(exc.observation)
                    if heartbeat_error:
                        raise heartbeat_error
                    payload, observation = heartbeat_response
                    if not isinstance(payload, dict):
                        raise ReadbackError("unavailable", "heartbeat response must be an object")
                    actual = selected_heartbeat(payload.get("entries"), selector, args.subagent)
                check.update(compare(expected, actual))
            except ReadbackError as exc:
                check.update(status=exc.status, detail=str(exc))
                if kind == "journal" and observation is None and exc.observation:
                    requests.append(exc.observation)
            checks.append(check)
    except (OSError, UnicodeError, ValueError, ReadbackError) as exc:
        report["input_error"] = str(exc)
    # Keep initial reference hashes. A local heartbeat prepend is compatible
    # with verifying older records only if every selected entry still matches.
    changed_sources = []
    for path, ref in references.items():
        try:
            if ref.get("absent"):
                changed = Path(path).exists()
            else:
                after = digest(Path(path).read_bytes())
                changed = after != ref["sha256"]
                if changed:
                    ref["after_sha256"] = after
        except OSError:
            changed = True
        if changed:
            changed_sources.append(path)
    unrelated_changes = []
    if (heartbeat_reference and str(heartbeat_reference) in changed_sources
            and str(heartbeat_reference) not in strict_reference_paths and parse is not None):
        try:
            after_bytes = heartbeat_reference.read_bytes()
            after_rows = parse(after_bytes.decode("utf-8").replace("\r\n", "\n").replace("\r", "\n"))
            selected = [(label, expected) for kind, label, expected in prepared if kind == "heartbeat"]
            stable = selected and all(compare(expected, selected_heartbeat(after_rows, label, args.subagent, local=True))["status"] == "matched"
                                      for label, expected in selected)
            # If it moved again between hash and parse, leave the outcome unknown.
            if stable and digest(after_bytes) == references[str(heartbeat_reference)].get("after_sha256"):
                unrelated_changes.append(str(heartbeat_reference))
        except (OSError, UnicodeError, ValueError, ReadbackError):
            pass
    affecting_selection = [p for p in changed_sources if p not in unrelated_changes]
    report["references"] = list(references.values())
    report["references_changed_during_check"] = changed_sources
    report["unrelated_reference_changes"] = unrelated_changes
    report["reference_changes_affecting_selection"] = affecting_selection
    statuses = [c["status"] for c in checks]
    if report.get("input_error") or affecting_selection or "unavailable" in statuses:
        status, code = "unavailable", 2
    elif "mismatch" in statuses:
        status, code = "mismatch", 1
    elif "missing" in statuses:
        status, code = "missing", 1
    elif statuses and all(s == "matched" for s in statuses):
        status, code = "matched", 0
    else:
        status, code = "unavailable", 2
    report.update(status=status, exit_code=code, finished_at=utcnow())
    return report


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--root", type=Path, default=ROOT, help="reference checkout; never modified")
    ap.add_argument("--url", default="https://physproof.thisness.us", help="public HTTP(S) origin/base")
    ap.add_argument("--session", help="explicit numeric journal id; never inferred from .session-number")
    ap.add_argument("--journal", type=Path, help="explicit authored Markdown reference (requires --session)")
    ap.add_argument("--heartbeat", action="append", default=[], help="exact label; repeat for multiple entries")
    ap.add_argument("--subagent", default="", help="heartbeat subagent namespace; default main namespace")
    ap.add_argument("--heartbeats", type=Path, help="authored heartbeats.md reference")
    ap.add_argument("--timeout", type=float, default=20, help="per-GET deadline/inactivity timeout in seconds")
    ap.add_argument("--max-bytes", type=int, default=8 * 1024 * 1024, help="wire and decoded body byte limit")
    ap.add_argument("--output", type=Path, help="create a new JSON receipt; refuses to overwrite any path")
    args = ap.parse_args(argv)
    if not args.session and not args.heartbeat:
        ap.error("select --session and/or --heartbeat explicitly")
    if args.session is not None and not re.fullmatch(r"[0-9]{1,12}", args.session):
        ap.error("--session must be a numeric id of at most 12 digits")
    if args.journal and not args.session:
        ap.error("--journal requires --session")
    if args.heartbeats and not args.heartbeat:
        ap.error("--heartbeats requires --heartbeat")
    if any(not x.strip() for x in args.heartbeat) or len(set(args.heartbeat)) != len(args.heartbeat):
        ap.error("heartbeat labels must be nonblank and unique")
    if not math.isfinite(args.timeout) or not 0 < args.timeout <= 120 or not 0 < args.max_bytes <= 64 * 1024 * 1024:
        ap.error("timeout must be in (0,120]; max-bytes in (0,67108864]")
    try:
        parsed = urlsplit(args.url)
        parsed.port
        if parsed.scheme not in ("http", "https") or not parsed.hostname or parsed.username is not None or parsed.password is not None or parsed.query or parsed.fragment:
            raise ValueError()
    except ValueError:
        ap.error("--url requires an HTTP(S) base without credentials, query or fragment")
    args.url = args.url.rstrip("/")
    report = verify(args)
    encoded = json.dumps(report, ensure_ascii=False, indent=2, allow_nan=False) + "\n"
    if args.output:
        try:
            if str(args.output.resolve()) in {r["path"] for r in report.get("references", [])}:
                raise OSError("receipt path overlaps a reference")
            fd = os.open(args.output, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
            with os.fdopen(fd, "w", encoding="utf-8") as stream:
                stream.write(encoded)
        except OSError as exc:
            report.update(status="unavailable", exit_code=2, receipt_error=type(exc).__name__)
            encoded = json.dumps(report, ensure_ascii=False, indent=2) + "\n"
    print(encoded, end="")
    return report["exit_code"]


if __name__ == "__main__":
    raise SystemExit(main())
