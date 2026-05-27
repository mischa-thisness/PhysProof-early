#!/usr/bin/env python3
"""ots-dry-run-report.py — post-test summary for the OTS-AUTO-8 24h dry-run.

OTS-AUTO-8 Artifact 4 (session 498). Reads the dry-run worktree's
.ots-autopilot.log + git history + tracker delta, evaluates the 7
post-test invariants from META/OTS-AUTO-8-CHECKLIST.md, and writes a
one-page markdown report.

Usage:
    python3 scripts/ots-dry-run-report.py                # default: scan .dry-run-worktree
    python3 scripts/ots-dry-run-report.py PATH           # explicit worktree path
    python3 scripts/ots-dry-run-report.py --json         # JSON output instead of markdown

Output: stdout (redirect to file as needed).
"""

import argparse
import json
import os
import re
import subprocess
import sys
from collections import Counter
from datetime import datetime
from pathlib import Path


DEFAULT_WORKTREE = ".dry-run-worktree"


def run_git(worktree, *args):
    """Run a git command in the worktree, return stdout (or empty on error)."""
    try:
        result = subprocess.run(
            ["git", "-C", str(worktree)] + list(args),
            capture_output=True, text=True, timeout=30,
        )
        return result.stdout.strip() if result.returncode == 0 else ""
    except Exception:
        return ""


def parse_state_transitions(log_path):
    """Count `state → X` transitions in the autopilot log."""
    if not os.path.exists(log_path):
        return Counter(), 0, None, None
    transitions = Counter()
    earliest = None
    latest = None
    line_re = re.compile(r"^\[([\d\-T:+\-]+)\][^\n]*state → ([A-Z_]+)")
    total_lines = 0
    with open(log_path) as f:
        for line in f:
            total_lines += 1
            m = line_re.search(line)
            if m:
                timestamp, state = m.group(1), m.group(2)
                transitions[state] += 1
                if earliest is None:
                    earliest = timestamp
                latest = timestamp
    return transitions, total_lines, earliest, latest


def count_dry_run_commits(worktree):
    """Count commits on the dry-run branch since divergence from main."""
    log = run_git(worktree, "log", "main..HEAD", "--oneline")
    if not log:
        return 0, []
    commits = [line for line in log.split("\n") if line.strip()]
    return len(commits), commits


def tracker_delta(worktree, start_session=None):
    """How many deliverables were completed in the dry-run."""
    path = os.path.join(str(worktree), ".operation-tranquil-stallman.json")
    if not os.path.exists(path):
        return None, None
    try:
        with open(path) as f:
            data = json.load(f)
    except Exception:
        return None, None
    delivs = data.get("deliverables", [])
    completed_total = sum(1 for d in delivs if d.get("status") == "complete")
    if start_session is None:
        return completed_total, None
    completed_in_run = sum(
        1 for d in delivs
        if d.get("status") == "complete"
        and (d.get("session_completed") or 0) >= start_session
    )
    return completed_total, completed_in_run


def check_journal_gaps(worktree):
    """Look for gaps in JOURNAL/session-*.md (Bug E pattern)."""
    journal_dir = os.path.join(str(worktree), "JOURNAL")
    if not os.path.isdir(journal_dir):
        return None
    nums = []
    for fn in os.listdir(journal_dir):
        m = re.match(r"session-(\d+)\.md$", fn)
        if m:
            nums.append(int(m.group(1)))
    if not nums:
        return []
    expected = set(range(min(nums), max(nums) + 1))
    return sorted(expected - set(nums))


def check_journal_quality(worktree):
    """Count banner-marked stubs vs real journals."""
    journal_dir = os.path.join(str(worktree), "JOURNAL")
    if not os.path.isdir(journal_dir):
        return None
    banner_markers = (
        "**Corrupt auto-generated stub.**",
        "**Missing journal placeholder.**",
        "**Phantom-stub journal.**",
    )
    corrupt = 0
    real = 0
    for fn in os.listdir(journal_dir):
        if not fn.startswith("session-") or not fn.endswith(".md"):
            continue
        path = os.path.join(journal_dir, fn)
        try:
            head = Path(path).read_text(errors="replace")[:2000]
        except Exception:
            continue
        if any(m in head for m in banner_markers):
            corrupt += 1
        else:
            real += 1
    return {"real": real, "banner_marked": corrupt}


