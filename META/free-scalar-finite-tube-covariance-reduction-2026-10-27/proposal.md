# Proposed finite-tube geometry and exact conditional covariance incompatibility

Read-only proposal; no new worktree, claim or Lean source. Proposed exact base is the independently reviewed signed submission 905678ceb06765283c3905d650cee1d524c24b5c. Proposed task free-scalar-finite-tube-covariance-reduction-2026-10-27, two additive leaves and matching META:

- PhysProof/Physics/QFT/FreeField/FreeScalarFiniteTubeGeometry.lean
- PhysProof/Physics/QFT/FreeField/FreeScalarFiniteTubeCovarianceReduction.lean
- META/free-scalar-finite-tube-covariance-reduction-2026-10-27

Unassigned worker, unchanged wrapper/configuration, private cache and noemit, CPU22–23, fresh observation/exact isolated claim before writes, retained complete attempts and independent review. No original axiom or interface changes.

## First leaf: original Lorentz geometry, without an envelope theorem

Use the existing unit box B and the new separatedBox R of coordinate radius3/2 about c=(0,24,0,0). In the existing MinkowskiSpace and original lorentzInner, define

    tube T = {q | |q 0| < T ∧ |q 1-(T+16)| < 1/4 ∧
      |q 2| < 1/4 ∧ |q 3| < 1/4}
    tubeCenter T = ![0,T+16,0,0]
    pastEndpoint T = ![-(T-1),T+16,0,0]
    futureEndpoint T = ![T-1,T+16,0,0]
    tubeSequence n = tube ((n:ℝ)+8)
    separation n = Real.sqrt ((n:ℝ)+8)

Earn, for T≥8, open/bounded/nonempty tube, center and both endpoints in tube, and the whole closed vertical segment joining the endpoints in tube. Earn the exact all-pairs estimate

    ∀ a∈B, ∀ q∈tube T,
      T < lorentzInner (a-q) (a-q).

The coordinate proof uses |a0-q0|<T+1 and q1-a1>T+59/4. Their square difference is (55/2)T+3465/16>T; other spatial squares are nonnegative. Consequently tube T⊆causalComplement B, and separation n>0 with the original all-pairs lower bound separation n^2. Real.tendsto_sqrt_atTop (Data/Real/Sqrt.lean:140) composed with the actual Nat-to-real sequence earns separation→∞; exp(-Δ*separation n)→0 for every Δ>0.

Earn the precise chronological diamond inclusion using the actual FutureTimelike predicate:

    ∀ a∈R, FutureTimelike (a-pastEndpoint T) ∧
      FutureTimelike (futureEndpoint T-a).

For a∈R, |a0|+norm2(a_sp-(T+16)e1) is bounded by the coordinate L1 sum, strictly below (T-8)+6=T-2<T-1. This supplies both strict timelike inequalities. It is a chronological containment theorem only. Smooth deformation through fixed-endpoint timelike curves and any timelike-envelope algebra theorem remain unproved and are not named as consequences.

Positive controls: all regions and the translation neighborhood are nonempty; T=8 provides concrete endpoint and center values; use the already earned genuine nonzero separated covariance. Negative control: for T≥9, separatedCenter∉tube T, although separatedCenter is inside the earned diamond. This prevents conflating region inclusion with chronological/envelope enlargement.

## Second leaf: actual coefficient error and conditional contradiction

Reuse FreeScalarUniformCovarianceTransfer.Op, vacuumCovariance, vacuumCovariance_eq_public, vacuumCovariance_tendsto and BoundedCovarianceEstimate. Reuse the actual norm-closed region algebras and completed Fock vacuum Ω. No new field, operator, state or distance surrogate.

First earn the concrete error bound, for arbitrary actual bounded operators A,B,D:

    ‖vacuumCovariance m hm A B - vacuumCovariance m hm A D‖ ≤
      2 * ‖A‖ * ‖(B-D) Ω‖.

This follows by the actual adjoint-inner-product identity, Cauchy–Schwarz, vacuum norm1 and the operator-norm bound on A and star A. Only the forward vacuum image of B-D occurs; no strong convergence on all vectors, adjoint convergence of B, or operator-norm convergence is asserted.

Core incompatibility statement (exact intended quantifier order):

    theorem no_bounded_estimate_of_tube_approximation
      (m:ℝ) (hm:0<m)
      (A:regionAlgebra m hm B) (D:regionAlgebra m hm R)
      (hne:vacuumCovariance m hm A D ≠ 0)
      (K:ℝ) (hK:0≤K)
      (happrox:∀ n:ℕ, ∀ ε:ℝ, 0<ε →
        ∃ Dn:regionAlgebra m hm (tubeSequence n),
          ‖(Dn:Op m hm)‖≤K ∧
          ‖((Dn:Op m hm)-(D:Op m hm)) Ω‖<ε)
      (Δ C:ℝ) (hΔ:0<Δ) (hC:0≤C) :
      ¬ BoundedCovarianceEstimate m hm Δ C

K is one fixed finite norm bound before n and ε. No approximation theorem is asserted: happrox is the explicit substantive open obligation. Choose ε_n=1/(n+1), use the proved error estimate (or constant-A specialization of the already earned coefficient limit) to show covariance(A,Dn)→covariance(A,D). The exact geometric separation and hypothetical bounded estimate give

    ‖covariance(A,Dn)‖≤C*‖A‖*K*exp(-Δ*sqrt(n+8))→0.

Uniqueness of limits contradicts the fixed nonzero coefficient. No factor or rate is hidden or weakened. The fixed estimate C precedes all regions and operators; K belongs only to the explicit approximation premise.

Instantiate the nonzero coefficient using separated_box_nonzero_control. A possible concrete corollary states: there exist the earned A,D such that, if D has the displayed uniformly norm-controlled tube approximation, then every positive-rate bounded-region majorant fails. Alternatively package the logically equivalent implication from any positive-rate majorant to failure of that approximation for this actual D. The existence/nonzero part is unconditional; the approximation premise remains explicit. A transparent named approximation predicate, if useful, is a definition, never an axiom or opaque assumed theorem.

Controls: D=0 admits exact zero approximants with K=0 in every tube, while its covariance is zero. The actual nonzero A,D control shows why that easy witness cannot discharge the required approximation for D. State the finite norm bound and rate quantifiers explicitly in the report. This is a genuine incompatibility/reduction theorem between distinct properties, not an unconditional refutation or a conclusion-as-input repackaging. No unconditional sorry companion is appropriate unless the assigned target is changed to promise the unproved approximation or full refutation.

## Explicit remaining gap

The generic mass-shell span theorem is complex-linear and unrestricted. It does not yield localized real one-particle approximation from tube T into its timelike envelope. The existing PauliJordanWaveEquation.restriction_kleinGordon already proves annihilation by ∂t²−Σ∂j²+(2πm)², and should be reused later. The substantive next analytic layer is actual distributional KG unique continuation/localized real density. The published von Neumann tube theorem does not identify norm-closed C*-algebras. Any transfer to actual bounded observables must derive its uniform norm control (e.g. norm1 Segal unitaries from earned real one-particle approximation), not assume it from weak density.

The two proposed leaves would formalize the exact family and show rigorously what missing approximation would conflict with the original uniform estimate. They do not establish that approximation, an envelope theorem, a physical HK refutation, or any assertion about the unconstrained opaque Borchers constructor. Generic OS remains paused.
