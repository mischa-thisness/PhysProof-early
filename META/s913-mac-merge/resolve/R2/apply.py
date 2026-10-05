#!/usr/bin/env python3
"""R2 apply — history-bearing stores, runtime files and the session number for the
s913 Mac-line merge, under the owner decision of 2026-10-04 ("Mac numbers stand";
the Linux seat's open session, working label 913, is recorded as session 917).

Author: Claude Fable (Linux seat), unit R2.

WHAT IT DOES
  Builds the merged content of every in-scope NON-CODE tracked file from
    BASE    93871365e   (merge base, local session 912's last commit)
    OURS    fa82c1040   (local main)
    THEIRS2 39e63df19   (sourcehut/main, Mac sessions 913..916 closed)
    CODEX   d9a7e1e9b   (Mac branch, brought in by owner decision 2)
    MAIN    the LIVE main checkout's working files, read at run time (--main)
  and checks, before writing anything, that every record of every input is present
  in the merged store exactly once (modulo the stated re-keys).

MODES
  default (dry run)   python3 apply.py --out SCRATCH [--worktree W]
        writes ONLY under SCRATCH:  tree/<path> (built files; with --full-tree also
        the blob copies), CHECK.out, MANIFEST.tsv, COUNTS.tsv, snapshot-main.json,
        activity-rewrites.tsv, landing-notes.tsv.  --worktree is only READ here.
  apply               python3 apply.py --apply --worktree W [--out DIR] [--stage]
        same build + checks; if every check passes, writes the planned files into
        W (the merge worktree). Refuses to write into --main. --stage additionally
        runs `git -C W add -- <written paths>` (off by default).
  --verify-snapshot S python3 apply.py --verify-snapshot S/snapshot-main.json
        read-only: says which main-checkout inputs changed since snapshot S.
  --tail-since S      python3 apply.py --tail-since S/snapshot-main.json --out DIR
        read-only on main: writes DIR/activity.log.tail = the lines the main
        checkout's activity.log gained after snapshot S, with the same session-marker
        rule applied, so the landing step can append them to the landed log.
        --log-file F reads the set-aside copy F instead (LANDING.md step 3).

.session-number IS NEVER WRITTEN by this script, in any mode: the merge commit keeps
THEIRS2's blob (916 = the last CLOSED session of the merged history); 917 goes into
the MAIN checkout's working tree at landing (see LANDING.md). The script only checks
that the worktree copy is THEIRS2's blob.

IT NEVER: runs a repository script, emits, pushes, fetches, commits, or writes into
the main checkout. git is used read-only (show / rev-parse / hash-object / diff
--name-only / ls-files) with GIT_OPTIONAL_LOCKS=0; `git add` only under --stage.

Exit status: 0 all checks passed; 1 a check failed (nothing written to the worktree);
2 a guard refused to run (unexpected state; nothing written).
"""
from __future__ import annotations

import argparse
import collections
import datetime
import hashlib
import json
import os
import re
import subprocess
import sys

BASE, OURS, THEIRS2, CODEX = "93871365e", "fa82c1040", "39e63df19", "d9a7e1e9b"
OURS_FULL = "fa82c1040671766f7d8db3a61dba8cbed1644aa0"
DEFAULT_MAIN = "/home/mischa/projects/PhysProof"
UNIT_DIR = os.path.dirname(os.path.abspath(__file__))

LOCAL_LABEL = 913      # the Linux seat's working label for its unclosed session
LOCAL_SESSION = 917    # what that session is recorded as (owner decision 1)
DEFAULT_HB_MAP = {672: 680, 673: 681}   # owner decision 1: local heartbeats renumbered
AUTHOR = "Claude Fable"
DECISION = ("owner decision 2026-10-04: Mac numbers stand; the Linux seat's unclosed session "
            "(working label 913, 2026-09-25..29) is recorded as session 917")

# ----------------------------------------------------------------------------
# The plan. Every in-scope path appears in exactly one list.
# ----------------------------------------------------------------------------
BUILT = [
    "JOURNAL/activity.log",
    ".proof-kind-history.jsonl",
    ".retrospective.json",
    ".proof-metrics-db",
    ".process-experiments.jsonl",
    ".sorry-db",
]
# Kept as THEIRS2's blob and NEVER written by this script (checked only).
THEIRS_CHECK_ONLY = [
    ".session-number",
]
# RUNTIME: OURS' committed blob, so landing does not touch the live copies in main.
RUNTIME_OURS = [
    ".sysmetrics.lock",
    ".daemon-registry.json",
    ".auto-emit-state.json",
    ".emit-stats-done",
    ".last-build-emit",
]
# Changed by OURS only (THEIRS2 == BASE): the three-way result is OURS' blob.
OURS_ONLY = [
    ".papers-db",
    ".claude/skills/papers-index/SKILL.md",
    "Papers/bootstrap/CHAPTER-PLAN.md",
    "Papers/bootstrap/drafts/02-contributions.tex",
    "Papers/bootstrap/drafts/09-reproducibility.tex",
    "Papers/bootstrap/drafts/10-witness-depth-limits.tex",
    "Papers/bootstrap/drafts/11-conclusion.tex",
    "Papers/bootstrap/index.html",
    "Papers/bootstrap/main.tex",
    "Papers/modules/PhysProof_Targets_ItFromBitBridge.html",
    "Papers/objectivity-geometry/README.md",
    "Papers/objectivity-geometry/index.html",
]
# History-bearing or hand-authored, changed by the Mac line only: THEIRS2's blob IS
# the union. Each has a guard (see guards_theirs_history) that the main checkout holds
# nothing THEIRS2 lacks.
THEIRS_HISTORY = [
    ".journal-quality.json",
    ".emission-compliance.json",
    ".proposals.json",
    ".mathlib-contributions.json",
    ".architecture-layers-baseline.json",
    "data/progress-evidence.json",
    "JOURNAL/TEMPLATE.md",
]
# REGENERABLE reports / caches: THEIRS2's blob (the Mac line's published session-916
# close-out value); regenerated on this machine at the session-917 close-out.
REGEN_THEIRS = [
    ".allsets-quantification-report.json", ".audit-db", ".axiom-closure-census.json",
    ".axiom-dependency-matrix.json", ".axiom-discharge-report.json",
    ".axiom-stratification.json", ".blocker-reverify-report.json",
    ".briefing-section-manifest.json", ".calibration-delta.json",
    ".conclusion-defeq-report.json", ".conditional-form-report.json",
    ".construction-tautology-report.json", ".contagion-db", ".contagion-heatmap.json",
    ".degenerate-witness-report.json", ".dimensional-consistency-report.json",
    ".directive-audit.json", ".effort-summary.json", ".emission-analytics.json",
    ".exfalso-vacuous-report.json", ".genuine-closure-report.json",
    ".governance-state.json", ".honesty-self-test.json", ".kernel-sorry-db",
    ".kernel-trust-report.json", ".mathlib-gaps.json", ".modesty-audit-report.json",
    ".module-import-graph.json", ".name-claim-report.json", ".name-existence-report.json",
    ".plg-confidence.json", ".priority-ranking.json", ".progress-observatory.json",
    ".proof-kind-summary.json", ".proof-kind-summary.prev.json", ".references-db",
    ".rigor-suite.json", ".session-continuity.json", ".signature-drift.json",
    ".signature-registry", ".sketch-db.json", ".sorry-db.prev-briefing",
    ".statement-validation.json", ".strategy-index.json", ".temporal-state.json",
    ".totalised-operator-axiom-report.json", ".triage-report.json", ".trust-factors.json",
    ".trust-factors.prev.json", ".trust-weighted.json", ".unused-hypothesis-report.json",
    ".warrant-empty-report.json", ".witness-depth-report.json",
    "data/experiment-benchmark.json",
]
# In the enumerated diff but NOT this unit's to resolve (code / config / journals).
NOT_R2 = {
    "Makefile": "code (build file); worktree holds the 3-way merge, other unit",
    ".gitignore": "config changed only by CODEX; other unit (CODEX envcheck fix)",
    "JOURNAL/mac-continuation-912-2026-09-28.md": "CODEX continuation journal; journals unit",
}
EXCLUDE = re.compile(
    r"^(PhysProof/|PhysProof\.lean$|scripts/|dashboard/|tests/|docs/|heartbeats\.md$|"
    r"\.heartbeat-signals\.json$|JOURNAL/session-|JOURNAL/continuity/|JOURNAL/events/|"
    r"README\.md$|ROADMAP\.md$|CLAUDE\.md$|AGENTS\.md$|DIRECTIVES\.md$|OPERATIONS\.md$|META/)"
)

# The 21 lines of the leaked verification test (understand2/X1a/incident/
# main-activity-log-lines.txt): 20 contiguous lines stamped 18:03:50 / 18:04:03 plus
# the 18:04:41 flush that sent the 8 queued payloads. Kept verbatim; located by content.
_N = b"note | observed | This is an actual test observation"
_Q = b"emit_queued | note | dashboard unreachable"
LEAK_RUN = (
    [b"[18:03:50] " + x for x in (_N, _Q, _N, _Q, _N, _Q,
     b"queue_flush | 0 sent, 3 failed, 0 deferred, 0 archived (>24h old)", _N, _Q, _N)]
    + [b"[18:04:03] " + x for x in (_N, _Q, _N, _Q, _N, _Q,
       b"queue_flush | 0 sent, 3 failed, 4 deferred, 0 archived (>24h old) | stopped: fail_streak",
       _N, _Q, _N)]
)
LEAK_FLUSH = b"[18:04:41] queue_flush | 8 sent, 0 failed, 0 deferred, 0 archived (>24h old)"
INCIDENT_COPY = os.path.normpath(os.path.join(
    UNIT_DIR, "..", "..", "understand2", "X1a", "incident", "main-activity-log-lines.txt"))

ENV = dict(os.environ, GIT_OPTIONAL_LOCKS="0")
COUNTS: list[tuple] = []     # (store, unit, BASE, OURS, MAIN, THEIRS2, CODEX, MERGED, note)


# ----------------------------------------------------------------------------
# small helpers
# ----------------------------------------------------------------------------
class Refuse(Exception):
    """An unexpected state: stop without writing (exit 2)."""


