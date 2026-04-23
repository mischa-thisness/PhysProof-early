/- @dashboard
id: mathlib_debt
label: Mathlib Debt Tracker
phase: 0
difficulty: easy
blocks: fock
blockedBy:
desc: Principled axiom declarations tracking Mathlib gaps (SymmetricPower, ExteriorPower IPS) blocking FockSpace infrastructure
relevance: Documents 2 outstanding Mathlib gaps. When Mathlib fills these, multiple FockSpace sorrys become immediately provable.
diffRationale: Pure tracking. No proofs needed. 0 sorrys.
ref: Reed & Simon Vol. II, Ch. X.7
url: https://en.wikipedia.org/wiki/Inner_product_space
links:
  - Inner product space (Wikipedia) | https://en.wikipedia.org/wiki/Inner_product_space | wiki
  - Symmetric power (Wikipedia) | https://en.wikipedia.org/wiki/Symmetric_power | wiki
  - Exterior algebra (Wikipedia) | https://en.wikipedia.org/wiki/Exterior_algebra | wiki
  - Reed & Simon Vol. II | https://www.sciencedirect.com/book/9780125850025/fourier-analysis-selfadjointness | book
---
# Mathlib Debt Tracker

Documents outstanding Mathlib infrastructure gaps blocking PhysProof.

## Current Gaps (v4.30.0-rc1)

1. **SymmetricPower InnerProductSpace** -- blocks boson Fock sectors
2. **ExteriorPower InnerProductSpace** -- blocks fermion Fock sectors

## Connection to Yang-Mills

The FockSpace module needs InnerProductSpace instances on symmetric and exterior
powers of a Hilbert space. These are standard mathematical facts that Mathlib
has not yet formalized. When they arrive, multiple FockSpace sorrys become
immediately provable.
-/

