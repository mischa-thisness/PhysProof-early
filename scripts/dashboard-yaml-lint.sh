#!/bin/bash
# dashboard-yaml-lint.sh — Validate @dashboard YAML headers
#
# Every dashboard node needs: id, label, phase, difficulty, desc
# Optional but recommended: blocks, blockedBy, ref
#
# Usage:
#   bash scripts/dashboard-yaml-lint.sh               # full report
#   bash scripts/dashboard-yaml-lint.sh --summary      # one-line output

set -euo pipefail

# ── Why every yaml_block read below is a HERESTRING, not a pipe ────────────
# (audit 2026-07-28 — this linter was NONDETERMINISTIC.)
#
# Three consecutive runs over a FROZEN copy of PhysProof/ reported
# 322 / 327 / 323 files valid, and the per-file errors moved with them:
# CechSetCohomology.lean was "missing required field 'label'" in one run and
# clean in the next, with `label:` present in the file the whole time.
#
# Cause: `echo "$yaml_block" | grep -qE …` under `set -o pipefail`.
# `grep -q` exits the instant it matches, which closes the pipe; `echo` then
# takes SIGPIPE and exits 141; pipefail propagates that 141 as the PIPELINE's
# status — so a SUCCESSFUL match returns failure, and `if ! …` records a
# phantom missing field. Whether echo loses that race depends on block size
# and machine load, which is exactly the observed flapping. (Reproduced
# directly: 300 iterations of the same pattern produced 4 phantom misses.)
# `set -e` never caught it because the pipeline sits in an `if` condition.
#
# A herestring has no second process and no pipe, so there is no signal to
# race. The `|| true` on the three value extractions guards the same hazard
# from `head -1` closing the pipe on grep.
#
# BISECTED, because the mechanism is easy to doubt (5 runs each, frozen tree):
#     original                       328 328 328 329 328   flaps, undercounts
#     herestring on `grep -q` only   331 331 331 331 331   FIXED
#     `|| true` only                 329 326 329 326 328   still flaps
#     both (this file)               331 331 331 331 331
# So the `grep -q` pipe is the cause and 331 is the true count — the original
# was under-reporting by ~3 files every run, on top of the flapping.
#
# NOTE FOR ANYONE RE-TESTING: a small isolated reproduction will NOT show it.
# 3000 trials against a 45-byte block gave 0 phantom misses; the race needs
# scale and scheduling pressure — 342 files, `make -j8`, a loaded machine.
# I nearly dismissed my own diagnosis on a micro-benchmark before bisecting.
#
# This linter is inside INTEGRITY_CHECKS: it was manufacturing integrity
# findings against files that were correct.

SUMMARY_MODE=false
if [[ "${1:-}" == "--summary" ]]; then
    SUMMARY_MODE=true
fi

LEAN_DIR="PhysProof"
REQUIRED_FIELDS="id label phase difficulty desc"
RECOMMENDED_FIELDS="blocks blockedBy ref"
# Session 789: the schema had drifted BELOW the vocabulary the project actually
# uses, so 12 correct nodes failed the lint and the errors were read as noise.
#   · `medium-hard` is used across Pregeometry and LCQFT.
#   · `millennium` is the honest grade for the Clay-problem targets (Riemann,
#     GrandUnification) and the SheafOfSorries research direction — downgrading
#     them to `very-hard` would be the linter editing a claim.
#   · `permanent` is HonestGaps' grade for the paper-§8 admissions, which are
#     permanent BY DESIGN and must never read as a difficulty to be overcome.
#   · phase 11 (Čech set-cohomology, s711/s713) is a real phase; the ceiling
#     was simply never raised when it landed.
# Widen the schema to match the data; do not narrow the data to match a schema.
VALID_DIFFICULTIES="trivial easy medium medium-hard hard very-hard very_hard millennium permanent"
MAX_PHASE=11

TOTAL_FILES=0
VALID_FILES=0
ERROR_COUNT=0
WARN_COUNT=0

TMPFILE_ERRORS=$(mktemp)
TMPFILE_WARNS=$(mktemp)
trap 'rm -f "$TMPFILE_ERRORS" "$TMPFILE_WARNS"' EXIT

