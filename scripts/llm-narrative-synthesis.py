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
  adding one new journal invalidates it cleanly.
- **Budget.** Hard cap on input size (~200KB). Hard cap on wall time (5 min).
  Hard cap on dollar spend via `--max-budget-usd 0.50`.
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
TIMEOUT_SECS = 180  # 3 minutes — session 308 tightening from 300s
MAX_BUDGET_USD = "0.50"
MODEL = "opus"  # alias for latest Opus; falls back to default if unavailable

# Detect whether we're being invoked from inside a Claude Code session. The
# parent harness blocks recursive `claude -p --dangerously-skip-permissions`
# spawns to prevent unsafe autonomous-agent loops, so the call would burn the
# 180s timeout and return rc=1 unconditionally. Honour that boundary: when
# nested, short-circuit straight to the cache fallback path WITHOUT touching
# the failure counters. Session 326 root-cause fix — the 10-session
# degradation since session 322 was the desktop-app rollout setting CLAUDECODE.
NESTED_CLAUDE_ENV_VARS = ("CLAUDECODE", "CLAUDE_CODE_ENTRYPOINT")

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
koans, and the current sorry-db snapshot.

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
the scanner-based carryforward already surfaces.

### One question worth holding
A single koan-form question that crystallizes the ambient uncertainty. This
is the one the reader should keep in the back of their mind during today's
work.

## Constraints

- **No preamble.** Start directly with `### Where we are`.
- **No lists of raw counts** — the briefing has stats elsewhere. Talk in
  texture, direction, and shape.
- **Cite evidence.** Every claim should name a session, heartbeat, or event.
- **Plain markdown.** No HTML, no tables, no code blocks. Prose and bullets.
- **No emojis** unless one appears in a verbatim quote.

## Inputs

