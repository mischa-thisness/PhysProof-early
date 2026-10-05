#!/usr/bin/env bash
# For every path under JOURNAL/ that differs between BASE and THEIRS2 (the Mac line's journal-side delta),
# plus JOURNAL/TEMPLATE.md, compare THEIRS2 blob vs worktree file (hash-object --no-filters) vs index entry.
REPO=/home/mischa/projects/PhysProof
WT=/home/mischa/projects/.physproof-merge-s913
n=0; same=0; diff=0
echo -e "status\tpath\ttheirs2\tworktree\tindex"
while IFS=$'\t' read -r st path; do
  [ -z "$path" ] && continue
  a=$(git -C $REPO rev-parse 39e63df19:"$path" 2>/dev/null || echo ABSENT_AT_THEIRS2)
  if [ -f "$WT/$path" ]; then b=$(git -C $WT hash-object --no-filters "$WT/$path"); else b=ABSENT_IN_WORKTREE; fi
  c=$(git -C $WT ls-files -s -- "$path" | awk '{print $2":"$3}' | tr '\n' ',')
  n=$((n+1))
  if [ "$a" = "$b" ] && [ "$c" = "$a:0," ]; then same=$((same+1)); s=IDENTICAL; else diff=$((diff+1)); s=DIFFERENT; fi
  echo -e "$s\t$st $path\t$a\t$b\t$c"
done < <(git -C $REPO diff --name-status 93871365e 39e63df19 -- JOURNAL/ ; echo -e "X\tJOURNAL/TEMPLATE.md")
echo "TOTAL $n IDENTICAL $same DIFFERENT $diff"
echo "== files in worktree JOURNAL/continuity + JOURNAL/events not at THEIRS2"
comm -13 <(git -C $REPO ls-tree -r --name-only 39e63df19 -- JOURNAL/continuity JOURNAL/events | sort) <(cd $WT && find JOURNAL/continuity JOURNAL/events -type f | sort)
echo "== files at THEIRS2 missing from worktree"
comm -23 <(git -C $REPO ls-tree -r --name-only 39e63df19 -- JOURNAL/continuity JOURNAL/events | sort) <(cd $WT && find JOURNAL/continuity JOURNAL/events -type f | sort)
echo "== JOURNAL paths changed on CODEX branch vs its base b5dbc9c23"
git -C $REPO diff --name-status b5dbc9c23 d9a7e1e9b -- JOURNAL/
echo "== JOURNAL paths changed on local line BASE..OURS"
git -C $REPO diff --name-status 93871365e fa82c1040 -- JOURNAL/
echo "== worktree status under JOURNAL (anything unmerged or unexpectedly modified?)"
git -C $WT status --porcelain -- JOURNAL | grep -v '^A  ' 
