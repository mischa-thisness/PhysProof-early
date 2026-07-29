#!/bin/bash
# envcheck.sh — Environment replay via lean4checker
#
# Replays the PhysProof environment through a fresh kernel to detect
# environment hacking (metaprogramming that corrupts the Environment).
# See: https://github.com/leanprover/lean4checker
#
# lean4checker is an external tool — this script builds it from source
# if not present, matching the project's Lean toolchain version.

set -euo pipefail

SUMMARY_MODE=false
[ "${1:-}" = "--summary" ] && SUMMARY_MODE=true

CHECKER_DIR=".lake/lean4checker"
CHECKER_BIN="$CHECKER_DIR/.lake/build/bin/lean4checker"
TOOLCHAIN=$(cat lean-toolchain 2>/dev/null || echo "unknown")
STAMP_FILE=".lean4checker-stamp"

# ── Install lean4checker if needed ──────────────────────────────────
install_checker() {
    echo "Installing lean4checker for toolchain $TOOLCHAIN..." >&2

    if [ -d "$CHECKER_DIR" ]; then
        rm -rf "$CHECKER_DIR"
    fi

    git clone --depth 1 https://github.com/leanprover/lean4checker "$CHECKER_DIR" 2>&1 | sed 's/^/  /' >&2

    # Set the toolchain to match our project
    echo "$TOOLCHAIN" > "$CHECKER_DIR/lean-toolchain"

    # Build lean4checker
    (cd "$CHECKER_DIR" && lake build 2>&1 | tail -5 | sed 's/^/  /') >&2

    if [ -f "$CHECKER_BIN" ]; then
        echo "$TOOLCHAIN" > "$STAMP_FILE"
        echo "lean4checker installed successfully." >&2
    else
        echo "ERROR: lean4checker build failed." >&2
        return 1
    fi
}

# Check if we need to (re)install
NEED_INSTALL=false
if [ ! -f "$CHECKER_BIN" ]; then
    NEED_INSTALL=true
elif [ -f "$STAMP_FILE" ]; then
    INSTALLED_TC=$(cat "$STAMP_FILE")
    if [ "$INSTALLED_TC" != "$TOOLCHAIN" ]; then
        echo "Toolchain changed ($INSTALLED_TC → $TOOLCHAIN), rebuilding lean4checker..." >&2
        NEED_INSTALL=true
    fi
else
    NEED_INSTALL=true
fi

if $NEED_INSTALL; then
    if ! install_checker; then
        if $SUMMARY_MODE; then
            echo "Environment replay: SKIPPED (lean4checker install failed)"
        else
            echo "ERROR: Could not install lean4checker. Environment replay skipped."
        fi
        exit 1
    fi
fi

# ── Run environment replay ──────────────────────────────────────────
echo "Replaying PhysProof environment through lean4checker..." >&2

# lean4checker checks all .olean files in the search path
# We point it at PhysProof modules specifically
REPLAY_EXIT=0
# s711: the olean layout moved to .lake/build/lib/lean and the checker's
# --search-path handling changed — the old invocation failed with 'Could not
# resolve module: .lake/build/lib' on every run, and the 'error'-token grep
# saw nothing ("!! ERRORS DETECTED (0)" with exit 1). Run under `lake env`
# so LEAN_PATH carries the real search paths (project + deps).
REPLAY_OUT=$(lake env "$CHECKER_BIN" PhysProof 2>&1) || REPLAY_EXIT=$?

# Parse results (uncaught exceptions and 'found a problem' lines are errors
# too — the old grep only matched the literal token 'error')
#
# audit 2026-07-28: the COUNT pattern and the DISPLAY pattern below had drifted
# apart — the count used this alternation while the display grepped bare
# 'error'. A lean4checker failure that says "found a problem" / "uncaught
# exception" (the actual shape of a duplicate-declaration failure) therefore
# printed "!! ERRORS DETECTED (2):" followed by NOTHING, and the project's
# deepest gate failed with a blank diagnostic. One pattern, defined once.
REPLAY_ERROR_RE='error|found a problem|uncaught exception'
ERROR_COUNT=$(echo "$REPLAY_OUT" | grep -cE "$REPLAY_ERROR_RE" 2>/dev/null || true)
DECL_COUNT=$(echo "$REPLAY_OUT" | grep -oP '\d+ (declarations|modules)' | head -1 || true)
DECL_COUNT=${DECL_COUNT:-"? declarations"}

if $SUMMARY_MODE; then
    if [ "$REPLAY_EXIT" -eq 0 ] && [ "$ERROR_COUNT" -eq 0 ]; then
        echo "Environment replay: CLEAN ($DECL_COUNT verified)"
    else
        echo "Environment replay: $ERROR_COUNT ERRORS detected"
    fi
    exit 0
fi

echo "============================================================"
echo "  Environment Replay (lean4checker)"
echo "============================================================"
echo ""

if [ "$REPLAY_EXIT" -eq 0 ] && [ "$ERROR_COUNT" -eq 0 ]; then
    echo "  CLEAN — all declarations accepted by fresh kernel."
    echo "  $DECL_COUNT"
else
    echo "  !! ERRORS DETECTED ($ERROR_COUNT):"
    echo ""
    echo "$REPLAY_OUT" | grep -E -A2 "$REPLAY_ERROR_RE" | sed 's/^/    /'
    # Fail loudly rather than silently when the alternation somehow still
    # matches nothing: a count with no text is the failure mode this fix
    # exists to remove, so never let it recur unannounced.
    # Herestring, not a pipe: `grep -q` exits on first match and `echo` can
    # then take SIGPIPE (141), which `set -o pipefail` propagates as pipeline
    # failure even though the match SUCCEEDED. See the long note in
    # dashboard-yaml-lint.sh — that is the bug that made this project's YAML
    # linter nondeterministic, and this guard would have inherited it.
    if ! grep -qE "$REPLAY_ERROR_RE" <<< "$REPLAY_OUT"; then
        echo "    (no matching diagnostic text — raw replay output follows)"
        echo "$REPLAY_OUT" | tail -20 | sed 's/^/    /'
    fi
fi
echo ""
