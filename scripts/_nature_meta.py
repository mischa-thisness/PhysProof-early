"""Shared helpers for Claude.Nature.md metadata computation.

Both scripts/sync-nature.sh and scripts/push-dashboard.sh used to carry
identical ~100-line Python blocks for this logic.  They drifted in
subtle ways.  Centralising here.

Public API:
    compute_meta(path: str | Path) -> dict
        Returns {"content": str, "meta": dict} where content is the
        Nature.md body capped at NATURE_MAX_CHARS and meta has fields
        {updated_at, mtime_iso, added_lines, removed_lines,
         added_sections, removed_sections, changed_sections, is_new}.

    latest_next_me_label_regex() -> str
        Regex fragment matching either the legacy "What I want to say
        to the next me" or the newer "What I want the next me to know"
        heartbeat bullet label.

    NATURE_MAX_CHARS
        Character cap for content slicing (1_000_000). Slicing is
        heartbeat-boundary-aware via _slice_at_heartbeat_boundary —
        the API payload never contains a half-cut entry.

Keep this file import-safe under both the project root and scripts/
working directories.
"""

from __future__ import annotations

import difflib
import json
import os
import re
import subprocess
from datetime import datetime
from pathlib import Path
from typing import Dict, List, Tuple

NATURE_MAX_CHARS = 1_000_000

# The dashboard's /api/claude-nature endpoint rejects request bodies over
# 1 MiB (1,048,576 bytes) with HTTP 413.  NATURE_MAX_CHARS caps the *content*
# in characters, but the limit is in *bytes*: multibyte UTF-8 (em-dashes,
# arrows, curly quotes) plus JSON escaping inflate 1,000,000 chars to
# ~1.05 MB, just over the ceiling.  This byte budget is the real gate, with
# ~48 KiB of headroom under 1 MiB for the meta block and future margin.
NATURE_MAX_PAYLOAD_BYTES = 1_000_000

# Regex fragment (no grouping) matching either label variant heartbeats have
# used.  Author convention drift, 2026-04-22: older HBs use "What I want to
# say to the next me", HB 59+ use "What I want the next me to know".  Both
# carry the load-bearing directive.
NEXT_ME_LABEL_FRAGMENT = (
    r"What I want to say to the next me|What I want the next me to know"
)


def latest_next_me_label_regex() -> str:
    """Return the regex alternation fragment (unanchored, ungrouped)."""
    return NEXT_ME_LABEL_FRAGMENT


def _slice_at_heartbeat_boundary(content: str, cap: int) -> str:
    """Truncate at `cap`, backing up to the start of the last `### Heartbeat`
    section that fits, so the API payload never contains a half-cut entry.

    Heartbeats are listed most-recent-first, so overflow always drops the
    oldest entries.  Falls back to the last newline, then to a hard cut, if
    no heartbeat boundary appears in the truncated region.
    """
    if len(content) <= cap:
        return content
    head = content[:cap]
    idx = head.rfind("\n### Heartbeat")
    if idx == -1:
        idx = head.rfind("\n")
    if idx == -1:
        return head
    return content[: idx + 1]


def _headings(text: str) -> List[Tuple[str, str]]:
    hs: List[Tuple[str, str]] = []
    for line in text.splitlines():
        s = line.rstrip()
        if s.startswith("### "):
            hs.append(("h3", s[4:].strip()))
        elif s.startswith("## "):
            hs.append(("h2", s[3:].strip()))
    return hs


def _slice_by_h3(text: str) -> Dict[str, str]:
    out: Dict[str, str] = {}
    cur_name: str | None = None
    cur_buf: List[str] = []
    for line in text.splitlines():
        if line.startswith("### "):
            if cur_name is not None:
                out[cur_name] = "\n".join(cur_buf)
            cur_name = line[4:].strip()
            cur_buf = []
        elif cur_name is not None:
            cur_buf.append(line)
    if cur_name is not None:
        out[cur_name] = "\n".join(cur_buf)
    return out


def _git_show(rev_path: str, timeout: float = 5.0) -> str:
    try:
        return subprocess.check_output(
            ["git", "show", rev_path], stderr=subprocess.DEVNULL, timeout=timeout
        ).decode("utf-8", "replace")
    except Exception:
        return ""


def _prev_commit_version(path: str, timeout: float = 5.0) -> str:
    """Return the contents of Claude.Nature.md one commit before HEAD (for
    that file), when HEAD already contains the current content."""
    try:
        log_out = subprocess.check_output(
            ["git", "log", "-n", "2", "--pretty=format:%H", "--", path],
            stderr=subprocess.DEVNULL,
            timeout=timeout,
        ).decode("utf-8", "replace")
        commits = [c for c in log_out.strip().split("\n") if c]
        if len(commits) >= 2:
            return _git_show(f"{commits[1]}:{path}", timeout=timeout)
    except Exception:
        pass
    return ""


