#!/usr/bin/env bash
REPO=/home/mischa/projects/PhysProof
echo "== commits touching JOURNAL/session-912.md in 93871365e..39e63df19"
git -C $REPO log --date=iso-strict --format='%h %ad %cd %an | %s' 93871365e..39e63df19 -- JOURNAL/session-912.md
echo "== commits touching it in 39e63df19..d9a7e1e9b (and merge-base)"
git -C $REPO merge-base 39e63df19 d9a7e1e9b
git -C $REPO log --date=iso-strict --format='%h %ad %cd %an | %s' $(git -C $REPO merge-base 39e63df19 d9a7e1e9b)..d9a7e1e9b
echo "-- touching session-912.md:"
git -C $REPO log --date=iso-strict --format='%h %ad %an | %s' $(git -C $REPO merge-base 39e63df19 d9a7e1e9b)..d9a7e1e9b -- JOURNAL/session-912.md
echo "== commits touching it in 93871365e..fa82c1040 (local)"
git -C $REPO log --date=iso-strict --format='%h %ad %an | %s' 93871365e..fa82c1040 -- JOURNAL/session-912.md
echo "== all commits that touched the file ever (last 8)"
git -C $REPO log --all --date=iso-strict --format='%h %ad %an | %s' -- JOURNAL/session-912.md | head -20
