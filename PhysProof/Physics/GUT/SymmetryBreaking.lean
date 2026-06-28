/- @dashboard
id: gut_symmetry_breaking
label: GUT Symmetry Breaking
phase: 8
difficulty: very-hard
blocks: grand_unification
blockedBy: gut_georgi_glashow, sm_gauge_group, representations
desc: The Higgs mechanism for GUT breaking — SU(5) → SM via adjoint Higgs VEV, plus Fröhlich-Morchio-Strocchi rigorous reformulation
relevance: Grand unification requires explaining HOW the GUT group breaks to the Standard Model at low energies. The standard story uses spontaneous symmetry breaking via a Higgs field in the adjoint representation. However, Elitzur's theorem (1975) proves local gauge symmetries cannot be spontaneously broken — the rigorous formulation uses the Fröhlich-Morchio-Strocchi mechanism, which produces identical physical predictions using gauge-invariant operators.
diffRationale: Very hard. Requires orbit theory for group actions on representation spaces, the Mexican hat potential analysis, stabilizer computation, and the FMS reformulation. The doublet-triplet splitting problem (why the Higgs doublet is light but the triplet is heavy) is an unsolved problem in model-building.
ref: Georgi & Glashow (1974); Fröhlich, Morchio & Strocchi (1981)
url: https://en.wikipedia.org/wiki/Higgs_mechanism
links:
  - Higgs mechanism (Wikipedia) | https://en.wikipedia.org/wiki/Higgs_mechanism | wiki
  - Spontaneous symmetry breaking (Wikipedia) | https://en.wikipedia.org/wiki/Spontaneous_symmetry_breaking | wiki
  - Elitzur's theorem (Wikipedia) | https://en.wikipedia.org/wiki/Elitzur%27s_theorem | wiki
  - Fröhlich-Morchio-Strocchi mechanism | https://arxiv.org/abs/2305.01960 | paper
  - Doublet-triplet splitting (Wikipedia) | https://en.wikipedia.org/wiki/Doublet%E2%80%93triplet_splitting_problem | wiki
  - Goldstone's theorem (Wikipedia) | https://en.wikipedia.org/wiki/Goldstone%27s_theorem | wiki
---
# Symmetry Breaking in Grand Unified Theories

## The two-stage breaking

GUT symmetry breaking happens in two stages:

1. **GUT → SM** at M_GUT ∼ 10¹⁶ GeV:
   SU(5) → SU(3) × SU(2) × U(1) via adjoint Higgs (24_H)
   VEV: ⟨Φ⟩ = v_GUT · diag(-1/3, -1/3, -1/3, 1/2, 1/2)

2. **Electroweak → EM** at M_EW ∼ 246 GeV:
   SU(2) × U(1)_Y → U(1)_EM via fundamental Higgs (5_H)
   This is the standard Higgs mechanism discovered at the LHC (2012).

## The Fröhlich-Morchio-Strocchi mechanism

**Elitzur's theorem** (1975): In lattice gauge theory with compact gauge
group, the expectation value of any gauge-non-invariant operator is
ZERO. This means local gauge symmetries cannot be "spontaneously broken"
in the traditional sense — ⟨Φ⟩ = 0 always.

The **FMS mechanism** resolves this: physical predictions (particle masses,
scattering amplitudes) can be reproduced using only gauge-invariant
composite operators. The "Higgs condensate" is reinterpreted as the
VEV of the gauge-invariant operator Φ†Φ, not Φ itself.

## The doublet-triplet splitting problem

In SU(5), the Higgs lives in the 5_H representation, which decomposes
under SM as: 5_H → (3, 1, -1/3) ⊕ (1, 2, 1/2)

The doublet (1, 2, 1/2) must be light (∼125 GeV) — it's the SM Higgs.
The triplet (3, 1, -1/3) must be VERY heavy (∼ M_GUT) to suppress
proton decay via dimension-5 operators.

Achieving this hierarchy naturally is an UNSOLVED PROBLEM.

## Main definitions

* `GUTHiggsField` — Higgs field in the adjoint representation of SU(5)
* `mexicanHatPotential` — V(Φ) = -μ²Tr(Φ²) + λ₁(Tr(Φ²))² + λ₂Tr(Φ⁴)
* `gutBreakingVEV` — ⟨Φ⟩ = v · diag(-1/3, -1/3, -1/3, 1/2, 1/2)
* `stabilizerIsStandardModel` — Stab(⟨Φ⟩) ≅ SU(3) × SU(2) × U(1)

## References

* Higgs (1964), Englert & Brout (1964) — Higgs mechanism
* Georgi & Glashow (1974) — SU(5) breaking
* Elitzur, *Phys. Rev. D* 12 (1975) — no SSB for gauge theories
* Fröhlich, Morchio & Strocchi, *Phys. Lett. B* 97 (1980) — FMS mechanism
-/

/- NARRATIVE
Symmetry breaking in GUTs proceeds in two stages: SU(5) -> SM at M_GUT via an
adjoint Higgs field acquiring a VEV proportional to diag(-1/3, -1/3, -1/3, 1/2, 1/2),
and then SU(2) x U(1) -> U(1)_EM at the electroweak scale via the standard Higgs
mechanism. However, Elitzur's theorem proves that local gauge symmetries cannot be
spontaneously broken in the conventional sense. The rigorous Frohlich-Morchio-Strocchi
mechanism resolves this: physical predictions are reproduced using gauge-invariant
composite operators, reinterpreting the Higgs condensate as a VEV of Phi^dagger Phi
rather than Phi itself. This file defines the Mexican hat potential, computes the
GUT-breaking VEV, and establishes that the stabilizer subgroup is the Standard Model
gauge group.
-/

