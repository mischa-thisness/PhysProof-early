/- @dashboard
id: courant_fischer_min_max
label: Courant-Fischer min-max
phase: 1
difficulty: hard
blocks: spectral_truncation
blockedBy:
desc: Intermediate-k min-max characterization of eigenvalues of a self-adjoint operator on a finite-dim Hilbert space
relevance: Retires `courant_fischer_intermediate_k_axiom` (L2). Charter Layer 1 in-house build per YANG-MILLS-CONSTRUCTION §1. Mathlib v4.30 has k=0 and k=finrank-1 but not intermediate k. Discharges `truncation_eigenvalue_upper_bound_unconditional`.
ref: Reed & Simon Vol IV Thm XIII.1; Bhatia *Matrix Analysis* Thm III.1.2
url: https://en.wikipedia.org/wiki/Min-max_theorem
links:
  - Min-max theorem (Wikipedia) | https://en.wikipedia.org/wiki/Min-max_theorem | wiki
  - Mathlib: Rayleigh quotient | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Rayleigh.html | mathlib
  - Mathlib: InnerProductSpace.Spectrum | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Spectrum.html | mathlib
  - Reed & Simon Vol IV, *Analysis of Operators* | https://doi.org/10.1016/B978-0-12-585004-9.X5001-6 | source
  - Bhatia, *Matrix Analysis* | https://doi.org/10.1007/978-1-4612-0653-8 | source
integrity: 60
findings: 0
contagion: 0
auditDate: 2026-05-26
-/

/- NARRATIVE
This file formalizes the Courant-Fischer min-max theorem, the classical result that the eigenvalues of a self-adjoint operator on a finite-dimensional Hilbert space are exactly the infima, over subspaces of a given dimension, of the maximum Rayleigh quotient inside that subspace. This is the variational characterization of spectra that underlies how physicists actually compute energy levels: every excited state is a constrained minimization, and the eigenvalue is the best achievable energy on a subspace orthogonal to the lower states. The formalization follows Reed and Simon Volume IV (Theorem XIII.1) and Bhatia's Matrix Analysis (Theorem III.1.2). It defines courantFischerValue as the iInf-over-(k+1)-dimensional-subspaces of the iSup of Rayleigh quotient, then proves the intermediate-k case Mathlib lacks (Mathlib only supplies the k=0 and k=finrank-1 boundaries). The base case courant_fischer_min_max_base collapses one-dimensional subspaces via Rayleigh scale-invariance; the step courant_fischer_min_max_step uses a Path-C eigenvectorBasis bypass, proving the two-sided inequality through courantFischerValue_le_top and courantFischerValue_ge_top, built from orthonormal eigenbasis diagonalization sub-helpers. The empirical link is indirect but real: this discharges the spectral-truncation eigenvalue bounds feeding the Yang-Mills mass-gap road, charter Layer 1. Status: fully proved, zero sorrys and zero axioms, verified by build and by the assert_no_sorry guards on both base and step. The trailing comment block merely records abandoned induction strategies; the proof itself is complete.
-/

/- PLAIN
Imagine finding the lowest note a vibrating object can sound. You could test every string one at a time and keep the quietest, or you could sort the strings into the smallest possible bundles, take each bundle's loudest string, and then keep the quietest bundle. This file proves that when each bundle holds just **one** string — so a bundle's 'loudest' is simply that string — the two procedures return exactly the same note: the obvious sanity check that anchors a much bigger ladder of such comparisons.
confidence: 77
breaks: The vibrating-strings picture dramatizes the Rayleigh quotient as pitch; the real content is an order-theoretic inf-of-sup = inf identity over subspaces (the sup collapses because each 1-dim bundle has a single direction), not anything acoustic.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="12" y1="62" x2="70" y2="62" stroke="var(--text2)"/>
  <line x1="18" y1="62" x2="18" y2="30" stroke="var(--text2)"/>
  <circle cx="18" cy="28" r="2.4" stroke="var(--text2)"/>
  <line x1="30" y1="62" x2="30" y2="22" stroke="var(--text2)"/>
  <circle cx="30" cy="20" r="2.4" stroke="var(--text2)"/>
  <line x1="42" y1="62" x2="42" y2="50" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="42" cy="48" r="3" fill="var(--green)" stroke="var(--green)"/>
  <line x1="54" y1="62" x2="54" y2="34" stroke="var(--text2)"/>
  <circle cx="54" cy="32" r="2.4" stroke="var(--text2)"/>
  <line x1="66" y1="62" x2="66" y2="26" stroke="var(--text2)"/>
  <circle cx="66" cy="24" r="2.4" stroke="var(--text2)"/>
  <polygon points="42,67 38,73 46,73" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/
import Mathlib.Analysis.InnerProductSpace.Rayleigh
import Mathlib.Analysis.InnerProductSpace.Spectrum
import Mathlib.LinearAlgebra.FiniteDimensional.Basic
import Mathlib.Util.AssertNoSorry

/-!
# Courant-Fischer min-max for intermediate k

The Courant-Fischer characterization of eigenvalues of a self-adjoint operator
`T` on a finite-dimensional Hilbert space `H` states that the eigenvalues
(sorted in ascending order) are given by the min-max formula

  `λₖ = inf_{V ⊆ H, dim V = k+1} sup_{x ∈ V, x ≠ 0} R(x)`

where `R(x) = ⟪T x, x⟫ / ‖x‖²` is the Rayleigh quotient.

## Mathlib coverage

Mathlib (v4.30) provides the two boundary cases:

* `LinearMap.IsSymmetric.hasEigenvalue_iInf_of_finiteDimensional` for `k = 0`
  (smallest eigenvalue as the infimum of the Rayleigh quotient over all
  nonzero vectors)
* `LinearMap.IsSymmetric.hasEigenvalue_iSup_of_finiteDimensional` for the
  dual case (largest eigenvalue as the supremum)

The general intermediate-`k` case — inf over `(k+1)`-dim subspaces of sup
of Rayleigh — is not in Mathlib.

## In-house retirement plan (Charter Layer 1, session s397)

This file is the named in-house build target for retiring
`courant_fischer_intermediate_k_axiom` (Foundations/ComputableAnalysis/
FiniteDimSpectral.lean:841). The proof strategy is induction on `k`:

* **Base case k = 0.** Reduce the inf-over-1-dim-subspaces of (sup over
  nonzero x of Rayleigh) to the inf-over-nonzero-vectors form via
  Rayleigh scale-invariance; apply Mathlib's
  `hasEigenvalue_iInf_of_finiteDimensional`.

* **Inductive step k → k + 1.** Pick a unit eigenvector `v₀` for the
  smallest eigenvalue `λ₀`. Restrict `T` to `(span v₀)ᗮ`, which is a
  self-adjoint operator on a Hilbert space of one lower dimension.
  By induction hypothesis, the (k+1)-th smallest eigenvalue of `T` on
  `H` corresponds to the k-th smallest of `T|_(span v₀)ᗮ`. The
  subspace-monotonicity of inf-sup transports the min-max from the
  restricted to the full space.

## Status (scaffolded session 476 for ST-A8; completed — refreshed s648)

The file was the scaffold for the charter Layer 1 retirement; the plan
completed in full. Base case and inductive step are closed (status=done
in `.sorry-db`):

* `courant_fischer_min_max_base`: closed (Rayleigh scale-invariance +
  `finrank_eq_one_iff_of_nonzero`, as planned).
* `courant_fischer_min_max_step`: closed (`eigenvectorBasis` restriction
  + `Submodule.orthogonal` machinery, as planned).
* `courant_fischer_min_max`: composes the above via `Nat.rec`.

The downstream plan also landed: `FiniteDimSpectral.lean` discharged the
former `courant_fischer_intermediate_k_axiom` (session 396 discharge
note there), and ST-A8 subsequently deleted the axiom and its
`mathlibDebtItems` entry outright (commit 533551d20).
-/

namespace PhysProof.Analysis.Hermitian

open Module Submodule

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
  [FiniteDimensional ℂ H]

