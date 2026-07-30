/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# Eigenstates and the point spectrum of the abstract diagonal operator (s608)

s606 computed the full spectrum `σ(diagOnBasis b c) = closure (range c)` and s607 the
adjoint and self-adjointness. This module fills in the **point spectrum** — the
eigenvalues and their eigenvectors:

* `diagOnBasis_apply_basis` — `diagOnBasis b c (b i) = c i • b i`: the orthonormal basis
  vectors `b i` are the *eigenstates* of the diagonal operator, with eigenvalue the
  diagonal entry `c i`. (The physical content: in the energy eigenbasis, the operator
  is diagonal and the basis vectors are the energy eigenstates.)
* `diagOnBasis_hasEigenvalue` / `mulLp_hasEigenvalue` — every diagonal entry `c i` is a
  genuine eigenvalue (`Module.End.HasEigenvalue`), witnessed by a nonzero eigenvector.
* `mulLp_hasEigenvalue_iff` — the point spectrum is *exactly* the symbol range:
  `HasEigenvalue (mulLp c) z ↔ z ∈ range c`. A diagonal operator has no eigenvalues
  beyond its diagonal entries (the converse is the coordinatewise `(c i − z) xᵢ = 0`
  argument: a nonzero eigenvector forces `z = c i` at any coordinate it does not kill).

Together with `mulLp_spectrum` (s606) this exhibits the gap between point spectrum
(`range c`) and full spectrum (`closure (range c)`): a non-isolated accumulation value
of the symbol lies in the spectrum without being an eigenvalue.

Charter Layer 1. No axiom, no sorry.

## References
* Reed-Simon, *Methods of Modern Mathematical Physics I*, VII.3.
-/

/- @dashboard
id: diagonal_eigenstates_hb
label: Diagonal eigenstates + point spectrum (DiagonalEigenstatesOnHilbertBasis)
phase: 1
difficulty: easy
blocks:
blockedBy: diagonal_spectrum_hb
desc: Proves the basis vectors are the eigenstates of the diagonal operator (diagOnBasis_apply_basis: diagOnBasis b c (b i) = c i • b i) and characterizes the point spectrum exactly — mulLp_hasEigenvalue_iff: z is an eigenvalue iff z is in the symbol range.
relevance: Completes the diagonal spectral picture begun in s606: together with mulLp_spectrum it exhibits the gap between point spectrum (range c) and full spectrum (closure of range c) — an accumulation value of the symbol is spectral without being an eigenvalue. The physical content: in the energy eigenbasis the basis vectors are the energy eigenstates with eigenvalue the diagonal entry, the shape a diagonalized Hamiltonian takes.
ref: PhysProof/Analysis/UnboundedOperator/DiagonalSpectrumOnHilbertBasis.lean, PhysProof/Analysis/UnboundedOperator/DiagonalPointSpectrum.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Spectrum — functional analysis (Wikipedia) | https://en.wikipedia.org/wiki/Spectrum_(functional_analysis) | wiki
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
---
# Eigenstates and point spectrum of the diagonal operator

Each basis vector `b i` is an eigenstate of `diagOnBasis b c` with eigenvalue
`c i`, and `mulLp_hasEigenvalue_iff` shows these are ALL the eigenvalues: the
point spectrum is exactly the symbol range, strictly inside the full spectrum
(its closure) when the symbol accumulates. Built in s608; sorry-free, no axioms.
-/
/- PLAIN
Picture the operator as an organ with one pipe per key, each stamped with its own pitch: this file proves every pipe is a pure resonance of the instrument at exactly its stamped pitch, and — the harder half — that the instrument has no other pure resonances at all. Yet when infinitely many pipes crowd ever closer to some limiting pitch, the organ still responds to that pitch even though no single pipe owns it: the limit note belongs to the **spectrum** without being a true resonance.
confidence: 80
breaks: pitches here are complex numbers, and 'responding' at a limit pitch really means approximate eigenvectors rather than audible sound
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="64" x2="72" y2="64" stroke="var(--text3)"/>
  <line x1="18" y1="64" x2="18" y2="50" stroke="var(--text2)" stroke-width="2"/>
  <line x1="32" y1="64" x2="32" y2="38" stroke="var(--text2)" stroke-width="2"/>
  <line x1="46" y1="64" x2="46" y2="26" stroke="var(--green)" stroke-width="2.6"/>
  <path d="M43 30 L46 25 L49 30" stroke="var(--green)" stroke-width="2"/>
  <line x1="60" y1="64" x2="60" y2="44" stroke="var(--text2)" stroke-width="2"/>
  <text x="34" y="18" font-size="8" fill="var(--green)" stroke="none">T e = lam e</text>
  <text x="10" y="76" font-size="7" fill="var(--text3)" stroke="none">every basis vector: stretched, never turned</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.DiagonalSpectrumOnHilbertBasis
import Mathlib.LinearAlgebra.Eigenspace.Basic
import Mathlib.Util.AssertNoSorry

namespace PhysProof

namespace UnboundedOperator

variable {ι : Type*} [Nonempty ι]

local notation "ℂℓ²" => lp (fun _ : ι => ℂ) 2

/-! ### Eigenvalues of the `ℓ²` multiplication operator -/

