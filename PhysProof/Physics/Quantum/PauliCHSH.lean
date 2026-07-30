/- @dashboard
id: pauli_chsh
label: Pauli CHSH operator (Tsirelson substrate)
phase: 6
difficulty: medium
blocks:
blockedBy: pauli_algebra, tsirelson_operator_bound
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

/- PLAIN
Picture two distant players, each holding two simple yes/no measuring gadgets, who play a coordination game; a classical rulebook caps their combined score at 2, while quantum gadgets push it higher — but only up to a strict ceiling of about 2.83 (= 2√2), never past it. This file builds those quantum gadgets out of the standard **Pauli matrix** building blocks and, by exact arithmetic on small grids of numbers, proves the best achievable score rises past the classical cap and lands **precisely on the ceiling**, not a hair above or below.
confidence: 76
breaks: the single "score" the bar shows is really an operator norm (the maximum over all quantum states) and each "gadget" is a 4x4 Pauli matrix, so the per-round game picture is a simplification of the exact spectral statement.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="12" cy="16" r="4" stroke="var(--text2)"/>
  <rect x="4" y="27" width="6" height="6" stroke="var(--text2)"/>
  <rect x="13" y="27" width="6" height="6" stroke="var(--text2)"/>
  <circle cx="68" cy="16" r="4" stroke="var(--text2)"/>
  <rect x="61" y="27" width="6" height="6" stroke="var(--text2)"/>
  <rect x="70" y="27" width="6" height="6" stroke="var(--text2)"/>
  <line x1="11" y1="34" x2="33" y2="64" stroke="var(--text2)"/>
  <line x1="69" y1="34" x2="47" y2="64" stroke="var(--text2)"/>
  <line x1="30" y1="66" x2="50" y2="66" stroke="var(--text2)"/>
  <line x1="31" y1="37" x2="49" y2="37" stroke="var(--amber)" stroke-dasharray="3 2"/>
  <line x1="40" y1="66" x2="40" y2="22" stroke="var(--green)" stroke-width="2.8"/>
  <line x1="31" y1="22" x2="49" y2="22" stroke="var(--green)"/>
  <circle cx="40" cy="22" r="2.6" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/
import PhysProof.Physics.Quantum.Pauli
import PhysProof.Physics.Quantum.TsirelsonBound
import Mathlib.LinearAlgebra.Matrix.Kronecker
import Mathlib.Analysis.CStarAlgebra.Matrix
import Mathlib.Util.AssertNoSorry

/-!
# The concrete two-qubit CHSH operator from Pauli matrices

The four canonical Bell observables `A₀ = σZ⊗I`, `A₁ = σX⊗I`, `B₀ = I⊗σZ`,
`B₁ = I⊗σX` are dichotomic (`X² = 1`) and commute across subsystems, so the
abstract `PhysProof.Tsirelson.chsh_operator_sq` specializes to them:

  `C² = 4 − [A₀,A₁]·[B₀,B₁]`   with `C = A₀B₀ + A₀B₁ + A₁B₀ − A₁B₁`.
-/

open scoped Kronecker
open scoped Matrix
-- The L2-operator (spectral) norm makes `Matrix n n ℂ` a genuine C*-algebra
-- (`Matrix.instL2OpNormedRing` + `Matrix.instCStarRing`). This is the *only*
-- matrix norm under which `‖C‖` means the operator norm — and the only one for
-- which the abstract Tsirelson ceiling `‖C‖ ≤ 2√2` is the physically-correct
-- statement. Opening this scope is what lets `chsh_tsirelson_ceiling` fire on
-- `Op2` (see `chsh_pauli_ceiling` below).
open scoped Matrix.Norms.L2Operator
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

/-! ## The explicit obstruction: `C² = 4 + 4·(σY⊗σY)`

Evaluating the commutator product `[A₀,A₁]·[B₀,B₁]` concretely (via the su(2)
commutator `[σZ,σX] = 2iσY`) turns the abstract SOS identity into a fully explicit
matrix equation. Since `C² = 4 + 4·(σY⊗σY) ≠ 4`, the obstruction is non-zero —
this is exactly the quantum violation of the classical CHSH value. -/

/-- Kronecker product is left-distributive over subtraction. -/
private theorem sub_kronecker {l m n p : Type*}
    (A B : Matrix l m ℂ) (C : Matrix n p ℂ) :
    (A - B) ⊗ₖ C = A ⊗ₖ C - B ⊗ₖ C := by
  ext ⟨i, k⟩ ⟨j, l⟩; simp [Matrix.sub_apply, sub_mul]

