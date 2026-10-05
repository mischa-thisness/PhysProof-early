#!/usr/bin/env bash
REPO=/home/mischa/projects/PhysProof
WT=/home/mischa/projects/.physproof-merge-s913
for f in scripts/_session_continuity.py scripts/session-record.py scripts/build-session-continuity.py scripts/emit.sh tests/test-emission-identity.py docs/SESSION-CONTINUITY.md .session-continuity.json .session-number; do
  a=$(git -C $REPO rev-parse 39e63df19:$f 2>/dev/null); b=$(git -C $WT hash-object --no-filters $WT/$f 2>/dev/null); c=$(git -C $WT ls-files -s -- $f | awk '{print $2" stage"$3}' | tr '\n' ' ')
  [ "$a" = "$b" ] && s=IDENTICAL || s=DIFFERENT
  echo "$s $f theirs2=$a worktree=$b index=[$c]"
done
echo "== long lines >400 chars in _session_continuity.py"
git -C $REPO show 39e63df19:scripts/_session_continuity.py | awk 'length>400{print NR": "length}'
echo "== imports / subprocess / network tokens in the three scripts (worktree copies)"
grep -n -E 'import |subprocess|socket|urllib|http|requests|curl|emit|os\.system|Popen|open\(|write|unlink|replace|rename|link\(|mkdir|chmod' $WT/scripts/_session_continuity.py $WT/scripts/session-record.py $WT/scripts/build-session-continuity.py | cut -c1-260
