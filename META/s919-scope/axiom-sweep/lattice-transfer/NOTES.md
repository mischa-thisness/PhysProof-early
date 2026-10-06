# s919 axiom sweep -- group lattice-transfer

Working notes, appended per axiom. Probes compiled with
`bash META/s919-scope/axiom-sweep/probe.sh <file>` from the repo root.

## (1) transferMatrix_spectral_square_root_exists -- DEGENERATE_TRUE (provable as stated)

* Axiom: `PhysProof/Physics/QFT/Constructive/TransferMatrix.lean:549`.
* Probe: `META/s919-scope/axiom-sweep/lattice-transfer/TransferSqrtProvable.lean` (compiles, no sorry).
* `transferMatrix_spectral_square_root_exists_proved.{u} : type_of% @PhysProof.Constructive.transferMatrix_spectral_square_root_exists.{u}`
  `#print axioms` -> `[propext, Classical.choice, Quot.sound]` (kernel three; no project axiom).
* Why: the statement only asks for a bare FUNCTION `A` with `T ψ = A (A ψ)`. `T` (Bochner integral,
  0 on non-integrable input) is always ℂ-homogeneous, `T (c • ψ) = c • T ψ`
  (`integral_const_mul` has no integrability hypothesis), for every `μ` (incl. infinite / non-sigma-finite)
  and every `temporalAction`. General theorem proved in the probe (`homogeneous_has_sqrt`): every
  ℂ-homogeneous self-map `f` of a ℂ-module has a functional square root. Proof: components of the
  functional graph on `V \ {0}` (edges x -- f x when f x ≠ 0) are permuted by the free ℂˣ-action; each
  component's stabiliser is countable (it injects into ℕ × ℕ), so each ℂˣ-orbit of components is
  uncountable, hence admits a fixed-point-free involution (|S ⊕ S| = |S|); pair components C with c·C
  and interleave: g x = c • x on C, g y = f (c⁻¹ • y) on c·C, g 0 = 0.
* So the axiom holds without `0 < β`, `1 ≤ L`, `2 ≤ d` (`transferMatrixSquareRootProperty_always`).
  The docstring's spectral/Mercer/CFC content (positive, self-adjoint, linear `A`) is not in the statement;
  the s336 "Stage 3" remark (odd chains block square roots) misses that homogeneity forces every
  isomorphism class of components to come in continuum-many copies.
* Retirement: replace the axiom by this ~330-line proof, OR (better) strengthen the property to ask for a
  linear / positive / self-adjoint `A` on the L² space, which is the real (Reed-Simon VI.14/VI.22) content.

## (2) transferMatrix_contraction_axiom -- INDEPENDENT of Lean (not provable, not refutable) -> reported UNDETERMINED

* Axiom: `PhysProof/Targets/MassGapFromLattice.lean:1030` (private; public wrapper `transferMatrix_contraction` :1041).
* Probe: `META/s919-scope/axiom-sweep/lattice-transfer/ContractionNormalisation.lean` (compiles, no sorry).
* Hidden assumption: `spatialHaarMeasure` / `transferMatrixFun` use `MeasureTheory.Measure.haar`, which is
  `haarMeasure (Classical.arbitrary (PositiveCompacts G))` -- normalised so that an ARBITRARY (choice-selected)
  positive compact has mass 1, NOT so that `G` has mass 1. `haar univ ≥ 1` always (probe `one_le_haar_univ`).
* Probe result (hypothesis form, closure = kernel three):
  `transferMatrix_contraction_statement_forces_probability_haar (hstmt : <axiom statement verbatim>) (G) :
     Measure.haar (univ : Set G) = 1`.
  Witness: N = 1, β = 1, trace ≡ 1, n = 1 (so the temporal action is 0 and the kernel is 1), ψ ≡ 1:
  `T 1 = haar(univ)^1 * haar(univ)^3` (const), so `‖T 1‖ ≤ ‖1‖` forces `haar(univ) ≤ 1`.
  Copy checked against the private axiom (`open private ... from`) and the public wrapper.
  Live form `transferMatrix_contraction_axiom_forces_probability_haar`: closure = kernel three + the axiom.
* Consequence: the axiom asserts that `Classical.choice` picks a FULL-measure positive compact for every compact
  group carrying the instance stack. For SU(2) (which satisfies the stack mathematically) `PositiveCompacts`
  contains both `⊤` and small closed balls, so `haar univ = 1` is neither provable nor refutable (it depends
  on the interpretation of `Classical.choice`). If choice picks `⊤` the contraction is true by the
  Cauchy-Schwarz/probability argument (kernel ≤ 1 because the temporal action is ≥ 0 under `trace ≤ n`,
  including n = 0 where `1/(0:ℝ) = 0`). So the axiom is consistent but NOT a theorem: the s234/s239
  "provable by Cauchy-Schwarz on normalised Haar" is right only after the normalisation is added.
* Fix: build `spatialHaarMeasure` / `transferMatrixFun` from `haarMeasure ⊤` (a probability measure on a compact
  group) or add `[IsProbabilityMeasure (Measure.haar : Measure G)]`; then the axiom becomes a short theorem.

### (2) addendum -- exact characterisation proved (both probes exit 0, no sorry)

* `PhysProof.transferMatrix_contraction_statement_iff_probability_haar` (kernel three):
  `<axiom statement at universe u>  ↔  ∀ G : Type u (same instance stack), Measure.haar (univ : Set G) = 1`.
  The converse direction is `S919ContractionNorm.contraction_of_probability` (~60 lines: temporal action ≥ 0
  incl. n = 0, kernel norm ≤ 1, inner integral ≤ 1, pointwise |Tψ| ≤ ∫|ψ| ≤ ‖ψ‖₂, then the L∞ -> L² bound).
* So the axiom is equivalent to a statement about which positive compact `Classical.choice` selects.
  Not refutable (model: global choice picks `⊤`), not provable (model: choice picks a small ball in SU(2)).
* Retirement cost: low. Swap `Measure.haar` for `haarMeasure ⊤` in `spatialHaarMeasure` and in the two
  `Measure.pi` inside `transferMatrixFun` (or add an `IsProbabilityMeasure` hypothesis) and port
  `contraction_of_probability` (~60 lines) -- the axiom then becomes a theorem.

