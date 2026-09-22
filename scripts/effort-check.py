#!/usr/bin/env python3
"""
effort-check.py — Per-target investment audit against the Effort Protocol

Enforces the per-target effort minimums documented in docs/EFFORT-PROTOCOL.md.
Reports GREEN / YELLOW / RED verdicts based on what's logged in .sorry-db
attempt_history. Output is both human-readable and machine-parseable (--json).

Usage:
  python3 scripts/effort-check.py --target NAME    # single-target verdict + next actions
  python3 scripts/effort-check.py --report         # all open sorrys ranked by investment
  python3 scripts/effort-check.py --summary        # one-line summary for briefing
  python3 scripts/effort-check.py --under-invested # under-invested list (RED/YELLOW only)
  python3 scripts/effort-check.py --target NAME --json   # machine-readable verdict

Strategy prefix conventions (recorded in attempt-log.py --strategy):
  mathlib-lookup:<what>   — ladder step 1: Mathlib search
  direct:<what>           — ladder step 2: direct approach
  decomposition:<what>    — ladder step 3: stub sub-lemmas, verify composition
  alt:<what>              — ladder step 4: fundamentally different strategy
  parallel:<what>         — ladder step 5: make prove / parallel agents
  verification:<what>     — ladder step 6: re-run Statement Verification Protocol
  probe:<what>            — an example / #check / decide / norm_num experiment
  POSTMORTEM              — pre-bail post-mortem (mandatory before any `sorry` fallback)

Thresholds (from docs/EFFORT-PROTOCOL.md):
  ≥ 5 attempts, ≥ 3 distinct strategy families, ≥ 3 probes,
  ≥ 1 Mathlib search, ≥ 1 counterexample attempt, post-mortem before bail.
"""

import argparse
import json
import os
import re
import sys
from collections import Counter
from pathlib import Path
from typing import Any

# Shared sorry classifier (permanent / fatigued_blocker / attackable).
# Permanent-by-design sorrys MUST NOT be surfaced as RED / KEEP TRYING targets:
# project policy (CLAUDE.md, HonestGaps.lean) forbids discharging them.
sys.path.insert(0, str(Path(__file__).resolve().parent))
from _sorry_classify import classify, is_permanent, is_fatigued_blocker  # noqa: E402

# ── Thresholds ─────────────────────────────────────────────────────────
MIN_ATTEMPTS = 5
MIN_DISTINCT_FAMILIES = 3
MIN_PROBES = 3
MIN_MATHLIB_SEARCHES = 1
MIN_COUNTEREXAMPLE_ATTEMPTS = 1

STRATEGY_FAMILIES = {
    "mathlib-lookup": "Mathlib lookup",
    "direct": "Direct approach",
    "decomposition": "Decomposition",
    "alt": "Alternative strategy",
    "parallel": "Parallel dispatch (make prove)",
    "brute": "Brute-force tactic sweep (brute-prove.py)",
    "axle": "AXLE oracle (sorry2lemma / disprove / repair)",
    "verification": "Statement verification",
}

LADDER_ORDER = [
    "mathlib-lookup",
    "direct",
    "decomposition",
    "alt",
    "parallel",
    "brute",
    "axle",
    "verification",
]

# Families that count as a GENUINE proof attempt (advance the proof). A target
# can NOT earn a non-RED verdict without at least one of these — a pile of
# `verification:` re-classifications is diligence, not an attack (audit
# 2026-06-18, R7). `verification` and `legacy` are deliberately excluded.
PROOF_FAMILIES = {"mathlib-lookup", "direct", "decomposition", "alt",
                  "parallel", "brute", "axle"}

PROBE_PREFIX = "probe:"
POSTMORTEM_MARKER = "POSTMORTEM"
COUNTEREXAMPLE_KEYWORDS = (
    "counter", "decide", "norm_num", "falsify", "counterexample"
)

# ── DB loading ─────────────────────────────────────────────────────────

def load_db(path: str = ".sorry-db") -> dict:
    if not os.path.exists(path):
        print(f"Error: {path} not found (run `make scan` first)", file=sys.stderr)
        sys.exit(2)
    with open(path) as f:
        return json.load(f)


