#!/usr/bin/env python3
"""Classify generated papers without changing their prose or provenance.

The generator's input hash covers source (up to its 80k prompt limit), sorry
statuses, references and narrative. A longer source additionally needs a full
source hash recorded when the draft was generated/reviewed; never backfill one
merely to make a legacy draft current. Current inputs do not imply prose review.
The publication nonce binds this observation to the accompanying data sync.
"""
import argparse
import hashlib
import json
import re
import runpy
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE_PATH = re.compile(r"PhysProof(?:\.lean|/[\w/-]+\.lean)", re.ASCII)


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def build_manifest(root=ROOT, publish_nonce="", *, sorry_db=None, references=None,
                   narratives=None):
    """Read current inputs once; keep .papers-db and all authored history intact."""
    root = Path(root)
    generator = runpy.run_path(str(ROOT / "scripts/generate-papers.py"))

    def read(name):
        # Missing/corrupt inputs must fail the sync, not certify empty defaults.
        return json.loads((root / name).read_text(encoding="utf-8"))

    sorry_db = read(".sorry-db") if sorry_db is None else sorry_db
    references = read(".references-db") if references is None else references
    narratives = read(".narratives-db") if narratives is None else narratives
    papers = read(".papers-db")
    entries = {}
    for path, cached in sorted(papers.get("files", {}).items()):
        if not SOURCE_PATH.fullmatch(path) or not isinstance(cached.get("paper"), str):
            continue
        html = cached["paper"]
        if not html:
            continue
        reasons = []
        source = root / path
        current_hash = None
        full_hash = None
        if not source.is_file():
            reasons.append("source-missing")
        else:
            raw = source.read_bytes()
            full_hash = sha256(raw)
            # Universal newlines match generate-papers.load_lean_source; both
            # the full hash and prompt are derived from this single read.
            text = raw.decode("utf-8").replace("\r\n", "\n").replace("\r", "\n")
            prompt_source = text if len(text) <= 80000 else text[:80000] + "\n\n[... truncated at 80000 chars ...]"
            current_hash = generator["compute_input_hash"](
                prompt_source,
                generator["get_sorrys_for_file"](sorry_db, path),
                generator["get_references_for_file"](references, path),
                generator["get_narrative_for_file"](narratives, path),
            )
            if current_hash != cached.get("input_hash"):
                reasons.append("inputs-changed")
            recorded_full = cached.get("source_sha256")
            if recorded_full is not None and recorded_full != full_hash:
                reasons.append("full-source-changed")
            elif len(text) > 80000 and recorded_full is None:
                reasons.append("full-source-provenance-missing")
        status = "current" if not reasons else (
            "unverified" if reasons == ["full-source-provenance-missing"] else "stale")
        stamp = cached.get("generated_at")
        entries[path] = {
            "status": status, "reasons": reasons,
            "generated_at": stamp if isinstance(stamp, str) else None,
            "cached_input_hash": cached.get("input_hash"),
            "current_input_hash": current_hash,
            "current_source_sha256": full_hash,
            "paper_sha256": sha256(html.encode("utf-8")),
        }
    return {"schema_version": 1, "publish_nonce": publish_nonce,
            "generated_at": datetime.now(timezone.utc).isoformat(), "files": entries}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    parser.add_argument("--nonce", default="")
    args = parser.parse_args()
    print(json.dumps(build_manifest(args.root, args.nonce), indent=2))