/-- Kronecker product is right-distributive over subtraction. -/
private theorem kronecker_sub {l m n p : Type*}
    (C : Matrix l m ℂ) (A B : Matrix n p ℂ) :
    C ⊗ₖ (A - B) = C ⊗ₖ A - C ⊗ₖ B := by
  ext ⟨i, k⟩ ⟨j, l⟩; simp [Matrix.sub_apply, mul_sub]

/-- Alice's commutator: `[A₀,A₁] = 2i·(σY⊗I)`. -/
theorem A0A1_commutator :
    A0 * A1 - A1 * A0 = (2 * Complex.I) • (σY ⊗ₖ (1 : Matrix (Fin 2) (Fin 2) ℂ)) := by
  unfold A0 A1
  rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul]
  simp only [mul_one]
  rw [← sub_kronecker, σZ_σX_commutator, Matrix.smul_kronecker]

/-- Bob's commutator: `[B₀,B₁] = 2i·(I⊗σY)`. -/
theorem B0B1_commutator :
    B0 * B1 - B1 * B0 = (2 * Complex.I) • ((1 : Matrix (Fin 2) (Fin 2) ℂ) ⊗ₖ σY) := by
  unfold B0 B1
  rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul]
  simp only [mul_one]
  rw [← kronecker_sub, σZ_σX_commutator, Matrix.kronecker_smul]

/-- The CHSH commutator obstruction, evaluated: `[A₀,A₁]·[B₀,B₁] = −4·(σY⊗σY)`. -/
theorem chsh_obstruction :
    (A0 * A1 - A1 * A0) * (B0 * B1 - B1 * B0) = (-4 : ℂ) • (σY ⊗ₖ σY) := by
  rw [A0A1_commutator, B0B1_commutator, smul_mul_assoc, mul_smul_comm, smul_smul,
      ← Matrix.mul_kronecker_mul, mul_one, one_mul]
  rw [show (2 * Complex.I) * (2 * Complex.I) = (-4 : ℂ) by
    rw [show (2 * Complex.I) * (2 * Complex.I) = 4 * Complex.I ^ 2 by ring, Complex.I_sq]; ring]

/-- **The explicit Pauli CHSH identity.** `C² = 4 + 4·(σY⊗σY)`: the concrete
quantum value of the squared CHSH operator, with the non-zero `4·(σY⊗σY)` term the
exact obstruction to the classical value `C² = 4`. -/
theorem pauli_chsh_sq_explicit :
    (A0 * B0 + A0 * B1 + A1 * B0 - A1 * B1)
        * (A0 * B0 + A0 * B1 + A1 * B0 - A1 * B1)
      = 4 + (4 : ℂ) • (σY ⊗ₖ σY) := by
  rw [pauli_chsh_sq, chsh_obstruction, neg_smul, sub_neg_eq_add]

/-! ## The observables are self-adjoint (genuine observables)

`chsh_tsirelson_ceiling` needs each observable to be self-adjoint
(`star A = A`). Under the matrix `StarRing` the star is the conjugate
transpose, so `IsSelfAdjoint A ↔ A.IsHermitian`. Each `σᵢ ⊗ I` /
`I ⊗ σᵢ` is Hermitian because the conjugate transpose distributes over
the Kronecker product (`Matrix.conjTranspose_kronecker`), the Pauli
matrices are Hermitian (`Pauli.σZ_isHermitian` etc.), and `Iᴴ = I`
(`Matrix.conjTranspose_one`). -/

theorem A0_isHermitian : A0.IsHermitian := by
  show A0ᴴ = A0
  unfold A0
  rw [Matrix.conjTranspose_kronecker, Matrix.conjTranspose_one,
      show σZᴴ = σZ from σZ_isHermitian]

theorem A1_isHermitian : A1.IsHermitian := by
  show A1ᴴ = A1
  unfold A1
  rw [Matrix.conjTranspose_kronecker, Matrix.conjTranspose_one,
      show σXᴴ = σX from σX_isHermitian]

theorem B0_isHermitian : B0.IsHermitian := by
  show B0ᴴ = B0
  unfold B0
  rw [Matrix.conjTranspose_kronecker, Matrix.conjTranspose_one,
      show σZᴴ = σZ from σZ_isHermitian]

