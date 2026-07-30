/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The spectrum of the abstract diagonal operator on a Hilbert basis (s606)

The s588→s604 arc computed the spectrum of the *unbounded* maximal multiplication
operator `D_max` (a `LinearPMap`) on `ℓ²(ℕ, ℂ)`: `σ(D_max) = closure {λₖ}`. The s605
module `DiagonalOnHilbertBasis.lean` lifted the *bounded* picture to a Hilbert basis,
building `diagOnBasis b c M hM : H →L H` (norm `≤ M`) — but deferred its spectrum.

This module closes that gap for the **bounded** operator, in the Banach-algebra sense
(`spectrum ℂ` of a `ContinuousLinearMap`, an element of the Banach algebra `H →L[ℂ] H`).
Two results:

1. **`mulLp_spectrum`** — for the bounded sector-scaling operator `mulLp c` on
   `ℓ²(ι, ℂ)`, `σ(mulLp c) = closure (Set.range c)`. This is the *essential range* of
   the symbol; under counting measure (a discrete index `ι`) the essential range is the
   topological closure of the actual range, since every index carries positive mass.
   - `⊇`: each `c i` is an eigenvalue (eigenvector `lp.single 2 i 1`), eigenvalues lie
     in the spectrum, and the spectrum is closed.
   - `⊆`: for `z ∉ closure (range c)`, `(z - c i)` is uniformly bounded below by
     `infDist z (range c) > 0`, so `mulLp (fun i => (z - c i)⁻¹)` is a bounded two-sided
     inverse of `z·1 - mulLp c` — the s602 resolvent argument, recast for the bounded
     operator's algebra.

2. **`diagOnBasis_spectrum`** — transports (1) across the isometry `b.repr`:
   `σ(diagOnBasis b c M hM) = closure (Set.range c)`. The transport is conjugation by the
   continuous-linear *equiv* `b.repr`; since Mathlib carries `LinearEquiv.conj` only for
   bare `Module.End` (not continuous endomorphisms), we hand-roll the (elementary)
   `IsUnit`-conjugation transport on `H →L[ℂ] H`.

Charter Layer 1 (the unbounded-operator spectral theorem — bounded layer, spectrum).
No axiom, no sorry — the spectrum is read off the diagonal, as in s602 (no Nelson).

## References
* Reed-Simon, *Methods of Modern Mathematical Physics I*, VII.3 (multiplication
  operators; spectrum = essential range of the symbol).
* Conway, *A Course in Functional Analysis*, IX.2 (diagonalisable operators).
-/

/- @dashboard
id: diagonal_spectrum_hb
label: Diagonal operator spectrum (DiagonalSpectrumOnHilbertBasis)
phase: 1
difficulty: medium
blocks:
blockedBy: diagonal_on_hb
desc: Computes the full Banach-algebra spectrum of the bounded diagonal operator: mulLp_spectrum proves σ(mulLp c) = closure (range c) on ℓ²(ι, ℂ), and diagOnBasis_spectrum transports it to any Hilbert basis via a hand-rolled conjugation-invariance lemma (spectrum_conjL) for continuous linear equivs.
relevance: The keystone of the bounded diagonal chain: the adjoint (s607), eigenstate (s608), and mass-gap (s609) modules all read their results off diagOnBasis_spectrum. The inclusion σ ⊆ closure (range c) is a genuine resolvent construction — for z outside the closed range, mulLp of the inverted symbol is a bounded two-sided inverse — and spectrum_conjL fills a transport lemma Mathlib carries only for bare Module.End. Bounded counterpart of the unbounded diagOpMax_spectrum (s604).
ref: PhysProof/Analysis/UnboundedOperator/DiagonalOnHilbertBasis.lean, PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Spectrum — functional analysis (Wikipedia) | https://en.wikipedia.org/wiki/Spectrum_(functional_analysis) | wiki
  - Resolvent formalism (Wikipedia) | https://en.wikipedia.org/wiki/Resolvent_formalism | wiki
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
---
# Spectrum of the abstract diagonal operator

