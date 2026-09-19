#!/usr/bin/env bash
#
# end-session-proof-delta.sh — exercise the SHIPPED proof-delta code
# (scripts/proof-delta.sh, sourced by end-session.sh and superend-session.sh).
# prop-2026-09-12-002, approved s904.
#
# THE DEFECT. The close-out computed `NEW_PROOFS=$((DONE - BEFORE_DONE))` with
# the two operands drawn from different metrics: BEFORE_DONE from `.sorry-db`
# stats.done and DONE from the sorry scanner's stats line. `.sorry-db`
# stats.done is metric-ambiguous — the scanner writes a raw census,
# classify-proof-kind.py repairs it to the honest headline and stamps
# `stats.done_source`, and `_sorry_stats.recount_stats` (called by
# `update-sorry.py` for every marked-done sorry) replaces it with the raw census
# again while deleting the provenance keys. The subtraction was therefore
# raw-minus-honest: a constant equal to the honest-count exclusion set, which
# fifteen session_end events published as their session's proof count (s837 and
# s838 at "2 proved" over the 684/682 gap; s888, s889, s891-894, s896-900, s903
# and s904 at "20 proved" over the 677/657 gap).
#
# Pinning only the AFTER side does not fix it: on the sessions that record a
# proof the mid-session recount leaves the baseline raw, and the same constant
# returns negated. So both operands now come from `.proof-kind-summary.json`
# headline_done — the one field with a single writer.
#
# THIS FIXTURE sources scripts/proof-delta.sh and calls the real functions
# against synthetic summary files, so a regression in the shipped code fails it.
# An earlier draft re-implemented the arithmetic on literals and would have
# stayed green through any such regression; that is what assertion 8 now guards.
#
# Assertions:
#   1  a zero-proof session reports 0, not the exclusion constant
#   2  a three-proof session reports 3
#   3  a session where the honest headline FELL reports a negative delta
#   4  an unreadable/absent summary reports `unavailable`, never a number
#   5  a summary whose headline_done is junk reports `unavailable`
#   6  rendering: +3 / +0 / -2 / unavailable, never the malformed "+-2"
#   7  the portable mtime/size helpers work on THIS host (GNU `stat -c` does not)
#   8  MUTATION CONTROL: feeding the real function the post-recount state
#      (headline absent, as `update-sorry.py` leaves `.sorry-db`) must NOT yield
#      a plausible number — and the old raw-minus-honest arithmetic on the same
#      inputs must differ from the new result
#   9  wiring: both close-out scripts source the helper, take the baseline from
#      it, and no longer contain a GNU-only `stat -c` or a hardcoded `+$NEW_PROOFS`
#  10  superend orders its early raw delta before the classifier and its honest
#      recompute after it, with real consumers downstream of the recompute
#
# Nothing in the repository is written: the real databases are only read.
#
# Usage: bash tests/end-session-proof-delta.sh

set -uo pipefail
cd "$(dirname "$0")/.."

# The subject under test.
# shellcheck source=scripts/proof-delta.sh
. scripts/proof-delta.sh

PASS=0
FAIL=0
ok()  { PASS=$((PASS+1)); echo "  ok   $1"; }
bad() { FAIL=$((FAIL+1)); echo "  FAIL $1"; }
check() { if [ "$2" = "$3" ]; then ok "$1 ($2)"; else bad "$1 — expected [$3], got [$2]"; fi; }

TMP=$(mktemp -d "${TMPDIR:-/tmp}/proof-delta.XXXXXX")
trap 'rm -rf "$TMP"' EXIT

mksummary() { printf '{"headline_done":%s,"genuine":557}\n' "$2" > "$1"; }

BASE=657   # the honest headline as a session begins

echo "proof-delta: the arithmetic, through the shipped functions"

mksummary "$TMP/zero.json" 657
check "1  zero-proof session" \
      "$(proof_delta_compute "$BASE" "$(proof_delta_headline "$TMP/zero.json")")" "0"

mksummary "$TMP/three.json" 660
check "2  three-proof session" \
      "$(proof_delta_compute "$BASE" "$(proof_delta_headline "$TMP/three.json")")" "3"

# The headline has been corrected downward before (s888 677 -> 657), and
# reclassification can lower it again, so the delta must be allowed to go
# negative rather than clamping a correction to zero.
mksummary "$TMP/drop.json" 655
check "3  honest headline fell" \
      "$(proof_delta_compute "$BASE" "$(proof_delta_headline "$TMP/drop.json")")" "-2"

check "4  absent summary is unavailable, not a number" \
      "$(proof_delta_compute "$BASE" "$(proof_delta_headline "$TMP/nope.json")")" "unavailable"

printf '{"headline_done":"many"}\n' > "$TMP/junk.json"
check "5  non-integer headline is unavailable" \
      "$(proof_delta_compute "$BASE" "$(proof_delta_headline "$TMP/junk.json")")" "unavailable"

check "6  rendering never produces a doubled sign" \
      "$(proof_delta_format 3)/$(proof_delta_format 0)/$(proof_delta_format -2)/$(proof_delta_format unavailable)" \
      "+3/+0/-2/unavailable"