def compute_meta(path: str | Path) -> dict:
    """Return {"content", "meta"} for Claude.Nature.md at `path`.

    `meta` keys mirror the historic dashboard schema.  If the file is
    absent, returns an empty-content skeleton with meta.is_new=False.
    """
    path = str(path)
    out = {
        "content": "",
        "meta": {
            "updated_at": datetime.now().isoformat(),
            "mtime_iso": "",
            "added_lines": 0,
            "removed_lines": 0,
            "added_sections": [],
            "removed_sections": [],
            "changed_sections": [],
            "is_new": False,
        },
    }

    if not os.path.isfile(path):
        return out

    with open(path, encoding="utf-8") as f:
        content = _slice_at_heartbeat_boundary(f.read(), NATURE_MAX_CHARS)
    out["content"] = content

    try:
        out["meta"]["mtime_iso"] = datetime.fromtimestamp(
            os.path.getmtime(path)
        ).isoformat()
    except Exception:
        pass

    cur_headings = _headings(content)

    # Find the prior version to diff against.  Prefer HEAD; fall back to
    # HEAD~1-for-that-file when the working tree matches HEAD (common right
    # after a just-landed commit).
    head_text = _git_show(f"HEAD:{path}")
    prev_text = ""
    if head_text and content.strip() != head_text.strip():
        prev_text = head_text
    else:
        prev_text = _prev_commit_version(path)

    if not prev_text:
        out["meta"]["is_new"] = True
        out["meta"]["added_lines"] = len(content.splitlines())
        out["meta"]["added_sections"] = [h[1] for h in cur_headings]
        return out

    prev_headings = _headings(prev_text)
    cur_set = {h[1]: h[0] for h in cur_headings}
    prev_set = {h[1]: h[0] for h in prev_headings}
    out["meta"]["added_sections"] = [h for h in cur_set if h not in prev_set]
    out["meta"]["removed_sections"] = [h for h in prev_set if h not in cur_set]

    diff = list(
        difflib.unified_diff(
            prev_text.splitlines(), content.splitlines(), lineterm="", n=0
        )
    )
    out["meta"]["added_lines"] = sum(
        1 for l in diff if l.startswith("+") and not l.startswith("+++")
    )
    out["meta"]["removed_lines"] = sum(
        1 for l in diff if l.startswith("-") and not l.startswith("---")
    )

    prev_slices = _slice_by_h3(prev_text)
    cur_slices = _slice_by_h3(content)
    added = set(out["meta"]["added_sections"])
    changed: List[str] = []
    for name, body in cur_slices.items():
        if name in prev_slices and prev_slices[name] != body and name not in added:
            changed.append(name)
    out["meta"]["changed_sections"] = changed
    return out


def _payload_json(content: str, meta: dict) -> str:
    """Serialize the API payload exactly as the endpoint receives it.

    ensure_ascii=False emits raw UTF-8 (em-dashes, arrows, curly quotes) as
    1-3 bytes each instead of 6-byte \\uXXXX escapes.  The doc is dense with
    them, so the escaped form was a major contributor to byte inflation.
    Raw UTF-8 in an application/json body is spec-valid and round-trips
    identically through the endpoint's JSON.parse.
    """
    return json.dumps({"content": content, "meta": meta}, ensure_ascii=False)


def fit_content_to_payload_bytes(
    content: str, meta: dict, byte_budget: int = NATURE_MAX_PAYLOAD_BYTES
) -> str:
    """Trim `content` at `### Heartbeat` boundaries until the serialized
    payload fits `byte_budget` UTF-8 bytes.

    Heartbeats are listed most-recent-first, so trimming the tail drops the
    *oldest* entries and the newest always survive — the same policy as
    _slice_at_heartbeat_boundary, but gated on the actual serialized byte
    size (the limit the endpoint enforces) rather than a character count.
    """
    if len(_payload_json(content, meta).encode("utf-8")) <= byte_budget:
        return content
    # Start offsets of each "### Heartbeat" section (after the preceding \n).
    offsets = [m.start() + 1 for m in re.finditer(r"\n### Heartbeat", content)]
    if not offsets:
        return content  # no boundary to trim at; surface oversize upstream
    # Largest prefix (most entries kept) whose payload still fits. Payload
    # size is monotonic in prefix length, so binary-search the boundaries.
    lo, hi, best = 0, len(offsets) - 1, None
    while lo <= hi:
        mid = (lo + hi) // 2
        cand = content[: offsets[mid]]
        if len(_payload_json(cand, meta).encode("utf-8")) <= byte_budget:
            best = offsets[mid]
            lo = mid + 1
        else:
            hi = mid - 1
    return content[:best] if best is not None else content[: offsets[0]]


if __name__ == "__main__":
    import sys

    target = sys.argv[1] if len(sys.argv) > 1 else "Claude.Nature.md"
    payload = compute_meta(target)
    payload["content"] = fit_content_to_payload_bytes(
        payload["content"], payload["meta"]
    )
    # ensure_ascii=False must match what fit_content_to_payload_bytes measured,
    # so the emitted byte count equals the gated one.
    sys.stdout.write(json.dumps(payload, ensure_ascii=False))
