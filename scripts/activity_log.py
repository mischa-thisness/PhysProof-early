#!/usr/bin/env python3
"""
activity_log.py — Shared reader for the activity-log corpus.

Single source of truth for scripts that need to read events across the
*current* JOURNAL/activity.log and the *archived* JOURNAL/activity-archive/
logs. `rotate-activity-log.sh` caps activity.log at 10000 lines, shipping
the oldest 70% to monthly archives, so any script that reads only the
current log sees ~5% of real history.

Multi-line payloads (e.g. `vitals` events wrapping 20-line JSON) are
joined back onto their parent timestamp line before the event is yielded.

Exports:
  iter_events(include_archive=True, since_session=None) -> Iterator[Event]
  iter_sessions(...)                                     -> Iterator[Session]
  log_paths(include_archive=True)                        -> list[Path]

Event = dict(time, type, target, message, log_path)
Session = dict(id, events, start_time, end_time, log_path)

Use `since_session=N` to skip sessions numbered below N (first encountered
session_start carries the canonical id; events before the first
session_start belong to the pseudo-session id=None).
"""
from __future__ import annotations

import re
from pathlib import Path
from typing import Iterator, Iterable, Optional

PROJECT_ROOT = Path(__file__).resolve().parent.parent
CURRENT_LOG = PROJECT_ROOT / "JOURNAL" / "activity.log"
ARCHIVE_DIR = PROJECT_ROOT / "JOURNAL" / "activity-archive"

_TIMESTAMP_RE = re.compile(r"^\[(?P<time>\d{2}:\d{2}:\d{2})\]\s+(?P<type>\S+)\s*\|\s*(?P<target>[^|]*?)\s*\|\s*(?P<msg>.*)$")
_SESSION_ID_RE = re.compile(r"session[_\s]+(\d+)", re.IGNORECASE)


def log_paths(include_archive: bool = True) -> list[Path]:
    """All activity logs in chronological order (oldest archive first)."""
    paths: list[Path] = []
    if include_archive and ARCHIVE_DIR.is_dir():
        paths.extend(sorted(ARCHIVE_DIR.glob("activity-*.log")))
    if CURRENT_LOG.is_file():
        paths.append(CURRENT_LOG)
    return paths


def _iter_raw_events(path: Path) -> Iterator[dict]:
    """Yield events from a single log file, joining multi-line payloads."""
    try:
        text = path.read_text(encoding="utf-8", errors="replace")
    except Exception:
        return

    current: Optional[dict] = None
    extra: list[str] = []

    for line in text.splitlines():
        m = _TIMESTAMP_RE.match(line.rstrip("\r"))
        if m:
            if current is not None:
                if extra:
                    current["message"] = (current["message"] + "\n" + "\n".join(extra)).strip()
                yield current
            current = {
                "time": m.group("time"),
                "type": m.group("type").strip(),
                "target": m.group("target").strip(),
                "message": m.group("msg").strip(),
                "log_path": str(path),
            }
            extra = []
        elif current is not None and line:
            extra.append(line)

    if current is not None:
        if extra:
            current["message"] = (current["message"] + "\n" + "\n".join(extra)).strip()
        yield current


def _infer_session_id(event: dict) -> Optional[int]:
    """Best-effort session id extraction from any event's target or message.

    `session_start` events carry the canonical id, but many automated
    events (briefing, pipeline_step, build, session_end) also embed it in
    the target field like `session_268` — and on stretches where no
    session_start was emitted those become the only signal we have.
    """
    for blob in (event.get("target", ""), event.get("message", "")):
        m = _SESSION_ID_RE.search(blob)
        if m:
            return int(m.group(1))
    return None