class Report:
    def __init__(self):
        self.lines: list[str] = []
        self.failed = 0

    def say(self, s: str = ""):
        self.lines.append(s)

    def head(self, s: str):
        self.lines.append("")
        self.lines.append("=" * 100)
        self.lines.append(s)
        self.lines.append("=" * 100)

    def check(self, name: str, got, want=True):
        ok = got == want
        if not ok:
            self.failed += 1
        g = repr(got)
        if len(g) > 300:
            g = g[:300] + "..."
        self.lines.append(f"  [{'OK ' if ok else 'FAIL'}] {name}: {g}" + ("" if ok else f"   (expected {want!r})"))
        return ok

    def text(self) -> str:
        return "\n".join(self.lines) + "\n"


def git(repo: str, *args: str, binary: bool = True):
    p = subprocess.run(["git", "-C", repo, *args], capture_output=True, env=ENV)
    return p.returncode, (p.stdout if binary else p.stdout.decode("utf-8", "replace"))


def show(repo: str, ref: str, path: str) -> bytes | None:
    rc, out = git(repo, "show", f"{ref}:{path}")
    return out if rc == 0 else None


def must_show(repo: str, ref: str, path: str) -> bytes:
    b = show(repo, ref, path)
    if b is None:
        raise Refuse(f"{path} does not exist at {ref}")
    return b


