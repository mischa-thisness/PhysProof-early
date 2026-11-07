# Commutation clustering probe: checkpoints
Started 2026-11-04. Copy of evidence/rate/L3_Rate.lean compiled here to an olean for import.

## M1 (compiled): Target 1
Commutation.lean: `HasCommutationClustering` (lab-frame, |t| < r, global algebra) and
`hasCollarMassGap_of_hasCommutationClustering`, same Δ and C, for every HKTheory. Lab-frame suffices.
Frame handled by pullback with g⁻¹: only action_compatible, vacuum_invariant, star-hom contractivity.
Standard axioms only.

## M2 (compiled): Target 2 and stretch 5
Commutation.lean: `hasCommutationClustering_iff`: (theory m hm) has the predicate iff 0 < Δ ≤ 2πm.
Route: commute_swap (group law of the free action) + boundary_match_of_commute + analyticOnNhd_glue +
collar_decay. Only the local_boundary_match link changed. C = 1.
`covariance_le_published`: exp(-2πm r) sqrt(‖a*Ω‖‖bΩ‖‖aΩ‖‖b*Ω‖), constant 1, published form.
Trick: F(z) conj(F(conj z)) has the single constant M₊M₋ at rate 2μ, so collar_decay applies as a
black box and gives the square of the bound. No Jensen.

## M3 (compiled): frames and controls (Relations.lean)
`lab_of_directional` (all hk), `directional_of_lab` (needs group law, which HKTheory lacks; free net has
it), `directional_iff` on the free net. Controls: `onePoint_hasCommutationClustering` (expected),
`twoConst_not_clustering` (fails every Δ), `free_not_clustering_above`, `premise_fires_every_radius`
(actual net, nonzero covariance at every r).
CommFrames.lean is a copy of evidence/rate/L3_Frames.lean's frameTime_surjective.

## M4 (compiled): two-way separation (Separation.lean)
`hasMassGap_not_imp_clustering`: scalarHK, scalar local algebras, Two global, hasMassGap at every Δ>0, no
clustering at any Δ. `complete_not_imp_clustering` likewise. `old_transfer_model_fails_new`: model of the
old axiom's statement in which the new form fails.
`completion hk`: same global/action/state, A^c(O) = A(O''). Clustering is unchanged by Iff.rfl.
`completion_not_hasMassGap`: UNCONDITIONAL, no density: repo's separatedBox_subset_causalCompletion_tube
seats the nonzero witness in the tube's completed algebra.
`clustering_hasMassGap_independent`: both directions fail, kernel-checked. So retargeting to the
commutation form CHANGES the axiom base; it is not a weakening.

## M5 (compiled): nondegenerate counterexample (WhiteNoise.lean)
`noiseHK`: independent fair coins at the points of Minkowski space, Poincare shifts the index. A(O) = norm
closure of observables measurable in the coordinates of a bounded subset of O. True group action
(`noise_hasGroupLaw`), invariant product state, `quasilocal`, nonscalar bounded-region element
(`coin_nonscalar`). `noise_hasMassGap` (every Δ>0, C=1, left side exactly 0). `noise_not_clustering`
(every Δ), and `noise_local_pair_fails` for a bounded-region pair. So hasMassGap ⇏ clustering is not an
artefact of nonlocal elements in the global algebra. What is missing is the spectrum condition.

## M6 (compiled): the group law is needed for lab => all directions (FrameToy.lean)
`toyHK`: two-level system, vacuum e₀, gap, scalar local algebras, action a function of g with no group law.
`toy_clustering` (lab form, every Δ>0), `toy_not_directional` (every Δ), `lab_not_imp_directional`,
`toy_no_groupLaw`. The lab premise kills the one spectral coefficient via the (0,0) commutator entry.

## M7 (compiled): Headlines.lean
Closing corollaries and 60 axiom prints, all standard. Includes premise_fails_on_actual_net,
published_rate_sharp, collar_defs_agree, clustering_iff_collar_free, free_separation_of_density,
new_transfer_satisfiable, noise_model_violates_new.

## M8 (compiled): clean rebuild via build.sh
All files rebuilt from no local oleans, against main HEAD 1931d7e32 oleans. 62 headline prints, standard
axioms only. `twoConst_not_collar` closes the review record's "not compiled" cell for the collar on the
two-point net.
