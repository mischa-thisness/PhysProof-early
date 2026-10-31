import PhysProof.Algebra.LieGroup.SpecialUnitaryTwoPlane
import PhysProof.Algebra.LieGroup.SpecialUnitaryDiagonalReduction
import Mathlib.Algebra.Group.Subgroup.Finite
import PhysProof.Util.AssertPureKernel

/-!
# Generation of SU(n) by its coordinate SU(2) subgroups

A determinant-one diagonal matrix factors into two-coordinate phase matrices,
each pairing the first coordinate with one other coordinate. Spectral
diagonalization and invariance under unitary conjugation then show that a normal
subgroup containing every coordinate SU(2) is the whole special unitary group.
-/

noncomputable section

namespace PhysProof.SpecialUnitaryTwoPlaneGeneration

open Matrix
open scoped BigOperators

abbrev SU (n : ℕ) := SpecialUnitaryGroup n

/-- Pair the first coordinate with a chosen successor coordinate. -/
def coordinatePair {n : ℕ} (j : Fin n) : Fin 2 ↪ Fin (n + 1) where
  toFun := ![0, j.succ]
  inj' := by
    intro a b h
    fin_cases a <;> fin_cases b <;> simp_all [eq_comm]

@[simp] theorem coordinatePair_zero {n : ℕ} (j : Fin n) : coordinatePair j 0 = 0 := rfl
@[simp] theorem coordinatePair_one {n : ℕ} (j : Fin n) : coordinatePair j 1 = j.succ := rfl

theorem mul_star_of_norm_one (z : ℂ) (hz : ‖z‖ = 1) : z * star z = 1 := by
  simpa only [hz, one_pow, RCLike.ofReal_one, starRingEnd_apply] using RCLike.mul_conj (K := ℂ) z

/-- The two-dimensional determinant-one diagonal phase matrix. -/
def phaseTwo (z : ℂ) (hz : ‖z‖ = 1) : SU 2 :=
  ⟨Matrix.diagonal ![star z, z], by
    have hzs := mul_star_of_norm_one z hz
    have hsz : star z * z = 1 := by simpa only [mul_comm] using hzs
    change z * (starRingEnd ℂ) z = 1 at hzs
    change (starRingEnd ℂ) z * z = 1 at hsz
    constructor
    · rw [Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal]
      ext i j
      fin_cases i <;> fin_cases j <;> simp [hzs, hsz]
    · simp [Matrix.det_diagonal, Fin.prod_univ_two, hsz]⟩

/-- The scalar coordinates of one embedded phase matrix. -/
def phaseCoordinates {n : ℕ} (j : Fin n) (z : ℂ) (i : Fin (n + 1)) : ℂ :=
  if i = 0 then star z else if i = j.succ then z else 1

/-- One factor in the diagonal decomposition. -/
def phaseFactor {n : ℕ} (j : Fin n) (z : ℂ) (hz : ‖z‖ = 1) : SU (n + 1) :=
  SpecialUnitaryTwoPlane.embed (coordinatePair j) (phaseTwo z hz)

theorem phaseFactor_diagonal {n : ℕ} (j : Fin n) (z : ℂ) (hz : ‖z‖ = 1) :
    (phaseFactor j z hz).val = Matrix.diagonal (phaseCoordinates j z) := by
  apply SpecialUnitaryTwoPlane.embed_diagonal (coordinatePair j) (phaseTwo z hz)
    ![star z, z] (phaseCoordinates j z) rfl
  · intro i
    fin_cases i <;> simp [phaseCoordinates]
  · intro i hi
    have hi0 : i ≠ 0 := by
      intro h
      apply hi
      exact ⟨0, by simpa using h.symm⟩
    have hij : i ≠ j.succ := by
      intro h
      apply hi
      exact ⟨1, by simpa using h.symm⟩
    simp [phaseCoordinates, hi0, hij]