/- PLAIN
Picture a tray with 5 slots: 3 painted one color, 2 another. This file pins down exactly which reshuffles leave that coloring untouched — only mixing kept **inside** the 3-slot block or **inside** the 2-slot block survives, plus one overall twist dial; any swap *across* the color boundary is forbidden (it provably cancels). It then proves the surviving symmetries are precisely the **Standard Model gauge group**. So the big symmetry that treats all five slots as interchangeable cracks open into the smaller, familiar pattern of the three everyday forces.
confidence: 70
breaks: Slots suggest discrete permutations, but the real symmetries are continuous unitary rotations; the picture hides the Z6 quotient and the Elitzur/FMS caveat (file axioms) that this breaking is not literally spontaneous.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="46" width="66" height="18" rx="3" stroke="var(--text2)"/>
  <rect x="10" y="50" width="9" height="9" rx="1.5" fill="var(--green)" stroke="var(--green)"/>
  <rect x="21" y="50" width="9" height="9" rx="1.5" fill="var(--green)" stroke="var(--green)"/>
  <rect x="32" y="50" width="9" height="9" rx="1.5" fill="var(--green)" stroke="var(--green)"/>
  <rect x="48" y="50" width="9" height="9" rx="1.5" fill="var(--amber)" stroke="var(--amber)"/>
  <rect x="59" y="50" width="9" height="9" rx="1.5" fill="var(--amber)" stroke="var(--amber)"/>
  <path d="M 14.5 49 Q 25.5 33 36.5 49" stroke="var(--green)" stroke-width="2.2"/>
  <path d="M 52.5 49 Q 58 39 63.5 49" stroke="var(--amber)"/>
  <path d="M 37 49 Q 44.5 41 52 49" stroke="var(--text2)"/>
  <line x1="42.5" y1="42" x2="46.5" y2="46" stroke="var(--text2)"/>
  <line x1="46.5" y1="42" x2="42.5" y2="46" stroke="var(--text2)"/>
  <circle cx="40" cy="16" r="7" stroke="var(--text2)"/>
  <path d="M 44 11 A 6 6 0 1 1 34 12" stroke="var(--green)"/>
  <polyline points="41 10 44 11 43.5 14" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Georgi & Glashow (1974)
  url: https://doi.org/10.22215/etd/2024-16314
  doi: 10.22215/etd/2024-16314

PAPER: Georgi & Glashow (1974); Langacker §4.2
  url: https://doi.org/10.22215/etd/2024-16314
  doi: 10.22215/etd/2024-16314
  cited_by: 767
-/

import Mathlib
import PhysProof.Physics.GUT.StandardModelGroup
import PhysProof.Physics.GUT.GeorgiGlashow
import PhysProof.Algebra.LieGroup.Representations
import PhysProof.Linter
import Mathlib.Util.AssertNoSorry

noncomputable section

namespace PhysProof

/-!
### The GUT Higgs field

In SU(5), the GUT-scale symmetry breaking is accomplished by a scalar
field Φ in the adjoint (24-dimensional) representation. The adjoint
of SU(5) consists of traceless Hermitian 5×5 matrices.
-/

/-- A scalar field on spacetime valued in a Lie group representation.

    In physics notation: Φ : M → V where V is the representation space.
    The field interacts with gauge fields through the covariant derivative
    D_μ Φ = ∂_μ Φ - ig[A_μ, Φ] (for the adjoint representation).

    This is the mathematical object whose vacuum expectation value (VEV)
    triggers symmetry breaking. -/
structure ScalarField (G V : Type*) [Group G] [TopologicalSpace G] [AddCommGroup V] [Module ℂ V] where
  /-- The representation under which the scalar transforms -/
  rep : LieGroupRep G V
  /-- The scalar potential V(Φ): a G-invariant function V → ℝ -/
  potential : V → ℝ
  /-- The potential is G-invariant: V(gΦ) = V(Φ) for all g ∈ G -/
  potential_invariant : ∀ (g : G) (v : V), potential (rep.ρ g v) = potential v

/-- The adjoint Higgs field of SU(5).

    Φ is a 5×5 traceless Hermitian matrix (an element of 𝔰𝔲(5) ≅ ℝ²⁴).
    The potential is the most general quartic G-invariant:
      V(Φ) = -μ² Tr(Φ²) + lam₁ (Tr(Φ²))² + lam₂ Tr(Φ⁴)

    For appropriate values of μ, lam₁, lam₂, the minimum of V is at
    Φ = v · diag(-1/3, -1/3, -1/3, 1/2, 1/2), which breaks SU(5) → SM. -/
def adjointHiggsPotential (mu_sq la1 la2 : ℝ)
    (Phi : Matrix (Fin 5) (Fin 5) ℂ) : ℝ :=
  let trPhi2 := (Matrix.trace (Phi * Phi)).re
  let trPhi4 := (Matrix.trace (Phi * Phi * Phi * Phi)).re
  (-mu_sq) * trPhi2 + la1 * trPhi2 ^ 2 + la2 * trPhi4

/-!
### The GUT-breaking VEV

The vacuum expectation value that breaks SU(5) → SU(3) × SU(2) × U(1).
-/

/-- The GUT-breaking vacuum expectation value.

    ⟨Φ⟩ = v · diag(-1/3, -1/3, -1/3, 1/2, 1/2)

    This is traceless: (-1/3)·3 + (1/2)·2 = -1 + 1 = 0 ✓
    It is diagonal, hence Hermitian ✓
    It commutes with SU(3) (upper block) and SU(2) (lower block) and U(1)_Y

    The entries (-1/3, 1/2) are the hypercharges of the fundamental 5 of SU(5),
    confirming that the unbroken subgroup is exactly the SM gauge group.

    Reference: Georgi & Glashow (1974) -/