def find_sorry(db: dict, name: str) -> dict | None:
    """Find sorry by exact or substring name match."""
    sorrys = db.get("sorrys", [])
    for s in sorrys:
        if s["name"] == name:
            return s
    matches = [s for s in sorrys if name.lower() in s["name"].lower()]
    if len(matches) == 1:
        return matches[0]
    if len(matches) > 1:
        print(f"Ambiguous name '{name}'. Matches:")
        for s in matches:
            print(f"  {s['name']} ({s['file']}:{s.get('line','?')})")
        return None
    return None


# ── Stats extraction ───────────────────────────────────────────────────

def strategy_family(strategy: str) -> str | None:
    """Return the ladder-family key for a strategy string, or None if not a ladder strategy."""
    if not strategy:
        return None
    if strategy.strip() == POSTMORTEM_MARKER:
        return None  # post-mortem isn't a strategy
    if strategy.startswith(PROBE_PREFIX):
        return None  # probe isn't a strategy
    head = strategy.split(":", 1)[0].strip().lower()
    if head in STRATEGY_FAMILIES:
        return head
    return "legacy"  # attempts logged before the prefix convention


def extract_stats(sorry: dict) -> dict[str, Any]:
    """Compute investment stats for a single sorry entry."""
    history = sorry.get("attempt_history", []) or []
    legacy_notes = sorry.get("last_attempt_notes") or ""
    legacy_count = sorry.get("attempts", 0)

    # If attempt_history is empty but legacy fields have data, credit 1 legacy attempt.
    if not history and (legacy_notes or legacy_count):
        history = [{
            "strategy": "legacy:" + (legacy_notes or "")[:60],
            "result": "fail",
            "reason": legacy_notes,
            "session": 0,
        }]

    stats: dict[str, Any] = {
        "attempts": 0,
        "real_attempts": 0,
        "distinct_families": 0,
        "families_hit": set(),
        "probes": 0,
        "mathlib_searches": 0,
        "counterexample_attempts": 0,
        "postmortem_written": False,
        "family_counts": Counter(),
        "lines_written_total": 0,
        "sessions": set(),
        "ladder_max_step": 0,
    }

    for a in history:
        strategy = (a.get("strategy") or "").strip()
        reason = (a.get("reason") or "").lower()
        sess = a.get("session", 0)
        if sess:
            stats["sessions"].add(sess)
        if a.get("lines_written"):
            try:
                stats["lines_written_total"] += int(a["lines_written"])
            except (ValueError, TypeError):
                pass

        if strategy.startswith(PROBE_PREFIX):
            stats["probes"] += 1
            body = strategy[len(PROBE_PREFIX):].lower()
            if any(k in body or k in reason for k in COUNTEREXAMPLE_KEYWORDS):
                stats["counterexample_attempts"] += 1
            continue

        if strategy.strip() == POSTMORTEM_MARKER:
            stats["postmortem_written"] = True
            continue

        # Real strategy attempt
        stats["attempts"] += 1
        fam = strategy_family(strategy)
        if fam:
            stats["families_hit"].add(fam)
            stats["family_counts"][fam] += 1
            if fam in PROOF_FAMILIES:
                stats["real_attempts"] += 1
            if fam == "mathlib-lookup":
                stats["mathlib_searches"] += 1
            if fam in LADDER_ORDER:
                stats["ladder_max_step"] = max(
                    stats["ladder_max_step"], LADDER_ORDER.index(fam) + 1
                )

        # Also credit counterexample if the reason mentions it
        if any(k in reason for k in COUNTEREXAMPLE_KEYWORDS):
            stats["counterexample_attempts"] += 1

    stats["distinct_families"] = len(stats["families_hit"] - {"legacy"})
    stats["families_hit"] = sorted(stats["families_hit"])
    stats["sessions"] = sorted(stats["sessions"])
    stats["family_counts"] = dict(stats["family_counts"])
    return stats


