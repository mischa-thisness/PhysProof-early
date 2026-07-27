#!/usr/bin/env python3
"""process-experiment.py — the MEASURE step of the self-improvement loop.

The 2026-06-18 recursive-self-improvement audit (META/heartbeat-rsi-audit-2026-06-18.md)
found the loop's biggest structural gap: reflect→propose→decide→enact all exist,
but nothing MEASURES whether an enacted process change actually improved an
outcome. meta-review.py records *state*, never *effect*; the same drift was
re-detected for 14 consecutive cycles with no before/after attribution. This
script closes that gap.

Model: a *process experiment* is a process change paired with a target metric.
At `log` time we snapshot the metric's baseline and a horizon (N sessions). At
`check` time (run from `make end`) any experiment whose horizon has elapsed gets
its metric re-read, a delta computed, and a verdict assigned (improved /
regressed / flat). The record is a falsifiable before/after — a process change
earns a real verdict instead of being assumed-good.

Storage: `.process-experiments.jsonl`, one JSON object per line, append-only for
audit (a measured experiment is updated in place, never deleted).

Metrics with built-in readers (auto-measured) — name : source, direction:
  honest_open      .sorry-db stats.total       lower is better
  honest_done      .sorry-db stats.done        higher is better
  honest_vacuous   .sorry-db stats.vacuous     lower is better
  honest_stuck     .sorry-db stats.stuck       lower is better
  honest_permanent .sorry-db stats.permanent   neutral (informational)
  proposals_open   .proposals.json open count  lower is better
  drift_severity   .meta-review-state.json      lower is better (clean0..critical3)
A metric name outside this set is allowed; supply --baseline at log time, and it
is flagged "manual" at check time (measure by hand and record with --value).

Usage:
  python3 scripts/process-experiment.py log --change "wired heartbeat signals" \
      --metric honest_open --horizon 3 [--session N] [--heartbeat N] \
      [--baseline V] [--direction lower|higher|neutral] [--note "..."]
  python3 scripts/process-experiment.py check [--session N] [--brief]
  python3 scripts/process-experiment.py record <id> --value V [--session N] [--note "..."]
  python3 scripts/process-experiment.py list [--all] [--brief]
"""
from __future__ import annotations

import argparse
import json
import os
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Tuple

ROOT = Path(__file__).resolve().parent.parent
LOG_PATH = ROOT / ".process-experiments.jsonl"

sys.path.insert(0, str(Path(__file__).resolve().parent))
try:
    from _session_active import current_session_number  # type: ignore
except Exception:  # pragma: no cover - helper should always be importable
    def current_session_number() -> Optional[int]:  # type: ignore
        return None


# ── metric readers ────────────────────────────────────────────────────────

def _sorry_stats() -> Dict[str, Any]:
    try:
        with (ROOT / ".sorry-db").open() as f:
            return json.load(f).get("stats", {}) or {}
    except Exception:
        return {}


def _count_proposals(status: str) -> Optional[int]:
    try:
        with (ROOT / ".proposals.json").open() as f:
            data = json.load(f)
        return sum(1 for p in data.get("proposals", []) if p.get("status") == status)
    except Exception:
        return None


_SEVERITY_ORDINAL = {"clean": 0, "none": 0, "minor": 1, "moderate": 2, "critical": 3}


def _drift_ordinal() -> Optional[int]:
    try:
        with (ROOT / ".meta-review-state.json").open() as f:
            sev = (json.load(f).get("last_severity") or "").lower()
        return _SEVERITY_ORDINAL.get(sev)
    except Exception:
        return None


# name -> (reader, direction). direction ∈ {lower, higher, neutral}.
METRICS: Dict[str, Tuple[Callable[[], Optional[float]], str]] = {
    "honest_open": (lambda: _sorry_stats().get("total"), "lower"),
    "honest_done": (lambda: _sorry_stats().get("done"), "higher"),
    "honest_vacuous": (lambda: _sorry_stats().get("vacuous"), "lower"),
    "honest_stuck": (lambda: _sorry_stats().get("stuck"), "lower"),
    "honest_permanent": (lambda: _sorry_stats().get("permanent"), "neutral"),
    "proposals_open": (lambda: _count_proposals("open"), "lower"),
    "drift_severity": (_drift_ordinal, "lower"),
}