echo "proof-delta: host portability of the helpers"

M=$(proof_delta_mtime CLAUDE.md); S=$(proof_delta_size CLAUDE.md)
AGE=$(( $(date +%s) - M ))
if [ "$M" -gt 0 ] && [ "$S" -gt 0 ] && [ "$AGE" -lt 315360000 ]; then
  ok "7  portable mtime/size work here (age ${AGE}s, size ${S}B); GNU 'stat -c' alone gives an epoch-sized age"
else
  bad "7  portable stat helpers failed — mtime=[$M] size=[$S] age=[$AGE]"
fi
check "7b missing file yields 0, not an error" "$(proof_delta_mtime "$TMP/absent")" "0"

echo "proof-delta: mutation control"

# The state `update-sorry.py` leaves behind: a database whose honest headline is
# gone. The real function must decline rather than invent a figure.
printf '{"genuine":557,"note":"post-recount: headline_done deleted"}\n' > "$TMP/recounted.json"
MUT_HEADLINE=$(proof_delta_headline "$TMP/recounted.json")
MUT_DELTA=$(proof_delta_compute "$BASE" "$MUT_HEADLINE")
if [ "$MUT_DELTA" = "unavailable" ]; then
  ok "8  post-recount state (no headline_done) declines instead of guessing"
else
  bad "8  post-recount state produced [$MUT_DELTA] — the function invented a number"
fi
# And the old arithmetic, on the raw census the recount leaves, still yields the
# exclusion constant — so the two code paths are genuinely different.
OLD_ON_RAW=$(( 677 - BASE ))
NEW_ON_HONEST=$(proof_delta_compute "$BASE" "$(proof_delta_headline "$TMP/zero.json")")
if [ "$OLD_ON_RAW" = "20" ] && [ "$NEW_ON_HONEST" = "0" ]; then
  ok "8b old raw-minus-honest gives 20 where the shipped path gives 0"
else
  bad "8b paths did not diverge — old=[$OLD_ON_RAW] new=[$NEW_ON_HONEST]"
fi

echo "proof-delta: wiring of the two close-out scripts"

for f in scripts/end-session.sh scripts/superend-session.sh; do
  n=$(basename "$f")
  if grep -q 'proof-delta.sh' "$f"; then ok "9  $n sources the helper"; else bad "9  $n does not source scripts/proof-delta.sh"; fi
  if grep -q 'BEFORE_HEADLINE=$(proof_delta_headline)' "$f"; then ok "9b $n takes its baseline from the single-writer field"; else bad "9b $n baseline is not proof_delta_headline"; fi
  c=$(grep -c 'stat -c' "$f"); if [ "$c" = "0" ]; then ok "9c $n has no GNU-only stat -c"; else bad "9c $n still has $c GNU-only stat -c call(s)"; fi
  c=$(grep -c '+\$NEW_PROOFS\|+\${NEW_PROOFS}' "$f"); if [ "$c" = "0" ]; then ok "9d $n has no hardcoded plus before the delta"; else bad "9d $n has $c hardcoded plus site(s)"; fi
done

SE=scripts/superend-session.sh
SE_CLASSIFY=$(grep -n '\$(python3 scripts/classify-proof-kind.py' "$SE" | head -1 | cut -d: -f1)
SE_EARLY=$(grep -n 'NEW_PROOFS=\$((DONE_SCANNER_RAW - BEFORE_DONE_RAW))' "$SE" | head -1 | cut -d: -f1)
SE_RECOMP=$(grep -n '── PROOF DELTA RECOMPUTE' "$SE" | head -1 | cut -d: -f1)
if [ -n "$SE_EARLY" ] && [ -n "$SE_CLASSIFY" ] && [ "$SE_EARLY" -lt "$SE_CLASSIFY" ] \
   && [ -n "$SE_RECOMP" ] && [ "$SE_RECOMP" -gt "$SE_CLASSIFY" ]; then
  ok "10  superend: raw delta at $SE_EARLY < classifier at $SE_CLASSIFY < honest recompute at $SE_RECOMP"
else
  bad "10  superend ordering — early=[$SE_EARLY] classifier=[$SE_CLASSIFY] recompute=[$SE_RECOMP]"
fi
# Count only real reads of the delta past the recompute BLOCK (skipping the
# block's own lines and any comment), so this cannot pass on its own text.
if [ -n "$SE_RECOMP" ]; then
  BLOCK_END=$(awk -v r="$SE_RECOMP" 'NR>r && /^fi$/ {print NR; exit}' "$SE")
  CONSUMERS=$(awk -v r="${BLOCK_END:-$SE_RECOMP}" 'NR>r && /\$\{?NEW_PROOFS/ && $0 !~ /^[[:space:]]*#/' "$SE" | wc -l | tr -d ' ')
  if [ "${CONSUMERS:-0}" -ge 2 ]; then
    ok "10b $CONSUMERS real consumer(s) read the recomputed delta (past line ${BLOCK_END:-$SE_RECOMP}, comments excluded)"
  else
    bad "10b only ${CONSUMERS:-0} real consumer(s) past the recompute block — the recompute may be dead code"
  fi
fi

echo
echo "proof-delta: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
