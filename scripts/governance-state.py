#!/usr/bin/env python3
"""governance-state.py — one-command view of the PhysProof collaboration state.

Aggregates:
  - Temporal state (.temporal-state.json)
  - Regime (.regime.json)
  - 5h reset countdown (informational; from activity.log via temporal-check.sh)
  - Open proposals (.proposals.json)
  - Meta-review due date (.meta-review-state.json if present)
  - Directives in force (DIRECTIVES.md)
  - Anchor health (heuristic on sorry counts + capstone status)
  - Honest-count breakdown (.proof-kind-summary.json)

Writes:
  .governance-state.json  (consumed by briefing composer, session 311+)

Prints:
  Human-readable summary to stdout.

Safe to run repeatedly. < 2 seconds on a warm filesystem.
"""
from __future__ import annotations

import json
import importlib.util
import re
import sys
import time
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
STATE_OUT = ROOT / ".governance-state.json"

TEMPORAL = ROOT / ".temporal-state.json"
REGIME = ROOT / ".regime.json"
PROPOSALS = ROOT / ".proposals.json"
META_REVIEW = ROOT / ".meta-review-state.json"
DIRECTIVES = ROOT / "DIRECTIVES.md"
PROOF_KIND = ROOT / ".proof-kind-summary.json"
SORRY_DB = ROOT / ".sorry-db"


def _load_json(path: Path) -> dict[str, Any] | None:
    if not path.exists():
        return None
    try:
        with path.open() as f:
            data = json.load(f)
            return data if isinstance(data, dict) else None
    except (OSError, ValueError):
        return None


def _now() -> datetime:
    return datetime.now(timezone.utc)


def _iso(dt: datetime) -> str:
    return dt.strftime("%Y-%m-%dT%H:%M:%SZ")


ACTIVITY_LOG = ROOT / "JOURNAL" / "activity.log"
EMIT_STATS_STAMP = ROOT / ".emit-stats-done"
_LIMITS_RE = re.compile(r"5h:(\d+)/(\d+)/(\d+),7d:(\d+)/(\d+)/(\d+)")
_TS_EPOCH_RE = re.compile(r"\bts:(\d{9,})")
_TS_PREFIX_RE = re.compile(r"^\[(\d\d):(\d\d):(\d\d)\]")
STALE_AFTER_SECONDS = 600  # mirror budget-guard.py (s614 hardening)


def _limits_line_age(s: str) -> int | None:
    """Age in seconds of a limits line — mirrors budget-guard.py.

    Preferred: the exact `ts:EPOCH` field emit.sh appends (s615).
    Fallback: the dateless [HH:MM:SS] prefix with midnight wrap, cross-
    checked against the .emit-stats-done mtime (the same `emit.sh --stats`
    run touches it seconds after writing the limits line) so a day-old
    line can't alias as fresh.
    """
    m = _TS_EPOCH_RE.search(s)
    if m:
        try:
            return int(max(0, time.time() - int(m.group(1))))
        except Exception:
            pass
    m = _TS_PREFIX_RE.match(s.strip())
    if not m:
        return None
    try:
        hh, mm, ss = (int(x) for x in m.groups())
        now = datetime.now().astimezone()
        stamp = now.replace(hour=hh, minute=mm, second=ss, microsecond=0)
        age = (now - stamp).total_seconds()
        if age < -60:  # stamp in the "future" → it was yesterday
            age += 86400
        age = int(max(0, age))
    except Exception:
        return None
    try:
        stamp_age = int(time.time() - EMIT_STATS_STAMP.stat().st_mtime)
        if stamp_age > age + 120:
            age = stamp_age
    except OSError:
        pass
    return age


