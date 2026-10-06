# s919 axiom sweep -- adversarial verification of lattice-transfer (scout) claim

## PhysProof.Constructive.transferMatrix_spectral_square_root_exists -- scout verdict DEGENERATE_TRUE: CONFIRMED

* Axiom: `PhysProof/Physics/QFT/Constructive/TransferMatrix.lean:549` (property def `TransferMatrixSquareRootProperty` :541).
  Source unmodified vs HEAD; the olean (2026-09-18 19:20) is newer than the source (13:24), so the probes see the current statement.
* Recompiled copy: `META/s919-scope/axiom-sweep/lattice-transfer-verify/TransferSqrtRecheck.lean`
  (scout probe verbatim + verifier additions), via probe.sh: exit 0, no errors/warnings; output in `TransferSqrtRecheck.out`.
  No `sorry`/`admit`/`native_decide`/`axiom`/`unsafe`/`implemented_by`/`set_option debug.*` anywhere in the file.
* Elaborated axiom type (from `#print`):
  `∀ (d : ℕ) (G : Type u_1) [Group G] [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G] (L : ℕ) (β : ℝ),
     0 < β → 1 ≤ L → 2 ≤ d → ∀ μ temporalAction, TransferMatrixSquareRootProperty d G L β μ temporalAction`
  (no `IsTopologicalGroup` binder: the section variable is not included). The property unfolds to
  `∃ A : SpatialLatticeHilbert d L G → SpatialLatticeHilbert d L G, ∀ ψ, transferMatrix G d L β μ temporalAction ψ = A (A ψ)`,
  with `SpatialLatticeHilbert d L G := (Fin ((d-1)*L^(d-1)) → G) → ℂ` (raw functions, no L², no linearity on A).
* Independent exact-statement checks (all compile):
  - `example : type_of% @…transferMatrix_spectral_square_root_exists.{uVer} := @…_proved.{uVer}` and the converse direction;
  - hand-written verbatim copy with the property UNFOLDED (`verbatim_unfolded_proved`), checked against the axiom both ways;
  - universe instances `.{0}` and `.{1}`;
  - side conditions unused: property proved at `d = 0, L = 0, β = -1`.
* `#print axioms`: `homogeneous_has_sqrt`, `transferMatrixSquareRootProperty_always`,
  `transferMatrix_spectral_square_root_exists_proved`, `verbatim_unfolded_proved` -> `[propext, Classical.choice, Quot.sound]`.
  No project axiom (the axiom under test is not in the closure).
* Instrument control: `MutantSqrtBroken.lean` (last rewrite of `homogeneous_has_sqrt` changed `mul_inv_cancel` -> `inv_mul_cancel`)
  fails with a rewrite error and the closure picks up `sorryAx`, so the clean result above is load-bearing.
* Degeneracy check: the conclusion asks for a bare function `A` with `A ∘ A = T`. It does not ask for linearity,
  positivity, self-adjointness, or anything about L², which is what the name ("spectral") and the docstring (Reed-Simon VI.14/VI.22,
  Mercer, CFC) say. `T` is ℂ-homogeneous for every μ and action (`integral_const_mul` has no integrability or sigma-finite hypothesis),
  and every ℂ-homogeneous self-map of a ℂ-module has a functional square root (choice + uncountability of ℂˣ). So the
  axiom holds for reasons unrelated to its stated content. The s336 Stage-0 note already recorded that the claim is "weaker
  than the operator-level spectral sqrt". Its Stage-3 conclusion (odd chains block set-theoretic square roots) does not apply
  under homogeneity. Example: linear nilpotent `[[0,1],[0,0]]` has no linear square root but does have a functional one.
* Wording nits in the scout summary (they do not affect the verdict): the ℂˣ action is free on nonzero VECTORS, not on components,
  whose stabilisers are countable rather than trivial. The probe proves each orbit of components is infinite, which is all
  the `#(S⊕S)=#S` pairing step needs. Uncountability is true but not what the probe proves.
* Consumer: `transferMatrix_positive_unconditional` (TransferMatrix.lean:825) applies the axiom; retiring it with the probe
  proof (~330 lines, kernel three) would not change that theorem's content. The honest fix is to strengthen the property
  (a linear / positive / self-adjoint A on L²).
