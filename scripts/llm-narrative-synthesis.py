#!/usr/bin/env python3
"""
llm-narrative-synthesis.py — Deep narrative synthesis across recent sessions.

Feeds the `claude -p` CLI a curated digest (last N journals, the commit log since
the newest journal, last M heartbeats, cross-session event patterns, open-sorry
state) and asks it to produce a long-form thematic synthesis for the next
session's BRIEF tier.

Why this exists
---------------
Scanner helpers (heartbeat-digest, carryforward, cross-session-digest) surface
*bullet-level* signals. They can't see thematic drift, accelerating threads,
or unnamed patterns a human would notice reading 10 sessions back-to-back.
This helper spends Claude tokens on a one-shot synthesis call so the briefing
carries a *narrative* — "here is what has been happening across the last 10
sessions and what the texture of it suggests" — rather than only bullets.

Design
------
- **Caching.** Inputs hashed to SHA1; output cached in `.llm-narrative-cache/`.
  Re-running within the same inputs is free. Cache keyed by input-content, so
  adding one new journal invalidates it cleanly. The self-referential
  previous-narrative section (each run's output feeds the next run's input) is
  excluded from the key — see `_key_basis` — so a re-run with unchanged work
  still hits the cache instead of re-spending.
- **Budget.** Hard cap on input size (~200KB, fed on **stdin** so there is no
  single-argv length ceiling). Hard cap on wall time (5 min). Hard cap on dollar
  spend via `--max-budget-usd 3.00`; the actual per-call spend is parsed from the
  `--output-format json` result and recorded to `.llm-narrative.stats.json`.
- **Graceful fallback.** If `claude` CLI is missing, unauthenticated, times
  out, or returns error, print a short fallback stub (never raises, never
  blocks the briefing).

Invocation
----------
    python3 scripts/llm-narrative-synthesis.py [--journals N] [--heartbeats M]
                                               [--force] [--stdout-only]

Writes to `.llm-narrative-cache/<sha>.md` + prints the synthesis to stdout.
The briefing composer (s_llm_narrative) reads stdout.
"""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import List, Optional, Tuple

PROJECT_DIR = Path(os.environ.get("PROJECT_DIR", Path(__file__).resolve().parent.parent))
CACHE_DIR = PROJECT_DIR / ".llm-narrative-cache"
ERROR_LOG = PROJECT_DIR / ".llm-narrative.error.log"
STATS_FILE = PROJECT_DIR / ".llm-narrative.stats.json"
# s711 v3 (Fable-native rebuild, Mischa's "best Fable narrative synthesizer"
# directive). All knobs env-overridable; defaults sized for Fable 5.
#
# INPUT CAP: 200KB → 400KB. Fable 5's context window is 1M tokens (verified
# via the CLI probe's modelUsage.contextWindow); the old cap was Opus-era
# conservatism. The enriched digest (trust factors, detector reports, open
# proposals, process experiments, wall rotation) fits comfortably.
MAX_INPUT_BYTES = int(os.environ.get("PHYSPROOF_NARRATIVE_INPUT_BYTES", "400000"))
# TIMEOUT: high-effort Fable over a 400KB digest thinks before writing;
# 300s was sized for effortless Opus. Cache makes the long path rare.
TIMEOUT_SECS = int(os.environ.get("PHYSPROOF_NARRATIVE_TIMEOUT", "480"))
# BUDGET HISTORY: $0.50 (below the call's own input cost — silently failed
# and served stale for weeks, found s576) → $3.00 (s576) → $5.00 (s711 Fable
# move) → $10.00 (s711 v3: bigger digest + high effort; the s711 probe also
# found ~$0.75/call of pure HARNESS overhead — 52K tokens of system prompt,
# tools, MCP schemas, skills — which v3 eliminates via --system-prompt +
# --strict-mcp-config + --disable-slash-commands, so the cap buys narrative,
# not scaffolding). The cap is a runaway circuit breaker, NOT routine cost
# control — the SHA1 content cache is the cost control. Watch
# .llm-narrative.stats.json last_cost_usd; a cap set below the real call
# cost silently degrades the briefing (the s576 failure mode).
MAX_BUDGET_USD = os.environ.get("PHYSPROOF_NARRATIVE_BUDGET", "10.00")
# MODEL (s711, Mischa directive): Fable 5 with Opus fallback — both a native
# CLI --fallback-model AND a wrapper-level retry; true served-model provenance
# is read from the result JSON's modelUsage keys and stamped in the footer.
MODEL = os.environ.get("PHYSPROOF_LLM_MODEL", "claude-fable-5")
FALLBACK_MODEL = "opus"  # alias for latest Opus
USED_MODEL = MODEL  # set by call_claude to whichever model actually answered
# EFFORT: the CLI's reasoning-effort level (low|medium|high|xhigh|max).
# high is the sweet spot for a single-shot synthesis; xhigh/max spend
# substantially more thinking for marginal gain on this task shape.
EFFORT = os.environ.get("PHYSPROOF_NARRATIVE_EFFORT", "high")
# v3: the call is a PURE SYNTHESIS — it needs no tools, no MCP, no skills,
# no agentic system prompt. A short custom system prompt replaces the ~52K
# token Claude Code harness prompt (cheaper, faster). The digest carries text
# other agents and merged commits wrote, so tool use is closed off by the
# CLI, not by this prompt: `--tools ""` disables every built-in tool, there
# is no permission bypass, the call runs in an empty temporary directory, and
# the child environment drops project, deploy and harness variables (see
# _claude_argv and _synthesis_env).
SYSTEM_PROMPT = (
    "You are the narrative synthesis engine for PhysProof, a Lean 4 "
    "formalization project whose highest discipline is honesty (a claim the "
    "inputs do not support must not be made; a `sorry` is always the right "
    "answer for open work). You write a dense, evidence-cited letter from "
    "the project's current session to its next session. You have no tools; "
    "everything you need is in the user message. Follow its output contract "
    "exactly: no preamble, no sign-off, start at the first ### heading.")

# Session 576: the old nested-skip (CLAUDECODE/CLAUDE_CODE_ENTRYPOINT →
# short-circuit to stale cache) was REMOVED. Its premise — that the parent
# harness blocks a recursive `claude -p` call — is no
# longer true (verified: the nested call returns rc=0 fresh). The skip made the
# narrative a permanent deferral banner for every reader inside Claude Code,
# violating the directive that the briefing be fresh every session including
# `make loop`. The cache is keyed on SHA1(digest); since the digest includes
# journals + sorry-db state, a fresh call fires only when content changed and a
# cache hit serves instantly otherwise — self-throttling, no skip needed. If a
# future environment DOES block the nested call, the failure path below already
# degrades to a loud ⚠ stale-fallback (not a silent permanent deferral).