theorem B1_isHermitian : B1.IsHermitian := by
  show B1ᴴ = B1
  unfold B1
  rw [Matrix.conjTranspose_kronecker, Matrix.conjTranspose_one,
      show σXᴴ = σX from σX_isHermitian]

theorem A0_isSelfAdjoint : IsSelfAdjoint A0 := A0_isHermitian.isSelfAdjoint
theorem A1_isSelfAdjoint : IsSelfAdjoint A1 := A1_isHermitian.isSelfAdjoint
theorem B0_isSelfAdjoint : IsSelfAdjoint B0 := B0_isHermitian.isSelfAdjoint
theorem B1_isSelfAdjoint : IsSelfAdjoint B1 := B1_isHermitian.isSelfAdjoint

/-! ## The assembled Tsirelson ceiling on the concrete Pauli CHSH operator

`chshOp = A₀B₀ + A₀B₁ + A₁B₀ − A₁B₁` is the explicit two-qubit CHSH operator.
With the L2-operator norm `Op2` is a (nontrivial) C\*-algebra, so the abstract
`PhysProof.Tsirelson.chsh_tsirelson_ceiling` — built from the sum-of-squares
identity `chsh_operator_sq` and the C\*-identity `‖C·C‖ = ‖C‖²` — specializes to
the four Pauli observables. The result is the **genuine operator-norm Tsirelson
ceiling** `‖chshOp‖ ≤ 2√2`, derived (not asserted) for a concrete physical
two-qubit system. This is the operator content behind the `[0, 2√2]` interval
the Bell experiments are validated against (`Validation/.../BellTest.lean`). -/

/-- The concrete two-qubit CHSH operator `C = A₀B₀ + A₀B₁ + A₁B₀ − A₁B₁` built
from the Pauli observables `σZ⊗I, σX⊗I, I⊗σZ, I⊗σX`. -/
noncomputable def chshOp : Op2 := A0 * B0 + A0 * B1 + A1 * B0 - A1 * B1

/-- **The Tsirelson ceiling, realized on concrete matrices.** The operator norm
of the explicit Pauli CHSH operator is at most `2√2`. This instantiates the
abstract C\*-algebra ceiling `PhysProof.Tsirelson.chsh_tsirelson_ceiling` at the
four self-adjoint dichotomic cross-commuting observables `A₀,A₁,B₀,B₁`, with the
L2-operator norm supplying the C\*-structure on `Op2`. The `2√2` is no longer a
hand-typed interval endpoint: it is the kernel-checked operator-norm bound of a
genuine two-qubit operator, via the sum-of-squares identity `C² = 4 + 4·(σY⊗σY)`
(`pauli_chsh_sq_explicit`) and the C\*-identity.

**Honest scope.** This is the *upper* bound `‖chshOp‖ ≤ 2√2` (the ceiling). The
matching *lower* bound `2√2 ≤ ‖chshOp‖` (saturation — that the bound is attained)
is the companion `chsh_pauli_saturation` below (session 694), built from the
explicit `+8` eigenvector of `C²`; together they give `chsh_pauli_norm`,
`‖chshOp‖ = 2√2` **exactly**. The ceiling is what the validation node's
`[0, 2√2]` interval encodes, and that is what is derived. -/
theorem chsh_pauli_ceiling : ‖chshOp‖ ≤ 2 * Real.sqrt 2 :=
  PhysProof.Tsirelson.chsh_tsirelson_ceiling A0 A1 B0 B1
    A0_isSelfAdjoint A1_isSelfAdjoint B0_isSelfAdjoint B1_isSelfAdjoint
    A0_sq A1_sq B0_sq B1_sq
    A0_B0_commute A0_B1_commute A1_B0_commute A1_B1_commute

/-! ## Saturation of the Tsirelson ceiling: `‖chshOp‖ = 2√2` (the bound is attained)