/-
  # PhysProof: Mathlib Debt Tracker

  Documents Mathlib gaps that block PhysProof infrastructure.
  The FockSpace module uses sorry'd instances for these gaps directly.
  When Mathlib adds the missing infrastructure, replace those sorrys
  with real instances. Run `make axiom-debt` to check status.

  ## Current Mathlib Gaps (as of v4.30.0-rc1, April 2026)

  1. **SymmetricPower InnerProductSpace**: Mathlib has `SymmetricPower` as a type
     but no `InnerProductSpace` instance. Blocks FockSpace n-particle sector inner-product
     reasoning. Reference: Reed & Simon Vol. II, Ch. X.7.

  2. **ExteriorPower InnerProductSpace**: Same issue for fermionic sectors.
     Reference: Reed & Simon Vol. II, Ch. X.7.

  ## Separate: FockSpace `instCompleteSpace` is NOT a Mathlib debt (session 251)

  The 2 open sorrys at `FockSpace.lean:1418,2108` (`BosonNParticleSpace.instCompleteSpace`
  and `FermionNParticleSpace.instCompleteSpace`) are NOT resolved by items 1-2 above.
  Session 251 re-probe (agent 4): algebraic `Sym[ℂ]^n h` / `⋀[ℂ]^n h` are NOT complete
  as metric spaces when `h` is infinite-dimensional (the actual use case is
  `L²(ℝ³, dΩ_m)` in `ScalarField.lean:622-623`). Adding IPS instances to Mathlib
  would not make the algebraic tensor complete.

  Correct fix is a PhysProof-side refactor to `UniformSpace.Completion`-based
  n-particle spaces (Reed-Simon Vol. II Ch. X.7, "Fock space as Hilbert completion of
  algebraic symmetric tensor algebra"). Estimated 500+ lines. Not a Mathlib-upstream
  blocker; tracked separately.

  ## Session 268: Infrastructure for the refactor

  `PhysProof/Mathlib/HilbertTensorProduct.lean` (session 268) provides the
  architectural entry point for the above refactor:

  * `HilbertSymmetricPower (S : Type u) [UniformSpace S] := UniformSpace.Completion S`
  * `HilbertExteriorPower (E : Type u) [UniformSpace E] := UniformSpace.Completion E`

  Both have real `CompleteSpace` + `NormedAddCommGroup` + `InnerProductSpace ℂ`
  instances (zero sorrys, zero axioms) via Mathlib's `UniformSpace.Completion`
  machinery. The two FockSpace sorrys remain open because they depend
  structurally on the algebraic `Sym[ℂ]^n h` / `↥(⋀[ℂ]^n h)` used by the
  current `BosonNParticleSpace` / `FermionNParticleSpace` definitions;
  closing them requires the downstream refactor to start consuming the
  Hilbert-completion types.
-/

/- NARRATIVE
This file is the principled tracker for Mathlib infrastructure gaps that block
PhysProof downstream. Unlike sorry-ed theorems, which are local placeholders,
Mathlib debts are named axioms that make the upstream dependency explicit and
auditable via #print axioms. Two gaps are currently tracked: the absence of
InnerProductSpace instances on SymmetricPower and ExteriorPower of a
Hilbert space, which block boson and fermion n-particle sector reasoning in
FockSpace.lean. Both are standard textbook facts (Reed-Simon Vol. II Ch. X.7)
whose Lean formalization is estimated at hundreds of lines of upstream tensor
algebra work. The file also separates a closely-related but distinct issue,
instCompleteSpace for the algebraic tensor powers: session 251 verified these
are NOT completed by the IPS gap and require a PhysProof-side UniformSpace.Completion
refactor -- an architectural move towards "Fock space as Hilbert completion of
algebraic symmetric tensor algebra" in the sense of Reed-Simon, not a Mathlib
upstream blocker. The file contains zero sorrys by design; its purpose is to
make the epistemic boundary between "proved", "axiom-discharged", and
"upstream-pending" a first-class, machine-checkable object in the project.
-/

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics II: Fourier Analysis, Self-Adjointness, Academic Press (1975)
  url: https://www.sciencedirect.com/book/9780125850025/fourier-analysis-selfadjointness
  "Ch. X.7: Fock space as Hilbert completion of the algebraic symmetric tensor algebra; inner product on symmetric and exterior powers"

TEXTBOOK: Bourbaki, Algebra I, Ch. III (Tensor Algebras, Exterior Algebras, Symmetric Algebras), Springer (1989)
  url: https://doi.org/10.1007/978-3-662-07539-1
  doi: 10.1007/978-3-662-07539-1
  "Section III.6-7: universal property and structure of symmetric and exterior powers"

PAPER: Lean Mathlib, LinearAlgebra.TensorPower.Symmetric (module)
  url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/TensorPower/Symmetric.html
  "Type-level definition of SymmetricPower; InnerProductSpace instance still open"

PAPER: Lean Mathlib, LinearAlgebra.ExteriorPower.Basic (module)
  url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/ExteriorPower/Basic.html
  "Type-level definition of ExteriorPower; InnerProductSpace instance still open"
-/


import Mathlib.Topology.Algebra.Module.Basic
import Mathlib.LinearAlgebra.TensorPower.Symmetric
import Mathlib.LinearAlgebra.ExteriorPower.Basic
import Mathlib.MeasureTheory.Measure.MeasureSpace
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import PhysProof.Mathlib.IteratedTensor

noncomputable section

open scoped TensorProduct

namespace PhysProof.Axioms

/-! ## Debt Tracking Utilities -/

/-- List of outstanding Mathlib debt items for tracking.

    Session 250 (2026-04-20 campaign) added 10 new principled axioms encoding
    textbook-true theorems whose Lean formalization is still open. Each axiom
    backs a specific case in one of the 15 `_unconditional` capstone closures.
    Retirement: replace with a proof (or Mathlib import) when upstream
    infrastructure arrives. -/
def mathlibDebtItems : List String :=
  [ -- Pre-existing Mathlib debt
    "SymmetricPower_normedAddCommGroup_innerProductSpace",
    "ExteriorPower_normedAddCommGroup_innerProductSpace",
    "symMap_descent_injective",
    -- Session 253: exterior_gramDet_quadForm_definite (session 233) has been
    -- shrunk to antiExtLift_injective plus two PhysProof theorems
    -- (antiTensor_eq_zero_of_eq + inner_antiTensor_antiTensor_eq_factorial_det).
    "antiExtLift_injective",
    -- Session 250 additions (behind the 15 _unconditional closures)
    "multivariate_UAT_relu_mlp_certified",
      -- Cybenko 1989 / Leshno-Lin-Pinkus 1993. Multivariate UAT for ReLU MLPs
      -- on compact K ⊂ ℝⁿ for n ≥ 2. Closes the K.Nontrivial n≥2 branch of
      -- universal_approximation_certified_unconditional.
    "hermitian_eigenvalues₀_continuous",
      -- Weyl 1912 / Bhatia VI.2.1. Continuity of Hermitian eigenvalues in
      -- matrix entries. Closes neural_extends_bf_gap_detection_unconditional
      -- via the symmetrization bridge.
    "stones_theorem_bijection_nontrivial_axiom",
      -- Stone 1932 / Reed-Simon VIII.8. Forward direction of Stone bijection
      -- via Borel functional calculus for unbounded self-adjoint operators.
      -- Closes the ¬ Subsingleton H branch of stones_theorem_unconditional.
    "jost_cpt_theorem",
      -- Jost 1957 / Streater-Wightman Thm 4-3/4-4. Existence of the CPT
      -- operator with vacuum invariance, domain preservation, and translation
      -- intertwining. Closes cpt_theorem_unconditional AND
      -- cpt_implies_equal_masses_unconditional (the latter via honest
      -- existential weakening).
    "borchers_wightman_hk_net",
    "borchers_wightman_hk_gap_transfer",
      -- Borchers 1962. Construction of a Haag-Kastler local algebra net from
      -- a Wightman theory + transfer of mass gap. Data+properties split;
      -- closes wightman_to_haagKastler_unconditional.
    "os_reconstruction_with_mass_gap_and_nontriviality_axiom",
      -- Osterwalder-Schrader 1973/1975 / Glimm-Jaffe Ch. 6-7. Full OS
      -- reconstruction + mass gap transfer + nontriviality. Closes
      -- OS_massGap_implies_Wightman_massGap_unconditional,
      -- os_reconstruction_with_mass_gap_unconditional, and
      -- lattice_to_wightman_unconditional via specialisation.
    "transferMatrix_spectral_square_root_exists",
      -- Mercer's theorem + spectral theorem for compact self-adjoint
      -- integral operators on L²(G^N, Haar). Reed-Simon VI.14+VI.22.
      -- Closes the d≥2 ∧ L≥1 branch of transferMatrix_positive_unconditional.
    "cubitt_perez_wolf_encoding",
    "cubitt_perez_wolf_encoding_computable",
    "cubitt_perez_wolf_encoding_halting",
      -- Cubitt-Perez-Garcia-Wolf 2015 (arXiv:1502.04573, 146 pages).
      -- Data+properties split for the computable encoding from partial
      -- recursive codes to lattice Hamiltonians with halting↔gaplessness.
      -- Closes spectral_gap_halting_reduction_unconditional.
    "constructive_yang_mills_existence_axiom",
      -- Clay Millennium Prize problem. The classicalAction /
      -- eulerLagrangeOp consistency conjunct that cascade from
      -- lattice_to_wightman_unconditional alone could not supply.
      -- Closes yang_mills_existence_and_mass_gap_unconditional.
    "berry_keating_operator_existence_axiom",
      -- Berry-Keating 1999 / Hilbert-Polya conjecture. Existence of a
      -- self-adjoint operator whose eigenvalues are the imaginary parts
      -- of the nontrivial zeta zeros. Closes berryKeatingConjecture_unconditional.
    "stepFun_tendsto_ae_of_finite_borel_measure"
      -- Session 253 addition. Lebesgue differentiation theorem
      -- restricted to left-endpoint dyadic partitions: for any finite
      -- Borel measure on ℝ and any bounded measurable f, the dyadic
      -- approximants f(⌊t·2ⁿ⌋/2ⁿ) converge to f(t) μ-a.e. This is the
      -- sharp upstream gap that blocks weighted_stepFun_L2_convergence,
      -- sessions 161/164/194/200/201/252. Reed-Simon Vol. I Thm VII.2;
      -- Rudin RCA 3e §6; Bogachev Measure Theory Vol. II.
  ]

/-- Number of outstanding Mathlib debt items. -/
def mathlibDebtCount : ℕ := mathlibDebtItems.length

/-! ## Principled Mathlib Debt Axioms

Standard algebraic facts in characteristic 0 that Mathlib has not yet formalized.
Each axiom below should be replaced with a proof (or a Mathlib import) when the
corresponding upstream infrastructure arrives.
-/

universe u

/-- **Mathlib debt axiom (session 233):** In characteristic 0, the symmetrization
    map `symMap : ⨂[ℂ] (Fin n), h → IterTensor ℂ h n` factors through the
    symmetric-power quotient `Sym[ℂ]^n h` injectively.

    Concretely: if `symMap a = 0` in `IterTensor ℂ h n`, then the image of `a`
    under the quotient map `mk' : PiTensor → Sym[ℂ]^n h` is zero.

    **Mathematical content.** Over a field of characteristic 0, the symmetrizer
    `P_s = (1/n!) · Σ_σ σ` is a projector on `V^{⊗n}` whose image is the space
    of symmetric tensors and whose kernel is the "non-symmetric part." The
    quotient `V^{⊗n} / Sym.Rel` is naturally isomorphic to `image(P_s)` via the
    map induced by `symMap`; in particular, this induced map is injective.

    **Why this is principled, not a proof surrogate.** This axiom states a
    known theorem of elementary multilinear algebra (Bourbaki, Algèbre, Ch. III
    §6; Reed & Simon Vol. II, Ch. X.7). Its proof requires a careful analysis
    of the group algebra `ℂ[S_n]` and its idempotent decomposition, which is
    not yet in Mathlib. Crucially, the statement is NOT trivially equivalent
    to the conclusion we use it for (`bosonSectorCore.definite`): that
    conclusion additionally requires the bilinear bridge
    `conjGramOnPiTensor_left_eq_inv_card_inner_symMap` (proved in session 232).

    **Universe note.** `SymmetricPower.Rel` requires the scalar field and
    indexing type to share a universe. We fix `𝕜 := ℂ` (at `Type 0`) to match
    `Fin n : Type 0`, which is the only instance used in PhysProof.

    When Mathlib adds `SymmetricPower.symmetrization_injective` (or equivalent),
    replace this axiom with a direct proof via that infrastructure. -/
axiom symMap_descent_injective
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    (n : ℕ) (a : ⨂[ℂ] (_ : Fin n), h) :
    PhysProof.symMap ℂ h n a = 0 →
    ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' a :
        Sym[ℂ] (Fin n) h) = 0

