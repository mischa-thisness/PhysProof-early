#!/bin/bash
# nolint-audit.sh — Track all @[nolint] suppressions across the codebase
#
# Catches the attack vector: adding @[nolint sorryInDef] to silence the linter
# on a new sorry'd definition, bypassing compile-time contagion detection.
#
# Outputs a count + list. With --check, compares against .nolint-registry
# and exits 1 if NEW suppressions were added without updating the registry.
#
# Usage:
#   bash scripts/nolint-audit.sh              # report current state
#   bash scripts/nolint-audit.sh --snapshot    # save current state to .nolint-registry
#   bash scripts/nolint-audit.sh --check       # detect new suppressions (for make end)

set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

REGISTRY=".nolint-registry"

# Scan all @[nolint] attributes
scan_nolints() {
    # Anchor at line start: a real attribute opens its line; a prose mention of
    # `@[nolint …]` inside a docstring does not (s905: ScalarField.lean:1193, a
    # docstring recording a REMOVED suppression, was reported as a NEW one).
    grep -rnE '^[[:space:]]*@\[[^]]*nolint' PhysProof/ --include="*.lean" | grep -v "Linter.lean" | sort
}

# Parse into structured format: file:line linter_name declaration_name
parse_nolints() {
    scan_nolints | while IFS= read -r line; do
        file_line=$(echo "$line" | cut -d: -f1-2)
        # Extract linter names from @[nolint ...]
        linters=$(echo "$line" | sed 's/.*@\[nolint //' | sed 's/\].*//' | tr -s ' ')
        echo "$file_line $linters"
    done
}

case "${1:-}" in
    --snapshot)
        parse_nolints > "$REGISTRY"
        count=$(wc -l < "$REGISTRY")
        echo "Snapshot saved: $count @[nolint] suppressions → $REGISTRY"
        ;;
    --check)
        if [ ! -f "$REGISTRY" ]; then
            echo "No registry found. Run --snapshot first."
            exit 0
        fi
        current=$(mktemp)
        parse_nolints > "$current"

        # Find new entries (in current but not in registry)
        new_entries=$(comm -23 "$current" "$REGISTRY" || true)
        # Find removed entries (in registry but not in current)
        removed_entries=$(comm -13 "$current" "$REGISTRY" || true)

        current_count=$(wc -l < "$current")
        registry_count=$(wc -l < "$REGISTRY")

        echo "nolint audit: $current_count current, $registry_count registered"

        if [ -n "$new_entries" ]; then
            new_count=$(echo "$new_entries" | wc -l)
            echo ""
            echo "!! NEW @[nolint] SUPPRESSIONS ($new_count):"
            echo "$new_entries" | while IFS= read -r entry; do
                echo "  + $entry"
            done
            echo ""
            echo "If intentional, update registry: bash scripts/nolint-audit.sh --snapshot"
            rm -f "$current"
            exit 1
        fi

        if [ -n "$removed_entries" ]; then
            removed_count=$(echo "$removed_entries" | wc -l)
            echo "  $removed_count suppressions removed (good — run --snapshot to update)"
        else
            echo "  No new suppressions"
        fi

        rm -f "$current"
        ;;
    *)
        # Default: report
        echo "=== @[nolint] Suppression Audit ==="
        echo ""

        total=$(scan_nolints | wc -l)
        echo "Total: $total suppressions"
        echo ""

        echo "By linter:"
        scan_nolints | sed 's/.*@\[nolint //' | sed 's/\].*//' | tr ' ' '\n' | sort | uniq -c | sort -rn
        echo ""

        echo "By file:"
        scan_nolints | cut -d: -f1 | sort | uniq -c | sort -rn | head -15
        echo ""

        if [ -f "$REGISTRY" ]; then
            reg_count=$(wc -l < "$REGISTRY")
            echo "Registry: $reg_count entries (run --check to compare)"
        else
            echo "Registry: not yet created (run --snapshot to initialize)"
        fi
        ;;
esac