def verdict(stats: dict[str, Any]) -> tuple[str, list[str]]:
    """Return (verdict, list_of_unmet_reasons)."""
    unmet = []
    if stats["attempts"] < MIN_ATTEMPTS:
        unmet.append(f"attempts {stats['attempts']}/{MIN_ATTEMPTS}")
    if stats["distinct_families"] < MIN_DISTINCT_FAMILIES:
        unmet.append(
            f"strategy families {stats['distinct_families']}/{MIN_DISTINCT_FAMILIES}"
        )
    if stats["probes"] < MIN_PROBES:
        unmet.append(f"probes {stats['probes']}/{MIN_PROBES}")
    if stats["mathlib_searches"] < MIN_MATHLIB_SEARCHES:
        unmet.append(f"mathlib searches {stats['mathlib_searches']}/{MIN_MATHLIB_SEARCHES}")
    if stats["counterexample_attempts"] < MIN_COUNTEREXAMPLE_ATTEMPTS:
        unmet.append(
            f"counterexample attempts {stats['counterexample_attempts']}/{MIN_COUNTEREXAMPLE_ATTEMPTS}"
        )

    # Hard override (audit 2026-06-18, R7): zero GENUINE proof attempts ⇒ RED,
    # no matter how many verification/probe/postmortem entries were logged. You
    # cannot escape "keep trying" without having actually tried to prove it.
    if stats.get("real_attempts", 0) == 0:
        return "RED", (["0 genuine proof attempts (only verification/probe/postmortem "
                        "logged — these don't count toward the floor)"] + unmet)

    # Verdict:
    # RED   = < half of thresholds met
    # YELLOW = most met but some missing, OR all met but no postmortem (bail not authorized)
    # GREEN = all thresholds met AND postmortem written (bail authorized)
    n_missed = len(unmet)
    if n_missed == 0 and stats["postmortem_written"]:
        return "GREEN", []
    if n_missed == 0 and not stats["postmortem_written"]:
        return "YELLOW", ["post-mortem not written (mandatory before sorry fallback)"]
    if n_missed <= 2:
        return "YELLOW", unmet
    return "RED", unmet


def strip_kind_prefix(name: str) -> str:
    """Drop the Lean declaration kind prefix (`theorem `, `def `, `instance `, ...) from a .sorry-db name."""
    for prefix in ("theorem ", "def ", "instance ", "lemma ", "structure ", "abbrev "):
        if name.startswith(prefix):
            return name[len(prefix):]
    return name


def next_actions(stats: dict[str, Any], sorry: dict) -> list[str]:
    """Return ordered list of unmet ladder steps + other missing investments."""
    actions = []
    full_name = sorry["name"]
    name = strip_kind_prefix(full_name)

    # Ladder steps not yet attempted
    for step, fam in enumerate(LADDER_ORDER, start=1):
        if fam not in stats["families_hit"]:
            desc = STRATEGY_FAMILIES[fam]
            if fam == "parallel":
                actions.append(
                    f"  {step}. {desc}: make prove TARGET={name}"
                )
            elif fam == "verification":
                actions.append(
                    f"  {step}. {desc}: re-run Statement Verification Protocol "
                    f"(vacuity / circularity / conditional-form / types / counterexample)"
                )
            else:
                actions.append(
                    f"  {step}. {desc}: attempt-log.py {name} "
                    f"--session $SESSION --strategy '{fam}:<what>' --result <r> --reason '<why>'"
                )

    # Other missing investments
    if stats["probes"] < MIN_PROBES:
        gap = MIN_PROBES - stats["probes"]
        actions.append(
            f"  *. Write ≥ {gap} more `example` / `#check` probe(s). "
            f"Log via attempt-log.py --strategy 'probe:<what>' --result <r> --reason '<finding>'"
        )
    if stats["counterexample_attempts"] < MIN_COUNTEREXAMPLE_ATTEMPTS:
        actions.append(
            f"  *. Attempt a counterexample with `decide` / `norm_num` on a small instance. "
            f"Log as strategy 'probe:counterexample-<what>'"
        )
    if stats["attempts"] >= MIN_ATTEMPTS and not stats["postmortem_written"]:
        actions.append(
            f"  *. If genuinely bailing: write POSTMORTEM via "
            f"attempt-log.py {name} --strategy POSTMORTEM --result fail "
            f"--reason '<4-part post-mortem: tried/errored/would-unblock/next-session>'"
        )

    return actions


# ── Output ─────────────────────────────────────────────────────────────