/-- Determinant one supplies exactly the phase missing at the first coordinate. -/
theorem prod_phaseCoordinates {n : ℕ} (f : Fin (n + 1) → ℂ)
    (hf : ∀ i, ‖f i‖ = 1) (hdet : ∏ i, f i = 1) :
    (∏ j : Fin n, phaseCoordinates j (f j.succ)) = f := by
  have h0 : f 0 * (∏ j : Fin n, f j.succ) = 1 := by
    simpa only [Fin.prod_univ_succ] using hdet
  have hc : (∏ j : Fin n, f j.succ) * (∏ j : Fin n, star (f j.succ)) = 1 := by
    rw [← Finset.prod_mul_distrib]
    simp_rw [mul_star_of_norm_one _ (hf _)]
    simp
  funext i
  refine Fin.cases ?_ (fun i => ?_) i
  · simp only [Finset.prod_apply, phaseCoordinates]
    calc
      (∏ j : Fin n, star (f j.succ)) = 1 * (∏ j : Fin n, star (f j.succ)) := by simp
      _ = (f 0 * (∏ j : Fin n, f j.succ)) * (∏ j : Fin n, star (f j.succ)) := by rw [h0]
      _ = f 0 := by rw [mul_assoc, hc, mul_one]
  · simp [Finset.prod_apply, phaseCoordinates]

/-- Forget the group membership proof, retaining multiplication of matrices. -/
def matrixHom (n : ℕ) : SU n →* Matrix (Fin n) (Fin n) ℂ where
  toFun := Subtype.val
  map_one' := rfl
  map_mul' _ _ := rfl

/-- Ordered product of the embedded phases; no commutative SU(n) instance is used. -/
def phaseProduct {n : ℕ} (f : Fin (n + 1) → ℂ) (hf : ∀ i, ‖f i‖ = 1) : SU (n + 1) :=
  (List.ofFn (fun j : Fin n => phaseFactor j (f j.succ) (hf j.succ))).prod

theorem phaseProduct_diagonal {n : ℕ} (f : Fin (n + 1) → ℂ)
    (hf : ∀ i, ‖f i‖ = 1) (hdet : ∏ i, f i = 1) :
    (phaseProduct f hf).val = Matrix.diagonal f := by
  change matrixHom (n + 1) ((List.ofFn
    (fun j : Fin n => phaseFactor j (f j.succ) (hf j.succ))).prod) = _
  rw [map_list_prod, List.map_ofFn]
  have he : (fun j : Fin n => matrixHom (n + 1) (phaseFactor j (f j.succ) (hf j.succ))) =
      (fun j => (Matrix.diagonalRingHom (Fin (n + 1)) ℂ) (phaseCoordinates j (f j.succ))) := by
    funext j
    exact phaseFactor_diagonal j _ _
  change (List.ofFn (fun j : Fin n =>
    matrixHom (n + 1) (phaseFactor j (f j.succ) (hf j.succ)))).prod = _
  rw [he]
  change (List.ofFn ((Matrix.diagonalRingHom (Fin (n + 1)) ℂ).toMonoidHom ∘
    (fun j : Fin n => phaseCoordinates j (f j.succ)))).prod = _
  rw [← List.map_ofFn, ← map_list_prod, List.prod_ofFn, prod_phaseCoordinates f hf hdet]
  rfl

/-- A subgroup containing all coordinate SU(2)s contains every unitary diagonal. -/
theorem diagonal_mem_of_all_twoPlane {n : ℕ} (N : Subgroup (SU (n + 1)))
    (hplanes : ∀ e : Fin 2 ↪ Fin (n + 1), (SpecialUnitaryTwoPlane.embed e).range ≤ N)
    (D : SU (n + 1)) (f : Fin (n + 1) → ℂ) (hf : ∀ i, ‖f i‖ = 1)
    (hD : D.val = Matrix.diagonal f) : D ∈ N := by
  have heq : phaseProduct f hf = D := by
    apply Subtype.ext
    exact (phaseProduct_diagonal f hf
      (SpecialUnitaryDiagonalReduction.diagonal_det_prod D f hD)).trans hD.symm
  rw [← heq]
  apply N.list_prod_mem
  intro A hA
  obtain ⟨j, rfl⟩ := List.mem_ofFn.mp hA
  exact hplanes (coordinatePair j) ⟨phaseTwo (f j.succ) (hf j.succ), rfl⟩

