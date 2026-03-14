#!/bin/bash
# Sync filtered PhysProof content to SourceHut
# Only pushes: Lean sources, build config, journals, README
# Excludes: dashboard, scripts, .claude, CLAUDE.md, docs, tooling, .DS_Store
set -euo pipefail

REMOTE="sourcehut"
REF="refs/sourcehut-sync"
MAIN="main"

# Check remote exists
if ! git remote get-url "$REMOTE" >/dev/null 2>&1; then
  echo "⚠ Remote '$REMOTE' not configured. Add it with:"
  echo "  git remote add sourcehut git@git.sr.ht:~thisness-us/PhysProof-alpha"
  exit 1
fi

# Build filtered tree using a temporary index
TMPINDEX=$(mktemp)
trap "rm -f $TMPINDEX" EXIT

# Load main's full tree
GIT_INDEX_FILE="$TMPINDEX" git read-tree "$MAIN"

# Keep only: Lean sources, build config, session journals, README
# Remove everything else (including .DS_Store inside included dirs)
ALL_FILES=$(GIT_INDEX_FILE="$TMPINDEX" git ls-files --cached)
KEEP=$(echo "$ALL_FILES" | grep -E '^(PhysProof/.*\.lean$|PhysProof\.lean$|lakefile\.toml$|lean-toolchain$|lake-manifest\.json$|JOURNAL/.*\.md$|README\.md$|CLAUDE\.md$|\.sorry-db$|Makefile$|docs/(phase-audit|linearpmap).*\.md$|\.github/workflows/lean_action_ci\.yml$|SETUP-INSTRUCTIONS\.md$)' || true)
TO_REMOVE=$(comm -23 <(echo "$ALL_FILES" | sort) <(echo "$KEEP" | sort))

if [ -n "$TO_REMOVE" ]; then
  echo "$TO_REMOVE" | tr '\n' '\0' | xargs -0 env GIT_INDEX_FILE="$TMPINDEX" git update-index --force-remove
fi

# Write the filtered tree
TREE=$(GIT_INDEX_FILE="$TMPINDEX" git write-tree)

# Check if tree has changed from last sync
PREV_COMMIT=""
if git rev-parse --verify "$REF" >/dev/null 2>&1; then
  PREV_COMMIT=$(git rev-parse "$REF")
  PREV_TREE=$(git rev-parse "${PREV_COMMIT}^{tree}")
  if [ "$TREE" = "$PREV_TREE" ]; then
    echo "✓ SourceHut already up to date"
    exit 0
  fi
fi

# Get commit info from main
MAIN_SHA=$(git rev-parse --short "$MAIN")
MAIN_MSG=$(git log -1 --format=%s "$MAIN")
COMMIT_MSG="sync ${MAIN_SHA}: ${MAIN_MSG}"

# Create commit (with parent if previous sync exists)
if [ -n "$PREV_COMMIT" ]; then
  NEW_COMMIT=$(echo "$COMMIT_MSG" | git commit-tree "$TREE" -p "$PREV_COMMIT")
else
  NEW_COMMIT=$(echo "$COMMIT_MSG" | git commit-tree "$TREE")
fi

# Update local ref
git update-ref "$REF" "$NEW_COMMIT"

# Push to SourceHut
echo "→ Pushing to SourceHut..."
if git push "$REMOTE" "${REF}:refs/heads/main" 2>&1; then
  FILE_COUNT=$(echo "$KEEP" | grep -c . || echo 0)
  echo "✅ SourceHut synced ($FILE_COUNT files)"
else
  echo "✗ Push failed — check SSH key at https://meta.sr.ht/keys"
  exit 1
fi