def iter_events(include_archive: bool = True,
                since_session: Optional[int] = None,
                event_types: Optional[Iterable[str]] = None,
                infer_from_all: bool = True) -> Iterator[dict]:
    """Yield structured events across all logs in chronological order.

    Each event is augmented with `session_id` (int | None) based on the
    most recent session boundary. When `infer_from_all` is True (default)
    the session id is also picked up from the target field of events like
    briefing/pipeline_step/build — this is necessary because
    `start-session.sh` historically did not emit an automatic
    `session_start` event, so sole reliance on that type loses ~45% of
    session boundaries.
    """
    allowed = set(event_types) if event_types else None
    current_session: Optional[int] = None
    open_sorrys: set[str] = set()
    try:
        import json
        sdb = PROJECT_ROOT / ".sorry-db"
        if sdb.is_file():
            for item in json.loads(sdb.read_text(encoding="utf-8")).get("sorrys", []):
                if item.get("status") != "done" and item.get("decl_name"):
                    open_sorrys.add(item["decl_name"])
    except Exception:
        pass

    for path in log_paths(include_archive):
        for event in _iter_raw_events(path):
            etype = event["type"]
            if etype == "session_start":
                inferred = _infer_session_id(event)
                if inferred is not None:
                    current_session = inferred
            elif infer_from_all:
                inferred = _infer_session_id(event)
                if inferred is not None and (current_session is None or inferred >= current_session):
                    current_session = inferred
            event["session_id"] = current_session
            if since_session is not None and (current_session is None or current_session < since_session):
                continue
            target = event.get("target", "")
            if etype == "proved" and target in open_sorrys:
                continue
            if etype == "figure" and target.startswith("celebration_") and target[len("celebration_"):] in open_sorrys:
                continue
            if allowed is not None and etype not in allowed:
                continue
            yield event


def iter_sessions(include_archive: bool = True,
                  since_session: Optional[int] = None) -> Iterator[dict]:
    """Yield one dict per session window (events grouped by session_start boundary).

    Sessions without a detected id are assigned id=None and emitted first.
    Later-log occurrences of the same session id are appended in order.
    """
    buckets: dict = {}  # id -> dict
    order: list = []  # id order of first appearance

    for event in iter_events(include_archive=include_archive, since_session=since_session):
        sid = event["session_id"]
        if sid not in buckets:
            buckets[sid] = {
                "id": sid,
                "events": [],
                "start_time": None,
                "end_time": None,
                "log_path": event["log_path"],
            }
            order.append(sid)
        bucket = buckets[sid]
        bucket["events"].append(event)
        if event["type"] == "session_start" and bucket["start_time"] is None:
            bucket["start_time"] = event["time"]
        if event["type"] == "session_end":
            bucket["end_time"] = event["time"]

    for sid in order:
        yield buckets[sid]


# CLI utility so `python3 scripts/activity_log.py --stats` can verify the
# reader without hand-rolling a test harness.
def _main() -> int:
    import argparse
    import json as _json

    ap = argparse.ArgumentParser(description="Activity log reader utility")
    ap.add_argument("--stats", action="store_true", help="Print event counts across logs")
    ap.add_argument("--sessions", action="store_true", help="Print one line per session")
    ap.add_argument("--json", action="store_true", help="Emit raw events as JSON lines")
    ap.add_argument("--type", action="append", default=[], help="Filter to these event types")
    ap.add_argument("--since-session", type=int, default=None)
    ap.add_argument("--no-archive", action="store_true", help="Only read current activity.log")
    args = ap.parse_args()

    include_archive = not args.no_archive
    event_types = args.type or None

    if args.stats:
        from collections import Counter
        type_counts = Counter()
        session_ids = set()
        ghost_ids = set()
        total = 0
        for e in iter_events(include_archive=include_archive,
                              since_session=args.since_session,
                              event_types=event_types):
            type_counts[e["type"]] += 1
            sid = e["session_id"]
            if sid is not None:
                if isinstance(sid, int) and 0 <= sid < 10000:
                    session_ids.add(sid)
                else:
                    ghost_ids.add(sid)
            total += 1
        print(f"Activity log reader — {len(log_paths(include_archive))} files")
        print(f"Total events: {total}")
        print(f"Distinct sessions: {len(session_ids)}"
              + (f" (min {min(session_ids)}, max {max(session_ids)})" if session_ids else ""))
        if ghost_ids:
            sample = sorted(ghost_ids)[:5]
            print(f"Ghost session ids (bug indicator): {len(ghost_ids)} -- sample: {sample}")
        for t, c in type_counts.most_common(20):
            print(f"  {t:24s} {c}")
        return 0

    if args.sessions:
        for s in iter_sessions(include_archive=include_archive, since_session=args.since_session):
            sid = s["id"] if s["id"] is not None else "--"
            print(f"session {sid!s:>4}  events={len(s['events']):4d}  start={s['start_time'] or '?'}  end={s['end_time'] or '?'}  log={Path(s['log_path']).name}")
        return 0

    if args.json:
        for e in iter_events(include_archive=include_archive,
                              since_session=args.since_session,
                              event_types=event_types):
            print(_json.dumps(e))
        return 0

    ap.print_help()
    return 0


if __name__ == "__main__":
    raise SystemExit(_main())