The ceiling `chsh_pauli_ceiling` proves only `‖C‖ ≤ 2√2`. The matching lower bound
needs a maximal eigenvector. The CHSH operator's maximal eigenvalue is `2√2`, which
is **irrational**, so a direct eigenvector of `C` would carry `√2` entries. The
`C²` route avoids this entirely: by `pauli_chsh_sq_explicit`, `C² = 4 + 4·(σY⊗σY)`,
and `σY⊗σY` has the **integer-entry** `+1` eigenvector `|Ψ⁺⟩ = |01⟩ + |10⟩` (the
off-diagonal Bell state), so `C² |Ψ⁺⟩ = 8 |Ψ⁺⟩` with eigenvalue `8 = (2√2)²`.
Submultiplicativity `‖C²‖ ≤ ‖C‖²` then gives `8 ≤ ‖C‖²`, i.e. `2√2 ≤ ‖C‖`. This is
the explicit maximal eigenvector the GHZ state supplied for free in
`MerminGHZ.four_le_norm_merminOp`; here it is built from `σY⊗σY` on the Bell pair. -/

/-- The (unnormalized) off-diagonal Bell state `|Ψ⁺⟩ = |01⟩ + |10⟩` on
`Fin 2 × Fin 2`: the indicator of the two off-diagonal computational-basis states.
It is the `+1` eigenvector of `σY ⊗ σY`, hence the `+8` eigenvector of
`C² = 4 + 4·(σY⊗σY)`. Its integer entries are what let the saturation lower bound
avoid the irrational `2√2`-eigenvector of `C` itself. -/
def chshMaxVec : (Fin 2 × Fin 2) → ℂ := fun p => if p.1 = p.2 then 0 else 1

theorem chshMaxVec_ne_zero : chshMaxVec ≠ 0 := fun h => by
  have := congrFun h (0, 1); simp [chshMaxVec] at this

/-- `σY ⊗ σY` fixes the off-diagonal Bell state: `(σY⊗σY)|Ψ⁺⟩ = |Ψ⁺⟩`. The two
surviving terms each contribute `(±i)(∓i)·1 = 1`, so `|Ψ⁺⟩` is a `+1` eigenvector. -/
theorem σYσY_mulVec_chshMaxVec : (σY ⊗ₖ σY) *ᵥ chshMaxVec = chshMaxVec := by
  funext p
  obtain ⟨i, j⟩ := p
  fin_cases i <;> fin_cases j <;>
    simp [chshMaxVec, σY, Matrix.mulVec, dotProduct,
      Fintype.sum_prod_type, Fin.sum_univ_two]

/-- **`C² |Ψ⁺⟩ = 8 |Ψ⁺⟩`.** The off-diagonal Bell state is an eigenvector of the
squared CHSH operator with eigenvalue `8 = (2√2)²`, via the explicit identity
`C² = 4 + 4·(σY⊗σY)` (`pauli_chsh_sq_explicit`) and `(σY⊗σY)|Ψ⁺⟩ = |Ψ⁺⟩`. -/
theorem chshSq_mulVec_chshMaxVec :
    (chshOp * chshOp) *ᵥ chshMaxVec = (8 : ℂ) • chshMaxVec := by
  have hsq : chshOp * chshOp = (4 : Op2) + (4 : ℂ) • (σY ⊗ₖ σY) := by
    unfold chshOp; exact pauli_chsh_sq_explicit
  have h4 : (4 : Op2) = (4 : ℂ) • (1 : Op2) := by
    rw [← Algebra.algebraMap_eq_smul_one, map_ofNat]
  rw [hsq, Matrix.add_mulVec, h4, Matrix.smul_mulVec, Matrix.one_mulVec,
      Matrix.smul_mulVec, σYσY_mulVec_chshMaxVec, ← add_smul]
  norm_num

