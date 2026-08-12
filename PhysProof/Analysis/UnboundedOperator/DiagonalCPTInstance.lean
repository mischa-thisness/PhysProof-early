/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The CPT ladder, worked end-to-end in the diagonal model (s720)

The CPT mass-gap ladder (sessions 711 → 714 → 716) reduced
`cpt_preserves_mass_gap` to one missing rung: *operator-level symmetry
implies spectral-window symmetry* — in the general Wightman setting that
rung needs the `poincareRep ↔ spectralMeasureH` wiring decision
(prop-2026-06-15-002) plus the spectral functional calculus. This module
proves the rung — and with it the WHOLE ladder — in the diagonal model,
where the s717 `diagPVM` makes every spectral projection explicit. All
proved, no axiom, no sorry:

* `coordCLM` — the coordinate functional `x ↦ (b.repr x) i` as a
  continuous linear map (1-Lipschitz, by `lp.norm_apply_le_norm`);
* `repr_theta_matrix_eigen` — **the eigen-block-diagonality of any
  commuting antiunitary**: if `Θ T = T Θ` then the "matrix" of `Θ`
  vanishes between distinct eigenvalues, `(b.repr (Θ (b j))) i = 0`
  whenever `lam i ≠ lam j` (antilinearity conjugates the eigenvalue;
  reality keeps it);
* `repr_theta_apply` — the coordinates of `Θ x`: pushing the basis
  expansion `x = Σ xⱼ • bⱼ` through `Θ` (continuity + additivity +
  conjugate-homogeneity) and reading coordinate `i`:
  `(Θx)ᵢ = Σ'ⱼ x̄ⱼ · (Θ bⱼ)ᵢ`;
* `suppIn_theta` — **block invariance**: `Θ` preserves every spectral
  support block `{x | ∀ i, lam i ∉ S → xᵢ = 0}` (each tsum term dies:
  same-eigenvalue indices by support, different-eigenvalue indices by
  eigen-block-diagonality);
* `diagProj_comm_of_operator_comm` — **THE RUNG**: `Θ T = T Θ` implies
  `Θ E(S) = E(S) Θ` for every Borel `S` (split along the block and its
  complement, both `Θ`-invariant);
* `diagPVM_conj_fixed_of_operator_comm` — equivalently, the diagonal
  PVM is conjugation-FIXED (via the s714 bridge
  `conjPVM_fixed_iff_commutes`);
* `diag_window_stability` — **the ladder's conclusion, end-to-end**:
  for a commuting antiunitary involution, every vector in the spectral
  window `[Δ, Δ+ε]` maps to a vector in the same window with the same
  norm — the "lightest state is its own CPT conjugate" statement of
  `cpt_preserves_mass_gap`, discharged in the model. Composing further:
  by s830's `commutes_integralBoundedContinuous_of_fixed`, `Θ` also commutes with
  every real bounded Borel function of `T` continuous on the spectrum.

Honesty scope: this is the WORKED INSTANCE of the general ladder, not
its discharge. (Update s799: the general `cpt_preserves_mass_gap`
(CPTTheorem.lean) is now PROVED — the wiring landed as the
`translations_generated` field, and Borel-grade spectral uniqueness
substituted for the once-missing tie `E(S) = 1_S(T)`. This file keeps
its original role: every step of the general argument was rehearsed
here first with kernel-checked witnesses.)

Physics: for a diagonalizable Hamiltonian, ANY antiunitary symmetry
commuting with it — CPT, time-reversal — preserves every spectral
window and every eigenspace: symmetry of the generator is symmetry of
the whole spectral resolution. Streater & Wightman Thm 4-4, at last
with every step visible.

Charter Layer 1 — unbounded-operator spectral theory. No axiom, no sorry.

## References
* Streater & Wightman, *PCT, Spin and Statistics*, Thm 4-4.
* Wigner, *Group Theory*, App. Ch. 26 — commuting antiunitary
  symmetries and eigenspace preservation.
-/

