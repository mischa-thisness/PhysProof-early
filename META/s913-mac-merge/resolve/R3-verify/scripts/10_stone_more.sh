#!/usr/bin/env bash
REPO=/home/mischa/projects/PhysProof
WT=/home/mischa/projects/.physproof-merge-s913
F=PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean
echo "== StonesBijectionNontrivialProperty def text hash per revision"
for ref in 93871365e b17079352 3af4a3c40 39e63df19; do
  git -C $REPO show $ref:$F | awk '/^def StonesBijectionNontrivialProperty/{p=1} p{print} p&&/^$/{exit}' | sha1sum | sed "s/-/$ref/"
done
awk '/^def StonesBijectionNontrivialProperty/{p=1} p{print} p&&/^$/{exit}' $WT/$F | sha1sum | sed "s/-/WORKTREE/"
awk '/^def StonesBijectionNontrivialProperty/{p=1} p{print} p&&/^$/{exit}' $WT/$F
echo "== in b17079352: section and decl presence"
git -C $REPO show b17079352:$F | grep -n -E '^section StonePortB|^end StonePortB|^noncomputable def stoneGroupB|^theorem generator_stoneGroupB |^noncomputable def stonesEquivB|^namespace BorelPVM|^end BorelPVM' | awk -F: '$1>2900'
echo "== in b17079352^: any StonePortB?"
git -C $REPO show b17079352^:$F | grep -c -E 'StonePortB|stonesEquivB'
echo "== in 3af4a3c40 / 68b72f3cb: Mac decls"
git -C $REPO show 68b72f3cb:$F | grep -n -E 'eq_of_generator_eq|generator_injective' | head -5
git -C $REPO show 3af4a3c40:$F | grep -n -E '^theorem stones_theorem_forward_nativeBorel|^noncomputable def unitaryGroup|^noncomputable def expOp|theorem generator_injective|theorem eq_of_generator_eq' | head
echo "== worktree lines 4320-4448"
sed -n '4320,4448p' $WT/$F