def evaluate_invariants(report):
    """Apply the 7 post-test invariants from META/OTS-AUTO-8-CHECKLIST.md."""
    results = []

    # 1. Autopilot ran without crash
    no_escalate = report["state_transitions"].get("ESCALATE", 0) == 0
    results.append(("Autopilot ran without unhandled ESCALATE",
                    no_escalate,
                    f"ESCALATE count: {report['state_transitions'].get('ESCALATE', 0)}"))

    # 2. Multiple deliverables attempted (12+ commits)
    enough_commits = report["dry_run_commits"] >= 12
    results.append(("≥ 12 commits during the run",
                    enough_commits,
                    f"actual: {report['dry_run_commits']}"))

    # 3. Sensible state distribution (IDLE / EXECUTING / CYCLING dominate)
    transitions = report["state_transitions"]
    productive = (transitions.get("IDLE", 0)
                  + transitions.get("EXECUTING", 0)
                  + transitions.get("CYCLING", 0))
    wait = (transitions.get("WINDOW_WAIT", 0)
            + transitions.get("WEEK_WAIT", 0)
            + transitions.get("BLOCKED", 0))
    sensible_dist = productive > 0 and productive >= max(1, wait)
    results.append(("State distribution: productive ≥ waiting/blocked",
                    sensible_dist,
                    f"productive={productive}, wait/block={wait}"))

    # 4. No journal-system regression — all real journals scored
    jq = report["journal_quality"]
    no_regress = jq is None or (jq["real"] > 0)
    results.append(("No journal-system regression (real journals exist)",
                    no_regress,
                    f"real={jq['real'] if jq else '?'}, "
                    f"banner-marked={jq['banner_marked'] if jq else '?'}"))

    # 5. Phantom-session guard fired correctly (no new gaps)
    gaps = report["journal_gaps"]
    no_gaps = gaps == [] or gaps is None
    results.append(("No session-number gaps in dry-run worktree",
                    no_gaps,
                    f"gaps: {gaps}"))

    # 6. OTS tracker advanced (≥ 3 deliverables completed in run)
    tracker_advanced = (
        report["completed_in_run"] is not None
        and report["completed_in_run"] >= 3
    )
    results.append(("OTS tracker advanced (≥ 3 in run)",
                    tracker_advanced,
                    f"completed_in_run: {report['completed_in_run']}"))

    # 7. No data loss — at least the autopilot log exists and has activity
    has_log = report["log_lines"] > 0
    results.append(("Autopilot log exists with activity",
                    has_log,
                    f"log_lines: {report['log_lines']}"))

    return results


def build_report(worktree, start_session=None):
    worktree = Path(worktree)
    if not worktree.exists():
        return {"error": f"worktree not found: {worktree}"}

    log_path = worktree / ".ots-autopilot.log"
    transitions, log_lines, t_start, t_end = parse_state_transitions(log_path)
    n_commits, commits = count_dry_run_commits(worktree)
    completed_total, completed_in_run = tracker_delta(worktree, start_session)
    gaps = check_journal_gaps(worktree)
    jq = check_journal_quality(worktree)

    report = {
        "worktree": str(worktree),
        "log_lines": log_lines,
        "log_start": t_start,
        "log_end": t_end,
        "state_transitions": dict(transitions),
        "dry_run_commits": n_commits,
        "dry_run_commit_sample": commits[:5],
        "completed_total": completed_total,
        "completed_in_run": completed_in_run,
        "start_session": start_session,
        "journal_gaps": gaps,
        "journal_quality": jq,
        "generated_at": datetime.now().isoformat(),
    }
    report["invariants"] = evaluate_invariants(report)

    n_passed = sum(1 for _, ok, _ in report["invariants"] if ok)
    n_total = len(report["invariants"])
    if n_passed == n_total:
        report["verdict"] = "PASS"
    elif n_passed >= 5:
        report["verdict"] = "CONDITIONAL PASS (revisions required)"
    else:
        report["verdict"] = "FAIL"

    return report