def _read_metric(metric: str) -> Optional[float]:
    spec = METRICS.get(metric)
    if not spec:
        return None
    try:
        return spec[0]()
    except Exception:
        return None


def _verdict(baseline: Optional[float], value: Optional[float], direction: str) -> str:
    if baseline is None or value is None:
        return "unmeasured"
    delta = value - baseline
    if delta == 0:
        return "flat"
    if direction == "neutral":
        return "changed"
    better = (delta < 0) if direction == "lower" else (delta > 0)
    return "improved" if better else "regressed"


# ── storage ───────────────────────────────────────────────────────────────

def _now_iso() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def _load() -> List[Dict[str, Any]]:
    if not LOG_PATH.exists():
        return []
    out = []
    for line in LOG_PATH.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line:
            continue
        try:
            out.append(json.loads(line))
        except Exception:
            pass  # skip a corrupt line rather than lose the whole log
    return out


def _save(rows: List[Dict[str, Any]]) -> None:
    tmp = LOG_PATH.with_suffix(LOG_PATH.suffix + ".tmp")
    with tmp.open("w", encoding="utf-8") as f:
        for r in rows:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")
    os.replace(tmp, LOG_PATH)


def _next_id(rows: List[Dict[str, Any]], session: Optional[int]) -> str:
    s = session if session is not None else 0
    same = sum(1 for r in rows if r.get("created_session") == session)
    return f"pexp-{s}-{same + 1:02d}"


# ── commands ──────────────────────────────────────────────────────────────

def cmd_log(args: argparse.Namespace) -> int:
    session = args.session if args.session is not None else current_session_number()
    metric = args.metric
    registered = metric in METRICS
    direction = args.direction or (METRICS[metric][1] if registered else "lower")
    unstated_direction = args.direction is None and not registered

    if args.baseline is not None:
        baseline: Optional[float] = args.baseline
    elif registered:
        baseline = _read_metric(metric)
    else:
        print(f"error: metric '{metric}' has no built-in reader — pass --baseline",
              file=sys.stderr)
        return 1
    if baseline is None:
        print(f"error: could not read baseline for metric '{metric}'", file=sys.stderr)
        return 1

    rows = _load()
    entry = {
        "id": _next_id(rows, session),
        "created_at": _now_iso(),
        "created_session": session,
        "heartbeat": args.heartbeat,
        "change": args.change.strip(),
        "metric": metric,
        "direction": direction,
        "baseline": baseline,
        "horizon_sessions": args.horizon,
        "status": "pending",
        "measured_session": None,
        "measured_at": None,
        "value": None,
        "delta": None,
        "verdict": None,
        "note": (args.note or "").strip() or None,
    }
    rows.append(entry)
    _save(rows)
    auto = "auto" if registered else "manual"
    print(f"logged {entry['id']}: '{entry['change']}'")
    print(f"  metric={metric} ({auto}, {direction} is better)  baseline={baseline}  "
          f"horizon={args.horizon} sessions (recheck at s{(session or 0) + args.horizon})")
    if unstated_direction:
        # s746: three experiments (pexp-705-01, pexp-707-01, pexp-742-01) were
        # logged without --direction on a metric whose polarity is HIGHER, and
        # the silent "lower" default made a successful outcome read as
        # "regressed". Silence at log time is what let that through; say it out
        # loud instead of defaulting quietly.
        print(f"  ** direction NOT stated and '{metric}' has no built-in reader — "
              f"assuming LOWER is better.", file=sys.stderr)
        print(f"  ** if a HIGHER reading of '{metric}' is the success case, "
              f"re-log with --direction higher (a wrong direction inverts the "
              f"verdict silently at measure time).", file=sys.stderr)
    return 0


def _due(entry: Dict[str, Any], current: Optional[int]) -> bool:
    if entry.get("status") != "pending":
        return False
    cs = entry.get("created_session")
    if cs is None or current is None:
        return False
    return (current - cs) >= int(entry.get("horizon_sessions", 0))