def sha256(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def nlines(b: bytes) -> int:
    return b.count(b"\n")


def canon(o) -> str:
    return json.dumps(o, sort_keys=True, ensure_ascii=True)


def sess_order(k):
    """N < "Nm" < N+1 — the writer's own order (scripts/push-dashboard.sh _sess_order)."""
    s = str(k)
    n = s.rstrip("m")
    return (int(n) if n.isdigit() else 0, s != n)


def jsonl_rows(b: bytes) -> list:
    return [json.loads(l) for l in b.decode("utf-8").splitlines() if l.strip()]


def dump_like(obj, like: bytes, what: str) -> bytes:
    """Serialise obj the way `like` was serialised (verified by exact round-trip)."""
    text = like.decode("utf-8")
    ref = json.loads(text)
    for indent in (2, 1, None, 4):
        for ea in (True, False):
            for nl in ("", "\n"):
                if json.dumps(ref, indent=indent, ensure_ascii=ea) + nl == text:
                    return (json.dumps(obj, indent=indent, ensure_ascii=ea) + nl).encode("utf-8")
    raise Refuse(f"{what}: could not reproduce the writer's JSON formatting by round-trip")


class Main:
    """Reads of the LIVE main checkout, each recorded in the snapshot."""

    def __init__(self, root: str):
        self.root = root
        self.snap: dict[str, dict] = {}

    def read(self, path: str, whole_lines: bool = False) -> bytes | None:
        full = os.path.join(self.root, path)
        if not os.path.isfile(full):
            self.snap[path] = {"exists": False}
            return None
        st = os.stat(full)
        with open(full, "rb") as fh:
            b = fh.read()
        raw_len = len(b)
        if whole_lines and b and not b.endswith(b"\n"):
            b = b[: b.rfind(b"\n") + 1]     # a daemon is mid-append: keep whole lines only
        self.snap[path] = {
            "exists": True,
            "bytes_on_disk_at_read": raw_len,
            "bytes_used": len(b),
            "lines_used": nlines(b),
            "sha256_used": sha256(b),
            "mtime": datetime.datetime.fromtimestamp(st.st_mtime).astimezone().isoformat(timespec="seconds"),
        }
        return b


# ----------------------------------------------------------------------------
# JOURNAL/activity.log
# ----------------------------------------------------------------------------
def marker_patterns(label: int):
    lab = str(label).encode()
    p1 = re.compile(rb"(?<![A-Za-z0-9])session_" + lab + rb"(?![0-9])")
    p2 = re.compile(rb"(?i)(?<![A-Za-z0-9_])session " + lab + rb"(?![0-9A-Za-z_])")
    return lab, p1, p2


OPENER = re.compile(rb"^\[\d\d:\d\d:\d\d\] \S+ \| ")


def rewrite_markers(line: bytes, label: int, new: int):
    """Return (new_line, [(start, end, form)]) for one physical line (no newline).

    Only event-opener lines `[HH:MM:SS] type | ...` are considered. The token `913`
    is replaced in exactly these session-marker forms (the forms the session-identity
    readers parse: scripts/activity_log.py:36 `session[_\\s]+(\\d+)`,
    effort-session-audit.py:122-136, generate-auto-journal.py:152,
    driverless-watchdog.sh:191-215, budget-capsule.py:30, cross-session-digest.py:26):
      F1  session_913            anywhere after the type field
      F2  session 913            anywhere after the type field, any case of "session"
      F3  target field == 913
      F4  target field == axle:session/913
    Nothing else: `s913`, META/s913-* paths and digits inside telemetry stay as written.
    """
    m = OPENER.match(line)
    if not m:
        return line, []
    lab, p1, p2 = marker_patterns(label)
    body_at = m.end()
    spans = []
    sep = line.find(b" | ", body_at)
    # R2-verify fix m1: the message of a `figure` event is an SVG document (authored art). The
    # session-identity readers take the id from the TARGET field first, so only the target is a
    # marker there; the caption text inside the SVG stays as drawn (as R3 leaves the session SVGs).
    scan_end = sep if (line[11:body_at] == b"figure | " and sep != -1) else len(line)
    for mm in p1.finditer(line, body_at, scan_end):
        spans.append((mm.end() - len(lab), mm.end(), "F1 session_%d" % label))
    for mm in p2.finditer(line, body_at, scan_end):
        spans.append((mm.end() - len(lab), mm.end(), "F2 session %d" % label))
    if sep != -1:
        target = line[body_at:sep]
        if target == lab:
            spans.append((body_at, sep, "F3 target==%d" % label))
        elif target == b"axle:session/" + lab:
            spans.append((sep - len(lab), sep, "F4 target axle:session/%d" % label))
    if not spans:
        return line, []
    spans = sorted(set(spans))
    out, pos = [], 0
    for s, e, _ in spans:
        if s < pos:
            raise Refuse("overlapping marker spans in an activity.log line")
        out.append(line[pos:s])
        out.append(str(new).encode())
        pos = e
    out.append(line[pos:])
    return b"".join(out), spans


def infer_sessions(lines: list[bytes]):
    """Re-implementation (for reporting only) of scripts/activity_log.py iter_events'
    session attribution: session_start sets the id from `session[_\\s]+(\\d+)` in target
    then message; other events may only raise it (lines 36, 91-96, 117-126)."""
    ev = re.compile(rb"^\[(\d\d:\d\d:\d\d)\]\s+(\S+)\s*\|\s*([^|]*?)\s*\|\s*(.*)$")
    sid_re = re.compile(rb"session[_\s]+(\d+)", re.I)
    cur, out = None, []
    for l in lines:
        m = ev.match(l)
        if m:
            inferred = None
            for blob in (m.group(3), m.group(4)):
                mm = sid_re.search(blob)
                if mm:
                    inferred = int(mm.group(1))
                    break
            if m.group(2) == b"session_start":
                if inferred is not None:
                    cur = inferred
            elif inferred is not None and (cur is None or inferred >= cur):
                cur = inferred
        out.append(cur)
    return out


def build_activity(repo: str, main: Main, rep: Report):
    path = "JOURNAL/activity.log"
    B = must_show(repo, BASE, path)
    O = must_show(repo, OURS, path)
    T = must_show(repo, THEIRS2, path)
    C = must_show(repo, CODEX, path)
    D = main.read(path, whole_lines=True)
    rep.head("JOURNAL/activity.log   (append-only; merged = THEIRS2 + local block, markers 913 -> 917)")
    rep.say(f"  lines  BASE {nlines(B)}  OURS {nlines(O)}  MAIN {nlines(D)}  THEIRS2 {nlines(T)}  CODEX {nlines(C)}")
    rep.check("OURS blob == BASE blob (no committed local change)", O == B)
    rep.check("THEIRS2 starts with BASE byte-for-byte (Mac block is a pure append)", T.startswith(B))
    if not rep.check("MAIN starts with BASE byte-for-byte (local block is a pure append)", D.startswith(B)):
        raise Refuse("main checkout's activity.log no longer starts with BASE's content (rotated or edited): "
                     "the local block cannot be cut safely. Nothing written.")
    rep.check("CODEX content is a prefix of THEIRS2 (CODEX adds no line THEIRS2 lacks)", T.startswith(C))
    main.snap[path]["base_prefix_bytes"] = len(B)
    main.snap[path]["base_prefix_sha256"] = sha256(B)
    local = D[len(B):]
    loc_lines = local.split(b"\n")
    assert loc_lines[-1] == b""
    loc_lines.pop()
    mac_lines = nlines(T) - nlines(B)
    rep.say(f"  Mac block: {mac_lines} lines (THEIRS2 lines {nlines(B)+1}..{nlines(T)});  "
            f"local block: {len(loc_lines)} lines (MAIN lines {nlines(B)+1}..{nlines(D)})")

    new_lines, rewrites = [], []
    for i, l in enumerate(loc_lines):
        nl, spans = rewrite_markers(l, LOCAL_LABEL, LOCAL_SESSION)
        new_lines.append(nl)
        if spans:
            rewrites.append((i, spans, l, nl))
    merged = T + b"".join(x + b"\n" for x in new_lines)
    t_n = nlines(T)

    # --- proof that nothing else changes -------------------------------------
    rep.check("MERGED starts with THEIRS2 byte-for-byte", merged.startswith(T))
    rep.check("MERGED line count == THEIRS2 + local block", nlines(merged), t_n + len(loc_lines))
    m_lines = merged[len(T):].split(b"\n")[:-1]
    differing = [i for i, (a, b) in enumerate(zip(loc_lines, m_lines)) if a != b]
    rep.check("local lines that differ from MAIN == the listed rewrites (same line indices)",
              differing, [r[0] for r in rewrites])
    bad = []
    for i, spans, old, new in rewrites:
        if len(old) != len(new):
            bad.append((i, "length"))
            continue
        diff_pos = [k for k in range(len(old)) if old[k] != new[k]]
        allowed = {e - 1 for _, e, _ in spans}       # last digit of each replaced token
        if not set(diff_pos) <= allowed or any(old[k:k+1] != b"3" or new[k:k+1] != b"7" for k in diff_pos):
            bad.append((i, diff_pos))
        if any(old[s:e] != str(LOCAL_LABEL).encode() or new[s:e] != str(LOCAL_SESSION).encode() for s, e, _ in spans):
            bad.append((i, "span content"))
    rep.check("in every rewritten line the ONLY changed bytes are the final digit 3 -> 7 of a listed marker token", bad, [])
    cont_with_label = [i for i, l in enumerate(loc_lines) if not OPENER.match(l) and str(LOCAL_LABEL).encode() in l]
    rep.check("continuation (non-opener) lines containing '913' (never rewritten; expected none)", cont_with_label, [])
    left = [i for i, l in enumerate(m_lines) if str(LOCAL_LABEL).encode() in l]
    forms = collections.Counter(f for _, spans, _, _ in rewrites for _, _, f in spans)
    types = collections.Counter(OPENER.match(old).group(0).split(b" ")[1].decode() for _, _, old, _ in rewrites)
    rep.say(f"  rewritten lines: {len(rewrites)}   by event type: {dict(types)}   marker tokens by form: {dict(forms)}")
    rep.say(f"  local-block lines still containing '913' after the rewrite: {len(left)} "
            f"(telemetry digits and the authored working label s913 / META/s913-* paths; listed in activity-rewrites.tsv)")
    rep.say("  rewritten lines (merged line no. | MAIN line no. | forms | line after rewrite, first 110 bytes):")
    for i, spans, old, new in rewrites:
        rep.say(f"    {t_n+i+1:6d} | {nlines(B)+i+1:6d} | {','.join(f.split(' ')[0] for _,_,f in spans):8s} | "
                + new[:110].decode("utf-8", "replace"))

    # --- the leaked test lines, verbatim -------------------------------------
    leak_at = None
    for i in range(len(loc_lines) - len(LEAK_RUN) + 1):
        if loc_lines[i] == LEAK_RUN[0] and loc_lines[i:i + len(LEAK_RUN)] == LEAK_RUN:
            leak_at = i
            break
    rep.check("leaked-test run of 20 contiguous lines (18:03:50 / 18:04:03) found verbatim in the local block",
              leak_at is not None)
    leak_lines_merged = []
    if leak_at is not None:
        flush_at = None
        for j in range(leak_at + len(LEAK_RUN), min(len(loc_lines), leak_at + len(LEAK_RUN) + 12)):
            if loc_lines[j] == LEAK_FLUSH:
                flush_at = j
                break
        rep.check("the 18:04:41 queue_flush line (8 sent) follows within 12 lines", flush_at is not None)
        idx = list(range(leak_at, leak_at + len(LEAK_RUN))) + ([flush_at] if flush_at is not None else [])
        rep.check("leaked-test lines are byte-identical in MERGED", [m_lines[k] for k in idx], [loc_lines[k] for k in idx])
        rep.check("no leaked-test line is among the rewritten lines", sorted(set(idx) & {r[0] for r in rewrites}), [])
        leak_lines_merged = [t_n + k + 1 for k in idx]
        rep.say(f"  LEAKED TEST LINES in MERGED: lines {leak_lines_merged[0]}..{leak_lines_merged[len(LEAK_RUN)-1]} "
                f"(20 contiguous: 10 note, 8 emit_queued, 2 queue_flush)"
                + (f" and line {leak_lines_merged[-1]} (the 18:04:41 flush, '8 sent')" if flush_at is not None else ""))
        rep.say(f"    (MAIN line numbers at this read: {nlines(B)+idx[0]+1}..{nlines(B)+idx[len(LEAK_RUN)-1]+1}"
                + (f" and {nlines(B)+flush_at+1}" if flush_at is not None else "") + ")")
        if os.path.isfile(INCIDENT_COPY):
            inc = [re.sub(rb"^\d+:", b"", l) for l in open(INCIDENT_COPY, "rb").read().split(b"\n") if l]
            rep.check("X1a incident copy (21 lines, 'N:' prefixes stripped) == these 21 MERGED lines, in order",
                      inc, [m_lines[k] for k in idx])
        else:
            rep.say("    (X1a incident copy not found at apply time; located by the embedded text instead)")

    # --- what the session-attribution reader will see (report only) ----------
    before = collections.Counter(infer_sessions(B.split(b"\n")[:-1] + T[len(B):].split(b"\n")[:-1] + loc_lines)[t_n:])
    after = collections.Counter(infer_sessions(merged.split(b"\n")[:-1])[t_n:])
    rep.say(f"  local-block lines by inferred session id (re-implementation of scripts/activity_log.py):")
    rep.say(f"    without the rewrite: {dict(sorted(before.items(), key=lambda kv: str(kv[0])))}")
    rep.say(f"    with the rewrite   : {dict(sorted(after.items(), key=lambda kv: str(kv[0])))}")
    first_start = next((i for i, l in enumerate(loc_lines) if l[11:].startswith(b"session_start | ")), None)
    rep.say(f"  KNOWN ATTRIBUTION DEFECT (not repaired; repairing it would need an inserted or edited line): the first "
            f"{first_start} local-block lines (MERGED {t_n+1}..{t_n+(first_start or 0)}) precede the local block's first "
            f"session_start; they are the Linux seat's session-912 close-out tail, and a reader that carries the session id "
            f"forward (scripts/activity_log.py) attributes them to the Mac block's last session (916).")
    COUNTS.append(("JOURNAL/activity.log", "lines", nlines(B), nlines(O), nlines(D), t_n, nlines(C), nlines(merged),
                   f"MERGED = THEIRS2 {t_n} + local block {len(loc_lines)}; {len(rewrites)} lines carry marker rewrites 913->917"))
    return merged, {"rewrites": rewrites, "t_lines": t_n, "base_lines": nlines(B), "left": left,
                    "m_lines": m_lines, "leak_lines_merged": leak_lines_merged}


# ----------------------------------------------------------------------------
# .proof-kind-history.jsonl   key = session (upsert by scripts/push-dashboard.sh)
# ----------------------------------------------------------------------------
def build_proof_kind(repo: str, main: Main, rep: Report, date: str):
    path = ".proof-kind-history.jsonl"
    Bb, Ob, Tb, Cb = (must_show(repo, r, path) for r in (BASE, OURS, THEIRS2, CODEX))
    Db = main.read(path)
    B, O, T, C, D = (jsonl_rows(x) for x in (Bb, Ob, Tb, Cb, Db))
    rep.head(".proof-kind-history.jsonl   (key = session; union; local 913 -> 917)")
    rep.say(f"  rows   BASE {len(B)}  OURS {len(O)}  MAIN {len(D)}  THEIRS2 {len(T)}  CODEX {len(C)}")
    rep.check("OURS == BASE", O == B)
    rep.check("THEIRS2 text reproduces under json.dumps round-trip (writer format)",
              "".join(json.dumps(r) + "\n" for r in T).encode() == Tb)
    for nm, X in (("BASE", B), ("MAIN", D), ("THEIRS2", T), ("CODEX", C)):
        ks = [str(r["session"]) for r in X]
        rep.check(f"{nm}: session keys unique", len(ks) == len(set(ks)))
    bset = {canon(r) for r in B}
    merged = collections.OrderedDict((str(r["session"]), dict(r)) for r in T)   # Mac line verbatim
    disposition = []      # (source, key, json, what happened)
    variants: dict[str, list] = collections.defaultdict(list)
    rekeyed = []
    for src, X, label in (("MAIN", D, "Linux seat, main checkout working tree (uncommitted)"),
                          ("CODEX", C, "Mac seat, branch codex/session-replay-strong-convergence " + CODEX)):
        for r in X:
            k = str(r["session"])
            if canon(r) in bset:
                continue                      # unchanged BASE row; accounted for below
            if src == "MAIN" and r["session"] == LOCAL_LABEL:
                nk = str(LOCAL_SESSION)
                if nk in merged:
                    raise Refuse(f"{path}: a row keyed {LOCAL_SESSION} already exists; re-analyse before re-keying")
                nr = dict(r)
                nr["session"] = LOCAL_SESSION
                nr["merge_rekey"] = {
                    "was_session": LOCAL_LABEL, "by": AUTHOR, "on": date,
                    "note": ("Linux-seat row written under the working label 913 at the date shown; recorded "
                             "as session 917 (" + DECISION + "). The session-917 close-out push replaces this "
                             "row (the store upserts by session)."),
                }
                merged[nk] = nr
                rekeyed.append((r, nr))
                continue
            if k in merged:
                if canon(merged[k]) == canon(r):
                    continue
                diff = {f: r.get(f) for f in sorted(set(r) | set(merged[k]))
                        if f != "merge_variants" and r.get(f) != merged[k].get(f)}
                variants[k].append({"source": label, "fields": diff})
                disposition.append((src, k, r, "same key, different value -> kept as variant"))
            else:
                if src == "MAIN" and isinstance(r["session"], int) and r["session"] >= LOCAL_LABEL:
                    raise Refuse(f"{path}: unexpected local row for session {r['session']} in the main checkout")
                merged[k] = dict(r)
                disposition.append((src, k, r, "new key -> added"))
    for k, vs in variants.items():
        merged[k]["merge_variants"] = {
            "by": AUTHOR, "on": date,
            "note": ("Other checkouts wrote this session key with a different value; this row is the "
                     "committed/published one (BASE and THEIRS2). Only the listed fields differed."),
            "variants": vs,
        }
    out_rows = [merged[k] for k in sorted(merged, key=sess_order)]
    out = "".join(json.dumps(r) + "\n" for r in out_rows).encode()

    # ---- set comparison ------------------------------------------------------
    rep.say(f"  rows   MERGED {len(out_rows)}")
    strip = lambda r: {k: v for k, v in r.items() if k not in ("merge_rekey", "merge_variants")}
    mset = collections.Counter(canon(strip(r)) for r in out_rows)
    rep.check("MERGED: session keys unique", len({str(r['session']) for r in out_rows}), len(out_rows))
    rep.check("MERGED rows are in the writer's order (N < Nm < N+1)",
              [str(r["session"]) for r in out_rows] == [str(k) for k in sorted((r["session"] for r in out_rows), key=sess_order)])
    for nm, X in (("BASE", B), ("OURS", O), ("THEIRS2", T), ("MAIN", D), ("CODEX", C)):
        ident = rk = var = missing = 0
        miss = []
        for r in X:
            k = str(r["session"])
            if mset.get(canon(r), 0) == 1:
                ident += 1
            elif nm == "MAIN" and r["session"] == LOCAL_LABEL and canon(r) not in bset \
                    and canon(strip(merged[str(LOCAL_SESSION)])) == canon(dict(r, session=LOCAL_SESSION)) \
                    and merged[str(LOCAL_SESSION)]["merge_rekey"]["was_session"] == LOCAL_LABEL:
                rk += 1
            elif k in merged and "merge_variants" in merged[k] and any(
                    all(r.get(f) == v for f, v in var_["fields"].items())
                    and all(r.get(f) == merged[k].get(f) for f in r if f not in var_["fields"])
                    for var_ in merged[k]["merge_variants"]["variants"]):
                var += 1
            else:
                missing += 1
                miss.append(r)
        rep.say(f"  {nm:8s} {len(X):4d} rows -> identical in MERGED (ignoring the two fields this merge adds: merge_rekey, merge_variants) {ident}, re-keyed 913->917 {rk}, "
                f"kept as a variant inside the row with the same key {var}, MISSING {missing}")
        rep.check(f"every {nm} row is present in MERGED exactly once (identical, re-keyed, or variant)", miss, [])
    extra = [r for r in out_rows if canon(strip(r)) not in {canon(x) for X in (B, T, D, C) for x in X}
             and "merge_rekey" not in r]
    rep.check("MERGED has no row that is in none of the inputs (other than the re-keyed one)", extra, [])
    byte_same = sum(1 for r in T if json.dumps(merged[str(r["session"])]) == json.dumps(r))
    rep.say(f"  THEIRS2 rows byte-identical in MERGED: {byte_same} of {len(T)}; rows that gained a field: "
            f"{[str(r['session']) for r in T if json.dumps(merged[str(r['session'])]) != json.dumps(r)]} (merge_variants only)")
    rep.check("every THEIRS2 row that is not byte-identical differs ONLY by the added merge_variants field",
              [str(r["session"]) for r in T if json.dumps(merged[str(r["session"])]) != json.dumps(r)
               and {k: v for k, v in merged[str(r["session"])].items() if k != "merge_variants"} != r], [])
    COUNTS.append((path, "rows (key session)", len(B), len(O), len(D), len(T), len(C), len(out_rows),
                   f"re-keyed 913->917: {len(rekeyed)}; same-key variants folded into rows: {sorted(variants)}"))
    rep.check("the Mac line's rows for sessions 913..916 are byte-identical to THEIRS2",
              [json.dumps(merged[str(s)]) for s in (913, 914, 915, 916)],
              [json.dumps(r) for r in T if r["session"] in (913, 914, 915, 916)])
    for old, new in rekeyed:
        rep.say(f"  RE-KEYED  session {old['session']} (date {old['date']})  ->  session {new['session']}; provenance field merge_rekey")
    for k, vs in variants.items():
        rep.say(f"  VARIANTS  session {k}: kept value date={merged[k].get('date')}; "
                + "; ".join(f"{v['source']}: {v['fields']}" for v in vs))
    return out


# ----------------------------------------------------------------------------
# .retrospective.json   sessions[] key = session (writer keeps the last 100)
# ----------------------------------------------------------------------------
def build_retrospective(repo: str, main: Main, rep: Report):
    path = ".retrospective.json"
    Bb, Ob, Tb, Cb = (must_show(repo, r, path) for r in (BASE, OURS, THEIRS2, CODEX))
    Db = main.read(path)
    B, O, T, C, D = (json.loads(x) for x in (Bb, Ob, Tb, Cb, Db))
    rep.head(".retrospective.json   (sessions[] key = session; union; writer window = last 100)")
    rep.say(f"  records  BASE {len(B['sessions'])}  OURS {len(O['sessions'])}  MAIN {len(D['sessions'])}  "
            f"THEIRS2 {len(T['sessions'])}  CODEX {len(C['sessions'])}")
    rep.check("OURS == BASE", O == B)
    rep.check("CODEX == BASE", C == B)
    u: dict[str, dict] = {}
    conflicts = []
    for nm, X in (("BASE", B), ("MAIN", D), ("THEIRS2", T)):
        for s in X["sessions"]:
            k = str(s["session"])
            if k in u and u[k] != s:
                conflicts.append((nm, k))
            u.setdefault(k, s)
    if conflicts:
        raise Refuse(f"{path}: the same session key has different records on two sides: {conflicts}; re-analyse")
    local_new = [s["session"] for s in D["sessions"] if str(s["session"]) not in {str(x["session"]) for x in B["sessions"]}]
    mac_new = [s["session"] for s in T["sessions"] if str(s["session"]) not in {str(x["session"]) for x in B["sessions"]}]
    if any(isinstance(k, int) and k >= LOCAL_LABEL for k in local_new):
        raise Refuse(f"{path}: the main checkout holds a local record keyed {local_new}; it would need the "
                     "913 -> 917 re-key, which this script does not do for this store. Re-analyse.")
    for f in ("target_accuracy", "difficulty_accuracy"):
        if not (B.get(f) == D.get(f) == T.get(f)):
            raise Refuse(f"{path}: top-level field {f} differs between inputs; re-analyse")
    res = {k: v for k, v in T.items()}
    res["sessions"] = [u[k] for k in sorted(u, key=sess_order)]
    res["updated"] = max(B["updated"], D["updated"], T["updated"])
    out = dump_like(res, Tb, path)
    keys = [str(s["session"]) for s in res["sessions"]]
    rep.say(f"  records  MERGED {len(keys)}   (first {keys[:3]} ... last {keys[-7:]})")
    rep.say(f"  only in MAIN  (vs BASE): {local_new}   dropped by MAIN's window: "
            f"{sorted(set(str(s['session']) for s in B['sessions']) - set(str(s['session']) for s in D['sessions']), key=sess_order)}")
    rep.say(f"  only in THEIRS2 (vs BASE): {mac_new}   dropped by THEIRS2's window: "
            f"{sorted(set(str(s['session']) for s in B['sessions']) - set(str(s['session']) for s in T['sessions']), key=sess_order)}")
    rep.check("MERGED: keys unique", len(keys) == len(set(keys)))
    mcount = collections.Counter(canon(s) for s in res["sessions"])
    for nm, X in (("BASE", B), ("OURS", O), ("MAIN", D), ("THEIRS2", T), ("CODEX", C)):
        rep.check(f"every {nm} record is in MERGED exactly once, unchanged",
                  [s["session"] for s in X["sessions"] if mcount.get(canon(s), 0) != 1], [])
    rep.check("MERGED key set == BASE ∪ MAIN ∪ THEIRS2 key sets",
              set(keys) == {str(s["session"]) for X in (B, D, T) for s in X["sessions"]})
    rep.check("the Mac line's records 913..916 are unchanged from THEIRS2",
              [u[str(k)] for k in (913, 914, 915, 916)], [s for s in T["sessions"] if s["session"] in (913, 914, 915, 916)])
    rep.check("'updated' is the latest of the three inputs' values", res["updated"], T["updated"])
    COUNTS.append((path, "sessions[] records (key session)", len(B["sessions"]), len(O["sessions"]), len(D["sessions"]),
                   len(T["sessions"]), len(C["sessions"]), len(keys), "no re-key (no local 913 record exists); past the writer's 100-window, as precedent 8b0a50c80"))
    rep.say("  note: no record is re-keyed here: the main checkout holds no retrospective record for the working label 913 "
            "(its newest is the session-912 record written after BASE).")
    return out


# ----------------------------------------------------------------------------
# .proof-metrics-db   list, key = timestamp (writer keeps the last 100)
# ----------------------------------------------------------------------------
def build_proof_metrics(repo: str, main: Main, rep: Report):
    path = ".proof-metrics-db"
    Bb, Ob, Tb, Cb = (must_show(repo, r, path) for r in (BASE, OURS, THEIRS2, CODEX))
    Db = main.read(path)
    B, O, T, C, D = (json.loads(x) for x in (Bb, Ob, Tb, Cb, Db))
    rep.head(".proof-metrics-db   (key = timestamp; union; writer window = last 100)")
    rep.say(f"  records  BASE {len(B)}  OURS {len(O)}  MAIN {len(D)}  THEIRS2 {len(T)}  CODEX {len(C)}")
    rep.check("OURS == BASE", O == B)
    u: dict[str, dict] = {}
    for nm, X in (("BASE", B), ("THEIRS2", T), ("MAIN", D), ("CODEX", C)):
        for r in X:
            if r["timestamp"] in u and u[r["timestamp"]] != r:
                raise Refuse(f"{path}: timestamp {r['timestamp']} carries two different payloads ({nm}); re-analyse")
            u[r["timestamp"]] = r
    res = [u[k] for k in sorted(u)]
    out = dump_like(res, Tb, path)
    bt = {r["timestamp"] for r in B}
    rep.say(f"  records  MERGED {len(res)}   first {res[0]['timestamp']}  last {res[-1]['timestamp']}")
    for nm, X in (("MAIN", D), ("THEIRS2", T), ("CODEX", C)):
        rep.say(f"  added by {nm:8s}: {sorted(r['timestamp'] for r in X if r['timestamp'] not in bt)}")
    mcount = collections.Counter(canon(r) for r in res)
    for nm, X in (("BASE", B), ("OURS", O), ("MAIN", D), ("THEIRS2", T), ("CODEX", C)):
        rep.check(f"every {nm} record is in MERGED exactly once, unchanged",
                  [r["timestamp"] for r in X if mcount.get(canon(r), 0) != 1], [])
    rep.check("MERGED timestamps unique and ascending", [r["timestamp"] for r in res] == sorted({r["timestamp"] for r in res}))
    rep.check("MERGED key set == union of the input key sets", {r["timestamp"] for r in res} == {r["timestamp"] for X in (B, D, T, C) for r in X})
    COUNTS.append((path, "records (key timestamp)", len(B), len(O), len(D), len(T), len(C), len(res),
                   "no session key in this store; past the writer's 100-window, as precedent 8b0a50c80"))
    rep.say(f"  last entry (the one scripts/proof-metrics-gate.py reads): {json.dumps(res[-1])}")
    return out, res[-1]


# ----------------------------------------------------------------------------
# .process-experiments.jsonl   key = id (updated in place by its only writer)
# ----------------------------------------------------------------------------
def build_process_experiments(repo: str, main: Main, rep: Report, date: str, hb_map: dict):
    path = ".process-experiments.jsonl"
    Bb, Ob, Tb, Cb = (must_show(repo, r, path) for r in (BASE, OURS, THEIRS2, CODEX))
    Db = main.read(path)
    B, O, T, C, D = (jsonl_rows(x) for x in (Bb, Ob, Tb, Cb, Db))
    rep.head(".process-experiments.jsonl   (key = id; local records re-keyed 913 -> 917; ids unchanged)")
    rep.say(f"  rows   BASE {len(B)}  OURS {len(O)}  MAIN {len(D)}  THEIRS2 {len(T)}  CODEX {len(C)}")
    if not rep.check("THEIRS2 == BASE (the Mac line changed nothing in this store)", Tb == Bb):
        raise Refuse(f"{path}: THEIRS2 differs from BASE; a two-sided merge is needed; re-analyse")
    rep.check("CODEX == BASE", Cb == Bb)
    rep.check("MAIN text reproduces under the writer's serialisation (json.dumps ensure_ascii=False)",
              "".join(json.dumps(r, ensure_ascii=False) + "\n" for r in D).encode("utf-8") == Db)
    b_by = {r["id"]: r for r in B}
    o_by = {r["id"]: r for r in O}
    d_ids = [r["id"] for r in D]
    rep.check("MAIN ids unique", len(d_ids) == len(set(d_ids)))
    rep.check("every OURS id is in MAIN (MAIN is the same seat's later state)", sorted(set(o_by) - set(d_ids)), [])
    rep.say(f"  MAIN vs OURS: {'identical' if D == O else 'MAIN differs: ' + str([r['id'] for r in D if o_by.get(r['id']) != r])}")
    out_rows, changes = [], []
    for r in D:
        nr = dict(r)
        fields = {}
        is_new = r["id"] not in b_by
        if is_new and r.get("created_session") == LOCAL_LABEL:
            nr["created_session"] = LOCAL_SESSION
            fields["created_session"] = {"was": LOCAL_LABEL, "now": LOCAL_SESSION}
            if r.get("heartbeat") in hb_map:
                nr["heartbeat"] = hb_map[r["heartbeat"]]
                fields["heartbeat"] = {"was": r["heartbeat"], "now": hb_map[r["heartbeat"]]}
        if r.get("measured_session") == LOCAL_LABEL and (is_new or b_by[r["id"]].get("measured_session") != LOCAL_LABEL):
            nr["measured_session"] = LOCAL_SESSION
            fields["measured_session"] = {"was": LOCAL_LABEL, "now": LOCAL_SESSION}
        if fields:
            if "merge_rekey" in nr:
                raise Refuse(f"{path}: {r['id']} already carries merge_rekey; re-analyse")
            nr["merge_rekey"] = {
                "by": AUTHOR, "on": date, "decision": DECISION, "fields": fields,
                "unchanged": ("the id and the wording inside change/note keep the working label "
                              "(s913, pexp-913-NN); any earlier merge_provenance text is untouched"),
            }
            changes.append((r, nr, fields))
        out_rows.append(nr)
    out = "".join(json.dumps(r, ensure_ascii=False) + "\n" for r in out_rows).encode("utf-8")
    rep.say(f"  rows   MERGED {len(out_rows)}")
    strip = lambda r: {k: v for k, v in r.items() if k != "merge_rekey"}
    m_by = {r["id"]: r for r in out_rows}
    rep.check("MERGED ids == MAIN ids, same order", [r["id"] for r in out_rows] == d_ids)
    changed_ids = {c[0]["id"] for c in changes}
    for nm, X in (("BASE", B), ("THEIRS2", T), ("CODEX", C)):
        gone = [r["id"] for r in X if r["id"] not in m_by]
        rep.check(f"every {nm} id is in MERGED exactly once", gone, [])
        upd = [r["id"] for r in X if canon(strip(m_by[r["id"]])) != canon(r) and r["id"] not in changed_ids
               and canon(o_by.get(r["id"])) == canon(r)]
        rep.check(f"{nm} records that OURS left alone are unchanged in MERGED", upd, [])
    rep.say(f"  BASE records the local seat updated in place (its own later measurement, kept): "
            f"{[r['id'] for r in B if canon(o_by.get(r['id'])) != canon(r)]}")
    for nm, X in (("OURS", O), ("MAIN", D)):
        bad = []
        for r in X:
            m = m_by.get(r["id"])
            if m is None:
                bad.append(r["id"])
                continue
            if r["id"] in changed_ids:
                back = dict(strip(m))
                for f, wn in m["merge_rekey"]["fields"].items():
                    if back[f] != wn["now"]:
                        bad.append(r["id"])
                    back[f] = wn["was"]
                if nm == "MAIN" and canon(back) != canon(r):
                    bad.append(r["id"])
            elif nm == "MAIN" and canon(m) != canon(r):
                bad.append(r["id"])
        rep.check(f"every {nm} record is in MERGED exactly once (identical, or identical after undoing its listed re-key)", bad, [])
    left = [(r["id"], f) for r in out_rows for f in ("created_session", "measured_session") if r.get(f) == LOCAL_LABEL]
    rep.check("no record still carries created_session/measured_session == 913", left, [])
    rep.check("opaque ids unchanged (pexp-913-01, pexp-913-02 present)",
              all(i in m_by for i in ("pexp-913-01", "pexp-913-02")))
    COUNTS.append((path, "rows (key id)", len(B), len(O), len(D), len(T), len(C), len(out_rows),
                   "re-keyed fields: " + "; ".join(f"{o['id']} " + ",".join(f) for o, _, f in changes)))
    for old, new, fields in changes:
        rep.say(f"  RE-KEYED  {old['id']}: " + ", ".join(f"{f} {v['was']} -> {v['now']}" for f, v in fields.items()))
    return out


# ----------------------------------------------------------------------------
# .sorry-db   sorrys[] key = (file, name): three-way per field; the rest is THEIRS2's
# ----------------------------------------------------------------------------
def build_sorry_db(repo: str, main: Main, rep: Report, proof_metrics_last: dict):
    path = ".sorry-db"
    Bb, Ob, Tb = (must_show(repo, r, path) for r in (BASE, OURS, THEIRS2))
    Db = main.read(path)
    B, O, T, D = (json.loads(x) for x in (Bb, Ob, Tb, Db))
    key = lambda r: (r.get("file"), r.get("name"))
    rep.head(".sorry-db   (sorrys[] history key = (file, name): per-field three-way; nodes/stats = THEIRS2's scan)")
    rep.say(f"  sorry records  BASE {len(B['sorrys'])}  OURS {len(O['sorrys'])}  MAIN {len(D['sorrys'])}  THEIRS2 {len(T['sorrys'])}")
    rep.say(f"  nodes          BASE {len(B['nodes'])}  OURS {len(O['nodes'])}  MAIN {len(D['nodes'])}  THEIRS2 {len(T['nodes'])}")
    rep.check("OURS == BASE", O == B)
    b_by, d_by, t_by = ({key(r): r for r in X["sorrys"]} for X in (B, D, T))
    for nm, by, X in (("BASE", b_by, B), ("MAIN", d_by, D), ("THEIRS2", t_by, T)):
        rep.check(f"{nm}: (file, name) keys unique", len(by) == len(X["sorrys"]))
    if not (set(b_by) == set(d_by) == set(t_by)):
        raise Refuse(f"{path}: the record key sets differ between BASE / MAIN / THEIRS2 "
                     f"(only MAIN: {sorted(set(d_by)-set(t_by))[:5]}; only THEIRS2: {sorted(set(t_by)-set(d_by))[:5]}); re-analyse")
    rep.check("record key sets identical on BASE / MAIN / THEIRS2", True)
    # R2-verify fix m11: CODEX is the merge's third parent; prove it holds nothing this build drops.
    Cb = show(repo, CODEX, path)
    if Cb is not None:
        c_by = {key(r): r for r in json.loads(Cb)["sorrys"]}
        rep.check("CODEX: same (file, name) keys as BASE", set(c_by) == set(b_by))
        rep.check("CODEX changed no sorrys[] field other than `line` (re-derived by the scanner)",
                  sorted({f for k in c_by if k in b_by for f in set(c_by[k]) | set(b_by[k])
                          if c_by[k].get(f, "<absent>") != b_by[k].get(f, "<absent>")} - {"line"}), [])
    res = json.loads(Tb)
    taken, d_hist, t_hist = [], collections.Counter(), collections.Counter()
    for r in res["sorrys"]:
        k = key(r)
        b, d, t = b_by[k], d_by[k], t_by[k]
        for f in sorted(set(b) | set(d) | set(t)):
            bv, dv, tv = b.get(f, "<absent>"), d.get(f, "<absent>"), t.get(f, "<absent>")
            if tv != bv:
                t_hist[f] += 1
            if dv != bv:
                d_hist[f] += 1
                if tv == bv:
                    if dv == "<absent>":
                        raise Refuse(f"{path}: MAIN removed field {f} of {k}; re-analyse")
                    r[f] = dv
                    taken.append((k, f, bv, dv))
                elif tv != dv:
                    raise Refuse(f"{path}: {k} field {f} changed differently on both sides "
                                 f"(BASE {bv!r}, MAIN {dv!r}, THEIRS2 {tv!r}); keep-both needs a decision")
    out = dump_like(res, Tb, path)
    rep.say(f"  fields changed vs BASE   by MAIN: {dict(d_hist)}   by THEIRS2: {dict(t_hist)}")
    for k, f, bv, dv in taken:
        rep.say(f"  TAKEN FROM MAIN  {k[0]} :: {k[1]} :: {f}: {bv!r} -> {dv!r}")
    m_by = {key(r): r for r in res["sorrys"]}
    bad = []
    for k in b_by:
        for f in set(b_by[k]) | set(d_by[k]) | set(t_by[k]):
            bv, dv, tv, mv = (x[k].get(f, "<absent>") for x in (b_by, d_by, t_by, m_by))
            want = tv if tv != bv else dv
            if mv != want:
                bad.append((k, f))
    rep.check("every (record, field): MERGED holds THEIRS2's change, else MAIN's change, else BASE's value", bad, [])
    hist_fields = ("status", "attempts", "attempt_history", "last_attempt", "last_attempt_notes",
                   "last_attempt_session", "last_real_attempt_session", "difficulty", "proof_kind", "provenance")
    rep.check("history fields (status, attempts, attempt_history, last_attempt*, difficulty, proof_kind, provenance) "
              "identical on BASE / MAIN / THEIRS2 / MERGED for all records",
              [k for k in b_by if any(not (b_by[k].get(f) == d_by[k].get(f) == t_by[k].get(f) == m_by[k].get(f)) for f in hist_fields)], [])
    rep.check("MERGED nodes, stats, meta, generated == THEIRS2's",
              all(res[f] == T[f] for f in ("nodes", "stats", "meta", "generated")))
    rep.check("stats identical on BASE / MAIN / THEIRS2", B["stats"] == D["stats"] == T["stats"])
    dn, tn = {n["id"] for n in D["nodes"]}, {n["id"] for n in T["nodes"]}
    rep.check("MAIN node ids ⊆ THEIRS2 node ids (no node known only to the main checkout)", sorted(dn - tn), [])
    both = [n["id"] for n in D["nodes"] if n["id"] in tn and n["id"] not in {x["id"] for x in B["nodes"]}
            and n != next(x for x in T["nodes"] if x["id"] == n["id"])]
    rep.say(f"  nodes added on BOTH sides with different text (derived from each side's Lean @dashboard header): {both}")
    rep.say("    MERGED keeps THEIRS2's node text; MAIN's text is the header of the merged tree's Lean file and is "
            "re-derived by scripts/sorry-scan.sh (see REPORT §sorry-db).")
    COUNTS.append((path, "sorrys[] records (key file+name)", len(B["sorrys"]), len(O["sorrys"]), len(D["sorrys"]),
                   len(T["sorrys"]), "", len(res["sorrys"]), f"fields taken from MAIN: {len(taken)}; nodes[] {len(res['nodes'])} = THEIRS2's"))
    src_side = res["stats"]["open"] + res["stats"]["permanent"]
    rep.check("proof-metrics gate invariant on the MERGED pair: last .proof-metrics-db entry theorems_with_sorry == "
              "stats.open + stats.permanent", proof_metrics_last.get("theorems_with_sorry"), src_side)
    return out


# ----------------------------------------------------------------------------
# guards for the stores whose union is exactly THEIRS2's blob
# ----------------------------------------------------------------------------
def guards_theirs_history(repo: str, main: Main, rep: Report):
    rep.head("stores whose union is exactly THEIRS2's blob (the main checkout holds nothing THEIRS2 lacks)")
    # .journal-quality.json
    f = ".journal-quality.json"
    B, T = json.loads(must_show(repo, BASE, f)), json.loads(must_show(repo, THEIRS2, f))
    Dm = main.read(f)
    D = json.loads(Dm)
    rep.say(f"  {f}: entries BASE {len(B['entries'])}  OURS {len(json.loads(must_show(repo, OURS, f))['entries'])}  "
            f"MAIN {len(D['entries'])}  THEIRS2 {len(T['entries'])}  MERGED {len(T['entries'])}")
    if not rep.check(f"{f}: MAIN == BASE (byte-identical)", Dm == must_show(repo, BASE, f)):
        raise Refuse(f"{f}: the main checkout changed this store; re-analyse")
    rep.check(f"{f}: every BASE entry is in THEIRS2 unchanged", [k for k in B["entries"] if T["entries"].get(k) != B["entries"][k]], [])
    COUNTS.append((f, "entries (key session string)", len(B["entries"]), len(json.loads(must_show(repo, OURS, f))["entries"]),
                   len(D["entries"]), len(T["entries"]), "", len(T["entries"]), "MERGED = THEIRS2 blob; MAIN == BASE"))
    rep.say(f"    entries added by the Mac line (keys stand): {[k for k in T['entries'] if k not in B['entries']]}")
    # .emission-compliance.json
    f = ".emission-compliance.json"
    B, T = json.loads(must_show(repo, BASE, f)), json.loads(must_show(repo, THEIRS2, f))
    D = json.loads(main.read(f))
    rep.say(f"  {f}: records BASE {len(B['sessions'])}  MAIN {len(D['sessions'])}  THEIRS2 {len(T['sessions'])}  MERGED {len(T['sessions'])}; "
            f"last sessions {[s.get('session') for s in T['sessions'][-4:]]}")
    if not rep.check(f"{f}: sessions[] identical on BASE / MAIN / THEIRS2 (only 'updated' differs)",
                     B["sessions"] == D["sessions"] == T["sessions"]):
        raise Refuse(f"{f}: a side added or changed a compliance record; re-analyse")
    COUNTS.append((f, "sessions[] records", len(B["sessions"]), len(json.loads(must_show(repo, OURS, f))["sessions"]),
                   len(D["sessions"]), len(T["sessions"]), "", len(T["sessions"]), "MERGED = THEIRS2 blob; sessions[] identical on all sides"))
    rep.say(f"    'updated': BASE {B['updated']}  MAIN {D['updated']}  THEIRS2 {T['updated']} (kept: THEIRS2's, the latest)")
    # .proposals.json
    f = ".proposals.json"
    Bb = must_show(repo, BASE, f)
    B, T = json.loads(Bb), json.loads(must_show(repo, THEIRS2, f))
    Dm = main.read(f)
    rep.say(f"  {f}: proposals BASE {len(B['proposals'])}  MAIN {len(json.loads(Dm)['proposals'])}  THEIRS2 {len(T['proposals'])}  MERGED {len(T['proposals'])}")
    if not rep.check(f"{f}: MAIN == BASE (byte-identical)", Dm == Bb):
        raise Refuse(f"{f}: the main checkout changed the proposal queue; re-analyse")
    COUNTS.append((f, "proposals (key id)", len(B["proposals"]), len(json.loads(must_show(repo, OURS, f))["proposals"]),
                   len(json.loads(Dm)["proposals"]), len(T["proposals"]), "", len(T["proposals"]),
                   "MERGED = THEIRS2 blob; 3 statuses open->expired by the Mac governance run"))
    rep.check(f"{f}: same ids in the same order on BASE and THEIRS2",
              [p["id"] for p in B["proposals"]] == [p["id"] for p in T["proposals"]])
    for p, q in zip(B["proposals"], T["proposals"]):
        if p != q:
            ch = {k: (p.get(k), q.get(k)) for k in sorted(set(p) | set(q)) if p.get(k) != q.get(k)}
            rep.say(f"    CHANGED BY THE MAC LINE (kept): {p['id']}: " + json.dumps(ch, ensure_ascii=False)[:600])
    # hand-edited trackers changed only by the Mac line
    for f in (".mathlib-contributions.json", ".architecture-layers-baseline.json"):
        Bb = must_show(repo, BASE, f)
        Dm = main.read(f)
        if not rep.check(f"{f}: MAIN == BASE (byte-identical; only the Mac line edited it)", Dm == Bb):
            raise Refuse(f"{f}: the main checkout changed this tracker; re-analyse")
    for f in ("data/progress-evidence.json", "JOURNAL/TEMPLATE.md"):
        Dm = main.read(f)
        Ob = show(repo, OURS, f)
        if not rep.check(f"{f}: MAIN == OURS blob (no local change; Mac-authored content taken)", Dm == Ob):
            raise Refuse(f"{f}: the main checkout changed this file; re-analyse")


# ----------------------------------------------------------------------------
# the run
# ----------------------------------------------------------------------------
def planned_paths():
    seen = collections.Counter(BUILT + THEIRS_CHECK_ONLY + RUNTIME_OURS + OURS_ONLY + THEIRS_HISTORY + REGEN_THEIRS + list(NOT_R2))
    dup = [p for p, n in seen.items() if n > 1]
    if dup:
        raise Refuse(f"plan lists a path twice: {dup}")
    return seen


def scope_now(repo: str):
    def names(*a):
        rc, out = git(repo, *a, binary=False)
        return {l for l in out.splitlines() if l}
    s = names("diff", "--name-only", OURS, THEIRS2) | names("diff", "--name-only", BASE, OURS) \
        | names("diff", "--name-only", BASE, CODEX)
    dirty = names("diff", "--name-only", "HEAD")
    return {p for p in s | dirty if not EXCLUDE.match(p)}, dirty


def run(args) -> int:
    repo = main_root = os.path.abspath(args.main)
    date = args.date or datetime.datetime.now().astimezone().date().isoformat()
    hb_map = dict(DEFAULT_HB_MAP)
    if args.heartbeat_map:
        hb_map = {int(a): int(b) for a, b in (kv.split("=") for kv in args.heartbeat_map.split(","))}
    wt = os.path.abspath(args.worktree) if args.worktree else None
    if args.apply:
        if not wt:
            raise Refuse("--apply needs --worktree")
        if os.path.realpath(wt) == os.path.realpath(main_root):
            raise Refuse("refusing to write into the main checkout: --worktree must be the merge worktree")
        if not os.path.exists(os.path.join(wt, ".git")):
            raise Refuse(f"{wt} is not a git worktree")
    out_dir = args.out
    if not out_dir:
        if not args.apply:
            raise Refuse("a dry run needs --out SCRATCH_DIR")
        out_dir = os.path.join(UNIT_DIR, "apply-run-" + datetime.datetime.now().strftime("%Y%m%dT%H%M%S"))
    out_dir = os.path.abspath(out_dir)
    for forbidden in (main_root,):
        if os.path.realpath(out_dir) == os.path.realpath(forbidden) or \
                os.path.realpath(out_dir).startswith(os.path.realpath(forbidden) + os.sep):
            raise Refuse("--out must not be inside the main checkout")

    rep = Report()
    main = Main(main_root)
    rep.say(f"R2 apply.py   mode: {'APPLY' if args.apply else 'DRY RUN'}   run at {datetime.datetime.now().astimezone().isoformat(timespec='seconds')}")
    rep.say(f"  main checkout (read only): {main_root}")
    rep.say(f"  worktree: {wt or '(not given)'}    out: {out_dir}")
    rep.say(f"  BASE {BASE}  OURS {OURS}  THEIRS2 {THEIRS2}  CODEX {CODEX}   provenance date: {date}   heartbeat map: {hb_map}")

    rep.head("preconditions")
    rc, head = git(repo, "rev-parse", "HEAD", binary=False)
    if not rep.check("main checkout HEAD == OURS (fa82c1040...)", head.strip(), OURS_FULL):
        raise Refuse("main checkout HEAD moved since the analysis; re-analyse")
    for ref in (BASE, THEIRS2, CODEX):
        rc, _ = git(repo, "cat-file", "-e", ref + "^{commit}")
        rep.check(f"ref {ref} resolves", rc, 0)
    rc, mb = git(repo, "merge-base", OURS, THEIRS2, binary=False)
    rep.check("merge-base(OURS, THEIRS2) == BASE", mb.strip()[:9], BASE)
    plan = planned_paths()
    scope, dirty = scope_now(repo)
    rep.say(f"  in-scope paths now: {len(scope)}   planned: {len(plan)}   main checkout dirty tracked paths: {len(dirty)}")
    unplanned = sorted(scope - set(plan))
    rep.check("every in-scope path (diff OURS..THEIRS2 ∪ BASE..OURS ∪ BASE..CODEX ∪ main dirty, minus exclusions) is planned", unplanned, [])
    rep.check("every planned path is in scope now", sorted(set(plan) - scope), [])
    if unplanned and not args.allow_unplanned:
        raise Refuse(f"unplanned in-scope paths (a new dirty file in the main checkout?): {unplanned}")

    built: dict[str, bytes] = {}
    merged_act, act = build_activity(repo, main, rep)
    built["JOURNAL/activity.log"] = merged_act
    built[".proof-kind-history.jsonl"] = build_proof_kind(repo, main, rep, date)
    built[".retrospective.json"] = build_retrospective(repo, main, rep)
    built[".proof-metrics-db"], pm_last = build_proof_metrics(repo, main, rep)
    built[".process-experiments.jsonl"] = build_process_experiments(repo, main, rep, date, hb_map)
    built[".sorry-db"] = build_sorry_db(repo, main, rep, pm_last)
    guards_theirs_history(repo, main, rep)

    rep.head(".session-number   (merge commit keeps THEIRS2's blob 916; this script never writes it)")
    sn_main = main.read(".session-number")
    sn_t = must_show(repo, THEIRS2, ".session-number")
    rep.say(f"  BASE {must_show(repo, BASE, '.session-number')!r}  OURS {must_show(repo, OURS, '.session-number')!r}  "
            f"MAIN {sn_main!r}  THEIRS2 {sn_t!r}  CODEX {must_show(repo, CODEX, '.session-number')!r}"
            f"  MERGED (merge commit) {sn_t!r}")
    rep.check("THEIRS2 .session-number is 916 (the last CLOSED session of the merged history)", sn_t, b"916\n")
    if wt:
        wsn = os.path.join(wt, ".session-number")
        cur = open(wsn, "rb").read() if os.path.isfile(wsn) else None
        rep.check("worktree .session-number == THEIRS2's blob (if this fails, restore it with git in the worktree; "
                  "this script will not write it)", cur, sn_t)
    rep.say(f"  MAIN .session-number at this read: {sn_main!r} (913 = the open local session's working label; "
            f"917 = already set by the landing step)")
    rep.check("MAIN .session-number is 913 or 917", sn_main in (f"{LOCAL_LABEL}\n".encode(), f"{LOCAL_SESSION}\n".encode()))
    rc, js = git(repo, "ls-tree", "--name-only", THEIRS2, "JOURNAL/", binary=False)
    plain = sorted(int(m.group(1)) for m in (re.fullmatch(r"JOURNAL/session-0*(\d+)\.md", l) for l in js.splitlines()) if m)
    rep.check("917 == highest plain-numeric journal at THEIRS2 + 1 (what start-session.sh:66-72 would allocate)", plain[-1] + 1, LOCAL_SESSION)
    rep.check("no JOURNAL/session-917.md at THEIRS2, OURS or CODEX (the number is free)",
              [r for r in (THEIRS2, OURS, CODEX) if show(repo, r, "JOURNAL/session-917.md") is not None], [])

    # ---- assemble every planned path ----------------------------------------
    rep.head("blob-copy rules")
    content: dict[str, bytes] = dict(built)
    rule: dict[str, str] = {p: "BUILT" for p in built}
    for p in THEIRS_CHECK_ONLY:
        content[p], rule[p] = must_show(repo, THEIRS2, p), "THEIRS2 blob (CHECK ONLY, never written)"
    for p in RUNTIME_OURS:
        content[p], rule[p] = must_show(repo, OURS, p), "OURS blob (RUNTIME)"
    for p in OURS_ONLY:
        content[p], rule[p] = must_show(repo, OURS, p), "OURS blob (only OURS changed)"
        rep.check(f"{p}: THEIRS2 == BASE (only OURS changed it)", show(repo, THEIRS2, p) == show(repo, BASE, p))
    for p in THEIRS_HISTORY:
        content[p], rule[p] = must_show(repo, THEIRS2, p), "THEIRS2 blob (union == THEIRS2)"
    for p in REGEN_THEIRS:
        content[p], rule[p] = must_show(repo, THEIRS2, p), "THEIRS2 blob (REGENERABLE)"
        rep.check(f"{p}: OURS == BASE (no committed local version to lose)", show(repo, OURS, p) == show(repo, BASE, p))
    for p in RUNTIME_OURS:
        rep.check(f"{p}: OURS == BASE", show(repo, OURS, p) == show(repo, BASE, p))

    rep.head("output validity")
    for p, b in sorted(content.items()):
        if p.endswith(".jsonl"):
            try:
                n = len(jsonl_rows(b))
                ok = b.endswith(b"\n")
            except Exception as e:      # noqa: BLE001
                ok, n = False, str(e)
            rep.check(f"{p}: every line parses as JSON, file ends with newline ({n} rows)", ok)
        elif p in (".retrospective.json", ".proof-metrics-db", ".sorry-db"):
            try:
                json.loads(b)
                ok = True
            except Exception:           # noqa: BLE001
                ok = False
            rep.check(f"{p}: parses as JSON", ok)

    # ---- manifest, landing notes, snapshot ----------------------------------
    for p in sorted(set(content) - set(main.snap)):
        main.read(p)                         # snapshot every planned main file
    man = ["path\trule\tbytes\tlines\tsha256\tmerged_vs_OURS_blob\tmain_working_copy\tworktree_file_now\tlanding"]
    to_write = []
    skipped_regen = []
    for p in sorted(content):
        b = content[p]
        ours = show(repo, OURS, p)
        vs_ours = "same" if ours == b else ("new-path" if ours is None else "differs")
        ms = main.snap.get(p, {})
        if not ms.get("exists"):
            mw = "absent"
        else:
            mw = "clean" if (ours is not None and ms["sha256_used"] == sha256(ours) and ms["bytes_used"] == ms["bytes_on_disk_at_read"]) else "DIRTY"
        if wt:
            wf = os.path.join(wt, p)
            cur = open(wf, "rb").read() if os.path.isfile(wf) else None
            wnow = "absent" if cur is None else ("same" if cur == b else "differs")
            if cur != b and p not in THEIRS_CHECK_ONLY:
                if args.only_built and not (p in built or p in RUNTIME_OURS):
                    skipped_regen.append(p)      # R2-verify fix m6
                else:
                    to_write.append(p)
        else:
            wnow = "(no --worktree)"
        if vs_ours == "same":
            landing = "merge commit leaves the path as on main; main's working copy is not touched"
        elif mw == "DIRTY":
            landing = ("main's dirty copy is replaced by MERGED; its records are folded in" if p in built
                       else "main's dirty copy is replaced by MERGED (stale session-start snapshot, not kept)")
        else:
            landing = "updated normally"
        man.append("\t".join([p, rule[p], str(len(b)), str(nlines(b)), sha256(b), vs_ours, mw, wnow, landing]))
    for p, why in sorted(NOT_R2.items()):
        man.append("\t".join([p, "NOT R2: " + why, "", "", "", "", "", "", ""]))

    landing = ["path\trule\tmain_working_copy\tmerged_vs_OURS_blob\taction_at_landing"]
    for row in man[1:]:
        c = row.split("\t")
        if len(c) < 9 or c[1].startswith("NOT R2"):
            continue
        p_, rule_, vs_, mw_ = c[0], c[1], c[5], c[6]
        if mw_ != "DIRTY":
            continue
        if p_ == ".session-number":
            act_ = "SET ASIDE, land, then write 917 into main's working tree (LANDING.md step 4)"
        elif vs_ == "same":
            act_ = "LEAVE: the merge commit does not change this path, git does not touch main's live copy"
        elif p_ == "JOURNAL/activity.log":
            act_ = "SET ASIDE by rename, land, then append the tail the daemons wrote after the snapshot (LANDING.md step 3)"
        elif p_ in built:
            act_ = "SET ASIDE (backup), land: every record of main's dirty copy is in MERGED (CHECK.out)"
        elif p_ in THEIRS_HISTORY:
            act_ = "SET ASIDE (backup), land: guard in CHECK.out shows main's dirty copy holds no record THEIRS2 lacks"
        else:
            act_ = "SET ASIDE (backup), land: main's dirty copy is a stale session-start snapshot; regenerated at the session-917 close-out"
        landing.append("\t".join([p_, rule_, mw_, vs_, act_]))
    cnt = ["store\tunit\tBASE\tOURS\tMAIN_DIRTY\tTHEIRS2\tCODEX\tMERGED\tnote"] + ["\t".join(str(x) for x in c) for c in COUNTS]

    rw = ["merged_line\tmain_line\tlocal_block_line\tforms\tbyte_spans\tbefore\tafter"]
    for i, spans, old, new in act["rewrites"]:
        rw.append("\t".join([str(act["t_lines"] + i + 1), str(act["base_lines"] + i + 1), str(i + 1),
                             ",".join(f for _, _, f in spans), ",".join(f"{s}-{e}" for s, e, _ in spans),
                             old[:400].decode("utf-8", "replace"), new[:400].decode("utf-8", "replace")]))
    rw.append("")
    rw.append("# local-block lines that still contain 913 after the rewrite (NOT session markers; unchanged):")
    for i in act["left"]:
        rw.append("\t".join(["#", str(act["t_lines"] + i + 1), str(act["base_lines"] + i + 1), str(i + 1),
                             act["m_lines"][i][:200].decode("utf-8", "replace")]))

    snapshot = {
        "taken_at": datetime.datetime.now().astimezone().isoformat(timespec="seconds"),
        "main": main_root, "main_head": head.strip(), "mode": "apply" if args.apply else "dry-run",
        "note": ("What apply.py read from the LIVE main checkout. JOURNAL/activity.log keeps growing: the landing "
                 "step appends main's bytes after `bytes_used` (run apply.py --tail-since THIS_FILE). Any other "
                 "file whose sha256 changed after this snapshot means apply.py must be re-run."),
        "leak_lines_merged": act["leak_lines_merged"],
        "files": main.snap,
    }

    rep.head("SUMMARY")
    rep.say(f"  planned paths: {len(content)} resolved by R2 + {len(NOT_R2)} listed as not R2's")
    rep.say(f"  rules: " + ", ".join(f"{k} {v}" for k, v in collections.Counter(rule.values()).items()))
    if wt:
        rep.say(f"  worktree files that differ from the merged content ({len(to_write)}): {to_write}")
        if args.only_built:
            rep.say(f"  --only-built: {len(skipped_regen)} blob-copy path(s) differ in the worktree and are LEFT ALONE "
                    f"(regenerated there, or not yet applied): {skipped_regen}")
        rc_i, idx = git(wt, "diff", "--name-only", "--", *sorted(content), binary=False)
        rep.say(f"  planned paths whose worktree file differs from the worktree INDEX (not staged yet): "
                f"{[l for l in idx.splitlines() if l]}")
    rep.say("  record counts (also COUNTS.tsv):")
    for c in cnt:
        rep.say("    " + c.replace("\t", " | "))
    rep.say(f"  main-checkout dirty paths in R2's scope: {len(landing)-1}; of these the merge commit changes "
            f"{sum(1 for l in landing[1:] if not l.endswith('live copy'))} (they must be set aside before landing: landing-notes.tsv)")
    rep.say(f"  checks failed: {rep.failed}")
    rep.say("  RESULT: " + ("ALL CHECKS PASSED" if rep.failed == 0 else "SOME CHECK FAILED — nothing is written to the worktree"))

    # ---- write the out dir ---------------------------------------------------
    os.makedirs(os.path.join(out_dir, "tree"), exist_ok=True)
    for p, b in content.items():
        if p in built or args.full_tree:
            dst = os.path.join(out_dir, "tree", p)
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            with open(dst, "wb") as fh:
                fh.write(b)
    with open(os.path.join(out_dir, "MANIFEST.tsv"), "w", encoding="utf-8") as fh:
        fh.write("\n".join(man) + "\n")
    with open(os.path.join(out_dir, "landing-notes.tsv"), "w", encoding="utf-8") as fh:
        fh.write("\n".join(landing) + "\n")
    with open(os.path.join(out_dir, "COUNTS.tsv"), "w", encoding="utf-8") as fh:
        fh.write("\n".join(cnt) + "\n")
    with open(os.path.join(out_dir, "activity-rewrites.tsv"), "w", encoding="utf-8") as fh:
        fh.write("\n".join(rw) + "\n")
    with open(os.path.join(out_dir, "snapshot-main.json"), "w", encoding="utf-8") as fh:
        json.dump(snapshot, fh, indent=1)
        fh.write("\n")

    written = []
    if args.apply and rep.failed == 0:
        for p in to_write:
            if p in THEIRS_CHECK_ONLY or os.path.basename(p) == ".session-number":
                raise Refuse("internal error: .session-number must never be written")
            dst = os.path.join(wt, p)
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            with open(dst, "wb") as fh:
                fh.write(content[p])
            written.append(p)
        rep.say("")
        rep.say(f"  APPLIED: wrote {len(written)} file(s) into {wt}:")
        for p in written:
            rep.say(f"    {p}")
        if args.stage and written:
            rc, o = git(wt, "add", "--", *written, binary=False)
            rep.say(f"  git add rc={rc} {o.strip()}")
        else:
            rep.say("  not staged. To stage:  git -C " + wt + " add -- " + " ".join(written))
    with open(os.path.join(out_dir, "CHECK.out"), "w", encoding="utf-8") as fh:
        fh.write(rep.text())
    sys.stdout.write(rep.text())
    return 0 if rep.failed == 0 else 1


def verify_snapshot(args) -> int:
    snap = json.load(open(args.verify_snapshot, encoding="utf-8"))
    root = os.path.abspath(args.main)
    changed = 0
    for p, s in sorted(snap["files"].items()):
        full = os.path.join(root, p)
        if not s.get("exists"):
            if os.path.exists(full):
                print(f"NOW EXISTS   {p}")
                changed += 1
            continue
        b = open(full, "rb").read() if os.path.isfile(full) else None
        if b is None:
            print(f"GONE         {p}")
            changed += 1
        elif sha256(b) == s["sha256_used"]:
            pass
        elif p == "JOURNAL/activity.log" and sha256(b[: s["bytes_used"]]) == s["sha256_used"]:
            print(f"GREW         {p}: +{nlines(b[s['bytes_used']:])} lines after the snapshot (prefix intact) -> use --tail-since")
        elif p in RUNTIME_OURS:
            print(f"runtime      {p}: rewritten by this machine's daemons (ignored: its merged content is OURS' blob)")
        else:
            print(f"CHANGED      {p}")
            changed += 1
    print(f"{changed} input(s) changed besides the activity log's growth"
          + ("" if changed == 0 else " -> re-run apply.py before the merge commit is created"))
    return 0 if changed == 0 else 1


def tail_since(args) -> int:
    snap = json.load(open(args.tail_since, encoding="utf-8"))
    s = snap["files"]["JOURNAL/activity.log"]
    root = os.path.abspath(args.main)
    if not args.out:
        raise Refuse("--tail-since needs --out DIR")
    src = args.log_file or os.path.join(root, "JOURNAL/activity.log")
    b = open(src, "rb").read()
    print(f"reading {src} ({len(b)} bytes)")
    if sha256(b[: s["bytes_used"]]) != s["sha256_used"]:
        raise Refuse("main's activity.log no longer starts with the snapshotted content (rotated or edited)")
    if args.merge_ref:                                    # R2-verify fix m7
        rc1, got = git(root, "cat-file", "-s", f"{args.merge_ref}:JOURNAL/activity.log", binary=False)
        rc2, t_sz = git(root, "cat-file", "-s", f"{THEIRS2}:JOURNAL/activity.log", binary=False)
        if rc1 or rc2:
            raise Refuse(f"cannot read JOURNAL/activity.log at {args.merge_ref} or {THEIRS2}")
        want = int(t_sz) + s["bytes_used"] - s["base_prefix_bytes"]
        if int(got) != want:
            raise Refuse(f"this snapshot is not the one {args.merge_ref} was built from: the committed log has "
                         f"{int(got)} bytes, the snapshot implies {want}. Appending its tail would lose or repeat "
                         f"{abs(int(got) - want)} bytes of local lines. Use the snapshot of the apply run that was committed.")
        print(f"snapshot matches {args.merge_ref}: committed log {int(got)} bytes == THEIRS2 {int(t_sz)} + local block "
              f"{s['bytes_used'] - s['base_prefix_bytes']}")
    tail = b[s["bytes_used"]:]
    if tail and not tail.endswith(b"\n"):
        tail = tail[: tail.rfind(b"\n") + 1]
    lines = tail.split(b"\n")[:-1]
    out, n = [], 0
    for l in lines:
        nl, spans = rewrite_markers(l, LOCAL_LABEL, LOCAL_SESSION)
        if spans:
            n += 1
            print("rewritten:", nl[:160].decode("utf-8", "replace"))
        out.append(nl + b"\n")
    os.makedirs(args.out, exist_ok=True)
    dst = os.path.join(args.out, "activity.log.tail")
    with open(dst, "wb") as fh:
        fh.write(b"".join(out))
    print(f"{len(lines)} line(s) after the snapshot ({s['bytes_used']} bytes); {n} marker line(s) rewritten; wrote {dst}")
    print(f"next snapshot offset: {s['bytes_used'] + len(tail)} bytes")
    return 0


def main_cli() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--main", default=DEFAULT_MAIN, help="the live main checkout (read only)")
    ap.add_argument("--worktree", help="the merge worktree (read in a dry run; written only with --apply)")
    ap.add_argument("--out", help="scratch directory for the dry-run outputs")
    ap.add_argument("--apply", action="store_true", help="write the merged files into --worktree")
    ap.add_argument("--stage", action="store_true", help="with --apply: git add the written paths in --worktree")
    ap.add_argument("--full-tree", action="store_true", help="also materialise the blob-copy files under OUT/tree")
    ap.add_argument("--only-built", action="store_true",
                    help="write only the 6 built stores and the 5 runtime blobs; leave every other planned path as "
                         "it is in the worktree (use for any re-run after REGENERATE.md was executed)")
    ap.add_argument("--merge-ref", help="with --tail-since: the merge commit; refuse unless its activity.log has "
                                        "exactly the size this snapshot implies")
    ap.add_argument("--date", help="date recorded in provenance fields (default: today, local)")
    ap.add_argument("--heartbeat-map", help="old=new[,old=new] for local heartbeat numbers (default 672=680,673=681)")
    ap.add_argument("--allow-unplanned", action="store_true", help="do not stop on in-scope paths missing from the plan")
    ap.add_argument("--verify-snapshot", metavar="SNAPSHOT_JSON")
    ap.add_argument("--tail-since", metavar="SNAPSHOT_JSON")
    ap.add_argument("--log-file", help="with --tail-since: read this copy of main's activity.log (e.g. the one set "
                                       "aside at landing) instead of MAIN/JOURNAL/activity.log")
    args = ap.parse_args()
    try:
        if args.verify_snapshot:
            return verify_snapshot(args)
        if args.tail_since:
            return tail_since(args)
        return run(args)
    except Refuse as e:
        sys.stderr.write(f"REFUSED: {e}\n")
        return 2


if __name__ == "__main__":
    sys.exit(main_cli())