VERDICT_ICON = {"GREEN": "✓", "YELLOW": "◐", "RED": "✗"}


def format_target(sorry: dict) -> str:
    stats = extract_stats(sorry)
    v, unmet = verdict(stats)
    out = []
    target_class = classify(sorry)
    if target_class == "permanent":
        out.append("⚠ **PERMANENT ADMISSION — preserve as written.**")
        out.append("  Project policy (CLAUDE.md, HonestGaps.lean): the sorry IS the content")
        out.append("  of the admission. Effort verdicts below are informational only; this")
        out.append("  class stays clear of the RED / KEEP TRYING ladder.")
        out.append("")
    elif target_class == "fatigued_blocker":
        out.append("ℹ FATIGUED BLOCKER (in-house build queue) — retry per-target is unlikely")
        out.append("  to move the needle. Retirement runs through a multi-session in-house")
        out.append("  charter-layer build (docs/YANG-MILLS-CONSTRUCTION.md §1).")
        out.append("")
    out.append(f"Target: {sorry['name']}")
    out.append(f"File:   {sorry.get('file','?')}:{sorry.get('line','?')}")
    tags = sorry.get("tags") or []
    if tags:
        out.append(f"Tags:   {', '.join(tags)}")
    out.append(
        f"Class:  {target_class} | "
        f"Status: {sorry.get('status','open')} | "
        f"Difficulty: {sorry.get('difficulty','?')}"
    )
    if stats["sessions"]:
        out.append(f"Sessions touched: {stats['sessions']}")
    out.append("")
    out.append("Investment:")

    def row(label: str, actual: int, minimum: int | None, fmt: str = "{}") -> str:
        status = ""
        if minimum is not None:
            ok = actual >= minimum
            status = "  [ok]" if ok else "  [MISS]"
            return f"  {label:<32} {fmt.format(actual)} / {minimum}{status}"
        return f"  {label:<32} {fmt.format(actual)}"

    out.append(row("Attempts logged:", stats["attempts"], MIN_ATTEMPTS))
    out.append(row("Distinct strategy families:", stats["distinct_families"], MIN_DISTINCT_FAMILIES))
    out.append(row("Probes (example/#check):", stats["probes"], MIN_PROBES))
    out.append(row("Mathlib searches:", stats["mathlib_searches"], MIN_MATHLIB_SEARCHES))
    out.append(row("Counterexample attempts:", stats["counterexample_attempts"], MIN_COUNTEREXAMPLE_ATTEMPTS))
    pm_str = "yes" if stats["postmortem_written"] else "no"
    pm_ok = "  [ok]" if stats["postmortem_written"] else "  [-- optional unless bailing]"
    out.append(f"  {'Post-mortem written:':<32} {pm_str}{pm_ok}")
    out.append(row("Lines of proof written:", stats["lines_written_total"], None))
    out.append(row("Ladder step reached:", stats["ladder_max_step"], None))

    if stats["family_counts"]:
        out.append("")
        out.append("Strategy families attempted:")
        for fam, count in sorted(stats["family_counts"].items(), key=lambda x: -x[1]):
            label = STRATEGY_FAMILIES.get(fam, fam)
            out.append(f"  - {label:<32} {count}x")

    out.append("")
    icon = VERDICT_ICON[v]
    verdict_line = f"Verdict: {icon} {v}"
    if v == "RED":
        verdict_line += " — insufficient investment, KEEP TRYING"
    elif v == "YELLOW":
        verdict_line += " — most thresholds met, bail discouraged"
    else:
        verdict_line += " — all thresholds met + post-mortem, bail authorized"
    out.append(verdict_line)

    if unmet:
        out.append(f"  Unmet: {', '.join(unmet)}")

    actions = next_actions(stats, sorry)
    if actions and v != "GREEN":
        out.append("")
        out.append("Next actions (unmet ladder steps):")
        out.extend(actions)

    return "\n".join(out)