open scoped Classical in
/-- **Each symbol value `c i` is an eigenvalue of `mulLp c`**, with eigenvector the basis
vector `lp.single 2 i 1`. -/
theorem mulLp_hasEigenvalue (c : ι → ℂ) (M : ℝ) (hM : ∀ i, ‖c i‖ ≤ M) (i : ι) :
    Module.End.HasEigenvalue
      ((mulLp (E := fun _ : ι => ℂ) c M hM : ℂℓ² →L[ℂ] ℂℓ²) : Module.End ℂ ℂℓ²) (c i) :=
  Module.End.hasEigenvalue_of_hasEigenvector
    ⟨Module.End.mem_eigenspace_iff.mpr (mulLp_single c M hM i), single_one_ne_zero' i⟩

/-- **The point spectrum of `mulLp c` is exactly the symbol range.** `z` is an eigenvalue
iff `z = c i` for some `i`. The forward direction is the coordinatewise factorisation
`(c i − z) · xᵢ = 0`: a nonzero eigenvector has some `xᵢ ≠ 0`, forcing `z = c i`. -/
theorem mulLp_hasEigenvalue_iff (c : ι → ℂ) (M : ℝ) (hM : ∀ i, ‖c i‖ ≤ M) (z : ℂ) :
    Module.End.HasEigenvalue
        ((mulLp (E := fun _ : ι => ℂ) c M hM : ℂℓ² →L[ℂ] ℂℓ²) : Module.End ℂ ℂℓ²) z
      ↔ z ∈ Set.range c := by
  classical
  constructor
  · intro hz
    obtain ⟨x, hx_eig, hx_ne⟩ := hz.exists_hasEigenvector
    rw [Module.End.mem_eigenspace_iff, ContinuousLinearMap.coe_coe] at hx_eig
    -- `mulLp c x = z • x` coordinatewise: `(c i − z) · xᵢ = 0`.
    have hcoord : ∀ i, (c i - z) * (x : ∀ _ : ι, ℂ) i = 0 := by
      intro i
      have h : (c i) * (x : ∀ _ : ι, ℂ) i = z * (x : ∀ _ : ι, ℂ) i := by
        have e := congrArg (fun w : ℂℓ² => (w : ∀ _ : ι, ℂ) i) hx_eig
        simpa only [mulLp_apply, lp.coeFn_smul, Pi.smul_apply, smul_eq_mul] using e
      rw [sub_mul, h, sub_self]
    -- `x ≠ 0` gives a coordinate `xᵢ ≠ 0`, hence `z = c i`.
    obtain ⟨i, hi⟩ : ∃ i, (x : ∀ _ : ι, ℂ) i ≠ 0 := by
      by_contra hcon
      simp only [not_exists, ne_eq, not_not] at hcon
      apply hx_ne
      apply lp.eq_zero_iff_coeFn_eq_zero.mpr
      funext i
      simpa using hcon i
    refine ⟨i, ?_⟩
    rcases mul_eq_zero.mp (hcoord i) with h | h
    · exact sub_eq_zero.mp h
    · exact absurd h hi
  · rintro ⟨i, rfl⟩
    exact mulLp_hasEigenvalue c M hM i

/-! ### Eigenstates of the abstract diagonal operator -/

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]

open scoped Classical in
/-- **The basis vectors are the eigenstates of `diagOnBasis`** — `diagOnBasis b c (b i) =
c i • b i`. Read through `diagOnBasis = b.repr.symm ∘ mulLp c ∘ b.repr`: `b.repr` sends
`b i` to the coordinate vector `single i 1`, `mulLp c` scales it by `c i`, and
`b.repr.symm` brings it back to `c i • b i`. -/
theorem diagOnBasis_apply_basis (b : HilbertBasis ι ℂ H) (c : ι → ℂ) (M : ℝ)
    (hM : ∀ i, ‖c i‖ ≤ M) (i : ι) :
    diagOnBasis b c M hM (b i) = c i • b i := by
  rw [diagOnBasis_apply, b.repr_self, mulLp_single, map_smul, ← b.repr_self,
    LinearIsometryEquiv.symm_apply_apply]

/-- **Each `c i` is an eigenvalue of `diagOnBasis b c`**, with eigenstate `b i ≠ 0`. -/
theorem diagOnBasis_hasEigenvalue (b : HilbertBasis ι ℂ H) (c : ι → ℂ) (M : ℝ)
    (hM : ∀ i, ‖c i‖ ≤ M) (i : ι) :
    Module.End.HasEigenvalue ((diagOnBasis b c M hM : H →L[ℂ] H) : Module.End ℂ H) (c i) :=
  Module.End.hasEigenvalue_of_hasEigenvector
    ⟨Module.End.mem_eigenspace_iff.mpr (diagOnBasis_apply_basis b c M hM i),
      b.orthonormal.ne_zero i⟩

#check @diagOnBasis_apply_basis
#check @mulLp_hasEigenvalue_iff

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s608): the point spectrum / eigenstates are sorry-free.
namespace PhysProof
assert_no_sorry UnboundedOperator.mulLp_hasEigenvalue
assert_no_sorry UnboundedOperator.mulLp_hasEigenvalue_iff
assert_no_sorry UnboundedOperator.diagOnBasis_apply_basis
assert_no_sorry UnboundedOperator.diagOnBasis_hasEigenvalue
end PhysProof
-- ============================================================