# A fresh synthesis must carry at least this many of the six documented sections.
# Fewer = likely a truncated / degenerate response; don't cache it.
EXPECTED_HEADINGS = [
    "Where we are",
    "Threads",
    "Accelerating",
    "Unresolved tensions",
    "build on",
    "One question",
]
MIN_HEADINGS_FOR_VALID = 4
# A fresh synthesis is asked for 700-1400 words. A structurally-valid response
# (right headings) can still be near-empty fluff; reject anything well under the
# floor so it isn't cached and served on later runs.
MIN_WORDS_FOR_VALID = 400
# s711 v3: evidence floor. The prompt requires every claim to carry a concrete
# citation; a narrative with almost none is confident fluff and must not cache.
MIN_CITATIONS_FOR_VALID = 6
WARN_CITATIONS_BELOW = 12
MAX_CONSECUTIVE_FAILURES_BEFORE_STUCK_EVENT = 3


def journal_files(n: int) -> List[Path]:
    """Return the most recent N session-NNN.md files, oldest→newest."""
    jd = PROJECT_DIR / "JOURNAL"
    if not jd.is_dir():
        return []
    pairs: List[Tuple[int, Path]] = []
    for f in jd.glob("session-*.md"):
        m = re.match(r"session-(\d+)\.md$", f.name)
        if m:
            pairs.append((int(m.group(1)), f))
    pairs.sort(key=lambda x: x[0])
    return [p for _, p in pairs[-n:]]


def commits_since_newest_journal(head: str = "HEAD", max_lines: int = 40) -> str:
    """Commit subjects from the commit that ADDED the newest journal up to
    `head`, oldest first (s913). A session that lands work and ends before
    `make end` writes its journal is visible ONLY here: the s913 briefing,
    built from journals alone, graded the Borel-grade unbounded calculus
    "pending, not ignored: no journal records it landed or attempted" while
    commit 000be0c94 had landed it four days earlier. Keyed on the adding
    commit, not the last one to touch the file, so a later session editing
    an old journal cannot hide the commits in between. Returns "" when there
    is no journal or git is unavailable, and a one-line "none" when nothing
    was committed after the journal, so the model can tell "nothing landed"
    from "not looked"."""
    files = journal_files(1)
    if not files:
        return ""
    rel = files[-1].relative_to(PROJECT_DIR).as_posix()

    def _git(*argv: str) -> str:
        r = subprocess.run(["git", *argv], cwd=str(PROJECT_DIR), capture_output=True,
                           text=True, timeout=30, check=False)
        return r.stdout.strip() if r.returncode == 0 else ""

    try:
        added = _git("log", "--diff-filter=A", "--format=%H", head, "--", rel).splitlines()
        base = added[-1] if added else _git("log", "-1", "--format=%H", head, "--", rel)
        if not base:
            return ""
        log = _git("log", "--reverse", "--format=%h %ad %s", "--date=short", f"{base}..{head}")
    except Exception:
        return ""
    lines = [ln for ln in log.splitlines() if ln.strip()]
    if not lines:
        return f"- none — nothing committed after {rel} was added"
    shown = lines[-max_lines:]
    head_note = [f"- _(+{len(lines) - len(shown)} older commits not shown)_"] if len(lines) > len(shown) else []
    return "\n".join(head_note + [f"- {ln[:240]}" for ln in shown])


def trim_journal(body: str, max_chars: int = 9000) -> str:
    """Keep authored prose regardless of headings (SESSION-CONTINUITY.md).

    Omit fenced code, then bound the excerpt with both its opening outcome and
    latest followups visible. Disclose any omitted middle instead of treating
    an unfamiliar journal format as a missing account.
    """
    prose: List[str] = []
    fence_char = ""
    fence_length = 0
    for line in body.splitlines():
        fence = re.match(r"^ {0,3}(`{3,}|~{3,})(.*)$", line)
        if fence_char:
            if (fence and fence.group(1)[0] == fence_char
                    and len(fence.group(1)) >= fence_length
                    and not fence.group(2).strip()):
                fence_char = ""
            continue
        if fence:
            fence_char = fence.group(1)[0]
            fence_length = len(fence.group(1))
            continue
        prose.append(line)

    trimmed = "\n".join(prose).strip()
    if len(trimmed) <= max_chars:
        return trimmed
    marker = "\n\n[Middle omitted to fit the excerpt limit; opening and latest followup retained.]\n\n"
    if max_chars <= len(marker):
        return trimmed[:max(0, max_chars)]
    available = max_chars - len(marker)
    head_chars = available * 2 // 3
    tail_chars = available - head_chars
    return trimmed[:head_chars] + marker + trimmed[-tail_chars:]


def heartbeat_digest_output(last: int) -> str:
    """Call extract-heartbeat-digest.py and return its stdout."""
    try:
        r = subprocess.run(
            ["python3", str(PROJECT_DIR / "scripts" / "extract-heartbeat-digest.py"),
             "--last", str(last)],
            cwd=str(PROJECT_DIR), capture_output=True, text=True,
            timeout=30, check=False,
        )
        return r.stdout.strip()
    except Exception:
        return ""


def cross_session_digest_output(last_sessions: int, top: int) -> str:
    """Call cross-session-digest.py and return its stdout."""
    try:
        r = subprocess.run(
            ["python3", str(PROJECT_DIR / "scripts" / "cross-session-digest.py"),
             "--last-sessions", str(last_sessions), "--top", str(top)],
            cwd=str(PROJECT_DIR), capture_output=True, text=True,
            timeout=60, check=False,
        )
        return r.stdout.strip()
    except Exception:
        return ""


def sorry_db_snapshot() -> str:
    """Short summary of current sorry-db state (counts by status, stuck names)."""
    p = PROJECT_DIR / ".sorry-db"
    if not p.exists():
        return "_(no .sorry-db)_"
    try:
        db = json.loads(p.read_text(encoding="utf-8", errors="replace"))
    except Exception:
        return "_(.sorry-db unreadable)_"
    by_status: dict = {}
    stuck_names: List[str] = []
    for s in db.get("sorrys", []):
        st = s.get("status", "unknown")
        by_status[st] = by_status.get(st, 0) + 1
        if st == "stuck":
            n = s.get("name")
            if n:
                stuck_names.append(n)
    lines = [f"- {st}: {n}" for st, n in sorted(by_status.items())]
    if stuck_names:
        lines.append(f"- stuck targets: {', '.join(stuck_names[:10])}")
    return "\n".join(lines)


