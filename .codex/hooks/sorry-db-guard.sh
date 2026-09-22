#!/bin/bash
# PreToolUse hook on Bash: guard against marking sorrys done without build verification
# Reads stdin JSON with tool_input.command
#
# Keyed on the scripts/lake-build.sh sidecars (.last-build-output.exit /
# .last-build-output.target), which EVERY wrapper-routed build rewrites —
# single-module and "targets are up to date" builds included. (Audit 2026-06:
# the old check keyed on the root PhysProof.olean mtime, which only a
# root-aggregator rebuild touches — fast-iteration module builds got falsely
# blocked, while any recent full build approved marking ANY sorry done.)
# Raw `lake build` does not write the sidecars, so it does not satisfy this
# gate; routing builds through the wrapper is the standing directive
# (memory: feedback_lake_build_wrapper).

input=$(cat)
cmd=$(echo "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)

# Only intercept update-sorry.py --status done
case "$cmd" in
    *update-sorry*--status*done*)
        cd "$(git rev-parse --show-toplevel)" 2>/dev/null || exit 0

        EXIT_FILE=".last-build-output.exit"
        TARGET_FILE=".last-build-output.target"

        # Fail closed: no sidecar = no verified build.
        if [ ! -f "$EXIT_FILE" ]; then
            echo "{\"decision\": \"block\", \"reason\": \"Cannot mark sorry as done: no verified build found (${EXIT_FILE} missing). Run 'bash scripts/lake-build.sh' first to verify the proof compiles.\"}"
            exit 0
        fi

        # Fail closed: corrupt/empty sidecar reads as a failed build.
        build_exit=$(tr -cd '0-9' < "$EXIT_FILE" 2>/dev/null)
        if [ "$build_exit" != "0" ]; then
            echo "{\"decision\": \"block\", \"reason\": \"Cannot mark sorry as done: last build FAILED (exit ${build_exit:-unknown}). Fix the build via 'bash scripts/lake-build.sh' first.\"}"
            exit 0
        fi

        build_age=$(( $(date +%s) - $(stat -c%Y "$EXIT_FILE" 2>/dev/null || echo 0) ))
        if [ "$build_age" -gt 600 ]; then
            echo "{\"decision\": \"block\", \"reason\": \"Cannot mark sorry as done: last successful build was $(( build_age / 60 ))m ago (>10m). Run 'bash scripts/lake-build.sh' first to verify the proof compiles.\"}"
            exit 0
        fi

        # Best-effort target coverage: a recent single-module build of A must
        # not approve closing a sorry in unrelated module B. Skipped when the
        # sorry's module cannot be resolved (the exit + freshness gates above
        # have already passed; .sorry-db is written by live daemons and may be
        # mid-rewrite).
        target=$(cat "$TARGET_FILE" 2>/dev/null || echo "")
        if [ -n "$target" ]; then
            sorry_name=$(echo "$cmd" | grep -oP 'update-sorry(\.py)?\s+\K[^-\s][^\s]*' 2>/dev/null | head -1)
            if [ -n "$sorry_name" ] && [ -f .sorry-db ]; then
                sorry_module=$(jq -r --arg n "$sorry_name" \
                    '[.sorrys[]? | select(.name == $n) | .file][0] // empty' \
                    .sorry-db 2>/dev/null | sed 's/\.lean$//; s|/|.|g')
                if [ -n "$sorry_module" ]; then
                    covered=0
                    for word in $target; do
                        word="${word#+}"      # lake target prefix
                        word="${word%%:*}"    # facet suffix (e.g. :olean)
                        [ -z "$word" ] && continue
                        if [ "$word" = "PhysProof" ] || [ "$word" = "$sorry_module" ]; then
                            covered=1
                            break
                        fi
                    done
                    if [ "$covered" -eq 0 ]; then
                        echo "{\"decision\": \"block\", \"reason\": \"Cannot mark sorry '$sorry_name' as done: last build target '$target' does not cover its module '$sorry_module'. Run 'bash scripts/lake-build.sh $sorry_module' (or a full build) first.\"}"
                        exit 0
                    fi
                fi
            fi
        fi
        ;;
esac

# Allow everything else
