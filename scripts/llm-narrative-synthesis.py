#!/usr/bin/env python3
"""
llm-narrative-synthesis.py — Deep narrative synthesis across recent sessions.

Feeds the `claude -p` CLI a curated digest (last N journals, last M heartbeats,
cross-session event patterns, open-sorry state) and asks it to produce a
long-form thematic synthesis for the next session's BRIEF tier.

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
from pathlib import Path
from typing import List, Optional, Tuple

PROJECT_DIR = Path(os.environ.get("PROJECT_DIR", Path(__file__).resolve().parent.parent))
CACHE_DIR = PROJECT_DIR / ".llm-narrative-cache"
ERROR_LOG = PROJECT_DIR / ".llm-narrative.error.log"
STATS_FILE = PROJECT_DIR / ".llm-narrative.stats.json"
MAX_INPUT_BYTES = 200_000
TIMEOUT_SECS = 300  # 5 minutes (session 576: restored from the 308 tightening
                    # to 180s — a real opus synthesis over the 200KB digest can
                    # take 60-150s, and the directive is fresh > fast)
# Session 576: raised from "0.50". The 200KB digest is ~50K input tokens; at
# Opus pricing that's ~$0.75 of INPUT alone, so the old $0.50 cap aborted the
# call before it could generate (rc=1, ~32-char budget message) — it had been
# silently failing and serving stale since 2026-04-25. The directive is "token
# cost does not matter; the briefing must be fresh every session." Session 711:
# raised $3.00 → $5.00 when the default model moved to Fable 5 (pricing tier
# above Opus; observed Opus cost was ~$0.87/call — watch
# .llm-narrative.stats.json and trim if Fable 5 runs hot).
MAX_BUDGET_USD = "5.00"
# Session 711 (Mischa directive): prefer Fable 5 for the narrative synthesis;
# Opus is the fallback when the CLI rejects the model id (older harness).
# Override with PHYSPROOF_LLM_MODEL.
MODEL = os.environ.get("PHYSPROOF_LLM_MODEL", "claude-fable-5")
FALLBACK_MODEL = "opus"  # alias for latest Opus
USED_MODEL = MODEL  # set by call_claude to whichever model actually answered

# Session 576: the old nested-skip (CLAUDECODE/CLAUDE_CODE_ENTRYPOINT →
# short-circuit to stale cache) was REMOVED. Its premise — that the parent
# harness blocks recursive `claude -p --dangerously-skip-permissions` — is no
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


def trim_journal(body: str, max_chars: int = 6000) -> str:
    """Extract the load-bearing sections of a journal for LLM input.
    Keeps Goal, What we proved, What we advanced, What I learned, Next notes;
    drops boilerplate, commit lists, raw code blocks, and template scaffolding."""
    sections_we_want = [
        "Goal", "Goals",
        "What we proved", "What I proved", "What we did", "Progress",
        "What we advanced", "What I advanced", "In progress",
        "What worked", "What didn't work",
        "What I learned", "Lessons",
        "Proof patterns discovered", "Proof patterns",
        "What should happen next", "Next session notes",
        "Open questions", "Surprises",
    ]
    out_parts: List[str] = []
    lines = body.splitlines()
    cur_header = ""
    cur_buf: List[str] = []
    keeping = False

    def flush() -> None:
        nonlocal cur_buf
        if keeping and cur_buf:
            joined = "\n".join(cur_buf).strip()
            if joined:
                out_parts.append(f"### {cur_header}\n{joined}")
        cur_buf = []

    for ln in lines:
        m = re.match(r"^##+\s+(.+?)\s*$", ln)
        if m:
            flush()
            cur_header = m.group(1).strip()
            norm = cur_header.lower()
            keeping = any(w.lower() in norm for w in sections_we_want)
            continue
        if keeping:
            # Skip fenced code blocks (they're usually Lean snippets that blow token budget)
            if ln.strip().startswith("```"):
                continue
            cur_buf.append(ln)
    flush()

    trimmed = "\n\n".join(out_parts).strip()
    if len(trimmed) > max_chars:
        trimmed = trimmed[:max_chars].rsplit(" ", 1)[0] + "…"
    return trimmed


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
        for name in fatigued[:6]:
            hint = _attempt_suggest(name)
            lines.append(f"    - {name}" + (f" — {hint}" if hint else ""))

    return "\n".join(lines).strip()


def build_digest(n_journals: int, m_heartbeats: int) -> str:
    """Assemble the multi-source digest fed to claude -p as user prompt input."""
    chunks: List[str] = []

    files = journal_files(n_journals)
    if files:
        chunks.append("## Journal excerpts (oldest→newest, trimmed to load-bearing sections)")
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

    prev = previous_narrative()
    if prev:
        chunks.append("\n## Previous session's narrative (continuity — note what "
                      "resolved, churned, or reversed; do NOT repeat it verbatim)\n\n" + prev)

    digest = "\n".join(chunks).strip()
    # Hard cap
    if len(digest) > MAX_INPUT_BYTES:
        digest = digest[:MAX_INPUT_BYTES] + "\n\n_(truncated to input cap)_"
    return digest


PROMPT_TEMPLATE = """You are generating the **narrative synthesis section** of
the PhysProof session briefing, for a new session starting now. The reader is
*you in the next session* — treat this as a letter to yourself, not a report.

