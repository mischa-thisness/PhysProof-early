#!/bin/bash
# setup-worktree.sh — Prepare a worktree for parallel proof work
#
# Called by sub-agents at the start of their work.
# Sets up the .lake build cache so the build wrapper works without
# re-downloading or re-compiling Mathlib.
#
# Usage (from worktree root):
#   bash scripts/setup-worktree.sh

set -euo pipefail

# A worker needs its own writable build state. This includes dangling links:
# they must not turn into a copy destination outside the worker's checkout.
if [ -L .lake ]; then
    echo "Refusing shared or symlinked .lake; preserve it and prepare a private cache." >&2
    exit 1
fi

# Find the main repo root via git's common dir (shared .git for all worktrees)
GIT_COMMON=$(git rev-parse --git-common-dir 2>/dev/null || echo "")
if [ -z "$GIT_COMMON" ] || [ "$GIT_COMMON" = ".git" ]; then
    # .git is a regular directory — we're in the main repo, not a worktree
    echo "Not in a worktree (or already in main). Skipping setup."
    exit 0
fi

# GIT_COMMON points to main-repo/.git — derive the main repo root
MAIN_ROOT=$(cd "$GIT_COMMON" && cd .. && pwd)

echo "Setting up worktree for parallel proof work..."
echo "  Main repo: $MAIN_ROOT"
echo "  Worktree:  $(pwd)"

# Copy .lake using btrfs reflink (near-instant, copy-on-write)
if [ -d "$MAIN_ROOT/.lake" ] && [ ! -d .lake ]; then
    if [ "$(uname -s)" = "Darwin" ]; then
        # macOS: BSD cp has no --reflink; -c uses clonefile(2) (APFS CoW,
        # near-instant, falls back to a real copy across volumes). s902.
        echo "  Copying .lake via APFS clonefile (cp -c)..."
        cp -c -a "$MAIN_ROOT/.lake" .lake
    else
        echo "  Copying .lake via reflink (btrfs CoW)..."
        cp -a --reflink=auto "$MAIN_ROOT/.lake" .lake
    fi
    echo "  ✅ .lake ready ($(du -sh .lake 2>/dev/null | cut -f1))"
else
    if [ -d .lake ]; then
        echo "  .lake already exists"
    else
        echo "  ⚠ No .lake in main repo — run 'lake exe cache get' in main first"
    fi
fi

# Worker worktrees do not need publishing credentials. emit.sh routes activity
# to the canonical checkout; publication belongs to the integrator. Preserve
# any existing local .env, but never distribute the primary checkout's copy.

# Copy .sorry-db for reference
if [ -f "$MAIN_ROOT/.sorry-db" ] && [ ! -f .sorry-db ]; then
    cp "$MAIN_ROOT/.sorry-db" .sorry-db
    echo "  ✅ .sorry-db copied"
fi

echo ""
echo "Worktree ready. Run 'bash scripts/lake-build.sh PhysProof.Module.Name' to verify."
