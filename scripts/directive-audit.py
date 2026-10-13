#!/usr/bin/env python3
"""directive-audit.py — audit adherence to DIRECTIVES.md over recent sessions.

Phase 1.2 of the Autonomous Governance Layer (session 311). Parses the Active
section of DIRECTIVES.md, matches each directive against a rules registry,
and reports adherence over the last N sessions.

Rules are regex + aggregator functions over observable signals:
  - JOURNAL/activity.log    emission event frequency / types
  - JOURNAL/session-*.md    journal content
  - git log                 commit patterns
  - .session-loop-stops.log loop exit reasons
  - .proposals.json         proposal queue state

Unmatched directives are reported as "unrated" — they stay visible but
don't produce pass/fail. Unaudited is honest; over-matching is noise.

Usage:
    python3 scripts/directive-audit.py               # JSON to .directive-audit.json + stdout summary
    python3 scripts/directive-audit.py --brief       # compact summary for briefing
    python3 scripts/directive-audit.py --sessions 20 # look back N sessions (default 10)
    python3 scripts/directive-audit.py --json        # machine-readable

Output:
    .directive-audit.json  structured report
    stdout                 human-readable summary
"""
from __future__ import annotations

import argparse
import json
import importlib.util
import re
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Tuple

ROOT = Path(__file__).resolve().parent.parent
DIRECTIVES = ROOT / "DIRECTIVES.md"
ACTIVITY = ROOT / "JOURNAL" / "activity.log"
JOURNAL_DIR = ROOT / "JOURNAL"
STOP_LOG = ROOT / ".session-loop-stops.log"
OUT_JSON = ROOT / ".directive-audit.json"


def parse_active_directives(text: str) -> List[str]:
    """Extract the Active section's bullet lines. Prefix [YYYY-MM-DD sNNN] is kept.

    s713 RSI fix: skip entries tagged superseded. DIRECTIVES.md preserves
    superseded directives in place (the preserve-don't-delete contract), and
    this parser was auditing them as live rules — the retired pre-s310
    "Emit 15-25 manual activity events" target failed the audit every session
    for ~26 sessions ("directive_violation" noise) while the CANONICAL s422
    target (15 activity + 3 thinking + 1 SVG, OPERATIONS.md § Emission
    Protocol) lives outside DIRECTIVES.md entirely. A superseded directive is
    a historical record, not a rule in force.
    """
    entries = []
    current = []
    in_active = False
    for line in text.splitlines():
        if line.startswith("## "):
            if current:
                entries.append(" ".join(current))
                current = []
            # Dated active amendments may follow the historical Superseded
            # section (the coordination revision does); they remain in force.
            in_active = bool(re.search(r"\bactive\b", line, re.I))
            continue
        if not in_active:
            continue
        if line.startswith("- ["):
            if current:
                entries.append(" ".join(current))
            current = [line[2:].strip()]
        elif current and line[:1].isspace():
            current.append(line.strip())
        elif line.startswith("#") and current:
            entries.append(" ".join(current))
            current = []
    if current:
        entries.append(" ".join(current))
    return [entry for entry in entries
            if "superseded" not in entry.partition("]")[0].lower()]


def _script_module(name):
    spec = importlib.util.spec_from_file_location(name.replace("-", "_"),
                                                Path(__file__).resolve().parent / (name + ".py"))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def recent_sessions(n: int) -> List[Path]:
    """Return the last n session-*.md journal files, newest last."""
    journals = sorted((p for p in JOURNAL_DIR.glob("session-*.md")
                       if re.fullmatch(r"session-\d+\.md", p.name)),
                      key=lambda p: int(p.stem.removeprefix("session-")))
    return journals[-n:] if journals else []


