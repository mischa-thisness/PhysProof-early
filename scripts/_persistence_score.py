#!/usr/bin/env python3
"""_persistence_score.py — the ONE canonical target-priority base score.

Encodes the project's "never give up, keep trying the hard problems" directive
(2026-06-18 effort-procedure audit) as the scoring philosophy shared by
next-target.py and contagion-priority.py.

The OLD formula (`blocks*10 - diff*3 - attempts*2 - stuck*5`, comment
"diminishing returns") was structurally anti-persistence: every attempt LOWERED
a target's rank, harder targets ranked LOWER, and stuck subtracted more. That
buried exactly the targets the directive says to grind — the audit found all 12
attackable targets frozen at <=3 attempts because the ranker pushed them down.

The NEW base inverts that. A target that is UNDER the effort floor and/or has
gone STALE should rank UP, not down, and difficulty is never a penalty:

  base = blocks*10                      (contagion / unblocking value — kept)
       + persistence_boost             (under the 5-attempt floor -> rank UP)
       + staleness_boost               (sessions since last real attempt -> rank UP)
       + diff_boost                    (harder -> mild rank UP; we grind hard ones)
       + has_strategy_bonus + def_bonus

Contagion bonuses, poison penalties, sketch/triage adjustments stay in the
callers — this helper computes only the base every caller agreed on.
"""
from __future__ import annotations

# Difficulty -> magnitude (trivial easiest .. very-hard hardest). Shared by both
# callers; kept identical to their historical maps so nothing else shifts.
DIFFICULTY_SCORES = {
    'trivial': 1, 'easy': 2, 'medium': 3,
    'hard': 5, 'very-hard': 8, 'unknown': 4,
}

# Effort floor from docs/EFFORT-PROTOCOL.md. A target below this many attempts is
# under-invested and must keep being tried — so it ranks UP, not down.
ATTEMPT_FLOOR = 5

# Tuning weights. Persistence + staleness dominate so the neglected hard targets
# float to the top of the list; difficulty is a gentle positive nudge.
_PERSISTENCE_W = 6      # per attempt below the floor (0 attempts -> +30)
_STALENESS_W = 3        # per session since last attempt, capped
_STALENESS_CAP = 12     # max staleness sessions counted (-> +36)
_DIFF_W = 1             # harder ranks slightly higher (never a penalty)


def _max_session_in_history(entry: dict) -> int | None:
    """Largest session number recorded in this entry's attempt history, or None.

    Reads both the explicit `last_attempt_session` field (written by attempt-log
    once R2 lands) and any `session` keys inside `attempt_history`, so it works
    on a half-migrated db.
    """
    sessions = []
    las = entry.get('last_attempt_session')
    if isinstance(las, int):
        sessions.append(las)
    for a in entry.get('attempt_history', []) or []:
        s = a.get('session') if isinstance(a, dict) else None
        if isinstance(s, int):
            sessions.append(s)
    return max(sessions) if sessions else None


def current_session(db: dict) -> int:
    """Best-effort 'now' session number: the max session seen across all attempt
    histories in the db. Self-contained (no JOURNAL parsing). Returns 0 if the db
    carries no attempt provenance at all (then staleness contributes nothing)."""
    best = 0
    for s in db.get('sorrys', []):
        m = _max_session_in_history(s)
        if m is not None and m > best:
            best = m
    return best


def sessions_since_last_attempt(entry: dict, cur_session: int) -> int:
    """How many sessions since this target was last attempted. A never-attempted
    target is treated as maximally stale (cur_session), so totally-neglected
    targets scream loudest. 0 when we have no session clock."""
    if cur_session <= 0:
        return 0
    last = _max_session_in_history(entry)
    if last is None:
        return cur_session          # never attempted -> as stale as it gets
    return max(0, cur_session - last)


def persistence_base(entry: dict, cur_session: int = 0, *,
                     has_strategy_bonus: int = 0, def_bonus: int = 0) -> int:
    """The shared base score. Higher = work on this sooner.

    `cur_session` should come from current_session(db); pass 0 to disable the
    staleness term (e.g. when the caller has no db handle)."""
    blocks = len(entry.get('blocks', []))
    diff = DIFFICULTY_SCORES.get(entry.get('difficulty', 'unknown'), 4)
    attempts = entry.get('attempts', 0) or 0

    under_floor = max(0, ATTEMPT_FLOOR - attempts)
    persistence_boost = under_floor * _PERSISTENCE_W
    staleness_boost = min(sessions_since_last_attempt(entry, cur_session),
                          _STALENESS_CAP) * _STALENESS_W
    diff_boost = diff * _DIFF_W

    return (blocks * 10
            + persistence_boost
            + staleness_boost
            + diff_boost
            + has_strategy_bonus
            + def_bonus)