def cmd_target(args: argparse.Namespace, db: dict) -> int:
    sorry = find_sorry(db, args.target)
    if sorry is None:
        print(f"No sorry found matching '{args.target}'", file=sys.stderr)
        return 2
    stats = extract_stats(sorry)
    v, unmet = verdict(stats)
    if args.json:
        payload = {
            "target": sorry["name"],
            "file": sorry.get("file"),
            "line": sorry.get("line"),
            "status": sorry.get("status", "open"),
            "difficulty": sorry.get("difficulty"),
            "verdict": v,
            "stats": {k: v for k, v in stats.items() if k != "family_counts"},
            "family_counts": stats["family_counts"],
            "unmet": unmet,
            "next_actions": next_actions(stats, sorry),
            "thresholds": {
                "attempts": MIN_ATTEMPTS,
                "distinct_families": MIN_DISTINCT_FAMILIES,
                "probes": MIN_PROBES,
                "mathlib_searches": MIN_MATHLIB_SEARCHES,
                "counterexample_attempts": MIN_COUNTEREXAMPLE_ATTEMPTS,
            },
        }
        print(json.dumps(payload, indent=2, default=str))
    else:
        print(format_target(sorry))
    # Exit code 0 (GREEN), 1 (YELLOW), 2 (RED) for shell-gate use
    return {"GREEN": 0, "YELLOW": 1, "RED": 2}[v]


def cmd_report(args: argparse.Namespace, db: dict) -> int:
    all_non_done = [s for s in db.get("sorrys", []) if s.get("status") != "done"]
    permanent = [s for s in all_non_done if is_permanent(s)]
    fatigued = [s for s in all_non_done if is_fatigued_blocker(s)]
    attackable = [s for s in all_non_done if classify(s) == "attackable"]

    # Only attackable sorrys are under the RED/YELLOW/GREEN audit.
    entries = []
    for s in attackable:
        stats = extract_stats(s)
        v, _ = verdict(stats)
        entries.append((s, stats, v))

    v_order = {"RED": 0, "YELLOW": 1, "GREEN": 2}
    entries.sort(key=lambda x: (v_order[x[2]], x[1]["attempts"], x[0]["name"]))

    by_v = Counter(v for _, _, v in entries)
    total = len(entries)

    if args.under_invested:
        entries = [e for e in entries if e[2] != "GREEN"]

    print(f"Effort audit — {total} attackable sorry(s)")
    print(f"  RED:    {by_v.get('RED', 0)}  (insufficient investment, keep trying)")
    print(f"  YELLOW: {by_v.get('YELLOW', 0)}  (most thresholds met, bail discouraged)")
    print(f"  GREEN:  {by_v.get('GREEN', 0)}  (bail-authorized)")
    if permanent:
        print(f"  PERMANENT ADMISSIONS (excluded from audit): {len(permanent)}")
    if fatigued:
        print(f"  FATIGUED BLOCKERS (informational): {len(fatigued)}")
    print()

    if not entries and not fatigued and not permanent:
        print("  (nothing to show)")
        return 0

    if entries:
        for s, stats, v in entries:
            icon = VERDICT_ICON[v]
            tags = ",".join(s.get("tags") or []) or "-"
            diff = s.get("difficulty", "?")
            name = s["name"]
            line = (
                f"  {icon} [{v:<6}] {name:<60} "
                f"attempts={stats['attempts']:<2} "
                f"fams={stats['distinct_families']} "
                f"probes={stats['probes']} "
                f"diff={diff} tags={tags}"
            )
            print(line)
        print()
        avg = sum(s["attempts"] for _, s, _ in entries) / max(len(entries), 1)
        print(f"  Average attempts per attackable sorry: {avg:.1f}  (floor: {MIN_ATTEMPTS})")

    if fatigued:
        print()
        print("  Fatigued blockers — in-house build queue (do NOT classify as RED):")
        for s in fatigued:
            stats = extract_stats(s)
            tags = ",".join(s.get("tags") or []) or "-"
            print(f"    · {s['name']:<60} attempts={stats['attempts']}  tags={tags}")

    if permanent:
        print()
        print("  Permanent admissions (project policy: preserve as written):")
        for s in permanent:
            tags = ",".join(s.get("tags") or []) or "-"
            print(f"    · {s['name']:<60} tags={tags}")

    if by_v.get("RED", 0):
        return 2
    if by_v.get("YELLOW", 0):
        return 1
    return 0


