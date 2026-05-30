#!/bin/bash
# check-dashboard-build.sh — pre-commit gate for dashboard changes (session 576).
#
# Why this exists: shell.js lives inside the HTML_BODY template literal, so a
# stray backtick — even in a // comment — closes the literal and breaks the
# esbuild build. The pattern validator (scripts/validate-dashboard-js.js) does
# NOT rebuild; it checks a fixed set of source patterns and the *previous*
# dist, so it cannot catch a new build-breaking edit. This script closes that
# gap: when any dashboard/src file is staged it runs BOTH the pattern validator
# AND a real esbuild build, blocking the commit if either fails — so the error
# is caught at commit time, not at deploy (session 576 backtick incident).
#
# Scope: runs only when staged changes touch dashboard/src/ (the bundle source).
# Bypass (only for a genuinely intentional WIP commit): SKIP_DASHBOARD_CHECK=1.

set -u

[ "${SKIP_DASHBOARD_CHECK:-0}" = "1" ] && exit 0

REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || exit 0
cd "$REPO_ROOT" || exit 0

# Only gate when the staged set touches dashboard source that feeds the bundle.
if ! git diff --cached --name-only --diff-filter=ACMR | grep -qE '^dashboard/src/'; then
    exit 0
fi

echo ""
echo "🔍 Dashboard source staged — validating + building the bundle..."

# 1. Source-pattern validator: apostrophe escaping, comment-eats-code, regex
#    escapes inside the template literal, brace balance, esbuild minify guard.
if [ -f scripts/validate-dashboard-js.js ]; then
    if ! node scripts/validate-dashboard-js.js; then
        echo ""
        echo "❌ COMMIT BLOCKED: dashboard JS pattern validation failed (see above)."
        echo "   Bypass (NOT recommended): SKIP_DASHBOARD_CHECK=1 git commit ..."
        exit 1
    fi
fi

# 2. Real esbuild build: catches structural breaks the pattern checks miss —
#    a backtick closing the template literal, unclosed braces, bad syntax, etc.
if [ -f dashboard/esbuild.config.mjs ]; then
    BUILD_LOG="$(mktemp -t dash-build-precommit.XXXXXX.log)"
    if ! ( cd dashboard && npm run build >"$BUILD_LOG" 2>&1 ); then
        echo ""
        echo "❌ COMMIT BLOCKED: dashboard esbuild build failed:"
        echo ""
        grep -iE 'error|✘|unexpected|expected' "$BUILD_LOG" | head -8 | sed 's/^/   /'
        echo ""
        echo "   Full log: $BUILD_LOG"
        echo "   Bypass (NOT recommended): SKIP_DASHBOARD_CHECK=1 git commit ..."
        exit 1
    fi
    rm -f "$BUILD_LOG"
    echo "  ✅ dashboard bundle builds clean"
fi

exit 0
