#!/usr/bin/env bash
# ots-dry-run-setup.sh — scaffolding for the 24-hour OTS dry-run test.
#
# OTS-AUTO-8 Artifact 1 (session 498). Sets up an isolated git worktree
# at `.dry-run-worktree/` where the autopilot can run end-to-end without
# touching `main`. The dry-run worktree is a sibling of the main repo
# tree, with its own branch (`ots-dry-run-498`) and its own `.planning`,
# `.sorry-db`, etc.
#
# The dry-run itself is NOT executed by this script. After running this
# script:
#
#   1. cd .dry-run-worktree/
#   2. ./scripts/ots-autopilot.sh start
#   3. Wait 24 hours.
#   4. Check `META/OTS-AUTO-8-CHECKLIST.md` against the result.
#
# Usage:
#   bash scripts/ots-dry-run-setup.sh              # set up
#   bash scripts/ots-dry-run-setup.sh --teardown   # remove worktree
#   bash scripts/ots-dry-run-setup.sh --status     # show worktree state

set -euo pipefail

WORKTREE_DIR=".dry-run-worktree"
WORKTREE_BRANCH="ots-dry-run-$(date +%Y%m%d)"
MAIN_BRANCH="main"

cmd_setup() {
    if [ -d "$WORKTREE_DIR" ]; then
        echo "Worktree $WORKTREE_DIR already exists. Use --teardown first."
        exit 1
    fi

    echo "→ Creating worktree at $WORKTREE_DIR on branch $WORKTREE_BRANCH..."
    git worktree add -b "$WORKTREE_BRANCH" "$WORKTREE_DIR" "$MAIN_BRANCH"

    echo "→ Marking worktree as dry-run (creates .ots-dry-run flag)..."
    touch "$WORKTREE_DIR/.ots-dry-run"
    cat > "$WORKTREE_DIR/.ots-dry-run.config" << EOF
# OTS dry-run configuration — session 498, OTS-AUTO-8 Artifact 1.
# When this file exists the autopilot:
#   - never pushes to origin
#   - never invokes make deploy
#   - never emits to the production live feed
#   - writes all commits to the dry-run branch only
#
# To exit dry-run mode, delete this file and ./.ots-dry-run.
DRY_RUN_STARTED=$(date -Iseconds)
DRY_RUN_BRANCH=$WORKTREE_BRANCH
DRY_RUN_DURATION_TARGET_HOURS=24
EOF

    echo "→ Setup complete. Next steps:"
    echo "    cd $WORKTREE_DIR"
    echo "    bash scripts/ots-autopilot.sh start"
    echo "  Then wait ~24h and consult META/OTS-AUTO-8-CHECKLIST.md."
}

cmd_teardown() {
    if [ ! -d "$WORKTREE_DIR" ]; then
        echo "No worktree at $WORKTREE_DIR — nothing to tear down."
        return 0
    fi

    echo "→ Tearing down worktree $WORKTREE_DIR..."
    # Safety: make sure no autopilot is still running in there.
    if pgrep -f "$WORKTREE_DIR" > /dev/null 2>&1; then
        echo "  ⚠ Processes still running with worktree path in cmdline."
        echo "  Stop the autopilot first (make ots-stop in the worktree)."
        exit 1
    fi

    git worktree remove --force "$WORKTREE_DIR"

    # Delete the dry-run branch if it has no unmerged work
    if git branch | grep -q "$WORKTREE_BRANCH"; then
        echo "  Branch $WORKTREE_BRANCH still exists. Inspect with:"
        echo "    git log --oneline $MAIN_BRANCH..$WORKTREE_BRANCH"
        echo "  Then either merge or delete (git branch -D $WORKTREE_BRANCH)."
    fi

    echo "  Done."
}

cmd_status() {
    if [ ! -d "$WORKTREE_DIR" ]; then
        echo "No dry-run worktree present. Run --setup."
        return 0
    fi

    echo "Worktree: $WORKTREE_DIR"
    if [ -f "$WORKTREE_DIR/.ots-dry-run.config" ]; then
        cat "$WORKTREE_DIR/.ots-dry-run.config" | sed 's/^/  /'
    fi

    echo ""
    echo "Recent commits in worktree:"
    git -C "$WORKTREE_DIR" log --oneline -5 2>/dev/null | sed 's/^/  /'

    echo ""
    echo "Autopilot state (if running):"
    if [ -f "$WORKTREE_DIR/.ots-state" ]; then
        cat "$WORKTREE_DIR/.ots-state" | sed 's/^/  /'
    else
        echo "  (no .ots-state file — autopilot not running in worktree)"
    fi
}

case "${1:-setup}" in
    setup|--setup) cmd_setup ;;
    teardown|--teardown) cmd_teardown ;;
    status|--status) cmd_status ;;
    *)
        echo "Usage: $0 [setup|teardown|status]"
        echo "  setup     — create the dry-run worktree (default)"
        echo "  teardown  — remove the worktree"
        echo "  status    — show worktree state"
        exit 1
        ;;
esac