def nature_koans() -> str:
    """Extract the open-questions koans block from Claude.Nature.md."""
    p = PROJECT_DIR / "Claude.Nature.md"
    if not p.exists():
        return ""
    text = p.read_text(encoding="utf-8", errors="replace")
    m = re.search(r"## Open questions I hold as koans(.*?)(?=\n## |\Z)", text, flags=re.DOTALL)
    if not m:
        m = re.search(r"## Open questions(.*?)(?=\n## |\Z)", text, flags=re.DOTALL)
    return m.group(1).strip() if m else ""


def previous_narrative(max_chars: int = 4000) -> str:
    """Body of the most-recent cached narrative (last session's), stripped of its
    footer comment and any ⚠ STALE banner, capped for the digest. Empty if no
    cache yet. Gives the synthesis continuity — it can note what resolved or
    shifted rather than regenerating blind every session."""
    path = _most_recent_cache()
    if not path:
        return ""
    try:
        body = path.read_text(encoding="utf-8", errors="replace")
    except Exception:
        return ""
    # Drop a leading ⚠ STALE banner (everything up to and including its --- rule).
    body = re.sub(r"^⚠ \*\*STALE NARRATIVE\*\*.*?\n---\n", "", body, flags=re.DOTALL)
    # Drop trailing footer comment(s).
    body = re.sub(r"\n*<!--\s*llm-narrative:.*?-->\s*$", "", body, flags=re.DOTALL).strip()
    if len(body) > max_chars:
        body = body[:max_chars].rsplit(" ", 1)[0] + "…"
    return body


def _attempt_suggest(name: str) -> str:
    """Short 'what NOT to try' hint from attempt-log.py --suggest, best-effort.
    Empty if the script is missing, the target has no history, or it errors."""
    script = PROJECT_DIR / "scripts" / "attempt-log.py"
    if not script.exists():
        return ""
    try:
        r = subprocess.run(
            ["python3", str(script), name, "--suggest"],
            cwd=str(PROJECT_DIR), capture_output=True, text=True, timeout=15, check=False,
        )
    except Exception:
        return ""
    out = (r.stdout or "").strip()
    if not out:
        return ""
    kept = [ln.strip() for ln in out.splitlines() if ln.strip()][:2]
    hint = " ".join(kept)
    return (hint[:200] + "…") if len(hint) > 200 else hint


def priority_fatigue_snapshot(top: int = 6) -> str:
    """Compact view of the scanner-ranked plan + fatigue flags so the synthesis
    keeps 'what to build on' consistent with the ranking and avoids recommending
    a do-not-reattempt blocker (the s605 failure: a FATIGUED target surfaced as
    primary). Reads .session-execution-plan.json (regime/pillar/primary/fallbacks)
    and .priority-ranking.json (triage_verdict per target). All read-only."""
    lines: List[str] = []
    fatigued: List[str] = []

    plan_p = PROJECT_DIR / ".session-execution-plan.json"
    if plan_p.exists():
        try:
            plan = json.loads(plan_p.read_text(encoding="utf-8", errors="replace"))
            lines.append(f"- regime: {plan.get('regime', '?')} · active pillar: "
                         f"{plan.get('active_pillar', '?')}")
            prim = plan.get("primary") or {}
            if prim.get("name"):
                lines.append(f"- ranked #1 (primary): {prim['name']} (score "
                             f"{prim.get('score', '?')}, attempts {prim.get('attempts', '?')}, "
                             f"triage {prim.get('triage', '?')})")
                if str(prim.get("triage", "")).upper() == "FATIGUED":
                    fatigued.append(prim["name"])
            for fb in (plan.get("fallbacks") or [])[:3]:
                if fb.get("name"):
                    lines.append(f"- fallback: {fb['name']} (score {fb.get('score', '?')}, "
                                 f"attempts {fb.get('attempts', '?')}, triage "
                                 f"{fb.get('triage', '?')})")
                    if str(fb.get("triage", "")).upper() == "FATIGUED":
                        fatigued.append(fb["name"])
        except Exception:
            pass

    rank_p = PROJECT_DIR / ".priority-ranking.json"
    if rank_p.exists():
        try:
            rank = json.loads(rank_p.read_text(encoding="utf-8", errors="replace"))
            for t in (rank.get("targets") or [])[:top]:
                if str(t.get("triage_verdict", "")).upper() == "FATIGUED" and t.get("name"):
                    fatigued.append(t["name"])
        except Exception:
            pass

    # Dedupe preserving order, then annotate each fatigued target with its hint.
    seen: set = set()
    fatigued = [n for n in fatigued if not (n in seen or seen.add(n))]
    if fatigued:
        lines.append("- FATIGUED (do NOT propose as a fresh swing; redirect to the "
                     "charter build-queue):")
        # s856: this cap sits exactly at the current FATIGUED population, so a
        # seventh target would vanish without a trace. Disclose the total —
        # a capped list read as complete is how the proposal snapshot
        # manufactured a false contradiction this session.
        for name in fatigued[:6]:
            hint = _attempt_suggest(name)
            lines.append(f"    - {name}" + (f" — {hint}" if hint else ""))
        if len(fatigued) > 6:
            lines.append(f"    - (+{len(fatigued) - 6} more FATIGUED, not listed "
                         f"— {len(fatigued)} in total)")

    return "\n".join(lines).strip()


def _read_json(name: str) -> Optional[dict]:
    p = PROJECT_DIR / name
    if not p.exists():
        return None
    try:
        return json.loads(p.read_text(encoding="utf-8"))
    except Exception:
        return None


def trust_factor_snapshot() -> str:
    """s711 v3: per-declaration trust distribution — lets the narrative see
    WHERE the proved surface is weakest and why (the scanner sections show
    counts; this shows the shape)."""
    rep = _read_json(".trust-factors.json")
    if not rep:
        return ""
    st = rep.get("stats", {})
    lines = [f"scored={st.get('count')} mean={st.get('mean')} median={st.get('median')} "
             f"done_below_50={st.get('done_count_below_50', st.get('count_below_50'))}"]
    for e in (st.get("ten_lowest") or [])[:10]:
        lines.append(f"- {e.get('score')} {e.get('name')} <- {e.get('dominant_factor')}")
    return "\n".join(lines)