def cmd_check(args: argparse.Namespace) -> int:
    current = args.session if args.session is not None else current_session_number()
    rows = _load()
    if not rows:
        if not args.brief:
            print("(no process experiments logged)")
        return 0

    measured_now: List[Dict[str, Any]] = []
    manual_due: List[Dict[str, Any]] = []
    changed = False
    for e in rows:
        if not _due(e, current):
            continue
        if e["metric"] not in METRICS:
            manual_due.append(e)
            continue
        value = _read_metric(e["metric"])
        e["value"] = value
        e["delta"] = (value - e["baseline"]) if (value is not None and e["baseline"] is not None) else None
        e["verdict"] = _verdict(e["baseline"], value, e["direction"])
        e["status"] = "measured"
        e["measured_session"] = current
        e["measured_at"] = _now_iso()
        measured_now.append(e)
        changed = True
    if changed:
        _save(rows)

    pending = [e for e in rows if e.get("status") == "pending"]
    if args.brief:
        for e in measured_now:
            arrow = {"improved": "↑", "regressed": "↓", "flat": "=",
                     "changed": "~", "unmeasured": "?"}.get(e["verdict"], "·")
            print(f"{arrow} {e['metric']}: {e['baseline']}→{e['value']} "
                  f"({e['verdict']}) — {e['change'][:60]}")
        for e in manual_due:
            print(f"? {e['metric']}: manual metric due — measure by hand "
                  f"(--value) — {e['change'][:60]}")
        if not measured_now and not manual_due and pending:
            nxt = min((e["created_session"] + e["horizon_sessions"]) for e in pending
                      if e.get("created_session") is not None)
            print(f"{len(pending)} pending; next recheck ~s{nxt}")
        return 0

    print(f"Process experiments — current session: s{current}")
    if measured_now:
        print(f"\nMeasured this run ({len(measured_now)}):")
        for e in measured_now:
            print(f"  [{e['verdict'].upper()}] {e['metric']}: {e['baseline']} → {e['value']} "
                  f"(Δ{e['delta']:+g}, {e['direction']} is better)")
            print(f"      change: {e['change']}  (logged s{e['created_session']}"
                  + (f", HB{e['heartbeat']}" if e.get("heartbeat") else "") + ")")
    if manual_due:
        print(f"\nManual metrics due ({len(manual_due)}): measure by hand, record with --value")
        for e in manual_due:
            print(f"  {e['id']}: {e['metric']} — {e['change']}")
    if pending:
        print(f"\nStill pending ({len(pending)}):")
        for e in pending:
            recheck = (e["created_session"] + e["horizon_sessions"]) if e.get("created_session") is not None else "?"
            print(f"  {e['id']}: {e['metric']} (baseline {e['baseline']}) — recheck s{recheck} — {e['change'][:60]}")
    if not measured_now and not manual_due and not pending:
        print("  (all experiments measured)")
    return 0


def cmd_record(args: argparse.Namespace) -> int:
    """Manually record a measured value for one experiment (the close path for
    custom metrics that have no built-in reader, or an override for any)."""
    rows = _load()
    target = next((e for e in rows if e.get("id") == args.id), None)
    if target is None:
        print(f"error: no experiment with id {args.id!r}", file=sys.stderr)
        return 1
    session = args.session if args.session is not None else current_session_number()
    target["value"] = args.value
    target["delta"] = (args.value - target["baseline"]) if target.get("baseline") is not None else None
    target["verdict"] = _verdict(target.get("baseline"), args.value, target.get("direction", "lower"))
    target["status"] = "measured"
    target["measured_session"] = session
    target["measured_at"] = _now_iso()
    if args.note:
        target["note"] = args.note.strip()
    _save(rows)
    print(f"recorded {target['id']}: {target['metric']} {target['baseline']}→{args.value} "
          f"[{target['verdict']}]")
    return 0