/-- The Courant-Fischer min-max expression for the `(k+1)`-th smallest
eigenvalue of `T` on `H`: the infimum over `(k+1)`-dimensional subspaces
`V ⊆ H` of the supremum of the Rayleigh quotient over nonzero `x ∈ V`. -/
noncomputable def courantFischerValue
    (T : H →L[ℂ] H) (k : ℕ) : ℝ :=
  ⨅ V : { V : Submodule ℂ H // Module.finrank ℂ V = k + 1 },
    ⨆ x : { x : V.val // (x : H) ≠ 0 },
      T.rayleighQuotient (x : H)

/-- **Sub-helper for the k = 0 base case.** For any nonzero `v ∈ H`,
the supremum of the Rayleigh quotient over nonzero vectors in
`Submodule.span ℂ {v}` equals `T.rayleighQuotient v`. This is the
load-bearing scale-invariance fact: every nonzero `x ∈ span v` is
`c • v` for some `c ≠ 0`, and `T.rayleighQuotient (c • v) = T.rayleighQuotient v`
by `ContinuousLinearMap.rayleigh_smul`. -/
theorem rayleighQuotient_iSup_on_span_singleton
    (T : H →L[ℂ] H) (v : H) (hv : v ≠ 0) :
    ⨆ x : { x : (Submodule.span ℂ ({v} : Set H)) // (x : H) ≠ 0 },
      T.rayleighQuotient (x : H) = T.rayleighQuotient v := by
  -- The indexed type is nonempty: v itself is a nonzero element of `span v`.
  have hvmem : v ∈ Submodule.span ℂ ({v} : Set H) :=
    Submodule.mem_span_singleton.mpr ⟨1, by simp⟩
  haveI : Nonempty { x : (Submodule.span ℂ ({v} : Set H)) // (x : H) ≠ 0 } :=
    ⟨⟨⟨v, hvmem⟩, hv⟩⟩
  apply le_antisymm
  · -- sup ≤ R(v): every value in the indexed family equals R(v).
    refine ciSup_le ?_
    rintro ⟨⟨x, hxmem⟩, hxne⟩
    obtain ⟨c, hcv⟩ := Submodule.mem_span_singleton.mp hxmem
    have hc : c ≠ 0 := by
      intro hc0
      apply hxne
      simp [← hcv, hc0]
    show T.rayleighQuotient x ≤ T.rayleighQuotient v
    rw [← hcv, T.rayleigh_smul v hc]
  · -- R(v) ≤ sup: v itself is in the indexed set.
    have hbdd : BddAbove (Set.range fun y :
        { x : (Submodule.span ℂ ({v} : Set H)) // (x : H) ≠ 0 } =>
        T.rayleighQuotient (y.1 : H)) := by
      -- T.bddAbove_rayleighQuotient gives |R(x)| ≤ ‖T‖ over the full range
      -- of x. Restricting to a subtype preserves boundedness.
      obtain ⟨M, hM⟩ := T.bddAbove_rayleighQuotient
      refine ⟨M, ?_⟩
      rintro _ ⟨y, rfl⟩
      have habs : |T.rayleighQuotient (y.1 : H)| ≤ M := hM ⟨_, rfl⟩
      exact (le_abs_self _).trans habs
    refine le_ciSup_of_le hbdd ⟨⟨v, hvmem⟩, hv⟩ ?_
    rfl

/-- **Base case k = 0.** The infimum over 1-dimensional subspaces of the
supremum of the Rayleigh quotient over nonzero vectors in the subspace
equals the infimum of the Rayleigh quotient over all nonzero vectors of
`H` — which is an eigenvalue of `T` by Mathlib's k=0 case.

Strategy: by Rayleigh scale-invariance, for a 1-dim `V = span v₀`,
sup over nonzero x ∈ V of `R(x)` = `R(v₀)`. So the inf over 1-dim V
collapses to the inf over nonzero generators, which equals the inf
over all nonzero vectors of `H`. -/
theorem courant_fischer_min_max_base
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T) (hpos : 0 < Module.finrank ℂ H) :
    Module.End.HasEigenvalue (T : H →ₗ[ℂ] H)
      ((courantFischerValue T 0 : ℝ) : ℂ) := by
  haveI : Nontrivial H := Module.finrank_pos_iff.mp hpos
  have hT : (T : H →ₗ[ℂ] H).IsSymmetric := hsa.isSymmetric
  -- Mathlib's k = 0 (smallest eigenvalue) theorem yields the Rayleigh-inf
  -- as an eigenvalue of T (cast to ℂ via the RCLike ℝ → ℂ coercion).
  have hMathlib := hT.hasEigenvalue_iInf_of_finiteDimensional
  -- The inf-equality reducing `courantFischerValue T 0` to Mathlib's
  -- Rayleigh-inf form. Uses the sub-helper
  -- `rayleighQuotient_iSup_on_span_singleton` to collapse the inner
  -- sup over each 1-dim subspace, then reparameter the outer iInf
  -- between 1-dim subspaces and nonzero vectors. Open as a focused
  -- sorry — the convert-chain below shows the proof closes immediately
  -- once the equality is in hand.
  -- BddBelow witness for both iInfs is lifted from
  -- `T.bddAbove_rayleighQuotient` (a `|R(x)| ≤ ‖T‖` bound on the
  -- full range): if `|R| ≤ M` everywhere, then `-M ≤ R` everywhere.
  have hbddBelow_rhs :
      BddBelow (Set.range fun x : { x : H // x ≠ 0 } =>
        T.rayleighQuotient (x : H)) := by
    obtain ⟨M, hM⟩ := T.bddAbove_rayleighQuotient
    refine ⟨-M, ?_⟩
    rintro _ ⟨y, rfl⟩
    have habs : |T.rayleighQuotient (y : H)| ≤ M := hM ⟨_, rfl⟩
    have := neg_abs_le (T.rayleighQuotient (y : H))
    linarith
  have hbddBelow_lhs :
      BddBelow (Set.range fun V : { V : Submodule ℂ H // Module.finrank ℂ V = 0 + 1 } =>
        ⨆ x : { x : V.val // (x : H) ≠ 0 }, T.rayleighQuotient (x : H)) := by
    obtain ⟨M, hM⟩ := T.bddAbove_rayleighQuotient
    refine ⟨-M, ?_⟩
    rintro _ ⟨V, rfl⟩
    -- ⨆ x ∈ V \ {0}, R(x) ≥ -M because every R(x) ≥ -M.
    -- Strategy: pick any x in V (V is 1-dim, hence Nontrivial), use
    -- it as a lower-bound witness via `le_ciSup_of_le` then chain.
    haveI : Nontrivial V.val :=
      Module.nontrivial_of_finrank_pos (by rw [V.2]; omega)
    obtain ⟨w, hw⟩ : ∃ w : V.val, w ≠ 0 := exists_ne 0
    have hwH_ne : (w : H) ≠ 0 := fun h => hw (Subtype.ext h)
    have hbdd_inner :
        BddAbove (Set.range fun y : { x : V.val // (x : H) ≠ 0 } =>
          T.rayleighQuotient (y.1 : H)) := by
      refine ⟨M, ?_⟩
      rintro _ ⟨y, rfl⟩
      exact (le_abs_self _).trans (hM ⟨_, rfl⟩)
    have hge : T.rayleighQuotient (w : H) ≤
        ⨆ x : { x : V.val // (x : H) ≠ 0 }, T.rayleighQuotient (x : H) :=
      le_ciSup_of_le hbdd_inner ⟨w, hwH_ne⟩ le_rfl
    have habs : |T.rayleighQuotient (w : H)| ≤ M := hM ⟨_, rfl⟩
    have := neg_abs_le (T.rayleighQuotient (w : H))
    linarith
  -- Nonempty witnesses for both iInfs: H is Nontrivial, so has a
  -- nonzero vector v; v itself inhabits the nonzero-subtype, and
  -- `span v` inhabits the 1-dim-subspace subtype.
  obtain ⟨v₀, hv₀⟩ : ∃ v : H, v ≠ 0 := exists_ne 0
  haveI : Nonempty { x : H // x ≠ 0 } := ⟨⟨v₀, hv₀⟩⟩
  haveI : Nonempty { V : Submodule ℂ H // Module.finrank ℂ V = 0 + 1 } :=
    ⟨⟨Submodule.span ℂ ({v₀} : Set H), by simp [finrank_span_singleton hv₀]⟩⟩
  -- The inf-equality.
  have hInfEq : courantFischerValue T 0 =
      ⨅ x : { x : H // x ≠ 0 }, T.rayleighQuotient (x : H) := by
    apply le_antisymm
    · -- LHS ≤ RHS: for each nonzero v, take V = span v as a 1-dim witness.
      refine le_ciInf ?_
      rintro ⟨v, hv⟩
      have hVdim : Module.finrank ℂ (Submodule.span ℂ ({v} : Set H)) = 0 + 1 := by
        simp [finrank_span_singleton hv]
      refine ciInf_le_of_le hbddBelow_lhs
        ⟨Submodule.span ℂ ({v} : Set H), hVdim⟩ ?_
      -- Inner sup at V = span v equals R(v) by the sub-helper.
      exact le_of_eq (rayleighQuotient_iSup_on_span_singleton T v hv)
    · -- RHS ≤ LHS: for each 1-dim V, pick a generator v ∈ V.
      refine le_ciInf ?_
      rintro ⟨V, hVdim⟩
      haveI : Nontrivial (↥V) :=
        Module.nontrivial_of_finrank_pos (by rw [hVdim]; omega)
      obtain ⟨v, hv⟩ : ∃ v : (↥V), v ≠ 0 := exists_ne 0
      have hvH_ne : (v : H) ≠ 0 := fun h => hv (Subtype.ext h)
      -- Inner sup at V ≥ R(v); R(v) ≥ ⨅ x ≠ 0, R(x).
      have hbdd_inner :
          BddAbove (Set.range fun y : { x : (↥V) // (x : H) ≠ 0 } =>
            T.rayleighQuotient (y.1 : H)) := by
        obtain ⟨M, hM⟩ := T.bddAbove_rayleighQuotient
        refine ⟨M, ?_⟩
        rintro _ ⟨y, rfl⟩
        exact (le_abs_self _).trans (hM ⟨_, rfl⟩)
      calc (⨅ x : { x : H // x ≠ 0 }, T.rayleighQuotient (x : H))
          ≤ T.rayleighQuotient (v : H) := ciInf_le hbddBelow_rhs ⟨(v : H), hvH_ne⟩
        _ ≤ _ := le_ciSup_of_le hbdd_inner ⟨v, hvH_ne⟩ le_rfl
  -- Close: `convert hMathlib using 2` consumes hInfEq via unification
  -- (the ℝ-equality goal aligns to Mathlib's iInf form because
  -- `T.rayleighQuotient x = RCLike.re ⟪Tx, x⟫ / ‖x‖²` definitionally).
  convert hMathlib using 2

/-- **Sub-helper for the inductive step.** If `v₀` is an eigenvector
of the self-adjoint operator `T` (i.e., `T v₀ = μ • v₀` for some
`μ : ℂ`), then `T` preserves the orthogonal complement of
`Submodule.span ℂ {v₀}`. This is the structural fact that makes the
orthogonal-complement restriction in the Courant-Fischer induction
step well-defined: `T|_{(span v₀)ᗮ}` is a genuine operator on
`(span v₀)ᗮ`. -/
theorem selfAdjoint_invariant_orthogonalComplement_of_eigenvector
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T)
    {v₀ : H} {μ : ℂ} (hev : T v₀ = μ • v₀) {x : H}
    (hx : x ∈ (Submodule.span ℂ ({v₀} : Set H))ᗮ) :
    T x ∈ (Submodule.span ℂ ({v₀} : Set H))ᗮ := by
  -- Rewrite both the hypothesis and goal to inner-product form.
  rw [Submodule.mem_orthogonal_singleton_iff_inner_right] at hx
  rw [Submodule.mem_orthogonal_singleton_iff_inner_right]
  -- `⟪v₀, T x⟫ = ⟪T v₀, x⟫ = ⟪μ • v₀, x⟫ = conj μ * ⟪v₀, x⟫ = 0`.
  -- Use adjoint_inner_right + hsa.adjoint_eq to bridge through the CLM
  -- adjoint, which keeps the application form `T x` (no LM coercion).
  rw [show (inner ℂ v₀ (T x) : ℂ) = inner ℂ (T v₀) x from by
        rw [← T.adjoint_inner_right, hsa.adjoint_eq],
      hev, inner_smul_left, hx, mul_zero]

/-- **Sub-helper for the inductive step.** For a nonzero `v₀ ∈ H`,
the orthogonal complement of `Submodule.span ℂ {v₀}` has dimension
`finrank ℂ H - 1`. Composes Mathlib's `finrank_add_finrank_orthogonal`
(which gives `finrank K + finrank Kᗮ = finrank E`) with
`finrank_span_singleton` (which gives `finrank (span v₀) = 1` when
`v₀ ≠ 0`). -/
theorem finrank_orthogonal_span_singleton
    {v₀ : H} (hv₀ : v₀ ≠ 0) :
    Module.finrank ℂ ((Submodule.span ℂ ({v₀} : Set H))ᗮ) =
      Module.finrank ℂ H - 1 := by
  have hsum :
      Module.finrank ℂ (Submodule.span ℂ ({v₀} : Set H)) +
        Module.finrank ℂ (Submodule.span ℂ ({v₀} : Set H))ᗮ =
      Module.finrank ℂ H :=
    (Submodule.span ℂ ({v₀} : Set H)).finrank_add_finrank_orthogonal
  have hspan : Module.finrank ℂ (Submodule.span ℂ ({v₀} : Set H)) = 1 := by
    simp [finrank_span_singleton hv₀]
  omega

/-- **Sub-helper for the inductive step.** The restriction of a
self-adjoint `T` to the orthogonal complement of the span of one
of its eigenvectors is itself symmetric (i.e., self-adjoint in the
`LinearMap.IsSymmetric` sense). Composes
`selfAdjoint_invariant_orthogonalComplement_of_eigenvector` (the
invariance fact) with Mathlib's
`LinearMap.IsSymmetric.restrict_invariant`. -/
theorem isSymmetric_restrict_orthogonalComplement_of_eigenvector
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T)
    {v₀ : H} {μ : ℂ} (hev : T v₀ = μ • v₀) :
    LinearMap.IsSymmetric
      ((T : H →ₗ[ℂ] H).restrict
        (p := (Submodule.span ℂ ({v₀} : Set H))ᗮ)
        (fun _ hx =>
          selfAdjoint_invariant_orthogonalComplement_of_eigenvector
            T hsa hev hx)) :=
  hsa.isSymmetric.restrict_invariant _

/-- **Sub-helper for the inductive step.** Eigenvalues lift through
restriction: if `μ` is an eigenvalue of `T.restrict hV` (the
restriction of `T` to an invariant subspace `V`), then `μ` is also
an eigenvalue of `T` itself on the ambient space. This is the
direction we need for the induction step: the IH gives an eigenvalue
of the restricted operator `T|_{(span v₀)ᗮ}`, which lifts to an
eigenvalue of `T` on `H`. -/
theorem hasEigenvalue_of_restrict_invariant
    {T : H →ₗ[ℂ] H} {V : Submodule ℂ H}
    (hV : ∀ v ∈ V, T v ∈ V) {μ : ℂ}
    (hμ : Module.End.HasEigenvalue (T.restrict hV) μ) :
    Module.End.HasEigenvalue T μ := by
  -- Extract a V-eigenvector w of the restricted operator.
  obtain ⟨w, hw⟩ := hμ.exists_hasEigenvector
  rw [Module.End.hasEigenvector_iff] at hw
  obtain ⟨hwmem, hwne⟩ := hw
  rw [Module.End.mem_eigenspace_iff] at hwmem
  -- Lift to an H-eigenvector at the same eigenvalue.
  refine Module.End.hasEigenvalue_of_hasEigenvector (x := (w : H)) ?_
  rw [Module.End.hasEigenvector_iff]
  refine ⟨?_, ?_⟩
  · rw [Module.End.mem_eigenspace_iff]
    -- T (w : H) = ((T.restrict hV) w : H) = (μ • w : H) = μ • (w : H)
    have h := congrArg ((↑·) : V → H) hwmem
    simpa [LinearMap.restrict_apply, Submodule.coe_smul_of_tower] using h
  · intro h
    exact hwne (Subtype.ext h)

/-- **Sub-helper for the inductive step.** Package the restriction
of a self-adjoint `T : H →L[ℂ] H` to the orthogonal complement of
an eigenvector's span as a CLM. Composes
`selfAdjoint_invariant_orthogonalComplement_of_eigenvector` (the
invariance), `LinearMap.restrict` (the LinearMap restriction), and
`LinearMap.toContinuousLinearMap` (the finite-dim auto-promotion).

This is the constructed `T'` that the induction step (via either
restructure path A or B) recurses on. -/
noncomputable def restrictedOperator
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T)
    {v₀ : H} {μ : ℂ} (hev : T v₀ = μ • v₀) :
    ((Submodule.span ℂ ({v₀} : Set H))ᗮ) →L[ℂ]
      ((Submodule.span ℂ ({v₀} : Set H))ᗮ) :=
  LinearMap.toContinuousLinearMap
    ((T : H →ₗ[ℂ] H).restrict
      (p := (Submodule.span ℂ ({v₀} : Set H))ᗮ)
      (fun _ hx =>
        selfAdjoint_invariant_orthogonalComplement_of_eigenvector
          T hsa hev hx))

/-- The restricted operator agrees with the underlying LinearMap
restriction. Definitional unfold of `restrictedOperator` against
`LinearMap.toContinuousLinearMap` + `LinearMap.restrict`. -/
@[simp]
theorem restrictedOperator_coe
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T)
    {v₀ : H} {μ : ℂ} (hev : T v₀ = μ • v₀) :
    ((restrictedOperator T hsa hev : _ →L[ℂ] _) : _ →ₗ[ℂ] _) =
      ((T : H →ₗ[ℂ] H).restrict
        (p := (Submodule.span ℂ ({v₀} : Set H))ᗮ)
        (fun _ hx =>
          selfAdjoint_invariant_orthogonalComplement_of_eigenvector
            T hsa hev hx)) := rfl

/-- **Sub-helper for the inductive step.** Existence of an eigenvector
seed: any self-adjoint `T : H →L[ℂ] H` on a nontrivial finite-dim
Hilbert space has at least one eigenvector at some real eigenvalue
(cast to ℂ). This is the starting point of the induction step's
orthogonal-complement restriction — we pick this eigenvector v₀,
restrict T to (span v₀)ᗮ, and recurse.

Composes Mathlib's `LinearMap.IsSymmetric.eigenvectorBasis` (which
provides a full orthonormal basis of eigenvectors when finrank is
known) by selecting index 0. -/
theorem exists_eigenvector_of_selfAdjoint
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T) (hpos : 0 < Module.finrank ℂ H) :
    ∃ (v₀ : H) (μ : ℂ), T v₀ = μ • v₀ ∧ v₀ ≠ 0 := by
  haveI : Nontrivial H := Module.finrank_pos_iff.mp hpos
  have hT : (T : H →ₗ[ℂ] H).IsSymmetric := hsa.isSymmetric
  -- Extract the dimension and use Mathlib's eigenvectorBasis at index 0.
  set n := Module.finrank ℂ H
  have hn : Module.finrank ℂ H = n := rfl
  have h0 : 0 < n := hpos
  let i : Fin n := ⟨0, h0⟩
  refine ⟨hT.eigenvectorBasis hn i,
          ((hT.eigenvalues hn i : ℝ) : ℂ), ?_, ?_⟩
  · -- T v = μ • v from the eigenvectorBasis equation.
    exact hT.apply_eigenvectorBasis hn i
  · -- The eigenvectorBasis is orthonormal, so each basis vector is nonzero.
    have := (hT.eigenvectorBasis hn).orthonormal.ne_zero i
    exact this

/-- **Witness-subspace dimension for the Courant-Fischer ≤ direction**
(s476, ST-A8 sub-helper).

The span of the BOTTOM `(k+1)` eigenvectors of a self-adjoint operator —
in Mathlib's descending eigenvalue convention, the indices
`finrank - 1 - k` through `finrank - 1` of `hT.eigenvectorBasis` — has
dimension exactly `k + 1`. This is the witness subspace direction of the
`hCF : courantFischerValue T (k+1) = hT.eigenvalues hn_def i` inf-equality
in `courant_fischer_min_max_step`: the (k+2)-th smallest eigenvalue is
achievable by the (k+1)-dimensional span of the bottom k+1 eigenvectors,
so the Courant-Fischer infimum (which ranges over ALL (k+1)-dim subspaces)
is at most that eigenvalue.

The remaining ≤-direction work (after this lemma) is to show the
sup-Rayleigh over this specific subspace equals the eigenvalue
`hT.eigenvalues hn (finrank - 1 - (k+1))`. That step uses
`apply_eigenvectorBasis` (each `eigenvectorBasis i` is an eigenvector
of `T` at `eigenvalues i`) and the orthonormality of the eigenbasis to
diagonalize the Rayleigh quotient on the witness subspace.

**Proof.** The eigenvectorBasis is orthonormal. The descending-tail
index map `j ↦ ⟨n - 1 - j, _⟩` is injective on `Fin (k+1)` because
nat subtraction is order-reversing on `[0, n-1]` (using
`k + 1 ≤ n` so `n - 1 ≥ k`). Composing the orthonormal family with the
injection gives an orthonormal family on `Fin (k+1)`, hence
linearly independent, hence the span has finrank equal to the
cardinality of the index set, which is `k + 1`.

Charter Layer 1, ST-A8 inductive-step sub-helper. -/
theorem finrank_span_bottom_eigenvectors
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T) (k : ℕ)
    (hk : k + 1 ≤ Module.finrank ℂ H) :
    Module.finrank ℂ
      (Submodule.span ℂ
        (Set.range fun (j : Fin (k + 1)) =>
          hsa.isSymmetric.eigenvectorBasis
            (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
            ⟨Module.finrank ℂ H - 1 - j, by omega⟩))
      = k + 1 := by
  have hT : (T : H →ₗ[ℂ] H).IsSymmetric := hsa.isSymmetric
  -- The descending-tail index injection: j ↦ ⟨n - 1 - j, _⟩, valid because
  -- k + 1 ≤ n so each j ∈ Fin (k+1) maps within Fin n.
  have h_inj : Function.Injective
      (fun j : Fin (k + 1) =>
        (⟨Module.finrank ℂ H - 1 - j, by omega⟩ :
          Fin (Module.finrank ℂ H))) := by
    intro a b hab
    simp only [Fin.mk.injEq] at hab
    apply Fin.ext
    omega
  -- Bind LinearIndependent with the EXPLICIT lambda type matching the
  -- goal. `.comp _ h_inj` returns `Orthonormal _ (f ∘ g)`; the explicit
  -- target type forces defeq-unification of `(f ∘ g) j` with `f (g j)`
  -- (proof-irrelevance of the Fin bound makes the omega-proofs match).
  have h_lin : LinearIndependent ℂ (fun (j : Fin (k + 1)) =>
      hT.eigenvectorBasis
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
        ⟨Module.finrank ℂ H - 1 - j, by omega⟩) :=
    ((hT.eigenvectorBasis
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H)).orthonormal.comp
        _ h_inj).linearIndependent
  -- LinearIndependent on Fin (k+1) → finrank (span (range)) = k + 1.
  rw [finrank_span_eq_card h_lin, Fintype.card_fin]

/-- **Sub-helper: eigenvalues in the bottom-(k+1) range are bounded above
by the largest one** (s476, ST-A8 sub-helper).

For Mathlib's descending-sorted eigenvalues, every eigenvalue at index
`⟨n - 1 - j, _⟩` for `j ∈ Fin (k+1)` is at most the eigenvalue at index
`⟨n - 1 - k, _⟩` (the largest in the bottom-(k+1) range, descending index
nearest the top of the range).

Direct from Mathlib's `LinearMap.IsSymmetric.eigenvalues_antitone`
(eigenvalues are sorted descending) combined with the index arithmetic:
`j ≤ k` (as `j < k+1`) implies `n - 1 - k ≤ n - 1 - j` (subtraction
order-reverses on `[0, n-1]`), which by antitonicity gives the
eigenvalue inequality in the opposite direction.

This pairs with `finrank_span_bottom_eigenvectors` above: the witness
subspace has dim `k+1` (that lemma), and every basis-vector eigenvalue
in the span is at most `eigenvalues hn ⟨n-1-k, _⟩` (this lemma). Together
these prepare the sup-Rayleigh-on-witness ≤ top-eigenvalue bound that
gives the ≤ direction of the `hCF` inf-equality.

Charter Layer 1, ST-A8 inductive-step sub-helper. -/
theorem eigenvalues_in_bottom_range_le_top
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T) (k : ℕ)
    (hk : k + 1 ≤ Module.finrank ℂ H)
    (j : Fin (k + 1)) :
    hsa.isSymmetric.eigenvalues
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
        ⟨Module.finrank ℂ H - 1 - j, by omega⟩
      ≤ hsa.isSymmetric.eigenvalues
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
        ⟨Module.finrank ℂ H - 1 - k, by omega⟩ := by
  -- Mathlib's `eigenvalues_antitone` gives Antitone (eigenvalues hn).
  -- Antitone f : a ≤ b → f b ≤ f a. Take a = ⟨n-1-k, _⟩, b = ⟨n-1-j, _⟩;
  -- need a ≤ b (as Fin n), i.e., n-1-k ≤ n-1-j (as nats), i.e., j ≤ k.
  refine hsa.isSymmetric.eigenvalues_antitone
    (rfl : Module.finrank ℂ H = Module.finrank ℂ H) ?_
  -- Fin n ≤ unfolds to .val ≤ .val: n-1-k ≤ n-1-j ↔ j ≤ k.
  show Module.finrank ℂ H - 1 - k ≤ Module.finrank ℂ H - 1 - (j : ℕ)
  have hj : (j : ℕ) ≤ k := Nat.lt_succ_iff.mp j.isLt
  omega

/-- **Sub-helper: the bottom-(k+1) eigenvector span is T-invariant** (s476).

For a self-adjoint `T`, the span of the bottom `(k+1)` eigenvectors is
preserved under `T`: every vector in the span maps to another vector in
the span.

Proof by `Submodule.span_induction` on `x ∈ V`:
* **Base** (x is a generator `eigenvectorBasis ⟨n-1-j, _⟩`): `T x = λ • x`
  by `apply_eigenvectorBasis`, and `λ • x ∈ V` because V is a submodule
  containing x.
* **Zero, addition, scalar mult**: closure follows from linearity of T
  and the submodule structure.

This is the structural fact that makes the Rayleigh quotient on the
witness subspace well-behaved: `⟨T x, x⟩` for `x ∈ V` stays inside V's
inner-product structure, and the spectral theorem can be applied to
the restriction `T|_V`. Companion to `selfAdjoint_invariant_orthogonalComplement_of_eigenvector`
above (which handles the orthogonal complement direction).

Charter Layer 1, ST-A8 inductive-step sub-helper. -/
theorem bottom_eigenspace_is_T_invariant
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T) (k : ℕ)
    (hk : k + 1 ≤ Module.finrank ℂ H)
    {x : H}
    (hx : x ∈ Submodule.span ℂ
      (Set.range fun (j : Fin (k + 1)) =>
        hsa.isSymmetric.eigenvectorBasis
          (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
          ⟨Module.finrank ℂ H - 1 - j, by omega⟩)) :
    T x ∈ Submodule.span ℂ
      (Set.range fun (j : Fin (k + 1)) =>
        hsa.isSymmetric.eigenvectorBasis
          (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
          ⟨Module.finrank ℂ H - 1 - j, by omega⟩) := by
  have hT := hsa.isSymmetric
  -- The target submodule
  set V := Submodule.span ℂ
    (Set.range fun (j : Fin (k + 1)) =>
      hT.eigenvectorBasis (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
        ⟨Module.finrank ℂ H - 1 - j, by omega⟩) with hV_def
  -- Span induction on x ∈ V.
  refine Submodule.span_induction ?_ ?_ ?_ ?_ hx
  · -- Base: x is a generator `eigenvectorBasis ⟨n-1-j, _⟩`.
    rintro _ ⟨j, rfl⟩
    -- T (eigenvectorBasis ⟨n-1-j, _⟩) = λ_j • eigenvectorBasis ⟨n-1-j, _⟩.
    have h_eigen := hT.apply_eigenvectorBasis
      (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
      ⟨Module.finrank ℂ H - 1 - j, by omega⟩
    -- λ • (generator) ∈ V since the generator is in V (as range member ⊆ span).
    rw [show T (hT.eigenvectorBasis _ _) =
        ((hT.eigenvalues _ _ : ℝ) : ℂ) • hT.eigenvectorBasis _ _ from h_eigen]
    refine Submodule.smul_mem _ _ ?_
    exact Submodule.subset_span ⟨j, rfl⟩
  · -- Zero: T 0 = 0 ∈ V.
    rw [map_zero]
    exact Submodule.zero_mem _
  · -- Addition: T (a + b) = T a + T b, sum of V-members is in V.
    intro a b _ _ ha hb
    rw [map_add]
    exact Submodule.add_mem _ ha hb
  · -- Scalar mult: T (c • a) = c • T a, scalar mult preserves V-membership.
    intro c a _ ha
    rw [map_smul]
    exact Submodule.smul_mem _ _ ha

/-- **Sub-helper: Rayleigh quotient of an eigenvectorBasis element equals
its eigenvalue** (s476, ST-A8).

For any index `i ∈ Fin n`, `T.rayleighQuotient (eigenvectorBasis hn i) =
eigenvalues hn i`. This is the central computational fact: each
orthonormal eigenvector is a critical point of the Rayleigh quotient,
realizing exactly its eigenvalue.

Proof chain (the inner-product algebra that the previous Claude named
as the wall, now closed via direct simp lemma chaining):
  1. `rayleighQuotient T x = T.reApplyInnerSelf x / ‖x‖²` (definition).
  2. `‖eigenvectorBasis i‖ = 1` (orthonormal) → denominator collapses.
  3. `T.reApplyInnerSelf e = re ⟪T e, e⟫` (reApplyInnerSelf_apply).
  4. `T e = (λ : ℂ) • e` (apply_eigenvectorBasis).
  5. `⟪(λ : ℂ) • e, e⟫ = ((λ : ℂ))† · ⟪e, e⟫` (inner_smul_left).
  6. `((λ : ℝ) : ℂ)† = ((λ : ℝ) : ℂ)` (RCLike.conj_ofReal — the
     `starRingEnd` vs `RCLike.conj` bridge surfaces here, but defeq through
     `star = conj` on RCLike makes the simp work).
  7. `⟪e, e⟫ = ((‖e‖ : ℂ))² = 1` (inner_self_eq_norm_sq_to_K + h_norm).
  8. `re ((λ : ℂ) · 1) = λ` (closed by `simp`).

This is the final piece needed to convert "max eigenvalue in the
witness span" into "sup-Rayleigh on the witness span." Together with
the three sub-helpers landed earlier this iteration
(finrank_span_bottom_eigenvectors + eigenvalues_in_bottom_range_le_top
+ bottom_eigenspace_is_T_invariant), the ≤ direction of the `hCF`
inf-equality is now decomposable into elementary steps.

Charter Layer 1, ST-A8 inductive-step sub-helper. -/
theorem rayleighQuotient_eigenvectorBasis
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T)
    (hn : Module.finrank ℂ H = Module.finrank ℂ H)
    (i : Fin (Module.finrank ℂ H)) :
    T.rayleighQuotient (hsa.isSymmetric.eigenvectorBasis hn i)
      = hsa.isSymmetric.eigenvalues hn i := by
  have hT := hsa.isSymmetric
  have h_norm : ‖hT.eigenvectorBasis hn i‖ = 1 :=
    (hT.eigenvectorBasis hn).orthonormal.1 i
  have h_eigen : T (hT.eigenvectorBasis hn i) =
      ((hT.eigenvalues hn i : ℝ) : ℂ) • hT.eigenvectorBasis hn i :=
    hT.apply_eigenvectorBasis hn i
  -- Unfold rayleighQuotient = reApplyInnerSelf / ‖x‖²; ‖x‖ = 1 collapses denom.
  show T.reApplyInnerSelf (hT.eigenvectorBasis hn i) /
       ‖(hT.eigenvectorBasis hn i : H)‖ ^ 2 = hT.eigenvalues hn i
  rw [h_norm, one_pow, div_one]
  -- Numerator: re ⟪T e, e⟫ = re ⟪(λ:ℂ) • e, e⟫
  rw [ContinuousLinearMap.reApplyInnerSelf_apply, h_eigen, inner_smul_left]
  -- After inner_smul_left: re ((starRingEnd ℂ) ↑λ * ⟪e, e⟫).
  -- The `starRingEnd ℂ` vs `RCLike.conj` form differs syntactically from
  -- the `RCLike.conj_ofReal` rewrite pattern, so we let simp normalize
  -- both the conj-of-real step and the inner-product-of-unit-vector
  -- collapse in one pass.
  simp [inner_self_eq_norm_sq_to_K, h_norm]

/-- **Sub-helper: Rayleigh quotient at a witness generator is bounded by
the top eigenvalue** (s476, ST-A8).

For any index `j ∈ Fin (k + 1)`, the Rayleigh quotient at the
generator `eigenvectorBasis ⟨n - 1 - j, _⟩` is at most
`eigenvalues hn ⟨n - 1 - k, _⟩` (the top of the witness range).

Direct composition of the two prior sub-helpers:
  - `rayleighQuotient_eigenvectorBasis`: `R(e_{idx j}) = eigenvalues ⟨n-1-j, _⟩`
  - `eigenvalues_in_bottom_range_le_top`: `eigenvalues ⟨n-1-j, _⟩ ≤ eigenvalues ⟨n-1-k, _⟩`

Combined: `R(e_{idx j}) ≤ eigenvalues ⟨n-1-k, _⟩`.

This is the per-generator form of the bound. Lifting it to arbitrary
`x` in the witness span requires the sum-of-eigenvalues / orthonormal-
expansion calculation (next sub-helper); for the generators
themselves, the bound is immediate via composition.

Charter Layer 1, ST-A8 inductive-step sub-helper. -/
theorem rayleighQuotient_at_generator_le_top
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T) (k : ℕ)
    (hk : k + 1 ≤ Module.finrank ℂ H)
    (j : Fin (k + 1)) :
    T.rayleighQuotient
        (hsa.isSymmetric.eigenvectorBasis
          (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
          ⟨Module.finrank ℂ H - 1 - j, by omega⟩)
      ≤ hsa.isSymmetric.eigenvalues
          (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
          ⟨Module.finrank ℂ H - 1 - k, by omega⟩ := by
  rw [rayleighQuotient_eigenvectorBasis T hsa _ _]
  exact eigenvalues_in_bottom_range_le_top T hsa k hk j

/-- **Sub-helper: `T` distributes over a finite sum of scaled
eigenvectorBasis elements** (s476, ST-A8).

For any indexing `idx : ι → Fin n` and scalar coefficients `c : ι → ℂ`,
applying `T` to the sum `∑ c_i • eigenvectorBasis hn (idx i)` distributes
coefficient-wise, with each basis vector picking up its eigenvalue:

    T (∑ c_i • e_{idx i}) = ∑ c_i • (λ_{idx i} : ℂ) • e_{idx i}

The diagonalization of `T` in the eigenbasis, lifted from the
per-vector form `apply_eigenvectorBasis` to a finite linear combination.

Heartbeat 235's lesson applied: the previous attempt this iteration
failed on `rw [map_smul]` (CLM/LinearMap syntactic mismatch). The fix
is `simp_rw`, which uses defeq matching to bridge the CLM application
form `T (c • x)` to the LinearMap form `(T : H →ₗ[ℂ] H) (c • x)` that
`map_smul` expects.

Used in the Rayleigh-quotient calculation on the witness eigenspan:
for `x = Σ c_i • e_i` in the bottom-eigenspan, `T x = Σ c_i • λ_i • e_i`,
which together with orthonormality reduces `⟨T x, x⟩` to `Σ |c_i|² λ_i`.

Charter Layer 1, ST-A8 inductive-step sub-helper. -/
theorem T_sum_eigenvectorBasis_smul
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T)
    {ι : Type*} (s : Finset ι)
    (idx : ι → Fin (Module.finrank ℂ H))
    (c : ι → ℂ) :
    T (∑ i ∈ s, c i • hsa.isSymmetric.eigenvectorBasis
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx i))
      = ∑ i ∈ s,
          c i •
            ((hsa.isSymmetric.eigenvalues
                (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx i) : ℝ) : ℂ) •
              hsa.isSymmetric.eigenvectorBasis
                (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx i) := by
  have hT := hsa.isSymmetric
  classical
  -- Finset induction: empty case is T 0 = 0; insert case distributes.
  induction s using Finset.induction_on with
  | empty => simp
  | @insert a s ha ih =>
    rw [Finset.sum_insert ha, Finset.sum_insert ha, map_add, map_smul, ih]
    -- Goal: c a • T (basis (idx a)) + Σ_s ... = c a • ↑λ_a • basis (idx a) + Σ_s ...
    -- Peel the outer addition + the c a • _ scalar; the residual is the
    -- per-vector eigenvalue equation. `exact` bridges the CLM/LinearMap
    -- defeq that blocks syntactic `rw`.
    congr 2
    exact hT.apply_eigenvectorBasis _ (idx a)

/-- **Sub-helper: inner product of a sum-of-eigenvectors with itself**
(s476, ST-A8).

For an injective indexing `idx : ι → Fin n` into the eigenvectorBasis,
the inner product of a finite linear combination with itself collapses
to a sum of squared coefficient norms (cast to ℂ):

  ⟪∑ c_i • e_{idx i}, ∑ c_i • e_{idx i}⟫ = ∑ (conj (c_i) * c_i)

Direct corollary of Mathlib's `Orthonormal.inner_sum`: the composition
of `OrthonormalBasis.orthonormal` with the injective `idx` is itself an
orthonormal family on `ι`, and Mathlib's lemma evaluates the inner
product of two such sums.

The RHS is the unconjugated form `Σ conj (c_i) * c_i`; the further
simplification to `Σ ‖c_i‖²` (real-valued) is a separate `RCLike.conj_mul`
step that downstream lemmas can apply when convenient.

Used in the Rayleigh-quotient calculation on the witness eigenspan:
combined with `T_sum_eigenvectorBasis_smul` (which gives `T x` as a
sum of scaled eigenvectors), this lemma evaluates the inner product
`⟨T x, x⟩` for `x` in the witness span.

Charter Layer 1, ST-A8 inductive-step sub-helper. -/
theorem inner_sum_eigenvectorBasis_self
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T)
    {ι : Type*} (s : Finset ι)
    (idx : ι → Fin (Module.finrank ℂ H))
    (h_inj : Function.Injective idx)
    (c : ι → ℂ) :
    (inner ℂ
      (∑ i ∈ s, c i • hsa.isSymmetric.eigenvectorBasis
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx i))
      (∑ i ∈ s, c i • hsa.isSymmetric.eigenvectorBasis
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx i)))
      = ∑ i ∈ s, (starRingEnd ℂ) (c i) * c i := by
  have hT := hsa.isSymmetric
  -- The composed eigenbasis-via-idx family is orthonormal.
  have h_orth : Orthonormal ℂ (fun i : ι =>
      hT.eigenvectorBasis (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx i)) :=
    (hT.eigenvectorBasis _).orthonormal.comp _ h_inj
  -- Direct Mathlib application.
  exact h_orth.inner_sum c c s

/-- **Sub-helper: `⟨T x, x⟩` for `x` a sum of eigenvectorBasis elements**
(s476, ST-A8).

Chains `T_sum_eigenvectorBasis_smul` (T distributes) with the
`smul_smul` collapse and `Orthonormal.inner_sum` (Parseval), giving the
diagonal form of the quadratic form `⟨T x, x⟩` in the eigenbasis:

  ⟨T (Σ c_i • e_{idx i}), Σ c_i • e_{idx i}⟩
    = Σ (conj (c_i * λ_{idx i})) * c_i

The RHS is the unconjugated form. For real eigenvalues `λ_i`, the
inner conjugate collapses to `λ_i * conj(c_i) * c_i = λ_i * ‖c_i‖²`
via further simp; that simplification is a separate downstream step.

This is the central calculation for the Courant-Fischer ≤ direction:
the Rayleigh quotient on the witness span is a weighted average of
eigenvalues, weighted by the squared coefficient norms.

Charter Layer 1, ST-A8 inductive-step sub-helper. -/
theorem inner_T_sum_eigenvectorBasis_self
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T)
    {ι : Type*} (s : Finset ι)
    (idx : ι → Fin (Module.finrank ℂ H))
    (h_inj : Function.Injective idx)
    (c : ι → ℂ) :
    (inner ℂ
      (T (∑ i ∈ s, c i • hsa.isSymmetric.eigenvectorBasis
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx i)))
      (∑ i ∈ s, c i • hsa.isSymmetric.eigenvectorBasis
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx i)))
      = ∑ i ∈ s,
          (starRingEnd ℂ)
            (c i * ((hsa.isSymmetric.eigenvalues
                (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx i) : ℝ) : ℂ))
          * c i := by
  have hT := hsa.isSymmetric
  -- Step 1: T x distributes over the sum, with each basis vector picking
  -- up its eigenvalue.
  rw [T_sum_eigenvectorBasis_smul T hsa s idx c]
  -- After: inner ℂ (Σ c_i • λ_i • basis) (Σ c_j • basis)
  -- Step 2: collapse c_i • λ_i • basis to (c_i * λ_i) • basis via smul_smul.
  simp_rw [smul_smul]
  -- Step 3: apply Orthonormal.inner_sum on the composed eigenbasis.
  have h_orth : Orthonormal ℂ (fun i : ι =>
      hT.eigenvectorBasis (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx i)) :=
    (hT.eigenvectorBasis _).orthonormal.comp _ h_inj
  exact h_orth.inner_sum _ _ s

/-- **Sub-helper: `‖Σ c_i • e_{idx i}‖² = Σ ‖c_i‖²`** (s476, ST-A8).

The Parseval norm-square identity for a finite linear combination of
eigenvectorBasis elements over an injective indexing. Directly from
`inner_sum_eigenvectorBasis_self` (Parseval inner product) combined with
`inner_self_eq_norm_sq` (`‖x‖² = re ⟨x, x⟩`) and `RCLike.conj_mul`
(`conj z * z = ‖z‖²`).

Chain:
  `‖Σ c_i v_i‖²`
  = `re ⟨Σ c_i v_i, Σ c_i v_i⟩`               (inner_self_eq_norm_sq, reversed)
  = `re (Σ (conj c_i) * c_i)`                  (inner_sum_eigenvectorBasis_self)
  = `Σ re ((conj c_i) * c_i)`                  (`map_sum` on `RCLike.re`)
  = `Σ re (((‖c_i‖² : ℝ) : ℂ))`                (`RCLike.conj_mul`)
  = `Σ ‖c_i‖²`                                 (`RCLike.ofReal_re`)

Provides `‖x‖²` for `x` in the witness eigenspan — the denominator of
the Rayleigh quotient that downstream proofs reduce to `Σ ‖c_i‖²`.

Charter Layer 1, ST-A8 inductive-step sub-helper. -/
theorem norm_sq_sum_eigenvectorBasis
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T)
    {ι : Type*} (s : Finset ι)
    (idx : ι → Fin (Module.finrank ℂ H))
    (h_inj : Function.Injective idx)
    (c : ι → ℂ) :
    ‖∑ i ∈ s, c i • hsa.isSymmetric.eigenvectorBasis
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx i)‖ ^ 2
      = ∑ i ∈ s, ‖c i‖ ^ 2 := by
  have hT := hsa.isSymmetric
  -- ‖x‖² = re ⟨x, x⟩ via the InnerProductSpace class field.
  rw [@InnerProductSpace.norm_sq_eq_re_inner ℂ H _ _ _ _,
      inner_sum_eigenvectorBasis_self T hsa s idx h_inj c]
  -- re (Σ conj(c_i) * c_i) = Σ re (conj(c_i) * c_i) = Σ ‖c_i‖²
  rw [map_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  -- conj(c_i) * c_i = (↑‖c_i‖)² (cast to ℂ); re of that cast = ‖c_i‖².
  simp [RCLike.conj_mul, ← Complex.ofReal_pow]

/-- **Sub-helper: re ⟨T x, x⟩ for x = Σ c_i • e_{idx i} collapses to a
real weighted sum of eigenvalues** (s476, ST-A8).

For the bottom-eigenspan witness vector `x = ∑ c_i • e_{idx i}`,

  re ⟨T x, x⟩ = ∑ λ_{idx i} * ‖c_i‖²

This is the numerator of the Rayleigh quotient in diagonal form: a
real weighted sum of eigenvalues, with weights `‖c_i‖²`. Combined with
`norm_sq_sum_eigenvectorBasis` (denominator `Σ ‖c_i‖²`), the Rayleigh
quotient on the witness span is exposed as a weighted average of
eigenvalues — which is bounded above by `max λ_{idx i}`.

Proof: chains `inner_T_sum_eigenvectorBasis_self` (gives inner product
as `Σ conj(c_i * (λ:ℂ)) * c_i`) with `simp` to simplify the conjugation
on real-cast (`map_mul`, `RCLike.conj_ofReal`, `RCLike.conj_mul`)
and the re-of-real (`Complex.ofReal_pow`, `Complex.mul_re`,
`Complex.ofReal_im`, etc.). The `← Complex.ofReal_pow` arrow plays the
same role as in `norm_sq_sum_eigenvectorBasis` — pushing `(↑r)^n` to
`↑(r^n)` so `re ∘ ofReal` collapses.

Charter Layer 1, ST-A8 inductive-step sub-helper. -/
theorem re_inner_T_sum_eigenvectorBasis_self
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T)
    {ι : Type*} (s : Finset ι)
    (idx : ι → Fin (Module.finrank ℂ H))
    (h_inj : Function.Injective idx)
    (c : ι → ℂ) :
    RCLike.re (inner ℂ
      (T (∑ i ∈ s, c i • hsa.isSymmetric.eigenvectorBasis
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx i)))
      (∑ i ∈ s, c i • hsa.isSymmetric.eigenvectorBasis
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx i)))
      = ∑ i ∈ s,
          hsa.isSymmetric.eigenvalues
            (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx i)
          * ‖c i‖ ^ 2 := by
  rw [inner_T_sum_eigenvectorBasis_self T hsa s idx h_inj c, map_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  -- Goal: re (conj (c_i * (λ:ℂ)) * c_i) = λ * ‖c_i‖²
  -- simp expands conj-of-product + conj-of-real + complex-mul-re to
  -- the form (re² + im²) * λ; sq_norm + normSq_apply gives ‖c_i‖² = re² + im².
  simp [map_mul, Complex.conj_ofReal, Complex.sq_norm, Complex.normSq_apply,
    Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.ofReal_re,
    Complex.ofReal_im]
  ring

/-- **Sub-helper: generic weighted-average ≤ max** (s476, ST-A8).

For nonnegative weights `w_i` with positive total, the weighted average
`Σ a_i w_i / Σ w_i` is bounded above by any upper bound on `a_i`.

Direct from `Finset.sum_le_sum` (pointwise `a_i w_i ≤ M w_i`) and
`div_le_iff` (positive denominator).

Used in the Rayleigh-quotient assembly: with `a_i = λ_{idx i}` and
`w_i = ‖c_i‖²`, weighted-average bound + `eigenvalues_in_bottom_range_le_top`
gives `R(x) ≤ top eigenvalue` on the witness eigenspan.

Charter Layer 1, ST-A8 inductive-step sub-helper. -/
private lemma weighted_average_le_max
    {ι : Type*} (s : Finset ι) (a w : ι → ℝ) (M : ℝ)
    (h_a : ∀ i ∈ s, a i ≤ M) (h_w : ∀ i ∈ s, 0 ≤ w i)
    (h_pos : 0 < ∑ i ∈ s, w i) :
    (∑ i ∈ s, a i * w i) / (∑ i ∈ s, w i) ≤ M := by
  rw [div_le_iff₀ h_pos]
  calc (∑ i ∈ s, a i * w i)
      ≤ ∑ i ∈ s, M * w i := by
        apply Finset.sum_le_sum
        intro i hi
        exact mul_le_mul_of_nonneg_right (h_a i hi) (h_w i hi)
    _ = M * ∑ i ∈ s, w i := by rw [← Finset.mul_sum]

/-- **Sub-helper: generic weighted-average ≥ min** (s476, ST-A8 ≥ direction).

Mirror of `weighted_average_le_max`. For nonnegative weights `w_i` with
positive total, the weighted average `Σ a_i w_i / Σ w_i` is bounded
below by any lower bound on `a_i`.

Used in the ≥ direction's Rayleigh-quotient assembly: with `a_i =
λ_{idx i}` and `w_i = ‖c_i‖²`, the bound + `eigenvalues_in_top_range_ge_bottom`
gives `R(x) ≥ smallest in top-eigenspan` on the top eigenspan.

Charter Layer 1, ST-A8 ≥ direction sub-helper. -/
private lemma weighted_average_ge_min
    {ι : Type*} (s : Finset ι) (a w : ι → ℝ) (m : ℝ)
    (h_a : ∀ i ∈ s, m ≤ a i) (h_w : ∀ i ∈ s, 0 ≤ w i)
    (h_pos : 0 < ∑ i ∈ s, w i) :
    m ≤ (∑ i ∈ s, a i * w i) / (∑ i ∈ s, w i) := by
  rw [le_div_iff₀ h_pos]
  calc m * ∑ i ∈ s, w i
      = ∑ i ∈ s, m * w i := by rw [Finset.mul_sum]
    _ ≤ ∑ i ∈ s, a i * w i := by
        apply Finset.sum_le_sum
        intro i hi
        exact mul_le_mul_of_nonneg_right (h_a i hi) (h_w i hi)

/-- **Rayleigh quotient on the bottom-(k+1) eigenspan witness is bounded
above by the top eigenvalue** (s476, ST-A8 assembly).

This is the ≤ direction of the `hCF` inf-equality, assembled from the
eleven sub-helpers landed in this iteration. For any nonzero linear
combination `x = ∑ c_j • e_{⟨n-1-j, _⟩}` of the bottom (k+1)
eigenvectors,

  T.rayleighQuotient x ≤ eigenvalues hn ⟨n-1-k, _⟩

(the largest eigenvalue in the bottom range; the `(k+1)`-th smallest
in 0-indexed descending convention).

Proof: chains
  - `norm_sq_sum_eigenvectorBasis`: ‖x‖² = Σ ‖c_j‖² (Parseval denom)
  - `re_inner_T_sum_eigenvectorBasis_self`: re ⟨T x, x⟩ = Σ λ_j ‖c_j‖²
  - `eigenvalues_in_bottom_range_le_top`: each λ_j ≤ top
  - `weighted_average_le_max`: Σ a w / Σ w ≤ M when each a ≤ M, w ≥ 0, Σw > 0

The positivity of Σ ‖c_j‖² (= ‖x‖²) follows from x ≠ 0 via
`norm_pos_iff` + `pow_pos`.

Charter Layer 1, ST-A8 inductive-step main assembly. -/
theorem rayleighQuotient_bottom_witness_le_top
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T) (k : ℕ)
    (hk : k + 1 ≤ Module.finrank ℂ H)
    (c : Fin (k + 1) → ℂ)
    (hx_ne : (∑ j : Fin (k + 1), c j • hsa.isSymmetric.eigenvectorBasis
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
        ⟨Module.finrank ℂ H - 1 - j, by omega⟩) ≠ 0) :
    T.rayleighQuotient
        (∑ j : Fin (k + 1), c j • hsa.isSymmetric.eigenvectorBasis
          (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
          ⟨Module.finrank ℂ H - 1 - j, by omega⟩)
      ≤ hsa.isSymmetric.eigenvalues
          (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
          ⟨Module.finrank ℂ H - 1 - k, by omega⟩ := by
  set idx : Fin (k + 1) → Fin (Module.finrank ℂ H) :=
    fun j => ⟨Module.finrank ℂ H - 1 - j, by omega⟩ with h_idx_def
  have h_inj : Function.Injective idx := by
    intro a b hab
    simp only [h_idx_def, Fin.mk.injEq] at hab
    apply Fin.ext
    omega
  set x : H := ∑ j : Fin (k + 1), c j • hsa.isSymmetric.eigenvectorBasis
      (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx j) with h_x_def
  -- Denominator and numerator in diagonalized form.
  have h_norm_sq : ‖x‖ ^ 2 = ∑ j : Fin (k + 1), ‖c j‖ ^ 2 :=
    norm_sq_sum_eigenvectorBasis T hsa Finset.univ idx h_inj c
  have h_num : RCLike.re (inner ℂ (T x) x) =
      ∑ j : Fin (k + 1),
        hsa.isSymmetric.eigenvalues
          (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx j)
        * ‖c j‖ ^ 2 :=
    re_inner_T_sum_eigenvectorBasis_self T hsa Finset.univ idx h_inj c
  -- Positivity of the denominator from x ≠ 0.
  have h_pos : 0 < ∑ j : Fin (k + 1), ‖c j‖ ^ 2 := by
    rw [← h_norm_sq]
    exact pow_pos (norm_pos_iff.mpr hx_ne) 2
  -- Per-summand eigenvalue bound.
  have h_bound : ∀ j ∈ (Finset.univ : Finset (Fin (k + 1))),
      hsa.isSymmetric.eigenvalues
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx j)
        ≤ hsa.isSymmetric.eigenvalues
            (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
            ⟨Module.finrank ℂ H - 1 - k, by omega⟩ := by
    intro j _
    exact eigenvalues_in_bottom_range_le_top T hsa k hk j
  have h_nn : ∀ j ∈ (Finset.univ : Finset (Fin (k + 1))), (0 : ℝ) ≤ ‖c j‖ ^ 2 := by
    intro _ _; exact sq_nonneg _
  -- Unfold rayleighQuotient and apply the weighted-average bound.
  show T.reApplyInnerSelf x / ‖(x : H)‖ ^ 2 ≤ _
  rw [ContinuousLinearMap.reApplyInnerSelf_apply, h_num, h_norm_sq]
  exact weighted_average_le_max Finset.univ _ _ _ h_bound h_nn h_pos

/-- **Generalization: Rayleigh quotient of any nonzero `x` in the
bottom-(k+1) eigenspan is bounded above by the top eigenvalue**
(s476, ST-A8).

The non-explicit-coefficient version of
`rayleighQuotient_bottom_witness_le_top`. For any `x` in the span (not
just those given explicitly as `Σ c_j • generator`), `R(x) ≤ top
eigenvalue`. Bridge via Mathlib's `Submodule.mem_span_range_iff_exists_fun`:
any element of `span (range v)` over a `Fintype`-indexed `v` can be
written as `Σ c_i • v_i` for some `c : Fintype → R`.

This is what the sup-Rayleigh-over-V₀ ≤ top step of `hCF`'s ≤ direction
needs: for the iInf witness `V₀ : Submodule ℂ H`, we need to show that
every nonzero `x ∈ V₀` satisfies `R(x) ≤ top`, then `ciSup_le` gives
`sup-R over V₀ ≤ top`.

Charter Layer 1, ST-A8 inductive-step sub-helper. -/
theorem rayleighQuotient_le_top_on_bottom_eigenspan
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T) (k : ℕ)
    (hk : k + 1 ≤ Module.finrank ℂ H)
    {x : H}
    (hx_mem : x ∈ Submodule.span ℂ
      (Set.range fun (j : Fin (k + 1)) =>
        hsa.isSymmetric.eigenvectorBasis
          (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
          ⟨Module.finrank ℂ H - 1 - j, by omega⟩))
    (hx_ne : x ≠ 0) :
    T.rayleighQuotient x
      ≤ hsa.isSymmetric.eigenvalues
          (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
          ⟨Module.finrank ℂ H - 1 - k, by omega⟩ := by
  obtain ⟨c, hc⟩ := (Submodule.mem_span_range_iff_exists_fun _).mp hx_mem
  rw [← hc]
  have hx_sum_ne :
      (∑ j : Fin (k + 1), c j • hsa.isSymmetric.eigenvectorBasis
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
        ⟨Module.finrank ℂ H - 1 - j, by omega⟩) ≠ 0 := by
    rw [hc]; exact hx_ne
  exact rayleighQuotient_bottom_witness_le_top T hsa k hk c hx_sum_ne

/-- **Main: `courantFischerValue T (k+1) ≤ eigenvalues hn ⟨n-k-2, _⟩`**
(s476, ST-A8 ≤ direction closure).

The ≤ direction of the `hCF` inf-equality. Witness V₀ = span of bottom
(k+2) eigenvectors, finrank = k+2 (via `finrank_span_bottom_eigenvectors`
applied at parameter `k+1`); apply `ciInf_le` with V₀ as the witness;
then `ciSup_le` using `rayleighQuotient_le_top_on_bottom_eigenspan` to
bound R(x) for each nonzero `x ∈ V₀`.

The BddBelow witness for the outer iInf mirrors the pattern in
`courant_fischer_min_max_base` (lines ~181-205): use
`T.bddAbove_rayleighQuotient` (giving `|R(x)| ≤ ‖T‖`), then for each
candidate subspace V (Nontrivial since finrank ≥ 1), pick a nonzero
witness w ∈ V and chain `R(w) ≤ ⨆ R(·) on V \ {0}` with
`R(w) ≥ -‖T‖` via `neg_abs_le`.

Charter Layer 1, ST-A8 ≤ direction closure. -/
theorem courantFischerValue_le_top
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T) (k : ℕ)
    (hk : k + 1 < Module.finrank ℂ H) :
    courantFischerValue T (k + 1)
      ≤ hsa.isSymmetric.eigenvalues
          (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
          ⟨Module.finrank ℂ H - 1 - (k + 1), by omega⟩ := by
  -- Witness V₀ = span of bottom (k+2) eigenvectors; finrank = (k+1)+1.
  set V₀ : Submodule ℂ H := Submodule.span ℂ
    (Set.range fun (j : Fin ((k + 1) + 1)) =>
      hsa.isSymmetric.eigenvectorBasis
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
        ⟨Module.finrank ℂ H - 1 - j, by omega⟩) with hV₀_def
  have hV₀_dim : Module.finrank ℂ V₀ = (k + 1) + 1 :=
    finrank_span_bottom_eigenvectors T hsa (k + 1) (by omega)
  -- BddBelow for the outer iInf (mirror of base-case pattern).
  have hbddBelow :
      BddBelow (Set.range fun V : { V : Submodule ℂ H //
          Module.finrank ℂ V = (k + 1) + 1 } =>
        ⨆ x : { x : V.val // (x : H) ≠ 0 }, T.rayleighQuotient (x : H)) := by
    obtain ⟨M, hM⟩ := T.bddAbove_rayleighQuotient
    refine ⟨-M, ?_⟩
    rintro _ ⟨V, rfl⟩
    haveI : Nontrivial V.val :=
      Module.nontrivial_of_finrank_pos (by rw [V.2]; omega)
    obtain ⟨w, hw⟩ : ∃ w : V.val, w ≠ 0 := exists_ne 0
    have hwH_ne : (w : H) ≠ 0 := fun h => hw (Subtype.ext h)
    have hbdd_inner :
        BddAbove (Set.range fun y : { x : V.val // (x : H) ≠ 0 } =>
          T.rayleighQuotient (y.1 : H)) := by
      refine ⟨M, ?_⟩
      rintro _ ⟨y, rfl⟩
      exact (le_abs_self _).trans (hM ⟨_, rfl⟩)
    have hge : T.rayleighQuotient (w : H) ≤
        ⨆ x : { x : V.val // (x : H) ≠ 0 }, T.rayleighQuotient (x : H) :=
      le_ciSup_of_le hbdd_inner ⟨w, hwH_ne⟩ le_rfl
    have habs : |T.rayleighQuotient (w : H)| ≤ M := hM ⟨_, rfl⟩
    have := neg_abs_le (T.rayleighQuotient (w : H))
    linarith
  -- Apply ciInf_le with V₀ as the witness.
  refine (ciInf_le hbddBelow ⟨V₀, hV₀_dim⟩).trans ?_
  -- Reduce the inner sup over V₀ to per-element bound + ciSup_le.
  -- Nonempty witness for the inner-sup subtype (needed by ciSup_le).
  haveI : Nontrivial V₀ :=
    Module.nontrivial_of_finrank_pos (by rw [hV₀_dim]; omega)
  haveI : Nonempty { x : V₀ // (x : H) ≠ 0 } := by
    obtain ⟨w, hw⟩ : ∃ w : V₀, w ≠ 0 := exists_ne 0
    exact ⟨⟨w, fun h => hw (Subtype.ext h)⟩⟩
  refine ciSup_le ?_
  rintro ⟨⟨x, hx_mem⟩, hx_ne⟩
  -- `hx_ne : ↑⟨x, hx_mem⟩ ≠ 0` simplifies to `x ≠ 0` via Submodule.coe_mk.
  have hx_ne_H : x ≠ 0 := by simpa using hx_ne
  exact rayleighQuotient_le_top_on_bottom_eigenspan T hsa (k + 1) (by omega)
    hx_mem hx_ne_H

/-- **Sub-helper: top-eigenvector span dimension** (s476, ST-A8 ≥ direction).

Mirror of `finrank_span_bottom_eigenvectors`. The span of the top `m`
eigenvectors of a self-adjoint operator — Mathlib's descending convention,
indices `0` through `m - 1` — has dimension exactly `m`.

Used in the Cauchy-interlacing argument for the ≥ direction of `hCF`:
for any (k+2)-dim subspace V and top (n - k - 1) eigenvectors span U,
`finrank V + finrank U = (k+2) + (n-k-1) = n + 1 > n`, so the
intersection V ⊓ U is nontrivial. Picking a nonzero x ∈ V ⊓ U gives
`x ∈ U`, where the Rayleigh quotient is bounded below by the smallest
eigenvalue in U = `eigenvalues hn ⟨n - k - 2, _⟩` — the target of the
`hCF` ≥ direction.

Proof is the mechanical mirror of the bottom version: orthonormality
of the eigenvectorBasis composed with the injective top-tail index map
`j ↦ ⟨j, _⟩ : Fin m → Fin n` gives linear independence, then
`finrank_span_eq_card` closes.

Charter Layer 1, ST-A8 ≥ direction sub-helper. -/
theorem finrank_span_top_eigenvectors
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T) (m : ℕ)
    (hm : m ≤ Module.finrank ℂ H) :
    Module.finrank ℂ
      (Submodule.span ℂ
        (Set.range fun (j : Fin m) =>
          hsa.isSymmetric.eigenvectorBasis
            (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
            ⟨j, by omega⟩))
      = m := by
  have hT : (T : H →ₗ[ℂ] H).IsSymmetric := hsa.isSymmetric
  have h_inj : Function.Injective
      (fun j : Fin m =>
        (⟨j, by omega⟩ : Fin (Module.finrank ℂ H))) := by
    intro a b hab
    simp only [Fin.mk.injEq] at hab
    exact Fin.ext hab
  have h_lin : LinearIndependent ℂ (fun (j : Fin m) =>
      hT.eigenvectorBasis
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
        ⟨j, by omega⟩) :=
    ((hT.eigenvectorBasis
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H)).orthonormal.comp
        _ h_inj).linearIndependent
  rw [finrank_span_eq_card h_lin, Fintype.card_fin]

/-- **Sub-helper: eigenvalues in the top-`m` range are bounded below by
the smallest one** (s476, ST-A8 ≥ direction).

Mirror of `eigenvalues_in_bottom_range_le_top`: for descending-sorted
eigenvalues, every eigenvalue at index `⟨j, _⟩` for `j ∈ Fin m` (with
`0 < m`) is at least the eigenvalue at index `⟨m - 1, _⟩` (the smallest
in the top-`m` range, closer to the bottom of the descending sort).

Direct from `LinearMap.IsSymmetric.eigenvalues_antitone` (eigenvalues
descending) + nat arithmetic: `j ≤ m - 1` (from `j < m, 0 < m`), so
`eigenvalues ⟨m-1, _⟩ ≤ eigenvalues ⟨j, _⟩` by antitone.

Charter Layer 1, ST-A8 ≥ direction sub-helper. -/
theorem eigenvalues_in_top_range_ge_bottom
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T) (m : ℕ)
    (hm : m ≤ Module.finrank ℂ H) (hm_pos : 0 < m)
    (j : Fin m) :
    hsa.isSymmetric.eigenvalues
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
        ⟨m - 1, by omega⟩
      ≤ hsa.isSymmetric.eigenvalues
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
        ⟨j, by omega⟩ := by
  -- Antitone f : a ≤ b → f b ≤ f a. Take a = ⟨j, _⟩, b = ⟨m-1, _⟩;
  -- need a ≤ b, i.e., j ≤ m - 1 (from j < m, 0 < m).
  refine hsa.isSymmetric.eigenvalues_antitone
    (rfl : Module.finrank ℂ H = Module.finrank ℂ H) ?_
  show (j : ℕ) ≤ m - 1
  have : (j : ℕ) < m := j.isLt
  omega

/-- **Rayleigh quotient on the top-`m` eigenspan witness is bounded
below by the smallest eigenvalue in the range** (s476, ST-A8 ≥ direction).

Mirror of `rayleighQuotient_bottom_witness_le_top` for the top
eigenspan. For any nonzero linear combination

  x = ∑ c_j • eigenvectorBasis ⟨j, _⟩    (j ∈ Fin m, top-`m` indices)

the Rayleigh quotient is bounded below by `eigenvalues hn ⟨m-1, _⟩`,
the smallest eigenvalue in the top-`m` range.

Proof structure mirrors `rayleighQuotient_bottom_witness_le_top`:
chains `norm_sq_sum_eigenvectorBasis` (denominator), `re_inner_T_sum_eigenvectorBasis_self`
(numerator), `eigenvalues_in_top_range_ge_bottom` (per-summand bound),
`weighted_average_ge_min` (the bound). Differs only in:
  - idx is `fun j => ⟨j, _⟩` (top-tail) instead of `⟨n-1-j, _⟩`.
  - Direction is reversed: ≥ instead of ≤.

Charter Layer 1, ST-A8 ≥ direction main witness lemma. -/
theorem rayleighQuotient_top_witness_ge_bottom
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T) (m : ℕ)
    (hm : m ≤ Module.finrank ℂ H) (hm_pos : 0 < m)
    (c : Fin m → ℂ)
    (hx_ne : (∑ j : Fin m, c j • hsa.isSymmetric.eigenvectorBasis
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
        ⟨j, by omega⟩) ≠ 0) :
    hsa.isSymmetric.eigenvalues
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
        ⟨m - 1, by omega⟩
      ≤ T.rayleighQuotient
        (∑ j : Fin m, c j • hsa.isSymmetric.eigenvectorBasis
          (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
          ⟨j, by omega⟩) := by
  set idx : Fin m → Fin (Module.finrank ℂ H) :=
    fun j => ⟨j, by omega⟩ with h_idx_def
  have h_inj : Function.Injective idx := by
    intro a b hab
    simp only [h_idx_def, Fin.mk.injEq] at hab
    exact Fin.ext hab
  set x : H := ∑ j : Fin m, c j • hsa.isSymmetric.eigenvectorBasis
      (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx j) with h_x_def
  have h_norm_sq : ‖x‖ ^ 2 = ∑ j : Fin m, ‖c j‖ ^ 2 :=
    norm_sq_sum_eigenvectorBasis T hsa Finset.univ idx h_inj c
  have h_num : RCLike.re (inner ℂ (T x) x) =
      ∑ j : Fin m,
        hsa.isSymmetric.eigenvalues
          (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx j)
        * ‖c j‖ ^ 2 :=
    re_inner_T_sum_eigenvectorBasis_self T hsa Finset.univ idx h_inj c
  have h_pos : 0 < ∑ j : Fin m, ‖c j‖ ^ 2 := by
    rw [← h_norm_sq]
    exact pow_pos (norm_pos_iff.mpr hx_ne) 2
  have h_bound : ∀ j ∈ (Finset.univ : Finset (Fin m)),
      hsa.isSymmetric.eigenvalues
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
        ⟨m - 1, by omega⟩
        ≤ hsa.isSymmetric.eigenvalues
            (rfl : Module.finrank ℂ H = Module.finrank ℂ H) (idx j) := by
    intro j _
    exact eigenvalues_in_top_range_ge_bottom T hsa m hm hm_pos j
  have h_nn : ∀ j ∈ (Finset.univ : Finset (Fin m)), (0 : ℝ) ≤ ‖c j‖ ^ 2 := by
    intro _ _; exact sq_nonneg _
  show _ ≤ T.reApplyInnerSelf x / ‖(x : H)‖ ^ 2
  rw [ContinuousLinearMap.reApplyInnerSelf_apply, h_num, h_norm_sq]
  exact weighted_average_ge_min Finset.univ _ _ _ h_bound h_nn h_pos

/-- **Generalization: Rayleigh quotient of any nonzero `x` in the
top-`m` eigenspan is bounded below by the smallest eigenvalue in the
range** (s476, ST-A8 ≥ direction).

Mirror of `rayleighQuotient_le_top_on_bottom_eigenspan`. Bridges from
the explicit-coefficient version (`rayleighQuotient_top_witness_ge_bottom`)
to the general-membership form via `Submodule.mem_span_range_iff_exists_fun`.

Charter Layer 1, ST-A8 ≥ direction sub-helper. -/
theorem rayleighQuotient_ge_bottom_on_top_eigenspan
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T) (m : ℕ)
    (hm : m ≤ Module.finrank ℂ H) (hm_pos : 0 < m)
    {x : H}
    (hx_mem : x ∈ Submodule.span ℂ
      (Set.range fun (j : Fin m) =>
        hsa.isSymmetric.eigenvectorBasis
          (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
          ⟨j, by omega⟩))
    (hx_ne : x ≠ 0) :
    hsa.isSymmetric.eigenvalues
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
        ⟨m - 1, by omega⟩
      ≤ T.rayleighQuotient x := by
  obtain ⟨c, hc⟩ := (Submodule.mem_span_range_iff_exists_fun _).mp hx_mem
  rw [← hc]
  have hx_sum_ne :
      (∑ j : Fin m, c j • hsa.isSymmetric.eigenvectorBasis
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
        ⟨j, by omega⟩) ≠ 0 := by
    rw [hc]; exact hx_ne
  exact rayleighQuotient_top_witness_ge_bottom T hsa m hm hm_pos c hx_sum_ne

/-- **Main: `eigenvalues hn ⟨n-1-(k+1), _⟩ ≤ courantFischerValue T (k+1)`**
(s476, ST-A8 ≥ direction closure).

The ≥ direction of the `hCF` Courant-Fischer inf-equality, via Cauchy
interlacing pigeonhole. For any candidate (k+2)-dim subspace V, the
top-(n-k-1) eigenspan U has `finrank V + finrank U = (k+2) + (n-k-1) =
n+1 > n`, so V ⊓ U is nontrivial. Picking a nonzero w ∈ V ⊓ U gives
`w ∈ U`, so `R(w) ≥ eigenvalues hn ⟨n-k-2, _⟩` via
`rayleighQuotient_ge_bottom_on_top_eigenspan` (applied at m = n-k-1, so
m-1 = n-k-2 matches the target). And `R(w) ≤ sup-R over V` since
w ∈ V \ {0}. Chain: top ≤ R(w) ≤ sup-R; then `le_ciInf` lifts to inf.

Charter Layer 1, ST-A8 ≥ direction main theorem. -/
theorem courantFischerValue_ge_top
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T) (k : ℕ)
    (hk : k + 1 < Module.finrank ℂ H) :
    hsa.isSymmetric.eigenvalues
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
        ⟨Module.finrank ℂ H - 1 - (k + 1), by omega⟩
      ≤ courantFischerValue T (k + 1) := by
  -- Nonempty witness for the iInf index: bottom-(k+2) eigenspan has dim k+2.
  set n := Module.finrank ℂ H with hn_def
  haveI : Nonempty { V : Submodule ℂ H // Module.finrank ℂ V = k + 1 + 1 } := by
    refine ⟨⟨Submodule.span ℂ
      (Set.range fun (j : Fin (k + 1 + 1)) =>
        hsa.isSymmetric.eigenvectorBasis
          (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
          ⟨n - 1 - j, by omega⟩), ?_⟩⟩
    exact finrank_span_bottom_eigenvectors T hsa (k + 1) (by omega)
  refine le_ciInf ?_
  rintro ⟨V, hV_dim⟩
  -- U = top (n-k-1) eigenspan.
  set U : Submodule ℂ H := Submodule.span ℂ
    (Set.range fun (j : Fin (n - k - 1)) =>
      hsa.isSymmetric.eigenvectorBasis
        (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
        ⟨j, by omega⟩) with hU_def
  have hU_dim : Module.finrank ℂ U = n - k - 1 :=
    finrank_span_top_eigenvectors T hsa (n - k - 1) (by omega)
  -- Pigeonhole. Explicit Submodule type ascription anchors `⊔/⊓` to the
  -- Submodule lattice (Lean's elaborator otherwise reaches for `Max Type`).
  have h_sum_eq : Module.finrank ℂ ((V ⊔ U : Submodule ℂ H)) +
      Module.finrank ℂ ((V ⊓ U : Submodule ℂ H))
      = Module.finrank ℂ V + Module.finrank ℂ U :=
    Submodule.finrank_sup_add_finrank_inf_eq V U
  have h_sup_le_n : Module.finrank ℂ ((V ⊔ U : Submodule ℂ H)) ≤ n :=
    Submodule.finrank_le _
  have h_inter_pos : 0 < Module.finrank ℂ ((V ⊓ U : Submodule ℂ H)) := by
    have := h_sum_eq
    rw [hV_dim, hU_dim] at this
    omega
  haveI : Nontrivial (V ⊓ U : Submodule ℂ H) :=
    Module.nontrivial_of_finrank_pos h_inter_pos
  obtain ⟨w, hw_ne⟩ : ∃ w : (V ⊓ U : Submodule ℂ H), w ≠ 0 := exists_ne 0
  have hw_H_ne : (w : H) ≠ 0 := fun h => hw_ne (Subtype.ext h)
  have hw_in_V : (w : H) ∈ V := w.property.1
  have hw_in_U : (w : H) ∈ U := w.property.2
  -- R(w) ≥ eigenvalues ⟨(n-k-1)-1, _⟩ = ⟨n-k-2, _⟩ via the generalization.
  have h_rq_ge : hsa.isSymmetric.eigenvalues
      (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
      ⟨(n - k - 1) - 1, by omega⟩
    ≤ T.rayleighQuotient (w : H) :=
    rayleighQuotient_ge_bottom_on_top_eigenspan T hsa (n - k - 1)
      (by omega) (by omega) hw_in_U hw_H_ne
  -- Index match: (n-k-1)-1 = n-1-(k+1).
  have h_idx_eq : hsa.isSymmetric.eigenvalues
      (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
      ⟨n - 1 - (k + 1), by omega⟩
    = hsa.isSymmetric.eigenvalues
      (rfl : Module.finrank ℂ H = Module.finrank ℂ H)
      ⟨(n - k - 1) - 1, by omega⟩ := by
    congr 1; apply Fin.ext
    show n - 1 - (k + 1) = (n - k - 1) - 1
    omega
  -- BddAbove witness for the inner sup over V.
  have hbdd_sup_V :
      BddAbove (Set.range fun y : { x : V // (x : H) ≠ 0 } =>
        T.rayleighQuotient (y.1 : H)) := by
    obtain ⟨M, hM⟩ := T.bddAbove_rayleighQuotient
    refine ⟨M, ?_⟩
    rintro _ ⟨y, rfl⟩
    exact (le_abs_self _).trans (hM ⟨_, rfl⟩)
  -- R(w) ≤ sup-R over V.
  have h_w_le_sup : T.rayleighQuotient (w : H) ≤
      ⨆ x : { x : V // (x : H) ≠ 0 }, T.rayleighQuotient (x : H) :=
    le_ciSup_of_le hbdd_sup_V ⟨⟨(w : H), hw_in_V⟩, hw_H_ne⟩ le_rfl
  -- Chain.
  rw [h_idx_eq]
  exact h_rq_ge.trans h_w_le_sup

/-- **Inductive step k → k+1.** Assuming the min-max holds at index `k`
for any self-adjoint operator on any finite-dim complex Hilbert space,
it holds at index `k+1` on `H`.

Strategy: orthogonal-complement restriction. Pick an eigenvector `v₀`
for the smallest eigenvalue of `T` (Mathlib provides this via
`eigenvectorBasis`). Restrict `T` to `(span v₀)ᗮ` (well-defined by
`selfAdjoint_invariant_orthogonalComplement_of_eigenvector` above
and packaged as a CLM by `restrictedOperator`) and apply the
inductive hypothesis to the restricted operator. The bidirectional
inequality lifting `inf-sup` from the restricted space to `H` uses
the subspace-poset interleaving lemma (Cauchy interlacing). -/
theorem courant_fischer_min_max_step
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T) (k : ℕ)
    (hk : k + 1 < Module.finrank ℂ H) :
    Module.End.HasEigenvalue (T : H →ₗ[ℂ] H)
      ((courantFischerValue T (k + 1) : ℝ) : ℂ) := by
  -- Path C (eigenvectorBasis bypass) structural setup. Open the
  -- Mathlib eigenvalue decomposition of T; exhibit the desired
  -- eigenvalue at the specific index. The inf-equality to that
  -- eigenvalue (`hCF`) is the remaining substantive math piece.
  have hpos : 0 < Module.finrank ℂ H := lt_trans (Nat.succ_pos k) hk
  haveI : Nontrivial H := Module.finrank_pos_iff.mp hpos
  have hT : (T : H →ₗ[ℂ] H).IsSymmetric := hsa.isSymmetric
  -- Mathlib's eigenvalues are sorted decreasingly. The (k+2)-th
  -- smallest = the (k+1)-th from the bottom = descending-index
  -- `finrank - 1 - (k + 1) = finrank - k - 2`.
  have hn_def : Module.finrank ℂ H = Module.finrank ℂ H := rfl
  have hidx : Module.finrank ℂ H - 1 - (k + 1) < Module.finrank ℂ H := by
    have : k + 1 < Module.finrank ℂ H := hk
    omega
  let i : Fin (Module.finrank ℂ H) :=
    ⟨Module.finrank ℂ H - 1 - (k + 1), hidx⟩
  -- The eigenvalue exhibit.
  have heigen : Module.End.HasEigenvalue (T : H →ₗ[ℂ] H)
      ((hT.eigenvalues hn_def i : ℝ) : ℂ) :=
    hT.hasEigenvalue_eigenvalues hn_def i
  -- The Cauchy-Fischer inf-equality: closed via le_antisymm of the
  -- ≤ (courantFischerValue_le_top) and ≥ (courantFischerValue_ge_top)
  -- directions, both landed sorry-free earlier in this file (s476).
  have hCF : courantFischerValue T (k + 1) = hT.eigenvalues hn_def i :=
    le_antisymm
      (courantFischerValue_le_top T hsa k hk)
      (courantFischerValue_ge_top T hsa k hk)
  rw [show ((courantFischerValue T (k + 1) : ℝ) : ℂ) =
         ((hT.eigenvalues hn_def i : ℝ) : ℂ) from by rw [hCF]]
  exact heigen
  -- HISTORICAL DESIGN NOTE — the work below was DONE, and this block is kept
  -- for the reasoning, not as a queue. (Corrected s906: as written it said
  -- "what's left is the recursion plumbing + the Cauchy-interlacing
  -- inf-equality", and it sat unchanged after that work landed. Both
  -- `courant_fischer_min_max_base` and `_step` are proved and carry
  -- `assert_no_sorry` at the foot of this file; every `sorry` token in this
  -- module is inside a comment. The proof above took **Path C** — the
  -- eigenvectorBasis bypass — and closed the inf-equality by `le_antisymm` of
  -- `courantFischerValue_le_top` and `courantFischerValue_ge_top`, both landed
  -- s476. A reader arriving at this note would have concluded there was an
  -- open item here; there is not.)
  --
  -- NOTE: ST-A8 inductive step. The 5 sub-helpers above provide all
  -- mathematical content needed; what's left is the recursion plumbing
  -- + the Cauchy-interlacing inf-equality.
  --
  -- The blocker (h232): `induction k` in `courant_fischer_min_max` below
  -- gives IH = "same T at smaller k", but the proof needs IH = "smaller
  -- T (the restriction) at smaller k". Three viable restructure paths:
  --
  --   (A) Add an explicit IH parameter to this step lemma:
  --       `(ih : ∀ {H' : Type _} [_ : NormedAddCommGroup H'] ..., ...)`
  --       and pass it from the main theorem via `Nat.strong_induction`
  --       on `finrank H`. Most direct; requires universe-polymorphic
  --       IH binding.
  --
  --   (B) Rewrite `courant_fischer_min_max` as a single recursive
  --       theorem with `termination_by Module.finrank ℂ H` and
  --       `decreasing_by` showing `finrank (span v₀)ᗮ < finrank H`
  --       (composes `finrank_orthogonal_span_singleton` with finrank
  --       positivity). The step lemma is inlined.
  --
  --   (C) Bypass induction entirely: use `hT.eigenvectorBasis` to
  --       exhibit an explicit eigenvalue `hT.eigenvalues hn i` for
  --       `i = (finrank - 1) - k` (descending sort) and prove
  --       `courantFischerValue T k = hT.eigenvalues hn i`. Then
  --       `hT.hasEigenvalue_eigenvalues` closes directly. Pushes the
  --       math into the inf-equality proof; uses the same 5
  --       sub-helpers + the eigenvectorBasis decomposition of any
  --       vector x = Σ cᵢ bᵢ.
  --
  -- Once the recursion is in place, the actual content of the step
  -- proof composes:
  --   selfAdjoint_invariant_orthogonalComplement_of_eigenvector
  --     (T preserves (span v₀)ᗮ when v₀ is an eigenvector)
  --   + finrank_orthogonal_span_singleton
  --     (finrank ((span v₀)ᗮ) = finrank H - 1)
  --   + isSymmetric_restrict_orthogonalComplement_of_eigenvector
  --     (T.restrict is symmetric)
  --   + IH on T' at index k
  --   + hasEigenvalue_of_restrict_invariant
  --     (lift eigenvalue back to T on H)
  --   + Cauchy-interlacing inf-equality
  --     (courantFischerValue T (k+1) = courantFischerValue T' k).
  --
  -- The Cauchy-interlacing piece is the remaining substantive math;
  -- the other five pieces are sorry-free above.
  --
  -- s906: that sentence is no longer true of this file (see the historical
  -- note above), and a related but DIFFERENT theorem now exists elsewhere in
  -- the tree. `PhysProof/Analysis/Hermitian/CauchyInterlacing.lean` proves
  -- weak Cauchy interlacing in COUNT form for Hermitian MATRICES and their
  -- leading principal submatrices, by an inertia argument. It does NOT close
  -- the inf-equality this note describes, which is about the min-max VALUE of
  -- an operator restricted to an orthogonal complement in an abstract Hilbert
  -- space — a different statement, and one this file already closed by Path C.
  -- The two are cross-referenced so that neither is mistaken for the other:
  -- the matrix result is not a replacement for anything here, and nothing here
  -- subsumes it.

/-- **Courant-Fischer min-max (intermediate k).** For a self-adjoint
operator `T` on a finite-dimensional complex Hilbert space `H`, the
inf-over-(k+1)-dim-subspaces of the sup-of-Rayleigh over nonzero
vectors in the subspace is itself an eigenvalue of `T` (cast to `ℂ`).

This generalizes Mathlib's boundary cases
(`hasEigenvalue_iInf_of_finiteDimensional` for `k = 0`,
`hasEigenvalue_iSup_of_finiteDimensional` for `k = finrank − 1`) to
arbitrary intermediate `k < finrank`.

Composes `courant_fischer_min_max_base` and
`courant_fischer_min_max_step` by induction on `k`. -/
theorem courant_fischer_min_max
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T)
    (k : ℕ) (hk : k < Module.finrank ℂ H) :
    Module.End.HasEigenvalue (T : H →ₗ[ℂ] H)
      ((courantFischerValue T k : ℝ) : ℂ) := by
  induction k with
  | zero => exact courant_fischer_min_max_base T hsa hk
  | succ k _ih => exact courant_fischer_min_max_step T hsa k hk

#check @courant_fischer_min_max
#check @courantFischerValue

end PhysProof.Analysis.Hermitian

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.Analysis.Hermitian
assert_no_sorry courant_fischer_min_max_base
assert_no_sorry courant_fischer_min_max_step
end PhysProof.Analysis.Hermitian
-- ============================================================
