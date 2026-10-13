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
import time
import subprocess
import sys
from pathlib import Path
from typing import List

# Canonical heartbeat-header regex shared via scripts/_heartbeat_re.py (s611)
# — tolerates the sub-agent form `### Heartbeat (sub-agent foo) 19` and
# double spaces, which the old ad-hoc copy here silently missed.
sys.path.insert(0, str(Path(__file__).resolve().parent))
from _heartbeat_re import HB_HEADER_RE, label as heartbeat_label  # noqa: E402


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
        return isinstance(d, (dict, list)) and bool(d)
    except Exception:
        return False


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--project-dir", default=".")
    ap.add_argument("--compose-started", type=float, default=time.time(),
                    help="Composer start epoch, for detecting mid-compose journal writes")
    args = ap.parse_args()
    main._compose_started = args.compose_started
    pd = Path(args.project_dir)

    concerns: List[str] = []
    ok: List[str] = []

    governance_failure = pd / ".governance-open-incomplete"
    if governance_failure.exists():
        try:
            detail = governance_failure.read_text(encoding="utf-8", errors="replace").strip()
        except OSError as exc:
            detail = f"marker unreadable: {exc}"
        concerns.append("- **GOVERNANCE START INCOMPLETE:** startup producer failure; "
                        f"governance inputs may be stale ({detail}). "
                        "Inspect `.state/cache/*-open.log` before relying on the capsule.")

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
        if (rel.endswith(".json") or rel in (".sorry-db", ".contagion-db")) and not json_healthy(p):
            concerns.append(f"- **INVALID:** `{rel}` — present but not valid JSON or empty")
            continue
        if age > max_age:
            concerns.append(f"- **STALE:** `{rel}` — age {fmt_age(age)} (threshold {fmt_age(max_age)})")
        else:
            ok.append(f"`{rel}` ({fmt_age(age)})")

    # Heartbeat freshness — semantic check: does the latest heartbeat body reference
    # a session number within 5 of the latest journal?
    # Heartbeat entries moved from Claude.Nature.md to heartbeats.md in s575
    # (the source of truth); keep the old path as a fallback for old layouts.
    nature = pd / "heartbeats.md"
    if not nature.exists():
        nature = pd / "Claude.Nature.md"
    if nature.exists():
        text = nature.read_text(encoding="utf-8", errors="replace")
        headers = list(HB_HEADER_RE.finditer(text))
        if headers:
            head = headers[0]  # entries are stored newest-first
            latest_hb = heartbeat_label(head)
            body_end = headers[1].start() if len(headers) > 1 else len(text)
            hb_body = text[head.start():body_end]
            sess_refs = [int(x) for x in re.findall(r"session[s]?\s+(\d+)", hb_body, re.I)]
            hb_latest_session = max(sess_refs) if sess_refs else 0
            # Fallback: parse the title line (first bolded line after the
            # heartbeat header) for "session N" when the body has drifted into
            # prose.  Title convention is `**YYYY-MM-DD ~ session N[, ...]...`
            # and has been stable since ~HB20.
            if hb_latest_session == 0:
                after_header = text[head.end():body_end].lstrip("\n")
                tm = re.search(
                    r"^\*\*[^~\n]*~\s*session[s]?\s+~?(\d+)",
                    after_header,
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
            except Exception as e:
                concerns.append(f"- **CHECK ERRORED:** auto-stub probe on "
                                f"`JOURNAL/{f.name}` — {e}")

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
        except Exception as e:
            concerns.append(f"- **CHECK ERRORED:** effort policy-violation probe "
                            f"(`.effort-summary.json`) — {e}")

    # Stale-cache-not-used: if LLM narrative is failing consistently AND a fresh
    # cache exists, the briefing should be falling forward to the cache. Flag
    # if the stats file is missing or showing ≥ 3 consecutive failures, BUT
    # only when the failures are recent — since s403 the helper short-circuits
    # in nested Claude Code sessions without recording an attempt, so a
    # `last_attempt_at` more than a week old means we're in nested-skip mode
    # and the historical counter is no longer load-bearing.
    narrative_stats = pd / ".llm-narrative.stats.json"
    if narrative_stats.exists():
        try:
            st = json.loads(narrative_stats.read_text(encoding="utf-8", errors="replace"))
            fails = int(st.get("consecutive_failures", 0))
            last_attempt = st.get("last_attempt_at", "")
            stats_recent = True
            try:
                last_dt = dt.datetime.strptime(last_attempt[:19], "%Y-%m-%d %H:%M:%S")
                stats_recent = (dt.datetime.now() - last_dt).total_seconds() < 7 * 86400
            except (ValueError, TypeError):
                # Unparseable last_attempt → treat as recent so we don't
                # accidentally suppress real degradation.
                stats_recent = True
            if fails >= 3 and stats_recent:
                cache_dir = pd / ".llm-narrative-cache"
                has_cache = cache_dir.exists() and any(cache_dir.glob("*.md"))
                if has_cache:
                    concerns.append(
                        f"- **LLM NARRATIVE DEGRADED:** {fails} consecutive `claude -p` "
                        f"failures (last attempt {last_attempt}); fresh cache present. "
                        f"Verify the briefing's narrative section shows the STALE-fallback "
                        f"banner; see `.llm-narrative.error.log`."
                    )
                else:
                    concerns.append(
                        f"- **LLM NARRATIVE DOWN:** {fails} consecutive failures (last "
                        f"attempt {last_attempt}) AND no cache available. Briefing will "
                        f"render hard-fail fallback; investigate `.llm-narrative.error.log` "
                        f"before next session."
                    )
        except Exception as e:
            concerns.append(f"- **CHECK ERRORED:** LLM-narrative degradation probe "
                            f"(`.llm-narrative.stats.json`) — {e}")

    # Carryforward race: if extract-carryforward would run in the middle of a
    # journal write, it can return empty while journals DO contain directives.
    # s711 fix: the old check compared journal mtime against the PREVIOUS
    # session's briefing mtime, so it fired as a false positive at every
    # normal cold start (the close-out journal is always newer than the prior
    # start's briefing) and missed the real race. The actual race window is a
    # journal modified AFTER this compose began — compare against this
    # process's own start time.
    compose_started = getattr(main, "_compose_started", None) or time.time()
    jd_list = sorted((pd / "JOURNAL").glob("session-*.md")) if (pd / "JOURNAL").exists() else []
    if jd_list:
        latest_journal = max(jd_list, key=lambda p: p.stat().st_mtime)
        if latest_journal.stat().st_mtime > compose_started:
            concerns.append(
                f"- **CARRYFORWARD RACE LIKELY:** `{latest_journal.name}` was modified "
                f"AFTER this compose began. Carry-forward items added mid-compose will "
                f"not appear in this briefing's `Strategic carry-forward` block."
            )

    # s711: previous session start died half-finished? start-session.sh leaves
    # an ERR-trap sentinel that only a COMPLETED run clears. If present now,
    # the prior `make session` aborted after the briefing was written — metric
    # daemons and stats emission likely never ran.
    incomplete = pd / ".session-start-incomplete"
    if incomplete.exists():
        try:
            detail = incomplete.read_text(encoding="utf-8").strip()
        except Exception:
            detail = "(unreadable)"
        concerns.append(
            f"- **SESSION START INCOMPLETE:** a previous `make session` aborted "
            f"mid-run ({detail}). Daemons/stats from that run are suspect — run "
            f"`bash scripts/start-daemons.sh` and check `make daemons-status`."
        )

    # s711: new-detector advisory surfaces — name-claim highs are near-certain
    # compiled-false-identifier frauds (m87 class); degenerate-witness CRITICALs
    # are registry-refused escapes taken by a done decl. Both deserve the
    # blind-spots ribbon, not just a JSON file nobody opens.
    try:
        nc = pd / ".name-claim-report.json"
        if nc.exists():
            rep = json.loads(nc.read_text(encoding="utf-8"))
            findings = rep.get("findings", [])
            highs = [f for f in findings if f.get("severity") == "high"]
            if highs:
                names = ", ".join(f"`{f.get('decl_name', '?')}`" for f in highs[:5])
                concerns.append(
                    f"- **NAME-CLAIM HIGH:** {len(highs)} identifier(s) whose interval "
                    f"arithmetic refutes their consistency-claiming name (m87 class): {names}. "
                    f"Near-certain compiled false identifiers — triage before proof work."
                )
        dw = pd / ".degenerate-witness-report.json"
        if dw.exists():
            rep = json.loads(dw.read_text(encoding="utf-8"))
            crits = [f for f in rep.get("mode_b_findings", [])
                     if f.get("severity") == "critical"]
            viols = rep.get("registry_violations", [])
            if crits:
                names = ", ".join(f"`{f.get('name', '?')}`" for f in crits[:5])
                concerns.append(
                    f"- **REFUSED ESCAPE TAKEN:** {len(crits)} done declaration(s) closed "
                    f"via a registry-refused degenerate witness: {names}. This is the "
                    f"author-refused escape being taken — reopen or justify."
                )
            if viols:
                concerns.append(
                    f"- **REFUSED-ESCAPE REGISTRY DRIFT:** {len(viols)} registry "
                    f"binding violation(s) — see .degenerate-witness-report.json."
                )
    except Exception as e:
        concerns.append(f"- **CHECK ERRORED:** s711 detector-surface probe — {e}")

    # s711: build report superseded? If the briefing reports build errors but
    # every failing file has been committed/modified since the build ran, the
    # report likely describes a superseded tree (the s711 stale-error incident:
    # 6 errors whose line numbers matched a pre-commit draft).
    try:
        blog = pd / ".last-build-output"
        berr = pd / ".last-build-errors"
        src = berr if berr.exists() else blog
        if src.exists():
            btime = src.stat().st_mtime
            failing = set(re.findall(r"(PhysProof/[^:\s]+\.lean)", src.read_text(encoding="utf-8", errors="replace")))
            superseded = [f for f in failing
                          if (pd / f).exists() and (pd / f).stat().st_mtime > btime]
            if superseded and berr.exists():
                concerns.append(
                    f"- **BUILD REPORT POSSIBLY SUPERSEDED:** {len(superseded)} failing "
                    f"file(s) changed after the build ran ({', '.join(sorted(superseded)[:3])}"
                    f"{'…' if len(superseded) > 3 else ''}). Re-run `bash scripts/lake-build.sh` "
                    f"before treating the Build-status section as current."
                )
    except Exception as e:
        concerns.append(f"- **CHECK ERRORED:** build-report supersession probe — {e}")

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
        except Exception as e:
            concerns.append(f"- **CHECK ERRORED:** priority-ranking emptiness probe "
                            f"(`.priority-ranking.json`) — {e}")

    # Build staleness
    stamp = pd / ".build-clean-stamp"
    if stamp.exists():
        a = age_seconds(stamp)
        if a > 6 * 3600:
            concerns.append(f"- **BUILD STAMP STALE:** `.build-clean-stamp` age {fmt_age(a)}")

    # Doc-drift check (added in s403 audit): keep `docs/BRIEFING-SYSTEM.md` in
    # sync with `scripts/compose-briefing.py`. Counts the actual `*_blocks.append(`
    # calls in the composer and compares against the section count documented in
    # the doc; also extracts section titles from both and reports any in code-but-
    # not-doc or doc-but-not-code. Catches the class of drift that the s403 audit
    # exposed: doc said 45 sections, composer had 50; cross-session window doc
    # said 40/12, code used 80/20.
    composer = pd / "scripts" / "compose-briefing.py"
    doc = pd / "docs" / "BRIEFING-SYSTEM.md"
    if composer.exists() and doc.exists():
        try:
            code = composer.read_text(encoding="utf-8", errors="replace")
            doc_text = doc.read_text(encoding="utf-8", errors="replace")
            # Section drift is now AUTHORITATIVE via the manifest (WS-5, s576):
            # `sync-briefing-doc.py --check` AST-walks compose() and compares the
            # ordered (tier, title) list to `.briefing-section-manifest.json`.
            # One robust check replaces the old count + title regexes, which
            # mis-handled line-wrapped / f-string appends and fudged "up to 3"
            # drifts. Resync with `--write` (one command, no hand-editing).
            try:
                r = subprocess.run(
                    ["python3", str(pd / "scripts" / "sync-briefing-doc.py"), "--check"],
                    cwd=str(pd), capture_output=True, text=True, timeout=20, check=False,
                )
                if r.returncode != 0:
                    head = (r.stdout or r.stderr or "briefing section manifest drift").strip()
                    head = head.splitlines()[0] if head else "briefing section manifest drift"
                    concerns.append(
                        f"- **SECTION DRIFT:** {head.lstrip('⚠ ').strip()} "
                        f"Run `python3 scripts/sync-briefing-doc.py --write` to resync the "
                        f"manifest + doc count, then refresh the prose in "
                        f"`docs/BRIEFING-SYSTEM.md`."
                    )
            except Exception as e:
                concerns.append(f"- **CHECK ERRORED:** section-drift probe "
                                f"(`sync-briefing-doc.py --check`) — {e}")

            # Window-size drift: spot-check the cross-session digest window.
            cs_code = re.search(
                r'cross-session-digest\.py.*?--last-sessions",\s*"(\d+)".*?--top",\s*"(\d+)"',
                code,
                flags=re.DOTALL,
            )
            cs_doc = re.search(
                r"cross-session digest.*?last\s+(\d+)\s+sessions.*?top\s+(\d+)",
                doc_text,
                flags=re.IGNORECASE,
            )
            if cs_code and cs_doc:
                if cs_code.groups() != cs_doc.groups():
                    concerns.append(
                        f"- **DOC DRIFT — cross-session window:** code uses "
                        f"`--last-sessions {cs_code.group(1)} --top {cs_code.group(2)}`; "
                        f"doc says `last {cs_doc.group(1)} sessions, top {cs_doc.group(2)}`. "
                        f"Update BRIEFING-SYSTEM.md."
                    )
        except Exception as e:
            concerns.append(f"- **CHECK ERRORED:** doc-drift probe "
                            f"(compose-briefing.py vs BRIEFING-SYSTEM.md) — {e}")

    if not concerns:
        print("*No known blind spots among the checked inputs. File ages are local "
              "mtime observations, not source-bound freshness or build verification.*")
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