{digest}
"""


def call_claude(digest: str) -> Tuple[bool, str]:
    """Call `claude -p`. Returns (ok, body). Never raises.
    On failure returns (False, error_message). Also records stderr to
    `.llm-narrative.error.log` so failures are auditable rather than silent."""
    claude_bin = shutil.which("claude")
    if not claude_bin:
        return False, "`claude` CLI not on PATH"

    prompt = PROMPT_TEMPLATE.format(digest=digest)
    try:
        r = subprocess.run(
            [claude_bin, "-p",
             "--model", MODEL,
             "--max-budget-usd", MAX_BUDGET_USD,
             "--no-session-persistence",
             "--dangerously-skip-permissions",
             "--output-format", "text",
             prompt],
            cwd=str(PROJECT_DIR),
            capture_output=True, text=True,
            timeout=TIMEOUT_SECS, check=False,
        )
    except subprocess.TimeoutExpired:
        _log_error(f"timeout after {TIMEOUT_SECS}s")
        return False, f"timeout after {TIMEOUT_SECS}s"
    except Exception as exc:
        _log_error(f"subprocess crashed: {exc}")
        return False, f"subprocess crashed: {exc}"

    out = (r.stdout or "").strip()
    err = (r.stderr or "").strip()
    if r.returncode != 0 or not out:
        msg = err[:500] if err else f"rc={r.returncode}, empty stdout"
        _log_error(f"rc={r.returncode} · stderr={err[:1500]!r} · stdout-len={len(out)}")
        return False, msg
    out = re.sub(r"^(Here is|Here's|Below is)[^\n]*\n+", "", out, count=1)

    # Validate structural shape. A degenerate response (1-2 headings) is worse
    # than a fresh miss because it caches and gets served on subsequent runs.
    matched = sum(1 for h in EXPECTED_HEADINGS if h.lower() in out.lower())
    if matched < MIN_HEADINGS_FOR_VALID:
        _log_error(f"degenerate response: only {matched}/{len(EXPECTED_HEADINGS)} "
                   f"expected headings present; refusing to cache")
        return False, (f"degenerate response: only {matched}/{len(EXPECTED_HEADINGS)} "
                       "expected headings present")
    return True, out.strip()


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
                "last_attempt_outcome": None}
    try:
        return json.loads(STATS_FILE.read_text(encoding="utf-8"))
    except Exception:
        return {"consecutive_failures": 0, "total_attempts": 0, "total_successes": 0,
                "last_success_session": None, "last_attempt_at": None,
                "last_attempt_outcome": None}


def _save_stats(stats: dict) -> None:
    try:
        STATS_FILE.write_text(json.dumps(stats, indent=2), encoding="utf-8")
    except Exception:
        pass


def _record_attempt(ok: bool) -> dict:
    """Update the rolling stats file and return the post-update state."""
    stats = _load_stats()
    stats["total_attempts"] = int(stats.get("total_attempts", 0)) + 1
    stats["last_attempt_at"] = dt.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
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
    """Extract the session number from a cache entry by scanning the body for
    the first 'Session N' reference. Best-effort — returns `?` if not found."""
    try:
        body = cache_path.read_text(encoding="utf-8", errors="replace")
    except Exception:
        return "?"
    m = re.search(r"[Ss]ession\s+(\d{2,4})", body)
    return m.group(1) if m else "?"


def cache_key(digest: str) -> str:
    return hashlib.sha1(digest.encode("utf-8", errors="replace")).hexdigest()


def is_nested_claude_session() -> bool:
    """True when invoked from within a Claude Code session.
    The parent harness blocks recursive `claude -p` with --dangerously-skip-permissions
    (unsafe autonomous-agent loop), so we should short-circuit rather than burn
    the 180s timeout."""
    return any(os.environ.get(k) for k in NESTED_CLAUDE_ENV_VARS)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[1] if __doc__ else "")
    ap.add_argument("--journals", type=int, default=10,
                    help="Number of recent journals to include (default 10)")
    ap.add_argument("--heartbeats", type=int, default=6,
                    help="Number of recent heartbeats to include (default 6)")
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

    # Nested Claude Code session → recursive `claude -p` is blocked by the
    # parent harness. Skip the call cleanly and use stale-fallback. Don't
    # increment failure counters (this isn't a failure — it's a deferred
    # refresh). Cron-driven `make session` runs (CLAUDECODE unset) refresh
    # the narrative; interactive sessions read the cache.
    if not args.force and is_nested_claude_session():
        fallback = _most_recent_cache()
        # Determine current session for staleness math (best-effort).
        try:
            sess_file = Path(PROJECT_DIR) / ".session-number"
            current_sess = int(sess_file.read_text(encoding="utf-8", errors="replace").strip())
        except Exception:
            current_sess = 0

        if fallback:
            stale_sess_raw = _cache_session_hint(fallback)
            try:
                stale_sess_int = int(stale_sess_raw)
            except (TypeError, ValueError):
                stale_sess_int = 0
            ts = dt.datetime.fromtimestamp(fallback.stat().st_mtime).strftime("%Y-%m-%d %H:%M")
            gap = (current_sess - stale_sess_int) if (current_sess and stale_sess_int) else None
            gap_text = f" — **{gap} sessions stale**" if gap is not None else ""
            print(
                f"ℹ **NESTED SESSION — narrative deferred.** Running inside a Claude "
                f"Code session (CLAUDECODE={os.environ.get('CLAUDECODE', '?')}); "
                f"recursive `claude -p` calls are blocked by the parent harness. "
                f"The most recent fresh synthesis is from session {stale_sess_raw} "
                f"({ts}){gap_text}; not rendered here because thematic reads decay "
                f"fast and a session-{stale_sess_raw} read is not a directional "
                f"signal at session {current_sess or '?'}."
            )
            print()
            print(
                f"To refresh: run `python3 scripts/llm-narrative-synthesis.py --force` "
                f"from a fresh terminal (no `CLAUDECODE` env var) or schedule it via "
                f"cron — the BRIEF tier's heartbeat digest, strategic carry-forward, "
                f"and plausible plays carry the directional load in the meantime."
            )
            print(f"\n<!-- llm-narrative: nested-skip key={key[:8]} "
                  f"stale_sess={stale_sess_raw} stale_gap={gap if gap is not None else '?'} -->")
            return 0
        # No cache available — emit a clear stub but do not count as failure.
        print("_(llm-narrative-synthesis: nested Claude Code session, no cache to fall back on. "
              "Run `python3 scripts/llm-narrative-synthesis.py --force` from a fresh "
              "terminal or cron context to refresh.)_")
        print(f"\n<!-- llm-narrative: nested-skip-no-cache key={key[:8]} -->")
        return 0

    ok, body = call_claude(digest)
    stats = _record_attempt(ok)

    if ok:
        full = body.rstrip() + (
            f"\n<!-- llm-narrative: fresh key={key[:8]} model={MODEL} "
            f"stats=success_rate={stats['total_successes']}/{stats['total_attempts']} -->"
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
