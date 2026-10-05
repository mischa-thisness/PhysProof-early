#!/bin/bash
# usage: precedent.sh MERGE ; prints side taken per non-code file touched on either side
R=/home/mischa/projects/PhysProof
M=$1
B=$(git -C $R merge-base $M^1 $M^2)
{ git -C $R diff --name-only $B $M^2; git -C $R diff --name-only $B $M^1; git -C $R diff --name-only $M^1 $M; } | sort -u | grep -vE '^(PhysProof/|JOURNAL/|scripts/|dashboard/|tests/|docs/|META/|Papers/|memory/|\.claude/)' | grep -v '\.lean$' | while read f; do
 m=$(git -C $R rev-parse -q --verify $M:"$f" 2>/dev/null || echo ABSENT)
 p1=$(git -C $R rev-parse -q --verify $M^1:"$f" 2>/dev/null || echo ABSENT)
 p2=$(git -C $R rev-parse -q --verify $M^2:"$f" 2>/dev/null || echo ABSENT)
 b=$(git -C $R rev-parse -q --verify $B:"$f" 2>/dev/null || echo ABSENT)
 c1=$([ "$p1" = "$b" ] && echo same || echo chg); c2=$([ "$p2" = "$b" ] && echo same || echo chg)
 if [ "$m" = "$p1" ] && [ "$m" = "$p2" ]; then s=BOTH-EQUAL; elif [ "$m" = "$p1" ]; then s=MAIN; elif [ "$m" = "$p2" ]; then s=MAC; else s=NEITHER; fi
 echo -e "$f\t$s\tmain:$c1\tmac:$c2"
done
