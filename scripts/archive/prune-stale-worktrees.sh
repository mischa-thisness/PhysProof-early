#!/bin/bash
# prune-stale-worktrees.sh — Remove git worktrees older than a threshold
#
# Usage:
#   bash scripts/prune-stale-worktrees.sh                  # prune worktrees older than 24h
#   bash scripts/prune-stale-worktrees.sh --max-age-hours 6 # prune worktrees older than 6h
#   bash scripts/prune-stale-worktrees.sh --dry-run         # show what would be removed
#   bash scripts/prune-stale-worktrees.sh --all             # remove ALL worktrees regardless of age

set -euo pipefail

ROOT=$(git rev-parse --show-toplevel 2>/dev/null)
if [ -z "$ROOT" ]; then
    echo "ERROR: not in a git repository" >&2
    exit 1
fi

# Defaults
MAX_AGE_HOURS=24
DRY_RUN=false
ALL=false

# Parse arguments
while [[ $# -gt 0 ]]; do
    case "$1" in
        --max-age-hours)
            if [[ -z "${2:-}" ]] || ! [[ "$2" =~ ^[0-9]+$ ]]; then
                echo "ERROR: --max-age-hours requires a positive integer" >&2
                exit 1
            fi
            MAX_AGE_HOURS="$2"
            shift 2
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --all)
            ALL=true
            shift
            ;;
        -h|--help)
            echo "Usage: $0 [--max-age-hours N] [--dry-run] [--all]"
            echo ""
            echo "  --max-age-hours N   Age threshold in hours (default: 24)"
            echo "  --dry-run           Show what would be removed without doing it"
            echo "  --all               Remove ALL worktrees regardless of age"
            exit 0
            ;;
        *)
            echo "ERROR: unknown option: $1" >&2
            exit 1
            ;;
    esac
done

MAX_AGE_SECONDS=$((MAX_AGE_HOURS * 3600))
NOW=$(date +%s)

WORKTREE_COUNT=0
BRANCH_COUNT=0
WORKTREE_DIR="$ROOT/.claude/worktrees"

# Collect active worktree paths (for orphan branch detection later)
declare -A ACTIVE_WORKTREE_BRANCHES=()

# Step 1: Prune worktrees under .claude/worktrees/
while IFS= read -r line; do
    [ -z "$line" ] && continue
    wt_path=$(echo "$line" | awk '{print $1}')

    # Only consider worktrees under .claude/worktrees/
    case "$wt_path" in
        "$WORKTREE_DIR"/*) ;;
        *) continue ;;
    esac

    # Extract the branch name from the git worktree list output: [branchname]
    wt_branch=$(echo "$line" | grep -oP '\[.*?\]' | tr -d '[]' || echo "")

    # Check age
    if [ -d "$wt_path" ]; then
        wt_mtime=$(stat -c%Y "$wt_path" 2>/dev/null || echo "$NOW")
        wt_age=$((NOW - wt_mtime))
        wt_age_hours=$((wt_age / 3600))
    else
        # Directory doesn't exist — always remove
        wt_age=$((MAX_AGE_SECONDS + 1))
        wt_age_hours=$((MAX_AGE_HOURS + 1))
    fi

    if $ALL || [ "$wt_age" -gt "$MAX_AGE_SECONDS" ]; then
        if $DRY_RUN; then
            echo "[dry-run] Would remove worktree: $wt_path (age: ${wt_age_hours}h)"
            [ -n "$wt_branch" ] && echo "[dry-run]   and branch: $wt_branch"
        else
            if git worktree remove --force "$wt_path" 2>/dev/null; then
                : # success
            else
                rm -rf "$wt_path"
            fi
        fi
        WORKTREE_COUNT=$((WORKTREE_COUNT + 1))
    else
        # Track branches of worktrees we're keeping
        [ -n "$wt_branch" ] && ACTIVE_WORKTREE_BRANCHES["$wt_branch"]=1
    fi
done < <(git worktree list 2>/dev/null)

# Run git worktree prune to clean up stale admin files after removals
if ! $DRY_RUN && [ "$WORKTREE_COUNT" -gt 0 ]; then
    git worktree prune 2>/dev/null || true
fi

# Step 2: Remove orphaned worktree directories on disk
# These are directories under .claude/worktrees/ that exist on disk but are
# NOT registered with `git worktree list` (e.g., left over from a crash or
# incomplete cleanup). We scan the filesystem directly.
if [ -d "$WORKTREE_DIR" ]; then
    # Collect paths that git knows about (from step 1)
    declare -A REGISTERED_PATHS=()
    while IFS= read -r line; do
        [ -z "$line" ] && continue
        rp=$(echo "$line" | awk '{print $1}')
        REGISTERED_PATHS["$rp"]=1
    done < <(git worktree list 2>/dev/null)

    for dir in "$WORKTREE_DIR"/agent-*; do
        [ -d "$dir" ] || continue

        # Skip if git already knows about this worktree (handled in step 1)
        if [ -n "${REGISTERED_PATHS[$dir]+x}" ]; then
            continue
        fi

        # Check age
        dir_mtime=$(stat -c%Y "$dir" 2>/dev/null || echo "$NOW")
        dir_age=$((NOW - dir_mtime))
        dir_age_hours=$((dir_age / 3600))

        if $ALL || [ "$dir_age" -gt "$MAX_AGE_SECONDS" ]; then
            if $DRY_RUN; then
                echo "[dry-run] Would remove orphaned directory: $dir (age: ${dir_age_hours}h)"
            else
                rm -rf "$dir"
            fi
            WORKTREE_COUNT=$((WORKTREE_COUNT + 1))
        fi
    done
fi

# Step 3: Clean orphaned worktree-agent-* branches
# A branch is orphaned if it matches the worktree-agent-* pattern
# but has no corresponding active worktree
while IFS= read -r branch; do
    [ -z "$branch" ] && continue
    branch=$(echo "$branch" | xargs)  # trim whitespace

    # Skip if this branch belongs to a worktree we're keeping
    if [ -n "${ACTIVE_WORKTREE_BRANCHES[$branch]+x}" ]; then
        continue
    fi

    if $DRY_RUN; then
        echo "[dry-run] Would delete orphaned branch: $branch"
    else
        git branch -D "$branch" 2>/dev/null || true
    fi
    BRANCH_COUNT=$((BRANCH_COUNT + 1))
done < <(git branch 2>/dev/null | sed 's/^[* ]*//' | grep '^worktree-agent-')

# Summary
if $DRY_RUN; then
    echo ""
    echo "Dry run: would prune $WORKTREE_COUNT worktrees, $BRANCH_COUNT branches (threshold: ${MAX_AGE_HOURS}h)"
else
    echo "Pruned $WORKTREE_COUNT worktrees, $BRANCH_COUNT branches (threshold: ${MAX_AGE_HOURS}h)"
fi
