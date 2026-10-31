#!/usr/bin/env python3
"""Build the PhysProof semantic search index.

Reads all .lean files under PhysProof/, chunks them by declaration blocks
(including docstrings and comments), and POSTs the chunks to the dashboard
API for lexical search and storage in KV.

Usage:
  python3 scripts/build-search-index.py

Requires .env with PHYSPROOF_DASH_URL and PHYSPROOF_SYNC_KEY.
"""

import json
import hashlib
import os
import re
import runpy
import subprocess
import sys
import tempfile
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
LEAN_DIR = PROJECT_ROOT / "PhysProof"
ENV_FILE = PROJECT_ROOT / ".env"
# The endpoint and the serialized KV value use the same byte budget, leaving
# 1 MiB below Cloudflare KV's 25 MiB value limit. Never truncate to fit.
MAX_INDEX_BYTES = 24 * 1024 * 1024


def load_env() -> dict[str, str]:
    env = {}
    if ENV_FILE.exists():
        for line in ENV_FILE.read_text().splitlines():
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            if "=" in line:
                key, _, value = line.partition("=")
                env[key.strip()] = value.strip()
    return env


# Patterns that start a new Lean declaration block
DECL_RE = re.compile(
    r"^(theorem|lemma|def|noncomputable\s+def|opaque|abbrev|"
    r"structure|class|instance|axiom|inductive)\s+"
)


def chunk_lean_file(filepath: Path, relative_path: str) -> list[dict]:
    """Split a Lean file into chunks by declaration blocks.

    Each chunk includes the declaration's preceding docstring/comments,
    the signature, and the body. File-level header comments (module docs,
    imports) are emitted as a separate chunk.
    """
    text = filepath.read_text(encoding="utf-8")
    lines = text.split("\n")
    chunks: list[dict] = []

    # Find first declaration line
    first_decl_line = None
    for i, line in enumerate(lines):
        if DECL_RE.match(line.lstrip()):
            first_decl_line = i
            break

    # File header: everything before the first declaration
    if first_decl_line and first_decl_line > 0:
        header_text = "\n".join(lines[:first_decl_line]).strip()
        if len(header_text) > 50:
            chunks.append(
                {
                    "text": header_text[:2000],
                    "file": relative_path,
                    "lineStart": 1,
                    "lineEnd": first_decl_line,
                    "name": relative_path.replace(".lean", "").split("/")[-1]
                    + " (module)",
                }
            )

    # Locate all declaration start positions
    block_starts: list[tuple[int, int, str]] = []  # (doc_start, decl_line, name)
    for i, line in enumerate(lines):
        stripped = line.lstrip()
        m = DECL_RE.match(stripped)
        if not m:
            continue

        # Walk backwards to find preceding docstring or comment block
        doc_start = i
        j = i - 1
        in_block_comment = False
        while j >= 0:
            prev = lines[j].strip()
            if prev.endswith("-/"):
                in_block_comment = True
                doc_start = j
            if in_block_comment:
                if prev.startswith("/-"):
                    doc_start = j
                    in_block_comment = False
                j -= 1
                continue
            if prev.startswith("--"):
                doc_start = j
                j -= 1
                continue
            if prev == "":
                # Allow one blank line between comment and declaration
                if j == i - 1:
                    j -= 1
                    continue
                break
            break

        # Extract declaration name
        rest = stripped[m.end() :]
        name_match = re.match(r"(\S+)", rest)
        name = name_match.group(1) if name_match else "(anonymous)"

        block_starts.append((min(doc_start, i), i, name))

    # Create chunks from block boundaries
    for idx, (doc_start, _decl_line, name) in enumerate(block_starts):
        if idx + 1 < len(block_starts):
            end_line = block_starts[idx + 1][0]
        else:
            end_line = len(lines)

        block_text = "\n".join(lines[doc_start:end_line]).strip()
        if len(block_text) > 30:
            chunks.append(
                {
                    "text": block_text[:2000],
                    "file": relative_path,
                    "lineStart": doc_start + 1,
                    "lineEnd": end_line,
                    "name": name,
                }
            )

    # If no declarations found, treat entire file as one chunk
    if not block_starts and len(text.strip()) > 50:
        chunks.append(
            {
                "text": text[:2000],
                "file": relative_path,
                "lineStart": 1,
                "lineEnd": len(lines),
                "name": relative_path.replace(".lean", "").split("/")[-1],
            }
        )

    return chunks


