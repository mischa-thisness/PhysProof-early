# eq_zero_of_exp_moments worker checkpoint (2026-11-04)
Found the leaf ALREADY PROVED; source left untouched (sha256 25887b3d..., matches notes/sha256.txt).
Recompiled to scratch/recheck-expmoments/ (private), exit 0; olean byte-identical to build/.
#print axioms: [propext, Classical.choice, Quot.sound].
Controls in scratch/recheck-expmoments/: DensityExpMomentsControl.lean (statement pin, integral
strictly positive for h=1, leaf refutes hm for h=1, ball cannot be widened) exit 0;
DensityExpMomentsInstrument.lean (planted sorry shows sorryAx, widened mutant rejected) exit 1 as designed.
leanchecker results: see scratch/recheck-expmoments/leanchecker.log.
