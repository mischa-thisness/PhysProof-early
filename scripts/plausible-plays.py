#!/usr/bin/env python3
"""
plausible-plays.py — Synthesize 2-4 concrete session strategies for Claude to pick from.

Inputs: .sorry-db, .priority-ranking.json, data/experiment-benchmark.json (if present),
Claude.Nature.md (latest heartbeat), and recent carry-forward directives.

Heuristics:
  - If any open sorry has RED verdict AND hasn't been tried in >3 sessions → "attempt X"
    is a play.
  - If proof pool is dry (0 ready) or all FATIGUED → propose validation-breadth play
    targeting the smallest domain.
  - Always include a tooling play based on heartbeat's "wondering".
  - Always include a refactor / architectural play if a recurring blocker names one
    (e.g., UniformSpace.Completion).

Output: 3 numbered plays with rationale, effort estimate, risk, precedent.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Dict, List, Optional, Tuple
from collections import Counter

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _heartbeat_re import HB_HEADER_RE  # noqa: E402
from _sorry_classify import is_permanent  # noqa: E402  (s849: shared router)


def load(p: Path):
    if not p.exists():
        return None
    try:
        return json.loads(p.read_text(encoding="utf-8", errors="replace"))
    except Exception:
        return None


def latest_heartbeat_directive(nature_path: Path) -> Optional[str]:
    if not nature_path.exists():
        return None
    txt = nature_path.read_text(encoding="utf-8", errors="replace")
    # Locate the newest heartbeat block via the CANONICAL header regex
    # (scripts/_heartbeat_re.py — covers the sub-agent and double-space
    # header forms a hand-rolled copy would miss; prepend convention means
    # the first header in the file is the most recent), then search for the
    # directive label within that block ONLY — never fall through to an
    # older heartbeat's directive. The label has drifted across sessions:
    # older HBs use "What I want to say to the next me", newer (HB59+) use
    # "What I want the next me to know". Accept either form, and either
    # `:**` or `.**` as the terminator.
    headers = list(HB_HEADER_RE.finditer(txt))
    if not headers:
        return None
    block_start = headers[0].end()
    block_end = headers[1].start() if len(headers) > 1 else len(txt)
    block = txt[block_start:block_end]
    m = re.search(
        r"- \*\*(?:What I want to say to the next me|What I want the next me to know)[:.]\*\*\s*(.*?)(?=\n- \*\*|\n---|\n### |\Z)",
        block,
        flags=re.DOTALL,
    )
    if m:
        return re.sub(r"\s+", " ", m.group(1)).strip()[:500]
    return None


def smallest_domain(benchmark_path: Path) -> Optional[Tuple[str, int]]:
    """Return the domain with the smallest experiment count, excluding 'other'."""
    if not benchmark_path.exists():
        return None
    try:
        data = json.loads(benchmark_path.read_text(encoding="utf-8", errors="replace"))
    except Exception:
        return None
    counts = Counter()
    for ent in data.get("experiments", data) if isinstance(data, dict) else data:
        if not isinstance(ent, dict):
            continue
        d = ent.get("domain") or ent.get("category")
        if d and d != "other":
            counts[d] += 1
    if not counts:
        return None
    return min(counts.items(), key=lambda kv: kv[1])


def recurring_named_blocker(sorry_db: dict) -> Optional[Tuple[str, int]]:
    """Return the most-shared named blocker and its count across open sorrys."""
    counter = Counter()
    for s in sorry_db.get("sorrys", []):
        if s.get("status") != "open":
            continue
        for t in s.get("tags", []) or []:
            ts = str(t)
            if "completion" in ts.lower() or "tensor" in ts.lower() or "mathlib-blocker" in ts.lower():
                counter[ts] += 1
        reason = s.get("blocked_reason") or s.get("reason") or ""
        m = re.search(r"(UniformSpace\.Completion|CompleteSpace [^,\n]+|SymmetricPower|ExteriorPower)",
                      str(reason))
        if m:
            counter[m.group(1)] += 1
    if not counter:
        return None
    return counter.most_common(1)[0]


def open_tried_recently(sorry_db: dict) -> Tuple[int, int]:
    """Returns (open_with_recent_attempts, open_without)."""
    with_ = 0
    without = 0
    for s in sorry_db.get("sorrys", []):
        if s.get("status") != "open":
            continue
        hist = s.get("attempt_history") or s.get("attempts") or []
        if len(hist) >= 3:
            with_ += 1
        else:
            without += 1
    return with_, without


def render_play(num: int, title: str, rationale: str, effort: str, risk: str,
                precedent: str, unblocks: str = "") -> str:
    out = [f"### Play {num}: {title}"]
    out.append(f"- **Rationale:** {rationale}")
    out.append(f"- **Effort:** {effort}")
    out.append(f"- **Risk:** {risk}")
    if precedent:
        out.append(f"- **Precedent:** {precedent}")
    if unblocks:
        out.append(f"- **Unblocks:** {unblocks}")
    return "\n".join(out)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--sorry-db", default=".sorry-db")
    ap.add_argument("--priority", default=".priority-ranking.json")
    ap.add_argument("--benchmark", default="data/experiment-benchmark.json")
    ap.add_argument("--nature", default="Claude.Nature.md")
    args = ap.parse_args()

    db = load(Path(args.sorry_db))
    if not db:
        print("_(sorry-db unavailable — no plays synthesized)_")
        return 0
    pri = load(Path(args.priority)) or {}
    heartbeat_dir = latest_heartbeat_directive(Path(args.nature))
    if not heartbeat_dir and args.nature == "Claude.Nature.md":
        heartbeat_dir = latest_heartbeat_directive(Path("heartbeats.md"))

    # s849: permanent-by-design admissions never count as open/ready plays,
    # regardless of what the status field says (shared classifier wins).
    total_open = sum(1 for s in db.get("sorrys", [])
                     if s.get("status") == "open" and not is_permanent(s))
    ready_count = sum(1 for s in db.get("sorrys", [])
                      if s.get("status") == "ready" and not is_permanent(s))
    # s711: count triage FATIGUED verdicts from the ranking (the authoritative
    # per-target verdict), not tag substrings — the tag scan always read 0 and
    # produced the flatly false "N open, 0 FATIGUED ... KEEP TRYING" play while
    # the same briefing's triage table showed 11 FATIGUED walls.
    fatigued_count = sum(
        1
        for t in pri.get("targets", [])
        if str(t.get("triage_verdict", "")).upper() == "FATIGUED"
    )

    # Compute domain gaps
    dom = smallest_domain(Path(args.benchmark))

    # Recurring blocker
    blocker_info = recurring_named_blocker(db)

    plays: List[str] = []
    idx = 1

    # Play A: proof attack (if any ready target exists or if RED-but-untried)
    if ready_count > 0:
        targets = pri.get("targets") or []
        top = None
        for t in targets:
            # s711: the ranking carries 'triage_verdict' and 'name' — the old
            # keys ('verdict', 'target') never existed, so the FATIGUED filter
            # was a no-op and the play always rendered the placeholder.
            if str(t.get("triage_verdict", "")).upper() != "FATIGUED":
                top = t
                break
        tgt_name = (top or {}).get("name", "<top ready target>")
        plays.append(render_play(
            idx,
            f"Attack `{tgt_name}`",
            f"Top of priority ranking is `{tgt_name}` with a non-FATIGUED verdict. Apply the Effort Protocol attempt ladder.",
            "1–3 hrs depending on difficulty rating",
            "standard proof risk",
            "session history shows ready targets proved at ~60% rate when picked top-down",
            "score impact cascades to dependents",
        ))
        idx += 1
    elif total_open > 0 and fatigued_count < total_open:
        plays.append(render_play(
            idx,
            "Re-enter open-sorry attempt ladder",
            f"{total_open} open, {fatigued_count} FATIGUED — at least {total_open - fatigued_count} have room to move. "
            "RED verdict means KEEP TRYING.",
            "1–3 hrs per target, apply `make effort TARGET=<name>` discipline",
            "may still hit named blocker — if so, write POSTMORTEM, don't silent-sorry",
            "Effort Protocol: tokens-as-quota, no time-based bail",
        ))
        idx += 1

    # Play B: validation-breadth (if domain is sparse)
    if dom:
        domain, cnt = dom
        plays.append(render_play(
            idx,
            f"Extend `{domain}` benchmark domain (currently {cnt} experiments)",
            f"`{domain}` is the smallest non-`other` domain in `data/experiment-benchmark.json`. "
            "Pattern-proven: take a proved kernel-verified theorem's numeric content and expose it as "
            "a `TestablePrediction` entry with DOI + consistency bound.",
            "~1 hr per test file; 3-5 theorems per file is typical",
            "diminishing returns — heartbeat 58 flagged 3× saturation for same-pattern iteration",
            "sessions 261–265 delivered 5 files this way; benchmark total +7 per session",
            "adds empirical-grounding bytes to dashboard without proof-pool work",
        ))
        idx += 1

    # Play C: architectural refactor (if shared blocker exists)
    if blocker_info:
        blocker, blocker_count = blocker_info
        plays.append(render_play(
            idx,
            f"Start `{blocker}` refactor in isolated worktree",
            f"Recurring named blocker `{blocker}` is confirmed missing in Mathlib v4.30. "
            "Doing it in PhysProof (as a localized definition/instance) unblocks multiple open sorrys.",
            "multi-session — this is architectural work, not a proof",
            "high — single session may show no visible progress; needs dedicated worktree + branch",
            "no prior attempt at this scope; precedent exists for Lp-via-def pattern (GOTCHAS.md #7)",
            f"{blocker_count:d} open sorrys share this blocker class",
        ))
        idx += 1

    # Play D: tooling / meta (from heartbeat directive)
    if heartbeat_dir:
        # Extract the first concrete "do X" from the heartbeat
        action_match = re.search(r"(?:is |move is |hour.\s*move is )(not )?to ([a-zA-Z][^.\n]+)", heartbeat_dir)
        action = ""
        if action_match and not action_match.group(1):
            action = action_match.group(2).strip()
        plays.append(render_play(
            idx,
            "Honor the last heartbeat's directive",
            f"Latest heartbeat directive (verbatim, trimmed): *\"{heartbeat_dir[:400]}…\"*" if len(heartbeat_dir) > 400
            else f"Latest heartbeat directive: *\"{heartbeat_dir}\"*",
            "whatever the directive implies — read the heartbeat in full first",
            "low — following your own recent strategic thinking",
            "heartbeats 55–58 have been load-bearing directives for the session following",
            action or "whatever the directive implies",
        ))
        idx += 1

    if not plays:
        plays.append(render_play(
            1,
            "Default: proof-pool scan + open questions thread",
            "No specific play surfaced from heuristics. Read the open-questions section of Claude.Nature.md, "
            "pick one koan, attempt a 30-minute probe.",
            "30–60 min per koan",
            "low — exploratory work",
            "heartbeats capture koans that have been productive seeds in past sessions",
        ))

    print("*Three-to-four concrete plays synthesized from sorry-db, priority ranking, "
          "heartbeat directive, and domain gaps. Pick one or propose another.*\n")
    print("\n\n".join(plays))
    return 0


if __name__ == "__main__":
    sys.exit(main())