PAPERS_DB = PROJECT_ROOT / ".papers-db"


def chunk_papers() -> list[dict]:
    """Index only current generated drafts; retain all historical cache bytes."""
    if not PAPERS_DB.exists():
        return []
    try:
        db = json.loads(PAPERS_DB.read_text(encoding="utf-8"))
    except (json.JSONDecodeError, IOError):
        return []
    chunks = []
    manifest = runpy.run_path(str(PROJECT_ROOT / "scripts/paper-currentness.py"))[
        "build_manifest"](PROJECT_ROOT)
    files = db.get("files", {})
    for file_path, entry in files.items():
        currentness = manifest["files"].get(file_path, {})
        if currentness.get("status") != "current":
            continue
        paper_html = entry.get("paper", "")
        if not paper_html or hashlib.sha256(paper_html.encode("utf-8")).hexdigest() != currentness["paper_sha256"]:
            # The cache can change between its read and the manifest read.
            # Never attach a new draft's hash to chunks from old bytes.
            continue
        label = entry.get("label", file_path.split("/")[-1].replace(".lean", ""))
        # Strip HTML tags for searchable text
        text = re.sub(r"<[^>]+>", " ", paper_html)
        text = re.sub(r"\s+", " ", text).strip()
        # Split into ~1500 char chunks for better search granularity
        offset = 0
        chunk_idx = 0
        while offset < len(text):
            end = min(offset + 1500, len(text))
            segment = text[offset:end].strip()
            if len(segment) > 30:
                chunks.append({
                    "text": segment,
                    "file": file_path,
                    "lineStart": 0,
                    "lineEnd": 0,
                    "name": f"{label} (paper)" if chunk_idx == 0 else f"{label} (paper pt.{chunk_idx + 1})",
                    "type": "paper",
                    "paper_sha256": currentness["paper_sha256"],
                })
            offset = end
            chunk_idx += 1
    return chunks


def encode_payload(chunks: list[dict]) -> bytes:
    """Compact UTF-8 preserves every existing chunk and measures actual bytes."""
    payload = json.dumps({"chunks": chunks}, ensure_ascii=False,
                         separators=(",", ":"), allow_nan=False).encode("utf-8")
    if len(payload) > MAX_INDEX_BYTES:
        raise ValueError(f"Search payload is {len(payload)} bytes; limit is {MAX_INDEX_BYTES}. No upload attempted.")
    return payload


SHARD_BYTES = 20 * 1024 * 1024


def shard_chunks(chunks: list[dict], limit: int = SHARD_BYTES) -> list[list[dict]]:
    """Split the chunk list into consecutive parts whose compact JSON stays under `limit`.

    Order is preserved, so the concatenation the Worker reads equals the
    single-key index exactly; the split only changes how the bytes travel."""
    parts: list[list[dict]] = []
    current: list[dict] = []
    size = 2  # "[]"
    for chunk in chunks:
        piece = len(json.dumps(chunk, ensure_ascii=False, separators=(",", ":"), allow_nan=False).encode("utf-8")) + 1
        if current and size + piece > limit:
            parts.append(current)
            current, size = [], 2
        current.append(chunk)
        size += piece
    if current:
        parts.append(current)
    return parts


def upload_payload(dash_url: str, sync_key: str, payload: bytes, route: str = "/api/search-index"):
    """Keep credentials out of argv; curl reads private, short-lived files."""
    if "\r" in sync_key or "\n" in sync_key:
        raise ValueError("Sync key must be a single header value")
    if route not in ("/api/search-index", "/api/search-index-shard"):
        raise ValueError("Unknown upload route")
    with tempfile.TemporaryDirectory(prefix="physproof-search-") as tmp:
        headers = Path(tmp) / "headers"
        body = Path(tmp) / "payload.json"
        for path, data in [(headers, f"Content-Type: application/json\nX-Sync-Key: {sync_key}\n".encode()),
                           (body, payload)]:
            fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
            with os.fdopen(fd, "wb") as stream:
                stream.write(data)
        return subprocess.run(
            ["curl", "-s", "-w", "\n%{http_code}", "-X", "POST",
             f"{dash_url}{route}", "-H", "@" + str(headers),
             "--data-binary", "@" + str(body), "--max-time", "120"],
            capture_output=True,
        )


