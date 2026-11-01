# Proposed actual bounded-to-arbitrary region covariance transfer

Read-only proposal, no successor claim or source edits. Dependency is the exact independently reviewed, signed, pushed and registry-submitted commit 00363bf7dd8a9fdbd14a736a9854d5cda8b35f15 of free-scalar-norm-controlled-approximation-2026-10-27. One proposed new leaf: PhysProof/Physics/QFT/FreeField/FreeScalarUniformCovarianceTransfer.lean, plus matching META/free-scalar-uniform-covariance-transfer-2026-10-27. Unassigned/private/noemit/CPU22–23, fresh isolated exact claim after authorization.

## Exact endpoint

Let `R O := FreeScalarVacuumAlgebraNet.regionAlgebra m hm O`, `E O := FreeScalarVacuumAlgebraNet.embed m hm O`, and `ω := FreeScalarVacuumAlgebraNet.vacuumState m hm`. Define the explicit bounded-region estimate:

```
BoundedCovarianceEstimate m hm Δ C :=
  ∀ O V : Set MinkowskiSpace, Bornology.IsBounded O → Bornology.IsBounded V →
  ∀ A : R O, ∀ B : R V, V ⊆ causalComplement O →
  ∀ d : ℝ, 0 < d →
  (∀ x ∈ O, ∀ y ∈ V, lorentzInner (x-y) (x-y) ≥ d^2) →
  ‖ω (E O A * E V B) - ω (E O A) * ω (E V B)‖ ≤
    C * ‖E O A‖ * ‖E V B‖ * Real.exp (-Δ*d)
```

Prove `uniform_covariance_of_bounded (C Δ : ℝ) (hC : 0 ≤ C)
(hbounded : BoundedCovarianceEstimate m hm Δ C)` with exactly the same conclusion for arbitrary O,V,A,B,d, and fixed coefficient `16*C`. Boundedness is removed from both region hypotheses; the rate and all original pairwise Lorentz-distance assumptions are retained. Then prove the explicitly conditional wrapper:

```
hasMassGap_of_bounded_estimate (hΔ : 0 < Δ) (hC : 0 < C)
  (hbounded : BoundedCovarianceEstimate m hm Δ C) :
  (FreeScalarVacuumAlgebraNet.theory m hm).hasMassGap Δ
```

The witness is 16*C before all original region/operator/d quantifiers. This is a genuine reduction with an explicitly unproved bounded-region premise, not an unconditional mass-gap proof or axiom retirement.

## Proof obligations and actual APIs

1. Earn the Minkowski-coordinate approximation corollary. For O use the current theorem at `WithLp.ofLp ⁻¹' O`. For its bounded Euclidean V set W=`WithLp.ofLp '' V`. `PiLp.continuousLinearEquiv 2 ℝ (fun _ : Fin 4 => ℝ)` (PiLp.lean:1142) is definitionally ofLp; its continuous linear map is Lipschitz and sends bounded sets to bounded sets. Prove the exact preimage/image equality using WithLp injectivity, so the same ambient operator belongs to R W. Coercions/inclusions preserve the actual operator norm definitionally; no isometry between the two spacetime norms is claimed.
2. For each fixed A,B choose approximants with F={Ω} and ε_n=1/(n+1). This sequence only controls finitely many specified vacuum images; no separability or common strong sequence is inferred. Each approximant has norm at most4 times its original operator norm and lies in a bounded subregion of its original region.
3. Prove the actual vacuum covariance identity `ω(AB)=⟨A*Ω,BΩ⟩` using `ContinuousLinearMap.star_eq_adjoint` and `adjoint_inner_left` (Adjoint.lean:124), with exact public embed/state coercions. Ordinary inner-product continuity then gives covariance convergence from the earned forward/adjoint vacuum limits. The scalar means use ⟨Ω,AΩ⟩ and ⟨Ω,BΩ⟩. `tendsto_one_div_add_atTop_nhds_zero_nat` supplies the positive errors tending to zero.
4. Locality and the original distance lower bound pass to subregions pointwise; d is unchanged. Apply hbounded at each n. Nonnegativity of C, norms and exp yields the uniform bound16*C*‖A‖*‖B‖*exp(-Δ*d), and closedness of ≤ passes it to the covariance limit. The needed product limit uses A_n*Ω and B_nΩ, not an unproved unrestricted strong-product topology lemma.
5. Earn zero/identity controls and instantiate the approximation/covariance limit on the actual nonzero compact-mode unitary. Include an algebraic prefactor control that 4*4=16 and the rate d is retained; do not claim separated covariance is nonzero without a proof.

## Correctness and limits

The implication is mathematically valid for the actual vacuum state because it is a concrete vector state; it is not asserted for arbitrary singular states on a C-star algebra. Empty regions and zero operators are included. An arbitrary-state version would need continuity in the chosen approximation topology, so no such generalization is proposed. The existing coefficient majorant depending on time width or collar geometry does not instantiate hbounded with one geometry-independent C. This reduction closes the unrestricted-region approximation gap while leaving the bounded-region analytic majorant, generic Wightman/Borchers identification, and paused generic OS work explicitly open. No old interface changes are proposed.