`σ(diagOnBasis b c) = closure (range c)` — the essential range of the symbol
under counting measure. Proved by eigenvalue containment one way and an explicit
bounded resolvent the other, then transported across `b.repr` by the in-house
conjugation-invariance lemma `spectrum_conjL`. Built in s606; sorry-free, no
axioms.
-/
/- PLAIN
Take a volume-limited mixing desk that scales channel i by the number c i. The file computes its **spectrum** — the set of test values z at which the operation of shifting by z and then undoing it becomes impossible — as exactly the scale factors plus their limit points, and shows that rewiring the desk through any reversible change of coordinates leaves that set unchanged.
confidence: 74
breaks: undoing becomes impossible compresses non-invertibility in the operator algebra, and the allowed coordinate changes are arbitrary continuous linear equivalences, not mere channel relabelings
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="46" x2="72" y2="46" stroke="var(--text3)"/>
  <circle cx="18" cy="46" r="2" fill="var(--text2)" stroke="none"/>
  <circle cx="30" cy="46" r="2" fill="var(--text2)" stroke="none"/>
  <circle cx="39" cy="46" r="2" fill="var(--text2)" stroke="none"/>
  <circle cx="46" cy="46" r="2" fill="var(--text2)" stroke="none"/>
  <circle cx="51" cy="46" r="2" fill="var(--text2)" stroke="none"/>
  <circle cx="58" cy="46" r="3" stroke="var(--amber)"/>
  <path d="M52 30 C 55 34, 57 38, 58 43" stroke="var(--amber)" stroke-dasharray="2 2"/>
  <text x="30" y="26" font-size="7" fill="var(--amber)" stroke="none">the dots sneak up on it</text>
  <text x="8" y="64" font-size="7" fill="var(--text3)" stroke="none">spectrum keeps the sneaked-up point too</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.DiagonalOnHilbertBasis
import Mathlib.Analysis.Normed.Algebra.Spectrum
import Mathlib.Util.AssertNoSorry

open scoped ENNReal

namespace PhysProof

namespace UnboundedOperator

/-! ### A generic obstruction: a non-injective operator is not a unit -/

/-- **An operator killing a nonzero vector is not a unit.** If `u x = 0` for some
`x ≠ 0`, then `u` cannot be invertible in the Banach algebra `M →L[ℂ] M` — a left
inverse would force `x = 0`. This is the bounded-operator form of "eigenvalue ⇒ in the
spectrum". -/
lemma notIsUnit_of_apply_eq_zero {M : Type*} [NormedAddCommGroup M] [NormedSpace ℂ M]
    {u : M →L[ℂ] M} {x : M} (hx : x ≠ 0) (hux : u x = 0) : ¬ IsUnit u := by
  rintro ⟨w, rfl⟩
  apply hx
  calc x = ((w⁻¹ : (M →L[ℂ] M)ˣ) : M →L[ℂ] M) (((w : (M →L[ℂ] M)ˣ) : M →L[ℂ] M) x) := by
            rw [← ContinuousLinearMap.mul_apply, ← Units.val_mul, inv_mul_cancel,
              Units.val_one, ContinuousLinearMap.one_apply]
    _ = ((w⁻¹ : (M →L[ℂ] M)ˣ) : M →L[ℂ] M) 0 := by rw [hux]
    _ = 0 := map_zero _

/-! ### The spectrum of `mulLp` on `ℓ²(ι, ℂ)` (essential range of the symbol) -/

variable {ι : Type*} [Nonempty ι]

/-- Abbreviation: the `ℓ²` Hilbert sum over the constant `ℂ` family — the space the
abstract diagonal operator's symbol lives on. -/
local notation "ℂℓ²" => lp (fun _ : ι => ℂ) 2

open scoped Classical in
/-- **`mulLp c` scales the basis vector `single i 1` by `c i`** — the eigen-equation
`mulLp c (eᵢ) = c i • eᵢ`. The `i`-th coordinate `single i 1` is an eigenvector with
eigenvalue `c i`. (`lp.single` needs `DecidableEq ι`; supplied classically since the
spectrum statements downstream carry no decidability data.) -/
lemma mulLp_single (c : ι → ℂ) (M : ℝ) (hM : ∀ i, ‖c i‖ ≤ M) (i : ι) :
    mulLp (E := fun _ : ι => ℂ) c M hM (lp.single 2 i 1) = c i • lp.single 2 i 1 := by
  apply lp.ext
  funext j
  simp only [mulLp_apply, lp.coeFn_smul, Pi.smul_apply, smul_eq_mul, lp.coeFn_single,
    Pi.single_apply]
  split_ifs with h
  · rw [h]
  · rw [mul_zero, mul_zero]

omit [Nonempty ι] in
open scoped Classical in
/-- The basis vector `single i 1` is nonzero (its `i`-th coordinate is `1`). -/
lemma single_one_ne_zero' (i : ι) : (lp.single (E := fun _ : ι => ℂ) 2 i (1 : ℂ)) ≠ 0 := by
  intro h
  have h1 : (lp.single (E := fun _ : ι => ℂ) 2 i (1 : ℂ)) i = 1 := lp.single_apply_self 2 i 1
  rw [h] at h1
  simp only [lp.coeFn_zero, Pi.zero_apply] at h1
  exact one_ne_zero h1.symm

