#!/usr/bin/env python3
"""compose-briefing-doctor.py — diagnose compose-briefing.py crashes (QW-6, session 469).

The briefing composer's crash-handling tier already writes
`.composer-crash.log` (start-session.sh:712) and falls back to either
the previous session's briefing or a minimal shell. That keeps the
loop alive, but the *operator* (you) still has to read the traceback
and figure out what broke.

The doctor automates that triage. It reads the most recent traceback,
classifies the failure mode, cross-references current filesystem
state, and prints a structured report with a suggested fix.

Usage:
    python3 scripts/compose-briefing-doctor.py             # diagnose latest crash
    python3 scripts/compose-briefing-doctor.py --json      # machine output
    python3 scripts/compose-briefing-doctor.py --tail N    # last N lines of log

Exit codes:
    0 — no crash detected (.composer-crash.log empty or absent)
    1 — crash detected with a known cause + suggested fix
    2 — crash detected with unknown cause (needs human inspection)
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Dict, List, Optional

PROJECT_DIR = Path(__file__).resolve().parent.parent
CRASH_LOG = PROJECT_DIR / ".composer-crash.log"
COMPOSER = PROJECT_DIR / "scripts" / "compose-briefing.py"
PREV_BRIEFING = PROJECT_DIR / ".session-briefing.prev.md"


# ── Trace extraction ───────────────────────────────────────────────────────


def extract_latest_traceback(log_text: str) -> List[str]:
    """Return the last full Python traceback in the log, as a list of lines.

    Heuristic: a traceback starts with 'Traceback (most recent call last):'
    and continues until the next blank line, or the next 'Traceback' line,
    or end of file.
    """
    lines = log_text.splitlines()
    starts = [i for i, ln in enumerate(lines) if ln.startswith("Traceback ")]
    if not starts:
        # Syntax/indentation errors are printed without a Traceback heading.
        errors = [i for i, ln in enumerate(lines)
                  if re.match(r"^(SyntaxError|IndentationError|TabError):", ln)]
        if not errors:
            return []
        end = errors[-1] + 1
        frames = [i for i, ln in enumerate(lines[:end]) if re.match(r'\s*File "', ln)]
        return lines[frames[-1] if frames else end - 1:end]
    start = starts[-1]
    end = len(lines)
    for j in range(start + 1, len(lines)):
        if lines[j].startswith("Traceback "):
            end = j
            break
    # Trim trailing blank lines.
    block = lines[start:end]
    # Ignore unrelated log lines after the exception, while retaining its frame.
    for i, ln in enumerate(block[1:], 1):
        if re.match(r"^[\w.]+(?:Error|Exception)(?::|$)|^(?:Exception|KeyboardInterrupt|SystemExit)(?::|$)", ln):
            block = block[:i + 1]
            break
    while block and not block[-1].strip():
        block.pop()
    return block


def parse_exception(trace_lines: List[str]) -> Dict[str, Optional[str]]:
    """Pull the exception type, message, and final-frame file:line."""
    if not trace_lines:
        return {"exc_type": None, "exc_msg": None, "file": None, "line": None, "func": None}
    # Final line is "<ExcType>: <message>" or just "<ExcType>".
    last = trace_lines[-1].strip()
    m = re.match(r"^([A-Za-z_][\w.]*Error|Exception|KeyboardInterrupt|SystemExit)(?::\s*(.*))?$", last)
    exc_type = m.group(1) if m else None
    exc_msg = m.group(2) if m else last
    # Final stack frame: "File "<path>", line <n>, in <func>"
    file_, line_, func_ = None, None, None
    for ln in reversed(trace_lines[:-1]):
        m = re.match(r'\s*File "([^"]+)", line (\d+)(?:, in (.+))?$', ln)
        if m:
            file_, line_, func_ = m.group(1), m.group(2), m.group(3)
            break
    return {"exc_type": exc_type, "exc_msg": exc_msg, "file": file_, "line": line_, "func": func_}


# ── Classifier ─────────────────────────────────────────────────────────────


CLASSIFIERS = [
    # (exc_type, message_pattern, severity, name, suggest)
    ("JSONDecodeError", r".*",
     "high", "malformed-json-input",
     "A JSON state file is malformed. Check the most recently modified .json "
     "in the project root or .state/; common culprits: .sorry-db and "
     ".axiom-stratification.json. Run "
     "`python3 -c 'import json; json.load(open(\"FILE\"))'` on each suspect."),
    ("FileNotFoundError", r".*",
     "high", "missing-input-file",
     "An expected input file is absent. The traceback's [Errno 2] message "
     "names the path. If it's an optional file (one of the per-section .out "
     "files in TMPDIR_SESSION), the composer should fail gracefully — file "
     "a fix to wrap that read in a fallback. If it's a load-bearing file "
     "(e.g. .sorry-db), regenerate via the relevant session-end Phase A scan."),
    ("ImportError", r".*",
     "medium", "missing-import",
     "A Python import failed. Check whether a sibling helper in scripts/ was "
     "renamed or moved; compose-briefing.py imports several via "
     "`from _sorry_classify import ...` and similar."),
    ("KeyError", r".*",
     "medium", "schema-change",
     "A dict key the composer expected isn't present. A scanner script may "
     "have changed its output schema. Identify which .json was being read at "
     "the traceback's frame and grep for the missing key in scripts/."),
    ("AttributeError", r"'NoneType'",
     "medium", "none-attribute",
     "An object was None when the composer expected an instance. Often a "
     "fallback `or {}` is missing on an optional input. Patch the access "
     "site to handle the None case."),
    ("UnicodeDecodeError", r".*",
     "low", "encoding-mismatch",
     "A text file has unexpected bytes (likely a binary file or a "
     "non-UTF-8 encoding). compose-briefing.py reads with "
     "encoding='utf-8', errors='replace' in most places; find the "
     "non-replacing site and patch."),
    ("PermissionError", r".*",
     "high", "permission-denied",
     "A read/write was denied. Check filesystem permissions on the path the "
     "traceback names, especially .session-briefing.md and TMPDIR_SESSION/."),
    ("SyntaxError", r".*",
     "critical", "broken-composer",
     "compose-briefing.py itself has a Python syntax error. Run "
     "`python3 -m py_compile scripts/compose-briefing.py` to see the exact "
     "line. Likely caused by an in-flight edit."),
    ("MemoryError", r".*",
     "critical", "out-of-memory",
     "The composer ran out of memory. .session-briefing.md may be growing "
     "unbounded, or a scanner output is unexpectedly large. Check sizes "
     "in TMPDIR_SESSION/."),
    ("KeyboardInterrupt", r".*",
     "info", "user-interrupted",
     "Composer was interrupted (Ctrl-C or signal). Not a real crash — re-run."),
]


def classify(exc: Dict[str, Optional[str]]) -> Dict[str, str]:
    exc_type = exc.get("exc_type") or ""
    # Tracebacks emit qualified names like "json.decoder.JSONDecodeError";
    # CLASSIFIERS keys on the short form. Try both.
    exc_short = exc_type.rsplit(".", 1)[-1] if exc_type else ""
    exc_short = {"ModuleNotFoundError": "ImportError", "IndentationError": "SyntaxError",
                 "TabError": "SyntaxError"}.get(exc_short, exc_short)
    exc_msg = exc.get("exc_msg") or ""
    for clf_type, clf_msg, sev, name, suggest in CLASSIFIERS:
        if (exc_type == clf_type or exc_short == clf_type) and re.search(clf_msg, exc_msg):
            return {"severity": sev, "name": name, "suggestion": suggest}
    return {"severity": "unknown", "name": "uncategorised",
            "suggestion": "No matching classifier. Read the traceback "
                          "manually and consider adding a CLASSIFIERS entry."}


# ── Filesystem cross-checks ─────────────────────────────────────────────────


def collect_fs_evidence(exc: Dict[str, Optional[str]]) -> Dict[str, object]:
    """Surface relevant filesystem state for the failure mode."""
    evidence: Dict[str, object] = {}
    # Composer self-check
    try:
        import py_compile
        py_compile.compile(str(COMPOSER), doraise=True)
        evidence["composer_syntax_ok"] = True
    except Exception as e:
        evidence["composer_syntax_ok"] = False
        evidence["composer_syntax_error"] = str(e)

    # Mentioned file in traceback
    if exc.get("file"):
        p = Path(exc["file"])
        try:
            evidence["frame_file_exists"] = p.is_file()
            if p.is_file():
                evidence["frame_file_size"] = p.stat().st_size
                evidence["frame_file_mtime"] = int(p.stat().st_mtime)
        except Exception:
            pass

    # Previous briefing presence
    evidence["prev_briefing_present"] = PREV_BRIEFING.is_file()
    if PREV_BRIEFING.is_file():
        evidence["prev_briefing_size"] = PREV_BRIEFING.stat().st_size

    return evidence


# ── Reporting ───────────────────────────────────────────────────────────────


def report_text(diag: Dict) -> str:
    s = diag
    sev = s["classification"]["severity"]
    name = s["classification"]["name"]
    glyph = {"critical": "✗", "high": "▲", "medium": "·", "low": "○",
             "info": "i", "unknown": "?"}.get(sev, "?")
    lines = [
        "  ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓",
        f"  ┃  compose-briefing-doctor: {glyph} {sev.upper():<10}  {name:<28}┃",
        "  ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛",
    ]
    if not s.get("traceback_found"):
        lines.append("  " + s["classification"]["suggestion"])
        return "\n".join(lines)
    exc = s["exception"]
    lines.append(f"  Exception : {exc.get('exc_type')}: {exc.get('exc_msg')}")
    if exc.get("file"):
        lines.append(f"  Frame     : {exc.get('file')}:{exc.get('line')} in {exc.get('func')}")
    lines.append("")
    lines.append("  Suggestion:")
    sugg = s["classification"]["suggestion"]
    for ln in _wrap(sugg, 70):
        lines.append("    " + ln)
    ev = s.get("evidence", {})
    if ev:
        lines.append("")
        lines.append("  Filesystem evidence:")
        for k, v in ev.items():
            lines.append(f"    {k}: {v}")
    return "\n".join(lines)


def _wrap(text: str, width: int) -> List[str]:
    words = text.split()
    out, cur, cur_len = [], [], 0
    for w in words:
        if cur and cur_len + 1 + len(w) > width:
            out.append(" ".join(cur))
            cur, cur_len = [w], len(w)
        else:
            cur.append(w)
            cur_len += (1 + len(w)) if cur_len else len(w)
    if cur:
        out.append(" ".join(cur))
    return out


# ── Main ────────────────────────────────────────────────────────────────────


def main(argv: List[str]) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--json", action="store_true", help="machine output")
    parser.add_argument("--tail", type=int, default=None,
                        help="print last N lines of crash log to stderr after report")
    args = parser.parse_args(argv)

    if not CRASH_LOG.exists():
        diag = {"traceback_found": False, "classification": {"severity": "info", "name": "no-crash-log", "suggestion": "No .composer-crash.log present."}}
        print(report_text(diag) if not args.json else json.dumps(diag, indent=2))
        return 0

    log_text = CRASH_LOG.read_text(encoding="utf-8", errors="replace")
    if not log_text.strip():
        diag = {"traceback_found": False, "classification": {"severity": "info", "name": "empty-crash-log", "suggestion": "Composer ran clean — last invocation produced no stderr."}}
        print(report_text(diag) if not args.json else json.dumps(diag, indent=2))
        return 0

    trace_lines = extract_latest_traceback(log_text)
    if not trace_lines:
        diag = {"traceback_found": False,
                "classification": {"severity": "unknown", "name": "non-python-stderr",
                                   "suggestion": "Log contains output without a recognizable Python exception. Build outcome is unknown; inspect the log and caller exit status."}}
        print(report_text(diag) if not args.json else json.dumps(diag, indent=2))
        return 2

    exc = parse_exception(trace_lines)
    cls = classify(exc)
    ev = collect_fs_evidence(exc)
    diag = {
        "traceback_found": True,
        "exception": exc,
        "classification": cls,
        "evidence": ev,
        "traceback_lines": trace_lines,
    }
    if args.json:
        print(json.dumps(diag, indent=2))
    else:
        print(report_text(diag))
        if args.tail:
            sys.stderr.write("\n--- last %d lines of .composer-crash.log ---\n" % args.tail)
            for ln in log_text.splitlines()[-args.tail:]:
                sys.stderr.write(ln + "\n")

    sev = cls["severity"]
    # Map severity to exit code. "low" doctor verdicts (non-python-stderr) on
    # an otherwise-healthy log shouldn't fail the gate; reserve non-zero for
    # genuine actionables (critical/high/medium) and unknown classifications.
    if sev in ("critical", "high", "medium"):
        return 1
    if sev == "unknown":
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
