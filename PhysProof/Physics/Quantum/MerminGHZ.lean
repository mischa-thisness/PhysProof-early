/- @dashboard
id: mermin_ghz_operator
label: Mermin-GHZ all-versus-nothing identity
phase: 6
difficulty: medium
blocks:
blockedBy: pauli_algebra
desc: The three-qubit Mermin observables XYY, YXY, YYX, XXX built from Pauli matrices via the Kronecker product, and the all-versus-nothing GHZ identity (XYY)(YXY)(YYX) = −XXX. This is the algebraic heart of the Greenberger-Horne-Zeilinger contradiction: the product of the three jointly-measurable correlation operators equals minus the fourth, where local realism forces plus.
relevance: For three qubits, the Mermin operator M = XYY + YXY + YYX − XXX reaches the quantum value 4 (vs the local-realistic bound 2). The deterministic "all-versus-nothing" form of the GHZ theorem is the operator identity (XYY)(YXY)(YYX) = −XXX: each factor is a +1/−1 observable, and the three commute and are jointly measurable, so a local-hidden-variable assignment would make the product of their values equal the value of XXX — yet quantum mechanically it equals minus it. This module derives that identity on concrete matrices, extending the in-house nonlocality chain (Pauli → CHSH/Tsirelson → Mermin/GHZ) to genuine three-party entanglement.
ref: Mermin, Phys. Rev. Lett. 65, 1838 (1990); Greenberger-Horne-Zeilinger (1989)
url: https://en.wikipedia.org/wiki/GHZ_experiment
links:
  - GHZ experiment (Wikipedia) | https://en.wikipedia.org/wiki/GHZ_experiment | wiki
  - Mermin, Extreme quantum entanglement in a superposition of macroscopically distinct states (1990) | https://doi.org/10.1103/PhysRevLett.65.1838 | paper
integrity: 100
findings: 0
contagion: 0
-/
/- NARRATIVE
The Greenberger-Horne-Zeilinger contradiction is the sharpest form of Bell's
theorem: not a statistical inequality but a single deterministic equation that
local realism and quantum mechanics answer with opposite signs. For three
qubits, the four observables XYY, YXY, YYX (each a product of one σx and two σy
across the three particles) and XXX commute and are jointly measurable; each has
eigenvalues ±1. A local-hidden-variable theory would assign each a definite value
in {±1}, and since (XYY)(YXY)(YYX) multiplies, qubit by qubit, to XXX with all the
σy² = 1 cancelling, local realism predicts the product of the three values equals
the value of XXX. Quantum mechanics says the operators satisfy (XYY)(YXY)(YYX) =
−XXX — the opposite sign — because σyσxσy = −σx on the middle qubit. This file
builds the four observables as Kronecker products of the Pauli matrices and proves
the operator identity directly, the algebraic all-versus-nothing core of the GHZ
theorem on concrete matrices.
-/
import PhysProof.Physics.Quantum.Pauli
import Mathlib.LinearAlgebra.Matrix.Kronecker
import Mathlib.Util.AssertNoSorry

open scoped Kronecker
open PhysProof.Quantum.Pauli

namespace PhysProof.Quantum.MerminGHZ

/-- The three-qubit operator algebra: 8×8 complex matrices. -/
abbrev Op3 := Matrix ((Fin 2 × Fin 2) × Fin 2) ((Fin 2 × Fin 2) × Fin 2) ℂ

/-- `XYY = σx ⊗ σy ⊗ σy`. -/
noncomputable def XYY : Op3 := σX ⊗ₖ σY ⊗ₖ σY
/-- `YXY = σy ⊗ σx ⊗ σy`. -/
noncomputable def YXY : Op3 := σY ⊗ₖ σX ⊗ₖ σY
/-- `YYX = σy ⊗ σy ⊗ σx`. -/
noncomputable def YYX : Op3 := σY ⊗ₖ σY ⊗ₖ σX
/-- `XXX = σx ⊗ σx ⊗ σx`. -/
noncomputable def XXX : Op3 := σX ⊗ₖ σX ⊗ₖ σX

/-! ## Single-qubit products feeding the three middle/edge slots -/

private theorem qXYY : σX * σY * σY = σX := by rw [mul_assoc, σY_mul_σY, mul_one]
private theorem qYYX : σY * σY * σX = σX := by rw [σY_mul_σY, one_mul]
private theorem qYXY : σY * σX * σY = (-1 : ℂ) • σX := by
  rw [σY_mul_σX, smul_mul_assoc, σZ_mul_σY, smul_smul, neg_mul_neg, Complex.I_mul_I]

/-! ## Each Mermin observable is a dichotomic (±1) observable -/

theorem XYY_sq : XYY * XYY = 1 := by
  unfold XYY
  rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul]
  simp only [σX_mul_σX, σY_mul_σY, Matrix.one_kronecker_one]

/-! ## The all-versus-nothing GHZ identity -/

