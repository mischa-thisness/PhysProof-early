#!/usr/bin/env python3
"""Build and validate META/glossary-module-review-2026-11-15/qft-hk.json.

Glossary module review, shard qft-hk: the 27 HKClustering modules, 7 new
QFT/Axioms modules and 4 new QFT/Constructive modules flagged as
`new-module-review` by scripts/check-glossary-coverage.py at base b5e30e24c,
plus the `unmapped-domain` record for PhysProof/Physics/QFT/HKClustering.

The record follows the schema of
META/glossary-resume-2026-10-11/module-coverage-review.json (new_modules[] with
path, sha256, required_concepts, coverage_rationale). It is data for the
integrator: nothing here edits dashboard JSON.

Usage (read-only apart from the --out file):
    python3 build-qft-hk.py --repo <checkout> --coverage <check-glossary-coverage --json output> --out <path>

Checks, each fatal:
  * every sha256 is the blob at the base revision (git show BASE:path | sha256);
  * every required concept and domain term is an existing glossary entry id at BASE;
  * no proposed missing-concept slug collides with an existing id;
  * cluster-expansion is mapped by no record in this shard (risk note: exponential
    clustering of correlations is a different concept from the polymer cluster expansion);
  * the shard is exactly the coverage checker's new-module-review set under the three
    directories, and the domain record answers an `unmapped-domain` finding.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import subprocess
import sys
from datetime import datetime, timezone

BASE = "b5e30e24cb742c50eb70d94afa2e16f18c66271c"
TASK = "claude-glossary-review-qft-hk-2026-11-15"
AUTHOR = "Claude Code worker (Opus 5.5)"
SHARD_DIRS = ("PhysProof/Physics/QFT/HKClustering/", "PhysProof/Physics/QFT/Axioms/",
              "PhysProof/Physics/QFT/Constructive/")
HK = "PhysProof/Physics/QFT/HKClustering/"
AX = "PhysProof/Physics/QFT/Axioms/"
CO = "PhysProof/Physics/QFT/Constructive/"

# (path, required_concepts, coverage_rationale). Rationales are written from each
# module's header and main statements at BASE; they name hypotheses and scope limits.
MODULES: list[tuple[str, list[str], str]] = [
    (HK + "CollarRate.lean",
     ["haag-kastler", "correlation", "free-field", "fock-space", "sesquilinear-form",
      "analytic-continuation", "causal-structure", "mass-gap"],
     "Defines the collar clustering predicate HasCollarClustering on HKTheory: the truncated vacuum "
     "correlation of a and b is at most C‖a‖‖b‖e^{-Δr} whenever the time translates of b's region along "
     "the frame's time axis stay in the causal complement of a's region for |t| < r. On the actual free "
     "massive scalar net it proves the exact rate set 0 < Δ ≤ 2πm (hasCollarClustering_iff) by an "
     "analytic-continuation argument on the mass-shell density of a one-particle overlap, and from it the "
     "rate cap Δ ≤ 2πm on the stored hasMassGap and hasCausallyCompleteMassGap predicates. One model; 2πm "
     "is the one-particle threshold in the repo's Fourier convention. The module header still says the "
     "collar gap is false above 6πm; the body sharpens this to 2πm. A clustering rate, not a spectrum."),
    (HK + "Commutation.lean",
     ["haag-kastler", "correlation", "analytic-continuation", "free-field", "causal-structure", "mass-gap"],
     "Defines HasCommutationClustering, the literal premise of Fredenhagen's 1985 theorem moved to "
     "HKTheory: a uniform C such that whenever the time translates of a commute with b for |t| < r, the "
     "truncated vacuum correlation is at most C‖a‖‖b‖e^{-Δr}. No region appears and a, b range over the "
     "global algebra. Proves that a lab collar forces the commutation premise for any theory (so the "
     "commutation form implies the collar form at the same Δ and C), the exact rate set 0 < Δ ≤ 2πm on the "
     "actual free net, and the published prefactor with geometric-mean vacuum legs there. The free-net "
     "results use its true group action; for a bare HKTheory nothing spectral follows."),
    (HK + "FrameToy.lean",
     ["haag-kastler", "correlation", "special-relativity"],
     "Counter-model: a two-level matrix toy whose cover elements act by a phase only along pure time "
     "translations, which HKTheory allows because it states no group law. The lab-frame commutation form "
     "holds at every positive rate, the all-directions form fails along a boost, so the lab form does not "
     "imply the all-directions form without the group law (lab_not_imp_directional). A logical separation "
     "on a toy record that is not a quantum field theory."),
    (HK + "Frames.lean",
     ["special-relativity", "causal-structure"],
     "Kinematic lemma: through a positive Hermitian matrix square root, frames of the SL(2,ℂ) cover reach "
     "every future-directed unit timelike vector (frameTime_surjective), and every frame time is future "
     "directed. Lorentz-group geometry used to state clustering along arbitrary timelike directions; no "
     "field-theory content."),
    (HK + "Fredenhagen.lean",
     ["pvm", "spectral-theorem", "self-adjoint-operator", "one-parameter-unitary-group", "functional-calculus",
      "orthogonal-projection", "analytic-continuation", "correlation", "vacuum-state", "mass-gap"],
     "Fredenhagen's 1985 cluster theorem (Commun. Math. Phys. 97, 461-463) in abstract Hilbert-space form, "
     "with no net and no regions: for a Borel PVM with no spectrum off {0} ∪ [m, ∞), m > 0, a unit vector Ω "
     "whose zero spectral projection is exactly the projection onto its line (nondegeneracy), and bounded "
     "A, B with [e^{itH}Ae^{-itH}, B] = 0 for |t| ≤ τ, it proves |⟨Ω,ABΩ⟩ − ⟨Ω,AΩ⟩⟨Ω,BΩ⟩| ≤ "
     "e^{-mτ}(‖A*Ω‖‖BΩ‖‖AΩ‖‖B*Ω‖)^{1/2}, with open-interval, centred and self-adjoint-operator forms. The "
     "gap, nondegeneracy and commutation are hypotheses; nothing about spacelike distance follows here."),
    (HK + "FredenhagenBounded.lean",
     ["bounded-unbounded-operator", "pvm", "analytic-continuation", "correlation"],
     "Control: when the energy is bounded the Fredenhagen premises force zero covariance "
     "(bounded_generator_forces_zero), because both matrix elements extend to entire functions of complex "
     "time and matching on an interval becomes matching for all times. So no finite-dimensional or "
     "bounded-generator model can serve as a non-vacuity witness with nonzero covariance. A limit on "
     "witnesses, not a physical claim."),
    (HK + "FredenhagenControls.lean",
     ["mutation-testing", "pvm", "correlation", "vacuum-state"],
     "Controls for the abstract theorem on ℂ²: each spectral clause fires and fails on a concrete model; "
     "dropping commutation or nondegeneracy makes the conclusion false while the other premises hold; and "
     "on ℂ² the premises force zero covariance (twoLevel_premises_force_zero), which is why the "
     "nonzero-covariance non-vacuity control is placed on the free net. Toy models used as positive and "
     "negative controls, not physical theories."),
    (HK + "FredenhagenCore.lean",
     ["analytic-continuation"],
     "Complex-analysis core of the theorem: a function analytic on the plane cut along (−∞,−r] ∪ [r,∞), "
     "bounded by C₊e^{−μ Im z} above and C₋e^{μ Im z} below the real axis, satisfies ‖F(0)‖ ≤ "
     "e^{−μr}√(C₊C₋). Proved with the strip map z = i r tan s and Hadamard's three-lines theorem instead of "
     "Fredenhagen's disc map and Jensen's formula; controls show the exponent is attained and analyticity "
     "is load-bearing. Pure complex analysis; the glossary has no three-lines entry (listed as missing)."),
    (HK + "FredenhagenFinal.lean",
     ["free-field", "functional-calculus", "mass-gap", "vacuum-state", "correlation"],
     "Summary module: the free Hamiltonian ∫λ dE of the public time translations meets Fredenhagen's own "
     "wording (spectrum in {0} ∪ [2πm, ∞), vacuum the unique normalized zero eigenvector), the "
     "closed-interval theorem has instances with nonzero covariance at every τ > 0, and the geometric-mean "
     "prefactor sharpens the repo's older maximum-of-legs bound (collar_decay). Free massive scalar only; "
     "2πm is the threshold in the repo's Fourier convention."),
    (HK + "FredenhagenFreeNet.lean",
     ["free-field", "pvm", "mass-gap", "vacuum-state", "correlation", "causal-structure", "haag-kastler"],
     "On the actual free massive scalar net: the energy marginal of the momentum PVM satisfies Fredenhagen's "
     "spectral hypotheses at mass 2πm, with nondegeneracy from zero_energy_eq_rankOne; a coordinate-time "
     "collar gives the commutation premise; and for every radius r there are actual local observables "
     "meeting every premise with nonzero covariance (free_net_nonvacuous), so the bound is a genuine "
     "inequality 0 < ‖cov‖ ≤ e^{−2πmr}√(...). One model, lab-frame time collars."),
    (HK + "FredenhagenNet.lean",
     ["haag-kastler", "pvm", "vacuum-state", "mass-gap", "correlation", "free-field"],
     "HKTheory.spectralCondition states only time invariance and the record has no Hilbert space, so the "
     "abstract theorem cannot be applied to a bare HKTheory. Defines GappedRepresentation (a representation "
     "of the global algebra, a vector giving hk.vacuum, a gapped nondegenerate PVM whose group implements "
     "time translation) and proves Fredenhagen's lab-frame bound for any net that has one. The free net has "
     "one at 2πm; the commutative two-point net has none at any mass. The representation is a hypothesis; "
     "no net is constructed."),
    (HK + "FredenhagenOperator.lean",
     ["self-adjoint-operator", "spectral-theorem", "pvm", "operator-spectrum", "eigenvalue-eigenvector",
      "stones-theorem"],
     "Shows the PVM predicate GappedVacuum is exactly Fredenhagen's operator wording for a self-adjoint T "
     "with its Borel spectral measure: real spectrum in {0} ∪ [m, ∞), Ω the unique normalized zero "
     "eigenvector, E{0} the kernel projection; the group is e^{itT} by the repo's Stone theorem. Then "
     "restates the theorem verbatim (fredenhagen_1985_verbatim). A translation between hypothesis "
     "languages that adds no hypothesis."),
    (HK + "FredenhagenSharp.lean",
     ["free-field", "mass-gap", "pvm", "correlation", "mutation-testing"],
     "Shows the spectral-support clause is load-bearing: above 2πm the conclusion fails for an actual free "
     "local pair while every other premise holds on the same PVM and vector. Read backwards, Fredenhagen's "
     "premise on the free energy PVM holds exactly for 0 < M ≤ 2πm (free_gappedVacuum_iff), so on this one "
     "model the clustering rate pins the spectral threshold. Uses CollarRate's sharp rate cap."),
    (HK + "FreeRealizedNotHasMassGap.lean",
     ["haag-kastler", "wightman", "mass-gap", "free-field", "correlation"],
     "Composes the realization tie with the proved real-linear tube density "
     "(TubeDensity.oneParticleTubeDensity): the actual free net, realized bounded-cyclically in the actual "
     "free Wightman theory with spectral gap 2πm and nondegenerate vacuum, fails HKTheory.hasMassGap at 2πm "
     "while the collar predicate holds (free_realized_not_hasMassGap). So the intended reading of "
     "borchers_wightman_hk_gap_transfer is false for the free field. As typed that axiom stays consistent "
     "(its net is opaque); per the landed Yes 1 records it is still declared and labelled degenerate. "
     "HKTheory.hasMassGap is a clustering predicate despite its name, unlike the spectral "
     "WightmanTheory.hasMassGap."),
    (HK + "RealizedTransfer.lean",
     ["haag-kastler", "wightman", "mass-gap", "vacuum-state", "correlation", "candor-degenerate-witness"],
     "States what the two opaque Borchers axioms were meant to say as a falsifiable theorem with no project "
     "axiom: any net realized in a Wightman theory with qft.hasMassGap Δ and a nondegenerate zero-energy "
     "subspace satisfies the commutation, collar and all-directions clustering predicates and Fredenhagen's "
     "bound at rate Δ (realized_transfer). Existence of a realization for an arbitrary WightmanTheory is not "
     "proved; without nondegeneracy the transfer is false in the kernel (intended_gap_transfer_false); on "
     "the free net it fires, and hasMassGap fails there given density. The one-dimensional theory on H = ℂ "
     "is the cyclic exception the clause allows."),
    (HK + "Relations.lean",
     ["haag-kastler", "correlation", "special-relativity", "free-field", "mutation-testing",
      "candor-degenerate-witness"],
     "Relates the lab-frame and all-directions commutation clustering forms: all directions imply the lab "
     "form for every theory, and the converse holds under an explicit group-law hypothesis that HKTheory "
     "does not state (directional_of_lab). Controls: the one-point net satisfies the predicate at every "
     "rate (the predicate carries no nontriviality of its own), the two-point constant net fails it, the "
     "free net fails it above 2πm, and on the free net the premise fires with nonzero covariance at every "
     "radius."),
    (HK + "Separation.lean",
     ["haag-kastler", "correlation", "causal-structure", "free-field"],
     "Proves HasCommutationClustering and HKTheory.hasMassGap logically independent: a scalar-local net has "
     "hasMassGap at every rate and no commutation clustering, while the causally completed free net has "
     "commutation clustering exactly on 0 < Δ ≤ 2πm and no hasMassGap at any rate, unconditionally (the "
     "repo's nonzero separated pair seated in the tube's completed algebra). Also an axiom-level model in "
     "which a commutation-form retarget of the old transfer fails. Statements about HKTheory predicates, "
     "not about spectra."),
    (HK + "WhiteNoise.lean",
     ["haag-kastler", "correlation", "measure-theory", "probability-expectation"],
     "A commutative net of independent fair coins at the points of Minkowski space: Poincaré shifts act by "
     "a true group action, the product state is invariant, bounded regions carry nonscalar observables and "
     "generate the global algebra. Spacelike-disjoint regions are exactly independent, so hasMassGap holds "
     "at every rate with zero left side, yet commutation clustering fails on one coin (noise_separates). "
     "Far from a QFT: no strongly continuous time action and no spectrum condition, since "
     "HKTheory.spectralCondition is a placeholder."),
    (HK + "WightmanBoundedCyclic.lean",
     ["wightman", "haag-kastler", "vacuum-state", "free-field"],
     "Defines IsBoundedCyclic for a realization: vectors made from bounded-region observables acting on the "
     "vacuum are total. It fails for the one-point and scalar-local nets in every gapped theory (the "
     "scalar-local net still passes the global IsCyclic) and holds for the actual free realization through "
     "cutoff Segal words (freeRealization_isBoundedCyclic). A clause about a realization; WightmanTheory "
     "itself stores no cyclicity clause."),
    (HK + "WightmanConverse.lean",
     ["wightman", "haag-kastler", "correlation", "vacuum-state", "mass-gap"],
     "If a net is realized with bounded-region cyclicity in a gapped theory and clusters in the weakest "
     "(collar) predicate at any positive rate, the zero spectral subspace of P₀ is the vacuum line "
     "(nondegenerate_of_hasCollarClustering), via far spatial shifts of a translation-fixed vector. Within "
     "bounded-cyclic realizations of a gapped theory the transfer's hypothesis and its conclusions are one "
     "statement (boundedCyclic_tfae). Conditional on a realization; none is constructed in general."),
    (HK + "WightmanFredenhagen.lean",
     ["wightman", "mass-gap", "pvm", "stones-theorem", "one-parameter-unitary-group", "vacuum-state",
      "correlation"],
     "Fredenhagen's theorem on a WightmanTheory with exact prefactor and m = Δ: qft.hasMassGap Δ, a "
     "statement about the spectral measure of P₀, plus the extra hypothesis ZeroEnergyNondegenerate (zero "
     "spectral subspace inside the vacuum line) bound the covariance of bounded operators that commute with "
     "the time translates for |t| ≤ τ (wightman_fredenhagen). The normalisation U(te₀) = e^{itP₀} carries no "
     "2π. Nondegeneracy is a hypothesis: vacuum_unique speaks only of vectors fixed by the whole cover."),
    (HK + "WightmanFreeRealization.lean",
     ["wightman", "free-field", "haag-kastler", "mass-gap", "vacuum-state", "axiom-closure"],
     "Builds freeWightman, field for field the repo's freeScalarField with the proved locality theorem in "
     "place of freeScalarField_locality_axiom (equal by rfl; freeWightman_eq's axiom closure names that axiom "
     "because its statement names freeScalarField), shows the actual free net realizes it cyclically, the "
     "spectral gap set is (0, 2πm], and Fredenhagen's bound holds exactly for rates ≤ 2πm. Limits: "
     "WightmanTheory has no tempered-continuity field, so W4 is not discharged; the free net also realizes "
     "a gapped theory whose smeared fields all vanish, so a realization ties the net to (H, Ω, U), not to "
     "the fields."),
    (HK + "WightmanNondegeneracy.lean",
     ["wightman", "vacuum-state", "pvm", "special-relativity", "correlation"],
     "Zero energy forces zero momentum, so the zero spectral subspace of P₀ is the translation-fixed "
     "subspace and U preserves it; given the other fields, the missing nondegeneracy hypothesis is "
     "equivalent to SL(2,ℂ) acting trivially there, and given a gap Fredenhagen's conclusion at the gap is "
     "equivalent to nondegeneracy (fredenhagenBoundAt_iff). Every Wightman theory carries a scalar-local "
     "net whose clustering is exactly nondegeneracy. Characterises the hypothesis; does not derive it."),
    (HK + "WightmanRealization.lean",
     ["wightman", "haag-kastler", "vacuum-state", "correlation", "mass-gap", "candor-degenerate-witness"],
     "Defines WightmanRealization: a star representation of hk's global algebra on qft's Hilbert space, "
     "hk.vacuum the vector state of qft.vacuum, and hk's action implemented by qft.poincareRep. In a "
     "gapped nondegenerate theory a realized net satisfies the commutation, collar and all-directions "
     "clustering predicates with Fredenhagen's prefactor. Controls: the two-point constant net has no "
     "realization in any gapped nondegenerate theory; the one-point net realizes every theory (π c = c·1), "
     "so a realization alone says nothing about the theory, and the cyclicity clause excludes it from every "
     "gapped theory. A structure a pair may or may not have; none is constructed for an arbitrary theory."),
    (HK + "ZeroMomentumGeometry.lean",
     ["special-relativity", "measure-theory", "unitary-operator", "group-representation"],
     "Geometry of a counter-model on H = L²(ℝ⁴, Lebesgue + δ₀): the momentum of p is p on the "
     "Lorentz-invariant band {p₀ ≥ Δ, p² ≥ Δ²} and 0 off it, U(a,A)f(p) = e^{ia·q(p)}f(Λᵀp) is an isometry, "
     "and the momentum function is Lorentz equivariant. Construction only; the claims about the vacuum and "
     "the gap are in ZeroMomentumVacuum and ZeroMomentumTheory."),
    (HK + "ZeroMomentumVacuum.lean",
     ["vacuum-state", "special-relativity", "measure-theory", "wightman"],
     "In the zero-momentum model the atom at the origin is invariant under the whole cover, and a single "
     "boost already forces any fixed vector onto the atom by a wandering-set argument, so "
     "WightmanTheory.vacuum_unique holds in the model (vacuum_unique_model). Uniqueness under the full "
     "group, not under translations; a step toward the counter-model."),
    (HK + "ZeroMomentumTheory.lean",
     ["wightman", "mass-gap", "vacuum-state", "pvm", "candor-degenerate-witness"],
     "A WightmanTheory with every stored field, qft.hasMassGap Δ, and a zero spectral subspace of P₀ larger "
     "than the vacuum line (vacuum_unique_does_not_give_nondegeneracy): Fredenhagen's conclusion fails at "
     "its own gap and a cyclic realization exists without clustering. Its smeared fields are zero, which "
     "the structure permits because it has no cyclicity clause. A statement about WightmanTheory as stored, "
     "not about physical theories."),
    (AX + "CausalComplementBridge.lean",
     ["causal-structure", "haag-kastler", "lcqft", "minkowski-euclidean-signature", "partial-order"],
     "Proves that on flat Minkowski space O₂ ⊆ causalComplement O₁ holds exactly when the regions are "
     "spacelike separated in the causal order MinkowskiPrecedes (a strictly positive Lorentz interval in "
     "the mostly-plus signature), and that neither relation is set disjointness (timelike and lightlike "
     "controls). The double-cone result concerns one specific pair. Relates existing definitions only: no "
     "commutation of observables, no closed target, nothing about hasMassGap."),
    (AX + "HaagKastlerAlgebra.lean",
     ["haag-kastler", "mass-gap", "pvm", "special-relativity", "causal-structure",
      "bounded-unbounded-operator", "star-ring", "vacuum-state", "stub-vs-intended-witness"],
     "Specifies BoundedHKNet: unital *-subalgebras of bounded operators on causal diamonds with isotony, "
     "vanishing commutators at spacelike separation, Poincaré covariance as a *-automorphism action of the "
     "cover on the algebras, and translations given by a 4D joint momentum Borel PVM (SNAG integral) "
     "supported in the forward cone. hasJointMassGap asks spectral support in {0} ∪ the mass hyperboloid "
     "interior, the vacuum spanning the zero-momentum subspace and a nonzero massive projection: a spectral "
     "condition, unlike HKTheory.hasMassGap. Per the module's integration scope note (2026-11-12), only the "
     "translations are tied to the PVM: there is no unitary Lorentz implementation and no Lorentz "
     "invariance of the spectrum, so 'Poincaré covariance' and 'relativistic joint mass gap' carry that "
     "limit, and special-relativity is mapped for the action on regions, not for a Lorentz-invariant "
     "spectrum. The gapped positive control gappedQubitBoundedHKNet assigns the same commutative algebra to "
     "every region, uses the identity Poincaré action, and has the two-point momentum spectrum "
     "{0, (Δ,0,0,0)}, which is not Lorentz invariant; the negative control is a vacuum-only net. A "
     "specification with satisfiability certificates, not a construction of an interacting net."),
    (AX + "LCQFTCausalLocality.lean",
     ["lcqft", "haag-kastler", "causal-structure", "category-functor", "partial-order", "axiom-closure",
      "mutation-testing"],
     "For a monoid-valued locally covariant theory over causal embeddings (LocCovMonoidQFT), proves that "
     "the canonical Minkowski net satisfies isotony, Haag–Kastler locality as commutation of embedded "
     "observables, and covariance over causal symmetries (haagKastler_is_lcqft_on_minkowski_local), with a "
     "non-commutative combinatorial trace-monoid model and a mutant showing locality fails without the "
     "causality field. Most declarations are not pure kernel: they inherit LCQFT.lean's geometric "
     "placeholder axioms. traceQFT has no C*-structure, state or dynamics and violates every time-slice "
     "axiom that applies to a proper region; dilations count as causal symmetries."),
    (AX + "SchwartzMassiveControl.lean",
     ["os-reconstruction", "schwinger-functions", "reflection-positivity", "distribution", "correlation",
      "mass-gap", "wightman"],
     "An anisotropic massive kernel exp(−m|x₀−y₀| − ½‖x⃗−y⃗‖²) with S₁ = 0 inhabits "
     "SchwartzEuclideanTwoPoint (separate Schwartz continuity, symmetry, time-reflection symmetry, "
     "translation invariance, reflection positivity via a Gaussian convolution square, relative cluster "
     "decomposition), with an exact e^{−mτ} semigroup law and strict connected variance; it is proved not "
     "O(4) invariant. States SchwartzOSReconstructionWithMassGapSpec as a Prop (a nontrivial WightmanTheory "
     "with spectral hasMassGap m and a SchwartzTwoPointTie) and shows its hypotheses satisfiable and "
     "excluding the rank-0 and rank-1 witnesses; the spec itself is not proved. Per the module's "
     "integration scope note (2026-11-12), SchwartzTwoPointTie uses only qft.vacuum and "
     "qft.spectralMeasureH with an existentially quantified map R and never mentions qft.fieldMap: it is a "
     "Gram and semigroup tie on some family of vectors, not a reconstruction of Wightman fields or Wightman "
     "functions, so os-reconstruction and wightman are mapped for the spec's target, not as a "
     "reconstruction. Two-point level only."),
    (AX + "SchwartzOSTheory.lean",
     ["os-reconstruction", "schwinger-functions", "reflection-positivity", "distribution", "correlation",
      "stub-vs-intended-witness"],
     "Restricting test functions to real Schwartz space, with separate continuity, symmetry, "
     "time-reflection symmetry, reflection positivity, translation invariance and relative cluster "
     "decomposition, gives a two-point Euclidean structure that does not collapse, unlike the unrestricted "
     "OSTheory (Subsingleton): the zero functional and the rank-one integral product both inhabit it. "
     "Reflection positivity is a field of the structure, assumed of every inhabitant, not derived. Adds "
     "right-hand-limit lemmas for τ → 0⁺ (zero_on_Ioi_tendsto_nhdsWithin_zero and companions); per the "
     "module's integration scope note these are real analysis about a function, with no Hilbert space, "
     "state or semigroup, and not a refutation of Wightman reconstruction. Rank ≤ 1 witnesses with no "
     "dynamics; no reconstruction is proved."),
    (AX + "SchwartzYukawaControl.lean",
     ["os-reconstruction", "schwinger-functions", "reflection-positivity", "distribution", "free-field",
      "positive-semidefinite", "correlation", "mass-gap"],
     "Constructs the massive free Euclidean scalar (Yukawa) two-point functional S₂(f,g) = Re∫ "
     "conj(f̂)ĝ/((2π)²‖ξ‖² + m²) on real Schwartz space: exact orthogonal and translation invariance, strict "
     "positive-definiteness, Riemann–Lebesgue cluster decomposition, a Laplace bridge to the dispersion "
     "ω = √((2π)²‖ξ⃗‖² + m²), reflection positivity, and strict Cauchy–Schwarz excluding every rank-one "
     "model; it satisfies SchwartzOSMassGapHypotheses at rate m. Per the module's integration scope note "
     "(2026-11-13), that bundle is a lower bound on the Euclidean decay rate: it holds for every rate "
     "0 < m' ≤ m, nothing in the module shows that m is the gap, and yukawa_semigroup_decay is an "
     "inequality (the exact mode scaling is yukawaLaplaceMode_timeShift); mass-gap is mapped for the "
     "hypotheses' target, not as a proved gap value. 'Yukawa' means the Fourier multiplier "
     "((2π)²‖ξ‖² + m²)⁻¹, identified with the free propagator by definition: no position-space kernel and "
     "no Green identity for −Δ + m² is proved. Two-point function only: no Wick extension to all n and no "
     "interacting theory."),
    (AX + "TemperedWightman.lean",
     ["wightman", "wightman-functions", "distribution", "quantum-field", "group-representation",
      "vacuum-state", "stub-vs-intended-witness"],
     "Adds TemperedWightmanEnhancement to WightmanTheory (weak tempered continuity of smeared matrix "
     "elements, Schwartz-seminorm bounds on field vectors, Hermiticity through a star index, homomorphism "
     "laws of the finite-dimensional spin representation), derives test-function linearity and Schwartz "
     "continuity of the smeared two-point function, and inhabits it with a vacuum theory and a nonzero "
     "c-number mean field on H = ℂ. Both witnesses are one-dimensional: the mean field fails "
     "WightmanTheory.isNontrivial, and its isNonGaussian is not a nonzero connected four-point function "
     "(W₂ = W₁·W₁, so every truncated function above order 1 vanishes). Per the module's integration scope "
     "note, the witnesses show the added clauses are jointly consistent; they are not evidence that a "
     "non-trivial tempered theory exists."),
    (CO + "LatticeGapRung4Objects.lean",
     ["lattice-gauge", "gibbs-measure", "su-n", "coupling-constant", "asymptotic-freedom",
      "renormalization-group", "continuum-limit", "mass-gap", "correlation", "plaquette-adjacency-graph",
      "candor-degenerate-witness", "mutation-testing"],
     "Defines gap-independent objects for a lattice mass-gap restatement: the one-loop coupling map "
     "β(a) = 4Nb₀ log a⁻¹, the volume-uniform exponential clustering rate clusterRateAt of the "
     "finite-volume SU(N) Wilson measure in plaquette-graph separation, and the Prop LatticeGapRung4, not "
     "asserted for any N ≥ 2. Proved: the rate is at least log 2 only on the strong-coupling window "
     "β ≤ 1/160 (spacing a* > 0.97 for SU(2)); at N ≤ 1 the statement is a degenerate theorem with no "
     "physical content; traps and mutants are controls. clusterRateAt is a correlation-decay rate, not a "
     "spectral or transfer-matrix gap. Its strong-coupling input, which the header calls a "
     "cluster-expansion bound, is the activated-plaquette connection-probability estimate of "
     "WilsonStrongCouplingDecay, so cluster-expansion is not mapped."),
    (CO + "WilsonBlockLink.lean",
     ["lattice-gauge", "wilson-plaquette", "gibbs-measure", "renormalization-group", "parallel-transport",
      "holonomy", "gauge-theory", "su-n", "mutation-testing"],
     "Constructs the exact decimation block-link map from torus side 2m to m, U'(x,μ) = "
     "U(2x,μ)·U(2x+μ̂,μ): it preserves product Haar measure, is gauge covariant, sends the coarse plaquette "
     "holonomy to the fine 2×2 rectangle holonomy, and pushes the fine Wilson–Gibbs law forward to an exact "
     "blocked law whose coarse plaquette mean is the fine W(2,2). Must-fail mutants show the blocked law is "
     "not Haar for SU(2) at β > 0 and that Haar preservation alone does not pin the geometry. One "
     "decimation map, not Bałaban's averaging: no effective coupling, flow, locality bound or bearing on "
     "uv_stability."),
    (CO + "WilsonDecimationRG.lean",
     ["lattice-gauge", "gibbs-measure", "partition-function", "heat-bath", "wilson-plaquette",
      "renormalization-group", "mutation-testing"],
     "Defines the exact block-marginal effective action S_eff = −log fiberZ, integrating a block of links "
     "out against product Haar with the actual Wilson weight, and proves marginal exactness: the Wilson "
     "expectation of any bounded measurable observable of the retained links equals "
     "Z⁻¹∫e^{−S_eff}F dHaar (integral_wilsonGibbs_eq_effective). Mutant control: the constant −log Z "
     "normalizes but fails exactness; the effective action is nonconstant at a proper 4D SU(2) block for "
     "β > 0. One edge set: no coarse lattice, rescaling, effective coupling or flow; the name refers only "
     "to decimation."),
    (CO + "WilsonGaugeAveraging.lean",
     ["lattice-gauge", "gauge-theory", "gibbs-measure", "su-n", "holonomy", "parallel-transport",
      "probability-expectation", "measure-theory"],
     "Averages continuous real observables over the compact product of SU(N) site gauges on the finite "
     "torus: a continuous idempotent projection onto the gauge-invariant observables that preserves the "
     "actual Wilson expectation, with integrability proved before Fubini. A vanishing orbit average, not "
     "mere noninvariance, forces zero expectation (controls: open-path traces project to zero yet have "
     "positive variance; an affine noninvariant observable has mean one; a nonconstant invariant plaquette "
     "survives). Finite volume only; the opaque Elitzur interface and thermodynamic and continuum limits "
     "remain separate."),
]

DOMAIN_PATH = "PhysProof/Physics/QFT/HKClustering"
DOMAIN_RECORD = {
    "terms": ["haag-kastler", "wightman", "correlation", "mass-gap", "vacuum-state", "pvm",
              "spectral-theorem", "analytic-continuation", "free-field", "causal-structure",
              "candor-degenerate-witness"],
    "scope": (
        "Clustering of truncated vacuum correlations for Haag–Kastler nets (HKTheory), reviewed module by "
        "module in META/glossary-module-review-2026-11-15/qft-hk.json (27 modules). Kernel results recorded "
        "in the modules: Fredenhagen's 1985 cluster theorem in abstract Hilbert-space, operator, net and "
        "Wightman forms with his exact prefactor; the commutation and collar clustering predicates, each "
        "holding on the actual free massive scalar net exactly for 0 < Δ ≤ 2πm; the realized free net "
        "failing HKTheory.hasMassGap (with the TubeDensity density proof); the logical independence of "
        "commutation clustering and hasMassGap; and realized_transfer, which needs a realization and a "
        "nondegenerate zero-energy subspace that WightmanTheory does not supply. HKTheory.hasMassGap is a "
        "clustering predicate, not a spectral gap, and is false on the free net; WightmanTheory.hasMassGap "
        "is spectral. Per the landed Yes 1 records, borchers_wightman_hk_net and "
        "borchers_wightman_hk_gap_transfer are still declared and labelled degenerate; Yes 2 is not "
        "approved. Existence of a realization for an arbitrary WightmanTheory, the truth of "
        "hasCausallyCompleteMassGap on the free net and any Yang–Mills statement remain open. Exponential "
        "clustering of correlations is a different concept from the polymer cluster expansion."
    ),
}

# Concepts the shard needs that no existing entry covers. Slugs are proposals only.
MISSING = [
    {"proposed_id": "cluster-property",
     "title": "Cluster property / exponential clustering of correlations",
     "note": "Decay of truncated (connected) vacuum correlations as observables are separated, with a rate; "
             "includes Fredenhagen's cluster theorem and the Euclidean cluster-decomposition axiom. Must be "
             "distinct from cluster-expansion (a polymer expansion of log Z) and must say that a clustering "
             "rate is not by itself a spectral gap.",
     "needed_by": [HK + p for p in ("CollarRate.lean", "Commutation.lean", "Fredenhagen.lean",
                                    "FredenhagenFreeNet.lean", "FredenhagenNet.lean", "Relations.lean",
                                    "Separation.lean", "WhiteNoise.lean", "RealizedTransfer.lean",
                                    "WightmanRealization.lean", "WightmanConverse.lean")]
                  + [AX + "SchwartzOSTheory.lean", AX + "SchwartzMassiveControl.lean",
                     AX + "SchwartzYukawaControl.lean", CO + "LatticeGapRung4Objects.lean"]},
    {"proposed_id": "causal-complement",
     "title": "Causal complement and causal completion (O′, O″; double cones)",
     "note": "The region O′ of points spacelike to all of O, its double complement O″, and double cones; "
             "the hypothesis of Haag–Kastler locality and the region of the completed predicates.",
     "needed_by": [AX + "CausalComplementBridge.lean", AX + "HaagKastlerAlgebra.lean",
                   HK + "CollarRate.lean", HK + "Commutation.lean", HK + "Separation.lean"]},
    {"proposed_id": "c-star-representation",
     "title": "C*-algebra, *-representation and vector state",
     "note": "Norm-closed *-algebras of observables, star homomorphisms into bounded operators, and the "
             "state ω(a) = ⟨Ω, π(a)Ω⟩; the language of a net being realized on a Hilbert space (GNS-style). "
             "star-ring covers only the Lean star operation.",
     "needed_by": [HK + "WightmanRealization.lean", HK + "FredenhagenNet.lean",
                   HK + "WightmanBoundedCyclic.lean", HK + "RealizedTransfer.lean", HK + "FrameToy.lean",
                   AX + "HaagKastlerAlgebra.lean"]},
    {"proposed_id": "vacuum-cyclicity",
     "title": "Cyclic vacuum / Reeh–Schlieder density",
     "note": "Density of vectors made from (local) observables acting on the vacuum, global versus "
             "bounded-region cyclicity, and real-linear versus complex density; the wightman entry mentions "
             "a cyclic vacuum only in passing.",
     "needed_by": [HK + "WightmanBoundedCyclic.lean", HK + "WightmanRealization.lean",
                   HK + "FreeRealizedNotHasMassGap.lean", HK + "WightmanFreeRealization.lean"]},
    {"proposed_id": "spectrum-condition",
     "title": "Spectrum condition, mass shell and joint (SNAG) spectral measure",
     "note": "Joint energy–momentum spectrum in the closed forward cone, the mass hyperboloid, and the "
             "joint projection-valued measure of a unitary representation of ℝ⁴ (SNAG theorem). "
             "HKTheory.spectralCondition is only time invariance.",
     "needed_by": [AX + "HaagKastlerAlgebra.lean", HK + "CollarRate.lean", HK + "WightmanNondegeneracy.lean",
                   HK + "ZeroMomentumGeometry.lean", HK + "ZeroMomentumTheory.lean", HK + "WhiteNoise.lean"]},
    {"proposed_id": "poincare-cover",
     "title": "Covering group of the Poincaré group (ℝ⁴ ⋊ SL(2,ℂ))",
     "note": "SL(2,ℂ) as the double cover of the restricted Lorentz group, boosts and frames; "
             "special-relativity names Poincaré invariance but not the cover the code acts with.",
     "needed_by": [HK + "Frames.lean", HK + "FrameToy.lean", HK + "Relations.lean",
                   HK + "WightmanNondegeneracy.lean", HK + "ZeroMomentumGeometry.lean",
                   HK + "ZeroMomentumVacuum.lean"]},
    {"proposed_id": "fourier-transform",
     "title": "Fourier transform and its 2π convention",
     "note": "The repo's Mathlib convention puts 2π in the exponent, which is why the free-field threshold "
             "appears as 2πm; no entry defines the transform.",
     "needed_by": [AX + "SchwartzYukawaControl.lean", HK + "CollarRate.lean", HK + "WightmanFredenhagen.lean",
                   HK + "WightmanFreeRealization.lean"]},
    {"proposed_id": "three-lines-theorem",
     "title": "Hadamard three-lines theorem",
     "note": "Log-convexity of the maximum modulus across a strip; the tool behind the geometric-mean bound.",
     "needed_by": [HK + "FredenhagenCore.lean"]},
    {"proposed_id": "haar-measure",
     "title": "Haar measure",
     "note": "The invariant probability measure on a compact group, here product Haar on SU(N) links and "
             "site gauges; mentioned inside gibbs-measure and heat-bath but not defined.",
     "needed_by": [CO + "WilsonBlockLink.lean", CO + "WilsonDecimationRG.lean", CO + "WilsonGaugeAveraging.lean"]},
    {"proposed_id": "decimation",
     "title": "Decimation / block-spin step and effective action",
     "note": "Integrating out a block of variables exactly (Migdal–Kadanoff decimation, block links) and "
             "the resulting effective action, as one kind of renormalization-group step distinct from a "
             "coupling flow.",
     "needed_by": [CO + "WilsonBlockLink.lean", CO + "WilsonDecimationRG.lean"]},
    {"proposed_id": "elitzur-theorem",
     "title": "Elitzur's theorem / gauge-averaging selection rule",
     "note": "Gauge-noninvariant observables have zero expectation under a gauge-invariant measure when "
             "their orbit average vanishes; the higgs entries name Elitzur only as a placeholder.",
     "needed_by": [CO + "WilsonGaugeAveraging.lean"]},
    {"proposed_id": "euclidean-propagator",
     "title": "Euclidean free propagator (Yukawa kernel)",
     "note": "The two-point function 1/((2π)²|ξ|² + m²) of the massive free Euclidean scalar and its "
             "time-slice form e^{−ω|t|}/(2ω). In-tree the identification is by definition (a Fourier "
             "multiplier); no position-space kernel or Green identity is proved, which the entry should say.",
     "needed_by": [AX + "SchwartzYukawaControl.lean", AX + "SchwartzMassiveControl.lean"]},
    {"proposed_id": "trace-monoid",
     "title": "Trace monoid (partially commutative monoid)",
     "note": "The monoid generated by points with exactly the spacelike commutation relations, used as a "
             "non-commutative combinatorial model of the locality axioms.",
     "needed_by": [AX + "LCQFTCausalLocality.lean"]},
    {"proposed_id": "independence-product-measure",
     "title": "Independence and product measure (white noise)",
     "note": "Independent σ-algebras and infinite product measures; the white-noise net's exact vanishing "
             "of truncated correlations rests on them.",
     "needed_by": [HK + "WhiteNoise.lean"]},
]

ENTRY_NOTES = [
    {"entry": "mass-gap",
     "note": "The entry defines the spectral sense only. Two declarations share the name hasMassGap: "
             "WightmanTheory.hasMassGap is spectral (HasMassGapB on P₀; on the free theory it holds exactly on "
             "(0, 2πm]), while HKTheory.hasMassGap is a clustering predicate and is false on the free net at "
             "every Δ. A source-review renewal could say so, so that readers of HKClustering do not equate "
             "them. A third, Euclidean reading appears in QFT/Axioms: SchwartzOSMassGapHypotheses T m is a "
             "lower bound on a connected decay rate (it holds for every 0 < m' ≤ m), not a gap value, and "
             "BoundedHKNet.hasJointMassGap is spectral but without a Lorentz-invariant spectrum. Advisory; no "
             "entry was edited."},
    {"entry": "haag-kastler",
     "note": "The entry says the unconditional Wightman-to-net transfer uses construction and gap-transfer "
             "axioms. That remains true, but since Yes 1 the intended reading of the gap-transfer axiom is "
             "refuted for the free field, the axiom pair is labelled degenerate, and realized_transfer gives "
             "an axiom-free conditional transfer. Its reviewed source (HaagKastler.lean) has changed since "
             "the review. Advisory."},
    {"entry": "cluster-expansion",
     "note": "Correct as written and kept unmapped in this shard. A future cluster-property entry should "
             "cross-reference it and state the difference, since 'cluster' appears in both."},
    {"entry": "wightman",
     "note": "Says the record does not impose every textbook cyclicity condition. The HKClustering modules "
             "make this concrete: a WightmanTheory whose smeared fields are all zero satisfies every stored "
             "field (WightmanFreeRealization.zeroFieldTheory, ZeroMomentumTheory.theory), and vacuum_unique "
             "does not give nondegeneracy of the zero-energy subspace. Advisory."},
]

SOURCE_NOTES = [
    {"path": HK + "CollarRate.lean",
     "note": "Module header says the collar gap is false above 6πm; the body proves the sharp statement "
             "(not_hasCollarClustering_above_mass, hasCollarClustering_iff at 2πm). Header lags body."},
    {"path": CO + "LatticeGapRung4Objects.lean",
     "note": "Header calls the M2 input a cluster-expansion bound; the in-tree proof "
             "(WilsonStrongCouplingDecay, WilsonActivatedConnectionBound) is an activated-plaquette "
             "connection-probability estimate under a two-copy union law. The glossary entry "
             "cluster-expansion describes the polymer/Kotecký–Preiss module, so it is not mapped."},
]


SCOPE_NOTE_MARK = b"## Scope note (integration review"

REVISIONS = [
    {"round": 2, "date": "2026-11-15",
     "trigger": "independent verifiers (data lens), three minor findings",
     "changes": [
         "HaagKastlerAlgebra: rationale now carries the integration scope note: only translations are tied "
         "to the PVM, no unitary Lorentz implementation or Lorentz-invariant spectrum; the qubit control has "
         "one commutative algebra for every region, the identity action and the non-invariant spectrum "
         "{0, (Δ,0,0,0)}.",
         "SchwartzMassiveControl: rationale now says SchwartzTwoPointTie never mentions qft.fieldMap, so the "
         "spec is a Gram and semigroup tie, not field reconstruction.",
         "SchwartzYukawaControl: rationale now says SchwartzOSMassGapHypotheses is a decay-rate lower bound "
         "holding for every 0 < m' ≤ m, m is not shown to be the gap, and the propagator identification is by "
         "definition (Fourier multiplier only).",
         "SchwartzOSTheory and TemperedWightman (found by the new sideways guard, not by the verifiers): "
         "rationales now cite their integration scope notes.",
         "Builder: new fatal check that every module whose base blob carries an integration scope note has a "
         "rationale citing it. Entry note on mass-gap and the euclidean-propagator proposal extended.",
     ],
     "concept_ids_changed": False},
]


def git_show(repo: str, rev: str, path: str) -> bytes:
    return subprocess.run(["git", "-C", repo, "show", f"{rev}:{path}"], check=True,
                          capture_output=True).stdout


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo", required=True)
    ap.add_argument("--coverage", required=True, help="check-glossary-coverage.py --json output")
    ap.add_argument("--out", required=True)
    a = ap.parse_args()

    entries = json.loads(git_show(a.repo, BASE, "dashboard/src/data/glossary-entries.json"))
    ids = {e["id"] for e in entries}
    cov = json.load(open(a.coverage))
    errs = cov["coverage"]["errors"]
    flagged = sorted(e["detail"] for e in errs if e["code"] == "new-module-review"
                     and e["detail"].startswith(SHARD_DIRS))
    domains = {e["detail"] for e in errs if e["code"] == "unmapped-domain"}
    problems: list[str] = []

    paths = [p for p, _, _ in MODULES]
    if sorted(paths) != flagged:
        problems.append(f"shard mismatch: extra={sorted(set(paths)-set(flagged))} "
                        f"missing={sorted(set(flagged)-set(paths))}")
    if len(set(paths)) != len(paths):
        problems.append("duplicate module path")
    if DOMAIN_PATH not in domains:
        problems.append(f"{DOMAIN_PATH} is not an unmapped-domain finding")
    if problems:  # stop before reading blobs of paths outside the shard
        print("\n".join(problems), file=sys.stderr)
        return 1

    records = []
    for path, concepts, why in MODULES:
        blob = git_show(a.repo, BASE, path)
        for c in concepts:
            if c not in ids:
                problems.append(f"{path}: unknown concept {c}")
        if "cluster-expansion" in concepts:
            problems.append(f"{path}: maps cluster-expansion")
        if len(set(concepts)) != len(concepts):
            problems.append(f"{path}: duplicate concept")
        # Repair round 2: an integration scope note in the module says how its own headline phrases
        # must be read; a rationale that repeats those phrases without the note overstates the module.
        if SCOPE_NOTE_MARK in blob and "integration scope note" not in why:
            problems.append(f"{path}: has an integration scope note the rationale does not cite")
        records.append({"path": path, "sha256": hashlib.sha256(blob).hexdigest(),
                        "lines": blob.count(b"\n"), "required_concepts": concepts,
                        "coverage_rationale": why})
    for t in DOMAIN_RECORD["terms"]:
        if t not in ids:
            problems.append(f"domain: unknown term {t}")
    if "cluster-expansion" in DOMAIN_RECORD["terms"]:
        problems.append("domain maps cluster-expansion")
    for m in MISSING:
        if m["proposed_id"] in ids:
            problems.append(f"missing concept {m['proposed_id']} already exists")
        for p in m["needed_by"]:
            if p not in paths:
                problems.append(f"missing concept {m['proposed_id']}: {p} not in shard")
    for n in ENTRY_NOTES:
        if n["entry"] not in ids:
            problems.append(f"entry note on unknown id {n['entry']}")
    if problems:
        print("\n".join(problems), file=sys.stderr)
        return 1

    used = sorted({c for r in records for c in r["required_concepts"]})
    by_dir = {d.rstrip("/").rsplit("/", 1)[1]: sum(p.startswith(d) for p in paths) for d in SHARD_DIRS}
    out = {
        "schema_version": 1,
        "recorded_at": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "session_id": "1061",
        "investigation_id": TASK,
        "author": AUTHOR,
        "base_revision": BASE,
        "shard": "qft-hk",
        "scope": (
            "Glossary coverage review of the new-module-review findings under PhysProof/Physics/QFT/"
            "HKClustering, Axioms and Constructive at the base revision, plus the unmapped HKClustering "
            "source domain. Each record names existing glossary entry ids whose concepts the module "
            "genuinely uses and a rationale written from the module header and main statements, with "
            "hypotheses and scope limits. This records vocabulary requirements; it is not a kernel replay, "
            "an axiom census, a build, or a source review of the glossary entries, and it edits no "
            "dashboard JSON. The integrator applies new_modules to module_inventory and source_domains to "
            "the coverage map."),
        "baseline": {
            "entries": len(ids),
            "coverage_checker": "scripts/check-glossary-coverage.py --json, run read-only on the main "
                                "checkout at the base revision",
            "hard_findings": cov["hard_findings"],
            "new_module_review_findings": sum(e["code"] == "new-module-review" for e in errs),
            "unmapped_domain_findings": len(domains),
            "unmapped_document_findings": sum(e["code"] == "unmapped-document" for e in errs),
            "shard_findings": len(flagged) + 1,
            "input_sha256": cov.get("input_sha256", {}),
        },
        "summary": {
            "modules_reviewed": len(records),
            "modules_by_directory": by_dir,
            "source_domains_added": 1,
            "documents_added": 0,
            "hard_findings_answered": len(records) + 1,
            "distinct_concepts_used": len(used),
            "concept_mappings": sum(len(r["required_concepts"]) for r in records),
            "missing_concepts": len(MISSING),
            "entry_notes": len(ENTRY_NOTES),
            "source_notes": len(SOURCE_NOTES),
            "modules_mapping_cluster_expansion": 0,
        },
        "new_modules": records,
        "source_domains": {DOMAIN_PATH: DOMAIN_RECORD},
        "documents": {},
        "concepts_used": used,
        "missing_concepts": MISSING,
        "entry_review_notes": ENTRY_NOTES,
        "source_notes": SOURCE_NOTES,
        "follows_records": [
            "JOURNAL/continuity/44bdd80f-0a51-4303-8b95-ad011e6b729f.json (Yes 1 landed; Yes 2 open)",
            "META/claude-project/hasmassgap-vacuity-2026-11-01.md",
            "PhysProof/Physics/QFT/Axioms/HaagKastler.lean, HKTheory.hasMassGap defect note",
        ],
        "revisions": REVISIONS,
        "limits": (
            "Concept fit is an editorial judgement from headers and statements at the base revision. Lines "
            "count newline characters in the base blob. Missing concepts are proposals, not entries; no "
            "glossary entry, coverage map or dashboard file is changed here. The domain scope restates what "
            "the modules record; kernel status was not re-measured."),
    }
    with open(a.out, "w", encoding="utf-8") as f:
        json.dump(out, f, indent=1, ensure_ascii=False)
        f.write("\n")
    print(f"ok: {len(records)} modules, 1 domain, {len(MISSING)} missing concepts, "
          f"{len(used)} distinct concepts -> {a.out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