def cmd_summary(args: argparse.Namespace, db: dict) -> int:
    all_non_done = [s for s in db.get("sorrys", []) if s.get("status") != "done"]
    if not all_non_done:
        print("Effort: no open sorrys")
        return 0

    # Only attackable sorrys are audited. Permanent and fatigued-blocker classes
    # are tracked separately so the summary doesn't tell Claude to "keep trying"
    # on targets where effort isn't the bottleneck.
    permanent = [s for s in all_non_done if is_permanent(s)]
    fatigued = [s for s in all_non_done if is_fatigued_blocker(s)]
    statement_findings = [s for s in all_non_done if classify(s) == "statement_finding"]
    attackable = [s for s in all_non_done if classify(s) == "attackable"]

    by_v: Counter = Counter()
    zero_attempt = 0
    for s in attackable:
        stats = extract_stats(s)
        v, _ = verdict(stats)
        by_v[v] += 1
        if stats["attempts"] == 0:
            zero_attempt += 1

    total = len(attackable)
    under = by_v["RED"] + by_v["YELLOW"]
    if total > 0:
        msg = (
            f"Effort: {by_v['RED']} RED / {by_v['YELLOW']} YELLOW / {by_v['GREEN']} GREEN "
            f"— {under}/{total} attackable sorrys under-invested "
            f"({zero_attempt} with zero attempts logged)"
        )
    else:
        msg = "Effort: no attackable sorrys (all open entries are permanent admissions or fatigued blockers)"
    if statement_findings:
        msg += f" · {len(statement_findings)} statement-level findings (need reformulation, not proof effort)"
    if fatigued:
        msg += f" · {len(fatigued)} fatigued in-house build-queue items (informational)"
    if permanent:
        msg += f" · {len(permanent)} permanent admissions (do not discharge)"
    print(msg)
    return 0


def cmd_write_json(args: argparse.Namespace, db: dict) -> int:
    """Write .effort-summary.json for the dashboard intelligence layer."""
    from datetime import datetime, timezone
    sorrys = [s for s in db.get("sorrys", []) if s.get("status") != "done"]
    per_target: list[dict] = []
    by_v: Counter = Counter()
    by_class: Counter = Counter()

    for s in sorrys:
        stats = extract_stats(s)
        v, unmet = verdict(stats)
        target_class = classify(s)
        by_class[target_class] += 1
        # Only attackable targets contribute to the RED/YELLOW/GREEN aggregation
        # the dashboard slices by. Permanent + fatigued are tracked separately.
        if target_class == "attackable":
            by_v[v] += 1
            effective_verdict = v
            effective_unmet = unmet
        else:
            # Non-attackable targets (permanent / fatigued) get a sentinel
            # verdict so downstream consumers that filter `verdict == 'RED'`
            # can't accidentally surface them as "keep trying" targets.
            effective_verdict = "N/A"
            effective_unmet = []
        per_target.append({
            "name": s["name"],
            "file": s.get("file"),
            "line": s.get("line"),
            "status": s.get("status", "open"),
            "difficulty": s.get("difficulty"),
            "tags": s.get("tags") or [],
            "class": target_class,
            "verdict": effective_verdict,
            # raw_verdict mirrors the effective verdict for non-attackable targets
            # so a legacy reader filtering `raw_verdict == 'RED'` can never resurface
            # a permanent admission as a "keep trying" target (audit 2026-06-18).
            "raw_verdict": v if target_class == "attackable" else effective_verdict,
            "attempts": stats["attempts"],
            "real_attempts": stats.get("real_attempts", 0),
            "distinct_families": stats["distinct_families"],
            "probes": stats["probes"],
            "mathlib_searches": stats["mathlib_searches"],
            "counterexample_attempts": stats["counterexample_attempts"],
            "postmortem_written": stats["postmortem_written"],
            "ladder_max_step": stats["ladder_max_step"],
            "family_counts": stats["family_counts"],
            "sessions_touched": stats["sessions"],
            "unmet": effective_unmet,
        })

    # Sort worst first so UIs can slice the top N. "N/A" (permanent/fatigued)
    # sinks to the bottom.
    v_order = {"RED": 0, "YELLOW": 1, "GREEN": 2, "N/A": 3}
    per_target.sort(key=lambda t: (v_order.get(t["verdict"], 4), t["attempts"], t["name"]))

    payload = {
        "generated_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "thresholds": {
            "attempts": MIN_ATTEMPTS,
            "distinct_families": MIN_DISTINCT_FAMILIES,
            "probes": MIN_PROBES,
            "mathlib_searches": MIN_MATHLIB_SEARCHES,
            "counterexample_attempts": MIN_COUNTEREXAMPLE_ATTEMPTS,
        },
        "counts": {
            # total_open counts only NON-permanent entries — permanent-by-design
            # admissions are intentional open gaps, not open work to be closed
            # (audit 2026-06-18). total_attackable is the real persistence metric.
            "total_open": sum(1 for t in per_target if t["class"] not in ("permanent", "orphaned")),
            "total_orphaned": by_class.get("orphaned", 0),
            "total_attackable": by_class.get("attackable", 0),
            "total_fatigued_blocker": by_class.get("fatigued_blocker", 0),
            "total_permanent": by_class.get("permanent", 0),
            "red": by_v.get("RED", 0),
            "yellow": by_v.get("YELLOW", 0),
            "green": by_v.get("GREEN", 0),
            "zero_attempts": sum(
                1 for t in per_target
                if t["attempts"] == 0 and t["class"] == "attackable"
            ),
            "with_postmortem": sum(1 for t in per_target if t["postmortem_written"]),
        },
        "strategy_families": list(STRATEGY_FAMILIES.keys()),
        "ladder": LADDER_ORDER,
        "targets": per_target,
    }

    out_path = args.write_json
    with open(out_path, "w") as f:
        json.dump(payload, f, indent=2, default=str)
    c = payload["counts"]
    print(f"Wrote {out_path} ({len(per_target)} targets · "
          f"{c['total_attackable']} attackable [{c['red']}R/{c['yellow']}Y/{c['green']}G], "
          f"{c['total_fatigued_blocker']} fatigued, {c['total_permanent']} permanent)")
    return 0


