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

SUMMARY_MODE=false
if [[ "${1:-}" == "--summary" ]]; then
    SUMMARY_MODE=true
fi

LEAN_DIR="PhysProof"
REQUIRED_FIELDS="id label phase difficulty desc"
RECOMMENDED_FIELDS="blocks blockedBy ref"
VALID_DIFFICULTIES="trivial easy medium hard very-hard very_hard"
MAX_PHASE=10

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
    yaml_block=$(sed -n '/^\/- @dashboard/,/^---/p' "$file" 2>/dev/null | tail -n +2 | head -n -1)

    if [[ -z "$yaml_block" ]]; then
        continue
    fi

    TOTAL_FILES=$((TOTAL_FILES + 1))
    file_ok=true
    short_file="${file#PhysProof/}"

    # Check required fields
    for field in $REQUIRED_FIELDS; do
        if ! echo "$yaml_block" | grep -qE "^${field}\s*:"; then
            echo "  ERROR [$short_file]: missing required field '$field'" >> "$TMPFILE_ERRORS"
            ERROR_COUNT=$((ERROR_COUNT + 1))
            file_ok=false
        fi
    done

    # Check recommended fields
    for field in $RECOMMENDED_FIELDS; do
        if ! echo "$yaml_block" | grep -qE "^${field}\s*:"; then
            echo "  WARN  [$short_file]: missing recommended field '$field'" >> "$TMPFILE_WARNS"
            WARN_COUNT=$((WARN_COUNT + 1))
        fi
    done

    # Validate phase value (must be 0-10)
    phase_val=$(echo "$yaml_block" | grep -E "^phase\s*:" | head -1 | sed 's/^phase\s*:\s*//' | tr -d '[:space:]')
    if [[ -n "$phase_val" ]]; then
        if ! [[ "$phase_val" =~ ^[0-9]+$ ]] || [[ "$phase_val" -gt "$MAX_PHASE" ]]; then
            echo "  ERROR [$short_file]: phase '$phase_val' must be 0-${MAX_PHASE}" >> "$TMPFILE_ERRORS"
            ERROR_COUNT=$((ERROR_COUNT + 1))
            file_ok=false
        fi
    fi

    # Validate difficulty value
    diff_val=$(echo "$yaml_block" | grep -E "^difficulty\s*:" | head -1 | sed 's/^difficulty\s*:\s*//' | tr -d '[:space:]')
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
    id_val=$(echo "$yaml_block" | grep -E "^id\s*:" | head -1 | sed 's/^id\s*:\s*//' | tr -d '[:space:]')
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
