#!/bin/bash
# PreToolUse hook on Bash: guard against marking sorrys done without build verification
# Reads stdin JSON with tool_input.command

input=$(cat)
cmd=$(echo "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)

# Only intercept update-sorry.py --status done
case "$cmd" in
    *update-sorry*--status*done*)
        # Check if lake build succeeded recently (within last 10 minutes)
        cd "$(git rev-parse --show-toplevel)" 2>/dev/null || exit 0

        # Lean v4.29+ uses .lake/build/lib/lean/; older versions use .lake/build/lib/
        BUILD_LOG=".lake/build/lib/lean/PhysProof.olean"
        [ -f "$BUILD_LOG" ] || BUILD_LOG=".lake/build/lib/PhysProof.olean"
        if [ -f "$BUILD_LOG" ]; then
            build_age=$(( $(date +%s) - $(stat -c%Y "$BUILD_LOG" 2>/dev/null || echo 0) ))
            if [ "$build_age" -gt 600 ]; then
                echo "{\"decision\": \"block\", \"reason\": \"Cannot mark sorry as done: last successful build was $(( build_age / 60 ))m ago (>10m). Run 'lake build' first to verify the proof compiles.\"}"
                exit 0
            fi
        else
            echo "{\"decision\": \"block\", \"reason\": \"Cannot mark sorry as done: no build artifacts found. Run 'lake build' first.\"}"
            exit 0
        fi
        ;;
esac

# Allow everything else
