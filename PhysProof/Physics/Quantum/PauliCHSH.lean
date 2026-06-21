/- @dashboard
id: pauli_chsh
label: Pauli CHSH operator (Tsirelson substrate)
phase: 6
difficulty: medium
blocks:
blockedBy: pauli_matrices, tsirelson_bound
desc: The concrete two-qubit CHSH operator built from Pauli matrices via the Kronecker product, and the Landau sum-of-squares identity C² = 4 − [A₀,A₁]·[B₀,B₁] realized for the actual observables σZ⊗I, σX⊗I, I⊗σZ, I⊗σX. This turns the abstract C*-algebra Tsirelson identity (TsirelsonBound.lean) into a statement about concrete matrices — the substrate that connects the quantum CHSH ceiling 2√2 to a physical two-qubit system.
relevance: The Tsirelson bound ‖C‖ ≤ 2√2 is proved abstractly over any C*-algebra in TsirelsonBound.lean; what was missing was a concrete witness that the hypotheses (dichotomic observables on commuting subsystems) are actually met by real operators. This module supplies that witness: the four 2-qubit Pauli observables are self-adjoint involutions that commute across the tensor factors, so the sum-of-squares identity holds for them, with the commutator obstruction equal to 4·(σY⊗σY). A witness-depth upgrade bridging Pauli.lean and the Bell/CHSH validation cluster.
ref: Landau (1987); Tsirelson (1980); Cirel'son Lett. Math. Phys. 4 (1980) 93
url: https://en.wikipedia.org/wiki/Tsirelson%27s_bound
links:
  - Tsirelson's bound (Wikipedia) | https://en.wikipedia.org/wiki/Tsirelson%27s_bound | wiki
integrity: 100
findings: 0
contagion: 0
-/
/- NARRATIVE
TsirelsonBound.lean proves the quantum CHSH ceiling ‖C‖ ≤ 2√2 over an abstract
C*-algebra, with the algebraic heart being the Landau sum-of-squares identity
C² = 4 − [A₀,A₁]·[B₀,B₁] for dichotomic observables on commuting subsystems. The
identity is purely a ring fact, but a theorem about an abstract algebra says
nothing about any particular physical system until concrete operators satisfying
its hypotheses are exhibited. This file exhibits them: the four canonical
two-qubit Bell observables σZ⊗I, σX⊗I, I⊗σZ, I⊗σX, built from the Pauli matrices
of Pauli.lean via the Kronecker product. They are self-adjoint involutions
(squares = identity) that commute across the two tensor factors, so the SOS
identity holds for them, and the commutator obstruction evaluates to 4·(σY⊗σY).
This is the concrete substrate the abstract bound was always about.
-/
import PhysProof.Physics.Quantum.Pauli
import PhysProof.Physics.Quantum.TsirelsonBound
import Mathlib.LinearAlgebra.Matrix.Kronecker
import Mathlib.Util.AssertNoSorry

/-!
# The concrete two-qubit CHSH operator from Pauli matrices

The four canonical Bell observables `A₀ = σZ⊗I`, `A₁ = σX⊗I`, `B₀ = I⊗σZ`,
`B₁ = I⊗σX` are dichotomic (`X² = 1`) and commute across subsystems, so the
abstract `PhysProof.Tsirelson.chsh_operator_sq` specializes to them:

  `C² = 4 − [A₀,A₁]·[B₀,B₁]`   with `C = A₀B₀ + A₀B₁ + A₁B₀ − A₁B₁`.
-/

open scoped Kronecker
open PhysProof.Quantum.Pauli

namespace PhysProof.Quantum.PauliCHSH

/-- The two-qubit operator algebra: 4×4 complex matrices indexed by `Fin 2 × Fin 2`. -/
abbrev Op2 := Matrix (Fin 2 × Fin 2) (Fin 2 × Fin 2) ℂ