/- @dashboard
id: diagonal_cpt_instance
label: CPT Ladder Worked in the Diagonal Model (DiagonalCPTInstance)
phase: 1
difficulty: hard
blocks:
blockedBy:
desc: Proves, in the diagonal model, the missing rung of the CPT mass-gap ladder: an antiunitary involution Θ commuting with the diagonal operator commutes with every spectral projection E(S) (diagProj_comm_of_operator_comm), fixes the diagonal PVM under conjugation, and preserves every spectral window [Δ, Δ+ε] with norm — diag_window_stability, the "lightest state is its own CPT conjugate" statement.
relevance: The s711→s716 ladder reduced cpt_preserves_mass_gap to one rung — operator-level symmetry implies spectral-window symmetry — which in the general Wightman setting still needs the poincareRep-spectralMeasureH wiring decision plus the spectral theorem. Here the s717 diagPVM makes every projection explicit, so the rung and the whole ladder become theorems: eigen-block-diagonality of the commuting antiunitary (repr_theta_matrix_eigen), block invariance (suppIn_theta), projection commutation, window stability. Honesty scope is explicit: this is the WORKED INSTANCE, not the discharge — and s799 landed the general rung (translations_generated + Borel-grade spectral uniqueness), so cpt_preserves_mass_gap is now proved; this file remains its kernel-checked rehearsal.
ref: PhysProof/Analysis/UnboundedOperator/DiagonalMassGap.lean, PhysProof/Analysis/UnboundedOperator/AntiunitaryFunctionalCalculus.lean, PhysProof/Analysis/UnboundedOperator/DiagonalEigenstatesOnHilbertBasis.lean, PhysProof/Physics/QFT/Axioms/CPTTheorem.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Streater & Wightman, PCT Spin and Statistics | https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that | book
  - Projection-valued measure (Wikipedia) | https://en.wikipedia.org/wiki/Projection-valued_measure | wiki
  - Wightman axioms (Wikipedia) | https://en.wikipedia.org/wiki/Wightman_axioms | wiki
---
# The CPT ladder, worked end-to-end in the diagonal model

For a diagonalizable Hamiltonian, any commuting antiunitary symmetry — CPT,
time-reversal — preserves every spectral projection and every spectral window:
`diagProj_comm_of_operator_comm` proves the ladder's missing rung, and
`diag_window_stability` delivers the `cpt_preserves_mass_gap` conjuncts in the
model (Streater–Wightman Thm 4-4 shape, every step kernel-checked). Sorry-free,
no axioms — built as a worked *instance* while the general theorem was open.
(s799: the general `cpt_preserves_mass_gap` is now PROVED — not via a
functional-calculus tie `E(S) = 1_S(T)`, but via Borel-grade uniqueness of
the spectral measure, `AntiunitaryBorelConjugation.lean`. This model remains
the pedagogical rehearsal of the ladder.)
-/
/- PLAIN
Think of a machine that sorts coins into bins by weight, and a mirror move that flips each coin over. This file proves that when flipping and sorting can be done in either order with the same outcome, a flipped coin always lands in the very bin it came from — so the empty stretch between the zero bin and the lightest occupied bin, the **mass gap**, survives the flip. The proof covers the fully explicit model machine, while honestly recording that the general machine still awaits one missing part.
confidence: 78
breaks: coins are vectors that can occupy superpositions of bins, and the flip is antilinear — it conjugates complex coefficients — which no physical coin shows
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="40" y1="8" x2="40" y2="56" stroke="var(--text3)" stroke-dasharray="3 3"/>
  <circle cx="18" cy="20" r="2.4" fill="var(--green)" stroke="none"/><circle cx="62" cy="20" r="2.4" fill="var(--green)" stroke="none"/>
  <circle cx="24" cy="32" r="2.4" fill="var(--green)" stroke="none"/><circle cx="56" cy="32" r="2.4" fill="var(--green)" stroke="none"/>
  <circle cx="30" cy="44" r="2.4" fill="var(--green)" stroke="none"/><circle cx="50" cy="44" r="2.4" fill="var(--green)" stroke="none"/>
  <path d="M18 62 h44" stroke="var(--green)" stroke-width="2"/>
  <text x="20" y="74" font-size="7" fill="var(--green)" stroke="none">real spectrum: mirror-fixed</text>
  <text x="44" y="14" font-size="6" fill="var(--text3)" stroke="none">time mirror</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.DiagonalMassGap
