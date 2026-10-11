#!/bin/bash
# closeout-build-guard.sh — two guards that fire on the CLOSE-OUT commit.
#
# Added by the 2026-07-28 whole-project audit. Both close gaps that the audit
# found had been open long enough to do real damage:
#
#   1. NO BUILD GATE ANYWHERE. The pre-commit assembly gated secrets, bound
#      widening, sorry-db staleness, dashboard build and doc freshness — but
#      never `lake build`. Core Principle #1 is "Everything must typecheck",
#      and the only thing enforcing it at commit time was a string in
#      CLAUDE.md ("Build not verified at session end"). A per-commit build is
#      far too slow, but the commit that ships a JOURNAL/session-NNN.md is the
#      project's close-out signature — that one can afford to prove the tree
#      typechecks. This uses the SAME cached-stamp logic start-session.sh and
#      doc-freshness-guard.sh already use, so it costs nothing when the build
#      is already known-clean and never triggers a build itself.
#
#   2. SCRATCH MODULES INSIDE THE BUILD TARGET. Sessions routinely create
#      PhysProof/**/Scratch<NNN>.lean probe files. They are inside `lean_lib
#      PhysProof`, so lake builds them; and when the source is deleted without
#      clearing .lake, the stale .olean survives. lean4checker replays OLEANS,
#      not sources, so `Scratch747.olean` re-declaring a constant that had
#      since landed for real made `make envcheck` — the project's deepest
#      gate — fail with a kernel error, undetected. The audit found 28 such
#      stale modules and 101 source-less artifact sets in total.
#
# Trigger: only when a session journal is staged. Ordinary commits untouched.
# Bypass:  SKIP_CLOSEOUT_BUILD_GUARD=1 git commit ...   (or --no-verify)

set -u

[ "${SKIP_CLOSEOUT_BUILD_GUARD:-0}" = "1" ] && exit 0

REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || exit 0
cd "$REPO_ROOT" || exit 0

# Testability hook, mirroring doc-freshness-guard.sh's DOC_GUARD_STAGED.
STAGED="${CLOSEOUT_GUARD_STAGED:-$(git diff --cached --name-only 2>/dev/null)}"
echo "$STAGED" | grep -qE '^JOURNAL/session-[0-9]+\.md$' || exit 0

echo ""
echo "🔍 Close-out guard (journal staged)..."

FAIL=0

# ── 1. No scratch/probe modules inside the built library ───────────────
SCRATCH=$(find PhysProof -type f \
            \( -name 'Scratch*.lean' -o -name 'Ax[0-9]*.lean' \
               -o -name '_Scratch*.lean' -o -name '*Probe*.lean' \) \
            2>/dev/null || true)
if [ -n "$SCRATCH" ]; then
    echo ""
    echo "❌ COMMIT BLOCKED: scratch modules are inside the build target."
    echo ""
    echo "$SCRATCH" | sed 's/^/     /'
    echo ""
    echo "   These are compiled as part of \`lean_lib PhysProof\`. Delete them"
    echo "   (and their .lake artifacts) before closing the session:"
    echo "     rm <file> && python3 scripts/prune-stale-oleans.py"
    echo ""
    FAIL=1
fi

# ── 2. Source-less build artifacts (stale .olean / ir residue) ─────────
STALE_N=$(python3 scripts/prune-stale-oleans.py --count 2>/dev/null || echo 0)
if [ "${STALE_N:-0}" -gt 0 ]; then
    echo ""
    echo "❌ COMMIT BLOCKED: $STALE_N build artifact(s) have no source file."
    echo ""
    echo "   lean4checker replays OLEANS, not sources — a stale one can fail"
    echo "   \`make envcheck\` with a kernel error that names a module you"
    echo "   already deleted. Clear them:"
    echo "     python3 scripts/prune-stale-oleans.py --prune"
    echo ""
    FAIL=1
fi

# ── 3. The tree typechecks (cached-stamp logic, never builds) ──────────
#
# WARN by default, not BLOCK — matching the sorry-db-guard idiom (STRICT=1
# escalates). This leg was written as a block and that was WRONG, caught
# before it ever fired in anger:
#
#   `end-session.sh` never runs lake. `.build-clean-stamp` is refreshed by
#   start-session.sh at the START of a session; the session then edits .lean
#   files; so at EVERY close-out the session's own work is newer than the
#   stamp. A blocking version would have blocked every single session close,
#   on an unattended loop. That is precisely why end-session DERIVES "build
#   not verified" rather than asserting clean — the honest-unknown state is
#   normal here, not exceptional, and a gate must not treat the normal state
#   as a failure.
#
# The scratch-module and stale-artifact legs above stay BLOCKING: those are
# rare, unambiguous, and cheap to fix, and one of them had `make envcheck`
# red on a kernel error for at least a session.
STRICT_BUILD="${STRICT:-0}"
if [ ! -f .build-clean-stamp ]; then
    echo "⚠  WARN: no .build-clean-stamp — the tree has never been verified"
    echo "   clean. Run: bash scripts/lake-build.sh"
    [ "$STRICT_BUILD" = "1" ] && FAIL=1
else
    # The build-input set is _build_status.py's, the one the dashboard pill
    # and end-session's derive_build_status use; it includes PhysProof.lean,
    # which this leg's own find over PhysProof/ used to miss (an import added
    # to the root, never built, shipped with no warning).
    NEWER=$(python3 scripts/_build_status.py --root . --newer-than .build-clean-stamp 2>/dev/null) \
        || NEWER="(the build inputs could not be compared with .build-clean-stamp)"
    if [ -n "$NEWER" ]; then
        echo ""
        echo "⚠  WARN: this close-out ships a build that was not re-verified"
        echo "   after the session's own edits."
        echo ""
        echo "   Changed after the last verified clean build:"
        echo "$NEWER" | head -5 | sed 's/^/     /'
        [ "$(echo "$NEWER" | wc -l)" -gt 5 ] && echo "     … and $(( $(echo "$NEWER" | wc -l) - 5 )) more"
        echo ""
        echo "   CLAUDE.md will correctly say 'Build not verified at session end'."
        echo "   To ship a verified-clean close-out: bash scripts/lake-build.sh"
        echo "   To make this a hard block:          STRICT=1 git commit ..."
        echo ""
        [ "$STRICT_BUILD" = "1" ] && FAIL=1
    fi
fi

if [ "$FAIL" -ne 0 ]; then
    exit 1
fi

echo "✅ Close-out guard: no scratch modules, no stale build artifacts"
exit 0