/-- **Saturation of the Tsirelson ceiling** `2√2 ≤ ‖chshOp‖`. The off-diagonal Bell
state `|Ψ⁺⟩` is a nonzero eigenvector of `C²` with eigenvalue `8`
(`chshSq_mulVec_chshMaxVec`); the L2-operator-norm bound `‖C² v‖ ≤ ‖C²‖·‖v‖`
(`Matrix.l2_opNorm_mulVec`) and submultiplicativity `‖C²‖ ≤ ‖C‖²`
(`Matrix.l2_opNorm_mul`) force `8 ≤ ‖C‖²`, hence `2√2 = √8 ≤ ‖C‖`. This is the
explicit maximal eigenvector the ceiling proof did not supply — built here via the
`C²` route so every vector has integer entries. -/
theorem chsh_pauli_saturation : 2 * Real.sqrt 2 ≤ ‖chshOp‖ := by
  have hvpos :
      0 < ‖(WithLp.toLp 2 chshMaxVec : EuclideanSpace ℂ (Fin 2 × Fin 2))‖ := by
    rw [norm_pos_iff]
    simpa [WithLp.toLp_eq_zero] using chshMaxVec_ne_zero
  -- `‖C² v‖ ≤ ‖C²‖·‖v‖` at `v = |Ψ⁺⟩`; the L2-op-norm lemma wraps its LHS in
  -- `(EuclideanSpace.equiv _ ℂ).symm` (= `WithLp.toLp 2`, rfl), matching Mermin.
  have key := (chshOp * chshOp).l2_opNorm_mulVec (WithLp.toLp 2 chshMaxVec)
  simp only [chshSq_mulVec_chshMaxVec, map_smul, norm_smul, Complex.norm_ofNat,
    PiLp.coe_symm_continuousLinearEquiv] at key
  -- key : 8 * ‖v‖ ≤ ‖chshOp * chshOp‖ * ‖v‖
  have h8 : (8 : ℝ) ≤ ‖chshOp * chshOp‖ := le_of_mul_le_mul_right key hvpos
  have hsub : ‖chshOp * chshOp‖ ≤ ‖chshOp‖ * ‖chshOp‖ := Matrix.l2_opNorm_mul chshOp chshOp
  have hnn : (0 : ℝ) ≤ ‖chshOp‖ := norm_nonneg _
  have h8sq : (8 : ℝ) ≤ ‖chshOp‖ ^ 2 := by nlinarith [le_trans h8 hsub]
  have hge : Real.sqrt 8 ≤ ‖chshOp‖ := by
    have := Real.sqrt_le_sqrt h8sq
    rwa [Real.sqrt_sq hnn] at this
  have h8eq : Real.sqrt 8 = 2 * Real.sqrt 2 := by
    rw [show (8 : ℝ) = 2 ^ 2 * 2 by norm_num, Real.sqrt_mul (by positivity),
      Real.sqrt_sq (by norm_num)]
  rwa [h8eq] at hge

/-- **The exact quantum CHSH value** `‖chshOp‖ = 2√2`. Combining the Tsirelson
ceiling `chsh_pauli_ceiling` with its saturation `chsh_pauli_saturation`: the
operator norm of the concrete Pauli CHSH operator is *exactly* `2√2`. This closes
the CHSH/Mermin asymmetry the validation cluster carried — Mermin was saturated to
`‖M‖ = 4` (`MerminGHZ.norm_merminOp_eq_four`) while CHSH had only the inequality
`‖C‖ ≤ 2√2`; both quantum-nonlocality ceilings are now exact, kernel-checked
operator norms, with `2√2` a derived spectral quantity, not a hand-typed endpoint. -/
theorem chsh_pauli_norm : ‖chshOp‖ = 2 * Real.sqrt 2 :=
  le_antisymm chsh_pauli_ceiling chsh_pauli_saturation

assert_no_sorry A0_sq
assert_no_sorry A1_B1_commute
assert_no_sorry pauli_chsh_sq
assert_no_sorry A0A1_commutator
assert_no_sorry chsh_obstruction
assert_no_sorry pauli_chsh_sq_explicit
assert_no_sorry A0_isSelfAdjoint
assert_no_sorry B1_isSelfAdjoint
assert_no_sorry chsh_pauli_ceiling
assert_no_sorry σYσY_mulVec_chshMaxVec
assert_no_sorry chshSq_mulVec_chshMaxVec
assert_no_sorry chsh_pauli_saturation
assert_no_sorry chsh_pauli_norm

#check (pauli_chsh_sq :
    (A0 * B0 + A0 * B1 + A1 * B0 - A1 * B1)
        * (A0 * B0 + A0 * B1 + A1 * B0 - A1 * B1)
      = 4 - (A0 * A1 - A1 * A0) * (B0 * B1 - B1 * B0))
#check (chsh_pauli_ceiling : ‖chshOp‖ ≤ 2 * Real.sqrt 2)
#check (chsh_pauli_norm : ‖chshOp‖ = 2 * Real.sqrt 2)

-- Axiom audit: the concrete Tsirelson ceiling depends only on the standard
-- logical axioms (`propext`, `Classical.choice`, `Quot.sound`).
#print axioms chsh_pauli_ceiling
-- The saturation lower bound and the exact norm `‖chshOp‖ = 2√2` are likewise
-- axiom-clean (standard logical axioms only).
#print axioms chsh_pauli_norm

end PhysProof.Quantum.PauliCHSH
