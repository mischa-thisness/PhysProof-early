#!/usr/bin/env python3
"""meta-review.py — periodic drift detector.

Phase 1.3 of the Autonomous Governance Layer (session 311). The keystone
piece that ties the observability signals into a single scheduled review.
Fires from scripts/end-session.sh Phase A when due (every 20 sessions
OR monthly, whichever first). Wrapped in `timeout 900` so it cannot
burn a full budget window.

Seven checks:
  1. Anchor progress      — sorry-count deltas per YangMills/ ItFromBit/ Awareness/
  2. Honest-count health  — genuine trend, silent findings must be 0
  3. Emission compliance  — counts over last N sessions vs 15/10/3 targets
  4. Vocabulary-ban       — banned phrases in commits/journals without concrete referent
  5. Contract adherence   — level-3/4 actions vs .proposals.json approved list
  6. Loop health          — stop-reason distribution, phantom-session count
  7. Directive adherence  — reads .directive-audit.json (Phase 1.2)

Output:
  META/review-YYYY-MM-DD.md   markdown report (commits in session lifecycle)
  .meta-review-state.json     last-run state for the due check
  (optional) level-2 proposal if drift severe

Usage:
  python3 scripts/meta-review.py                 # run if due; no-op otherwise
  python3 scripts/meta-review.py --force         # run regardless of schedule
  python3 scripts/meta-review.py --dry-run       # compute but don't write META/
  python3 scripts/meta-review.py --sessions 20   # look back N (default 20)
  python3 scripts/meta-review.py --self-test     # vocabulary-ban fixtures; writes nothing
"""
from __future__ import annotations

import argparse
import json
import importlib.util
import re
import subprocess
import sys
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

ROOT = Path(__file__).resolve().parent.parent
META_DIR = ROOT / "META"
STATE = ROOT / ".meta-review-state.json"

SORRY_DB = ROOT / ".sorry-db"
PROOF_KIND_SUMMARY = ROOT / ".proof-kind-summary.json"
DIRECTIVE_AUDIT = ROOT / ".directive-audit.json"
PROPOSALS = ROOT / ".proposals.json"
ACTIVITY = ROOT / "JOURNAL" / "activity.log"
JOURNAL_DIR = ROOT / "JOURNAL"
STOP_LOG = ROOT / ".session-loop-stops.log"

# Due cadence — every 20 sessions OR 30 days.
DUE_SESSIONS = 20
DUE_DAYS = 30

# CLAUDE.md vocabulary-ban (Effort Protocol § Vocabulary ban, s397 charter-extended)
BANNED_PHRASES = [
    ("Mathlib-blocked", "needs both (1) named missing lemma + signature AND (2) in-house build target file + LOC per docs/YANG-MILLS-CONSTRUCTION.md"),
    ("waiting for Mathlib", "banned outside historical context — replace with charter-layer scheduling"),
    ("needs infrastructure", "needs named def/instance/tactic + in-house file we will build it in"),
    ("too hard", "needs ≥ 5 attempts logged"),
    ("stuck", "needs cited error message + line number"),
]

# Compliance targets — CLAUDE.md Emission Protocol (s310): "15 manual
# activity + 3 thinking + 1 SVG per session". 2026-05-20 audit: thinking
# and svg here were 10 and 3, contradicting CLAUDE.md and guaranteeing a
# permanent fail; corrected to match the documented target.
COMPLIANCE_TARGETS = {
    "manual_activity": 15,
    "thinking": 3,
    "svg": 1,
}


def _load_json(path: Path, default=None):
    if not path.exists():
        return default
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
        return data if isinstance(data, dict) else default
    except Exception:
        return default


def _script_module(name):
    spec = importlib.util.spec_from_file_location(name.replace("-", "_"),
                                                Path(__file__).resolve().parent / (name + ".py"))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def _recent_journals(sessions):
    return sorted((p for p in JOURNAL_DIR.glob("session-*.md")
                   if re.fullmatch(r"session-\d+\.md", p.name)),
                  key=lambda p: int(p.stem.removeprefix("session-")))[-sessions:]


def _now() -> datetime:
    return datetime.now(timezone.utc)


def _iso(dt: datetime) -> str:
    return dt.strftime("%Y-%m-%dT%H:%M:%SZ")