def main() -> None:
    env = load_env()
    # Shell env vars override .env file
    dash_url = os.environ.get("PHYSPROOF_DASH_URL", env.get("PHYSPROOF_DASH_URL", ""))
    sync_key = os.environ.get("PHYSPROOF_SYNC_KEY", env.get("PHYSPROOF_SYNC_KEY", ""))

    if not dash_url or not sync_key:
        print("Error: PHYSPROOF_DASH_URL and PHYSPROOF_SYNC_KEY must be set in .env")
        sys.exit(1)

    # Collect all .lean files
    lean_files = sorted(LEAN_DIR.rglob("*.lean"))
    print(f"Found {len(lean_files)} Lean files")

    all_chunks: list[dict] = []
    for filepath in lean_files:
        relative = str(filepath.relative_to(PROJECT_ROOT))
        file_chunks = chunk_lean_file(filepath, relative)
        all_chunks.extend(file_chunks)
        print(f"  {relative}: {len(file_chunks)} chunks")

    # Add paper chunks
    paper_chunks = chunk_papers()
    all_chunks.extend(paper_chunks)
    if paper_chunks:
        print(f"\nPaper chunks: {len(paper_chunks)}")

    print(f"\nTotal chunks: {len(all_chunks)}")

    # POST to dashboard via curl (urllib blocked by Cloudflare bot detection)
    def finish(result, label: str) -> dict | None:
        output = result.stdout.decode("utf-8").strip()
        lines = output.rsplit("\n", 1)
        body = lines[0] if len(lines) > 1 else output
        status = lines[1] if len(lines) > 1 else "0"
        if result.returncode != 0 or not status.startswith("2"):
            if status == "404" and label.startswith("/api/search-index-shard"):
                print(f"\nError 404 on {label}: the live Worker has no shard route yet "
                      "(deploy a Worker with /api/search-index-shard first).")
            else:
                print(f"\nError {status} on {label}.")
            if body:
                print(f"Response: {body[:600]}")
            print("The live index is unchanged.")
            sys.exit(1)
        try:
            return json.loads(body)
        except json.JSONDecodeError:
            print(f"\n{label}: status {status}")
            return None

    try:
        # Single key still fits: the guarded encoder is the upload payload.
        full = encode_payload(all_chunks)
    except ValueError:
        full = None
    if full is not None:
        print(f"Payload: {len(full)} UTF-8 bytes (single-key limit {MAX_INDEX_BYTES})")
        result = upload_payload(dash_url, sync_key, full)
        resp = finish(result, "/api/search-index")
        print(f"\nIndex built successfully: {resp}")
        return
    full = json.dumps({"chunks": all_chunks}, ensure_ascii=False,
                      separators=(",", ":"), allow_nan=False).encode("utf-8")
    print(f"Payload: {len(full)} UTF-8 bytes exceeds the single-key limit {MAX_INDEX_BYTES}")

    # Over one KV value: send consecutive parts under a shared build id. The
    # Worker switches readers to the new build only when the last part lands.
    parts = shard_chunks(all_chunks)
    build = hashlib.sha256(full).hexdigest()[:16]
    print(f"Sharding into {len(parts)} parts (build {build})")
    resp = None
    for i, part in enumerate(parts):
        payload = json.dumps({"build": build, "shard": i, "shards": len(parts), "chunks": part},
                             ensure_ascii=False, separators=(",", ":"), allow_nan=False).encode("utf-8")
        if len(payload) > MAX_INDEX_BYTES:
            print(f"\nError: shard {i} is {len(payload)} bytes; lower SHARD_BYTES. No upload attempted.")
            sys.exit(1)
        result = upload_payload(dash_url, sync_key, payload, route="/api/search-index-shard")
        resp = finish(result, f"/api/search-index-shard part {i + 1}/{len(parts)}")
        print(f"  part {i + 1}/{len(parts)}: {len(part)} chunks, {len(payload)} bytes -> {resp}")
    if not (resp and resp.get("committed")):
        print("\nError: the final shard did not commit the new build; the live index is unchanged.")
        sys.exit(1)
    print(f"\nIndex built successfully in {len(parts)} shards: {resp}")


if __name__ == "__main__":
    main()
