import PhysProof.Algebra.LieGroup.EuclideanSpinConnected
import Mathlib.NumberTheory.Zsqrtd.GaussianInt

/-!
# Concrete complex spinors for the actual Euclidean Spin(10)

Signed bit flips give ten Clifford generators on a 32-dimensional complex space.
Parity will distinguish the two chiral summands. Anomaly cancellation and
irreducibility are separate obligations.
-/

namespace PhysProof.EuclideanSpin10Spinor

abbrev BasisIndex := Fin 5 → Bool
abbrev DiracSpace := BasisIndex → ℂ

def site (i : Fin 10) : Fin 5 := ⟨i.val / 2, by omega⟩

def flip (i : Fin 10) (s : BasisIndex) : BasisIndex :=
  Function.update s (site i) (!(s (site i)))

def rawPhase (i : Fin 10) (s : BasisIndex) : GaussianInt :=
  (-1) ^ (∑ j : Fin 5, if j < site i ∧ s j = true then 1 else 0) *
    if i.val % 2 = 0 then 1 else if s (site i) then ⟨0, 1⟩ else ⟨0, -1⟩

theorem flip_square (i : Fin 10) (s : BasisIndex) : flip i (flip i s) = s := by
  funext j
  by_cases h : j = site i <;> simp [flip, h]

theorem flip_commute (i j : Fin 10) (s : BasisIndex) :
    flip j (flip i s) = flip i (flip j s) := by
  funext k
  by_cases hi : k = site i <;> by_cases hj : k = site j <;>
    simp_all [flip, Function.update_apply]

theorem rawPhase_square : ∀ (i : Fin 10) (s : BasisIndex),
    rawPhase i s * rawPhase i (flip i s) = 1 := by
  decide

theorem rawPhase_anticommute : ∀ (i j : Fin 10), i ≠ j → ∀ s : BasisIndex,
    rawPhase i s * rawPhase j (flip i s) +
      rawPhase j s * rawPhase i (flip j s) = 0 := by
  decide

noncomputable section

def gamma (i : Fin 10) : Module.End ℂ DiracSpace where
  toFun v s := (rawPhase i s : ℂ) * v (flip i s)
  map_add' v w := by ext s; simp [mul_add]
  map_smul' c v := by ext s; simp [mul_left_comm]

theorem gamma_square (i : Fin 10) : gamma i * gamma i = 1 := by
  apply LinearMap.ext
  intro v
  funext s
  change (rawPhase i s : ℂ) * ((rawPhase i (flip i s) : ℂ) * v (flip i (flip i s))) = v s
  rw [flip_square, ← mul_assoc, ← map_mul GaussianInt.toComplex, rawPhase_square]
  simp

theorem gamma_anticommute (i j : Fin 10) (hij : i ≠ j) :
    gamma i * gamma j + gamma j * gamma i = 0 := by
  apply LinearMap.ext
  intro v
  funext s
  change (rawPhase i s : ℂ) * ((rawPhase j (flip i s) : ℂ) * v (flip j (flip i s))) +
    (rawPhase j s : ℂ) * ((rawPhase i (flip j s) : ℂ) * v (flip i (flip j s))) = 0
  rw [flip_commute, ← mul_assoc, ← mul_assoc, ← add_mul,
    ← map_mul GaussianInt.toComplex, ← map_mul GaussianInt.toComplex,
    ← map_add GaussianInt.toComplex, rawPhase_anticommute i j hij]
  simp

#check gamma_square
#check gamma_anticommute
assert_pure_kernel gamma_square
assert_pure_kernel gamma_anticommute
#print axioms gamma_square
#print axioms gamma_anticommute
end
end PhysProof.EuclideanSpin10Spinor