import PhysProof.Analysis.UnboundedOperator.AntiunitaryFunctionalCalculus
import PhysProof.Analysis.UnboundedOperator.DiagonalEigenstatesOnHilbertBasis
import Mathlib.Util.AssertNoSorry

open scoped ENNReal
open Filter Function

namespace PhysProof

namespace UnboundedOperator

variable {ι : Type*} [Nonempty ι] {H : Type*} [NormedAddCommGroup H]
  [InnerProductSpace ℂ H] [CompleteSpace H]

/-! ### The coordinate functional

(`diagOnBasis_apply_basis` — basis vectors are eigenvectors — comes from
`DiagonalEigenstatesOnHilbertBasis.lean`, s6xx.) -/

/-- The coordinate functional `x ↦ (b.repr x) i` as a continuous linear
    map — linear through `b.repr`, 1-Lipschitz by
    `lp.norm_apply_le_norm`. -/
noncomputable def coordCLM (b : HilbertBasis ι ℂ H) (i : ι) : H →L[ℂ] ℂ :=
  LinearMap.mkContinuous
    { toFun := fun x => (b.repr x : ∀ _ : ι, ℂ) i
      map_add' := fun x y => by
        rw [map_add]
        rfl
      map_smul' := fun a x => by
        rw [map_smul]
        rfl }
    1 (fun x => by
      simp only [LinearMap.coe_mk, AddHom.coe_mk, one_mul]
      calc ‖(b.repr x : ∀ _ : ι, ℂ) i‖
          ≤ ‖b.repr x‖ := lp.norm_apply_le_norm (by norm_num) (b.repr x) i
        _ = ‖x‖ := b.repr.norm_map x)

@[simp] lemma coordCLM_apply (b : HilbertBasis ι ℂ H) (i : ι) (x : H) :
    coordCLM b i x = (b.repr x : ∀ _ : ι, ℂ) i := rfl

/-! ### The commuting antiunitary is eigen-block-diagonal -/

section Theta

variable (Θ : AntiunitaryInvolution H) (b : HilbertBasis ι ℂ H)
  (lam : ι → ℝ) (M : ℝ) (hM : ∀ i, ‖((lam i : ℝ) : ℂ)‖ ≤ M)

/-- **Eigen-block-diagonality.** If `Θ` commutes with the real-symbol
    diagonal operator, its "matrix" vanishes between distinct
    eigenvalues: `(b.repr (Θ (b j))) i = 0` when `lam i ≠ lam j`.
    Antilinearity conjugates the (real) eigenvalue, so `Θ (b j)` is
    again a `lam j`-eigenvector, and eigenvectors of the diagonal
    operator are supported on their own eigenvalue block. -/
lemma repr_theta_matrix_eigen
    (hcomm : ∀ x, Θ.toFun (diagOnBasis b (fun i => (lam i : ℂ)) M hM x)
      = diagOnBasis b (fun i => (lam i : ℂ)) M hM (Θ.toFun x))
    {i j : ι} (hne : lam i ≠ lam j) :
    (b.repr (Θ.toFun (b j)) : ∀ _ : ι, ℂ) i = 0 := by
  have h := hcomm (b j)
  rw [diagOnBasis_apply_basis, Θ.map_smulc] at h
  have hstar : starRingEnd ℂ ((lam j : ℝ) : ℂ) = ((lam j : ℝ) : ℂ) :=
    Complex.conj_ofReal _
  rw [hstar] at h
  -- h : (lam j) • Θ (b j) = T (Θ (b j)); read coordinate i.
  have hcoord := congrArg (fun y => (b.repr y : ∀ _ : ι, ℂ) i) h
  simp only [map_smul, lp.coeFn_smul, Pi.smul_apply, smul_eq_mul,
    diagOnBasis_repr_apply] at hcoord
  -- hcoord : lam j * a = lam i * a  with  a := (repr (Θ bⱼ)) i
  have hfactor : (((lam j : ℝ) : ℂ) - ((lam i : ℝ) : ℂ))
      * (b.repr (Θ.toFun (b j)) : ∀ _ : ι, ℂ) i = 0 := by
    rw [sub_mul, hcoord, sub_self]
  rcases mul_eq_zero.mp hfactor with hz | hz
  · exfalso
    apply hne
    have := sub_eq_zero.mp hz
    exact_mod_cast this.symm
  · exact hz