def cmd_briefing(args: argparse.Namespace, db: dict) -> int:
    """Briefing-hook output: markdown table of under-invested *auditable* targets.

    Filters out permanent-by-design admissions (paper-§8 open gaps) entirely:
    those sorrys MUST NOT be attempted. Fatigued in-house build-queue items
    are rendered in a separate terse block rather than alongside attackable
    targets.
    """
    all_non_done = [s for s in db.get("sorrys", []) if s.get("status") != "done"]
    permanent = [s for s in all_non_done if is_permanent(s)]
    fatigued = [s for s in all_non_done if is_fatigued_blocker(s)]
    attackable = [s for s in all_non_done if classify(s) == "attackable"]

    # If there are no attackable AND no fatigued blockers, the effort audit
    # has nothing meaningful to report — don't render the RED/KEEP-TRYING
    # framing at all.
    if not attackable and not fatigued:
        if permanent:
            print(f"*No auditable open sorrys. {len(permanent)} permanent admissions "
                  f"are surfaced in the **Permanent admissions** section — "
                  f"those MUST NOT be attempted (project policy).*")
        else:
            print("*No open sorrys under audit.*")
        return 0

    entries = []
    for s in attackable:
        stats = extract_stats(s)
        v, _ = verdict(stats)
        if v == "GREEN":
            continue
        entries.append((s, stats, v))

    v_order = {"RED": 0, "YELLOW": 1}
    entries.sort(key=lambda x: (v_order[x[2]], x[1]["attempts"], x[0]["name"]))

    by_v = Counter(v for _, _, v in entries)
    total_attackable = len(attackable)
    total_under = len(entries)

    if attackable:
        print(f"**{total_under} of {total_attackable} attackable sorrys are under-invested** "
              f"({by_v.get('RED', 0)} RED, {by_v.get('YELLOW', 0)} YELLOW). "
              f"Run `make effort TARGET=<name>` for the full per-target verdict + next actions.")
    else:
        print("*No attackable open sorrys — the ones below are fatigued in-house build-queue items.*")
    print()

    if entries:
        print("| Verdict | Target | Attempts | Families | Probes | Difficulty | Tags |")
        print("|---------|--------|---------:|---------:|-------:|-----------|------|")
        for s, stats, v in entries[:args.limit]:
            tags = ",".join(s.get("tags") or []) or "-"
            diff = s.get("difficulty", "?")
            name = s["name"]
            print(
                f"| {v} | `{name}` | {stats['attempts']} | "
                f"{stats['distinct_families']} | {stats['probes']} | {diff} | {tags} |"
            )
        if len(entries) > args.limit:
            print()
            print(f"*(+{len(entries) - args.limit} more — run `make effort-report` for full list)*")
        print()
        print("**Reminder:** RED verdict means KEEP TRYING on ATTACKABLE targets. "
              "See [docs/EFFORT-PROTOCOL.md](docs/EFFORT-PROTOCOL.md) for the attempt "
              "ladder + vocabulary ban + post-mortem format. Log every attempt with "
              "`scripts/attempt-log.py` using strategy prefixes (`mathlib-lookup:`, "
              "`direct:`, `decomposition:`, `alt:`, `parallel:`, `verification:`, "
              "`probe:`, `POSTMORTEM`).")
        print()

    if fatigued:
        print("### Fatigued blockers — in-house build queue (informational, not under-invested)")
        print()
        print("These are tagged `mathlib-blocker` and status=stuck. The tag is preserved "
              "for tooling continuity but the resolution path is **in-house** per the "
              "Yang-Mills construction charter (`docs/YANG-MILLS-CONSTRUCTION.md` §1). "
              "Per-target retry is unlikely to move the needle; the charter-layer build "
              "that retires the named referent is what moves them. Treat as named-referent "
              "blockers awaiting a multi-session in-house build, not as effort-audit failures.")
        print()
        print("| Target | Attempts | Sessions touched | Named blocker |")
        print("|--------|---------:|:----------------:|---------------|")
        for s in fatigued:
            stats = extract_stats(s)
            name = s["name"]
            tags = s.get("tags") or []
            blocker = next((t for t in tags if "mathlib" in str(t).lower() or "blocker" in str(t).lower()), "-")
            sess = stats.get("sessions") or []
            sess_span = f"{min(sess)}-{max(sess)}" if sess else "-"
            print(f"| `{name}` | {stats['attempts']} | {sess_span} | `{blocker}` |")
        print()

    if permanent:
        print(f"*(+{len(permanent)} permanent admissions excluded from audit — "
              f"see the **Permanent admissions** section of the briefing.)*")
    return 0