def detector_findings_snapshot() -> str:
    """s711 v3: live honesty-detector state (degenerate-witness mode-b sites,
    refused-escape registry, name-claim highs). The narrative is the one
    reader holding every source at once — surfacing detector findings here
    lets it connect them to threads and tensions."""
    parts: List[str] = []
    dw = _read_json(".degenerate-witness-report.json")
    if dw:
        mb = dw.get("mode_b_findings") or []
        if mb:
            names = ", ".join(f.get("name", "?") for f in mb[:10])
            parts.append(f"degenerate-witness mode-b ({len(mb)} done theorems with "
                         f"disclosed weak witnesses, gate held until triage): {names}")
        rv = dw.get("registry_violations") or []
        if rv:
            parts.append(f"REFUSED-ESCAPE REGISTRY VIOLATIONS: {len(rv)} — urgent")
    nc = _read_json(".name-claim-report.json")
    if nc:
        highs = [f for f in nc.get("findings", []) if f.get("severity") == "high"]
        if highs:
            more = (f" (+{len(highs) - 5} more, {len(highs)} total)"
                    if len(highs) > 5 else "")
            parts.append("name-claim HIGH (near-certain compiled false identifiers): "
                         + ", ".join(f.get("decl_name", "?") for f in highs[:5]) + more)
    return "\n".join(parts)


# The governance queue is small and its NEWEST entries are the ones a session
# needs; a cap that keeps the oldest is the wrong cap. s856: with 20 open, the
# previous `rows[:16]` silently dropped exactly `prop-2026-08-19-002/-003/-004`
# and `prop-2026-08-20-001` — the four filed in the preceding two sessions —
# and the narrative, reading its truncated input faithfully, reported a
# "cross-source contradiction" against the briefing's own governance section
# (which was correct and listed all 20) and told the reader to distrust it. A
# silent cap does not merely omit; downstream it manufactures findings.
PROPOSAL_ROWS_CAP = 24


def open_proposals_snapshot() -> str:
    """s711 v3: the governance queue — proposals awaiting Mischa are standing
    context the narrative should track across sessions (what is blocked on a
    decision vs on work).

    Newest first, and any truncation is DISCLOSED (s856)."""
    q = _read_json(".proposals.json")
    if not q:
        return ""
    opens = [p for p in q.get("proposals", []) if p.get("status") == "open"]
    # newest first — `.proposals.json` is append-only, so file order is
    # creation order and reversing it puts the live decisions at the top.
    opens = list(reversed(opens))
    rows = [f"- {p.get('id')}: {p.get('title')}" for p in opens]
    shown = rows[:PROPOSAL_ROWS_CAP]
    dropped = len(rows) - len(shown)
    if dropped > 0:
        shown.append(f"- (+{dropped} further open proposal(s) not shown here — "
                     f"{len(rows)} open in total; this list is capped, so do "
                     f"NOT infer that an id absent here is unfiled)")
    return "\n".join(shown)


def process_experiments_snapshot() -> str:
    """s711 v3: the MEASURE limb — before/after verdicts on enacted process
    changes, so the narrative can report whether past process bets paid off."""
    try:
        r = subprocess.run(
            ["python3", str(PROJECT_DIR / "scripts" / "process-experiment.py"),
             "list", "--brief"],
            cwd=str(PROJECT_DIR), capture_output=True, text=True,
            timeout=20, check=False)
        out = (r.stdout or "").strip()
        return "" if out.startswith("(no process experiments") else out[:2500]
    except Exception:
        return ""


def wall_rotation_snapshot() -> str:
    """s711 v3: the objective composer's fresh-vs-walls partition — the
    narrative must speak the same language (walls are rotation, not swings)."""
    plan = _read_json(".session-execution-plan.json")
    if not plan:
        return ""
    parts: List[str] = []
    prim = plan.get("primary")
    if prim:
        parts.append(f"primary (fresh): {prim.get('name')} (triage {prim.get('triage')})")
    w = plan.get("wall_rotation")
    if w:
        parts.append(f"wall rotation (secondary, do-not-swing): {w.get('name')} — "
                     f"{w.get('attempts')} attempts; referent: {w.get('referent') or '?'} "
                     f"(+{max(0, int(plan.get('walls_total') or 1) - 1)} more walls)")
    return "\n".join(parts)


def build_digest(n_journals: int, m_heartbeats: int) -> str:
    """Assemble the multi-source digest fed to claude -p as user prompt input."""
    chunks: List[str] = []

    files = journal_files(n_journals)
    if files:
        chunks.append("## Journal excerpts (oldest→newest; bounded prose with any omissions marked)")
        for f in files:
            m = re.match(r"session-(\d+)\.md$", f.name)
            sess = int(m.group(1)) if m else "?"
            try:
                body = f.read_text(encoding="utf-8", errors="replace")
            except Exception:
                continue
            trimmed = trim_journal(body)
            if trimmed:
                chunks.append(f"\n### Session {sess}\n\n{trimmed}")

    commits = commits_since_newest_journal(head=os.environ.get("NARRATIVE_GIT_HEAD", "HEAD"))
    if commits:
        chunks.append("\n## Commits since the newest journal was added (oldest→newest; "
                      "work a session landed but never journaled appears ONLY here)\n\n" + commits)

    hb = heartbeat_digest_output(m_heartbeats)
    if hb:
        chunks.append("\n## Heartbeat digest (Claude's own prior voice, most-recent first)\n\n" + hb)

    csd = cross_session_digest_output(last_sessions=40, top=12)
    if csd:
        chunks.append("\n## Cross-session event digest (patterns/pivots/discoveries/stuck/counterexamples)\n\n" + csd)

    koans = nature_koans()
    if koans:
        chunks.append("\n## Open koans (Claude.Nature.md)\n\n" + koans[:3000])

    sdb = sorry_db_snapshot()
    if sdb:
        chunks.append("\n## Current sorry-db snapshot\n\n" + sdb)

    pf = priority_fatigue_snapshot()
    if pf:
        chunks.append("\n## Ranked targets + fatigue flags (the scanner-ranked plan; "
                      "do NOT recommend a FATIGUED target as a fresh swing)\n\n" + pf)

    tf = trust_factor_snapshot()
    if tf:
        chunks.append("\n## Trust-factor distribution (per-declaration composite; "
                      "where the proved surface is weakest and why)\n\n" + tf)

    det = detector_findings_snapshot()
    if det:
        chunks.append("\n## Live honesty-detector findings (degenerate-witness / "
                      "name-claim; connect these to threads and tensions)\n\n" + det)

    props = open_proposals_snapshot()
    if props:
        chunks.append("\n## Open governance proposals (awaiting Mischa — track what "
                      "is blocked on a decision vs on work)\n\n" + props)

    pex = process_experiments_snapshot()
    if pex:
        chunks.append("\n## Process-experiment ledger (did past process changes "
                      "help? cite verdicts when relevant)\n\n" + pex)

    wr = wall_rotation_snapshot()
    if wr:
        chunks.append("\n## Session objective partition (fresh primary vs FATIGUED "
                      "wall rotation — speak this same language)\n\n" + wr)

    prev = previous_narrative()
    if prev:
        chunks.append("\n## Previous session's narrative (continuity — note what "
                      "resolved, churned, or reversed; do NOT repeat it verbatim. "
                      "You MUST grade its 'build on' recommendations against what "
                      "the journals and the commit log show actually happened)\n\n" + prev)

    digest = "\n".join(chunks).strip()
    # Hard cap
    if len(digest) > MAX_INPUT_BYTES:
        digest = digest[:MAX_INPUT_BYTES] + "\n\n_(truncated to input cap)_"
    return digest