def activity_lines_last_n_sessions(n: int) -> List[str]:
    """Read the last n sessions' worth of lines from JOURNAL/activity.log.

    activity.log doesn't include session numbers on every line; we proxy
    "last N sessions" by the last n * ~1500 lines, which empirically covers
    a busy session. Good enough for drift audits.
    """
    if not ACTIVITY.exists():
        return []
    lines = ACTIVITY.read_text(encoding="utf-8", errors="replace").splitlines()
    estimated = n * 1500
    return lines[-estimated:] if len(lines) > estimated else lines


def git_log_last_n_sessions(n: int) -> List[str]:
    """Approximate last n sessions of commits by looking at last (n * 4) commits."""
    try:
        out = subprocess.run(
            ["git", "log", "--oneline", f"-{n * 4}"],
            cwd=str(ROOT), capture_output=True, text=True, timeout=15, check=False,
        )
        return out.stdout.splitlines()
    except Exception:
        return []


# ─────────────────────────────────────────────────────────────────────────────
# Audit rules — each returns (status, evidence, count)
#   status ∈ {"pass", "fail", "warn", "unaudited"}
#   evidence: short string for the report
#   count: integer (violations or instances)
# ─────────────────────────────────────────────────────────────────────────────

def audit_emission_count(sessions: int, act_lines: List[str], journals: List[Path], commits: List[str]) -> Tuple[str, str, int]:
    """Emit 15-25 manual activity events per session."""
    if not act_lines:
        return "unaudited", "no activity.log", 0
    # Count only lines tagged as activity/strategy/discovery/pivot/etc.
    # Skip automated emissions (start with "auto:" or "system:").
    manual = sum(
        1 for ln in act_lines
        if re.search(r"\] (strategy|discovery|pivot|stuck|question|connection|pattern|translation|struggle|calibration|milestone|explain|insight|wrong|counterexample|axiom_alarm|difficulty_revision)", ln)
    )
    per_session_est = manual / max(1, sessions)
    if per_session_est < 5:
        return "fail", f"~{per_session_est:.0f} manual events/session (target 15-25)", int(per_session_est)
    if per_session_est < 10:
        return "warn", f"~{per_session_est:.0f} manual events/session (below 15 target)", int(per_session_est)
    return "pass", f"~{per_session_est:.0f} manual events/session", int(per_session_est)


def audit_no_manual_session_end(sessions: int, act_lines: List[str], journals: List[Path], commits: List[str]) -> Tuple[str, str, int]:
    """Never manually emit session_end."""
    hits = [ln for ln in act_lines if re.search(r"\] session_end\b", ln) and "auto" not in ln.lower()]
    # heuristic: manual session_end events aren't easily distinguishable from
    # make-end triggered ones in activity.log; report count and let the reader judge.
    if not hits:
        return "pass", "no session_end events detected", 0
    return "warn", f"{len(hits)} session_end events — verify not manual", len(hits)


def audit_no_raw_lake_build(sessions: int, act_lines: List[str], journals: List[Path], commits: List[str]) -> Tuple[str, str, int]:
    """Always `bash scripts/lake-build.sh`. NEVER raw `lake build`."""
    # Check recent journals for `lake build` not prefixed with wrapper
    raw = 0
    for j in journals:
        try:
            txt = j.read_text(encoding="utf-8", errors="replace")
        except Exception:
            continue
        # Look for bash code blocks that use `lake build` without scripts/lake-build.sh
        for m in re.finditer(r"^\$?\s*lake build", txt, flags=re.MULTILINE):
            # Skip if the wrapper is named on the same line
            line = txt[m.start():m.start() + 120]
            if "lake-build.sh" not in line:
                raw += 1
    if raw == 0:
        return "pass", "no raw `lake build` detected in journals", 0
    return "warn", f"{raw} raw `lake build` mentions in journals (wrapper not used)", raw