/-- **Each `c i` is in the spectrum of `mulLp c`** — it is an eigenvalue, with
eigenvector `single i 1 ≠ 0`, so `algebraMap (c i) - mulLp c` is not injective, hence
not a unit. -/
lemma mulLp_symbol_mem_spectrum (c : ι → ℂ) (M : ℝ) (hM : ∀ i, ‖c i‖ ≤ M) (i : ι) :
    c i ∈ spectrum ℂ (mulLp (E := fun _ : ι => ℂ) c M hM) := by
  rw [spectrum.mem_iff]
  refine notIsUnit_of_apply_eq_zero (single_one_ne_zero' i) ?_
  rw [ContinuousLinearMap.sub_apply, ContinuousLinearMap.algebraMap_apply, mulLp_single,
    sub_self]

/-- **`closure (Set.range c) ⊆ σ(mulLp c)`** — every symbol value is an eigenvalue, and
the spectrum is closed, so it contains the closure of the range. -/
theorem mulLp_closure_range_subset_spectrum (c : ι → ℂ) (M : ℝ) (hM : ∀ i, ‖c i‖ ≤ M) :
    closure (Set.range c) ⊆ spectrum ℂ (mulLp (E := fun _ : ι => ℂ) c M hM) := by
  refine closure_minimal ?_ (spectrum.isClosed _)
  rintro _ ⟨i, rfl⟩
  exact mulLp_symbol_mem_spectrum c M hM i

/-- **`σ(mulLp c) ⊆ closure (Set.range c)`** — for `z` outside the closed range, the
diagonal operator `mulLp (fun i => (z - c i)⁻¹)` (bounded by `1/infDist(z, range c)`,
positive because `z` is outside a closed set) is a two-sided inverse of `z·1 - mulLp c`,
so `z` is in the resolvent set. The bounded analogue of `diagOpMax_spectrum_subset`. -/
theorem mulLp_spectrum_subset (c : ι → ℂ) (M : ℝ) (hM : ∀ i, ‖c i‖ ≤ M) :
    spectrum ℂ (mulLp (E := fun _ : ι => ℂ) c M hM) ⊆ closure (Set.range c) := by
  intro z hz
  by_contra hznot
  -- `d := infDist z (range c) > 0` since `z` is outside the closed range.
  have hdpos : 0 < Metric.infDist z (Set.range c) :=
    (Metric.infDist_pos_iff_notMem_closure (Set.range_nonempty c)).mp hznot
  -- `z - c i ≠ 0`: else `z = c i ∈ range c ⊆ closure (range c)`.
  have hne : ∀ i, z - c i ≠ 0 := by
    intro i h
    rw [sub_eq_zero] at h
    exact hznot (subset_closure ⟨i, h.symm⟩)
  -- The resolvent symbol `(z - c i)⁻¹` is uniformly bounded by `1 / d`.
  have hbound : ∀ i, ‖(z - c i)⁻¹‖ ≤ 1 / Metric.infDist z (Set.range c) := by
    intro i
    have hle : Metric.infDist z (Set.range c) ≤ ‖z - c i‖ := by
      rw [← dist_eq_norm]
      exact Metric.infDist_le_dist_of_mem ⟨i, rfl⟩
    rw [norm_inv, ← one_div]
    exact one_div_le_one_div_of_le hdpos hle
  -- `z·1 - mulLp c` is a unit (two-sided inverse), so `z ∈ resolventSet = σᶜ`.
  refine (spectrum.notMem_iff.mpr ?_) hz
  refine ⟨⟨algebraMap ℂ (ℂℓ² →L[ℂ] ℂℓ²) z - mulLp (E := fun _ : ι => ℂ) c M hM,
    mulLp (E := fun _ : ι => ℂ) (fun i => (z - c i)⁻¹)
      (1 / Metric.infDist z (Set.range c)) hbound, ?_, ?_⟩, rfl⟩
  · -- right inverse: `(z·1 - mulLp c) * mulLp((z-c)⁻¹) = 1`
    apply ContinuousLinearMap.ext; intro x
    rw [ContinuousLinearMap.mul_apply, ContinuousLinearMap.one_apply]
    apply lp.ext; funext i
    simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.algebraMap_apply,
      lp.coeFn_sub, Pi.sub_apply, lp.coeFn_smul, Pi.smul_apply, mulLp_apply, smul_eq_mul]
    field_simp [hne i]
  · -- left inverse: `mulLp((z-c)⁻¹) * (z·1 - mulLp c) = 1`
    apply ContinuousLinearMap.ext; intro x
    rw [ContinuousLinearMap.mul_apply, ContinuousLinearMap.one_apply]
    apply lp.ext; funext i
    simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.algebraMap_apply,
      lp.coeFn_sub, Pi.sub_apply, lp.coeFn_smul, Pi.smul_apply, mulLp_apply, smul_eq_mul]
    field_simp [hne i]