PROMPT_TEMPLATE = """You are generating the **narrative synthesis section** of
the PhysProof session briefing, for a new session starting now. The reader is
*you in the next session* — treat this as a letter to yourself, not a report.
You hold every input source at once; the scanner-built briefing sections each
see only their own file. Your unique value is CROSS-SOURCE sight: threads no
single scanner can see, and contradictions between sources that each look
fine alone.

The inputs below are: last journals (trimmed), the commit log since the
newest journal, last heartbeats ("to the next me"), cross-session event digest, open koans, the sorry-db snapshot, the
scanner-ranked targets with fatigue flags, the trust-factor distribution,
live honesty-detector findings, open governance proposals, the
process-experiment ledger, the session-objective partition (fresh primary vs
wall rotation), and the previous session's narrative.

## Your output

Produce **800–1600 words** of dense markdown structured exactly as:

### Where we are (3-6 sentences)
The texture of this moment in the project. Not a status report — the *shape*.
What's the center of gravity? What's settling vs. what's shifting?

### Threads across the last 10 sessions
5-8 bullets. **The FIRST bullet is mandatory calibration**: grade the
previous narrative's "What this session should build on" against what the
journals and the commit log show actually happened — followed / ignored /
reversed, with citations. (If no previous narrative is provided, say so in
one line.) A session that ends before writing its journal is visible only in
the commit log: never call work pending or unattempted when a commit subject
shows it landed — cite the commit hash instead.
Remaining bullets are thematic threads with evidence spans. Prioritize
threads the scanner sections can't see: tone shifts, shape-of-work changes,
emerging capstones, reversals, and detector findings that rhyme with older
incidents.

### Accelerating vs. decelerating
Two short lists. **Accelerating:** practices, tools, target classes, or
beliefs that are compounding. **Decelerating:** things losing traction,
becoming brittle, or being eclipsed. Cite the evidence for each entry.

### Unresolved tensions
2-4 items where the project holds two things in tension without collapsing
to one side. Name each tension precisely. **Include here any cross-source
CONTRADICTION you find** — a ranked plan pointing where triage forbids, a
carry-forward claim the journals refute, counts that disagree between
sources. One caught contradiction is worth more than a page of smooth prose;
say plainly which source you believe and why.

### What this session should build on
3-5 concrete recommendations. Each cites the thread, heartbeat, detector
finding, or proposal it follows from. Not a to-do list — a *directional
read*, one step removed from the literal carryforward bullets. Rules:
- Stay consistent with the ranked targets and the objective partition.
- **Never recommend a FATIGUED target as a fresh swing.** Walls are
  *rotation*, not attack: if one matters now, recommend its NAMED REFERENT
  brick (the charter build its postmortems specify), and say so in those
  terms.
- If a recommendation depends on an open proposal, name the proposal id —
  blocked-on-decision is different from blocked-on-work.

### One question worth holding
A single koan-form question that crystallizes the ambient uncertainty — the
one the reader should keep in the back of their mind during today's work.

## Constraints

- **No preamble.** Start directly with `### Where we are`. Output only the
  narrative itself — no process notes, no sign-off, no leading `---` rule.
- **Evidence floor.** Every bullet and every named claim carries at least one
  concrete citation (sNNN / hb NNN / a named theorem, file, or proposal id).
  A claim you cannot cite does not belong in the narrative.
- **Thin evidence is said thinly.** If a thread rests on a single event, say
  so ("single data point"); never let prose rhythm imply more support than
  the inputs contain. Never assert kernel-checked status the inputs don't
  show — prefer "the journal claims X" over bare X where you are inferring.
- **No lists of raw counts** — the briefing has stats elsewhere. Talk in
  texture, direction, and shape.
- **Continuity without repetition.** Note what resolved, churned, or
  reversed since the previous narrative — do not repeat it verbatim.
- **Plain markdown.** No HTML, no tables, no code blocks. Prose and bullets.
- **No emojis** unless one appears in a verbatim quote.

## Inputs

{digest}
"""


def _strip_to_first_section(text: str) -> str:
    """The prompt mandates the output begin at `### Where we are`. Drop any
    preamble, meta-commentary ("Here is the final narrative…"), or leading rule
    the model prepends before the first markdown section heading, so a chatty
    generation still lands clean in the BRIEF tier."""
    h = text.find("### ")
    return text[h:].strip() if h > 0 else text.strip()


def _claude_argv(claude_bin: str, model: str) -> List[str]:
    """argv for the one-shot synthesis call.

    s711 v3 slim invocation: the default agentic harness prompt costs ~52K
    tokens (~$0.75) per call (system prompt + tools + MCP schemas + skills,
    measured by probe) — replaced by a ~120-word SYSTEM_PROMPT; MCP and skills
    disabled. --effort engages Fable 5's reasoning; --fallback-model is the
    native belt under the wrapper-level Opus retry; true served-model
    provenance comes from the result JSON's modelUsage keys.

    Trust boundary: `--tools ""` disables every built-in tool (Bash, Edit,
    Write, WebFetch, ...) and --max-turns bounds the run (2, as in
    generate-papers.py), so instructions smuggled into the digest cannot act. The call deliberately
    does NOT pass --dangerously-skip-permissions: with no tools there is
    nothing to approve, and any tool a future CLI added would stay gated."""
    return [claude_bin, "-p",
            "--model", model,
            "--fallback-model", FALLBACK_MODEL,
            "--effort", EFFORT,
            "--system-prompt", SYSTEM_PROMPT,
            "--tools", "",
            "--max-turns", "2",
            "--strict-mcp-config",
            "--disable-slash-commands",
            "--max-budget-usd", MAX_BUDGET_USD,
            "--no-session-persistence",
            "--output-format", "json"]


# Variables the synthesis child must not inherit: project configuration and
# sync keys, Cloudflare deploy credentials, and the parent harness's session
# markers. Authentication for the CLI itself is kept (see _SYNTH_ENV_KEEP).
_SYNTH_ENV_DROP_PREFIXES = ("PHYSPROOF_", "CF_", "CLOUDFLARE_", "CLAUDE_",
                            "OP_", "GH_", "GITHUB_", "HYPOTHESIS_")
