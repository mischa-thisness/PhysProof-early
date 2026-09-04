#!/bin/bash
# run-lint.sh — Run ALL Batteries/Mathlib env_linters on PhysProof
#
# 19 linters total. 6 also gate the build (via #lint only ... in PhysProof.lean):
#   Build-gated: vacuousDecl, sorryInDef, barePropField (PhysProof custom)
#                impossibleInstance, synTaut, checkUnivs (Batteries)
#   Informational: dupNamespace, unusedArguments, docBlame, defLemma, checkType,
#                  unusedHavesSuffices, nonClassInstance, simpNF, simpVarHead,
#                  simpComm, structureInType, deprecatedNoSince, tacticDocs
#
# Note: `unusedArguments` already skips sorry'd declarations.
# The `mathlibStandardSet` in lakefile.toml handles syntax linters at build time;
# this script runs the semantic `@[env_linter]` checks which require `#lint`.

set -euo pipefail

SUMMARY_MODE=false
[ "${1:-}" = "--summary" ] && SUMMARY_MODE=true

# Create temporary Lean file to run #lint
# Portable temp file (s902): BSD mktemp does not randomise a template with a
# suffix — `mktemp /tmp/physproof-lint-XXXXXX.lean` created that literal name, so an
# interrupted run left a file that made the next run die with "File exists".
# A random directory with the .lean inside works on GNU and BSD alike.
TMPDIR_X=$(umask 077 && mktemp -d /tmp/physproof-lint-XXXXXX)
TMPFILE="$TMPDIR_X/probe.lean"
trap 'rm -rf "$TMPDIR_X"' EXIT

# Import the root module PhysProof (which imports everything that compiled)
# and run all linters. If some modules failed to build, they won't be checked.
cat > "$TMPFILE" << 'LEANEOF'
import PhysProof

-- Run all registered @[env_linter] checks on PhysProof declarations
#lint in PhysProof
LEANEOF

echo "Running #lint in PhysProof (all env_linters)..." >&2

# Run the lint — capture both stdout and stderr
LINT_OUT=$(lake env lean "$TMPFILE" 2>&1 || true)

# Parse results
# #lint output format:
#   /-- The `linterName` linter reports: -/
#   -- DECL_NAME: message
#   ...
# Or: "-- Found 0 errors in N declarations with M linters"

# Check for import failures (modules that didn't compile)
# `grep -c` PRINTS "0" and ALSO exits 1 on zero matches, so `|| echo 0`
# appends a second "0" and the value becomes the two-line string "0\n0".
# That made every clean run print `[: 0\n0: integer expected` from the
# test below -- silently, for as long as this check could not fail (s854).
# House idiom (lake-build.sh:175, start-session.sh:1083): swallow with
# `|| true`, then default via parameter expansion.
IMPORT_ERRORS=$(echo "$LINT_OUT" | grep -c 'does not exist' 2>/dev/null || true)
IMPORT_ERRORS=${IMPORT_ERRORS:-0}

FOUND_LINE=$(echo "$LINT_OUT" | grep -oP 'Found \d+ errors in \d+ declarations.*' | head -1 || true)

if $SUMMARY_MODE; then
    if [ "$IMPORT_ERRORS" -gt 0 ]; then
        echo "#lint: SKIPPED ($IMPORT_ERRORS modules missing .olean — rebuild with 'lake build')"
    elif [ -n "$FOUND_LINE" ]; then
        echo "#lint: $FOUND_LINE"
    else
        echo "#lint: all declarations passed all linters."
    fi
    exit 0
fi

echo "============================================================"
echo "  #lint Report (All Env Linters)"
echo "============================================================"
echo ""

if [ -n "$FOUND_LINE" ]; then
    echo "  $FOUND_LINE"
    echo ""
fi

# Show full output (truncated for very large outputs).
# The `| head -200` closes the pipe after 200 lines; when $LINT_OUT
# overflows the pipe buffer, echo takes SIGPIPE (141) and pipefail+set -e
# killed the whole script — a timing race that hit 2 of 4 `make lint`
# runs at s889 and was misattributed to the Makefile's lake invocation.
# Same class as the grep -c footgun above: swallow with `|| true`.
LINE_COUNT=$(echo "$LINT_OUT" | wc -l)
if [ "$LINE_COUNT" -gt 200 ]; then
    echo "$LINT_OUT" | head -200 || true
    echo ""
    echo "  ... ($((LINE_COUNT - 200)) more lines — run \`lake env lean <tmpfile>\` for full output)"
else
    echo "$LINT_OUT"
fi