/-- The coordinate SU(2) subgroups generate SU(n) as a normal subgroup. -/
theorem normal_eq_top_of_all_twoPlane {n : ℕ} (hn : 2 ≤ n)
    (N : Subgroup (SpecialUnitaryGroup n)) [N.Normal]
    (hplanes : ∀ e : Fin 2 ↪ Fin n, (SpecialUnitaryTwoPlane.embed e).range ≤ N) : N = ⊤ := by
  apply top_unique
  intro A _
  obtain ⟨V, D, f, hf, hD, hA⟩ :=
    SpecialUnitaryDiagonalReduction.exists_diagonalization (by omega : 0 < n) A
  have hDN : D ∈ N := by
    cases n with
    | zero => omega
    | succ n => exact diagonal_mem_of_all_twoPlane N hplanes D f hf hD
  exact SpecialUnitaryDiagonalReduction.mem_of_unitary_conj (by omega) N V D A hDN hA

/-- A genuinely complex SU(3) control exercises both nontrivial phase factors. -/
def complexPhaseCoordinates : Fin 3 → ℂ := ![1, Complex.I, -Complex.I]

theorem complexPhaseCoordinates_norm (i : Fin 3) : ‖complexPhaseCoordinates i‖ = 1 := by
  fin_cases i <;> simp [complexPhaseCoordinates]

theorem complexPhaseCoordinates_prod : ∏ i, complexPhaseCoordinates i = 1 := by
  simp [complexPhaseCoordinates, Fin.prod_univ_succ]

/-- The ordered construction really returns diag(1, i, -i), not only the identity. -/
theorem phaseProduct_complexPhase :
    (phaseProduct complexPhaseCoordinates complexPhaseCoordinates_norm).val =
      Matrix.diagonal ![1, Complex.I, -Complex.I] :=
  phaseProduct_diagonal _ complexPhaseCoordinates_norm complexPhaseCoordinates_prod

theorem phaseProduct_complexPhase_ne_one :
    phaseProduct complexPhaseCoordinates complexPhaseCoordinates_norm ≠ 1 := by
  intro h
  have he := congrArg (fun A : SU 3 => A.val 1 1) h
  rw [phaseProduct_complexPhase] at he
  change Complex.I = (1 : Matrix (Fin 3) (Fin 3) ℂ) 1 1 at he
  have hi : Complex.I = 1 := by simpa using he
  have him := congrArg Complex.im hi
  norm_num at him

/-- The empty tail for SU(1) still reconstructs its determinant-one coordinate. -/
example (f : Fin 1 → ℂ) (hf : ∀ i, ‖f i‖ = 1) (hdet : ∏ i, f i = 1) :
    (phaseProduct f hf).val = Matrix.diagonal f :=
  phaseProduct_diagonal f hf hdet

#check phaseProduct_diagonal
#check normal_eq_top_of_all_twoPlane

assert_pure_kernel phaseTwo
assert_pure_kernel phaseFactor_diagonal
assert_pure_kernel prod_phaseCoordinates
assert_pure_kernel phaseProduct_diagonal
assert_pure_kernel diagonal_mem_of_all_twoPlane
assert_pure_kernel normal_eq_top_of_all_twoPlane
assert_pure_kernel phaseProduct_complexPhase
assert_pure_kernel phaseProduct_complexPhase_ne_one

end PhysProof.SpecialUnitaryTwoPlaneGeneration