_SYNTH_ENV_DROP_EXACT = {"CLAUDECODE", "PROJECT_DIR", "SYNC_KEY",
                         "GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"}
_SYNTH_ENV_KEEP = {"CLAUDE_CONFIG_DIR", "CLAUDE_CODE_OAUTH_TOKEN",
                   "CLAUDE_CODE_USE_BEDROCK", "CLAUDE_CODE_USE_VERTEX"}


def _synthesis_env(base: Optional[dict] = None) -> dict:
    """Copy of the environment with project, deploy and harness variables
    removed, so the child holds no credential it does not need to run."""
    env = dict(os.environ if base is None else base)
    for key in list(env):
        if key in _SYNTH_ENV_KEEP:
            continue
        if key in _SYNTH_ENV_DROP_EXACT or key.startswith(_SYNTH_ENV_DROP_PREFIXES):
            del env[key]
    return env


def call_claude(digest: str) -> Tuple[bool, str, Optional[float]]:
    """Call the preferred model (MODEL, s711: Fable 5); on failure fall back
    once to FALLBACK_MODEL (Opus). Sets the module-global USED_MODEL to the
    model that actually answered so the footer records true provenance.
    Never raises."""
    # USED_MODEL provenance is set inside _call_claude_model: initialized to
    # the requested model, then refined from the result JSON's modelUsage
    # (the CLI's native --fallback-model may serve a different model than
    # requested). The wrapper must NOT overwrite it after the fact.
    ok, body, cost = _call_claude_model(digest, MODEL)
    if ok or MODEL == FALLBACK_MODEL:
        return ok, body, cost
    _log_error(f"model {MODEL!r} failed ({body[:200]!r}) — falling back to {FALLBACK_MODEL!r}")
    ok2, body2, cost2 = _call_claude_model(digest, FALLBACK_MODEL)
    total_cost = (cost or 0.0) + (cost2 or 0.0)
    return ok2, body2, (total_cost if total_cost else None)


def _call_claude_model(digest: str, model: str) -> Tuple[bool, str, Optional[float]]:
    """Call `claude -p` with the prompt on **stdin** and `--output-format json`.
    Returns (ok, body, cost_usd). Never raises. On failure returns
    (False, error_message, cost?) and appends to `.llm-narrative.error.log` so
    failures are auditable rather than silent.

    Prompt on stdin (not argv) removes the Linux single-argument ceiling
    (MAX_ARG_STRLEN ~131KB), which the 200KB input cap could otherwise exceed.
    The JSON result carries `total_cost_usd`, recorded so spend is auditable."""
    global USED_MODEL
    USED_MODEL = model  # refined from modelUsage below when the JSON carries it
    claude_bin = shutil.which("claude")
    if not claude_bin:
        return False, "`claude` CLI not on PATH", None

    prompt = PROMPT_TEMPLATE.format(digest=digest)
    try:
        # Empty scratch cwd: no project files, .env or git tooling within
        # reach even if a future CLI change re-enabled a tool.
        with tempfile.TemporaryDirectory(prefix="physproof-narrative-") as scratch:
            r = subprocess.run(
                _claude_argv(claude_bin, model),
                cwd=scratch,
                env=_synthesis_env(),
                input=prompt,        # prompt on stdin — no single-argv 131KB ceiling
                capture_output=True, text=True,
                timeout=TIMEOUT_SECS, check=False,
            )
    except subprocess.TimeoutExpired:
        _log_error(f"timeout after {TIMEOUT_SECS}s")
        return False, f"timeout after {TIMEOUT_SECS}s", None
    except Exception as exc:
        _log_error(f"subprocess crashed: {exc}")
        return False, f"subprocess crashed: {exc}", None

    raw = (r.stdout or "").strip()
    err = (r.stderr or "").strip()

    # `--output-format json` may emit either a single result object OR a JSON
    # array of stream events whose final {"type":"result"} element carries the
    # body + cost. Normalize to that result object. Parse defensively so a future
    # CLI shape-change degrades to reading raw stdout as text, never crashes.
    body, cost, is_error, subtype = raw, None, False, None
    try:
        payload = json.loads(raw)
        obj = None
        if isinstance(payload, dict):
            obj = payload
        elif isinstance(payload, list):
            for el in reversed(payload):
                if isinstance(el, dict) and el.get("type") == "result":
                    obj = el
                    break
            if obj is None:  # no explicit result element — take the last dict
                obj = next((el for el in reversed(payload) if isinstance(el, dict)), None)
        if isinstance(obj, dict):
            res = obj.get("result")
            if isinstance(res, str):
                body = res.strip()
            for k in ("total_cost_usd", "cost_usd", "total_cost"):
                v = obj.get(k)
                if isinstance(v, (int, float)):
                    cost = float(v)
                    break
            is_error = bool(obj.get("is_error"))
            subtype = obj.get("subtype")
            # s711 v3: true served-model provenance. With --fallback-model the
            # CLI may serve a different model than requested; modelUsage keys
            # name what actually ran (pick the highest-output entry).
            mu = obj.get("modelUsage")
            if isinstance(mu, dict) and mu:
                try:
                    USED_MODEL = max(
                        mu.items(),
                        key=lambda kv: (kv[1] or {}).get("outputTokens", 0))[0]
                except Exception:
                    pass
    except (ValueError, TypeError):
        pass  # not JSON → treat raw stdout as the body (text fallback)

    if r.returncode != 0 or is_error or not body:
        msg = subtype or (err[:500] if err else f"rc={r.returncode}, empty result")
        _log_error(f"rc={r.returncode} is_error={is_error} subtype={subtype!r} "
                   f"stderr={err[:1000]!r} body-len={len(body)} cost={cost}")
        return False, msg, cost
    body = _strip_to_first_section(body)

    # Validate structural shape. A degenerate response (few headings, or right
    # headings but near-empty) is worse than a fresh miss because it caches.
    matched = sum(1 for h in EXPECTED_HEADINGS if h.lower() in body.lower())
    words = len(body.split())
    if matched < MIN_HEADINGS_FOR_VALID or words < MIN_WORDS_FOR_VALID:
        reason = (f"degenerate response: {matched}/{len(EXPECTED_HEADINGS)} headings, "
                  f"{words} words (need ≥{MIN_HEADINGS_FOR_VALID} headings & "
                  f"≥{MIN_WORDS_FOR_VALID} words); refusing to cache")
        _log_error(reason)
        return False, reason, cost

    # s711 v3 quality gates. REJECT only on blatant fluff (evidence floor is
    # the prompt's own hard rule); everything softer is a WARNING recorded in
    # stats and appended as a visible advisory — a false-positive rejection
    # burns a call and serves stale, which is worse than a flagged narrative.
    cites = len(re.findall(
        r"\b(?:s\d{3}\b|hb\s?\d{2,3}\b|session\s\d{3}\b|heartbeat\s\d{2,3}\b|prop-\d{4}-\d{2}-\d{2}-\d{3})",
        body, re.IGNORECASE))
    if cites < MIN_CITATIONS_FOR_VALID:
        reason = (f"evidence-floor failure: only {cites} concrete citations "
                  f"(sNNN / hb NNN / proposal ids; need ≥{MIN_CITATIONS_FOR_VALID}) "
                  f"across {words} words; refusing to cache uncited prose")
        _log_error(reason)
        return False, reason, cost
    warnings: List[str] = []
    if cites < WARN_CITATIONS_BELOW:
        warnings.append(f"citation density low ({cites} < {WARN_CITATIONS_BELOW})")
    warnings.extend(_fatigued_endorsement_warnings(body))
    global LAST_QUALITY_WARNINGS
    LAST_QUALITY_WARNINGS = warnings
    if warnings:
        _log_error("quality warnings (accepted, flagged): " + "; ".join(warnings))
        body += ("\n\n_(narrative quality warnings — " + "; ".join(warnings)
                 + "; see .llm-narrative.stats.json)_")
    return True, body, cost