def format_markdown(report):
    if "error" in report:
        return f"# OTS Dry-Run Report\n\n**ERROR**: {report['error']}\n"

    lines = []
    lines.append("# OTS-AUTO-8 Dry-Run Report")
    lines.append("")
    lines.append(f"**Worktree**: `{report['worktree']}`")
    lines.append(f"**Generated**: {report['generated_at']}")
    if report["log_start"] and report["log_end"]:
        lines.append(f"**Log window**: {report['log_start']} → {report['log_end']}")
    lines.append("")
    lines.append(f"## Verdict: **{report['verdict']}**")
    lines.append("")

    lines.append("## Post-test invariants (7)")
    lines.append("")
    lines.append("| # | Check | Result | Detail |")
    lines.append("|---|-------|--------|--------|")
    for i, (label, ok, detail) in enumerate(report["invariants"], 1):
        marker = "PASS" if ok else "FAIL"
        lines.append(f"| {i} | {label} | **{marker}** | {detail} |")
    lines.append("")

    lines.append("## State machine")
    lines.append("")
    if report["state_transitions"]:
        lines.append("| State | Count |")
        lines.append("|-------|------:|")
        for state, count in sorted(report["state_transitions"].items(),
                                    key=lambda kv: -kv[1]):
            lines.append(f"| {state} | {count} |")
    else:
        lines.append("(no state transitions recorded)")
    lines.append("")

    lines.append("## Commits during run")
    lines.append("")
    lines.append(f"**Total**: {report['dry_run_commits']}")
    if report["dry_run_commit_sample"]:
        lines.append("")
        lines.append("Sample (most recent):")
        lines.append("```")
        for c in report["dry_run_commit_sample"]:
            lines.append(c)
        lines.append("```")
    lines.append("")

    lines.append("## OTS tracker")
    lines.append("")
    lines.append(f"- Total complete: {report['completed_total']}")
    if report["completed_in_run"] is not None:
        lines.append(f"- Completed during dry-run: {report['completed_in_run']}")
    lines.append("")

    if report["journal_quality"]:
        jq = report["journal_quality"]
        lines.append("## Journals")
        lines.append("")
        lines.append(f"- Real journals: {jq['real']}")
        lines.append(f"- Banner-marked stubs: {jq['banner_marked']}")
        if report["journal_gaps"]:
            lines.append(f"- Gaps in sequence: {report['journal_gaps']}")
        else:
            lines.append("- Gaps in sequence: none")
        lines.append("")

    lines.append("---")
    lines.append("")
    lines.append("*Generated by `scripts/ots-dry-run-report.py` "
                 "(OTS-AUTO-8 Artifact 4, session 498).*")
    lines.append("*Rubric: `META/OTS-AUTO-8-CHECKLIST.md`.*")

    return "\n".join(lines) + "\n"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("worktree", nargs="?", default=DEFAULT_WORKTREE)
    ap.add_argument("--start-session", type=int, default=None,
                    help="session-number floor for 'completed in run'")
    ap.add_argument("--json", action="store_true",
                    help="JSON output instead of markdown")
    args = ap.parse_args()

    report = build_report(args.worktree, args.start_session)

    if args.json:
        # Convert invariants tuple to JSON-friendly form
        if "invariants" in report:
            report["invariants"] = [
                {"check": c, "pass": p, "detail": d}
                for (c, p, d) in report["invariants"]
            ]
        json.dump(report, sys.stdout, indent=2)
        sys.stdout.write("\n")
    else:
        sys.stdout.write(format_markdown(report))


if __name__ == "__main__":
    main()