/-- **The coordinates of `Θ x`**: push the basis expansion through `Θ`
    (continuity + additivity + conjugate-homogeneity) and read
    coordinate `i` through the coordinate functional:
    `(Θx)ᵢ = Σ'ⱼ x̄ⱼ · (Θ bⱼ)ᵢ`. -/
lemma repr_theta_apply (x : H) (i : ι) :
    (b.repr (Θ.toFun x) : ∀ _ : ι, ℂ) i
      = ∑' j, starRingEnd ℂ ((b.repr x : ∀ _ : ι, ℂ) j)
          * (b.repr (Θ.toFun (b j)) : ∀ _ : ι, ℂ) i := by
  -- The basis expansion of x, pushed through Θ.
  have hx := b.hasSum_repr x
  have hθ : HasSum
      (fun j => starRingEnd ℂ ((b.repr x : ∀ _ : ι, ℂ) j) • Θ.toFun (b j))
      (Θ.toFun x) := by
    have hmap := hx.map Θ.addHom Θ.continuous
    have heq : (Θ.addHom ∘ fun j => (b.repr x : ∀ _ : ι, ℂ) j • b j)
        = fun j => starRingEnd ℂ ((b.repr x : ∀ _ : ι, ℂ) j) • Θ.toFun (b j) := by
      funext j
      simp only [Function.comp_apply, AntiunitaryInvolution.addHom_apply]
      exact Θ.map_smulc _ _
    rwa [heq] at hmap
  -- Read coordinate i through the coordinate CLM.
  have hcoord := hθ.map (coordCLM b i) (coordCLM b i).continuous
  have heq2 : ((coordCLM b i) ∘ fun j =>
      starRingEnd ℂ ((b.repr x : ∀ _ : ι, ℂ) j) • Θ.toFun (b j))
      = fun j => starRingEnd ℂ ((b.repr x : ∀ _ : ι, ℂ) j)
          * (b.repr (Θ.toFun (b j)) : ∀ _ : ι, ℂ) i := by
    funext j
    simp [map_smul, smul_eq_mul]
  rw [heq2] at hcoord
  exact (hcoord.tsum_eq).symm

/-! ### Block invariance and the rung -/

/-- The spectral support predicate: `x` lives in the `S`-block of the
    symbol `lam` when its coordinates vanish off `S`. -/
def SuppIn (b : HilbertBasis ι ℂ H) (lam : ι → ℝ) (S : Set ℝ) (x : H) : Prop :=
  ∀ i, lam i ∉ S → (b.repr x : ∀ _ : ι, ℂ) i = 0

