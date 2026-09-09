import PhysProof.Foundations.ComputableAnalysis.FiniteDimSpectral
import PhysProof.Foundations.ComputableAnalysis.PredictionEquivalence

namespace PhysProof

/-! ## Part A — do the restated wrappers ELABORATE? -/

def IsUnreducedTridiagonal {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) : Prop :=
  (∀ i j : Fin n, i.val + 1 < j.val ∨ j.val + 1 < i.val → A i j = 0) ∧
  (∀ i : Fin n, ∀ h : i.val + 1 < n, A i ⟨i.val + 1, h⟩ ≠ 0)

instance {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) :
    Decidable (IsUnreducedTridiagonal A) := by
  unfold IsUnreducedTridiagonal; infer_instance

theorem bisectLimit_is_eigenvalue' {n : ℕ} (H : RatHermitian n) (hn : 0 < n)
    (htri : IsUnreducedTridiagonal H.entries) (i : Fin n) :
    (H.computableEigenvalues hn i).toReal ∈
      spectrum ℝ (H.toRealMatrix) := by
  sorry

theorem bisectNth_converges_to_ith' {n : ℕ} (H : RatHermitian n)
    (hn : 0 < n) (htri : IsUnreducedTridiagonal H.entries) (i : Fin n)
    (eigenvalues_sorted : Fin n → ℝ)
    (hsorted : Monotone eigenvalues_sorted)
    (hspec : ∀ j, eigenvalues_sorted j ∈ spectrum ℝ (H.toRealMatrix))
    (hcount : ∀ j, Finset.card
      (Finset.univ.filter (fun k => eigenvalues_sorted k ≤
          eigenvalues_sorted j)) = j.val + 1) :
    (H.computableEigenvalues hn i).toReal = eigenvalues_sorted i := by
  sorry

/-! ## Part B — does the flagship carry either axiom? -/

#print axioms physical_predictions_are_computable

/-! ## Part C — smoke sweep: is `countEigsBelow` well behaved on unreduced
tridiagonal matrices?  (compiler `#eval`, NOT kernel — a smoke test.) -/

def triM (n : ℕ) (a : Fin n → ℚ) (b : Fin n → ℚ) : Matrix (Fin n) (Fin n) ℚ :=
  Matrix.of fun i j =>
    if i = j then a i
    else if i.val + 1 = j.val then b i
    else if j.val + 1 = i.val then b j
    else 0

/-- counts on a grid from `-12` to `12` in steps of `1/8`. -/
def sweep {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) : List ℕ :=
  (List.range 193).map fun k => countEigsBelow A (-12 + (k : ℚ) / 8)

def isMonotone (l : List ℕ) : Bool :=
  (l.zip l.tail).all fun p => p.1 ≤ p.2

def T1 : Matrix (Fin 3) (Fin 3) ℚ := triM 3 ![1, 2, 3] ![1, 1, 0]
def T2 : Matrix (Fin 4) (Fin 4) ℚ := triM 4 ![0, 0, 0, 0] ![1, 1, 1, 0]
def T3 : Matrix (Fin 3) (Fin 3) ℚ := triM 3 ![-5, 0, 5] ![2, 3, 0]
def T4 : Matrix (Fin 5) (Fin 5) ℚ := triM 5 ![1, -1, 2, -2, 3] ![1/2, 3, 1/7, 5, 0]

#eval (IsUnreducedTridiagonal T1, IsUnreducedTridiagonal T2,
       IsUnreducedTridiagonal T3, IsUnreducedTridiagonal T4)
#eval (isMonotone (sweep T1), (sweep T1).head!, (sweep T1).getLast!)
#eval (isMonotone (sweep T2), (sweep T2).head!, (sweep T2).getLast!)
#eval (isMonotone (sweep T3), (sweep T3).head!, (sweep T3).getLast!)
#eval (isMonotone (sweep T4), (sweep T4).head!, (sweep T4).getLast!)
-- control: the countermodel is NOT monotone
def C3 : Matrix (Fin 3) (Fin 3) ℚ := !![-1, 0, -2; 0, -2, 0; -2, 0, 1]
#eval (IsUnreducedTridiagonal C3, isMonotone (sweep C3),
       (sweep C3).head!, (sweep C3).getLast!)

end PhysProof
