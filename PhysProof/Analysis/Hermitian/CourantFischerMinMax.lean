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
import Mathlib.Analysis.InnerProductSpace.Rayleigh
import Mathlib.Analysis.InnerProductSpace.Spectrum
import Mathlib.LinearAlgebra.FiniteDimensional.Basic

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

## Current status (session 476, ST-A8 scaffolding)

The file is the scaffold for the charter Layer 1 retirement. Base-case
proof and the inductive step are open `sorry`s with named referents.

* `courant_fischer_min_max_base`: open, ~30 LOC plan via Rayleigh
  scale-invariance + `finrank_eq_one_iff_of_nonzero`.
* `courant_fischer_min_max_step`: open, ~120 LOC plan via
  `eigenvectorBasis` restriction + `Submodule.orthogonal` machinery.
* `courant_fischer_min_max`: composes the above via `Nat.rec`.

When `courant_fischer_min_max` is closed (zero sorry), update
`PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean` to
discharge `courant_fischer_intermediate_k_axiom` against
`courant_fischer_min_max`, then prune the axiom and its
`mathlibDebtItems` entry (`PhysProof/Axioms/MathLibDebt.lean:635`).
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
  -- The eigenvalue inferred from `hMathlib` has type ℂ but is the cast
  -- of Mathlib's real-valued Rayleigh-inf. Our `courantFischerValue T 0`
  -- (also ℝ, cast to ℂ in the conclusion) differs from Mathlib's
  -- expression by the 1-dim-subspace ↔ nonzero-vector correspondence,
  -- which is the load-bearing combinatorial step.
  --
  -- The inf-equality `courantFischerValue T 0 = ⨅ x : nonzero, T.rayleighQuotient x`
  -- closes via `le_antisymm`:
  --   - ≤ direction: for each nonzero v, `Submodule.span ℂ {v}` is 1-dim
  --     by `finrank_eq_one_iff_of_nonzero`, and the sup-over-nonzero in
  --     that subspace = R(v) by `ContinuousLinearMap.rayleigh_smul`.
  --   - ≥ direction: for each 1-dim V, pick any nonzero v ∈ V; R(v) ≥
  --     the inf-over-nonzero in H, and the sup-over-nonzero in V ≥ R(v).
  --
  -- Implementation note (s476 attempt 3): the sub-helper
  -- `rayleighQuotient_iSup_on_span_singleton` (above, sorry-free) does
  -- the inner-sup half. The remaining step is the
  -- iInf-over-1-dim-Submodule ↔ iInf-over-nonzero-vector reparameter:
  --
  --   ⨅ V : { V : Submodule ℂ H // finrank V = 1 }, R(generator of V)
  --     = ⨅ x : { x : H // x ≠ 0 }, R(x)
  --
  -- via le_antisymm using `Submodule.span ℂ {x}` (1-dim by
  -- `finrank_eq_one_iff_of_nonzero` whenever x ≠ 0) for the ≤
  -- direction and any nonzero vector in V for the ≥ direction.
  -- Closed as a focused sorry pending that reparameter; the proof
  -- reduces to `convert hMathlib` after the inf-equality is in hand.
  sorry

/-- **Inductive step k → k+1.** Assuming the min-max holds at index `k`
for any self-adjoint operator on any finite-dim complex Hilbert space,
it holds at index `k+1` on `H`.

Strategy: orthogonal-complement restriction. Pick an eigenvector `v₀`
for the smallest eigenvalue of `T` (Mathlib provides this via
`eigenvectorBasis`). Restrict `T` to `(span v₀)ᗮ` and apply the
inductive hypothesis to the restricted operator. The bidirectional
inequality lifting `inf-sup` from the restricted space to `H` uses the
subspace-poset interleaving lemma (Cauchy interlacing). -/
theorem courant_fischer_min_max_step
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T) (k : ℕ)
    (_hk : k + 1 < Module.finrank ℂ H) :
    Module.End.HasEigenvalue (T : H →ₗ[ℂ] H)
      ((courantFischerValue T (k + 1) : ℝ) : ℂ) := by
  sorry
  -- NOTE: ST-A8 inductive step (s476 scaffold). Plan: extract a unit
  -- eigenvector v₀ for the smallest eigenvalue via
  -- `LinearMap.IsSymmetric.hasEigenvector_eigenvectorBasis`; build the
  -- restricted operator T' : (span v₀)ᗮ →L (span v₀)ᗮ via
  -- `ContinuousLinearMap.comp` with the orthogonal projection and
  -- inclusion; verify T' is self-adjoint (T preserves (span v₀)ᗮ
  -- because T·v₀ ∈ span v₀, hence ⟪T x, v₀⟫ = ⟪x, T·v₀⟫ = 0 for
  -- x ∈ (span v₀)ᗮ); apply induction hypothesis to T' at index k. The
  -- subspace-monotonicity of inf-sup completes via Cauchy interlacing
  -- (Reed-Simon IV, Lemma XIII.1.2).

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
