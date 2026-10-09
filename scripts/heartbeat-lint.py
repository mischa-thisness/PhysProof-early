#!/usr/bin/env python3
"""heartbeat-lint.py — health checks for the heartbeat corpus.

Born from the session-610 heartbeat-process audit. ONE place that watches
both the *content* discipline and the *structural* integrity of
``heartbeats.md``, so the failure modes the audit found cannot recur silently:

Content (advisory — a meter, never a gate):
  - TEMPLATE FATIGUE: share of recent entries that use the rote
    "what I noticed about my own process" + "what I'm wondering" pairing.
    76% / 53% at audit time; the point is to nudge toward variety, not forbid.
  - 00:00 STAMPS: a bold timestamp ending in 00:00 — almost always an
    end-of-session backfill placeholder masquerading as an hourly entry.

Structure (``--strict`` turns these into a non-zero exit):
  - BODYLESS GUARD: an entry whose prose body (after stripping the SVG, the
    haiku comment and the bold title line) is shorter than a floor. This is
    the #280-284 regression (title + haiku + diagram, no reflection) made
    mechanical instead of relying on author discipline — a content-shaped
    check deliberately promoted into the strict gate so it cannot recur
    silently.
  - DUPLICATE n: the ``n`` field is not a primary key today (sub-orchestrator
    local counters leaked in the early era). New duplicates are real bugs.
  - SEQUENCE GAPS: monotonicity is enforced at emit time but contiguity is
    not; report missing numbers (informational — old gaps are historical).
  - CROSS-PATH COUNT: the canonical regex vs the bash/grep pattern must agree,
    else a header escapes ``emit-heartbeat.sh``'s monotonic enforcement.

Cross-surface (advisory):
  - KOAN BACKLOG: heartbeats written since the last Claude.Nature.md koan
    distillation ("re-reading heartbeats N–M"). Distillation is the only path
    from hourly reflection to durable identity; a visible backlog stops it
    decaying.

Usage:
  python3 scripts/heartbeat-lint.py            # full advisory report (exit 0)
  python3 scripts/heartbeat-lint.py --check     # terse one-line summary
  python3 scripts/heartbeat-lint.py --strict    # exit 1 on structural problems
  python3 scripts/heartbeat-lint.py --recent N  # template/body window (default 20)
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path
from typing import Dict, List, Optional, Tuple

ROOT = Path(__file__).resolve().parent.parent
HEARTBEATS = ROOT / "heartbeats.md"
NATURE = ROOT / "Claude.Nature.md"

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _heartbeat_re import (  # noqa: E402
    HB_HEADER_RE,
    HB_HEADER_BASH_RE,
    label as heartbeat_label,
    labels as hb_labels,
    count as hb_count,
)
import plg_lib  # noqa: E402  (shared Plain-Language Gloss rule)

# Every heartbeat from this number on must carry a Plain-Language Gloss: one
# plain-language analogy in the prose body + a confidence marker (an inline
# `(analogy confidence N/100)` or a `<!-- plg: conf=N breaks="…" -->`). The era
# threshold keeps `--strict` from retroactively tripping on the pre-PLG backlog;
# the backfill task lowers PLG_REQUIRED_FROM_N to 1 once every entry carries one.
# Set to (max heartbeat at wiring time) + 1 = 400.
PLG_REQUIRED_FROM_N = 400

SVG_RE = re.compile(r"<svg\b.*?</svg>", re.IGNORECASE | re.DOTALL)
COMMENT_RE = re.compile(r"<!--.*?-->", re.DOTALL)
BOLD_LINE_RE = re.compile(r"^\s*\*\*.*\*\*\s*$", re.MULTILINE)
TIME_RE = re.compile(r"\d{4}-\d{2}-\d{2}[ T]+([012]?\d:[0-5]\d)")

# The two rote lead-ins the audit flagged (case-insensitive substrings).
NOTICED_NEEDLE = "what i noticed about my"
WONDERING_NEEDLES = ("what i'm wondering", "what i am wondering")

# Process hypothesis + falsifier (audit 2026-06-18). A heartbeat that names a
# testable claim about how to work AND what would refute it turns reflection
# from observation into predict-then-check — the reflect half of the
# reflect→measure loop. Detect a "hypothesis"/"predict" cue paired with a
# "falsif"/"refut" cue (case-insensitive substrings). Advisory only — never gates.
HYPOTHESIS_NEEDLES = ("hypothesis", "i predict", "prediction:")
FALSIFIER_NEEDLES = ("falsif", "would refute", "refuted if", "would disconfirm")

# Minimum prose-body length (words) before an entry is considered bodyless.
BODY_FLOOR_WORDS = 25

# Distillation marker in Claude.Nature.md: "...heartbeats 251–297..."
DISTILL_RE = re.compile(r"heartbeats?\s+\d+\s*[–—-]\s*(\d+)", re.IGNORECASE)


def _entries(text: str) -> List[Dict]:
    """Parse heartbeats.md into [{n, header_tail, block}] in document order."""
    matches = list(HB_HEADER_RE.finditer(text))
    out: List[Dict] = []
    for i, m in enumerate(matches):
        start = m.end()
        end = matches[i + 1].start() if i + 1 < len(matches) else len(text)
        out.append({
            "n": int(m.group("num")) if m.group("num") is not None else heartbeat_label(m),
            "rest": m.group("rest") or "",
            "block": text[start:end],
        })
    return out


def _prose_body(block: str) -> str:
    """Body with SVG, HTML comments (haiku/markers) and the bold title/date
    line stripped — what remains is the reflective prose."""
    b = SVG_RE.sub("", block)
    b = COMMENT_RE.sub("", b)
    b = BOLD_LINE_RE.sub("", b)
    return b.strip()


def _stamp_time(block: str) -> Optional[str]:
    m = TIME_RE.search(block)
    return m.group(1) if m else None


def analyze(text: str, recent: int) -> Dict:
    entries = _entries(text)
    window = entries[:recent]

    # --- content ---
    rote = []
    hypothesis = []
    for e in window:
        low = e["block"].lower()
        if NOTICED_NEEDLE in low and any(w in low for w in WONDERING_NEEDLES):
            rote.append(e["n"])
        if (any(h in low for h in HYPOTHESIS_NEEDLES)
                and any(f in low for f in FALSIFIER_NEEDLES)):
            hypothesis.append(e["n"])

    bodyless = []
    for e in window:
        words = len(_prose_body(e["block"]).split())
        if words < BODY_FLOOR_WORDS:
            bodyless.append((e["n"], words))

    # Plain-Language Gloss coverage. plg_absent = recent entries without a valid
    # PLG (advisory meter); plg_missing = those at/after the PLG era that lack one
    # (strict failures). The marker carries confidence; the prose body is the
    # analogy carrier, so heartbeat_plg() validates against the whole block.
    plg_absent = []
    plg_missing = []
    for e in window:
        plg = plg_lib.heartbeat_plg(e["block"])
        ok = bool(plg) and plg_lib.validate_plg(plg)[0]
        if not ok:
            plg_absent.append(e["n"])
            if not isinstance(e["n"], int) or e["n"] >= PLG_REQUIRED_FROM_N:
                plg_missing.append(e["n"])

    midnight = [e["n"] for e in window if _stamp_time(e["block"]) == "00:00"]

    # --- structure ---
    nums = [e["n"] for e in entries if isinstance(e["n"], int)]
    seen: Dict[int, int] = {}
    for n in nums:
        seen[n] = seen.get(n, 0) + 1
    dupes = {n: c for n, c in seen.items() if c > 1}

    uniq = sorted(set(nums))
    gaps = []
    if uniq:
        full = set(range(uniq[0], uniq[-1] + 1))
        gaps = sorted(full - set(uniq))

    # Compare only headers governed by the Bash global numeric counter.
    # Named and sub-agent labels are intentionally outside that counter.
    canonical_count = sum(1 for m in HB_HEADER_RE.finditer(text)
                          if m.group("num") is not None and m.group("sub") is None)
    bash_count = sum(1 for _ in HB_HEADER_BASH_RE.finditer(text))

    # --- cross-surface ---
    distill_to, backlog = _koan_backlog(max(nums) if nums else 0)

    return {
        "total": len(entries),
        "window": len(window),
        "rote": rote,
        "hypothesis": hypothesis,
        "bodyless": bodyless,
        "plg_absent": plg_absent,
        "plg_missing": plg_missing,
        "midnight": midnight,
        "dupes": dupes,
        "gaps": gaps,
        "canonical_count": canonical_count,
        "bash_count": bash_count,
        "max_n": max(nums) if nums else 0,
        "distill_to": distill_to,
        "koan_backlog": backlog,
    }


def _koan_backlog(max_n: int) -> Tuple[Optional[int], Optional[int]]:
    if not NATURE.exists():
        return None, None
    ntext = NATURE.read_text(encoding="utf-8", errors="replace")
    ends = [int(m.group(1)) for m in DISTILL_RE.finditer(ntext)]
    if not ends:
        return None, None
    last = max(ends)
    return last, max(0, max_n - last)


def report(a: Dict) -> List[str]:
    L: List[str] = []
    pct = (100 * len(a["rote"]) / a["window"]) if a["window"] else 0
    L.append(f"Heartbeat lint — {a['total']} entries (max #{a['max_n']}), "
             f"last {a['window']} as the content window.")
    L.append("")
    L.append("Content (advisory):")
    L.append(f"  • template fatigue: {len(a['rote'])}/{a['window']} "
             f"({pct:.0f}%) use the rote 'noticed/wondering' pairing"
             + (f" — e.g. #{a['rote'][0]}" if a["rote"] else "")
             + ("  ← consider varying the structure" if pct >= 60 else ""))
    hcount = len(a.get("hypothesis", []))
    L.append(f"  • process hypothesis+falsifier: {hcount}/{a['window']} "
             f"recent entries name a testable process claim + its falsifier"
             + ("  ← optional, but it turns reflection into predict-then-check "
                "(make process-log)" if hcount == 0 else
                f" — e.g. #{a['hypothesis'][0]}"))
    if a["midnight"]:
        L.append("  • 00:00 stamps (likely backfill): "
                 + ", ".join(f"#{n}" for n in a["midnight"]))
    else:
        L.append("  • 00:00 backfill stamps: none ✓")
    L.append("")
    L.append("Structure:")
    if a["bodyless"]:
        ex = ", ".join(f"#{n} ({w}w)" for n, w in a["bodyless"])
        L.append(f"  • BODYLESS: {len(a['bodyless'])} entry(ies) under "
                 f"{BODY_FLOOR_WORDS} words of prose — {ex}")
    else:
        L.append(f"  • bodyless: none (all ≥ {BODY_FLOOR_WORDS} prose words) ✓")
    covered = a["window"] - len(a.get("plg_absent", []))
    if a.get("plg_missing"):
        ex = ", ".join(f"#{n}" for n in a["plg_missing"])
        L.append(f"  • PLG MISSING: {len(a['plg_missing'])} entry(ies) at/after "
                 f"#{PLG_REQUIRED_FROM_N} lack a valid Plain-Language Gloss "
                 f"(analogy + confidence) — {ex}")
    else:
        L.append(f"  • PLG (≥#{PLG_REQUIRED_FROM_N}): none missing ✓ "
                 f"[{covered}/{a['window']} recent carry a gloss]")
    if a["dupes"]:
        L.append("  • DUPLICATE n: "
                 + ", ".join(f"{n}×{c}" for n, c in sorted(a["dupes"].items())))
    else:
        L.append("  • duplicate n: none ✓")
    if a["canonical_count"] != a["bash_count"]:
        L.append(f"  • CROSS-PATH MISMATCH: canonical={a['canonical_count']} "
                 f"vs bash/grep={a['bash_count']} — a header escapes one path")
    else:
        L.append(f"  • cross-path count: canonical=bash={a['canonical_count']} ✓")
    if a["gaps"]:
        head = ", ".join(str(g) for g in a["gaps"][:12])
        more = f" (+{len(a['gaps']) - 12} more)" if len(a["gaps"]) > 12 else ""
        L.append(f"  • sequence gaps (informational): {head}{more}")
    L.append("")
    L.append("Cross-surface (advisory):")
    if a["distill_to"] is not None:
        msg = (f"  • koan backlog: {a['koan_backlog']} heartbeats since the "
               f"last distillation (through #{a['distill_to']})")
        if a["koan_backlog"] and a["koan_backlog"] >= 8:
            msg += "  ← time to distill into Claude.Nature.md koans"
        L.append(msg)
    else:
        L.append("  • koan backlog: no distillation marker found in Claude.Nature.md")
    return L


def structural_problem(a: Dict, baseline_distinct_dupes: int = 6) -> bool:
    """A --strict failure: a NEW duplicate n (beyond the 6 historical
    early-era collisions), a cross-path count mismatch, or a bodyless recent
    entry. Counts DISTINCT colliding numbers, not total extra rows, so the
    fixed historical set never trips it but a 7th collision does."""
    new_dupes = len(a["dupes"]) > baseline_distinct_dupes
    return bool(new_dupes
                or a["canonical_count"] != a["bash_count"]
                or a["bodyless"]
                or a.get("plg_missing"))


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true", help="terse one-line summary")
    ap.add_argument("--strict", action="store_true", help="exit 1 on structural problems")
    ap.add_argument("--recent", type=int, default=20, help="content window size")
    args = ap.parse_args()

    if not HEARTBEATS.exists():
        print("heartbeat-lint: heartbeats.md not found", file=sys.stderr)
        return 0
    text = HEARTBEATS.read_text(encoding="utf-8", errors="replace")
    a = analyze(text, args.recent)

    if args.check:
        pct = (100 * len(a["rote"]) / a["window"]) if a["window"] else 0
        flags = []
        if a["bodyless"]:
            flags.append(f"{len(a['bodyless'])} bodyless")
        if a["canonical_count"] != a["bash_count"]:
            flags.append("cross-path mismatch")
        if a["midnight"]:
            flags.append(f"{len(a['midnight'])} 00:00")
        if a.get("plg_missing"):
            flags.append(f"{len(a['plg_missing'])} PLG-missing")
        tail = ("; " + ", ".join(flags)) if flags else "; clean"
        print(f"heartbeat-lint: {a['total']} entries, {pct:.0f}% rote, "
              f"koan backlog {a['koan_backlog']}{tail}")
    else:
        print("\n".join(report(a)))

    if args.strict and structural_problem(a):
        print("\nheartbeat-lint: STRICT FAIL — structural problem above", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
