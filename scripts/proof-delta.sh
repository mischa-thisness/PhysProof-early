#!/usr/bin/env bash
#
# proof-delta.sh — the session proof delta, computed in ONE place.
#
# Sourced by scripts/end-session.sh, scripts/superend-session.sh and
# tests/end-session-proof-delta.sh, so the fixture exercises the shipped code
# instead of re-implementing its arithmetic.
#
# ── Why this file exists (prop-2026-09-12-002, approved s904) ────────────────
#
# The close-out used to compute `NEW_PROOFS=$((DONE - BEFORE_DONE))` where the
# two operands came from DIFFERENT metrics:
#
#   BEFORE_DONE  <- `.sorry-db` stats.done
#   DONE         <- the sorry scanner's stats line
#
# `.sorry-db` stats.done is metric-AMBIGUOUS: it holds whichever census the last
# writer left there.
#
#   * scripts/sorry-scan.sh writes the RAW census.
#   * scripts/classify-proof-kind.py then REPAIRS it to the honest headline and
#     stamps `stats.done_source` (it is the single writer of the headline since
#     s837), preserving the raw figure as `stats.done_scanner_raw`.
#   * scripts/_sorry_stats.py `recount_stats` REPLACES the whole stats dict with
#     the raw census again and DELETES both `done_source` and
#     `done_scanner_raw`. It is called by `update-sorry.py` and by
#     `register-axiom-discharged.py` — i.e. by the documented per-proof
#     mark-done workflow (docs/PARALLEL-SESSIONS.md step 7, run immediately
#     before `make end`).
#
# So the old subtraction was raw-minus-honest, a constant equal to the
# honest-count exclusion set, and the live feed published it as each session's
# new proofs. Measured in JOURNAL/activity.log + JOURNAL/activity-archive/:
# fifteen session_end events carried a wrong count — s837 and s838 read
# "2 proved" (the 684/682 gap of the day) and s888, s889, s891-894, s896-900,
# s903, s904 each read "20 proved" (the 677/657 gap). Sessions in between looked
# correct only because the two censuses agreed.
#
# Reading `.sorry-db` stats.done on BOTH sides does NOT fix it: on exactly the
# sessions that recorded a proof, the mid-session recount leaves the baseline
# raw while the post-classifier value is honest, and the same constant comes
# back with its sign flipped. The fix therefore takes both operands from
# `.proof-kind-summary.json`'s `headline_done` — the one field with a single
# writer (classify-proof-kind.py; every other reference in scripts/ is a read)
# and which no recount touches.
#
# ── Known limit, stated rather than hidden ──────────────────────────────────
#
# The baseline is read at the top of close-out, so it is "the honest headline as
# the close-out began". If a session runs `make honesty` (or anything else that
# invokes classify-proof-kind.py) AFTER landing a proof and BEFORE `make end`,
# the baseline moves forward with it and the reported delta understates the
# session by that much. That is a smaller and more honest error than a constant,
# and it is why `proof_delta_compute` reports `unavailable` rather than guessing
# when either operand is missing.

# proof_delta_headline [summary_path]
#   Echo the honest headline done count, or nothing at all when it cannot be
#   established. Never echoes a raw census: the field it reads has one writer.
proof_delta_headline() {
    python3 -c '
import json, sys
try:
    with open(sys.argv[1]) as fh:
        d = json.load(fh)
except Exception:
    sys.exit(0)
v = d.get("headline_done")
if isinstance(v, bool) or not isinstance(v, int) or v < 0:
    sys.exit(0)
print(v)
' "${1:-.proof-kind-summary.json}" 2>/dev/null
}

# proof_delta_is_number <value>
#   True for an optionally-negative decimal integer, false for anything else
#   (empty, "unavailable", "12a", "--3").
proof_delta_is_number() {
    case "${1:-}" in
        ''|-)            return 1 ;;
        -*[!0-9]*)       return 1 ;;
        [!-]*[!0-9]*)    return 1 ;;
        *[!0-9-]*)       return 1 ;;
        *)               return 0 ;;
    esac
}

# proof_delta_compute <before> <after>
#   Echo the signed delta, or the literal `unavailable` when either operand is
#   not a number. A negative result is returned as-is: the honest headline can
#   fall (s888 corrected 677 -> 657), and a correction must stay visible rather
#   than being clamped to zero.
proof_delta_compute() {
    if proof_delta_is_number "${1:-}" && proof_delta_is_number "${2:-}"; then
        printf '%d\n' $(( ${2} - ${1} ))
    else
        printf 'unavailable\n'
    fi
}

# proof_delta_format <delta>
#   Render for humans: +3 / 0 / -2 / unavailable. Callers must NOT prefix a
#   literal "+" themselves — that is what produced "+-682" in the s-era banner
#   recorded in heartbeats.md.
proof_delta_format() {
    if proof_delta_is_number "${1:-}"; then
        printf '%+d\n' "$1"
    else
        printf 'unavailable\n'
    fi
}

# proof_delta_mtime <path>
#   Portable file mtime in epoch seconds (0 when absent). `stat -c` is a
#   GNU-ism; BSD/macOS needs `-f%m`. docs/GOTCHAS.md PhysProof-6 collects this
#   family — the phantom-stub guard's age signals were dead on the satellite
#   because of exactly this.
proof_delta_mtime() {
    stat -c%Y "$1" 2>/dev/null || stat -f%m "$1" 2>/dev/null || echo 0
}

# proof_delta_size <path>
#   Portable file size in bytes (0 when absent). Same GNU-ism as above.
proof_delta_size() {
    stat -c%s "$1" 2>/dev/null || stat -f%z "$1" 2>/dev/null || echo 0
}