/-- **The all-versus-nothing GHZ identity.** `(XYY)(YXY)(YYX) = −XXX`: the product
of the three jointly-measurable Mermin correlation operators equals *minus* the
fourth. Local realism would force `+XXX` (each factor is ±1 and the `σy²` cancel);
quantum mechanically the middle qubit contributes `σyσxσy = −σx`, flipping the
sign. This is the deterministic core of the GHZ theorem. -/
theorem mermin_all_versus_nothing : XYY * YXY * YYX = -XXX := by
  unfold XYY YXY YYX XXX
  simp only [← Matrix.mul_kronecker_mul, qXYY, qYXY, qYYX]
  rw [Matrix.kronecker_smul, Matrix.smul_kronecker, neg_one_smul]

theorem YXY_sq : YXY * YXY = 1 := by
  unfold YXY
  rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul]
  simp only [σX_mul_σX, σY_mul_σY, Matrix.one_kronecker_one]

theorem YYX_sq : YYX * YYX = 1 := by
  unfold YYX
  rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul]
  simp only [σX_mul_σX, σY_mul_σY, Matrix.one_kronecker_one]

theorem XXX_sq : XXX * XXX = 1 := by
  unfold XXX
  rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul]
  simp only [σX_mul_σX, Matrix.one_kronecker_one]

/-! ## Joint measurability: the three correlation observables pairwise commute

This is the premise the all-versus-nothing argument rests on — the operators can
be assigned simultaneous values. Each commutation comes down to the cancelling of
the two `±i` scalars from the off-diagonal Pauli products (`mul_comm` on `ℂ`). -/

theorem XYY_YXY_commute : Commute XYY YXY := by
  show XYY * YXY = YXY * XYY
  unfold XYY YXY
  simp only [← Matrix.mul_kronecker_mul, σX_mul_σY, σY_mul_σX, σY_mul_σY,
             Matrix.smul_kronecker, Matrix.kronecker_smul, smul_smul]
  congr 1
  ring

theorem XYY_YYX_commute : Commute XYY YYX := by
  show XYY * YYX = YYX * XYY
  unfold XYY YYX
  simp only [← Matrix.mul_kronecker_mul, σX_mul_σY, σY_mul_σX, σY_mul_σY,
             Matrix.smul_kronecker, Matrix.kronecker_smul, smul_smul]
  congr 1
  ring

theorem YXY_YYX_commute : Commute YXY YYX := by
  show YXY * YYX = YYX * YXY
  unfold YXY YYX
  simp only [← Matrix.mul_kronecker_mul, σX_mul_σY, σY_mul_σX, σY_mul_σY,
             Matrix.smul_kronecker, Matrix.kronecker_smul, smul_smul]
  congr 1
  ring

/-- `XXX` commutes with `XYY` — completing all-four joint measurability. -/
theorem XYY_XXX_commute : Commute XYY XXX := by
  show XYY * XXX = XXX * XYY
  unfold XYY XXX
  simp only [← Matrix.mul_kronecker_mul, σX_mul_σX, σX_mul_σY, σY_mul_σX,
             Matrix.smul_kronecker, Matrix.kronecker_smul, smul_smul]
  congr 1
  ring

/-- `XXX` commutes with `YXY`. -/
theorem YXY_XXX_commute : Commute YXY XXX := by
  show YXY * XXX = XXX * YXY
  unfold YXY XXX
  simp only [← Matrix.mul_kronecker_mul, σX_mul_σX, σX_mul_σY, σY_mul_σX,
             Matrix.smul_kronecker, Matrix.kronecker_smul, smul_smul]
  congr 1
  ring

/-- `XXX` commutes with `YYX`. The four Mermin observables are now a fully
commuting set — jointly measurable, the complete GHZ premise. -/
theorem YYX_XXX_commute : Commute YYX XXX := by
  show YYX * XXX = XXX * YYX
  unfold YYX XXX
  simp only [← Matrix.mul_kronecker_mul, σX_mul_σX, σX_mul_σY, σY_mul_σX,
             Matrix.smul_kronecker, Matrix.kronecker_smul, smul_smul]
  congr 1
  ring

/-- **The symmetric all-versus-nothing form.** The product of all four Mermin
observables is `−I`: from `(XYY)(YXY)(YYX) = −XXX` and `XXX² = 1`. Classically
each factor is `±1` so the product of the four *values* would be `+1`; quantum
mechanically the operators multiply to `−I`. -/
theorem mermin_product_eq_neg_one : XYY * YXY * YYX * XXX = -1 := by
  rw [mermin_all_versus_nothing, neg_mul, XXX_sq]

assert_no_sorry XYY_sq
assert_no_sorry XXX_sq
assert_no_sorry XYY_YXY_commute
assert_no_sorry YXY_YYX_commute
assert_no_sorry XYY_XXX_commute
assert_no_sorry YYX_XXX_commute
assert_no_sorry mermin_all_versus_nothing
assert_no_sorry mermin_product_eq_neg_one

end PhysProof.Quantum.MerminGHZ