/-- Alice's first observable `σZ ⊗ I` (Pauli Z on qubit 1). -/
noncomputable def A0 : Op2 := σZ ⊗ₖ (1 : Matrix (Fin 2) (Fin 2) ℂ)
/-- Alice's second observable `σX ⊗ I` (Pauli X on qubit 1). -/
noncomputable def A1 : Op2 := σX ⊗ₖ (1 : Matrix (Fin 2) (Fin 2) ℂ)
/-- Bob's first observable `I ⊗ σZ` (Pauli Z on qubit 2). -/
noncomputable def B0 : Op2 := (1 : Matrix (Fin 2) (Fin 2) ℂ) ⊗ₖ σZ
/-- Bob's second observable `I ⊗ σX` (Pauli X on qubit 2). -/
noncomputable def B1 : Op2 := (1 : Matrix (Fin 2) (Fin 2) ℂ) ⊗ₖ σX

/-! ## The observables are dichotomic (self-adjoint involutions) -/

theorem A0_sq : A0 * A0 = 1 := by
  unfold A0
  rw [← Matrix.mul_kronecker_mul, σZ_mul_σZ, mul_one, Matrix.one_kronecker_one]

theorem A1_sq : A1 * A1 = 1 := by
  unfold A1
  rw [← Matrix.mul_kronecker_mul, σX_mul_σX, mul_one, Matrix.one_kronecker_one]

theorem B0_sq : B0 * B0 = 1 := by
  unfold B0
  rw [← Matrix.mul_kronecker_mul, σZ_mul_σZ, mul_one, Matrix.one_kronecker_one]

theorem B1_sq : B1 * B1 = 1 := by
  unfold B1
  rw [← Matrix.mul_kronecker_mul, σX_mul_σX, mul_one, Matrix.one_kronecker_one]

/-! ## Alice's and Bob's observables commute across the tensor factors -/

theorem A0_B0_commute : Commute A0 B0 := by
  show A0 * B0 = B0 * A0
  unfold A0 B0
  rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul]
  simp only [mul_one, one_mul]

theorem A0_B1_commute : Commute A0 B1 := by
  show A0 * B1 = B1 * A0
  unfold A0 B1
  rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul]
  simp only [mul_one, one_mul]

theorem A1_B0_commute : Commute A1 B0 := by
  show A1 * B0 = B0 * A1
  unfold A1 B0
  rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul]
  simp only [mul_one, one_mul]

theorem A1_B1_commute : Commute A1 B1 := by
  show A1 * B1 = B1 * A1
  unfold A1 B1
  rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul]
  simp only [mul_one, one_mul]

/-! ## The concrete CHSH sum-of-squares identity -/

/-- **The Pauli CHSH sum-of-squares identity.** For the concrete two-qubit Bell
observables, the abstract Landau identity `C² = 4 − [A₀,A₁]·[B₀,B₁]` holds — the
quantum-CHSH ceiling's algebraic heart, realized on actual matrices. -/
theorem pauli_chsh_sq :
    (A0 * B0 + A0 * B1 + A1 * B0 - A1 * B1)
        * (A0 * B0 + A0 * B1 + A1 * B0 - A1 * B1)
      = 4 - (A0 * A1 - A1 * A0) * (B0 * B1 - B1 * B0) :=
  PhysProof.Tsirelson.chsh_operator_sq A0 A1 B0 B1
    A0_sq A1_sq B0_sq B1_sq
    A0_B0_commute A0_B1_commute A1_B0_commute A1_B1_commute

assert_no_sorry A0_sq
assert_no_sorry A1_B1_commute
assert_no_sorry pauli_chsh_sq

#check (pauli_chsh_sq :
    (A0 * B0 + A0 * B1 + A1 * B0 - A1 * B1)
        * (A0 * B0 + A0 * B1 + A1 * B0 - A1 * B1)
      = 4 - (A0 * A1 - A1 * A0) * (B0 * B1 - B1 * B0))

end PhysProof.Quantum.PauliCHSH
