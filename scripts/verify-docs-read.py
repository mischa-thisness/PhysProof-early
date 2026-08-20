#!/usr/bin/env python3
"""Verify the documentation contract from the session transcript.

WHY THIS EXISTS
---------------
CLAUDE.md declares the `docs/` contract MANDATORY. Until now the only gate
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
requested the whole file. A bounded read (`offset` / `limit`) is recorded as
PARTIAL and does NOT satisfy the contract — reading 50 lines of a 33 KB
architecture doc is not reading it, and letting it pass would rebuild the
same comfortable fiction one layer down.

Exit codes:
    0  every mandated file fully read
    1  one or more unread/partial  (the tripwire firing)
    2  could not determine (no transcript found) -- callers must fail OPEN,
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


def scan_transcript(path: Path) -> Tuple[Set[str], Set[str]]:
    """Return (fully_read, partially_read) repo-relative paths.

    Transcript line shape (verified against live transcripts):
      {"type":"assistant","message":{"content":[
         {"type":"tool_use","name":"Read","input":{"file_path":...}}]}}
    """
    full: Set[str] = set()
    partial: Set[str] = set()
    with open(path, "r", errors="replace") as fh:
        for line in fh:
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
                    partial.add(rel)
                else:
                    full.add(rel)
    # A later full read supersedes an earlier partial one.
    return full, (partial - full)


def verify(tier: str = "session",
           transcript: Optional[Path] = None) -> Dict:
    mandated = mandatory_docs.tier(tier)
    tpath = transcript or find_current_transcript()
    if tpath is None or not tpath.is_file():
        return {
            "status": "undetermined",
            "reason": "no session transcript found",
            "transcript": str(tpath) if tpath else None,
            "tier": tier,
            "mandated": len(mandated),
        }

    full, partial = scan_transcript(tpath)
    read = [f for f in mandated if f in full]
    part = [f for f in mandated if f in partial]
    unread = [f for f in mandated if f not in full and f not in partial]

    return {
        "status": "ok" if not part and not unread else "incomplete",
        "transcript": str(tpath),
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
        lines.append("Partially read (offset/limit — does not satisfy the contract):")
        lines += [f"  - {f}" for f in res["partial"]]
        lines.append("")
    if res["unread"]:
        lines.append("Not read at all:")
        lines += [f"  - {f}" for f in res["unread"]]
    return "\n".join(lines)


def _fixture(tmpdir: Path, name: str, reads) -> Path:
    """Write a synthetic transcript. `reads` is a list of (path, partial)."""
    p = tmpdir / name
    with open(p, "w") as fh:
        for rel, is_partial in reads:
            inp = {"file_path": str(PROJECT_ROOT / rel)}
            if is_partial:
                inp["offset"] = 1
                inp["limit"] = 50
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

        cases = [
            # (name, reads, expected_status, expected_exit, why)
            ("zero-read", [], "incomplete", 1,
             "POSITIVE CONTROL: nothing read must NOT pass"),
            ("all-read", [(f, False) for f in mandated], "ok", 0,
             "every file fully read must pass"),
            ("all-partial", [(f, True) for f in mandated], "incomplete", 1,
             "offset/limit reads must NOT satisfy the contract"),
            ("one-short", [(f, False) for f in mandated[:-1]], "incomplete", 1,
             "39 of 40 must NOT pass"),
            ("irrelevant-reads", [("README.md", False)] * 3, "incomplete", 1,
             "reading unmandated files must NOT pass"),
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

    print(f"  {'all fixtures pass' if not failures else str(failures) + ' fixture(s) FAILED'}")
    return 1 if failures else 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--tier", choices=["session", "agent"], default="session")
    ap.add_argument("--json", action="store_true")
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
                 Path(args.transcript) if args.transcript else None)
    print(json.dumps(res, indent=2) if args.json else render(res))

    if res["status"] == "undetermined":
        return 2
    return 0 if res["status"] == "ok" else 1


if __name__ == "__main__":
    sys.exit(main())