# ── CLI ────────────────────────────────────────────────────────────────

def main() -> int:
    p = argparse.ArgumentParser(
        description="Per-target effort audit against the Effort Protocol",
        epilog="See docs/EFFORT-PROTOCOL.md for the full protocol.",
    )
    p.add_argument("--target", help="Target name (exact or substring)")
    p.add_argument("--report", action="store_true", help="Full report of all open sorrys ranked by investment")
    p.add_argument("--summary", action="store_true", help="One-line summary (for briefing)")
    p.add_argument("--under-invested", action="store_true", help="Only list RED/YELLOW (combined with --report)")
    p.add_argument("--briefing", action="store_true", help="Markdown briefing block (for session briefing)")
    p.add_argument("--json", action="store_true", help="Machine-readable output (with --target)")
    p.add_argument("--write-json", metavar="PATH", default=None,
                   help="Write full effort summary JSON to PATH (for dashboard intelligence layer)")
    p.add_argument("--limit", type=int, default=15, help="Max rows in --briefing (default: 15)")
    p.add_argument("--db", default=".sorry-db", help="Path to .sorry-db")
    args = p.parse_args()

    # Default to --summary if no mode selected
    if not any([args.target, args.report, args.summary, args.briefing, args.write_json]):
        args.summary = True

    db = load_db(args.db)

    if args.target:
        return cmd_target(args, db)
    if args.write_json:
        return cmd_write_json(args, db)
    if args.briefing:
        return cmd_briefing(args, db)
    if args.report:
        return cmd_report(args, db)
    if args.summary:
        return cmd_summary(args, db)
    return 0


if __name__ == "__main__":
    sys.exit(main())
