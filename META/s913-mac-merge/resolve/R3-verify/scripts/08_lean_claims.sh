#!/usr/bin/env bash
REPO=/home/mischa/projects/PhysProof
WT=/home/mischa/projects/.physproof-merge-s913
F=PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean
echo "== worktree file == index blob?"; echo "wt $(git -C $WT hash-object --no-filters $WT/$F) index $(git -C $WT ls-files -s -- $F)"
echo "== section/namespace structure lines"
grep -n -E '^(section|end|namespace|noncomputable section|open) ' $WT/$F | awk -F: '$1>2900' | cut -c1-160
echo "== key declarations"
grep -n -E 'stones_theorem_bijection_nontrivial_axiom|stonesEquivB|stoneGroupB|generator_stoneGroupB|expOp_eq_stoneOpB|unitaryGroup_eq_stoneGroupB|StonePortB|StoneNativeBorelMac' $WT/$F | cut -c1-220