/-- **The spectrum of the bounded multiplication operator is the closure of its symbol
range** — `σ(mulLp c) = closure (Set.range c)`. The complete, axiom-free spectrum of a
bounded diagonal operator on `ℓ²(ι, ℂ)`: exactly the essential range of the coefficient
sequence. The bounded counterpart of `diagOpMax_spectrum` (s604). -/
theorem mulLp_spectrum (c : ι → ℂ) (M : ℝ) (hM : ∀ i, ‖c i‖ ≤ M) :
    spectrum ℂ (mulLp (E := fun _ : ι => ℂ) c M hM) = closure (Set.range c) :=
  Set.Subset.antisymm (mulLp_spectrum_subset c M hM) (mulLp_closure_range_subset_spectrum c M hM)

-- Inline tests (CLAUDE.md §Test inline).
#check @mulLp_spectrum

/-! ### Transport to the abstract diagonal operator via conjugation by `b.repr` -/

section Conjugation

variable {X Y : Type*} [NormedAddCommGroup X] [NormedSpace ℂ X]
  [NormedAddCommGroup Y] [NormedSpace ℂ Y]

/-- **Conjugation by a continuous linear equiv preserves units (one direction).** If
`B : Y →L Y` is a unit, so is its conjugate `e.symm ∘ B ∘ e : X →L X` — the conjugate of
the inverse is the inverse of the conjugate. -/
lemma isUnit_conj_of (e : X ≃L[ℂ] Y) {B : Y →L[ℂ] Y} (h : IsUnit B) :
    IsUnit ((e.symm : Y →L[ℂ] X).comp (B.comp (e : X →L[ℂ] Y))) := by
  obtain ⟨u, rfl⟩ := h
  refine ⟨⟨(e.symm : Y →L[ℂ] X).comp (((u : (Y →L[ℂ] Y)ˣ) : Y →L[ℂ] Y).comp (e : X →L[ℂ] Y)),
           (e.symm : Y →L[ℂ] X).comp
             (((u⁻¹ : (Y →L[ℂ] Y)ˣ) : Y →L[ℂ] Y).comp (e : X →L[ℂ] Y)), ?_, ?_⟩, rfl⟩
  · apply ContinuousLinearMap.ext; intro x
    simp only [ContinuousLinearMap.mul_apply, ContinuousLinearMap.comp_apply,
      ContinuousLinearMap.one_apply, ContinuousLinearEquiv.coe_coe,
      ContinuousLinearEquiv.apply_symm_apply]
    rw [← ContinuousLinearMap.mul_apply, Units.mul_inv, ContinuousLinearMap.one_apply,
      ContinuousLinearEquiv.symm_apply_apply]
  · apply ContinuousLinearMap.ext; intro x
    simp only [ContinuousLinearMap.mul_apply, ContinuousLinearMap.comp_apply,
      ContinuousLinearMap.one_apply, ContinuousLinearEquiv.coe_coe,
      ContinuousLinearEquiv.apply_symm_apply]
    rw [← ContinuousLinearMap.mul_apply, Units.inv_mul, ContinuousLinearMap.one_apply,
      ContinuousLinearEquiv.symm_apply_apply]

/-- Conjugating back by `e` recovers `B` from `e.symm ∘ B ∘ e`. -/
lemma comp_conj_comp_symm (e : X ≃L[ℂ] Y) (B : Y →L[ℂ] Y) :
    (e : X →L[ℂ] Y).comp
      (((e.symm : Y →L[ℂ] X).comp (B.comp (e : X →L[ℂ] Y))).comp (e.symm : Y →L[ℂ] X)) = B := by
  apply ContinuousLinearMap.ext; intro y
  simp only [ContinuousLinearMap.comp_apply, ContinuousLinearEquiv.coe_coe,
    ContinuousLinearEquiv.apply_symm_apply]

/-- **Conjugation by a continuous linear equiv preserves units (iff).** -/
lemma isUnit_conjL (e : X ≃L[ℂ] Y) (B : Y →L[ℂ] Y) :
    IsUnit ((e.symm : Y →L[ℂ] X).comp (B.comp (e : X →L[ℂ] Y))) ↔ IsUnit B := by
  refine ⟨fun h => ?_, isUnit_conj_of e⟩
  simpa only [ContinuousLinearEquiv.symm_symm, comp_conj_comp_symm]
    using isUnit_conj_of e.symm h

