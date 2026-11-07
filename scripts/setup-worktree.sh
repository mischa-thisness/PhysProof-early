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

# A worker needs its own writable build state (.lake/build). A whole-.lake
# symlink would send builds into the main checkout, so it is refused; the
# supported sharing form is the read-only .lake/packages link made below.
# This includes dangling links: they must not turn into a copy destination
# outside the worker's checkout.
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

# Prepare .lake. Dependencies (.lake/packages, about 148k files, mostly
# Mathlib oleans) are shared read-only from the main checkout when the
# worker's lake-manifest.json is byte-identical to main's: lake then never
# writes there (2026-11-06: a full `lake build PhysProof` in a worktree with a
# symlinked packages dir touched 0 package files and rebuilt 0 modules).
# A different manifest would make lake check out other dependency revisions
# inside the shared directory, so that case keeps the private full copy.
# Only .lake/build (about 10k files) is copied; it is what a worker rewrites.
# Per-worktree file count drops from ~157k to ~10k, which is what exhausted
# btrfs metadata on 2026-11-04 with ~430 reflinked copies.
# PHYSPROOF_PRIVATE_LAKE=1 forces the old full private copy.
copy_tree() {
    if [ "$(uname -s)" = "Darwin" ]; then
        # macOS: BSD cp has no --reflink; -c uses clonefile(2) (APFS CoW,
        # near-instant, falls back to a real copy across volumes). s902.
        cp -c -a "$1" "$2"
    else
        cp -a --reflink=auto "$1" "$2"
    fi
}
if [ -d "$MAIN_ROOT/.lake" ] && [ ! -d .lake ]; then
    if [ -d "$MAIN_ROOT/.lake/packages" ] && [ -d "$MAIN_ROOT/.lake/build" ] \
       && [ "${PHYSPROOF_PRIVATE_LAKE:-0}" != 1 ] \
       && cmp -s lake-manifest.json "$MAIN_ROOT/lake-manifest.json"; then
        echo "  Sharing .lake/packages from main (manifest identical); copying .lake/build via reflink..."
        mkdir .lake
        ln -s "$MAIN_ROOT/.lake/packages" .lake/packages
        copy_tree "$MAIN_ROOT/.lake/build" .lake/build
        echo "  ✅ .lake ready (shared packages, private build $(du -sh .lake/build 2>/dev/null | cut -f1))"
    else
        echo "  Manifest differs from main or private cache requested; copying all of .lake via reflink..."
        copy_tree "$MAIN_ROOT/.lake" .lake
        echo "  ✅ .lake ready ($(du -sh .lake 2>/dev/null | cut -f1))"
    fi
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