# Find all files with @dashboard headers
while IFS= read -r file; do
    # Extract the YAML block between /- @dashboard and ---
    # (sed '$d' drops the closing --- line; BSD head has no 'head -n -1' — s902)
    yaml_block=$(sed -n '/^\/- @dashboard/,/^---/p' "$file" 2>/dev/null | tail -n +2 | sed '$d')

    if [[ -z "$yaml_block" ]]; then
        continue
    fi

    TOTAL_FILES=$((TOTAL_FILES + 1))
    file_ok=true
    short_file="${file#PhysProof/}"

    # Check required fields
    for field in $REQUIRED_FIELDS; do
        if ! grep -qE "^${field}[[:space:]]*:" <<< "$yaml_block"; then
            echo "  ERROR [$short_file]: missing required field '$field'" >> "$TMPFILE_ERRORS"
            ERROR_COUNT=$((ERROR_COUNT + 1))
            file_ok=false
        fi
    done

    # Check recommended fields
    for field in $RECOMMENDED_FIELDS; do
        if ! grep -qE "^${field}[[:space:]]*:" <<< "$yaml_block"; then
            echo "  WARN  [$short_file]: missing recommended field '$field'" >> "$TMPFILE_WARNS"
            WARN_COUNT=$((WARN_COUNT + 1))
        fi
    done

    # Validate phase value (must be 0..MAX_PHASE)
    phase_val=$(grep -E "^phase[[:space:]]*:" <<< "$yaml_block" | head -1 | sed 's/^phase[[:space:]]*:[[:space:]]*//' | tr -d '[:space:]' || true)
    if [[ -n "$phase_val" ]]; then
        if ! [[ "$phase_val" =~ ^[0-9]+$ ]] || [[ "$phase_val" -gt "$MAX_PHASE" ]]; then
            echo "  ERROR [$short_file]: phase '$phase_val' must be 0-${MAX_PHASE}" >> "$TMPFILE_ERRORS"
            ERROR_COUNT=$((ERROR_COUNT + 1))
            file_ok=false
        fi
    fi

    # Validate difficulty value
    diff_val=$(grep -E "^difficulty[[:space:]]*:" <<< "$yaml_block" | head -1 | sed 's/^difficulty[[:space:]]*:[[:space:]]*//' | tr -d '[:space:]' || true)
    if [[ -n "$diff_val" ]]; then
        valid=false
        for d in $VALID_DIFFICULTIES; do
            if [[ "$diff_val" == "$d" ]]; then
                valid=true
                break
            fi
        done
        if ! $valid; then
            echo "  ERROR [$short_file]: difficulty '$diff_val' must be one of: $VALID_DIFFICULTIES" >> "$TMPFILE_ERRORS"
            ERROR_COUNT=$((ERROR_COUNT + 1))
            file_ok=false
        fi
    fi

    # Validate id (snake_case, no spaces)
    id_val=$(grep -E "^id[[:space:]]*:" <<< "$yaml_block" | head -1 | sed 's/^id[[:space:]]*:[[:space:]]*//' | tr -d '[:space:]' || true)
    if [[ -n "$id_val" ]]; then
        if [[ "$id_val" =~ [[:space:]] ]] || [[ "$id_val" =~ [A-Z] ]]; then
            echo "  ERROR [$short_file]: id '$id_val' should be snake_case (no spaces, no uppercase)" >> "$TMPFILE_ERRORS"
            ERROR_COUNT=$((ERROR_COUNT + 1))
            file_ok=false
        fi
    fi

    if $file_ok; then
        VALID_FILES=$((VALID_FILES + 1))
    fi

done < <(find "$LEAN_DIR" -name '*.lean' -type f | sort)

# Output
if [[ "$TOTAL_FILES" -eq 0 ]]; then
    if $SUMMARY_MODE; then
        echo "dashboard-yaml-lint: 0 files with @dashboard headers"
    else
        echo "No files with @dashboard headers found in $LEAN_DIR/"
    fi
    exit 0
fi

if $SUMMARY_MODE; then
    echo "dashboard-yaml-lint: ${VALID_FILES}/${TOTAL_FILES} valid, ${ERROR_COUNT} errors, ${WARN_COUNT} warnings"
    if [[ $ERROR_COUNT -gt 0 ]]; then
        exit 1
    fi
    exit 0
fi

echo "=== Dashboard YAML Lint (${TOTAL_FILES} files) ==="
echo

if [[ -s "$TMPFILE_ERRORS" ]]; then
    echo "ERRORS (${ERROR_COUNT}):"
    echo "--------"
    cat "$TMPFILE_ERRORS"
    echo
fi

if [[ -s "$TMPFILE_WARNS" ]]; then
    echo "WARNINGS (${WARN_COUNT}):"
    echo "--------"
    cat "$TMPFILE_WARNS"
    echo
fi

echo "SUMMARY: ${VALID_FILES}/${TOTAL_FILES} files fully valid"
echo "  Errors:   $ERROR_COUNT"
echo "  Warnings: $WARN_COUNT"

if [[ $ERROR_COUNT -gt 0 ]]; then
    exit 1
fi
exit 0
