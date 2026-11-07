# verify-commutation: independent skeptic checkpoint
Started 2026-11-04. Copied all .lean sources from the parent folder (no oleans).

## M1 (compiled): clean recompile, all 10 files
rebuild.sh: every file exit 0, 0 errors, 0 sorry warnings. Headlines.lean has 62 #print axioms; all 62 show exactly
[propext, Classical.choice, Quot.sound]. Total ~2.5 min. No `axiom`/`native_decide`/`unsafe`/`opaque`/macro in any file.

## M2: leanchecker replay
toolchain leanchecker on Commutation Relations Separation WhiteNoise FrameToy CommFrames Headlines: exit 0, 112 s, empty log.
(leanchecker --help dumped core, so a negative control for the checker is still wanted; not used as sole evidence.)

## M3 (compiled): full constant scan and identities
ScanAll.lean: 531 constants in the 10 local modules; no axiom declarations, no unsafe/partial, no constant with a
nonstandard axiom. Identity.lean: rfl checks tie (theory m hm).poincareAction/.vacuum/.net.globalAlgebra to action/vacuumState/
globalAlgebra of module FreeScalarVacuumAlgebraNet; timeElement t = ⟨Pi.single 0 t, 1⟩; HasGroupLaw (completion (theory m hm)).

## M4 (ran): twelve syntactic mutants, mutants/run.py, mutants/Mut*.out
All 12 fail to compile. Clean, load-bearing failures: half interval, sign flip, rate 4πm in the iff, no premise in the reflected
bound, no premise in analyticity, published rate 4πm, C/2 in Target 1, deterministic coin (integral_coin_sign leaves ⊢ False),
inverse shift, toy boost acts, disjointness dropped. MutG (swap direction) fails by heartbeat timeout, so it does not count.

## M5 (compiled): Controls.lean, 11 prints, standard axioms only
noPremise_fails (every Δ on theory m hm); published_without_premise_false; halfInterval_iff/exact (half-interval mutant has gap set
Δ ≤ πm, so it is FALSE at 2πm); signFlip_all and iff_false_for_signFlip (sign flip holds at every Δ>0, rate cap gone);
iff_false_at_four_pi; closed_iff_open (paper's closed interval = predicate's open interval, same C, every hk, no continuity);
noise_time_correlation, noise_not_continuous (noise net's time correlation jumps 1 to 0 at t=0: no continuity, no generator).

## M6 (compiled): Witness.lean, standard axioms only
noFieldWightman (FI = Empty, free scalar Poincare and spectral data, no locality axiom), noFieldWightman_hasMassGap,
hasGap_bounded, old_not_imp_new, new_not_imp_old. Closes the colleague's axiom-level open item at universe 0, with a degenerate witness.
Also found: freeScalarField_massGap_unconditional exists (ScalarMassGapConstruction.lean:56, 15048f103), so the colleague's
"only witness is conditional on two spectral hypotheses" is stale.

## M7 (ran): MutM, oleans dated, leanchecker second batch
MutM: restating completion_not_hasMassGap on (theory m hm) itself fails at the inclusion into causalCompletion box vs box, the
expected place. Controls.lean 12 prints, Witness.lean 9 prints, all standard. Headlines.out identical to the colleague's.

## M8 (ran): replay of the remaining modules
leanchecker on L3_Rate, Density, HasMassGapChain, Controls, Witness, one at a time: all exit 0. The same five in one invocation
segfaulted (exit 139) after 22 s, and --help also dumps core, so that crash is a tool fault with no verdict. Only negative control:
a nonexistent module exits 1. Sampled repo oleans are dated 2026-11-02; HEAD 1931d7e32 is dated 2026-11-04; match not verified.

## Verdict
confirmed-with-corrections. Lean results stand. Corrections are in notes, docstrings and one stale open item.
