#!/bin/bash
# doc-freshness-guard.sh — pre-commit gate keeping the always-loaded docs
# (CLAUDE.md, README.md, the operating manuals, key docs/*.md) honest.
#
# Wired into .git/hooks/pre-commit alongside the gitleaks, bound-widening,
# sorry-db and dashboard-build guards.
#
# Why (s646 audit): sessions 614-645 closed out with hand-crafted commits
# that bypassed end-session.sh Phase B, so the CLAUDE.md/README generators
# never ran — CLAUDE.md shipped 33 sessions stale, ending mid-word, and
# nothing flagged it. This guard makes the *commit that ships a journal*
# (the close-out signature) prove the self-description is current.
#
# Behaviour (heal, then block):
#   1. Trigger only when a JOURNAL/session-NNN.md is staged — ordinary
#      data/code commits are untouched.
#   2. Self-heal: update-doc-state.py refills <!-- AUTO-STATE --> regions
#      from live data; any file it touches is re-staged.
#   3. Check: check-doc-freshness.py (numeric drift + session-count lag).
#      On drift, one regeneration attempt of CLAUDE.md + README via
#      update-claude-context.sh — but only when .build-clean-stamp proves
#      a clean build newer than every build input (_build_status.py's set,
#      root module included; the same cache logic start-session.sh uses),
#      so the hook never triggers a 2-minute build.
#   4. Still drifting -> BLOCK with exact fix instructions.
#
# Bypass (sparingly): SKIP_DOC_FRESHNESS=1 git commit ...   or --no-verify

set -u

[ "${SKIP_DOC_FRESHNESS:-0}" = "1" ] && exit 0

REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || exit 0
cd "$REPO_ROOT" || exit 0

# Testability: DOC_GUARD_STAGED overrides the staged-file list.
STAGED="${DOC_GUARD_STAGED:-$(git diff --cached --name-only 2>/dev/null)}"

# Trigger: a session journal is being committed (close-out signature).
echo "$STAGED" | grep -qE '^JOURNAL/session-[0-9]+\.md$' || exit 0

echo ""
echo "🔍 Doc-freshness guard (journal staged → close-out commit)..."

# ── 1. Self-heal AUTO-STATE regions and re-stage what changed ──────────
HEAL_OUT=$(python3 scripts/update-doc-state.py 2>/dev/null || true)
echo "$HEAL_OUT" | sed -n 's/^updated \(.*\)/  AUTO-STATE healed: \1/p'
echo "$HEAL_OUT" | sed -n 's/^updated [0-9]* marker(s) in \(.*\)$/\1/p' | while read -r f; do
    [ -n "$f" ] && git add -- "$f" 2>/dev/null
done

freshness_ok() {
    python3 scripts/check-doc-freshness.py >/dev/null 2>&1
}

# ── 2. Check; on drift, one cached-clean regeneration attempt ──────────
if ! freshness_ok; then
    CAN_REGEN=false
    if [ -f .build-clean-stamp ]; then
        # _build_status.py's input set (PhysProof.lean, lakefile.*,
        # lake-manifest.json and lean-toolchain as well as PhysProof/**):
        # BUILD_STATUS=clean below is only honest when none moved. The old
        # find over PhysProof/ alone let a root-only edit regenerate
        # CLAUDE.md as 'Build completed successfully'.
        if NEWER_INPUTS=$(python3 scripts/_build_status.py --root . --newer-than .build-clean-stamp 2>/dev/null) \
                && [ -z "$NEWER_INPUTS" ]; then
            CAN_REGEN=true
        fi
    fi
    if $CAN_REGEN; then
        echo "  drift detected — regenerating CLAUDE.md + README (build-clean stamp is current)..."
        if BUILD_STATUS=clean bash scripts/update-claude-context.sh >/dev/null 2>&1; then
            git add -- CLAUDE.md README.md 2>/dev/null
            python3 scripts/update-doc-state.py >/dev/null 2>&1 || true
            git add -- CLAUDE.md README.md 2>/dev/null
        fi
    fi
fi

if freshness_ok; then
    echo "✅ Always-loaded docs are fresh"
    exit 0
fi

echo ""
echo "❌ COMMIT BLOCKED: a close-out commit would ship stale always-loaded docs."
echo ""
python3 scripts/check-doc-freshness.py 2>/dev/null | grep -v ": fresh$" | head -20
echo ""
echo "CLAUDE.md / README carry the project's self-description; committing a"
echo "session journal while they are stale is how sessions 614-645 drifted"
echo "33 sessions without anyone noticing (s646 audit)."
echo ""
echo "To fix:"
echo "  BUILD_STATUS=clean bash scripts/update-claude-context.sh   # if the build is clean"
echo "  python3 scripts/update-doc-state.py"
echo "  git add CLAUDE.md README.md docs/"
echo ""
echo "Or simply close out via 'make end' / 'make superend', which does all"
echo "of this for you."
echo ""
echo "To bypass (NOT RECOMMENDED): SKIP_DOC_FRESHNESS=1 git commit ..."
exit 1