def audit_auto_deploy(sessions: int, act_lines: List[str], journals: List[Path], commits: List[str]) -> Tuple[str, str, int]:
    """Auto-deploy on smoke pass: commit + push + make deploy."""
    # Count recent commits that touch dashboard code
    dashboard_touches = 0
    for ln in commits:
        if re.search(r"dashboard|shell\.js|/live", ln, flags=re.IGNORECASE):
            dashboard_touches += 1
    # Count deploy events in activity.log
    deploys = sum(1 for ln in act_lines if "make deploy" in ln or "deploy_complete" in ln)
    if dashboard_touches == 0:
        return "unaudited", "no recent dashboard changes to audit", 0
    if deploys == 0:
        return "warn", f"{dashboard_touches} dashboard commits, 0 deploys detected", dashboard_touches
    return "pass", f"{dashboard_touches} dashboard commits, {deploys} deploys", deploys


def audit_journal_content(sessions: int, act_lines: List[str], journals: List[Path], commits: List[str]) -> Tuple[str, str, int]:
    """Write real journal content before cycling — auto-generated journals are stubs."""
    if not journals:
        return "unaudited", "no journals available", 0
    checker = _script_module("journal-quality")
    findings = []
    for journal in journals:
        for diagnostic in checker.content_diagnostics(journal):
            findings.append(f"{journal.name}: {diagnostic}")
    if findings:
        return "warn", "; ".join(findings), len(findings)
    return "pass", "recent journals have no named editorial defects", 0


def audit_loop_stops(sessions: int, act_lines: List[str], journals: List[Path], commits: List[str]) -> Tuple[str, str, int]:
    """NEVER stop the autonomous loop early."""
    if not STOP_LOG.exists():
        return "unaudited", "no .session-loop-stops.log", 0
    try:
        text = STOP_LOG.read_text(encoding="utf-8", errors="replace")
    except Exception:
        return "unaudited", "stop log unreadable", 0
    # The immutable log includes historical stops; identify this as lifetime
    # evidence rather than implying that an approximate N-session window is exact.
    reasons = re.findall(r"stop_reason=([\w-]+)", text)
    informational = {"regime_land_informational", "no-op", "loop_lock_contended"}
    legitimate = {"budget_pct", "regime_land", "budget_exhausted", "regime_error",
                  "svg_overlap", "svg_missing", "svg_twin_missing", "user_loop_end"}
    if not reasons:
        return "unaudited", "no stop-reason entries", 0
    unexpected = [reason for reason in reasons if reason not in informational | legitimate]
    if unexpected:
        return "warn", f"lifetime log: {len(unexpected)} unexpected stops ({', '.join(sorted(set(unexpected)))})", len(unexpected)
    return "pass", "lifetime log contains only documented or historical stop reasons", len(reasons)


def audit_svg_emissions(sessions: int, act_lines: List[str], journals: List[Path], commits: List[str]) -> Tuple[str, str, int]:
    """Emit SVG art, physics diagrams, creative visuals.

    s713 RSI fix: grade against the CANONICAL s422 target (1 SVG moment per
    session — OPERATIONS.md § Emission Protocol "Session 310 axis split"),
    not the retired 3/session figure, and COUNT the mandatory hand-composed
    JOURNAL/session-NNN.svg artworks (which deliberately do NOT flow through
    the feed, per feedback_no_session_svg_insight). The old rule computed
    session_svgs and then ignored it, failing every session at ~0.6/session.
    """
    svg_events = sum(1 for ln in act_lines if "<svg" in ln)
    recent_session_svgs = [p for p in sorted(JOURNAL_DIR.glob("session-*.svg"))
                           if ".mobile." not in p.name][-sessions:]
    per_session = (svg_events + len(recent_session_svgs)) / max(1, sessions)
    detail = (f"~{per_session:.1f} SVG/session ({svg_events} feed + "
              f"{len(recent_session_svgs)} session artworks over {sessions} sessions; target 1)")
    if per_session >= 1:
        return "pass", detail, int(per_session)
    if per_session >= 0.5:
        return "warn", detail, int(per_session)
    return "fail", detail, int(per_session)


