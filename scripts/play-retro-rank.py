#!/usr/bin/env python3
"""
play-retro-rank.py — Per-kind + per-target hit rates for play annotations.

Reads: .retrospective.json, .sorry-db, JOURNAL/session-*.md (last 8).
Writes: .play-retro.json

Consumed by plausible-plays.py to annotate each play with historical
accuracy + per-target track record. Prevents the "0% hit rate play
keeps being proposed" failure mode observed in sessions 263-267.

Schema:
  {
    "generated": "<ISO>",
    "window_last_n": 8,
    "overall_hit_rate": 0.0,
    "overall_journal_score_avg": 82.0,
    "by_kind": {
      "validation-breadth": {"sessions": 7, "proved_sessions": 7, "hit_rate": 1.0},
      "proof-attack":       {"sessions": 1, "proved_sessions": 0, "hit_rate": 0.0},
      ...
    },
    "by_target": {
      "BosonNParticleSpace.instCompleteSpace": {
        "attempts": 0, "proved": false, "hit_rate": 0.0,
        "sessions_attempted": [], "mathlib_blocked": true
      }
    }
  }

Kinds are derived heuristically from session journals:
  - "proof-attack"         — proved_count > 0 AND non-validation proofs
  - "validation-breadth"   — benchmark/test file added, no proof work
  - "architectural-refactor" — journal mentions "refactor" / "rewrite" / new module
  - "tooling-meta"         — script/doc/dashboard edits only
  - "unknown"              — can't classify
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path
from typing import Dict, List, Optional, Set


WINDOW_DEFAULT = 8


def load_retrospective(path: Path) -> Optional[dict]:
    if not path.exists():
        return None
    try:
        return json.loads(path.read_text(encoding="utf-8", errors="replace"))
    except Exception:
        return None


def load_sorry_db(path: Path) -> Optional[dict]:
    if not path.exists():
        return None
    try:
        return json.loads(path.read_text(encoding="utf-8", errors="replace"))
    except Exception:
        return None


def _classify_session_kind(journal_text: str, proved_count: int) -> str:
    """Classify a session's play-kind from its journal body + proved count.

    Heuristic priority:
      1. "validation-breadth" — text contains 'benchmark' or 'Test.lean' and no proof work
      2. "proof-attack" — proved_count > 0 and real proofs visible
      3. "architectural-refactor" — mentions refactor/rewrite/new module
      4. "tooling-meta" — only scripts/docs/dashboard mentioned
      5. "unknown" — default
    """
    if not journal_text:
        return "unknown"
    low = journal_text.lower()

    # Validation-breadth: new Test.lean file OR benchmark entry OR empirical section
    if re.search(r"(benchmark|`.*test\.lean`|testableprediction|measurement|empirical)", low):
        if proved_count == 0 or re.search(r"validation.breadth|validation.extension", low):
            return "validation-breadth"

    # Proof-attack: proved count > 0 AND a proof-heavy journal
    if proved_count > 0 and re.search(r"(## what we proved|closed sorry|new theorem|proved `)", low):
        return "proof-attack"

    # Architectural refactor
    if re.search(r"(refactor|rewrite|new module|restructure|architectural)", low):
        return "architectural-refactor"

    # Tooling / meta
    if re.search(r"(script|dashboard|classifier|briefing|composer|helper)", low):
        return "tooling-meta"

    return "unknown"


def _session_journal_text(project_dir: Path, session_num: int) -> str:
    p = project_dir / "JOURNAL" / f"session-{session_num:03d}.md"
    if not p.exists():
        return ""
    try:
        return p.read_text(encoding="utf-8", errors="replace")
    except Exception:
        return ""


def _proved_count_from_journal(journal_text: str) -> int:
    """Count backticked identifiers in 'What we proved' / similar sections."""
    if not journal_text:
        return 0
    m = re.search(
        r"##\s+(?:what we proved|proved this session|closed sorrys?)(.*?)(?=\n##\s|\Z)",
        journal_text,
        flags=re.IGNORECASE | re.DOTALL,
    )
    if not m:
        return 0
    body = m.group(1)
    return len(re.findall(r"(?m)^\s*[-*]\s+`[^`]+`", body[:4000]))


def build_by_kind(retro: dict, project_dir: Path, window: int) -> Dict[str, dict]:
    """For each session in window, classify kind + track proved status.
    Returns {kind: {sessions, proved_sessions, hit_rate}}."""
    out: Dict[str, dict] = {}
    sessions = retro.get("sessions") or []
    if not sessions:
        return out
    windowed = sessions[-window:]
    for entry in windowed:
        sess_num = entry.get("session")
        if not sess_num:
            continue
        journal = _session_journal_text(project_dir, sess_num)
        proved = _proved_count_from_journal(journal)
        # Fall back to retrospective.targets_proved if journal is a stub
        if proved == 0 and entry.get("targets_proved", 0):
            proved = int(entry["targets_proved"])
        kind = _classify_session_kind(journal, proved)
        bucket = out.setdefault(
            kind,
            {"sessions": 0, "proved_sessions": 0, "hit_rate": 0.0, "session_ids": []},
        )
        bucket["sessions"] += 1
        bucket["session_ids"].append(sess_num)
        if proved > 0:
            bucket["proved_sessions"] += 1

    for kind, bucket in out.items():
        if bucket["sessions"]:
            bucket["hit_rate"] = round(bucket["proved_sessions"] / bucket["sessions"], 3)
    return out


def build_by_target(db: dict, window_sessions: Set[int]) -> Dict[str, dict]:
    """Per-target attempts + proved status. Window by session if attempt_history
    carries session numbers; otherwise count all attempts."""
    out: Dict[str, dict] = {}
    for s in db.get("sorrys", []):
        name = s.get("name", "").strip()
        if not name:
            continue
        # Strip Lean kind prefix ("instance ", "theorem ", ...) for cleaner keys
        bare = re.sub(r"^(?:instance|theorem|def|lemma|abbrev|structure)\s+", "", name)
        history = s.get("attempt_history") or []
        attempts_in_window: List[int] = []
        for a in history:
            sess = a.get("session", 0)
            if sess and (not window_sessions or sess in window_sessions):
                attempts_in_window.append(sess)
        status = (s.get("status") or "open").lower()
        proved = status == "done"
        tags = [str(t).lower() for t in (s.get("tags") or [])]
        out[bare] = {
            "attempts": len(attempts_in_window),
            "proved": proved,
            "hit_rate": 1.0 if proved and attempts_in_window else 0.0,
            "sessions_attempted": sorted(set(attempts_in_window)),
            "mathlib_blocked": "mathlib-blocker" in tags,
            "status": status,
        }
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--retro", default=".retrospective.json")
    ap.add_argument("--sorry-db", default=".sorry-db")
    ap.add_argument("--window", type=int, default=WINDOW_DEFAULT)
    ap.add_argument("--output", default=".play-retro.json")
    ap.add_argument("--project-dir", default=".")
    args = ap.parse_args()

    project_dir = Path(args.project_dir).resolve()
    retro = load_retrospective(project_dir / args.retro)
    db = load_sorry_db(project_dir / args.sorry_db)
    if not retro:
        print(f"no retrospective.json at {args.retro}", file=sys.stderr)
        return 1
    if not db:
        print(f"no sorry-db at {args.sorry_db}", file=sys.stderr)
        return 1

    sessions = retro.get("sessions") or []
    windowed = sessions[-args.window:]
    hit_rates = [s.get("target_hit_rate", 0.0) for s in windowed]
    overall_hr = round(sum(hit_rates) / max(len(hit_rates), 1), 3)
    journal_scores = [s.get("journal_score", 0) for s in windowed if s.get("journal_score")]
    overall_journal = round(sum(journal_scores) / max(len(journal_scores), 1), 1) if journal_scores else 0.0
    window_session_ids = {s.get("session") for s in windowed if s.get("session")}

    by_kind = build_by_kind(retro, project_dir, args.window)
    by_target = build_by_target(db, window_session_ids)

    payload = {
        "generated": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "window_last_n": args.window,
        "window_session_ids": sorted(window_session_ids),
        "overall_hit_rate": overall_hr,
        "overall_journal_score_avg": overall_journal,
        "by_kind": by_kind,
        "by_target": by_target,
    }

    out_path = project_dir / args.output
    out_path.write_text(json.dumps(payload, indent=2, sort_keys=True), encoding="utf-8")
    print(
        f"Wrote {out_path} · overall_hit_rate={overall_hr} · "
        f"kinds={len(by_kind)} · targets={len(by_target)}",
        file=sys.stderr,
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