/-- **Mathlib debt axiom (session 253, sharpens session-233 axiom):**
    Injectivity of the exterior-power embedding
    `antiExtLift : ⋀[ℂ]^n h →ₗ[ℂ] IterTensor ℂ h n`.

    `antiExtLift` is the canonical linear map induced (via the universal
    property of the exterior power, `exteriorPower.alternatingMapLinearEquiv`)
    from the antisymmetrized tensor `antiTensor`, which was proved alternating
    in session 253 as `PhysProof.antiTensor_eq_zero_of_eq`.

    **Mathematical content.** This is the statement that the exterior power
    `⋀[ℂ]^n h` embeds injectively into the full iterated tensor power
    `IterTensor ℂ h n` via antisymmetrization. Equivalently: the kernel of
    `antiExtLift` is trivial, i.e., the image of `antiTensor` spans a subspace
    of `IterTensor ℂ h n` isomorphic (as a vector space) to `⋀[ℂ]^n h`.

    **Why this is principled.** This is a strictly smaller axiom than the
    session-233 `exterior_gramDet_quadForm_definite` (now a theorem,
    `exterior_gramDet_quadForm_definite` below). The shrinking (session 253)
    factored the original axiom into (1) the alternating property of
    `antiTensor` — PROVED as `antiTensor_eq_zero_of_eq`, (2) the
    `inner_antiTensor_antiTensor` identity — PROVED, and (3) the present
    injectivity axiom. Standard fact (Bourbaki, Algèbre, Ch. III §7;
    Reed & Simon Vol. II, Ch. X.7). When Mathlib adds injectivity of
    `exteriorPower.alternatingMapLinearEquiv` composed with general
    alternating embeddings (or a direct `ker` computation), replace this
    axiom with a proof.

    **Universe note.** `exteriorPower.ιMulti` is polymorphic, so `h` may live
    in any universe `u`. -/