LAST_QUALITY_WARNINGS: List[str] = []


def _fatigued_endorsement_warnings(body: str) -> List[str]:
    """s711 v3: mechanical backstop for the prompt's never-swing-at-FATIGUED
    rule. Heuristic and deliberately WARNING-only: flags a FATIGUED target
    name appearing in the 'build on' section without wall/rotation/referent
    framing nearby. (The s605 failure — the narrative endorsing the ranker's
    FATIGUED #1 — becomes visible even if the prompt rule regresses.)"""
    pr = _read_json(".priority-ranking.json") or {}
    fatigued = {str(t.get("name")) for t in pr.get("targets", [])
                if str(t.get("triage_verdict", "")).upper() == "FATIGUED" and t.get("name")}
    if not fatigued:
        return []
    m = re.search(r"### What this session should build on(.*?)(?:###|\Z)", body, re.S)
    if not m:
        return []
    section = m.group(1)
    REDIRECT = re.compile(r"wall|rotation|referent|do not|don't|never|charter|brick|blocked", re.I)
    out = []
    for name in fatigued:
        for line in section.splitlines():
            if name in line and not REDIRECT.search(line):
                out.append(f"possible FATIGUED endorsement: {name!r} in build-on "
                           f"section without wall/referent framing")
                break
    return out


def _log_error(message: str) -> None:
    """Append a timestamped line to .llm-narrative.error.log. Never raise."""
    try:
        ts = dt.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
        with ERROR_LOG.open("a", encoding="utf-8") as fh:
            fh.write(f"[{ts}] {message}\n")
    except Exception:
        pass  # logging failure must never break the pipeline


def _load_stats() -> dict:
    if not STATS_FILE.exists():
        return {"consecutive_failures": 0, "total_attempts": 0, "total_successes": 0,
                "last_success_session": None, "last_attempt_at": None,
                "last_attempt_outcome": None, "last_cost_usd": None,
                "total_cost_usd": 0.0}
    try:
        return json.loads(STATS_FILE.read_text(encoding="utf-8"))
    except Exception:
        return {"consecutive_failures": 0, "total_attempts": 0, "total_successes": 0,
                "last_success_session": None, "last_attempt_at": None,
                "last_attempt_outcome": None, "last_cost_usd": None,
                "total_cost_usd": 0.0}


def _save_stats(stats: dict) -> None:
    try:
        STATS_FILE.write_text(json.dumps(stats, indent=2), encoding="utf-8")
    except Exception:
        pass


def _record_attempt(ok: bool, cost: Optional[float] = None) -> dict:
    """Update the rolling stats file and return the post-update state."""
    stats = _load_stats()
    stats["total_attempts"] = int(stats.get("total_attempts", 0)) + 1
    stats["last_attempt_at"] = dt.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    if cost is not None:
        stats["last_cost_usd"] = round(float(cost), 4)
        stats["total_cost_usd"] = round(float(stats.get("total_cost_usd", 0.0) or 0.0)
                                        + float(cost), 4)
    stats["last_model"] = USED_MODEL
    stats["last_effort"] = EFFORT
    stats["last_quality_warnings"] = LAST_QUALITY_WARNINGS
    if ok:
        stats["total_successes"] = int(stats.get("total_successes", 0)) + 1
        stats["consecutive_failures"] = 0
        stats["last_success_session"] = os.environ.get("SESSION_ID")
        stats["last_attempt_outcome"] = "success"
    else:
        stats["consecutive_failures"] = int(stats.get("consecutive_failures", 0)) + 1
        stats["last_attempt_outcome"] = "failure"
    _save_stats(stats)
    return stats


def _emit_stuck_event(stats: dict, reason: str) -> None:
    """Fire a `stuck` event if consecutive failures have crossed the threshold.
    The emit.sh script is best-effort and non-blocking; failures are swallowed."""
    emit_script = PROJECT_DIR / "scripts" / "emit.sh"
    if not emit_script.exists():
        return
    try:
        subprocess.Popen(
            ["bash", str(emit_script), "stuck", "llm_narrative",
             f"{stats['consecutive_failures']} consecutive failures — {reason}",
             "2"],
            cwd=str(PROJECT_DIR),
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            start_new_session=True,
        )
    except Exception:
        pass


def _most_recent_cache() -> Optional[Path]:
    """Return the highest-mtime file in the cache dir, or None if empty."""
    if not CACHE_DIR.exists():
        return None
    entries = sorted(CACHE_DIR.glob("*.md"), key=lambda p: p.stat().st_mtime)
    return entries[-1] if entries else None


def _cache_session_hint(cache_path: Path) -> str:
    """Best-effort session number a cache entry was *generated for*. Prefer the
    `sess=` token stamped into the footer (accurate), then the rolling stats'
    last_success_session, then a prose scrape as last resort — the prose scrape
    only finds the first session the narrative *mentions*, not its own, so it is
    the least reliable signal and used only as a fallback."""
    try:
        body = cache_path.read_text(encoding="utf-8", errors="replace")
    except Exception:
        body = ""
    m = re.search(r"<!--\s*llm-narrative:[^>]*\bsess=(\d{1,4})", body)
    if m:
        return m.group(1)
    try:
        sess = _load_stats().get("last_success_session")
        if sess:
            return str(sess)
    except Exception:
        pass
    m = re.search(r"[Ss]ession\s+(\d{2,4})", body)
    return m.group(1) if m else "?"


