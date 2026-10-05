#!/usr/bin/env bash
MAIN=/home/mischa/projects/PhysProof
WT=/home/mischa/projects/.physproof-merge-s913
S2=$WT/META/s913-mac-merge/understand/S2/backup
echo "== main checkout untracked art (read-only)"
for f in JOURNAL/session-913.svg JOURNAL/session-913.mobile.svg; do
  echo "$f bytes=$(stat -c%s $MAIN/$f) mtime=$(stat -c%y $MAIN/$f) sha256=$(sha256sum $MAIN/$f | cut -d' ' -f1) blob=$(git hash-object --no-filters $MAIN/$f)"
  echo "   tracked-in-main? $(git -C $MAIN ls-files -- $f | wc -l)  status: $(git -C $MAIN status --porcelain -- $f)"
done
echo "== S2 backups"
ls -la $S2 2>&1 | head; sha256sum $S2/session-913.svg $S2/session-913.mobile.svg 2>&1
echo "== THEIRS2 blobs of same names"
git -C $MAIN rev-parse 39e63df19:JOURNAL/session-913.svg 39e63df19:JOURNAL/session-913.mobile.svg
echo "== 917 targets exist anywhere?"
ls -la $MAIN/JOURNAL/session-917* 2>&1 | head -3
git -C $MAIN ls-tree -r --name-only 39e63df19 -- JOURNAL | grep -c 'session-917'
git -C $MAIN ls-tree -r --name-only d9a7e1e9b -- JOURNAL | grep -c 'session-917'
echo "== '913' inside the local art"
grep -n '913' $MAIN/JOURNAL/session-913.svg | cut -c1-240
grep -n '913' $MAIN/JOURNAL/session-913.mobile.svg | cut -c1-240
echo "== main .session-number: $(cat $MAIN/.session-number) ; worktree: $(cat $WT/.session-number)"
echo "== is JOURNAL/session-913.svg ignored in main? "; git -C $MAIN check-ignore -v JOURNAL/session-913.svg JOURNAL/session-917.svg; echo "check-ignore rc=$?"
echo "== other untracked main files that collide with paths tracked at THEIRS2 or CODEX (would also block landing)"
git -C $MAIN status --porcelain --untracked-files=all | grep '^??' | cut -c4- > /tmp/claude-1000/-home-mischa-projects-PhysProof/56d83e35-9b1e-40dd-9338-9d018650731e/scratchpad/R3-verify/untracked.txt
wc -l < /tmp/claude-1000/-home-mischa-projects-PhysProof/56d83e35-9b1e-40dd-9338-9d018650731e/scratchpad/R3-verify/untracked.txt
( git -C $MAIN ls-tree -r --name-only 39e63df19; git -C $MAIN ls-tree -r --name-only d9a7e1e9b ) | sort -u > /tmp/claude-1000/-home-mischa-projects-PhysProof/56d83e35-9b1e-40dd-9338-9d018650731e/scratchpad/R3-verify/tracked-theirs.txt
comm -12 <(sort /tmp/claude-1000/-home-mischa-projects-PhysProof/56d83e35-9b1e-40dd-9338-9d018650731e/scratchpad/R3-verify/untracked.txt) /tmp/claude-1000/-home-mischa-projects-PhysProof/56d83e35-9b1e-40dd-9338-9d018650731e/scratchpad/R3-verify/tracked-theirs.txt
echo "(end collisions)"