def cmd_list(args: argparse.Namespace) -> int:
    rows = _load()
    if not rows:
        print("(no process experiments logged)")
        return 0
    if args.brief:
        # Read-only summary for the briefing — never mutates the ledger.
        measured = [e for e in rows if e.get("status") == "measured"]
        pending = [e for e in rows if e.get("status") == "pending"]
        if measured:
            print("Measured process changes (most recent):")
            for e in measured[-5:]:
                print(f"  [{(e.get('verdict') or '?').upper()}] {e['metric']}: "
                      f"{e['baseline']}→{e['value']} — {e['change'][:60]}")
        if pending:
            nxts = [e["created_session"] + e["horizon_sessions"] for e in pending
                    if e.get("created_session") is not None]
            nxt = f"~s{min(nxts)}" if nxts else "?"
            metrics = ", ".join(dict.fromkeys(e["metric"] for e in pending[:4]))
            print(f"Pending: {len(pending)} (next recheck {nxt}) — {metrics}")
            # s713 RSI fix: manual metrics that are DUE were invisible here —
            # `check` (at make end) prints "measure by hand" into a close-out
            # log nobody re-reads, so two prose_catch_count experiments sat
            # overdue for 2 sessions. The briefing is where the next session
            # decides what to do; surface the ACTION at decision time.
            try:
                cur = current_session_number()
                due_manual = [e for e in pending
                              if _due(e, cur) and e["metric"] not in METRICS]
            except Exception:
                due_manual = []
            if due_manual:
                print("ACTION — manual metric(s) OVERDUE (measure by hand this session):")
                for e in due_manual:
                    print(f"  {e['id']}: {e['metric']} (baseline {e.get('baseline')}) — {e['change'][:70]}")
                    print(f"    record: python3 scripts/process-experiment.py record {e['id']} --value <N> [--note '...']")
        if not measured and not pending:
            print("(all experiments measured)")
        return 0
    shown = rows if args.all else [e for e in rows if e.get("status") != "measured"][-20:]
    for e in shown:
        tag = e.get("status", "?").upper()
        v = ""
        if e.get("status") == "measured":
            v = f" {e['baseline']}→{e['value']} [{e.get('verdict')}]"
        print(f"  {e['id']}  [{tag:>8}] {e['metric']}{v}  — {e['change'][:60]}")
    if not args.all:
        n_measured = sum(1 for e in rows if e.get("status") == "measured")
        if n_measured:
            print(f"  (+{n_measured} measured; --all to show)")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)

    p_log = sub.add_parser("log", help="log a process change + baseline metric")
    p_log.add_argument("--change", required=True, help="what process changed")
    p_log.add_argument("--metric", required=True, help="metric name (see header for built-ins)")
    p_log.add_argument("--horizon", type=int, default=3, help="sessions until recheck (default 3)")
    p_log.add_argument("--session", type=int, default=None)
    p_log.add_argument("--heartbeat", type=int, default=None, help="originating heartbeat number")
    p_log.add_argument("--baseline", type=float, default=None, help="override/required for custom metrics")
    p_log.add_argument("--direction", choices=["lower", "higher", "neutral"], default=None)
    p_log.add_argument("--note", default=None)
    p_log.set_defaults(func=cmd_log)

    p_check = sub.add_parser("check", help="measure experiments whose horizon elapsed")
    p_check.add_argument("--session", type=int, default=None)
    p_check.add_argument("--brief", action="store_true", help="terse output for the lifecycle")
    p_check.set_defaults(func=cmd_check)

    p_rec = sub.add_parser("record", help="manually record a value (closes a custom-metric experiment)")
    p_rec.add_argument("id")
    p_rec.add_argument("--value", type=float, required=True)
    p_rec.add_argument("--session", type=int, default=None)
    p_rec.add_argument("--note", default=None)
    p_rec.set_defaults(func=cmd_record)

    p_list = sub.add_parser("list", help="list experiments")
    p_list.add_argument("--all", action="store_true", help="include measured ones")
    p_list.add_argument("--brief", action="store_true", help="read-only summary (for the briefing)")
    p_list.set_defaults(func=cmd_list)

    args = ap.parse_args()
    return args.func(args)


if __name__ == "__main__":
    raise SystemExit(main())
