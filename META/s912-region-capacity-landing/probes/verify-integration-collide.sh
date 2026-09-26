#!/usr/bin/env bash
cd /home/mischa/projects/PhysProof
W=.claude/worktrees/wf_397941d4-43f-1
NEW="DirichletBox.lean|DiagonalEnergy.lean|RegionCapacity.lean"
while read -r full; do s=${full##*.}
 hits=$(grep -rnE "^\s*(@\[[^]]*\]\s*)?(private |protected |noncomputable |nonrec )*(theorem|lemma|def|abbrev|structure|class|instance|inductive|axiom|opaque)\s+([^ ]*\.)?${s}(\s|$|:)" --include='*.lean' $W/PhysProof $W/PhysProof.lean 2>/dev/null | grep -vE "$NEW" | grep -v "DiagonalEntropy.lean.*casBroadcastH_(arakiLieb|cap|ne|minSufficientFraction|redundancy)")
 if [ -n "$hits" ]; then echo "### $full"; echo "$hits" | sed "s|$W/||" | cut -c1-220; fi
done < META/s912-region-capacity-landing/probes/verify-integration-newnames.txt
