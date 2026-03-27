#!/bin/bash
# Sync filtered PhysProof content to SourceHut
# Replays each main commit individually so SourceHut gets the same
# commit-by-commit history with identical messages and authorship.
#
# Only includes: Lean sources, build config, journals, README, docs
# Excludes: dashboard, scripts, .claude, tooling, .DS_Store
set -euo pipefail
REMOTE="sourcehut"
REF="refs/sourcehut-sync"
MAIN_REF="refs/sourcehut-main"  # tracks which main commit was last synced
MAIN="main"
KEEP_PATTERN='^(PhysProof/.*\.lean$|PhysProof\.lean$|lakefile\.toml$|lean-toolchain$|lake-manifest\.json$|JOURNAL/.*\.md$|README\.md$|CLAUDE\.md$|GEMINI.*\.md$|FUN-.*\.md$|CRAZY-.*\.md$|CURIOUS-.*\.md$|DEEP-.*\.md$|LICENSE$|\.sorry-db$|\.papers-db$|Makefile$|\.github/workflows/lean_action_ci\.yml$|docs/.*\.(md|svg|tex|bib|json)$|report\.html$)'
# Check remote exists
if ! git remote get-url "$REMOTE" >/dev/null 2>&1; then
  echo "⚠ Remote '$REMOTE' not configured. Add it with:"
  echo "  git remote add sourcehut git@git.sr.ht:~thisness-us/PhysProof-alpha"
  exit 1
fi

TMPINDEX=$(mktemp)
trap "rm -f $TMPINDEX" EXIT

# Build a filtered tree from a given commit
filter_tree() {
  local commit="$1"
  GIT_INDEX_FILE="$TMPINDEX" git read-tree "$commit"
  local all_files
  all_files=$(GIT_INDEX_FILE="$TMPINDEX" git ls-files --cached)
  local keep
  keep=$(echo "$all_files" | grep -E "$KEEP_PATTERN" || true)
  local to_remove
  to_remove=$(comm -23 <(echo "$all_files" | sort) <(echo "$keep" | sort))
  if [ -n "$to_remove" ]; then
    echo "$to_remove" | tr '\n' '\0' | xargs -0 env GIT_INDEX_FILE="$TMPINDEX" git update-index --force-remove
  fi
  GIT_INDEX_FILE="$TMPINDEX" git write-tree
}

# Find where to start replaying
if git rev-parse --verify "$REF" >/dev/null 2>&1; then
  PREV_COMMIT=$(git rev-parse "$REF")

  # Fast path: use stored main-commit ref if available
  LAST_SYNCED=""
  if git rev-parse --verify "$MAIN_REF" >/dev/null 2>&1; then
    CANDIDATE=$(git rev-parse "$MAIN_REF")
    # Verify it's still an ancestor of main
    if git merge-base --is-ancestor "$CANDIDATE" "$MAIN" 2>/dev/null; then
      LAST_SYNCED="$CANDIDATE"
    fi
  fi

  # Slow fallback: tree-match (only needed for first run after this upgrade)
  if [ -z "$LAST_SYNCED" ]; then
    PREV_TREE=$(git rev-parse "${PREV_COMMIT}^{tree}")
    for sha in $(git rev-list "$MAIN" | head -50); do
      candidate_tree=$(filter_tree "$sha")
      if [ "$candidate_tree" = "$PREV_TREE" ]; then
        LAST_SYNCED="$sha"
        break
      fi
    done
  fi

  if [ -z "$LAST_SYNCED" ]; then
    # Fallback: can't find matching commit, sync from tip only
    echo "⚠ Could not find last synced commit, syncing tip only"
    COMMITS=$(git rev-parse "$MAIN")
  else
    COMMITS=$(git rev-list --reverse "${LAST_SYNCED}..${MAIN}")
  fi
else
  # First sync — replay all commits
  PREV_COMMIT=""
  COMMITS=$(git rev-list --reverse "$MAIN")
fi

if [ -z "$COMMITS" ]; then
  echo "✓ SourceHut already up to date"
  exit 0
fi

COMMIT_COUNT=$(echo "$COMMITS" | wc -l | tr -d ' ')
echo "→ Replaying $COMMIT_COUNT commit(s) to SourceHut..."

PARENT_ARG=""
if [ -n "$PREV_COMMIT" ]; then
  PARENT_ARG="-p $PREV_COMMIT"
fi

SYNCED=0
for sha in $COMMITS; do
  TREE=$(filter_tree "$sha")

  # Skip if tree unchanged from parent (commit only touched excluded files)
  if [ -n "$PARENT_ARG" ]; then
    PARENT_TREE=$(git rev-parse "${PREV_COMMIT}^{tree}" 2>/dev/null || echo "")
    if [ "$TREE" = "$PARENT_TREE" ]; then
      continue
    fi
  fi

  # Preserve original commit message, author, and date
  AUTHOR_NAME=$(git log -1 --format='%an' "$sha")
  AUTHOR_EMAIL=$(git log -1 --format='%ae' "$sha")
  AUTHOR_DATE=$(git log -1 --format='%aI' "$sha")
  COMMIT_MSG=$(git log -1 --format='%B' "$sha")

  NEW_COMMIT=$(
    GIT_AUTHOR_NAME="$AUTHOR_NAME" \
    GIT_AUTHOR_EMAIL="$AUTHOR_EMAIL" \
    GIT_AUTHOR_DATE="$AUTHOR_DATE" \
    GIT_COMMITTER_NAME="$AUTHOR_NAME" \
    GIT_COMMITTER_EMAIL="$AUTHOR_EMAIL" \
    GIT_COMMITTER_DATE="$AUTHOR_DATE" \
    git commit-tree "$TREE" $PARENT_ARG -m "$COMMIT_MSG"
  )

  PARENT_ARG="-p $NEW_COMMIT"
  PREV_COMMIT="$NEW_COMMIT"
  SYNCED=$((SYNCED + 1))

  SHORT=$(git rev-parse --short "$sha")
  SUBJ=$(git log -1 --format='%s' "$sha")
  echo "  [$SYNCED/$COMMIT_COUNT] $SHORT $SUBJ"
done

if [ "$SYNCED" -eq 0 ]; then
  echo "✓ SourceHut already up to date (no included files changed)"
  exit 0
fi

# Update local refs: sync ref + main-commit tracker
git update-ref "$REF" "$PREV_COMMIT"
git update-ref "$MAIN_REF" "$(git rev-parse "$MAIN")"

# Push to SourceHut
echo "→ Pushing to SourceHut..."
if git push "$REMOTE" "${REF}:refs/heads/main" 2>&1; then
  echo "✅ SourceHut synced ($SYNCED commits)"
else
  echo "✗ Push failed — check SSH key at https://meta.sr.ht/keys"
  exit 1
fi
