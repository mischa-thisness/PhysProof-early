#!/usr/bin/env python3
"""
briefing-self-audit.py — Emit a "known blind spots" block for the bottom of the briefing.

Checks each upstream data source:
  - Freshness (age of the file vs. now)
  - JSON validity
  - Non-empty-ness
For journals: detects auto-stub pattern.
For activity.log: flags if last emit > 6h ago.
For heartbeats: flags if no heartbeat in last 5 sessions.

Output is terse; this is the "self-audit" ribbon at the end of the briefing.
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import os
import re
import sys
from pathlib import Path
from typing import List


def age_seconds(p: Path) -> int:
    try:
        return int(dt.datetime.now().timestamp() - p.stat().st_mtime)
    except Exception:
        return -1


def fmt_age(s: int) -> str:
    if s < 0:
        return "missing"
    if s < 60:
        return f"{s}s"
    if s < 3600:
        return f"{s // 60}m"
    if s < 86400:
        return f"{s // 3600}h"
    return f"{s // 86400}d"


def json_healthy(p: Path) -> bool:
    if not p.exists():
        return False
    try:
        d = json.loads(p.read_text(encoding="utf-8", errors="replace"))
        return bool(d)
    except Exception:
        return False


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--project-dir", default=".")
    args = ap.parse_args()
    pd = Path(args.project_dir)

    concerns: List[str] = []
    ok: List[str] = []

    sources = [
        (".sorry-db", 24 * 3600),
        (".strategy-index.json", 14 * 86400),
        (".axiom-dependency-matrix.json", 14 * 86400),
        (".axiom-stratification.json", 14 * 86400),
        (".priority-ranking.json", 7 * 86400),
        (".triage-report.json", 7 * 86400),
        (".sketch-db.json", 14 * 86400),
        (".proof-kind-summary.json", 7 * 86400),
        (".contagion-db", 7 * 86400),
        (".effort-summary.json", 7 * 86400),
        (".retrospective.json", 14 * 86400),
        (".emission-compliance.json", 3 * 86400),
        ("Claude.Nature.md", 30 * 86400),
        ("JOURNAL/activity.log", 2 * 3600),
    ]

    for rel, max_age in sources:
        p = pd / rel
        age = age_seconds(p)
        if age < 0:
            concerns.append(f"- **MISSING:** `{rel}` — never generated or deleted")
            continue
        if rel.endswith(".json") and not json_healthy(p):
            concerns.append(f"- **INVALID:** `{rel}` — present but not valid JSON or empty")
            continue
        if age > max_age:
            concerns.append(f"- **STALE:** `{rel}` — age {fmt_age(age)} (threshold {fmt_age(max_age)})")
        else:
            ok.append(f"`{rel}` ({fmt_age(age)})")

    # Heartbeat freshness — semantic check: does the latest heartbeat body reference
    # a session number within 5 of the latest journal?
    nature = pd / "Claude.Nature.md"
    if nature.exists():
        text = nature.read_text(encoding="utf-8", errors="replace")
        m = re.search(r"### Heartbeat (\d+).*?(?=### Heartbeat |\Z)", text, flags=re.DOTALL)
        if m:
            latest_hb = int(m.group(1))
            hb_body = m.group(0)
            sess_refs = [int(x) for x in re.findall(r"session[s]?\s+(\d+)", hb_body, re.I)]
            hb_latest_session = max(sess_refs) if sess_refs else 0
            # Fallback: parse the title line (first bolded line after the
            # heartbeat header) for "session N" when the body has drifted into
            # prose.  Title convention is `**YYYY-MM-DD ~ session N[, ...]...`
            # and has been stable since ~HB20.
            if hb_latest_session == 0:
                tm = re.search(
                    r"### Heartbeat \d+\s*\n\*\*[^~\n]*~\s*session[s]?\s+~?(\d+)",
                    hb_body,
                    re.I,
                )
                if tm:
                    hb_latest_session = int(tm.group(1))
            journals = sorted((pd / "JOURNAL").glob("session-*.md")) if (pd / "JOURNAL").exists() else []
            session_nums = [int(re.match(r"session-(\d+)\.md$", f.name).group(1))
                            for f in journals if re.match(r"session-(\d+)\.md$", f.name)]
            latest_session = max(session_nums) if session_nums else 0
            session_gap = latest_session - hb_latest_session
            if hb_latest_session > 0 and session_gap > 5:
                concerns.append(f"- **HEARTBEAT STALE:** latest heartbeat #{latest_hb} "
                                f"references session {hb_latest_session}, but latest journal is "
                                f"session {latest_session} ({session_gap} sessions ago)")
            elif hb_latest_session == 0:
                concerns.append(f"- **HEARTBEAT UNREADABLE:** latest heartbeat #{latest_hb} "
                                f"has no `session N` token in body or title — staleness "
                                f"watchdog disabled for this entry")

    # Recent auto-stub journal?
    jd = pd / "JOURNAL"
    if jd.exists():
        journals = [f for f in jd.glob("session-*.md") if re.match(r"session-(\d+)\.md$", f.name)]
        journals.sort(key=lambda f: int(re.match(r"session-(\d+)\.md$", f.name).group(1)))
        for f in journals[-3:]:
            try:
                if "Auto-generated: yes" in f.read_text(encoding="utf-8", errors="replace"):
                    concerns.append(f"- **AUTO-STUB:** `JOURNAL/{f.name}` — auto-generated, "
                                    f"not hand-written")
            except Exception:
                pass

    # ── Session 308 plausibility checks ──────────────────────────────
    # Policy consistency: permanent-by-design sorrys must NOT appear RED in
    # the effort audit. Before s308 the effort audit was flagging the
    # paper-§8 admissions as "KEEP TRYING" — a direct policy violation.
    effort_json = pd / ".effort-summary.json"
    if effort_json.exists():
        try:
            es = json.loads(effort_json.read_text(encoding="utf-8", errors="replace"))
            bad = [t for t in es.get("targets", [])
                   if t.get("class") == "permanent" and t.get("verdict") == "RED"]
            if bad:
                names = ", ".join(f"`{t['name']}`" for t in bad[:4])
                concerns.append(
                    f"- **POLICY VIOLATION:** effort audit has {len(bad)} permanent "
                    f"admission(s) flagged RED: {names}. Permanent-by-design sorrys "
                    f"MUST NOT appear in the under-invested list — regression in "
                    f"`scripts/_sorry_classify.py` or `scripts/effort-check.py`."
                )
        except Exception:
            pass

    # Stale-cache-not-used: if LLM narrative is failing consistently AND a fresh
    # cache exists, the briefing should be falling forward to the cache. Flag
    # if the stats file is missing or showing ≥ 3 consecutive failures.
    narrative_stats = pd / ".llm-narrative.stats.json"
    if narrative_stats.exists():
        try:
            st = json.loads(narrative_stats.read_text(encoding="utf-8", errors="replace"))
            fails = int(st.get("consecutive_failures", 0))
            if fails >= 3:
                cache_dir = pd / ".llm-narrative-cache"
                has_cache = cache_dir.exists() and any(cache_dir.glob("*.md"))
                if has_cache:
                    concerns.append(
                        f"- **LLM NARRATIVE DEGRADED:** {fails} consecutive `claude -p` "
                        f"failures; fresh cache present. Verify the briefing's narrative "
                        f"section shows the STALE-fallback banner; see "
                        f"`.llm-narrative.error.log`."
                    )
                else:
                    concerns.append(
                        f"- **LLM NARRATIVE DOWN:** {fails} consecutive failures AND no "
                        f"cache available. Briefing will render hard-fail fallback; "
                        f"investigate `.llm-narrative.error.log` before next session."
                    )
        except Exception:
            pass

    # Carryforward race: if extract-carryforward would run in the middle of a
    # journal write, it can return empty while journals DO contain directives.
    # Quick check: is the most recent journal file newer than the briefing?
    briefing = pd / ".session-briefing.md"
    if briefing.exists():
        jd_list = sorted((pd / "JOURNAL").glob("session-*.md")) if (pd / "JOURNAL").exists() else []
        if jd_list:
            latest_journal = max(jd_list, key=lambda p: p.stat().st_mtime)
            if latest_journal.stat().st_mtime > briefing.stat().st_mtime:
                concerns.append(
                    f"- **CARRYFORWARD RACE LIKELY:** `{latest_journal.name}` is newer than "
                    f"the briefing. Any carry-forward items added after compose-briefing.py "
                    f"ran will not appear in this briefing's `Strategic carry-forward` block."
                )

    # Regime sanity: regime-detect.py writes .regime.json as a side effect of
    # the composer. If it's missing AND .sorry-db exists, the detector didn't
    # run (or its side effect failed).
    regime_json = pd / ".regime.json"
    sorry_db = pd / ".sorry-db"
    if sorry_db.exists() and not regime_json.exists():
        concerns.append(
            "- **REGIME NOT DETECTED:** `.regime.json` missing but `.sorry-db` is "
            "present — `scripts/regime-detect.py` likely failed during compose. The "
            "autonomous loop's regime check (now informational under the s397 "
            "charter — loop continues on LAND via charter build queue) still uses "
            "this file; missing `.regime.json` triggers a regime_error fail-closed "
            "stop. Investigate before the next `resume`."
        )

    # Scanner availability check (presence of expected output keys in priority-ranking)
    pr = pd / ".priority-ranking.json"
    if pr.exists():
        try:
            d = json.loads(pr.read_text(encoding="utf-8", errors="replace"))
            if d.get("total_scored", 0) == 0:
                concerns.append("- **EMPTY:** `.priority-ranking.json` has zero scored targets — "
                                "ranking was run but produced no output")
        except Exception:
            pass

    # Build staleness
    stamp = pd / ".build-clean-stamp"
    if stamp.exists():
        a = age_seconds(stamp)
        if a > 6 * 3600:
            concerns.append(f"- **BUILD STAMP STALE:** `.build-clean-stamp` age {fmt_age(a)}")

    if not concerns:
        print("*No known blind spots — all upstream data sources are fresh and valid.*")
        print()
        return 0

    print(f"*{len(concerns)} known blind spot(s) in this briefing's inputs:*")
    print()
    for c in concerns:
        print(c)
    print()
    if ok:
        print(f"*Fresh sources ({len(ok)}):* " + ", ".join(ok))
    return 0


if __name__ == "__main__":
    sys.exit(main())
