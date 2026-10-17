#!/bin/bash
# citation-lint.sh — Flag sorry'd theorems without REFERENCE comments
#
# Every sorry should have a SORRY STATUS block with a REFERENCE line
# pointing to the mathematical source (textbook, paper, etc.).
# This lint checks that sorry's are properly cited.
#
# Usage:
#   bash scripts/citation-lint.sh               # full report
#   bash scripts/citation-lint.sh --summary      # one-line output

set -uo pipefail

SUMMARY_MODE=false
if [[ "${1:-}" == "--summary" ]]; then
    SUMMARY_MODE=true
fi

LEAN_DIR="PhysProof"
TOTAL_SORRYS=0
CITED_SORRYS=0
DOCUMENTED_SORRYS=0
UNCITED_FILES=""
UNCITED_COUNT=0

# Temporary files for tracking
TMPFILE=$(mktemp)
trap 'rm -f "$TMPFILE"' EXIT

# Find all .lean files with sorry tokens
while IFS= read -r file; do
    # Get line numbers of sorry tactic usage (not mentions in comments/docs)
    # Match: lines where sorry appears as standalone code, not inside -- comments,
    # /- block comments, docstrings, or as part of compound words like sorry-db
    sorry_lines=$(grep -nE '^\s*sorry\s*$|:=\s*sorry|:=\s*by\s+sorry|\bsorry\b\s*$' "$file" 2>/dev/null \
        | grep -vE '^\s*--' \
        | grep -v 'SORRY STATUS' \
        | grep -v 'sorry_count' \
        | grep -v 'sorry-db' \
        | grep -v 'sorry-scan' \
        | grep -v 'sorry-doc' \
        | grep -v 'assert_no_sorry' \
        | grep -v 'sorry_tokens' \
        | grep -v "sorry'd" \
        | grep -v '/-' \
        | cut -d: -f1)

    if [[ -z "$sorry_lines" ]]; then
        continue
    fi

    file_total=0
    file_cited=0
    file_documented=0

    while IFS= read -r line_num; do
        file_total=$((file_total + 1))
        TOTAL_SORRYS=$((TOTAL_SORRYS + 1))

        # Look for REFERENCE or Ref within 15 lines below the sorry
        end_line=$((line_num + 15))
        context=$(sed -n "${line_num},${end_line}p" "$file" 2>/dev/null)

        if echo "$context" | grep -qiE '^\s*--\s*(REFERENCE|Ref\b|PAPER:)'; then
            file_cited=$((file_cited + 1))
            CITED_SORRYS=$((CITED_SORRYS + 1))
        fi

        if grep -qiE '^\s*--\s*SORRY STATUS:' <<< "$context"; then
            file_documented=$((file_documented + 1))
            DOCUMENTED_SORRYS=$((DOCUMENTED_SORRYS + 1))
        fi
    done <<< "$sorry_lines"

    uncited=$((file_total - file_cited))
    if [[ $uncited -gt 0 ]]; then
        UNCITED_COUNT=$((UNCITED_COUNT + uncited))
        echo "${uncited} uncited in ${file}" >> "$TMPFILE"
    fi

done < <(find "$LEAN_DIR" -name '*.lean' -type f | sort)

# Output
if [[ "$TOTAL_SORRYS" -eq 0 ]]; then
    if $SUMMARY_MODE; then
        echo "citation-lint: 0 sorrys found"
    else
        echo "No sorry tokens found in $LEAN_DIR/"
    fi
    exit 0
fi

# Calculate percentages
if [[ "$TOTAL_SORRYS" -gt 0 ]]; then
    CITE_PCT=$((CITED_SORRYS * 100 / TOTAL_SORRYS))
    DOC_PCT=$((DOCUMENTED_SORRYS * 100 / TOTAL_SORRYS))
else
    CITE_PCT=0
    DOC_PCT=0
fi

# Reference provenance gate (s956-reference-provenance-gate):
# Verify offline that no /- REFERENCES -/ entry has a https://doi.org/<DOI1>
# URL that disagrees with its doi: <DOI2> field.
MISMATCH_OUT=$(python3 scripts/enrich-references.py --audit-mismatches 2>/dev/null || true)
MISMATCH_COUNT=$(printf '%s\n' "$MISMATCH_OUT" | sed -nE 's/.*entries where url:.*!= doi:.*: ([0-9]+).*/\1/p' | head -1)
MISMATCH_COUNT="${MISMATCH_COUNT:-0}"

if $SUMMARY_MODE; then
    echo "citation-lint: ${CITED_SORRYS}/${TOTAL_SORRYS} sorrys cited (${CITE_PCT}%), ${DOCUMENTED_SORRYS}/${TOTAL_SORRYS} documented (${DOC_PCT}%), ${MISMATCH_COUNT} url/doi mismatches"
    [[ "$MISMATCH_COUNT" -eq 0 ]] || exit 1
    exit 0
fi

echo "=== Citation Lint ==="
echo
echo "Sorry tokens scanned: $TOTAL_SORRYS"
echo "  With REFERENCE:     $CITED_SORRYS ($CITE_PCT%)"
echo "  With SORRY STATUS:  $DOCUMENTED_SORRYS ($DOC_PCT%)"
echo "  Missing citation:   $UNCITED_COUNT"
echo "  URL/DOI mismatches: $MISMATCH_COUNT"
echo

if [[ "$MISMATCH_COUNT" -gt 0 ]]; then
    echo "ERROR: Reference URL-DOI vs DOI-field mismatch detected:"
    printf '%s\n' "$MISMATCH_OUT"
    exit 1
fi

if [[ -s "$TMPFILE" ]]; then
    echo "FILES WITH UNCITED SORRYS:"
    echo "-" | tr - - | head -c 50
    echo
    sort -rn "$TMPFILE"
    echo
fi

if [[ $CITE_PCT -lt 50 ]]; then
    echo "WARNING: Citation coverage below 50%"
elif [[ $CITE_PCT -lt 80 ]]; then
    echo "NOTE: Citation coverage below 80% — consider adding references"
else
    echo "Good citation coverage (${CITE_PCT}%)"
fi

exit 0
