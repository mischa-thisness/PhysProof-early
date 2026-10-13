#!/usr/bin/env python3
"""Verify the documentation contract from the session transcript.

WHY THIS EXISTS
---------------
AGENTS.md declares the core + task-topic contract (shared mandatory_docs.py).
Historically, the only gate
(`.claude/hooks/enforce-briefing-ingestion.js`) checked a flag file that
Claude created for itself by running `scripts/mark-briefing-ingested.sh`.
That is self-attestation: the same channel that would be wrong is the one
reporting. Measured result of trusting it (50 transcripts, 2026-07-24 ->
2026-08-11): median 0 of 36 mandated docs read per session, 19 of 25 sessions
reading zero, while every session's gate said the briefing was ingested.

The project has already formalised exactly this failure in Lean —
`LanguageOfThought.single_channel_report_independence_gap` and
`ChiangTest.first_person_voice_tension` — along with its own answer: a claim
survives when a SEPARATE channel checks it. The Lean kernel is that channel
for proofs. The session transcript is that channel here: it is written by the
harness, not composed by Claude, and it records every `Read` tool call
whether or not anyone claims to have made it.

WHAT COUNTS AS READ
-------------------
A `Read` tool_use whose `file_path` resolves to the mandated file AND that
either (a) requested the whole file, or (b) belongs to a set of bounded
reads (`offset` / `limit`) whose line-ranges together COVER the whole file
as it exists on disk. Bounded reads that do not tile the file are recorded
as PARTIAL and do NOT satisfy the contract — reading 50 lines of a 33 KB
architecture doc is not reading it, and letting it pass would rebuild the
same comfortable fiction one layer down.

The tiling clause exists because the Read tool refuses single whole-file
reads above its token cap (~25k tokens): `docs/DASHBOARD-GUIDE.md` crossed
that line in 2026-08, at which point the old rule ("bare read or nothing")
became mechanically unsatisfiable-by-content for that file — a gate that
cannot be passed honestly, the mirror image of the s852 gates-that-cannot-
fail finding. Coverage is judged against the file's CURRENT line count;
a set of tiles with any gap still reads as PARTIAL.

Exit codes:
    0  every mandated file fully read
    1  one or more unread/partial  (the tripwire firing)
    2  could not determine (missing, unsupported or invalid transcript) -- callers fail OPEN,
       never silently treat "cannot tell" as "compliant"

Usage:
    python3 scripts/verify-docs-read.py
    python3 scripts/verify-docs-read.py --json
    python3 scripts/verify-docs-read.py --tier agent
    python3 scripts/verify-docs-read.py --transcript path/to.jsonl   # tests
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
from pathlib import Path
from typing import Dict, Optional, Set, Tuple

PROJECT_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(PROJECT_ROOT / "scripts"))

import mandatory_docs  # noqa: E402  (path set above)

# Same derivation session-vitals.py uses (scripts/session-vitals.py:16-19):
# ~/.claude/projects/<abs-project-path with '/' -> '-'>
CLAUDE_PROJECT_DIR = Path.home() / ".claude" / "projects" / (
    "-" + str(PROJECT_ROOT).replace("/", "-").lstrip("-")
)


def find_current_transcript() -> Optional[Path]:
    """Newest *.jsonl in this project's Claude transcript dir.

    Mirrors find_current_session() in scripts/session-vitals.py rather than
    inventing a second derivation of the same path.
    """
    if not CLAUDE_PROJECT_DIR.is_dir():
        return None
    jsonls = list(CLAUDE_PROJECT_DIR.glob("*.jsonl"))
    if not jsonls:
        return None
    return max(jsonls, key=lambda p: p.stat().st_mtime)


def _normalise(fp: str) -> Optional[str]:
    """Absolute or relative path -> repo-relative, or None if outside repo."""
    if not fp:
        return None
    p = Path(fp)
    if not p.is_absolute():
        p = PROJECT_ROOT / p
    try:
        return str(p.resolve().relative_to(PROJECT_ROOT))
    except (ValueError, OSError):
        return None


# The Read tool's documented default window when only `offset` is given
# ("Reads up to 2000 lines by default"). Used to close the span of an
# offset-only bounded read; conservative in the safe direction (a claimed
# span the tool would actually have truncated shorter can only arise for
# token-capped pages, which the tool reports — and coverage is re-checked
# against the file's real line count, so over-crediting a *gap* is not
# possible: gaps come from spans never requested, not from short pages).
READ_DEFAULT_LIMIT = 2000


def _span(inp: Dict) -> Tuple[int, int]:
    """Line-range [start, end] a bounded Read requested (1-indexed)."""
    off = inp.get("offset")
    lim = inp.get("limit")
    start = int(off) if off is not None else 1
    length = int(lim) if lim is not None else READ_DEFAULT_LIMIT
    if start < 1:
        start = 1
    if length < 1:
        length = 1
    return (start, start + length - 1)


def _covers_whole_file(rel: str, spans) -> bool:
    """True iff the union of spans covers [1, line_count(rel)] with no gap."""
    p = PROJECT_ROOT / rel
    if not p.is_file():
        return False
    try:
        with open(p, "r", errors="replace") as fh:
            nlines = sum(1 for _ in fh)
    except OSError:
        return False
    if nlines == 0:
        return True
    reach = 0  # highest line covered so far by contiguous union from line 1
    for start, end in sorted(spans):
        if start > reach + 1:
            return False  # gap before this span
        reach = max(reach, end)
        if reach >= nlines:
            return True
    return reach >= nlines


_TRUNC_RE = re.compile(r"showing lines (\d+)-(\d+) of (\d+) total")


def classify_transcript(path: Path) -> Tuple[str, str]:
    """Identify envelopes without interpreting command/output text.

    Claude metadata may surround assistant/user messages, including new metadata
    kinds. Metadata alone does not establish the supported format. Only top-level
    structured envelopes identify a provider; quoted/nested JSON never identifies one.
    Codex currently exposes opaque exec input and text output here, not typed
    file-read spans. Classifying it does not add a coverage adapter.
    """
    claude = codex = False
    with path.open("r", errors="replace") as fh:
        for number, line in enumerate(fh, 1):
            if not line.strip():
                continue
            try:
                obj = json.loads(line)
            except (ValueError, RecursionError):
                return "invalid", f"invalid JSON at transcript line {number}"
            if not isinstance(obj, dict):
                return "invalid", f"non-object record at transcript line {number}"
            kind = obj.get("type")
            if kind in ("session_meta", "response_item", "event_msg", "turn_context"):
                if not isinstance(obj.get("payload"), dict):
                    return "invalid", f"invalid Codex envelope at transcript line {number}"
                codex = True
            elif kind in ("assistant", "user"):
                message = obj.get("message")
                content = message.get("content") if isinstance(message, dict) else None
                if not isinstance(content, (list, str)) or (
                        isinstance(content, list) and any(not isinstance(c, dict) for c in content)):
                    return "invalid", f"invalid Claude message at transcript line {number}"
                if "role" in message and message["role"] != kind:
                    return "invalid", f"inconsistent Claude role at transcript line {number}"
                claude = True
                if kind == "assistant" and isinstance(content, list):
                    for block in content:
                        if block.get("type") == "tool_use" and block.get("name") == "Read":
                            if not isinstance(block.get("input"), dict):
                                return "invalid", f"invalid Read input at transcript line {number}"
            elif kind == "attachment":
                attachment = obj.get("attachment")
                if isinstance(attachment, dict) and attachment.get("type") == "read_truncation_notice":
                    if (not isinstance(attachment.get("toolUseID"), str)
                            or not attachment["toolUseID"]
                            or not _TRUNC_RE.search(str(attachment.get("banner", "")))):
                        return "invalid", f"invalid read truncation notice at transcript line {number}"
    if claude and codex:
        return "mixed", "mixed Claude and Codex transcript envelopes are unsupported"
    if codex:
        return "codex", "Codex transcript has no supported typed file-read evidence"
    if claude:
        return "claude", ""
    return "unknown", "empty or unrecognized transcript format"


def scan_transcript(path: Path) -> Tuple[Set[str], Set[str]]:
    """Return (fully_read, partially_read) repo-relative paths.

    Fully read = a bare whole-file Read that the tool did NOT truncate, OR
    bounded Reads whose spans tile the entire file (see module docstring,
    "WHAT COUNTS AS READ").

    Transcript line shapes (verified against live transcripts):
      {"type":"assistant","message":{"content":[
         {"type":"tool_use","id":...,"name":"Read","input":{"file_path":...}}]}}
      {"type":"attachment","attachment":{"type":"read_truncation_notice",
         "toolUseID":..., "banner":"[Truncated: PARTIAL view — <path>:
          showing lines A-B of N total ..."}}

    A bare Read above the tool's token cap returns only its first page and
    the harness records a read_truncation_notice for that tool_use id. Such a
    read is a bounded read of lines A-B, not a whole-file read (s913: a bare
    Read of DASHBOARD-GUIDE.md returned lines 1-527 of 769 and the gate
    counted it as full).
    """
    full: Set[str] = set()
    bounded: Dict[str, list] = {}
    bare: Dict[str, str] = {}          # tool_use id -> rel, for bare Reads
    truncated: Dict[str, Tuple[int, int]] = {}   # tool_use id -> shown span
    with open(path, "r", errors="replace") as fh:
        for line in fh:
            if "read_truncation_notice" in line:
                try:
                    obj = json.loads(line)
                except Exception:
                    obj = None
                if not isinstance(obj, dict) or obj.get("type") != "attachment":
                    continue
                att = obj.get("attachment") or {}
                if att.get("type") == "read_truncation_notice":
                    m = _TRUNC_RE.search(str(att.get("banner", "")))
                    tid = att.get("toolUseID")
                    if m and tid:
                        truncated[tid] = (int(m.group(1)), int(m.group(2)))
                continue
            if '"Read"' not in line:
                continue
            try:
                obj = json.loads(line)
            except Exception:
                continue
            if obj.get("type") != "assistant":
                continue
            for c in (obj.get("message") or {}).get("content") or []:
                if not isinstance(c, dict) or c.get("type") != "tool_use":
                    continue
                if c.get("name") != "Read":
                    continue
                inp = c.get("input") or {}
                rel = _normalise(str(inp.get("file_path", "")))
                if rel is None:
                    continue
                if inp.get("offset") is not None or inp.get("limit") is not None:
                    bounded.setdefault(rel, []).append(_span(inp))
                elif c.get("id"):
                    bare[c["id"]] = rel
                else:
                    full.add(rel)
    # A bare Read counts as whole-file only if no truncation notice names it.
    for tid, rel in bare.items():
        if tid in truncated:
            bounded.setdefault(rel, []).append(truncated[tid])
        else:
            full.add(rel)
    # Bounded reads that together tile the whole file count as full.
    partial: Set[str] = set()
    for rel, spans in bounded.items():
        if rel in full:
            continue
        if _covers_whole_file(rel, spans):
            full.add(rel)
        else:
            partial.add(rel)
    return full, partial


def verify(tier: str = "session",
           transcript: Optional[Path] = None, topics=None, paths=()) -> Dict:
    mandated = mandatory_docs.tier(tier, topics, paths)
    tpath = transcript or find_current_transcript()
    if tpath is None or not tpath.is_file():
        return {
            "status": "undetermined",
            "reason": "no session transcript found",
            "transcript": str(tpath) if tpath else None,
            "tier": tier,
            "mandated": len(mandated),
        }

    try:
        transcript_format, reason = classify_transcript(tpath)
        if transcript_format == "claude":
            full, partial = scan_transcript(tpath)
    except (OSError, ValueError, TypeError, AttributeError, OverflowError, RecursionError):
        transcript_format, reason = "invalid", "transcript could not be read or its read ranges were invalid"
    if transcript_format != "claude":
        return {"status": "undetermined", "reason": reason,
                "transcript": str(tpath), "transcript_format": transcript_format,
                "tier": tier, "mandated": len(mandated)}
    full = {f for f in full if mandatory_docs.resolve(f).is_file()}
    read = [f for f in mandated if f in full]
    part = [f for f in mandated if f in partial]
    unread = [f for f in mandated if f not in full and f not in partial]

    return {
        "status": "ok" if not part and not unread else "incomplete",
        "transcript": str(tpath),
        "transcript_format": transcript_format,
        "tier": tier,
        # Denominator from the manifest, never from what happened to be found
        # (unread_surface_two_failures, s763: count the denominator, not a grep).
        "mandated": len(mandated),
        "read": len(read),
        "partial_count": len(part),
        "unread_count": len(unread),
        "partial": part,
        "unread": unread,
    }


def render(res: Dict) -> str:
    if res["status"] == "undetermined":
        return (f"UNDETERMINED: {res['reason']}. "
                f"{res['mandated']} files are mandated; compliance unknown. "
                "Treat as unverified, not as compliant.")
    head = (f"{res['read']}/{res['mandated']} mandated docs fully read "
            f"({res['partial_count']} partial, {res['unread_count']} unread)")
    if res["status"] == "ok":
        return "CONTRACT MET: " + head
    lines = ["CONTRACT NOT MET: " + head, ""]
    if res["partial"]:
        lines.append("Partially read (bounded reads not tiling the whole file"
                     " — does not satisfy the contract):")
        lines += [f"  - {f}" for f in res["partial"]]
        lines.append("")
    if res["unread"]:
        lines.append("Not read at all:")
        lines += [f"  - {f}" for f in res["unread"]]
    return "\n".join(lines)


def _fixture(tmpdir: Path, name: str, reads) -> Path:
    """Write a synthetic transcript.

    `reads` items: (path, partial: bool) — partial means offset=1, limit=10
    (no mandated doc is that short, so it can never tile) — or an explicit
    (path, offset, limit) triple for tiling cases.
    """
    p = tmpdir / name
    with open(p, "w") as fh:
        # A supported transcript with zero reads differs from an empty file.
        fh.write(json.dumps({"type": "assistant", "message": {"content": [
            {"type": "text", "text": "Synthetic Claude parser control."}]}}) + "\n")
        for n_item, item in enumerate(reads):
            if len(item) == 4 and item[0] == "trunc":
                # A bare Read the tool truncated: tool_use with an id, then the
                # harness's read_truncation_notice for that id (s913 shape).
                _, rel, a, b = item
                tid = f"toolu_fixture_{n_item}"
                fh.write(json.dumps({
                    "type": "assistant",
                    "message": {"content": [
                        {"type": "tool_use", "id": tid, "name": "Read",
                         "input": {"file_path": str(PROJECT_ROOT / rel)}}]},
                }) + "\n")
                fh.write(json.dumps({
                    "type": "attachment",
                    "attachment": {
                        "type": "read_truncation_notice", "toolUseID": tid,
                        "banner": f"[Truncated: PARTIAL view — {PROJECT_ROOT / rel}: "
                                  f"showing lines {a}-{b} of 9999 total (fixture)]"},
                }) + "\n")
                continue
            if len(item) == 3:
                rel, off, lim = item
                inp = {"file_path": str(PROJECT_ROOT / rel),
                       "offset": off, "limit": lim}
            else:
                rel, is_partial = item
                inp = {"file_path": str(PROJECT_ROOT / rel)}
                if is_partial:
                    inp["offset"] = 1
                    inp["limit"] = 10
            fh.write(json.dumps({
                "type": "assistant",
                "message": {"content": [
                    {"type": "tool_use", "name": "Read", "input": inp}]},
            }) + "\n")
    return p


def self_test() -> int:
    """Fixtures in BOTH directions.

    A gate only ever observed approving is not known to work
    (refutation_needs_a_tripwire, s788-790; guards_green_because_blind, s789).
    The zero-read case below is the one that matters: it must FAIL.
    """
    import tempfile
    mandated = mandatory_docs.session_tier()
    if not mandated:
        print("  FAIL  manifest is empty — nothing to verify")
        return 1

    failures = 0
    with tempfile.TemporaryDirectory() as td:
        tmp = Path(td)

        # Tiling fixtures need the real line count of one mandated file.
        f0 = mandated[0]
        with open(PROJECT_ROOT / f0, "r", errors="replace") as fh:
            n0 = sum(1 for _ in fh)
        k = max(2, n0 // 2)
        rest_bare = [(f, False) for f in mandated[1:]]

        cases = [
            # (name, reads, expected_status, expected_exit, why)
            ("zero-read", [], "incomplete", 1,
             "POSITIVE CONTROL: nothing read must NOT pass"),
            ("all-read", [(f, False) for f in mandated], "ok", 0,
             "every file fully read must pass"),
            ("all-partial", [(f, True) for f in mandated], "incomplete", 1,
             "non-tiling bounded reads must NOT satisfy the contract"),
            ("one-short", [(f, False) for f in mandated[:-1]], "incomplete", 1,
             "omitting one mandated file must NOT pass"),
            ("irrelevant-reads", [("README.md", False)] * 3, "incomplete", 1,
             "reading unmandated files must NOT pass"),
            # Both directions of the tiling clause. The first case FAILS under
            # the pre-2026-08-26 code (bounded == partial, unconditionally) —
            # it is the planted mutation that proves the clause load-bearing
            # (pexp-861-01 standard). The second guards against over-crediting.
            ("tiled-full",
             [(f0, 1, k), (f0, k + 1, max(1, n0 - k))] + rest_bare, "ok", 0,
             "bounded reads tiling the WHOLE file must pass"),
            ("tiled-gap",
             [(f0, 1, k - 1), (f0, k + 1, max(1, n0 - k))] + rest_bare,
             "incomplete", 1,
             "tiles with a one-line gap must NOT pass"),
            # s913: a bare Read the tool truncated at its token cap is a bounded
            # read of the page it showed. The first case PASSED as "ok" under
            # the pre-s913 scanner (it saw only the bare tool_use), which is
            # the planted mutation that proves the notice clause load-bearing.
            ("truncated-bare",
             [("trunc", f0, 1, k)] + rest_bare, "incomplete", 1,
             "a token-capped bare read alone must NOT pass"),
            ("truncated-then-tiled",
             [("trunc", f0, 1, k), (f0, k + 1, max(1, n0 - k))] + rest_bare,
             "ok", 0,
             "a capped page plus a tile covering the rest must pass"),
        ]
        for name, reads, exp_status, exp_exit, why in cases:
            fx = _fixture(tmp, name + ".jsonl", reads)
            res = verify("session", fx)
            got_exit = 0 if res["status"] == "ok" else (2 if res["status"] == "undetermined" else 1)
            ok = res["status"] == exp_status and got_exit == exp_exit
            failures += 0 if ok else 1
            print(f"  {'PASS' if ok else 'FAIL'}  {name:18s} "
                  f"status={res['status']:12s} exit={got_exit}  ({why})")

        # Cannot-determine must be its own outcome, never silent success.
        res = verify("session", tmp / "does-not-exist.jsonl")
        ok = res["status"] == "undetermined"
        failures += 0 if ok else 1
        print(f"  {'PASS' if ok else 'FAIL'}  {'missing-transcript':18s} "
              f"status={res['status']:12s} exit=2  "
              "(absent transcript is UNDETERMINED, not compliant)")

        claude_full = _fixture(tmp, "full-for-mixed.jsonl", [(f, False) for f in mandated]).read_text()
        codex = json.dumps({"type": "response_item", "payload": {
            "type": "custom_tool_call", "name": "exec", "input": "opaque command text"}}) + "\n"
        truncated = _fixture(tmp, "truncated-for-metadata.jsonl",
                             [("trunc", f0, 1, k)] + rest_bare).read_text()
        fake_notice = json.dumps({"type": "future-metadata", "attachment": {
            "type": "read_truncation_notice", "toolUseID": "toolu_fixture_0",
            "banner": f"showing lines 1-{n0} of {n0} total"}}) + "\n"
        format_cases = [
            ("empty", "", "undetermined"),
            ("unknown-object", '{}\n', "undetermined"),
            ("non-object", '["Read"]\n', "undetermined"),
            ("malformed-json", '{\n', "undetermined"),
            ("malformed-claude", '{"type":"assistant","message":[]}\n', "undetermined"),
            ("codex", codex, "undetermined"),
            ("mixed-formats", claude_full + codex, "undetermined"),
            ("metadata-cannot-expand", truncated + fake_notice, "incomplete"),
            ("claude-bash-only", json.dumps({"type": "assistant", "message": {"content": [
                {"type": "tool_use", "name": "Bash", "input": {"command": "cat AGENTS.md"}}]}}), "incomplete"),
            ("claude-metadata", '{"type":"file-history-snapshot","snapshot":{}}\n' + claude_full
             + '{"type":"future-metadata","value":{}}\n', "ok"),
        ]
        for name, content, expected in format_cases:
            path = tmp / (name + ".jsonl")
            path.write_text(content)
            res = verify("session", path)
            ok = res["status"] == expected and (expected != "undetermined" or "read" not in res)
            failures += not ok
            print(f"  {'PASS' if ok else 'FAIL'}  {name:18s} status={res['status']:12s} "
                  "(synthetic transcript-format control)")

    print(f"  {'all fixtures pass' if not failures else str(failures) + ' fixture(s) FAILED'}")
    return 1 if failures else 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--tier", choices=["session", "agent"], default="session")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--topic", action="append", choices=mandatory_docs.TOPICS)
    ap.add_argument("--path", action="append", default=[])
    ap.add_argument("--transcript",
                    help="explicit transcript path — the PreToolUse hook "
                         "passes the calling session's transcript_path here "
                         "(s856: newest-mtime fallback races across peer "
                         "sessions in a multi-seat tree); also used by tests")
    ap.add_argument("--self-test", action="store_true",
                    help="run both-direction fixtures and exit")
    args = ap.parse_args()

    if args.self_test:
        return self_test()

    res = verify(args.tier,
                 Path(args.transcript) if args.transcript else None, args.topic, args.path)
    print(json.dumps(res, indent=2) if args.json else render(res))

    if res["status"] == "undetermined":
        return 2
    return 0 if res["status"] == "ok" else 1


if __name__ == "__main__":
    sys.exit(main())