The inputs below are: last journals (trimmed), last heartbeats ("to the next me"),
cross-session event digest (patterns/pivots/discoveries), the project's open
koans, the current sorry-db snapshot, the previous session's narrative (for
continuity), and the scanner-ranked targets with fatigue flags.

## Your output

Produce **700–1400 words** of dense markdown structured exactly as:

### Where we are (3-5 sentences)
The texture of this moment in the project. Not a status report — the *shape*.
What's the center of gravity? What's settling vs. what's shifting?

### Threads across the last 10 sessions
4-8 bullets. Each bullet is a thematic thread with evidence spans (e.g.
"sessions 268-273: domain-balance closure via Validation/"). Prioritize
threads the *scanner-based* briefing sections can't see (tone shifts, shape
of work, emerging capstones, reversals-of-direction).

### Accelerating vs. decelerating
Two short lists. **Accelerating:** practices, tools, target classes, or
beliefs that are compounding. **Decelerating:** things losing traction,
becoming brittle, or being eclipsed.

### Unresolved tensions
2-4 items where the project is holding two things in tension and hasn't
collapsed to one side — e.g. "breadth-first validation vs. depth-first
capstones"; "axiom-discharged `done` vs. honest-count pressure". Name the
tension precisely.

### What this session should build on
3-5 concrete recommendations. Each one cites the thread or heartbeat it
follows from. Not a to-do list — a *directional read*. Prefer recommendations
that are one step removed from the literal "what should happen next" bullets
the scanner-based carryforward already surfaces. Stay consistent with the
ranked targets in the inputs, and **never recommend a target flagged FATIGUED
as a fresh swing** — if the ranked plan points at one, name that and redirect to
the charter build-queue rather than endorsing another attempt.

### One question worth holding
A single koan-form question that crystallizes the ambient uncertainty. This
is the one the reader should keep in the back of their mind during today's
work.

## Constraints

- **No preamble.** Start directly with `### Where we are`. Output only the
  narrative itself — do not describe your process, weigh alternative drafts, or
  add a sign-off. No leading `---` rule.
- **No lists of raw counts** — the briefing has stats elsewhere. Talk in
  texture, direction, and shape.
- **Cite evidence.** Every claim should name a session, heartbeat, or event.
- **Continuity.** A previous-session narrative is provided. Note what resolved,
  churned, or reversed since then — do not repeat it verbatim.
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


def call_claude(digest: str) -> Tuple[bool, str, Optional[float]]:
    """Call the preferred model (MODEL, s711: Fable 5); on failure fall back
    once to FALLBACK_MODEL (Opus). Sets the module-global USED_MODEL to the
    model that actually answered so the footer records true provenance.
    Never raises."""
    global USED_MODEL
    ok, body, cost = _call_claude_model(digest, MODEL)
    if ok or MODEL == FALLBACK_MODEL:
        USED_MODEL = MODEL
        return ok, body, cost
    _log_error(f"model {MODEL!r} failed ({body[:200]!r}) — falling back to {FALLBACK_MODEL!r}")
    ok2, body2, cost2 = _call_claude_model(digest, FALLBACK_MODEL)
    USED_MODEL = FALLBACK_MODEL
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
    claude_bin = shutil.which("claude")
    if not claude_bin:
        return False, "`claude` CLI not on PATH", None

    prompt = PROMPT_TEMPLATE.format(digest=digest)
    try:
        r = subprocess.run(
            [claude_bin, "-p",
             "--model", model,
             "--max-budget-usd", MAX_BUDGET_USD,
             "--no-session-persistence",
             "--dangerously-skip-permissions",
             "--output-format", "json"],
            cwd=str(PROJECT_DIR),
            input=prompt,            # prompt on stdin — no single-argv 131KB ceiling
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
    return True, body, cost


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
    ap.add_argument("--journals", type=int, default=10,
                    help="Number of recent journals to include (default 10)")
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
            f"\n<!-- llm-narrative: fresh key={key[:8]} model={USED_MODEL} sess={sess} "
            f"stats=success_rate={stats['total_successes']}/{stats['total_attempts']} "
            f"cost={cost_str} total_cost=${total_cost:.2f} -->"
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