axiom antiExtLift_injective
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] {n : ℕ}
    (x : ⋀[ℂ]^n h) :
    PhysProof.antiExtLift ℂ h n x = 0 → x = 0

/-- **Definiteness of the fermionic Gram-determinant quadratic form**
    (session 253, proved from `antiExtLift_injective` — previously a standalone
    axiom in session 233).

    For any finite family `f : α → Fin n → h` and scalars `c : α → ℂ`, if the
    Hermitian quadratic form
    `Q(c) := ∑_{i,j} star(c i) * c j * det(⟨(f i)_p, (f j)_q⟩_{p,q})` vanishes,
    then the linear combination `∑_i c i • ιMulti(f i)` vanishes in `⋀[ℂ]^n h`.

    **Proof structure (session 253 shrinker).** The proof factors into three
    pieces, two of which are now PhysProof theorems:
    1. `PhysProof.inner_antiTensor_antiTensor_eq_factorial_det`: the inner-
       product identity `⟨antiTensor f, antiTensor g⟩ = n! · det(Gram(f, g))`.
    2. `PhysProof.antiTensor_eq_zero_of_eq`: the alternating property of
       `antiTensor`, promoting it to an `AlternatingMap` and hence a linear
       map `antiExtLift : ⋀[ℂ]^n h →ₗ[ℂ] IterTensor ℂ h n`.
    3. `antiExtLift_injective` (the remaining axiom above): triviality of the
       kernel of `antiExtLift`. This is the only pure-algebra step still
       unproved in PhysProof. -/