/-- The shift conjugates: `z·1 - (e.symm ∘ A ∘ e) = e.symm ∘ (z·1 - A) ∘ e`, because the
scalar `z·1` is fixed by conjugation (`e.symm ∘ (z·1) ∘ e = z·1`). -/
lemma algebraMap_sub_conj (e : X ≃L[ℂ] Y) (A : Y →L[ℂ] Y) (z : ℂ) :
    algebraMap ℂ (X →L[ℂ] X) z - (e.symm : Y →L[ℂ] X).comp (A.comp (e : X →L[ℂ] Y))
      = (e.symm : Y →L[ℂ] X).comp
          ((algebraMap ℂ (Y →L[ℂ] Y) z - A).comp (e : X →L[ℂ] Y)) := by
  apply ContinuousLinearMap.ext; intro x
  simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.comp_apply,
    ContinuousLinearMap.algebraMap_apply, ContinuousLinearEquiv.coe_coe, map_sub, map_smul,
    ContinuousLinearEquiv.symm_apply_apply]

/-- **Spectrum is invariant under conjugation by a continuous linear equiv.**
`σ(e.symm ∘ A ∘ e) = σ(A)`. Mathlib carries `LinearEquiv.conj` only on bare `Module.End`;
this is the (elementary) `ContinuousLinearMap`-algebra version, the lever the abstract
diagonal operator's spectrum transport needs. -/
theorem spectrum_conjL (e : X ≃L[ℂ] Y) (A : Y →L[ℂ] Y) :
    spectrum ℂ ((e.symm : Y →L[ℂ] X).comp (A.comp (e : X →L[ℂ] Y))) = spectrum ℂ A := by
  ext z
  simp only [spectrum.mem_iff]
  rw [algebraMap_sub_conj e A z, not_iff_not]
  exact isUnit_conjL e (algebraMap ℂ (Y →L[ℂ] Y) z - A)

end Conjugation

/-- **The spectrum of the abstract diagonal operator** `σ(diagOnBasis b c M hM) = closure
(Set.range c)`. Transports `mulLp_spectrum` across the isometric isomorphism `b.repr` by
conjugation — the coordinate-free statement of a bounded diagonal operator's spectrum on
any Hilbert space with an orthonormal basis. Closes the s605 deferral. Axiom-clean. -/
theorem diagOnBasis_spectrum {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    (b : HilbertBasis ι ℂ H) (c : ι → ℂ) (M : ℝ) (hM : ∀ i, ‖c i‖ ≤ M) :
    spectrum ℂ (diagOnBasis b c M hM) = closure (Set.range c) := by
  have hconj : diagOnBasis b c M hM
      = (b.repr.toContinuousLinearEquiv.symm : (lp (fun _ : ι => ℂ) 2) →L[ℂ] H).comp
          ((mulLp (E := fun _ : ι => ℂ) c M hM).comp
            (b.repr.toContinuousLinearEquiv : H →L[ℂ] (lp (fun _ : ι => ℂ) 2))) := by
    apply ContinuousLinearMap.ext; intro x
    rw [diagOnBasis_apply]
    simp only [ContinuousLinearMap.comp_apply, ContinuousLinearEquiv.coe_coe,
      LinearIsometryEquiv.coe_toContinuousLinearEquiv,
      LinearIsometryEquiv.coe_symm_toContinuousLinearEquiv]
  rw [hconj, spectrum_conjL, mulLp_spectrum]

#check @diagOnBasis_spectrum

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s606): the bounded multiplication operator's spectrum is
-- entirely sorry-free and axiom-clean (no Nelson — read off the diagonal as in s602).
namespace PhysProof
assert_no_sorry UnboundedOperator.notIsUnit_of_apply_eq_zero
assert_no_sorry UnboundedOperator.mulLp_single
assert_no_sorry UnboundedOperator.mulLp_symbol_mem_spectrum
assert_no_sorry UnboundedOperator.mulLp_closure_range_subset_spectrum
assert_no_sorry UnboundedOperator.mulLp_spectrum_subset
assert_no_sorry UnboundedOperator.mulLp_spectrum
assert_no_sorry UnboundedOperator.isUnit_conj_of
assert_no_sorry UnboundedOperator.isUnit_conjL
assert_no_sorry UnboundedOperator.spectrum_conjL
assert_no_sorry UnboundedOperator.diagOnBasis_spectrum
end PhysProof
-- ============================================================