def _live_budget() -> dict[str, Any] | None:
    """Read the most recent `limits` event straight from activity.log.

    Single source of truth, identical to budget-guard.py: the emit-sysmetrics
    daemon refreshes this line every ~60s from the real API, whereas
    .temporal-state.json is a cache regenerated only at session-open and can
    drift stale during a long autonomous run.

    The daemons die between sessions, so the newest limits line can itself
    be hours old: the result carries `stale` (line older than 600s, same
    rule as budget-guard.py) and `age_seconds` so build_state can label the
    source `stale-activity-log` instead of presenting a dead daemon's
    countdown as live telemetry.
    """
    if not ACTIVITY_LOG.exists():
        return None
    try:
        with ACTIVITY_LOG.open("rb") as f:
            f.seek(0, 2)
            size = f.tell()
            buf = b""
            while size > 0:
                read = min(65536, size)
                size -= read
                f.seek(size)
                buf = f.read(read) + buf
                for line in reversed(buf.split(b"\n")):
                    s = line.decode("utf-8", errors="replace")
                    if "] limits |" not in s:
                        continue
                    m = _LIMITS_RE.search(s)
                    if not m:
                        continue
                    used, cap, secs = (int(x) for x in m.groups()[:3])
                    pct = (used * 100 // cap) if cap else used
                    age = _limits_line_age(s)
                    return {
                        "used_pct": pct,
                        "secs_remaining": secs,
                        "age_seconds": age,
                        "stale": age is None or age > STALE_AFTER_SECONDS,
                    }
        return None
    except Exception:
        return None


def _count_directives() -> int:
    if not DIRECTIVES.exists():
        return 0
    spec = importlib.util.spec_from_file_location("directive_audit",
                                                Path(__file__).resolve().parent / "directive-audit.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return len(module.parse_active_directives(DIRECTIVES.read_text()))


def _proposal_summary() -> dict[str, Any]:
    data = _load_json(PROPOSALS)
    if not data or not isinstance(data.get("proposals"), list) or any(
            not isinstance(row, dict) or not isinstance(row.get("status"), str)
            or not isinstance(row.get("id"), str) for row in data.get("proposals", [])):
        return {"available": False, "open": None, "open_ids": [], "by_status": {}}
    by_status: dict[str, int] = {}
    open_ids: list[str] = []
    for p in data["proposals"]:
        st = p["status"]
        by_status[st] = by_status.get(st, 0) + 1
        if st == "open":
            open_ids.append(p["id"])
    return {"available": True, "open": by_status.get("open", 0), "open_ids": open_ids, "by_status": by_status}


def _anchor_health() -> dict[str, str]:
    """Heuristic anchor-health read from .sorry-db + capstone modules.

    - Yang-Mills: count sorrys in PhysProof/YangMills/ directory (if present)
    - It from Bit: ItFromBit capstone module sorry count
    - AWARENESS: Awareness capstone module sorry count + axiom discharge
    """
    sorry_db = _load_json(SORRY_DB)
    if not sorry_db or "sorrys" not in sorry_db:
        return {
            "yang_mills": "unknown (no .sorry-db)",
            "it_from_bit": "unknown",
            "awareness": "unknown",
        }

    entries = sorry_db["sorrys"]
    if not isinstance(entries, list) or any(not isinstance(e, dict) for e in entries):
        return {
            "yang_mills": "unknown (sorry-db shape unexpected)",
            "it_from_bit": "unknown",
            "awareness": "unknown",
        }

    def _open_in(substr: str) -> int:
        return sum(
            1
            for e in entries
            if substr in str(e.get("file", "")) and e.get("status") != "done"
        )

    ym = _open_in("YangMills")
    ifb = _open_in("ItFromBit")
    aware = _open_in("Awareness")

    def _fmt(count: int) -> str:
        return f"{count} open sorry records (path heuristic; not kernel health)"

    return {
        "yang_mills": _fmt(ym),
        "it_from_bit": _fmt(ifb),
        "awareness": _fmt(aware),
    }


def _meta_review_due(current_session: int | None) -> dict[str, Any]:
    data = _load_json(META_REVIEW)
    last = data.get("last_review_session") if data else None
    date_text = data.get("last_review_date") if data else None
    try:
        last_date = datetime.fromisoformat(date_text.replace("Z", "+00:00")) if date_text else None
        if last_date and last_date.tzinfo is None:
            last_date = None
    except (ValueError, TypeError, AttributeError):
        last_date = None
    last = last if type(last) is int else None
    current_session = current_session if type(current_session) is int else None
    next_due = last + 20 if last is not None else None
    sessions_until = next_due - current_session if next_due is not None and current_session is not None else None
    due_date = last_date + timedelta(days=30) if last_date else None
    due = last is None or last_date is None or (sessions_until is not None and sessions_until <= 0) or (due_date is not None and _now() >= due_date)
    return {
        "initialized": last is not None,
        "last_review_session": last,
        "last_review_date": date_text,
        "next_due_session": next_due,
        "sessions_until_due": sessions_until,
        "next_due_date": _iso(due_date) if due_date else None,
        "due": bool(due),
    }


def _honest_count() -> dict[str, Any]:
    data = _load_json(PROOF_KIND)
    if (not data or not isinstance(data.get("counts"), dict)
            or not isinstance(data.get("silent_findings"), dict)
            or not all(type(data["counts"].get(key)) is int and data["counts"][key] >= 0 for key in
                       ("genuine", "specified", "axiom_discharged", "vacuous", "stuck", "open"))
            or not all(type(data["silent_findings"].get(key)) is int for key in
                       ("specified", "axiom_discharged", "vacuous"))
            or data.get("census_current") is False):
        return {"available": False}
    counts = data.get("counts", {})
    silent = data.get("silent_findings", {})
    silent_total = 0
    if isinstance(silent, dict):
        for k, v in silent.items():
            if isinstance(v, int):
                silent_total += v
    return {
        "available": True,
        "genuine": counts.get("genuine", 0),
        "specified": counts.get("specified", 0),
        "axiom_discharged": counts.get("axiom_discharged", 0),
        "vacuous": counts.get("vacuous", 0),
        "warrant_empty": counts.get("warrant_empty", 0),
        "inhabitation_only": counts.get("inhabitation_only", 0),
        "open": counts.get("stuck", 0) + counts.get("open", 0),
        "silent": silent_total,
    }


def build_state() -> dict[str, Any]:
    temporal = _load_json(TEMPORAL) or {}
    regime = _load_json(REGIME) or {}
    current_session = temporal.get("session_number")
    # Older snapshots derived end time from log mtime; they cannot establish
    # session completion. Require the dated-event provenance written by temporal-check.
    end_source = temporal.get("last_session_end_source")
    last_end = temporal.get("last_session_end") if end_source else None
    hours_since = temporal.get("hours_since_last_session") if last_end else None
    gap_class = temporal.get("gap_class") if last_end else "unknown"

    state = {
        "version": 1,
        "generated_at": _iso(_now()),
        "temporal": {
            "date": temporal.get("date"),
            "day_of_week": temporal.get("day_of_week"),
            "captured_at": temporal.get("captured_at"),
            "last_session_end": last_end,
            "last_session_end_source": end_source,
            "hours_since_last_session": hours_since,
            "gap_class": gap_class,
            "session_number": current_session,
        },
        # Prefer the LIVE limits line (60s daemon refresh) over the
        # session-open temporal cache, which drifts stale during a long
        # autonomous run. Fall back to the cache if no limits line exists.
        # A limits line older than 600s (dead daemon) is still used but
        # labeled stale-activity-log so consumers can tell.
        "budget": (lambda live: {
            "used_pct": live["used_pct"] if live else temporal.get("budget_used_pct"),
            "secs_remaining": live["secs_remaining"] if live else temporal.get("budget_secs_remaining"),
            "source": (("stale-activity-log" if live.get("stale")
                        else "live-activity-log")
                       if live else "temporal-cache"),
            "data_age_seconds": live.get("age_seconds") if live else None,
        })(_live_budget()),
        "regime": {
            "kind": regime.get("regime"),
            "reason": regime.get("reason"),
        },
        "directives_active": _count_directives(),
        "proposals": _proposal_summary(),
        "meta_review": _meta_review_due(current_session),
        "honest_count": _honest_count(),
        "anchors": _anchor_health(),
    }
    return state


def render(state: dict[str, Any]) -> str:
    lines: list[str] = []
    lines.append("PhysProof Governance State — " + state["generated_at"])
    lines.append("─" * 55)

    reg = state["regime"]
    reg_line = f"Regime:              {reg.get('kind') or 'unknown'}"
    if reg.get("reason"):
        reg_line += f"  ({reg['reason']})"
    lines.append(reg_line)

    bud = state["budget"]
    if bud.get("used_pct") is not None:
        mins = (bud.get("secs_remaining") or 0) // 60
        stale_tag = ""
        if bud.get("source") == "stale-activity-log":
            age = bud.get("data_age_seconds")
            stale_tag = (f"  [STALE — limits line {age // 60}m old]" if age is not None
                         else "  [UNKNOWN AGE — limits timestamp unavailable]")
        lines.append(f"Reset countdown:     {mins}m until refresh ({bud['used_pct']}% of 5h allowance used){stale_tag}")
    else:
        lines.append("Reset countdown:     unknown")

    temp = state["temporal"]
    if temp.get("session_number"):
        lines.append(f"Session:             {temp['session_number']}")
    if temp.get("captured_at"):
        lines.append(f"Temporal snapshot:   {temp['captured_at']}")
    if temp.get("last_session_end"):
        gap = temp.get("gap_class") or "?"
        hrs = temp.get("hours_since_last_session")
        lines.append(f"Last session end:    {temp['last_session_end']}  ({gap}, {hrs}h before snapshot)")
    else:
        lines.append("Last session end:    unknown (no dated completion evidence)")

    lines.append(f"Directives in force: {state['directives_active']}")

    props = state["proposals"]
    lines.append(f"Open proposals:      {props['open'] if props.get('available') else 'unknown (queue unavailable or invalid)'}")
    if props["open_ids"]:
        for pid in props["open_ids"]:
            lines.append(f"                     - {pid}")

    mr = state["meta_review"]
    if mr.get("initialized"):
        lines.append(f"Meta-review due:     {'NOW; ' if mr['due'] else ''}session {mr['next_due_session']} or {mr['next_due_date']} (whichever first)")
    else:
        lines.append("Meta-review:         due now (first review or state unavailable)")

    lines.append("")
    lines.append("Anchors:")
    for key, label in [("yang_mills", "Yang-Mills   "), ("it_from_bit", "It from Bit  "), ("awareness", "AWARENESS    ")]:
        lines.append(f"  {label}: {state['anchors'][key]}")

    hc = state["honest_count"]
    if hc.get("available"):
        lines.append("")
        lines.append("Honest-count:")
        lines.append(f"  genuine          : {hc['genuine']}")
        lines.append(f"  specified        : {hc['specified']}")
        lines.append(f"  axiom-discharged : {hc['axiom_discharged']}")
        lines.append(f"  vacuous          : {hc['vacuous']}")
        lines.append(f"  warrant-empty    : {hc.get('warrant_empty', 0)}")
        lines.append(f"  inhabitation-only: {hc.get('inhabitation_only', 0)}")
        lines.append(f"  open             : {hc['open']}")
        sil_mark = "✓" if hc["silent"] == 0 else "⚠"
        lines.append(f"  silent           : {hc['silent']} {sil_mark}")

    else:
        lines.append("Honest-count:        unknown (report missing, invalid or stale)")

    return "\n".join(lines)


def main() -> None:
    state = build_state()
    from _atomic_json import write_json
    write_json(STATE_OUT, state, trailing_newline=True)
    if "--json" in sys.argv:
        print(json.dumps(state, indent=2))
    else:
        print(render(state))


if __name__ == "__main__":
    main()
