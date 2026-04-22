#!/usr/bin/env python3
"""
strategy-card.py — Per-target strategy effectiveness card.

For each open sorry (or a given TARGET), produce a markdown card:
  - RECOMMENDED strategies with win rates from .strategy-index.json
  - AVOID strategies (loss rates)
  - Attempt history summary (from .sorry-db attempt_history)
  - Named blockers (from sorry-db tags)
  - Related proved-in-module count
  - Verdict
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional
from collections import Counter


def load_json(p: Path) -> Any:
    if not p.exists():
        return None
    try:
        return json.loads(p.read_text(encoding="utf-8", errors="replace"))
    except Exception:
        return None


ACTIVE_STATUSES = {"open", "stuck", "blocked", "ready", "in_progress"}


def open_sorrys(db: dict) -> List[dict]:
    out: List[dict] = []
    for s in db.get("sorrys", []):
        if s.get("status") in ACTIVE_STATUSES:
            out.append(s)
    return out


def module_of(name: str) -> str:
    """Heuristic: take the part before the last '.' (or first '.') as module."""
    if "." in name:
        parts = name.split(".")
        if len(parts) >= 2:
            return ".".join(parts[:-1])
    return name


def module_stats(db: dict, module: str) -> Dict[str, int]:
    """Count done/open/stuck in the same module."""
    stats = Counter()
    for s in db.get("sorrys", []):
        nm = s.get("name", "")
        if nm.startswith(module + ".") or s.get("file", "").endswith(module.replace(".", "/") + ".lean"):
            stats[s.get("status", "unknown")] += 1
    return dict(stats)


def named_blocker(s: dict) -> Optional[str]:
    """Extract a named Mathlib / infrastructure blocker from tags or reason."""
    candidates = []
    for tag in s.get("tags", []) or []:
        t = str(tag).lower()
        if "mathlib" in t or "blocker" in t or "completion" in t or "tensor" in t or "infinite-dim" in t:
            candidates.append(str(tag))
    reason = s.get("blocked_reason") or s.get("reason") or ""
    if isinstance(reason, str) and ("Mathlib" in reason or "missing" in reason.lower()):
        candidates.append(reason[:120])
    seen = set()
    uniq = []
    for c in candidates:
        if c not in seen:
            seen.add(c)
            uniq.append(c)
    return " / ".join(uniq) if uniq else None


def strategy_history(s: dict) -> List[dict]:
    hist = s.get("attempt_history") or s.get("attempt_log") or []
    if isinstance(hist, list):
        return hist
    # `attempts` may be an integer count rather than a list
    return []


def bucket_outcomes(history: List[dict]) -> Dict[str, Dict[str, int]]:
    """Per-strategy-prefix bucket: {'mathlib-lookup': {'fail': 3, 'success': 0}, ...}"""
    buckets: Dict[str, Counter] = {}
    for att in history:
        strat = str(att.get("strategy") or att.get("strategy_family") or "unknown")
        prefix = strat.split(":", 1)[0].strip().lower() or "unknown"
        result = str(att.get("result") or att.get("outcome") or "fail").lower()
        buckets.setdefault(prefix, Counter())[result] += 1
    return {k: dict(v) for k, v in buckets.items()}


def render_card(s: dict, db: dict, strategy_index: dict) -> str:
    name = s.get("name", "<unknown>")
    difficulty = s.get("difficulty") or s.get("calibrated_difficulty") or "unknown"
    status_tags = s.get("tags", []) or []
    hist = strategy_history(s)
    attempts = len(hist)
    families = len({str(a.get("strategy","")).split(":",1)[0] for a in hist if a.get("strategy")})

    out: List[str] = []
    out.append(f"### `{name}`")
    out.append(f"- **Difficulty:** {difficulty} · **Attempts logged:** {attempts} · **Strategy families:** {families}")
    if status_tags:
        out.append(f"- **Tags:** {', '.join(str(t) for t in status_tags)}")

    blocker = named_blocker(s)
    if blocker:
        out.append(f"- **Named blocker:** `{blocker}`")

    mod = module_of(name)
    mstats = module_stats(db, mod)
    if mstats:
        stat_parts = [f"{k}: {v}" for k, v in sorted(mstats.items())]
        out.append(f"- **Module ({mod}):** {', '.join(stat_parts)}")

    # Per-target effectiveness from attempt history
    buckets = bucket_outcomes(hist)
    if buckets:
        lines = []
        for prefix, counts in sorted(buckets.items()):
            total = sum(counts.values())
            succ = counts.get("success", 0) + counts.get("partial", 0)
            rate = int(100 * succ / total) if total else 0
            detail = ", ".join(f"{k}={v}" for k, v in counts.items())
            verdict = "AVOID" if rate == 0 and total >= 2 else ("RECOMMEND" if rate >= 50 else "TRIED")
            lines.append(f"  - `{prefix}` — {verdict} ({succ}/{total} hit, {rate}%): {detail}")
        out.append("- **Strategies attempted on this target:**")
        out.extend(lines)
    else:
        out.append("- **Strategies attempted on this target:** _(none logged — ladder is cold)_")

    # Cross-target strategy effectiveness from strategy-index (module-level)
    if strategy_index:
        eff = strategy_index.get("effectiveness") or {}
        if isinstance(eff, dict):
            # Look for keys matching this module
            hits = [(k, v) for k, v in eff.items() if mod in str(k) or name in str(k)]
            if hits:
                out.append("- **Module-level strategy index hits:**")
                for k, v in hits[:4]:
                    out.append(f"  - `{k}` → {json.dumps(v)[:180]}")

    # Verdict
    verdict = "KEEP TRYING (RED)"
    if attempts >= 5 and families >= 3 and blocker:
        verdict = "MATHLIB-BLOCKER confirmed — pivot to validation-breadth is authorized"
    elif attempts >= 5 and families >= 3:
        verdict = "EFFORT MET — post-mortem required before bail"
    elif attempts == 0:
        verdict = "COLD START — run through the attempt ladder"
    out.append(f"- **Verdict:** {verdict}")
    return "\n".join(out)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--sorry-db", default=".sorry-db")
    ap.add_argument("--strategy-index", default=".strategy-index.json")
    ap.add_argument("--target", help="Render a single target card")
    args = ap.parse_args()

    db = load_json(Path(args.sorry_db))
    if not db:
        print("_(sorry-db unavailable — run `make scan`)_")
        return 0
    sidx = load_json(Path(args.strategy_index)) or {}

    if args.target:
        hits = [s for s in db.get("sorrys", []) if s.get("name") == args.target]
        if not hits:
            print(f"_(target `{args.target}` not found in sorry-db)_")
            return 0
        print(render_card(hits[0], db, sidx))
        return 0

    opens = open_sorrys(db)
    if not opens:
        print("_(no open sorrys — nothing to card)_")
        return 0

    print(f"*Per-target strategy cards for {len(opens)} open sorry(s):*\n")
    for s in opens:
        print(render_card(s, db, sidx))
        print()
    return 0


if __name__ == "__main__":
    sys.exit(main())