def audit_opus_only(sessions: int, act_lines: List[str], journals: List[Path], commits: List[str]) -> Tuple[str, str, int]:
    """Never use sonnet for sub-agents; top tier required (Fable 5 since s711, Opus fallback)."""
    # Check recent journals + activity.log for 'sonnet' mentions in agent context
    hits = 0
    for j in journals:
        try:
            txt = j.read_text(encoding="utf-8", errors="replace")
        except Exception:
            continue
        # flag only when in agent dispatch context
        for m in re.finditer(r"(?i)subagent_type|agent.*model|model.*agent", txt):
            window = txt[max(0, m.start() - 40):m.end() + 80]
            if re.search(r"\bsonnet\b", window, flags=re.IGNORECASE):
                hits += 1
    if hits == 0:
        return "pass", "no sonnet-for-agent references", 0
    return "fail", f"{hits} sonnet-for-agent references (rule violated)", hits


def audit_worktree_isolation(sessions: int, act_lines: List[str], journals: List[Path], commits: List[str]) -> Tuple[str, str, int]:
    """Agents editing Lean files MUST use isolation:'worktree'."""
    # Heuristic: if journals mention parallel agents on .lean files, isolation should be visible
    parallel_lean = 0
    isolation_noted = 0
    for j in journals:
        try:
            txt = j.read_text(encoding="utf-8", errors="replace")
        except Exception:
            continue
        if re.search(r"(?i)parallel.*agent.*\.lean|agent.*lean.*parallel", txt):
            parallel_lean += 1
        if "isolation" in txt and "worktree" in txt:
            isolation_noted += 1
    if parallel_lean == 0:
        return "unaudited", "no parallel Lean agents in recent journals", 0
    if isolation_noted >= parallel_lean:
        return "pass", f"{parallel_lean} parallel-Lean sessions, isolation noted", parallel_lean
    return "warn", f"{parallel_lean} parallel-Lean sessions, only {isolation_noted} note isolation", parallel_lean - isolation_noted


def audit_stub_journal_before_cycle(sessions: int, act_lines: List[str], journals: List[Path], commits: List[str]) -> Tuple[str, str, int]:
    """Auto-generated journals are STUBS — write real content before cycling."""
    # overlap with audit_journal_content; use as paired signal
    return audit_journal_content(sessions, act_lines, journals, commits)


def audit_git_add_new(sessions: int, act_lines: List[str], journals: List[Path], commits: List[str]) -> Tuple[str, str, int]:
    """make end ignores untracked files — always git add new files first."""
    # Hard to measure from outside; heuristic: check for "untracked" phrases in end-session logs
    hits = sum(1 for ln in act_lines if re.search(r"(?i)untracked file.*ignored|forgot to git add", ln))
    if hits == 0:
        return "unaudited", "no mechanical check available", 0
    return "warn", f"{hits} 'untracked/ignored' mentions", hits


# Rule registry: substring → audit function
# Order matters — first match wins per directive.
RULES: List[Tuple[str, Callable[..., Tuple[str, str, int]]]] = [
    ("15-25 manual activity", audit_emission_count),
    ("emit 15-25", audit_emission_count),
    ("session_end", audit_no_manual_session_end),
    ("lake-build.sh", audit_no_raw_lake_build),
    ("auto-deploy on smoke", audit_auto_deploy),
    ("real journal content", audit_journal_content),
    ("journals are STUBS", audit_stub_journal_before_cycle),
    ("autonomous loop early", audit_loop_stops),
    ("Emit SVG art", audit_svg_emissions),
    ("sonnet for sub-agents", audit_opus_only),
    ("isolation: \"worktree\"", audit_worktree_isolation),
    ('isolation: "worktree"', audit_worktree_isolation),
    ("untracked files", audit_git_add_new),
    ("git add new files", audit_git_add_new),
]


def match_rule(directive: str) -> Optional[Callable[..., Tuple[str, str, int]]]:
    lower = directive.lower()
    for key, fn in RULES:
        if key.lower() in lower:
            return fn
    return None


