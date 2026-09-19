#!/bin/bash
# Sync PhysProof repo to SourceHut mirror (full repo)
# Secrets (.env) and private chats (.claude/) are gitignored — never committed.
#
# Output contract (prop-2026-08-12-004/-005, s905). Every failure the script
# detects exits 1 and its LAST line is `SRHT_FAIL: <cause>`:
# remote-not-configured, rewind-guard-refused, push rc=N: <first diagnostic
# line>, verify-unreachable, mirror-mismatch. (An unexpected `set -e` crash
# exits untagged; readers fall back to the last line.) Success exits 0 and
# prints exactly one final line,
# `SourceHut synced (verified <sha9>)` or `SourceHut already up to date
# (verified <sha9>)`, only after `git ls-remote` shows the mirror's
# refs/heads/main equal to the commit pushed. Print nothing after that line:
# superend-session.sh reads it through `tee | grep -q` under pipefail, and a
# later line would SIGPIPE tee and turn a real success into a failure.
# Tested by tests/sourcehut-sync-selftest.sh.
set -euo pipefail

REMOTE="sourcehut"

if ! git remote get-url "$REMOTE" >/dev/null 2>&1; then
  echo "Remote '$REMOTE' not configured. Add it with:"
  echo "  git remote add sourcehut git@git.sr.ht:~thisness-us/PhysProof-alpha"
  echo "SRHT_FAIL: remote-not-configured"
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
if ! git fetch "$REMOTE" main >/dev/null 2>&1; then
  echo "  note: fetch from $REMOTE failed; the rewind guard uses the cached $REMOTE/main, if any"
fi
if git rev-parse --verify "refs/remotes/$REMOTE/main" >/dev/null 2>&1; then
  if ! git merge-base --is-ancestor "refs/remotes/$REMOTE/main" main; then
    echo "REFUSING sync: $REMOTE/main is not an ancestor of local main — push would rewind the mirror."
    echo "If the rewind is intentional, re-run with FORCE_MIRROR=1."
    if [ "${FORCE_MIRROR:-0}" != "1" ]; then
      echo "SRHT_FAIL: rewind-guard-refused ($REMOTE/main not ancestor of main)"
      exit 1
    fi
  fi
fi

# Pin the commit once, before the push, and push and verify that same sha: a
# commit landing on main mid-sync must not read as a mirror mismatch.
LOCAL_SHA=$(git rev-parse --verify main)
echo "Pushing to SourceHut..."
OUTPUT=$(git push --force-with-lease "$REMOTE" "$LOCAL_SHA:refs/heads/main" 2>&1) && RC=0 || RC=$?

if [ $RC -ne 0 ]; then
  echo "$OUTPUT"
  # First diagnostic line. `! [` covers a rejected push (e.g. a stale-info
  # lease), which git prints before its generic "error: failed to push".
  CAUSE=$(grep -m1 -E '! \[|fatal:|error:|Permission denied|Could not resolve' <<< "$OUTPUT" || true)
  CAUSE=$(sed -E 's/^[[:space:]]+//; s/[[:space:]]+/ /g' <<< "$CAUSE")
  echo "  hint: SSH keys at https://meta.sr.ht/keys"
  echo "SRHT_FAIL: push rc=$RC: ${CAUSE:-no diagnostic line}"
  exit 1
fi

# Verify on BOTH success branches (pushed and up-to-date); the push's own
# report is not evidence about the mirror. ls-remote patterns are SUFFIX
# matches, even `refs/heads/main` (docs/GOTCHAS.md, PhysProof-Specific, the `git ls-remote` item), so
# the exact refname is filtered here. An empty or multi-line result mismatches.
if ! LS=$(git ls-remote "$REMOTE" refs/heads/main 2>&1); then
  echo "$LS"
  echo "SRHT_FAIL: verify-unreachable"
  exit 1
fi
REMOTE_SHA=$(awk '$2=="refs/heads/main"{print $1}' <<< "$LS")
if [ "$REMOTE_SHA" != "$LOCAL_SHA" ]; then
  echo "SRHT_FAIL: mirror-mismatch remote=${REMOTE_SHA:-none} local=${LOCAL_SHA:0:9}"
  exit 1
fi

if grep -q "Everything up-to-date" <<< "$OUTPUT"; then
  echo "SourceHut already up to date (verified ${LOCAL_SHA:0:9})"
else
  echo "SourceHut synced (verified ${LOCAL_SHA:0:9})"
fi
