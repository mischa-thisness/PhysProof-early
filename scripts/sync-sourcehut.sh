#!/bin/bash
# Sync PhysProof repo to SourceHut mirror (full repo)
# Secrets (.env) and private chats (.claude/) are gitignored — never committed.
set -euo pipefail

REMOTE="sourcehut"

if ! git remote get-url "$REMOTE" >/dev/null 2>&1; then
  echo "Remote '$REMOTE' not configured. Add it with:"
  echo "  git remote add sourcehut git@git.sr.ht:~thisness-us/PhysProof-alpha"
  exit 1
fi

# Clean up old filtered-sync tracking refs (no longer needed)
for ref in refs/sourcehut-sync refs/sourcehut-main; do
  if git rev-parse --verify "$ref" >/dev/null 2>&1; then
    git update-ref -d "$ref"
    echo "  Cleaned up old ref: $ref"
  fi
done

# Rewind guard (audit 2026-06-10): an unconditional --force from a stale
# clone silently rewinds the public mirror. Refuse any push that would
# move sourcehut/main to a non-descendant, unless FORCE_MIRROR=1.
git fetch "$REMOTE" main >/dev/null 2>&1 || true
if git rev-parse --verify "refs/remotes/$REMOTE/main" >/dev/null 2>&1; then
  if ! git merge-base --is-ancestor "refs/remotes/$REMOTE/main" main; then
    echo "REFUSING sync: $REMOTE/main is not an ancestor of local main — push would rewind the mirror."
    echo "If the rewind is intentional, re-run with FORCE_MIRROR=1."
    if [ "${FORCE_MIRROR:-0}" != "1" ]; then
      exit 1
    fi
  fi
fi

echo "Pushing to SourceHut..."
OUTPUT=$(git push --force-with-lease "$REMOTE" main:main 2>&1) && RC=0 || RC=$?

if [ $RC -eq 0 ]; then
  if echo "$OUTPUT" | grep -q "Everything up-to-date"; then
    echo "SourceHut already up to date"
  else
    echo "SourceHut synced"
  fi
else
  echo "$OUTPUT"
  echo "Push failed — check SSH key at https://meta.sr.ht/keys"
  exit 1
fi
