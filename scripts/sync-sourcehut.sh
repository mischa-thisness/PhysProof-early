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

echo "Pushing to SourceHut..."
OUTPUT=$(git push --force "$REMOTE" main:main 2>&1) && RC=0 || RC=$?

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