def audit_all(sessions: int) -> Dict[str, Any]:
    if not DIRECTIVES.exists():
        return {"error": "DIRECTIVES.md missing"}
    text = DIRECTIVES.read_text(encoding="utf-8")
    directives = parse_active_directives(text)
    act_lines = activity_lines_last_n_sessions(sessions)
    journals = recent_sessions(sessions)
    commits = git_log_last_n_sessions(sessions)

    results: List[Dict[str, Any]] = []
    for d in directives:
        fn = match_rule(d)
        if fn is None:
            results.append({
                "directive": d,
                "status": "unaudited",
                "evidence": "no rule registered",
                "count": 0,
                "rule": None,
            })
            continue
        try:
            status, evidence, count = fn(sessions, act_lines, journals, commits)
        except Exception as e:
            status, evidence, count = "error", f"rule error: {e}", 0
        results.append({
            "directive": d,
            "status": status,
            "evidence": evidence,
            "count": count,
            "rule": fn.__name__,
        })

    counts_by_status: Dict[str, int] = {}
    for r in results:
        counts_by_status[r["status"]] = counts_by_status.get(r["status"], 0) + 1

    return {
        "version": 1,
        "generated_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "sessions_audited": sessions,
        "directives_total": len(directives),
        "counts_by_status": counts_by_status,
        "results": results,
    }


def render_summary(report: Dict[str, Any], brief: bool = False) -> str:
    if "error" in report:
        return f"_({report['error']})_"
    results = report["results"]
    counts = report["counts_by_status"]
    total = report["directives_total"]
    header = [
        f"{total} directives audited over last {report['sessions_audited']} sessions.",
        "",
    ]
    tally = []
    for st in ("pass", "warn", "fail", "error", "unaudited"):
        n = counts.get(st, 0)
        if n:
            tally.append(f"{st}: {n}")
    if tally:
        header.append("**Tally:** " + " · ".join(tally))
        header.append("")

    if brief:
        # Brief: only warn/fail/error
        lines = list(header)
        flagged = [r for r in results if r["status"] in ("warn", "fail", "error")]
        if not flagged:
            lines.append("_no drift detected ✓_")
        else:
            lines.append("**Drift signals:**")
            for r in flagged:
                icon = {"warn": "⚠", "fail": "✗", "error": "⚡"}.get(r["status"], "·")
                short = r["directive"][:120]
                lines.append(f"- {icon} {short}")
                lines.append(f"  _{r['evidence']}_")
        return "\n".join(lines)

    # Full
    lines = list(header)
    by_status: Dict[str, List[Dict[str, Any]]] = {}
    for r in results:
        by_status.setdefault(r["status"], []).append(r)
    icons = {"pass": "✓", "warn": "⚠", "fail": "✗", "error": "⚡", "unaudited": "·"}
    for st in ("fail", "error", "warn", "pass", "unaudited"):
        if st not in by_status:
            continue
        lines.append(f"### {icons[st]} {st.upper()} ({len(by_status[st])})")
        lines.append("")
        for r in by_status[st]:
            short = r["directive"][:140]
            lines.append(f"- {short}")
            lines.append(f"  _{r['evidence']}_")
        lines.append("")
    return "\n".join(lines)


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--sessions", type=int, default=10, help="look back N sessions (default 10)")
    p.add_argument("--brief", action="store_true", help="compact summary (drift signals only)")
    p.add_argument("--json", action="store_true", help="machine-readable output only")
    args = p.parse_args()

    if args.sessions < 1:
        p.error("--sessions must be positive")
    report = audit_all(args.sessions)

    from _atomic_json import write_json
    write_json(OUT_JSON, report, trailing_newline=True)

    if args.json:
        print(json.dumps(report, indent=2))
    else:
        print(render_summary(report, brief=args.brief))
    return int("error" in report or report.get("counts_by_status", {}).get("error", 0) > 0)


if __name__ == "__main__":
    sys.exit(main())