/-- `E(S) x = x` exactly on the `S`-block. -/
lemma diagProj_apply_eq_self_iff (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    (S : Set ℝ) (x : H) :
    (diagProj b lam S).toClm x = x ↔ SuppIn b lam S x := by
  constructor
  · intro h i hi
    have := congrArg (fun y => (b.repr y : ∀ _ : ι, ℂ) i) h
    simp only [diagProj_repr_apply, indSymbol_apply_notMem hi, zero_mul] at this
    exact this.symm
  · intro h
    refine eq_of_repr_eq b (fun i => ?_)
    rw [diagProj_repr_apply]
    by_cases hi : lam i ∈ S
    · rw [indSymbol_apply_mem hi, one_mul]
    · rw [indSymbol_apply_notMem hi, zero_mul, h i hi]

/-- `E(S) x = 0` on the complement block. -/
lemma diagProj_apply_eq_zero_of_suppIn_compl (b : HilbertBasis ι ℂ H)
    (lam : ι → ℝ) (S : Set ℝ) (x : H) (h : SuppIn b lam Sᶜ x) :
    (diagProj b lam S).toClm x = 0 := by
  refine eq_of_repr_eq b (fun i => ?_)
  rw [diagProj_repr_apply, map_zero]
  by_cases hi : lam i ∈ S
  · rw [h i (by simpa using hi), mul_zero]
    rfl
  · rw [indSymbol_apply_notMem hi, zero_mul]
    rfl

/-- `E(S) x` always lives in the `S`-block. -/
lemma suppIn_diagProj_apply (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    (S : Set ℝ) (x : H) : SuppIn b lam S ((diagProj b lam S).toClm x) := by
  intro i hi
  rw [diagProj_repr_apply, indSymbol_apply_notMem hi, zero_mul]

/-- The residual `x − E(S) x` lives in the complement block. -/
lemma suppIn_compl_sub_diagProj (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    (S : Set ℝ) (x : H) :
    SuppIn b lam Sᶜ (x - (diagProj b lam S).toClm x) := by
  intro i hi
  have hiS : lam i ∈ S := by simpa using hi
  rw [map_sub]
  simp only [lp.coeFn_sub, Pi.sub_apply, diagProj_repr_apply,
    indSymbol_apply_mem hiS, one_mul, sub_self]

/-- **Block invariance**: a commuting antiunitary preserves every
    spectral support block. Each term of the coordinate tsum dies —
    same-eigenvalue indices by the support hypothesis,
    different-eigenvalue indices by eigen-block-diagonality. -/
lemma suppIn_theta
    (hcomm : ∀ x, Θ.toFun (diagOnBasis b (fun i => (lam i : ℂ)) M hM x)
      = diagOnBasis b (fun i => (lam i : ℂ)) M hM (Θ.toFun x))
    (S : Set ℝ) (x : H) (hx : SuppIn b lam S x) :
    SuppIn b lam S (Θ.toFun x) := by
  intro i hi
  rw [repr_theta_apply Θ b]
  refine (tsum_congr (fun j => ?_)).trans tsum_zero
  by_cases hji : lam j = lam i
  · -- same eigenvalue: the coordinate of x vanishes (lam j ∉ S)
    rw [hx j (hji ▸ hi), map_zero, zero_mul]
  · -- different eigenvalue: the Θ-matrix entry vanishes
    rw [repr_theta_matrix_eigen Θ b lam M hM hcomm (fun h => hji h.symm),
      mul_zero]

/-- **THE RUNG, in the model**: operator-level commutation implies
    commutation with every spectral projection. Split `x` along the
    `S`-block and its complement — both `Θ`-invariant — and apply
    `E(S)` blockwise. This is the implication that, in the general
    Wightman setting, still needs prop-2026-06-15-002 + the spectral
    theorem; here `diagPVM` makes it a theorem. -/
theorem diagProj_comm_of_operator_comm
    (hcomm : ∀ x, Θ.toFun (diagOnBasis b (fun i => (lam i : ℂ)) M hM x)
      = diagOnBasis b (fun i => (lam i : ℂ)) M hM (Θ.toFun x))
    (S : Set ℝ) (x : H) :
    Θ.toFun ((diagProj b lam S).toClm x)
      = (diagProj b lam S).toClm (Θ.toFun x) := by
  set u := (diagProj b lam S).toClm x with hu
  set v := x - u with hv
  have hxdecomp : x = u + v := by rw [hv]; abel
  have hu_supp : SuppIn b lam S u := suppIn_diagProj_apply b lam S x
  have hv_supp : SuppIn b lam Sᶜ v := suppIn_compl_sub_diagProj b lam S x
  have hΘu : SuppIn b lam S (Θ.toFun u) :=
    suppIn_theta Θ b lam M hM hcomm S u hu_supp
  have hΘv : SuppIn b lam Sᶜ (Θ.toFun v) :=
    suppIn_theta Θ b lam M hM hcomm Sᶜ v hv_supp
  calc Θ.toFun u
      = (diagProj b lam S).toClm (Θ.toFun u) :=
        ((diagProj_apply_eq_self_iff b lam S _).mpr hΘu).symm
    _ = (diagProj b lam S).toClm (Θ.toFun u)
          + (diagProj b lam S).toClm (Θ.toFun v) := by
        rw [diagProj_apply_eq_zero_of_suppIn_compl b lam S _ hΘv, add_zero]
    _ = (diagProj b lam S).toClm (Θ.toFun u + Θ.toFun v) := by
        rw [map_add]
    _ = (diagProj b lam S).toClm (Θ.toFun x) := by
        rw [← Θ.map_add, ← hxdecomp]

/-- The diagonal PVM is **conjugation-fixed** under a commuting
    antiunitary — the fixity side of the s714 bridge, now derived
    rather than hypothesized. -/
theorem diagPVM_conj_fixed_of_operator_comm
    (hcomm : ∀ x, Θ.toFun (diagOnBasis b (fun i => (lam i : ℂ)) M hM x)
      = diagOnBasis b (fun i => (lam i : ℂ)) M hM (Θ.toFun x))
    (S : Set ℝ) :
    Θ.conjProj ((diagPVM b lam).proj S) = (diagPVM b lam).proj S := by
  have := (Θ.conjPVM_fixed_iff_commutes (diagPVM b lam)).mpr
    (fun S x => diagProj_comm_of_operator_comm Θ b lam M hM hcomm S x)
  exact this S

/-- **The ladder's conclusion, end-to-end in the model** (the
    `cpt_preserves_mass_gap` conjuncts for the diagonal system): a
    commuting antiunitary involution maps every vector of the spectral
    window `[Δ, Δ+ε]` to a vector of the same window with the same
    norm — the lightest state is its own CPT conjugate. Every rung is
    a kernel-checked theorem: operator symmetry (hypothesis) → PVM
    fixity (`diagPVM_conj_fixed_of_operator_comm`) → projection
    commutation (s714 bridge) → window stability (this statement,
    mirroring the s711 reduction's final step). -/
theorem diag_window_stability
    (hcomm : ∀ x, Θ.toFun (diagOnBasis b (fun i => (lam i : ℂ)) M hM x)
      = diagOnBasis b (fun i => (lam i : ℂ)) M hM (Θ.toFun x))
    (Δ ε : ℝ) (v : H)
    (hv : (diagProj b lam (Set.Icc Δ (Δ + ε))).toClm v = v) :
    ‖Θ.toFun v‖ = ‖v‖ ∧
    (diagProj b lam (Set.Icc Δ (Δ + ε))).toClm (Θ.toFun v) = Θ.toFun v :=
  ⟨Θ.norm_map v, by
    rw [← diagProj_comm_of_operator_comm Θ b lam M hM hcomm _ v, hv]⟩

end Theta

/-! ### Inline regression checks -/

#check @repr_theta_matrix_eigen
#check @suppIn_theta
#check @diagProj_comm_of_operator_comm
#check @diag_window_stability

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s720): the worked CPT ladder is entirely sorry-free.
namespace PhysProof
assert_no_sorry UnboundedOperator.repr_theta_matrix_eigen
assert_no_sorry UnboundedOperator.repr_theta_apply
assert_no_sorry UnboundedOperator.suppIn_theta
assert_no_sorry UnboundedOperator.diagProj_comm_of_operator_comm
assert_no_sorry UnboundedOperator.diagPVM_conj_fixed_of_operator_comm
assert_no_sorry UnboundedOperator.diag_window_stability
end PhysProof
-- ============================================================