def _key_basis(digest: str) -> str:
    """Cache-key basis = the digest minus the self-referential previous-narrative
    section (always appended last). Each successful run writes its output to the
    cache, which becomes the *next* run's previous-narrative input; keying on the
    full digest would therefore change the hash on every re-run and re-spend even
    when no real work changed. Excluding that one section preserves the documented
    're-running within the same inputs is free' contract while the model still
    receives the previous narrative in its prompt for continuity."""
    idx = digest.find("\n## Previous session's narrative")
    return digest[:idx].rstrip() if idx != -1 else digest


def cache_key(digest: str) -> str:
    return hashlib.sha1(_key_basis(digest).encode("utf-8", errors="replace")).hexdigest()


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[1] if __doc__ else "")
    ap.add_argument("--journals", type=int, default=14,
                    help="Number of recent journals to include (default 14; s711 v3 "
                         "raised from 10 with the Fable-5 input cap)")
    ap.add_argument("--heartbeats", type=int, default=20,
                    help="Number of recent heartbeats to include (default 20, "
                         "matching the briefing composer's s_llm_narrative call)")
    ap.add_argument("--force", action="store_true",
                    help="Bypass cache and re-run the claude call")
    ap.add_argument("--stdout-only", action="store_true",
                    help="Don't write to cache, just print to stdout")
    ap.add_argument("--dry-run", action="store_true",
                    help="Assemble digest and print it; skip claude call")
    args = ap.parse_args()

    digest = build_digest(args.journals, args.heartbeats)
    if not digest.strip():
        print("_(llm-narrative-synthesis: no inputs — JOURNAL/, Nature.md, and sorry-db all empty)_")
        return 0

    if args.dry_run:
        print(f"<!-- llm-narrative dry-run: digest assembled ({len(digest)} bytes) -->")
        print(digest)
        return 0

    key = cache_key(digest)
    cache_path = CACHE_DIR / f"{key}.md"

    # Cache hit on EXACT digest → free, load-bearing.
    if not args.force and cache_path.exists():
        try:
            print(cache_path.read_text(encoding="utf-8", errors="replace").rstrip())
            print(f"\n<!-- llm-narrative: cache hit {key[:8]} -->")
            return 0
        except Exception:
            pass

    # Always attempt a fresh synthesis on a cache miss — including inside a
    # Claude Code session (the old nested-skip was removed in session 576; see
    # the note near the top of this file). On failure the path below degrades
    # to a loud ⚠ stale-fallback, so the briefing is never silently deferred.
    ok, body, cost = call_claude(digest)
    stats = _record_attempt(ok, cost)

    if ok:
        sess = os.environ.get("SESSION_ID") or "?"
        last_cost = stats.get("last_cost_usd")
        cost_str = f"${last_cost:.4f}" if isinstance(last_cost, (int, float)) else "n/a"
        total_cost = float(stats.get("total_cost_usd", 0.0) or 0.0)
        full = body.rstrip() + (
            f"\n<!-- llm-narrative: fresh key={key[:8]} model={USED_MODEL} "
            f"effort={EFFORT} input={len(digest)}B sess={sess} "
            f"stats=success_rate={stats['total_successes']}/{stats['total_attempts']} "
            f"cost={cost_str} total_cost=${total_cost:.2f}"
            f"{' warnings=' + str(len(LAST_QUALITY_WARNINGS)) if LAST_QUALITY_WARNINGS else ''} -->"
        )
        if not args.stdout_only:
            try:
                CACHE_DIR.mkdir(exist_ok=True)
                cache_path.write_text(full, encoding="utf-8")
                # GC: keep 20 most-recent cache entries
                entries = sorted(CACHE_DIR.glob("*.md"), key=lambda p: p.stat().st_mtime)
                for old in entries[:-20]:
                    try:
                        old.unlink()
                    except OSError:
                        pass
            except Exception:
                pass
        print(full)
        return 0

    # Failure path: try fall-forward to most recent successful synthesis so the
    # briefing's BRIEF tier isn't blank. Surface a loud ⚠ banner so the reader
    # notices the degraded state rather than trusting a stale snapshot.
    fresh_error = body
    # An exact-key entry is a valid prior result for *this same input* (e.g. a
    # --force re-run that then failed, or a top-of-main read that raised). Serve
    # it directly — it is correct for the work, not stale, so no ⚠ banner.
    if cache_path.exists():
        try:
            print(cache_path.read_text(encoding="utf-8", errors="replace").rstrip())
            print(f"\n<!-- llm-narrative: exact-key fallback {key[:8]} "
                  f"(fresh call failed: {fresh_error}) -->")
            if stats["consecutive_failures"] >= MAX_CONSECUTIVE_FAILURES_BEFORE_STUCK_EVENT:
                _emit_stuck_event(stats, fresh_error)
            return 0
        except Exception:
            pass
    fallback = _most_recent_cache()
    if fallback and fallback != cache_path:
        try:
            stale_body = fallback.read_text(encoding="utf-8", errors="replace").rstrip()
            stale_sess = _cache_session_hint(fallback)
            ts = dt.datetime.fromtimestamp(fallback.stat().st_mtime).strftime("%Y-%m-%d %H:%M")
            banner = (
                f"⚠ **STALE NARRATIVE** — last fresh synthesis at session {stale_sess} ({ts}); "
                f"current call failed: `{fresh_error}`. See `.llm-narrative.error.log` for details.\n\n"
                f"---\n\n"
            )
            print(banner + stale_body)
            print(f"\n<!-- llm-narrative: stale-fallback key={key[:8]} "
                  f"stale_sess={stale_sess} consecutive_failures={stats['consecutive_failures']} -->")
        except Exception:
            print(f"_(llm-narrative-synthesis failed: {fresh_error}; "
                  f"stale cache unreadable — see `.llm-narrative.error.log`)_")
            print(f"\n<!-- llm-narrative: hard-fail key={key[:8]} -->")
    else:
        print(f"_(llm-narrative-synthesis failed: {fresh_error}; "
              f"no cache entry to fall back to — see `.llm-narrative.error.log`)_")
        print(f"\n<!-- llm-narrative: hard-fail key={key[:8]} -->")

    # If the failure streak crosses the threshold, fire a stuck event so the
    # dashboard sees the degraded state.
    if stats["consecutive_failures"] >= MAX_CONSECUTIVE_FAILURES_BEFORE_STUCK_EVENT:
        _emit_stuck_event(stats, fresh_error)
    return 0


if __name__ == "__main__":
    sys.exit(main())