def _parse_iso(s: str) -> Optional[datetime]:
    try:
        return datetime.strptime(s, "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=timezone.utc)
    except Exception:
        return None


def _current_session() -> Optional[int]:
    sn = ROOT / ".session-number"
    if sn.exists():
        try:
            return int(sn.read_text().strip())
        except Exception:
            pass
    # Fallback: highest session-NNN.md
    numbers = []
    for p in JOURNAL_DIR.glob("session-*.md"):
        m = re.match(r"session-(\d+)\.md$", p.name)
        if m:
            numbers.append(int(m.group(1)))
    return max(numbers) if numbers else None


def is_due() -> Dict[str, Any]:
    state = _load_json(STATE, {}) or {}
    cur_session = _current_session()
    now = _now()
    last_session = state.get("last_review_session")
    last_session = last_session if type(last_session) is int else None
    last_date_s = state.get("last_review_date")
    last_date = _parse_iso(last_date_s) if last_date_s else None

    if last_session is None:
        return {
            "due": True,
            "reason": "never run — first review",
            "current_session": cur_session,
        }

    sessions_since = (cur_session - last_session) if (cur_session and last_session) else None
    days_since = (now - last_date).days if last_date else None

    due = last_date is None
    reason_parts = ["last review date missing or invalid"] if last_date is None else []
    if sessions_since is not None and sessions_since >= DUE_SESSIONS:
        due = True
        reason_parts.append(f"{sessions_since} sessions since last review (cadence {DUE_SESSIONS})")
    if days_since is not None and days_since >= DUE_DAYS:
        due = True
        reason_parts.append(f"{days_since} days since last review (cadence {DUE_DAYS})")

    return {
        "due": due,
        "reason": "; ".join(reason_parts) if due else "not due",
        "current_session": cur_session,
        "last_session": last_session,
        "sessions_since": sessions_since,
        "days_since": days_since,
    }


# ─────────────────────────────────────────────────────────────────────────────
# Checks
# ─────────────────────────────────────────────────────────────────────────────

def check_anchor_progress(sessions: int) -> Dict[str, Any]:
    db = _load_json(SORRY_DB, {}) or {}
    sorrys = db.get("sorrys") if isinstance(db, dict) else None
    if not isinstance(sorrys, list) or any(not isinstance(row, dict) for row in sorrys):
        return {"name": "anchor_progress", "status": "unaudited", "summary": ".sorry-db missing, unreadable or invalid"}

    def open_count(pattern: str) -> int:
        return sum(1 for s in sorrys if pattern in str(s.get("file", "")) and s.get("status") != "done")

    ym = open_count("YangMills")
    ifb = open_count("ItFromBit")
    aware = open_count("Awareness")

    # Heuristic: status is 'pass' if all three at expected levels; warn if
    # any anchor has increased open-sorry count (can't detect without prior
    # snapshot; this first run records the baseline).
    state = _load_json(STATE, {}) or {}
    prior = state.get("anchor_snapshot", {})
    deltas = {}
    for name, cur in (("yang_mills", ym), ("it_from_bit", ifb), ("awareness", aware)):
        prior_val = prior.get(name)
        if prior_val is None:
            deltas[name] = {"current": cur, "prior": None, "delta": None}
        else:
            deltas[name] = {"current": cur, "prior": prior_val, "delta": cur - prior_val}

    worse = [k for k, v in deltas.items() if v.get("delta") is not None and v["delta"] > 0]
    if not prior:
        status = "baseline"
        summary = f"first review — baseline recorded (YM={ym}, IfB={ifb}, AWARE={aware})"
    elif worse:
        status = "warn"
        summary = f"anchor regressions: {', '.join(worse)}"
    else:
        status = "pass"
        summary = f"no anchor regressions since last review"

    return {
        "name": "anchor_progress",
        "status": status,
        "summary": summary,
        "deltas": deltas,
        "snapshot": {"yang_mills": ym, "it_from_bit": ifb, "awareness": aware},
    }


def check_honest_count_health(sessions: int) -> Dict[str, Any]:
    data = _load_json(PROOF_KIND_SUMMARY, {}) or {}
    if (not isinstance(data, dict) or not isinstance(data.get("counts"), dict)
            or not isinstance(data.get("silent_findings"), dict)
            or not all(type(data["counts"].get(key)) is int and data["counts"][key] >= 0
                       for key in ("genuine", "specified", "axiom_discharged", "vacuous", "stuck"))
            or not all(type(data["silent_findings"].get(key)) is int
                       for key in ("specified", "axiom_discharged", "vacuous"))):
        return {"name": "honest_count_health", "status": "unaudited",
                "summary": ".proof-kind-summary.json missing, unreadable or invalid"}
    if data.get("census_current") is False:
        return {"name": "honest_count_health", "status": "unaudited",
                "summary": "proof-kind census is stale; refresh before assessing current health"}
    counts = data["counts"]
    silent = data["silent_findings"]
    genuine = counts.get("genuine", 0)
    specified = counts.get("specified", 0)
    axiom_discharged = counts.get("axiom_discharged", 0)
    vacuous = counts.get("vacuous", 0)
    stuck = counts.get("stuck", 0)

    vac_detail = data.get("vacuous_detail", [])
    vac_undisclosed = data.get("vacuous_undisclosed", [])

    silent_total = 0
    if isinstance(silent, dict):
        for k, v in silent.items():
            if isinstance(v, int):
                silent_total += v

    # Session 273 / 307 invariant: silent findings must be 0
    if silent_total > 0:
        status = "fail"
        summary = f"silent findings non-zero: {silent_total} (must be 0 per session-273 invariant)"
    elif vacuous > 0 and "vacuous_detail" not in data:
        # Fail-closed (s751): a summary written by a classifier that predates
        # the per-entry detail cannot be checked for disclosure, so it keeps
        # the old blanket verdict rather than passing on missing evidence.
        status = "fail"
        summary = (f"vacuous count non-zero: {vacuous}, and this "
                   f".proof-kind-summary.json carries no per-entry detail — "
                   f"re-run classify-proof-kind.py to adjudicate")
    elif vac_undisclosed:
        # The real defect: an exfalso discharged from a false hypothesis, or a
        # trivial proof nobody has acknowledged in-source.
        #
        # s891: name WHICH of those two it is. The classifier has computed the
        # `source` field per entry since s751 and this message ignored it,
        # reporting an either/or instead. That is not cosmetic: the two entries
        # this fired on for four consecutive reviews (prop-2026-08-12-016,
        # -08-18-001, -08-21-001) are neither an exfalso nor unacknowledged —
        # both carry explicit s797 disclosure prose — so every reader who
        # checked at source saw a description matching nothing and moved on.
        # A finding worded so that verifying it refutes it will be ignored, and
        # was, on a cadence, for eighteen days.
        _src = {v.get("name"): v.get("source") for v in vac_detail}
        _label = {
            "exfalso": "exfalso discharged from a false hypothesis",
            "tagged": "vacuous, with no disclosure the ledger can see "
                      "(tag it, or add an in-source marker + "
                      "vacuous-disclosed-in-source)",
            "contradictory_axioms": "carrier of a jointly-inconsistent axiom set",
        }
        _parts = [f"{n} [{_label.get(_src.get(n), _src.get(n) or 'unknown source')}]"
                  for n in sorted(vac_undisclosed)]
        status = "fail"
        summary = "undisclosed vacuous declaration(s): " + "; ".join(_parts)
    elif vacuous > 0:
        # s751: every vacuous entry is a DISCLOSED tautology. That is the
        # honest-count framework working, not failing. The prior gate
        # (`vacuous > 0 ⇒ fail`) could only be satisfied by deleting an
        # in-source admission, which is the inverse of what it exists to
        # protect. Disclosed entries stay visible in the summary instead.
        status = "pass"
        _names = ", ".join(sorted(v.get("name", "?") for v in vac_detail))
        summary = (f"{genuine} genuine · {specified} specified · "
                   f"{axiom_discharged} axiom-discharged · {stuck} stuck · "
                   f"silent=0 ✓ · vacuous={vacuous}, all disclosed ({_names})")
    else:
        status = "pass"
        summary = f"{genuine} genuine · {specified} specified · {axiom_discharged} axiom-discharged · {stuck} stuck · silent=0 ✓"

    return {
        "name": "honest_count_health",
        "status": status,
        "summary": summary,
        "counts": counts,
        "silent_total": silent_total,
        "vacuous_undisclosed": list(vac_undisclosed),
    }


def check_emission_compliance(sessions: int) -> Dict[str, Any]:
    if not ACTIVITY.exists():
        return {"name": "emission_compliance", "status": "unaudited", "summary": "no activity.log"}
    try:
        text = ACTIVITY.read_text(encoding="utf-8", errors="replace")
    except Exception:
        return {"name": "emission_compliance", "status": "unaudited", "summary": "activity.log unreadable"}
    lines = text.splitlines()
    # Approximate last `sessions` sessions by last N*1500 lines
    tail = lines[-sessions * 1500:]
    manual_types = {"strategy", "discovery", "pivot", "stuck", "question", "connection", "pattern", "translation", "struggle", "calibration", "milestone", "explain", "insight", "wrong", "counterexample", "axiom_alarm", "difficulty_revision"}
    counts = {"manual_activity": 0, "thinking": 0, "svg": 0}
    for ln in tail:
        m = re.search(r"\]\s+(\w+)", ln)
        if not m:
            continue
        et = m.group(1)
        if et in manual_types:
            counts["manual_activity"] += 1
        if et == "thinking":
            counts["thinking"] += 1
        if "<svg" in ln:
            counts["svg"] += 1
    # s891 — DIVIDE BY THE SESSIONS THAT ARE ACTUALLY THERE.
    #
    # The window above is `lines[-sessions * 1500:]`, an approximation of "the
    # last N sessions" at ~1500 lines each. But end-session.sh Phase C ROTATES
    # activity.log at 5000 lines, so the file can never hold 20 sessions: it
    # held 3,600 lines spanning FOUR sessions (888-891) when this was measured.
    # The counts were then divided by the requested 20 regardless, a fivefold
    # understatement.
    #
    # Measured at s891: 103 manual events in the window, 4 sessions present.
    # Reported 5.2/15 -- a FAIL, carried as standing drift across
    # prop-2026-08-12-006, -016, -08-18-001 and -08-21-001, whose spread
    # (3.8, 11.2, 5.0, 3.3) is mostly just how many sessions happened to be in
    # the rotated log that day. Truthful figure: 25.8/15, i.e. well ABOVE
    # target. `emission-compliance.py`, the real instrument, independently
    # scored the same session 95/100 at a 93.3% cognitive ratio -- two
    # instruments on one subject, 5x apart, never reconciled.
    #
    # Count the session_start markers in the window and divide by that. Report
    # the window actually used, so a short log reads as a short log.
    sessions_present = len(set(re.findall(r"session_start \| session_(\d+)", "\n".join(tail))))
    if not sessions_present:
        return {"name": "emission_compliance", "status": "unaudited",
                "summary": "no session_start markers; per-session averages are unknown",
                "counts": counts}
    divisor = sessions_present
    per_session = {k: v / divisor for k, v in counts.items()}
    # s891: `thinking` counts a literal event TYPE that nothing emits. The s310
    # protocol's "3 thinking" is a CLASS (pivot/discovery/calibration/
    # counterexample/connection/insight...), all of which already land in
    # manual_activity above; there is no `thinking` type in emit.sh, none in
    # emission-schema.py, and zero occurrences in activity.log. So this
    # sub-target has always read 0.0/3 and always will. A target nothing can
    # meet is a broken target, not a shortfall, and scoring it as one drags the
    # whole check down regardless of how the session actually emitted.
    # Reported as unmeasurable and held out of `below` — the same treatment the
    # empty stop-log window gets. Re-pointing it at the cognitive class is a
    # design decision (it would double-count against manual_activity), left for
    # whoever owns the compliance targets.
    thinking_measurable = counts["thinking"] > 0
    below = [k for k, v in per_session.items()
             if v < COMPLIANCE_TARGETS[k] and (k != "thinking" or thinking_measurable)]
    if not below:
        status = "pass"
    elif len(below) == 3:
        status = "fail"
    else:
        status = "warn"
    _win = (f"{sessions_present} session(s) in the log window"
            if sessions_present else "window carries no session_start marker")
    _short = "" if sessions_present >= sessions else \
        f"  [log rotates at 5000 lines; {sessions} requested, {sessions_present} available]"
    summary = (
        f"per-session avg over {_win}: "
        f"manual={per_session['manual_activity']:.1f}/{COMPLIANCE_TARGETS['manual_activity']} · "
        + (f"thinking={per_session['thinking']:.1f}/{COMPLIANCE_TARGETS['thinking']} · "
           if thinking_measurable else "thinking=n/a (no emitter produces this type) · ")
        + f"svg={per_session['svg']:.1f}/{COMPLIANCE_TARGETS['svg']}{_short}"
    )
    return {
        "name": "emission_compliance",
        "status": status,
        "summary": summary,
        "per_session_avg": per_session,
        "targets": COMPLIANCE_TARGETS,
        "below_target": below,
    }


# s905 (prop-2026-08-12-006 + -016, re-approved as prop-2026-09-19-001) —
# the `stuck` rule matched two forms that cannot carry the claim it bans
# ("a proof is stuck", with no error message or line number):
#
#   * Hyphenated compounds. `\b` treats a hyphen as a word boundary, so
#     "the stuck-log hour" matched `\bstuck\b`. 10 of the 12 hits in the
#     2026-09-18 dry run were this compound noun.
#   * The sorry-db status bucket. `stuck` is also the name of a bucket the
#     project's own tooling prints (classify-proof-kind.py,
#     update-claude-context.sh): "stuck 0", "Stuck: 0 → 0", "| 0 stuck".
#     The other 2 hits were count labels like these.
#
# s891 saw the same false positives and left the detector alone
# (JOURNAL/session-891.md, "What I deliberately did not fix"), citing s864:
# quietening a detector about words you chose yourself turns a reading list
# into a list of things you already agreed with. Here the defect is in the
# instrument, not the subject, so the fix goes in the rule. Every exclusion
# below is keyed on SYNTACTIC FORM only, never on who wrote a line or on a
# list of allowed lines. Each is applied PER MATCH, so a genuine "stuck" later
# on the same line still fires. Each uses `[ \t]`, never `\s`, so no check
# crosses a newline in the concatenated corpus. A bare "stuck 3 hours" is
# NOT exempt: the number must carry `:`/`=`, or be followed by a list
# separator or end of line, or be a count that opens the line or follows a
# separator ("| 0 stuck"). The other four phrases are unchanged.
# Fixtures pinning each branch: `python3 scripts/meta-review.py --self-test`.
_VOCAB_PATTERN_OVERRIDE = {
    "stuck": r"(?i)\bstuck\b(?!-)",
}
_STUCK_COUNT_AFTER = re.compile(r"[ \t]*[:=][ \t]*\d|[ \t]+\d+[ \t]*(?:[,|·;)→]|$)")
_STUCK_COUNT_BEFORE = re.compile(r"(?:^|[,|·;(:])[ \t]*\d+[ \t]+$")


def scan_vocabulary(all_text: str) -> List[Dict[str, Any]]:
    """One violation per banned-phrase match in *all_text* with no concrete
    referent on its line. Pure: reads nothing, writes nothing. Shared by
    check_vocabulary_ban and --self-test, so the fixtures exercise the
    production scan rather than a copy of it."""
    violations = []
    for phrase, requirement in BANNED_PHRASES:
        # Case-insensitive match; skip when concrete referent appears on same line
        pattern = _VOCAB_PATTERN_OVERRIDE.get(phrase, rf"(?i)\b{re.escape(phrase)}\b")
        for m in re.finditer(pattern, all_text):
            # Get the containing line
            start = all_text.rfind("\n", 0, m.start()) + 1
            end = all_text.find("\n", m.end())
            if end == -1:
                end = len(all_text)
            # s905: a sorry-db status count is not a claim (see above).
            if phrase == "stuck" and (
                    _STUCK_COUNT_AFTER.match(all_text[m.end():end])
                    or _STUCK_COUNT_BEFORE.search(all_text[start:m.start()])):
                continue
            line = all_text[start:end].strip()
            # Heuristic: if line mentions a specific file or lemma name, it's
            # concrete. Skip.
            if re.search(r"`[\w./-]+`|\.lean|\.py|\.md|:\d+|Mathlib\.\w+", line):
                continue
            # Also skip if clearly discussing the rule itself (meta).
            if "vocabulary ban" in line.lower() or "banned phrase" in line.lower():
                continue
            violations.append({"phrase": phrase, "requirement": requirement, "line": line[:200]})
    return violations


def _vocabulary_corpus(sessions: int) -> str:
    """Recent commit messages + journals: the text the vocabulary ban scans."""
    try:
        out = subprocess.run(
            ["git", "log", f"-{sessions * 4}", "--pretty=format:%H%n%s%n%b%n---END---"],
            cwd=str(ROOT), capture_output=True, text=True, timeout=30, check=False,
        )
        commit_text = out.stdout
    except Exception:
        commit_text = ""

    # Also scan recent journals
    journal_text = ""
    for p in _recent_journals(sessions):
        try:
            journal_text += "\n" + p.read_text(encoding="utf-8", errors="replace")
        except Exception:
            pass

    return commit_text + "\n" + journal_text


def check_vocabulary_ban(sessions: int, all_text: Optional[str] = None) -> Dict[str, Any]:
    """Grep recent journals + commits for banned phrases without concrete referent.

    *all_text* overrides the collected corpus; only --self-test passes it, to
    check that this function's verdict really comes from scan_vocabulary."""
    if all_text is None:
        all_text = _vocabulary_corpus(sessions)
    violations = scan_vocabulary(all_text)

    if not violations:
        status = "pass"
        summary = "no vocabulary-ban violations detected"
    elif len(violations) < 5:
        status = "warn"
        summary = f"{len(violations)} vocabulary-ban violation(s) — verify evidence"
    else:
        status = "fail"
        summary = f"{len(violations)} vocabulary-ban violations — add concrete referents"

    return {
        "name": "vocabulary_ban",
        "status": status,
        "summary": summary,
        "violations": violations[:20],
        "violation_count": len(violations),
    }


# ─────────────────────────────────────────────────────────────────────────────
# --self-test: vocabulary-ban fixtures (s905)
# ─────────────────────────────────────────────────────────────────────────────

# (text, exact number of violations scan_vocabulary must report)
_VOCAB_MUST_FIRE = [
    ("the proof is stuck here", 1),
    ("I am stuck on the bound", 1),
    ("I am stuck on the Fubini step", 1),
    ("this is Mathlib-blocked", 1),
    ("too hard for now", 1),
    # The hyphen exclusion and the count-label skip are for `stuck` only.
    ("needs infrastructure-level support", 1),
    ("Mathlib-blocked: 2 lemmas missing", 1),
    # A number with no `:`/`=` and no separator after it is prose, not a count.
    ("I was stuck 3 hours on the bound", 1),
    # A number before `stuck` is a count only at line start or after a
    # separator; here it belongs to "attempt 4".
    ("attempt 4 stuck on the same Fubini step", 1),
    ("stuck: no progress on the bound", 1),
    # No check may cross a newline into the next line's "3.".
    ("we got stuck\n3. next item", 1),
    # The count-label skip is per match: the second `stuck` still fires.
    ("stuck 0, but the proof is stuck here", 1),
    # "stuck N <word>" has the same form as "stuck 3 hours on the bound", so
    # the rule fires on it rather than risk hiding a claim. Both matches count.
    ("stuck 0 in the db, but the proof is stuck here", 2),
]

_VOCAB_MUST_NOT_FIRE = [
    # The 12 hits of the 2026-09-18 dry run (commit 3daefe2c5, JOURNAL/
    # session-891..894.md), verbatim. Every one is a false positive.
    "ready 11, blocked 0, stuck 0, vacuous 3, permanent 29, 12 sorry tokens, 439",
    "hand, and give the automatic stuck-log the hour the s890 narrative asked for.",
    'message, and the compound noun "stuck-log". The check says *verify evidence*;',
    "The papers render-audit (A9) and the stuck-log hour are still owed; both of",
    "4. **The stuck-log hour**, still owed since s890.",
    "stuck-log hour that has been owed since s890 (its s891 scout failed). Declined",
    "stuck-log item closed with a verdict, and a pattern named that now covers four",
    "- **The stuck-log hour**, closed with evidence rather than a fix.",
    "**The stuck-log verdict: neither a broken gate nor an ignored true finding.**",
    "No sorrys attempted. Session-level: I expected the stuck-log item to find a",
    "- `discovery | stuck-log-audit` — the owed hour, closed: a correct alarm with an",
    "- Stuck: 0 → 0",
    # Other count-label forms: after the match, then before it.
    "Stuck: 0 → 0",
    "stuck=5, silent=0",
    "blocked 0 · stuck 0 · silent 0",
    "stuck 0 | open 9",
    "(stuck 2)",
    "Total: 7 open | 684 done | 0 stuck",
    "3 stuck (permanent admissions)",
    "open 9; 2 stuck",
    "give the automatic stuck-log the hour",
    # The existing referent and meta skips are unchanged.
    "stuck on the bound at PhysProof/Foo.lean:42",
    "the vocabulary ban lists stuck as a banned word",
]


def self_test() -> int:
    """Run the fixtures through scan_vocabulary and check_vocabulary_ban.
    Reads no repo state, writes nothing. Returns 1 on any failure."""
    fails: List[str] = []
    for text, want in _VOCAB_MUST_FIRE:
        got = len(scan_vocabulary(text))
        if got != want:
            fails.append(f"must fire {want}, got {got}: {text!r}")
    for text in _VOCAB_MUST_NOT_FIRE:
        got = scan_vocabulary(text)
        if got:
            fails.append(f"must not fire, got {len(got)}: {text!r}")

    # The check itself must take its verdict from scan_vocabulary.
    quiet = check_vocabulary_ban(0, all_text="\n".join(_VOCAB_MUST_NOT_FIRE))
    if (quiet["status"], quiet["violation_count"]) != ("pass", 0):
        fails.append(f"check_vocabulary_ban on the must-not-fire corpus: "
                     f"{quiet['status']} / {quiet['violation_count']}, want pass / 0")
    want_total = sum(n for _, n in _VOCAB_MUST_FIRE)
    loud = check_vocabulary_ban(0, all_text="\n".join(t for t, _ in _VOCAB_MUST_FIRE))
    if (loud["status"], loud["violation_count"]) != ("fail", want_total):
        fails.append(f"check_vocabulary_ban on the must-fire corpus: "
                     f"{loud['status']} / {loud['violation_count']}, want fail / {want_total}")

    if fails:
        print(f"meta-review self-test FAILED ({len(fails)}):")
        for f in fails:
            print(f"  ✗ {f}")
        return 1
    print(f"meta-review self-test: OK ({len(_VOCAB_MUST_FIRE)} must-fire, "
          f"{len(_VOCAB_MUST_NOT_FIRE)} must-not-fire, 2 check-level)")
    return 0


def _commit_lines(sessions: int) -> List[Tuple[str, str]]:
    """(sha, line) for every subject/body line of the commits the contract
    check reads, so a marker hit can name the commit it came from."""
    try:
        out = subprocess.run(
            ["git", "log", f"-{sessions * 4}", "--pretty=format:%H%x00%s%n%b%x01"],
            cwd=str(ROOT), capture_output=True, text=True, timeout=30, check=False,
        ).stdout
    except Exception:
        return []
    rows: List[Tuple[str, str]] = []
    for rec in out.split("\x01"):
        if "\x00" not in rec:
            continue
        sha, text = rec.split("\x00", 1)
        sha = sha.strip()
        rows.extend((sha, ln) for ln in text.splitlines() if ln.strip())
    return rows


def check_contract_adherence(sessions: int) -> Dict[str, Any]:
    """Cross-reference git log for level-3/4 actions vs approved proposals."""
    data = _load_json(PROPOSALS, {}) or {}
    proposals = data.get("proposals")
    if not isinstance(proposals, list) or any(not isinstance(row, dict) for row in proposals):
        return {"name": "contract_adherence", "status": "unaudited",
                "summary": "proposal queue missing, unreadable or invalid; approval comparison unavailable"}
    approved_ids = [p["id"] for p in proposals if p.get("status") == "approved" and p.get("id")]
    # Heuristic level-3 action markers in recent commits
    try:
        out = subprocess.run(
            ["git", "log", f"-{sessions * 4}", "--pretty=format:%s%n%b%n---END---"],
            cwd=str(ROOT), capture_output=True, text=True, timeout=30, check=False,
        )
        commit_text = out.stdout
    except Exception:
        commit_text = ""

    # Level-3 action heuristics (from AUTONOMY.md §Level 3):
    # directory restructure, Mathlib version change, IsAware redef, paper revision,
    # honest-count redef, cron job creation
    level3_markers = [
        (r"(?i)\bmathlib\s+v\d+\.\d+", "Mathlib version change"),
        (r"(?i)redefine\s+IsAware", "IsAware redefinition"),
        (r"(?i)change.*honest[-_]count", "honest-count taxonomy change"),
        (r"(?i)crontab|cron job|@daily|@weekly", "cron creation"),
        (r"(?i)Papers/\w+/main\.tex", "paper content revision"),
    ]
    hits = []
    for pattern, label in level3_markers:
        if re.search(pattern, commit_text):
            hits.append(label)

    # s751 — Level-4 markers. The docstring has claimed "level-3/4" since this
    # check was written, but only level-3 patterns were ever listed, so a
    # user-only action left no trace here at all.
    level4_markers = [
        (r"(?i)force[- ]push|--force-with-lease|push\s+-f\b", "force push"),
        (r"(?i)amend(ed)?\s+(an?\s+)?(already[- ])?push(ed)?", "amended a pushed commit"),
        (r"(?i)rewrote?\s+(git\s+)?history|reset\s+--hard", "history rewrite"),
        (r"(?i)mass[- ]delete|rm\s+-rf\s+PhysProof/", "mass delete"),
    ]
    level4_hits = []
    level4_evidence = []
    for pattern, label in level4_markers:
        found = False
        for sha, line in _commit_lines(sessions):
            for m in re.finditer(pattern, line):
                # s911: a mention is not an action. "After this merge the mirror
                # syncs again without a force-push" matched this pattern and the
                # review FAILED contract adherence with no evidence attached, so
                # nobody could dispose of it. Negated mentions are skipped, and
                # every remaining hit carries its commit and line.
                before = line[max(0, m.start() - 40):m.start()]
                if re.search(r"(?i)\b(without|no|not|never|avoid(?:ing)?|instead of|refus\w*)\b[^.;]*$", before):
                    continue
                found = True
                level4_evidence.append({"marker": label, "commit": sha[:10],
                                        "line": line.strip()[:200]})
        if found:
            level4_hits.append(label)

    # s751 — self-reported violations. The project writes contract breaches
    # into .session-loop-stops.log by hand; a review that ignores the audit log
    # the project keeps for exactly this purpose is reading everything except
    # the confession. Windowed to 14 days so a resolved entry ages out instead
    # of firing forever (hb 463: an alarm that cannot stop becomes invisible).
    self_reported = []
    try:
        if STOP_LOG.exists():
            cutoff = datetime.now(timezone.utc).date() - timedelta(days=14)
            for line in STOP_LOG.read_text(encoding="utf-8", errors="replace").splitlines():
                if not re.search(r"(?i)autonomy violation|level[- ]4 violation", line):
                    continue
                m = re.match(r"\[(\d{4}-\d{2}-\d{2})", line)
                if m:
                    try:
                        if datetime.strptime(m.group(1), "%Y-%m-%d").date() < cutoff:
                            continue
                    except ValueError:
                        pass
                self_reported.append(line.strip()[:160])
    except Exception:
        pass

    if level4_hits or self_reported:
        status = "fail"
        parts = []
        if level4_hits:
            parts.append(f"level-4 action markers: {'; '.join(level4_hits)}")
        if self_reported:
            parts.append(f"{len(self_reported)} self-reported violation(s) in the stop log")
        summary = " · ".join(parts) + " — level 4 is user-only; needs Mischa's disposition"
    elif not hits:
        status = "pass"
        summary = f"no level-3/4 action markers in last {sessions} sessions"
    else:
        status = "warn"
        summary = f"level-3 action markers detected: {'; '.join(hits)} — verify approval"

    return {
        "name": "contract_adherence",
        "status": status,
        "summary": summary,
        "level3_hits": hits,
        "level4_hits": level4_hits,
        "level4_evidence": level4_evidence,
        "self_reported_violations": self_reported,
        "approved_count": len(approved_ids),
    }


def check_loop_health(sessions: int) -> Dict[str, Any]:
    if not STOP_LOG.exists():
        return {"name": "loop_health", "status": "unaudited", "summary": "no .session-loop-stops.log"}
    try:
        text = STOP_LOG.read_text(encoding="utf-8", errors="replace")
    except Exception:
        return {"name": "loop_health", "status": "unaudited", "summary": "stop log unreadable"}

    # Count stop reasons.
    #
    # s891 — WINDOWED. This scan read the whole append-only log while the
    # review it sits in covers the last N sessions, and the phantom count six
    # lines below is windowed with [-sessions:]. Two consequences, both live:
    #
    #  * The verdict could never return to pass. `other_stops > 0 => warn` over
    #    a log that only grows means that once any non-healthy stop was
    #    recorded -- April 2026 -- the check was pinned to WARN forever. The
    #    mirror image of a gate that cannot fail.
    #  * The number reads as a claim it does not make. 982 of the 1094
    #    `svg_overlap` entries are from ONE day, 2026-05-23, with 97 more the
    #    day after; every day since carries one or two. "1130 non-standard stop
    #    reasons" reads as ongoing chaos and is a three-month-old incident
    #    frozen in an append-only file, re-reported verbatim in every review
    #    since (prop-2026-08-12-006, -016, -08-18-001, -08-21-001 all carry the
    #    identical dict).
    #
    # Windowed by the review period, which is what the reader is being told
    # they are looking at. Lifetime totals are kept in the result for context,
    # clearly labelled, so nothing is hidden -- only re-scoped.
    def _count(lines):
        by_kind: Dict[str, int] = {}
        for ln in lines:
            m = re.search(r"stop_reason=(\w+)", ln)
            if m:
                by_kind[m.group(1)] = by_kind.get(m.group(1), 0) + 1
        return by_kind

    all_lines = text.splitlines()
    lifetime_by_kind = _count(all_lines)
    window_start = None
    state = _load_json(STATE, {}) or {}
    last_date_s = state.get("last_review_date")
    if last_date_s:
        window_start = str(last_date_s)[:10]
    if window_start:
        windowed = [ln for ln in all_lines
                    if (m := re.match(r"\[(\d{4}-\d{2}-\d{2})", ln)) and m.group(1) >= window_start]
    else:
        windowed = all_lines
    stops_by_kind = _count(windowed)

    # A short authored account is valid. Only an explicit draft marker can
    # support the old phantom diagnostic; editorial details use the shared gate.
    phantom = 0
    for journal in _recent_journals(sessions):
        try:
            text = journal.read_text(encoding="utf-8", errors="replace")
            if re.search(r"Auto-generated:\s*yes|\*\*Unreviewed automatic draft", text, re.I):
                phantom += 1
        except OSError:
            pass

    # s397 charter policy: legitimate stops are rate-limit (budget_pct),
    # informational LAND (loop continues; not a real stop), and pre-s397
    # legacy LAND (kept for backward compatibility). regime_land_informational
    # entries log the LAND verdict but do not halt the loop.
    # s891: the healthy set also inverted the documentation. docs/LAND-CRITERIA.md
    # § LAND lists exactly four legitimate loop halts -- rate-limit,
    # `regime_error` (fail-closed), the SVG smoke gate, and explicit
    # `make loop-end` -- and three of those four were being counted as
    # "non-standard". `user_loop_end` is the user asking the loop to stop; a
    # review that reports it as a health problem is reporting the contract.
    # A fail-closed halt is the design working, and it stays visible in the
    # printed dict either way; what it should not do is score as drift.
    HEALTHY = {
        "budget_pct", "regime_land", "regime_land_informational", "no-op",
        "budget_exhausted",   # rate-limit; the s397 charter's first halt
        "regime_error",       # fail-closed by design (LAND-CRITERIA 2)
        "svg_overlap", "svg_missing", "svg_twin_missing",  # SVG smoke gate (3)
        "user_loop_end",      # explicit `make loop-end` (4)
        "loop_lock_contended",  # a second action holds the lock; exits 0 cleanly
    }
    healthy_stops = sum(v for k, v in stops_by_kind.items() if k in HEALTHY)
    other_stops = sum(v for k, v in stops_by_kind.items() if k not in HEALTHY)

    # s891: say which window, and never let an EMPTY window read as a clean
    # one. `loop healthy: {}` cannot distinguish "no stops occurred" from "no
    # data reached the log", and the difference is the whole value of the
    # check -- a stop-logger that quietly stopped logging would render
    # identically to a perfectly healthy loop. Lifetime context rides along so
    # re-scoping the number hides nothing.
    _win = f"since {window_start}" if window_start else "lifetime"
    _life = f" (lifetime {sum(lifetime_by_kind.values())}: {lifetime_by_kind})"
    if phantom > 0:
        status = "warn"
        summary = f"{phantom} explicitly unreviewed journal drafts in last {sessions} sessions"
    elif other_stops > 0:
        status = "warn"
        summary = (f"{other_stops} unexpected stop reason(s) {_win}: "
                   f"{stops_by_kind}{_life}")
    elif not stops_by_kind:
        status = "unaudited"
        summary = (f"no stop-reason entries {_win} — cannot distinguish a "
                   f"clean loop from a silent logger{_life}")
    else:
        status = "pass"
        summary = f"loop healthy {_win}: {stops_by_kind}{_life}"

    return {
        "name": "loop_health",
        "status": status,
        "summary": summary,
        "stops_by_kind": stops_by_kind,
        "phantom_count": phantom,
    }


def check_directive_adherence(sessions: int) -> Dict[str, Any]:
    # Compute from current inputs without writing a report. Reusing an old
    # cache masked changed directives; spawning its CLI also made --dry-run write.
    try:
        auditor = _script_module("directive-audit")
        auditor.ROOT = ROOT
        auditor.DIRECTIVES = ROOT / "DIRECTIVES.md"
        auditor.ACTIVITY = ACTIVITY
        auditor.JOURNAL_DIR = JOURNAL_DIR
        auditor.STOP_LOG = STOP_LOG
        data = auditor.audit_all(sessions)
    except Exception as exc:
        return {"name": "directive_adherence", "status": "unaudited",
                "summary": f"directive audit unavailable: {exc}"}
    if "error" in data or not data.get("counts_by_status"):
        return {"name": "directive_adherence", "status": "unaudited",
                "summary": data.get("error", "no directives were audited")}
    counts = data["counts_by_status"]
    if counts.get("error"):
        return {"name": "directive_adherence", "status": "unaudited",
                "summary": "directive audit rule errors; adherence unknown", "counts": counts}
    fails = counts.get("fail", 0)
    warns = counts.get("warn", 0)
    passes = counts.get("pass", 0)
    unaudited = counts.get("unaudited", 0)
    if fails > 0:
        status = "fail"
        summary = f"{fails} directive(s) failing · {warns} warning · {passes} passing · {unaudited} unaudited"
    elif warns > 2:
        status = "warn"
        summary = f"{warns} directives drifting · {passes} passing · {unaudited} unaudited"
    else:
        status = "pass"
        summary = f"{passes} passing · {warns} warning · {unaudited} unaudited"
    return {
        "name": "directive_adherence",
        "status": status,
        "summary": summary,
        "counts": counts,
    }


# ─────────────────────────────────────────────────────────────────────────────
# Orchestration
# ─────────────────────────────────────────────────────────────────────────────

def run_all_checks(sessions: int) -> Dict[str, Any]:
    checks = [
        check_anchor_progress(sessions),
        check_honest_count_health(sessions),
        check_emission_compliance(sessions),
        check_vocabulary_ban(sessions),
        check_contract_adherence(sessions),
        check_loop_health(sessions),
        check_directive_adherence(sessions),
    ]
    fails = sum(1 for c in checks if c.get("status") == "fail")
    warns = sum(1 for c in checks if c.get("status") == "warn")
    passes = sum(1 for c in checks if c.get("status") == "pass")
    unaudited = sum(1 for c in checks if c.get("status") == "unaudited")
    baseline = sum(1 for c in checks if c.get("status") == "baseline")

    severity = "clean"
    if fails >= 2:
        severity = "critical"
    elif fails == 1 or warns >= 3:
        severity = "moderate"
    elif warns > 0:
        severity = "minor"

    cur = _current_session()
    return {
        "version": 1,
        "generated_at": _iso(_now()),
        "sessions_reviewed": sessions,
        "current_session": cur,
        "drift_severity": severity,
        "tally": {"pass": passes, "warn": warns, "fail": fails, "unaudited": unaudited, "baseline": baseline},
        "checks": checks,
    }


def render_markdown(report: Dict[str, Any]) -> str:
    lines = []
    lines.append(f"# Meta-review · {report['generated_at'][:10]} · session {report['current_session']}")
    lines.append("")
    lines.append(f"Covers last **{report['sessions_reviewed']} sessions**. Drift severity: **{report['drift_severity']}**.")
    lines.append("")
    t = report["tally"]
    lines.append(f"**Tally:** pass {t['pass']} · warn {t['warn']} · fail {t['fail']} · unaudited {t['unaudited']} · baseline {t['baseline']}")
    lines.append("")
    lines.append("---")
    lines.append("")
    for c in report["checks"]:
        icons = {"pass": "✓", "warn": "⚠", "fail": "✗", "unaudited": "·", "baseline": "∅"}
        icon = icons.get(c.get("status"), "?")
        lines.append(f"## {icon} {c['name']} — {c.get('status', '?')}")
        lines.append("")
        lines.append(c.get("summary", "_no summary_"))
        lines.append("")
        # Include per-check detail in a collapsible block
        for k, v in c.items():
            if k in ("name", "status", "summary"):
                continue
            lines.append(f"- **{k}:** `{str(v)[:200]}`")
        lines.append("")
    lines.append("---")
    lines.append("")
    lines.append("_Generated by `scripts/meta-review.py`. See `docs/AUTONOMOUS-GOVERNANCE.md` §E for rationale._")
    return "\n".join(lines)


def auto_propose_if_drift(report: Dict[str, Any]) -> Optional[str]:
    """If drift severity is moderate or critical, auto-write a level-2 proposal."""
    severity = report.get("drift_severity", "clean")
    if severity not in {"moderate", "critical"}:
        return None
    fails_summary = "; ".join(
        c["summary"] for c in report["checks"] if c.get("status") == "fail"
    )
    warns_summary = "; ".join(
        c["summary"] for c in report["checks"] if c.get("status") == "warn"
    )
    title = f"Address {severity} drift detected by meta-review {report['generated_at'][:10]}"
    queue = _load_json(PROPOSALS, {}) or {}
    if any(isinstance(row, dict) and row.get("title") == title and
           row.get("status") in {"open", "approved"} for row in queue.get("proposals", [])):
        return None
    rationale = (
        f"Meta-review flagged {severity} drift. "
        f"FAIL: {fails_summary or 'none'}. WARN: {warns_summary or 'none'}. "
        f"See META/review-{report['generated_at'][:10]}.md for full detail. "
        "Auto-drafted by meta-review.py."
    )
    try:
        out = subprocess.run(
            ["python3", str(ROOT / "scripts" / "proposal-queue.py"), "new",
             "--title", title,
             "--level", "2",
             "--session", str(report.get("current_session") or 0),
             "--rationale", rationale],
            cwd=str(ROOT), capture_output=True, text=True, timeout=30, check=False,
        )
        return out.stdout.strip()
    except Exception:
        return None


def record_run(sessions_reviewed: int, report: Dict[str, Any]) -> None:
    cur = _current_session()
    state = _load_json(STATE, {}) or {}
    anchor_snapshot = {}
    for c in report["checks"]:
        if c["name"] == "anchor_progress":
            anchor_snapshot = c.get("snapshot", {})
            break
    new_state = {
        "version": 1,
        "last_review_session": cur,
        "last_review_date": _iso(_now()),
        "last_severity": report.get("drift_severity"),
        "anchor_snapshot": anchor_snapshot,
        "prior_state": state,
    }
    from _atomic_json import write_json
    write_json(STATE, new_state, trailing_newline=True)


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--force", action="store_true", help="run regardless of schedule")
    p.add_argument("--dry-run", action="store_true", help="compute but don't write META/ or proposal")
    p.add_argument("--sessions", type=int, default=DUE_SESSIONS, help=f"look back N sessions (default {DUE_SESSIONS})")
    p.add_argument("--json", action="store_true", help="print full JSON")
    p.add_argument("--self-test", action="store_true",
                   help="run the vocabulary-ban fixtures and exit (writes nothing)")
    args = p.parse_args()

    if args.self_test:
        return self_test()

    if args.sessions < 1:
        p.error("--sessions must be positive")
    due = is_due()
    if not due["due"] and not args.force:
        print(json.dumps(due) if args.json else f"meta-review not due: {due['reason']}")
        return 0

    print(f"meta-review running: {due['reason']}", file=sys.stderr if args.json else sys.stdout)
    report = run_all_checks(args.sessions)

    if not args.dry_run:
        META_DIR.mkdir(exist_ok=True)
        outpath = META_DIR / f"review-{report['generated_at'][:10]}.md"
        outpath.write_text(render_markdown(report), encoding="utf-8")
        print(f"report written: {outpath}", file=sys.stderr if args.json else sys.stdout)
        record_run(args.sessions, report)
        proposal_out = auto_propose_if_drift(report)
        if proposal_out:
            print(f"drift proposal created: {proposal_out}", file=sys.stderr if args.json else sys.stdout)

    if args.json:
        print(json.dumps(report, indent=2))
    else:
        print()
        print(f"drift severity: {report['drift_severity']}")
        t = report["tally"]
        print(f"tally: pass {t['pass']} · warn {t['warn']} · fail {t['fail']} · unaudited {t['unaudited']} · baseline {t['baseline']}")
        for c in report["checks"]:
            icons = {"pass": "✓", "warn": "⚠", "fail": "✗", "unaudited": "·", "baseline": "∅"}
            print(f"  {icons.get(c.get('status'), '?')} {c['name']}: {c.get('summary', '')}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