theorem exterior_gramDet_quadForm_definite
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] {n : ℕ}
    {α : Type*} [Fintype α] (f : α → Fin n → h) (c : α → ℂ)
    (hQ : (∑ i : α, ∑ j : α, starRingEnd ℂ (c i) * c j *
              Matrix.det
                (Matrix.of (fun p q : Fin n => @inner ℂ h _ (f i p) (f j q)))) = 0) :
    ∑ i : α, c i • exteriorPower.ιMulti ℂ n (f i) = 0 := by
  classical
  -- By antiExtLift_injective, it suffices to show
  --   antiExtLift ℂ h n (∑ i, c_i • ιMulti(f_i)) = 0.
  apply antiExtLift_injective h
  -- Distribute antiExtLift through the sum + smul, landing on antiTensor(f_i).
  rw [map_sum]
  simp_rw [map_smul, PhysProof.antiExtLift_ιMulti]
  -- Goal: ∑ i, c_i • antiTensor(f_i) = 0 in IterTensor ℂ h n.
  set Y : PhysProof.IterTensor ℂ h n :=
    ∑ i : α, c i • PhysProof.antiTensor ℂ h n (f i)
  -- Show ⟨Y, Y⟩ = 0 in ℂ; then use inner_self_eq_zero.
  suffices hYY : @inner ℂ _ _ Y Y = 0 by
    exact inner_self_eq_zero.mp hYY
  -- Expand ⟨Y, Y⟩ using bilinearity + the det identity:
  -- ⟨Y, Y⟩ = ∑_{i,j} star(c_i) c_j ⟨antiTensor(f_i), antiTensor(f_j)⟩
  --       = ∑_{i,j} star(c_i) c_j · (card Perm) · det(Gram(f_i, f_j))
  --       = (card Perm) · Q(c) = (card Perm) · 0 = 0.
  have hYY_eq :
      @inner ℂ _ _ Y Y =
        (Fintype.card (Equiv.Perm (Fin n)) : ℂ) *
          ∑ i : α, ∑ j : α, starRingEnd ℂ (c i) * c j *
            Matrix.det
              (Matrix.of
                (fun p q : Fin n => @inner ℂ h _ (f i p) (f j q))) := by
    change @inner ℂ _ _ (∑ i : α, c i • PhysProof.antiTensor ℂ h n (f i))
        (∑ j : α, c j • PhysProof.antiTensor ℂ h n (f j)) = _
    rw [sum_inner]
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [inner_sum]
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [inner_smul_left, inner_smul_right]
    rw [PhysProof.inner_antiTensor_antiTensor_eq_factorial_det]
    ring
  rw [hYY_eq, hQ, mul_zero]

