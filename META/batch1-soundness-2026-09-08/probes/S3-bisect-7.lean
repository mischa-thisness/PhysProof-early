import PhysProof.Foundations.ComputableAnalysis.FiniteDimSpectral
namespace PhysProof
def IsUnreducedTridiagonal {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) : Prop :=
  (∀ i j : Fin n, i.val + 1 < j.val ∨ j.val + 1 < i.val → A i j = 0) ∧
  (∀ i : Fin n, ∀ h : i.val + 1 < n, A i ⟨i.val + 1, h⟩ ≠ 0)
instance {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) :
    Decidable (IsUnreducedTridiagonal A) := by
  unfold IsUnreducedTridiagonal; infer_instance
def triM (n : ℕ) (a : Fin n → ℚ) (b : Fin n → ℚ) : Matrix (Fin n) (Fin n) ℚ :=
  Matrix.of fun i j =>
    if i = j then a i else if i.val + 1 = j.val then b i
    else if j.val + 1 = i.val then b j else 0
def sweep {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) : List ℕ :=
  (List.range 193).map fun k => countEigsBelow A (-12 + (k : ℚ) / 8)
def isMonotone (l : List ℕ) : Bool := (l.zip l.tail).all fun p => p.1 ≤ p.2
def T1 : Matrix (Fin 3) (Fin 3) ℚ := triM 3 ![1, 2, 3] ![1, 1, 0]
def T2 : Matrix (Fin 4) (Fin 4) ℚ := triM 4 ![0, 0, 0, 0] ![1, 1, 1, 0]
def T3 : Matrix (Fin 3) (Fin 3) ℚ := triM 3 ![-5, 0, 5] ![2, 3, 0]
def T4 : Matrix (Fin 5) (Fin 5) ℚ := triM 5 ![1, -1, 2, -2, 3] ![1/2, 3, 1/7, 5, 0]
def C3 : Matrix (Fin 3) (Fin 3) ℚ := !![-1, 0, -2; 0, -2, 0; -2, 0, 1]
#eval (decide (IsUnreducedTridiagonal T1), decide (IsUnreducedTridiagonal T2),
       decide (IsUnreducedTridiagonal T3), decide (IsUnreducedTridiagonal T4),
       decide (IsUnreducedTridiagonal C3))
#eval (isMonotone (sweep C3), (sweep C3).head!, (sweep C3).getLast!)