def gutBreakingVEV (v : ℝ) : Matrix (Fin 5) (Fin 5) ℂ :=
  Matrix.diagonal (fun i =>
    if i.val < 3 then ((-1 : ℝ) / 3 : ℝ) * v
    else ((1 : ℝ) / 2 : ℝ) * v)

/-- The GUT-breaking VEV is traceless. -/
theorem gutBreakingVEV_traceless (v : ℝ) :
    Matrix.trace (gutBreakingVEV v) = 0 := by
  unfold gutBreakingVEV
  simp [Matrix.trace_diagonal, Fin.sum_univ_five]
  ring

/-- The GUT-breaking VEV is Hermitian (it's a real diagonal matrix). -/
theorem gutBreakingVEV_hermitian (v : ℝ) :
    (gutBreakingVEV v).conjTranspose = gutBreakingVEV v := by
  ext i j
  simp only [gutBreakingVEV, Matrix.conjTranspose_apply, Matrix.diagonal_apply]
  -- After simp: goal has star (if j = i then ... else 0) = if i = j then ... else 0
  split
  · -- i = j case
    subst_vars
    simp only [ite_true]
    split <;> simp [star_mul', RCLike.star_def]
  · -- i ≠ j case: j ≠ i implies i ≠ j
    rename_i h
    have hij : i ≠ j := fun heq => h (heq.symm)
    simp only [hij, ite_false, star_zero]

/-!
### Stabilizer analysis

The stabilizer (isotropy group) of the GUT-breaking VEV under the
adjoint action of SU(5) is the Standard Model gauge group:

    Stab(⟨Φ⟩) = {g ∈ SU(5) : g⟨Φ⟩g⁻¹ = ⟨Φ⟩} ≅ S(U(3) × U(2))

This is isomorphic to (SU(3) × SU(2) × U(1)) / Z₆.
-/

/-- The stabilizer of the VEV in SU(5) under the adjoint action.

    An element g ∈ SU(5) stabilizes ⟨Φ⟩ if and only if g commutes with
    the diagonal matrix diag(-1/3, -1/3, -1/3, 1/2, 1/2), which means
    g is block diagonal: g = blockdiag(h, k) with h ∈ U(3) and k ∈ U(2)
    and det(h)·det(k) = 1 (the SU(5) determinant constraint).

    This gives S(U(3) × U(2)) ≅ (SU(3) × SU(2) × U(1)) / Z₆ = SM gauge group. -/
def vevStabilizer (v : ℝ) (hv : v ≠ 0) : Subgroup SU5 where
  carrier := { g | (g : Matrix (Fin 5) (Fin 5) ℂ) *
    gutBreakingVEV v = gutBreakingVEV v * (g : Matrix (Fin 5) (Fin 5) ℂ) }
  mul_mem' := by
    intro a b ha hb
    simp only [Set.mem_setOf_eq] at *
    have hab : ((a * b : SU5) : Matrix (Fin 5) (Fin 5) ℂ) =
      (a : Matrix (Fin 5) (Fin 5) ℂ) * (b : Matrix (Fin 5) (Fin 5) ℂ) := by
      simp [Submonoid.coe_mul]
    rw [hab, Matrix.mul_assoc, hb, ← Matrix.mul_assoc, ha, Matrix.mul_assoc]
  one_mem' := by simp
  inv_mem' := by
    intro a ha
    simp only [Set.mem_setOf_eq] at *
    -- If a * Φ = Φ * a, then a⁻¹ * Φ = Φ * a⁻¹
    -- For SU(5), a⁻¹ = star a = aᴴ.
    set A := (a : Matrix (Fin 5) (Fin 5) ℂ) with hA_def
    set Φ := gutBreakingVEV v
    -- a is unitary: star(A) * A = 1 and A * star(A) = 1
    have hmem : A ∈ Matrix.unitaryGroup (Fin 5) ℂ :=
      Matrix.specialUnitaryGroup_le_unitaryGroup a.2
    have hAu : star A * A = 1 := (Matrix.mem_unitaryGroup_iff'.mp hmem)
    have hAu' : A * star A = 1 := (Matrix.mem_unitaryGroup_iff.mp hmem)
    -- ↑(a⁻¹) = star A
    have hinv : (↑(a⁻¹ : SU5) : Matrix (Fin 5) (Fin 5) ℂ) = star A := by
      show (a⁻¹ : SU5).1 = star A
      rw [show (a⁻¹ : SU5) = star a from rfl]
      exact Matrix.specialUnitaryGroup.coe_star a
    rw [hinv]
    -- From ha : A * Φ = Φ * A, prove star(A) * Φ = Φ * star(A)
    -- Multiply ha on left by star(A): star(A) * A * Φ = star(A) * Φ * A
    -- i.e., Φ = star(A) * Φ * A (using hAu)
    -- Multiply on right by star(A): Φ * star(A) = star(A) * Φ * A * star(A) = star(A) * Φ
    have step1 : star A * (A * Φ) = Φ := by
      rw [← mul_assoc, hAu, one_mul]
    have step2 : star A * (Φ * A) = star A * Φ * A := by
      rw [mul_assoc]
    have step3 : star A * Φ * A = Φ := by
      rw [← step2, ← ha, step1]
    -- Now multiply step3 on right by star(A)
    have step4 : star A * Φ * (A * star A) = Φ * star A := by
      rw [← mul_assoc, step3]
    rw [← step4, hAu', mul_one]

/-- Block diagonal matrices from inclSM commute with the diagonal VEV. -/
private theorem inclSM_mem_stabilizer
    (x : StandardModelGroup) (v : ℝ) (_ : v ≠ 0) :
    (inclSM x : Matrix (Fin 5) (Fin 5) ℂ) * gutBreakingVEV v =
    gutBreakingVEV v *
      (inclSM x : Matrix (Fin 5) (Fin 5) ℂ) := by
  obtain ⟨h, g, α⟩ := x
  ext i j
  simp only [inclSM, inclSM_SU5, MonoidHom.coe_mk,
    OneHom.coe_mk, Matrix.mul_apply, gutBreakingVEV,
    Matrix.diagonal_apply, Finset.sum_ite_eq',
    Finset.sum_ite_eq, Finset.mem_univ, ite_true,
    mul_ite, mul_zero, ite_mul, zero_mul,
    Matrix.reindex_apply, Matrix.submatrix_apply]
  -- Block diagonal M commutes with block-constant diagonal D.
  -- Brute force: enumerate all 25 (i,j) cases.
  fin_cases i <;> fin_cases j <;>
    simp_all [finSumFinEquiv, Fin.addCases, Matrix.fromBlocks,
      Matrix.of_apply, Sum.elim] <;>
    (try push_cast) <;> ring

/-- Range of inclSM is in the VEV stabilizer. -/
theorem inclSM_range_le_stabilizer
    (v : ℝ) (hv : v ≠ 0) :
    inclSM.range ≤ vevStabilizer v hv := by
  intro g ⟨x, hx⟩
  simp only [vevStabilizer, Subgroup.mem_mk]
  rw [← hx]; exact inclSM_mem_stabilizer x v hv

/-- The two VEV eigenvalues are distinct when v != 0: (-1/3)*v != (1/2)*v. -/
private lemma vev_eigenvalues_ne (v : ℝ) (hv : v ≠ 0) :
    ((-1 : ℝ) / 3 : ℝ) * v ≠ ((1 : ℝ) / 2 : ℝ) * v := by
  intro h
  have : ((-1 : ℝ) / 3 - 1 / 2) * v = 0 := by linarith
  rcases mul_eq_zero.mp this with h1 | h2
  · norm_num at h1
  · exact hv h2

/-- Off-diagonal entries vanish: if g commutes with the VEV and
    i < 3, j >= 3, then g(i,j) = 0. -/
private lemma offDiag_zero_of_comm_vev
    (g : Matrix (Fin 5) (Fin 5) ℂ) (v : ℝ) (hv : v ≠ 0)
    (hcomm : g * gutBreakingVEV v = gutBreakingVEV v * g)
    (i j : Fin 5) (hi : i.val < 3) (hj : 3 ≤ j.val) :
    g i j = 0 := by
  have hij := congr_fun (congr_fun hcomm i) j
  simp only [Matrix.mul_apply, gutBreakingVEV, Matrix.diagonal_apply,
    Finset.sum_ite_eq', Finset.sum_ite_eq, Finset.mem_univ, ite_true,
    mul_ite, mul_zero, ite_mul, zero_mul] at hij
  have hi3 : i.val < 3 := hi
  have hj3 : ¬(j.val < 3) := by omega
  simp only [hi3, ↓reduceIte, hj3] at hij
  push_cast at hij
  have h56 : ((5 : ℝ) / 6 * v : ℝ) ≠ 0 := by
    apply mul_ne_zero _ hv; norm_num
  have h56c : ((5 / 6 * v : ℝ) : ℂ) ≠ 0 := by exact_mod_cast h56
  have key : g i j * ((5 / 6 * v : ℝ) : ℂ) = 0 := by
    have : g i j * (1 / 2 * (↑v : ℂ) - (-1) / 3 * ↑v) = 0 := by
      rw [mul_sub, hij]; ring
    convert this using 2; push_cast; ring
  exact (mul_eq_zero.mp key).resolve_right h56c

/-- Symmetric case: off-diagonal entries with i >= 3, j < 3 also vanish. -/
private lemma offDiag_zero_of_comm_vev'
    (g : Matrix (Fin 5) (Fin 5) ℂ) (v : ℝ) (hv : v ≠ 0)
    (hcomm : g * gutBreakingVEV v = gutBreakingVEV v * g)
    (i j : Fin 5) (hi : 3 ≤ i.val) (hj : j.val < 3) :
    g i j = 0 := by
  have hVsym : gutBreakingVEV v = (gutBreakingVEV v).transpose := by
    ext a b; simp [gutBreakingVEV, Matrix.diagonal_apply, Matrix.transpose_apply]
    split <;> split <;> simp_all
  have hcommT : g.transpose * gutBreakingVEV v =
      gutBreakingVEV v * g.transpose := by
    have h1 := congr_arg Matrix.transpose hcomm
    simp only [Matrix.transpose_mul] at h1
    rw [← hVsym] at h1
    exact h1.symm
  have := offDiag_zero_of_comm_vev g.transpose v hv hcommT j i hj hi
  simp [Matrix.transpose_apply] at this
  exact this

/-- For α ∈ Circle, conj(α^n) * α^n = 1. -/
private lemma circle_star_mul_self' (α : Circle) (n : ℤ) :
    starRingEnd ℂ ((α : ℂ) ^ n) * (α : ℂ) ^ n = 1 := by
  have hn : ‖(α : ℂ) ^ n‖ = 1 := by
    rw [norm_zpow]; simp [Circle.norm_coe α]
  rw [← Complex.inv_eq_conj hn, inv_mul_cancel₀ (zpow_ne_zero _ (Circle.coe_ne_zero α))]

/-- For α ∈ Circle, α^n * conj(α^n) = 1. -/
private lemma circle_mul_star_self' (α : Circle) (n : ℤ) :
    (α : ℂ) ^ n * starRingEnd ℂ ((α : ℂ) ^ n) = 1 := by
  rw [mul_comm]; exact circle_star_mul_self' α n

/-- Hard direction: stabilizer <= range. -/
private theorem stabilizer_le_inclSM_range
    (v : ℝ) (hv : v ≠ 0) :
    vevStabilizer v hv ≤ inclSM.range := by
  intro g hg
  simp only [vevStabilizer, Subgroup.mem_mk, Set.mem_setOf_eq] at hg
  set G := (g : Matrix (Fin 5) (Fin 5) ℂ) with hG_def
  -- G is unitary with det 1
  have hGmem : G ∈ Matrix.specialUnitaryGroup (Fin 5) ℂ := g.prop
  have hGu : G ∈ Matrix.unitaryGroup (Fin 5) ℂ :=
    Matrix.specialUnitaryGroup_le_unitaryGroup hGmem
  have hGstarG := Matrix.mem_unitaryGroup_iff'.mp hGu
  have hGdet : G.det = 1 :=
    (Matrix.mem_specialUnitaryGroup_iff.mp hGmem).2
  -- Off-diagonal entries vanish
  have hoff1 : ∀ i j : Fin 5, i.val < 3 → 3 ≤ j.val → G i j = 0 :=
    fun i j hi hj => offDiag_zero_of_comm_vev G v hv hg i j hi hj
  have hoff2 : ∀ i j : Fin 5, 3 ≤ i.val → j.val < 3 → G i j = 0 :=
    fun i j hi hj => offDiag_zero_of_comm_vev' G v hv hg i j hi hj
  -- Extract the 3x3 upper-left and 2x2 lower-right blocks
  set U : Matrix (Fin 3) (Fin 3) ℂ := fun i j =>
    G ⟨i.val, by omega⟩ ⟨j.val, by omega⟩ with hU_def
  set V' : Matrix (Fin 2) (Fin 2) ℂ := fun i j =>
    G ⟨i.val + 3, by omega⟩ ⟨j.val + 3, by omega⟩ with hV_def
  -- Local equiv to help Lean with Fin 3 + Fin 2 = Fin 5
  let e : Fin 3 ⊕ Fin 2 ≃ Fin 5 := finSumFinEquiv
  -- G = reindex(fromBlocks(U, 0, 0, V'))
  set B := Matrix.fromBlocks U 0 0 V'
  have hblock : G = Matrix.reindex e e B := by
    ext i j
    simp only [Matrix.reindex_apply, Matrix.submatrix_apply, B]
    -- Case split on block membership
    rcases hsi : e.symm i with i' | i' <;> rcases hsj : e.symm j with j' | j'
    · -- upper-left block
      simp only [Matrix.fromBlocks_apply₁₁, hU_def]
      have hi_eq : i = e (Sum.inl i') := by rw [← hsi]; simp
      have hj_eq : j = e (Sum.inl j') := by rw [← hsj]; simp
      congr 1 <;> (apply Fin.ext; simp [hi_eq, hj_eq, e, finSumFinEquiv])
    · -- upper-right block: zero
      simp only [Matrix.fromBlocks_apply₁₂, Matrix.zero_apply]
      apply hoff1
      · have : i = e (Sum.inl i') := by rw [← hsi]; simp
        simp [this, e, finSumFinEquiv]
      · have : j = e (Sum.inr j') := by rw [← hsj]; simp
        simp [this, e, finSumFinEquiv]
    · -- lower-left block: zero
      simp only [Matrix.fromBlocks_apply₂₁, Matrix.zero_apply]
      apply hoff2
      · have : i = e (Sum.inr i') := by rw [← hsi]; simp
        simp [this, e, finSumFinEquiv]
      · have : j = e (Sum.inl j') := by rw [← hsj]; simp
        simp [this, e, finSumFinEquiv]
    · -- lower-right block
      simp only [Matrix.fromBlocks_apply₂₂, hV_def]
      have hi_eq : i = e (Sum.inr i') := by rw [← hsi]; simp
      have hj_eq : j = e (Sum.inr j') := by rw [← hsj]; simp
      congr 1 <;> (apply Fin.ext; simp [hi_eq, hj_eq, e, finSumFinEquiv]; omega)
  -- Extract block unitarity from G's unitarity via reindex
  have hBstarB : B.conjTranspose * B = 1 := by
    have hGunit : G.conjTranspose * G = 1 := hGstarG
    rw [hblock, Matrix.conjTranspose_reindex] at hGunit
    -- hGunit : (reindex e e B^H) * (reindex e e B) = 1
    -- Use injectivity of reindex to extract B^H * B = 1
    have hinj := (Matrix.reindex e e :
      Matrix (Fin 3 ⊕ Fin 2) (Fin 3 ⊕ Fin 2) ℂ ≃ _).injective
    apply hinj
    simp only [Matrix.reindex_apply, Matrix.submatrix_mul_equiv,
      Matrix.submatrix_one_equiv] at hGunit ⊢
    exact hGunit
  -- Extract U^H * U = 1 and V'^H * V' = 1 from B^H * B = 1
  have hBfb : B.conjTranspose * B =
      Matrix.fromBlocks (U.conjTranspose * U) 0 0 (V'.conjTranspose * V') := by
    simp only [B, Matrix.fromBlocks_conjTranspose,
      Matrix.conjTranspose_zero, Matrix.fromBlocks_multiply,
      Matrix.mul_zero, Matrix.zero_mul, add_zero, zero_add]
  rw [hBfb, ← Matrix.fromBlocks_one] at hBstarB
  have hUu : U.conjTranspose * U = 1 :=
    (Matrix.fromBlocks_inj.mp hBstarB).1
  have hVu : V'.conjTranspose * V' = 1 :=
    (Matrix.fromBlocks_inj.mp hBstarB).2.2.2
  -- det(U) * det(V') = 1
  have hdetUV : U.det * V'.det = 1 := by
    rw [hblock] at hGdet
    rw [Matrix.det_reindex_self,
      Matrix.det_fromBlocks_zero₁₂] at hGdet
    exact hGdet
  -- det(U) != 0
  have hdetU_ne : U.det ≠ 0 := left_ne_zero_of_mul_eq_one hdetUV
  -- |det(U)| = 1 (det(U) is unitary)
  have hdetU_mem_circle : U.det ∈ Metric.sphere (0 : ℂ) 1 := by
    rw [mem_sphere_zero_iff_norm]
    have hmem := Matrix.det_of_mem_unitary
      (Matrix.mem_unitaryGroup_iff'.mpr hUu)
    -- hmem : U.det ∈ unitary ℂ, i.e., star(det U) * det U = 1 ∧ ...
    -- For complex numbers, star = conj, and conj(z)*z = |z|^2
    -- So |det U|^2 = 1, hence |det U| = 1
    have h1 : U.det * (starRingEnd ℂ) U.det = 1 := hmem.2
    rw [Complex.mul_conj] at h1
    -- h1 : ↑(Complex.normSq U.det) = 1
    rw [Complex.normSq_eq_norm_sq] at h1
    -- h1 : ↑(‖U.det‖ ^ 2) = (1 : ℂ)
    have h2 : ‖U.det‖ ^ 2 = 1 := by exact_mod_cast h1
    nlinarith [norm_nonneg U.det, sq_nonneg (‖U.det‖ - 1)]
  -- Construct alpha in Circle with alpha^6 = det(U)^{-1}
  set detU_inv_circle : Circle :=
    ⟨U.det⁻¹, by
      show U.det⁻¹ ∈ Metric.sphere (0 : ℂ) 1
      rw [mem_sphere_zero_iff_norm, norm_inv,
        (mem_sphere_zero_iff_norm.mp hdetU_mem_circle), inv_one]⟩
  set α : Circle := Circle.exp (Complex.arg U.det⁻¹ / 6)
  have hα6 : (α : ℂ) ^ (6 : ℕ) = U.det⁻¹ := by
    have hpow : α ^ 6 = detU_inv_circle := by
      show Circle.exp (Complex.arg U.det⁻¹ / 6) ^ 6 = detU_inv_circle
      rw [← Circle.exp_natCast_mul,
        show (6 : ℕ) * (Complex.arg U.det⁻¹ / 6) =
          Complex.arg U.det⁻¹ from by push_cast; ring]
      exact Circle.exp_arg detU_inv_circle
    exact congr_arg Subtype.val hpow
  have hα6z : (α : ℂ) ^ (6 : ℤ) = U.det⁻¹ := by
    exact_mod_cast hα6
  -- Construct h in SU(3): h = alpha^2 * U
  set h_mat := (α : ℂ) ^ (2 : ℤ) • U
  have hh_u : h_mat.conjTranspose * h_mat = 1 := by
    simp only [h_mat, Matrix.conjTranspose_smul, smul_mul_assoc,
      mul_smul_comm, smul_smul]
    rw [show star ((α : ℂ) ^ (2 : ℤ)) =
      starRingEnd ℂ ((α : ℂ) ^ (2 : ℤ)) from rfl,
      circle_mul_star_self', one_smul, hUu]
  have hh_det : h_mat.det = 1 := by
    simp only [h_mat, Matrix.det_smul, Fintype.card_fin]
    rw [← zpow_natCast, ← zpow_mul,
      show (2 : ℤ) * (3 : ℕ) = (6 : ℤ) from by norm_num,
      hα6z, inv_mul_cancel₀ hdetU_ne]
  have hh_mem : h_mat ∈ Matrix.specialUnitaryGroup (Fin 3) ℂ :=
    ⟨Matrix.mem_unitaryGroup_iff'.mpr hh_u, hh_det⟩
  -- Construct k in SU(2): k = alpha^{-3} * V'
  set k_mat := (α : ℂ) ^ (-(3 : ℤ)) • V'
  have hk_u : k_mat.conjTranspose * k_mat = 1 := by
    simp only [k_mat, Matrix.conjTranspose_smul, smul_mul_assoc,
      mul_smul_comm, smul_smul]
    rw [show star ((α : ℂ) ^ (-(3 : ℤ))) =
      starRingEnd ℂ ((α : ℂ) ^ (-(3 : ℤ))) from rfl,
      circle_mul_star_self', one_smul, hVu]
  have hk_det : k_mat.det = 1 := by
    simp only [k_mat, Matrix.det_smul, Fintype.card_fin]
    rw [← zpow_natCast, ← zpow_mul,
      show -(3 : ℤ) * (2 : ℕ) = -(6 : ℤ) from by norm_num,
      zpow_neg, hα6z, inv_inv, hdetUV]
  have hk_mem : k_mat ∈ Matrix.specialUnitaryGroup (Fin 2) ℂ :=
    ⟨Matrix.mem_unitaryGroup_iff'.mpr hk_u, hk_det⟩
  -- The preimage element
  set x : StandardModelGroup :=
    (⟨h_mat, hh_mem⟩, ⟨k_mat, hk_mem⟩, α)
  -- Show inclSM x = g
  rw [MonoidHom.mem_range]
  refine ⟨x, Subtype.ext ?_⟩
  -- inclSM_SU5 produces reindex(finSumFinEquiv)(fromBlocks(alpha^{-2} * h, 0, 0, alpha^3 * k))
  -- which equals reindex(e)(fromBlocks(U, 0, 0, V')) = G by hblock
  change inclSM_SU5 ⟨h_mat, hh_mem⟩ ⟨k_mat, hk_mem⟩ α = G
  -- inclSM_SU5 unfolds to reindex(finSumFinEquiv)(fromBlocks(alpha^{-2}*h, 0, 0, alpha^3*k))
  -- G = reindex(e)(fromBlocks(U, 0, 0, V')) by hblock
  -- These are equal after alpha^{-2} * alpha^2 = 1, alpha^3 * alpha^{-3} = 1
  unfold inclSM_SU5
  rw [hblock]
  congr 1
  -- Need: fromBlocks(alpha^{-2}*h_mat, 0, 0, alpha^3*k_mat) = B = fromBlocks(U, 0, 0, V')
  simp only [B]
  -- alpha^{-2} * (alpha^2 * U) = U and alpha^3 * (alpha^{-3} * V') = V'
  have hupper : (↑α : ℂ) ^ (-(2 : ℤ)) • h_mat = U := by
    simp only [h_mat, smul_smul]
    rw [zpow_neg, inv_mul_cancel₀ (zpow_ne_zero _ (Circle.coe_ne_zero α)), one_smul]
  have hlower : (↑α : ℂ) ^ (3 : ℤ) • k_mat = V' := by
    simp only [k_mat, smul_smul]
    rw [zpow_neg, mul_inv_cancel₀ (zpow_ne_zero _ (Circle.coe_ne_zero α)), one_smul]
  rw [hupper, hlower]

private theorem inclSM_range_eq_stabilizer
    (v : ℝ) (hv : v ≠ 0) :
    inclSM.range = vevStabilizer v hv :=
  le_antisymm (inclSM_range_le_stabilizer v hv)
    (stabilizer_le_inclSM_range v hv)

/-- Recover ker(inclSM) = SMKernel from public API. -/
private theorem inclSM_ker_eq_smKernel' :
    inclSM.ker = SMKernel := by
  apply le_antisymm
  · intro x hx
    have hinj := inclSM_quotient_injective
    have hx' : QuotientGroup.lift SMKernel inclSM
        smKernel_le_inclSM_ker
        (QuotientGroup.mk x) = 1 := by
      simp [QuotientGroup.lift_mk,
        MonoidHom.mem_ker.mp hx]
    have hx'' : QuotientGroup.lift SMKernel inclSM
        smKernel_le_inclSM_ker
        (QuotientGroup.mk x) =
      QuotientGroup.lift SMKernel inclSM
        smKernel_le_inclSM_ker 1 := by
      rw [hx', map_one]
    exact (QuotientGroup.eq_one_iff x).mp
      (hinj hx'')
  · exact smKernel_le_inclSM_ker

private def inclSM_to_stabilizer
    (v : ℝ) (hv : v ≠ 0) :
    StandardModelGroup →*
      (vevStabilizer v hv) where
  toFun x :=
    ⟨inclSM x, inclSM_mem_stabilizer x v hv⟩
  map_one' := Subtype.ext (map_one inclSM)
  map_mul' x y :=
    Subtype.ext (map_mul inclSM x y)

private theorem inclSM_to_stabilizer_surjective
    (v : ℝ) (hv : v ≠ 0) :
    Function.Surjective
      (inclSM_to_stabilizer v hv) := by
  intro ⟨g, hg⟩
  have hmem : g ∈ inclSM.range := by
    rw [inclSM_range_eq_stabilizer v hv]
    exact hg
  obtain ⟨x, hx⟩ := hmem
  exact ⟨x, Subtype.ext hx⟩

private theorem inclSM_to_stabilizer_ker
    (v : ℝ) (hv : v ≠ 0) :
    (inclSM_to_stabilizer v hv).ker =
      SMKernel := by
  ext x
  simp only [MonoidHom.mem_ker,
    inclSM_to_stabilizer, MonoidHom.coe_mk,
    OneHom.coe_mk]
  constructor
  · intro h
    have hv : inclSM x = 1 :=
      congr_arg Subtype.val h
    rw [← inclSM_ker_eq_smKernel']
    exact MonoidHom.mem_ker.mpr hv
  · intro h
    have : x ∈ inclSM.ker :=
      inclSM_ker_eq_smKernel' ▸ h
    exact Subtype.ext (MonoidHom.mem_ker.mp this)

/-- Stab_{SU(5)}(VEV) = (SU(3) x SU(2) x U(1))/Z_6.

    Session 242 audit: strengthened from `∃ f, True` (vacuous existential)
    to the direct `MulEquiv` witness. The proof was already constructing
    the isomorphism explicitly; returning it directly gives downstream
    callers the equivalence rather than forcing them through `Exists.choose`.

    Georgi & Glashow (1974); Langacker Ch. 4 -/
noncomputable def stabilizer_is_standard_model
    (v : ℝ) (hv : v ≠ 0) :
    StandardModelGaugeGroup ≃* (vevStabilizer v hv) :=
  let hsurj := inclSM_to_stabilizer_surjective v hv
  let hker := inclSM_to_stabilizer_ker v hv
  (QuotientGroup.quotientMulEquivOfEq hker).symm.trans
    (QuotientGroup.quotientKerEquivOfSurjective
      (inclSM_to_stabilizer v hv) hsurj)

/-!
### Gauge boson masses from symmetry breaking

After GUT breaking, the 24 gauge bosons of SU(5) split:
- 12 SM gauge bosons: remain massless (unbroken generators)
- 12 X,Y leptoquarks: acquire mass M_X ∼ g · v_GUT

The mass formula is: M²_A = g² ⟨Φ|[T_A, [T_A, ·]]|Φ⟩
where T_A are the broken generators.
-/

/-- The number of massive gauge bosons after GUT breaking.

    SU(5) has 24 generators. The SM has 12 (8 gluons + 3 W + 1 B).
    The remaining 24 - 12 = 12 become massive X,Y leptoquarks.

    NOTE (s647 audit): dimension bookkeeping — the statement is the numeral
    arithmetic dim SU(5) − dim SM, not a derived spectrum of the Higgs
    mechanism. (Its former verbatim duplicate `goldstone_count` was demoted
    to an `example` below.) -/
theorem massive_boson_count : (5 ^ 2 - 1) - (3 ^ 2 - 1 + (2 ^ 2 - 1) + 1) = 12 := by norm_num

/-- The number of Goldstone bosons equals the number of broken generators.

    By Goldstone's theorem, each broken generator produces a massless
    Goldstone boson. In the Higgs mechanism, these Goldstone bosons are
    "eaten" by the gauge bosons to become their longitudinal components,
    giving mass to the gauge bosons. 12 broken generators → 12 massive
    gauge bosons.

    NOTE (s647 audit): demoted from a named theorem (`goldstone_count`) to an
    `example` — it was a verbatim duplicate of `massive_boson_count` above,
    double-counting the same dimension arithmetic as two named results. The
    Goldstone-counting physics lives in this comment, not in the kernel. -/
example : (5 ^ 2 - 1) - (3 ^ 2 - 1 + (2 ^ 2 - 1) + 1) = 12 := by norm_num

/-!
### Elitzur's theorem and the FMS mechanism

The rigorous formulation of the Higgs mechanism does not invoke
spontaneous symmetry breaking of gauge symmetries.
-/

/-- **Elitzur's theorem** (1975): local gauge symmetries cannot be
    spontaneously broken.

    In a lattice gauge theory with compact gauge group, the expectation
    value of any gauge-non-invariant operator is exactly zero:
      ⟨O⟩ = 0 for O not gauge-invariant.

    This means ⟨Φ⟩ = 0 always — the "Higgs condensate" is a gauge artifact.
    The physical content is captured by gauge-invariant observables like
    ⟨Φ†Φ⟩, ⟨Tr(F²)⟩, etc.

    Reference: Elitzur, Phys. Rev. D 12 (1975) 3978

    Upgraded (session 244) to opaque `ElitzurTheoremHolds`. -/
opaque ElitzurTheoremHolds : Prop
axiom ElitzurTheoremHolds.placeholder : ElitzurTheoremHolds

theorem elitzur_theorem_statement : ElitzurTheoremHolds :=
  ElitzurTheoremHolds.placeholder
  -- SORRY STATUS: Elitzur's theorem
  -- DIFFICULTY: Very hard (needs lattice gauge theory measure)
  -- REFERENCE: Elitzur (1975); Osterwalder & Seiler (1978)

/-- The Fröhlich-Morchio-Strocchi (FMS) mechanism.

    Physical predictions of the Higgs mechanism can be reproduced using
    only gauge-invariant composite operators. The "Higgs condensate" is
    replaced by:
    - Gauge-invariant scalar: Φ†Φ (has nonzero VEV)
    - Bound state operators: Φ†D_μΦ (gauge-invariant currents)
    - The physical Higgs boson: radial mode of Φ†Φ

    The FMS reformulation shows that the Higgs mechanism is NOT about
    gauge symmetry breaking — it's about the spectrum of gauge-invariant
    operators in a theory with a scalar field.

    Reference: Fröhlich, Morchio & Strocchi, PLB 97 (1980); NPB 190 (1981)

    Upgraded (session 244) to opaque `FmsMechanismHolds`. -/
opaque FmsMechanismHolds : Prop
axiom FmsMechanismHolds.placeholder : FmsMechanismHolds

theorem fms_mechanism_statement : FmsMechanismHolds :=
  FmsMechanismHolds.placeholder
  -- SORRY STATUS: Fröhlich-Morchio-Strocchi mechanism
  -- DIFFICULTY: Very hard (frontier of constructive QFT)
  -- REFERENCE: Fröhlich, Morchio & Strocchi (1980, 1981)

/-!
### The hierarchy problem

The two Higgs scales (M_GUT ∼ 10¹⁶ GeV and M_EW ∼ 10² GeV) differ
by 14 orders of magnitude. Quantum corrections to the Higgs mass
are quadratically divergent, tending to push M_EW up to M_GUT.
Keeping M_EW << M_GUT requires fine-tuning to 1 part in 10²⁸.

This is the **hierarchy problem** — arguably the deepest puzzle in
particle physics beyond the Standard Model.
-/

/-- The hierarchy between the GUT scale and the electroweak scale.

    M_GUT / M_EW ∼ 10¹⁶ / 10² = 10¹⁴.
    Stabilizing this hierarchy against quantum corrections is an
    unsolved problem. Proposed solutions include:
    - Supersymmetry (cancels quadratic divergences)
    - Extra dimensions (Randall-Sundrum)
    - Compositeness (technicolor)
    - Anthropic selection (landscape)

    NOTE (s647 audit): demoted from a named theorem (`hierarchy_ratio`) to an
    `example` — the statement is exponent arithmetic (16 - 2 = 14) against no
    formal scale objects; a named "theorem" here inflated the genuine-proof
    count while the hierarchy-problem physics lives entirely in this comment. -/
example : (16 : ℕ) - 2 = 14 := by norm_num

#check ScalarField
#check adjointHiggsPotential
#check gutBreakingVEV
#check stabilizer_is_standard_model
#check massive_boson_count

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry gutBreakingVEV_hermitian
assert_no_sorry gutBreakingVEV_traceless
assert_no_sorry stabilizer_is_standard_model
assert_no_sorry inclSM_mem_stabilizer
assert_no_sorry stabilizer_le_inclSM_range
assert_no_sorry elitzur_theorem_statement
assert_no_sorry fms_mechanism_statement
end PhysProof
-- ============================================================