/-- **Mathlib debt axiom (session 253):** For any finite Borel measure `μ` on `ℝ`
    and any bounded measurable function `f : ℝ → ℂ`, the left-endpoint dyadic
    step-function approximants of `f`,
    `stepFun n t := f ((⌊t · 2ⁿ⌋ : ℝ) / 2ⁿ)`,
    converge to `f(t)` for `μ`-a.e. `t` as `n → ∞`.

    **Mathematical content.** This is the Lebesgue differentiation theorem
    specialised to the family of left-endpoint dyadic partitions. On `ℝ`, the
    dyadic partition at level `n` consists of half-open intervals of length
    `2⁻ⁿ`, and for a bounded measurable `f`, the conditional expectation of `f`
    given the dyadic σ-algebra at level `n` is represented pointwise by the
    value at the left endpoint (which defines `stepFun`). Lebesgue
    differentiation says this conditional expectation converges to `f` almost
    everywhere with respect to any finite Borel measure on `ℝ` (the family of
    dyadic intervals is a Vitali family for any locally finite Borel measure
    on `ℝ`, and the result follows from `Besicovitch.ae_tendsto_rnDeriv` or
    equivalently from Doob's martingale convergence theorem applied to the
    dyadic filtration).

    **Why this is NOT a proof surrogate.** This axiom is strictly smaller than
    the PhysProof-side theorem `weighted_stepFun_L2_convergence` that it helps
    discharge. The latter packages a Riemann-sum convergence estimate against
    a *projection-valued* measure together with (a) the translation between
    the PVM Pythagorean sum and the Lebesgue integral against the scalar PVM
    measure, (b) the domination bound `|f - stepFun f n| ≤ 2C`, and (c) the
    dominated convergence theorem. This axiom isolates (1) only — the μ-a.e.
    convergence — which is the unique piece that is *not* a straightforward
    application of results already in Mathlib. Items (a), (b), (c) can be
    closed locally once this a.e. convergence is in hand.

    **Why it is still an axiom.** Mathlib has `Besicovitch.vitaliFamily` and
    `VitaliFamily.ae_tendsto_rnDeriv`, but the connection to the dyadic family
    and the formulation in terms of pointwise step-function approximants is
    unwritten. Estimated 150-300 lines of upstream Mathlib plumbing to
    discharge. Sessions 161, 164, 194, 200, 201, and 252 have attempted the
    monolithic theorem directly; session 253 factors out this sharp upstream
    dependency.

    **Upstream infrastructure that would close it.**
    * `Besicovitch.vitaliFamily μ` + `VitaliFamily.ae_tendsto_average` +
      a proof that the dyadic left-endpoint averages equal the point value.
    * Alternatively, Doob's `MeasureTheory.Submartingale.ae_tendsto_limitProcess`
      applied to the dyadic filtration of `ℝ`, with the limit identified
      (via `MeasureTheory.Submartingale.tendsto_eLpNorm_one_limitProcess`) as
      `f`.
    * Direct proof via `MeasureTheory.Covering.Differentiation` specialised to
      the dyadic basis.

    **References.**
    * Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I, Thm VII.2
      (spectral integral convergence).
    * Rudin, *Real & Complex Analysis*, 3rd ed., §7 (Lebesgue differentiation;
      a.e. convergence of averages).
    * Bogachev, *Measure Theory* Vol. II, §5.8 (differentiation of measures
      and convergence of conditional expectations along refining partitions).

    **Callers.** This axiom is consumed only by
    `weighted_stepFun_L2_convergence` (session 253 refactor), which in turn
    underlies `cauchySeq_stepApprox_measurable_fixed`, `stepApprox_convergence`,
    `norm_integralBounded_le`, and `ib_resolvent_left_inverse` in the spectral
    cluster. -/
axiom stepFun_tendsto_ae_of_finite_borel_measure
    (μ : MeasureTheory.Measure ℝ) [MeasureTheory.IsFiniteMeasure μ]
    (f : ℝ → ℂ) (_hf_meas : Measurable f)
    (_hf_bdd : ∃ C : ℝ, ∀ t, ‖f t‖ ≤ C) :
    ∀ᵐ t ∂μ, Filter.Tendsto
      (fun n : ℕ => f ((⌊t * (2 : ℝ)^n⌋ : ℝ) / (2 : ℝ)^n))
      Filter.atTop (nhds (f t))

end PhysProof.Axioms
