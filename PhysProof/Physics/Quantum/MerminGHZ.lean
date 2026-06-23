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

open scoped Kronecker Matrix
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

/-! ## The vector mixed-product bridge (Kronecker ⊗ matrix-vector)

To evaluate a tensor observable like `XYY` on a product state we need the
*vector* mixed-product property: a Kronecker product of operators acts on a
Kronecker product of vectors factor by factor. Mathlib carries the matrix-`vec`
(vectorization) form `kronecker_mulVec_vec` in `Mathlib/LinearAlgebra/Matrix/Vec.lean`
but not this vector form, so we build it here. It is the bridge s684 flagged as
the analytic step toward the GHZ state value. -/

/-- Kronecker (tensor) product of two vectors: `(a ⊗ᵥ b) (i, j) = a i * b j`. -/
def vKron {m n R : Type*} [Mul R] (a : m → R) (b : n → R) : m × n → R :=
  fun p => a p.1 * b p.2

@[simp] theorem vKron_apply {m n R : Type*} [Mul R] (a : m → R) (b : n → R) (i : m) (j : n) :
    vKron a b (i, j) = a i * b j := rfl

/-- **Mixed-product property for matrix-vector multiplication.** The Kronecker
product of two operators applied to the Kronecker product of two vectors factors:
`(A ⊗ₖ B) *ᵥ (a ⊗ᵥ b) = (A *ᵥ a) ⊗ᵥ (B *ᵥ b)`. This lets a tensor observable be
evaluated on a product state coordinate-free, one tensor slot at a time. -/
theorem kron_mulVec_vKron {l m p q R : Type*} [CommSemiring R] [Fintype m] [Fintype q]
    (A : Matrix l m R) (B : Matrix p q R) (a : m → R) (b : q → R) :
    (A ⊗ₖ B) *ᵥ vKron a b = vKron (A *ᵥ a) (B *ᵥ b) := by
  ext ⟨i, k⟩
  rw [vKron_apply]
  simp only [Matrix.mulVec, dotProduct]
  rw [← Finset.univ_product_univ, Finset.sum_product, Finset.sum_mul]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun l _ => ?_
  simp only [Matrix.kronecker_apply, vKron_apply]
  ring

assert_no_sorry XYY_sq
assert_no_sorry XXX_sq
assert_no_sorry XYY_YXY_commute
assert_no_sorry YXY_YYX_commute
assert_no_sorry XYY_XXX_commute
assert_no_sorry YYX_XXX_commute
/-! ## The GHZ state value: the Mermin operator reaches 4

With the mixed-product bridge in hand, the GHZ state value `M = 4` is a finite
computation: each tensor observable acts on a product state factor by factor, the
single-qubit Pauli actions on the computational basis are four equalities, and the
scalars collapse via `i² = −1`. This is the eigenvalue s684 flagged as the analytic
frontier — now a clean consequence of the bridge. -/

/-- `vKron` pulls a left scalar out: `(c • a) ⊗ᵥ b = c • (a ⊗ᵥ b)`. -/
@[simp] theorem smul_vKron_left {m n : Type*} (c : ℂ) (a : m → ℂ) (b : n → ℂ) :
    vKron (c • a) b = c • vKron a b := by
  funext p; simp only [vKron, Pi.smul_apply, smul_eq_mul]; ring

/-- `vKron` pulls a right scalar out: `a ⊗ᵥ (c • b) = c • (a ⊗ᵥ b)`. -/
@[simp] theorem smul_vKron_right {m n : Type*} (c : ℂ) (a : m → ℂ) (b : n → ℂ) :
    vKron a (c • b) = c • vKron a b := by
  funext p; simp only [vKron, Pi.smul_apply, smul_eq_mul]; ring

/-- Computational basis kets `|0⟩`, `|1⟩` of a qubit. -/
def e0 : Fin 2 → ℂ := ![1, 0]
def e1 : Fin 2 → ℂ := ![0, 1]

theorem σX_mulVec_e0 : σX *ᵥ e0 = e1 := by
  funext i; fin_cases i <;> simp [σX, e0, e1, Matrix.mulVec, dotProduct, Fin.sum_univ_two]
theorem σX_mulVec_e1 : σX *ᵥ e1 = e0 := by
  funext i; fin_cases i <;> simp [σX, e0, e1, Matrix.mulVec, dotProduct, Fin.sum_univ_two]
theorem σY_mulVec_e0 : σY *ᵥ e0 = Complex.I • e1 := by
  funext i; fin_cases i <;> simp [σY, e0, e1, Matrix.mulVec, dotProduct, Fin.sum_univ_two]
theorem σY_mulVec_e1 : σY *ᵥ e1 = (-Complex.I) • e0 := by
  funext i; fin_cases i <;> simp [σY, e0, e1, Matrix.mulVec, dotProduct, Fin.sum_univ_two]
theorem σZ_mulVec_e0 : σZ *ᵥ e0 = e0 := by
  funext i; fin_cases i <;> simp [σZ, e0, e1, Matrix.mulVec, dotProduct, Fin.sum_univ_two]
theorem σZ_mulVec_e1 : σZ *ᵥ e1 = (-1 : ℂ) • e1 := by
  funext i; fin_cases i <;> simp [σZ, e0, e1, Matrix.mulVec, dotProduct, Fin.sum_univ_two]

/-- The (unnormalized) three-qubit GHZ state `|000⟩ − |111⟩`. The eigenvalue
`M = 4` is scale-invariant, so the `1/√2` normalization is omitted. -/
def ghzState : ((Fin 2 × Fin 2) × Fin 2) → ℂ :=
  vKron (vKron e0 e0) e0 - vKron (vKron e1 e1) e1

/-- The Mermin operator `M = XYY + YXY + YYX − XXX`. -/
noncomputable def merminOp : Op3 := XYY + YXY + YYX - XXX

/-- `XYY` fixes the GHZ state (eigenvalue `+1`). -/
theorem XYY_mulVec_ghz : XYY *ᵥ ghzState = ghzState := by
  simp only [ghzState, XYY, Matrix.mulVec_sub, kron_mulVec_vKron,
    σX_mulVec_e0, σX_mulVec_e1, σY_mulVec_e0, σY_mulVec_e1,
    smul_vKron_left, smul_vKron_right, smul_smul, neg_mul_neg, Complex.I_mul_I]
  module

/-- `YXY` fixes the GHZ state (eigenvalue `+1`). -/
theorem YXY_mulVec_ghz : YXY *ᵥ ghzState = ghzState := by
  simp only [ghzState, YXY, Matrix.mulVec_sub, kron_mulVec_vKron,
    σX_mulVec_e0, σX_mulVec_e1, σY_mulVec_e0, σY_mulVec_e1,
    smul_vKron_left, smul_vKron_right, smul_smul, neg_mul_neg, Complex.I_mul_I]
  module

/-- `YYX` fixes the GHZ state (eigenvalue `+1`). -/
theorem YYX_mulVec_ghz : YYX *ᵥ ghzState = ghzState := by
  simp only [ghzState, YYX, Matrix.mulVec_sub, kron_mulVec_vKron,
    σX_mulVec_e0, σX_mulVec_e1, σY_mulVec_e0, σY_mulVec_e1,
    smul_vKron_left, smul_vKron_right, smul_smul, neg_mul_neg, Complex.I_mul_I]
  module

/-- `XXX` flips the GHZ state (eigenvalue `−1`): it swaps `|000⟩ ↔ |111⟩`. -/
theorem XXX_mulVec_ghz : XXX *ᵥ ghzState = -ghzState := by
  simp only [ghzState, XXX, Matrix.mulVec_sub, kron_mulVec_vKron,
    σX_mulVec_e0, σX_mulVec_e1]
  module

/-- **The GHZ state value.** The Mermin operator `M = XYY + YXY + YYX − XXX`
satisfies `M |GHZ⟩ = 4 |GHZ⟩` on `|GHZ⟩ = |000⟩ − |111⟩`: the three correlation
observables each fix it (eigenvalue `+1`) and `XXX` flips it (eigenvalue `−1`), so
`M` attains the quantum value `4` — versus the local-realistic bound `2`. This is
the quantitative companion to `mermin_all_versus_nothing`. -/
theorem mermin_ghz_value : merminOp *ᵥ ghzState = (4 : ℂ) • ghzState := by
  simp only [merminOp, Matrix.add_mulVec, Matrix.sub_mulVec,
    XYY_mulVec_ghz, YXY_mulVec_ghz, YYX_mulVec_ghz, XXX_mulVec_ghz]
  module

/-! ## The two-qubit Bell singlet (companion to the GHZ state)

The same `vKron` / `kron_mulVec_vKron` machinery built for the three-qubit GHZ
state derives the two-qubit Bell singlet's perfect anticorrelation. `|ψ⁻⟩` is an
eigenstate of `σZ ⊗ σZ` with eigenvalue `−1`, so the joint `Z`-measurement
expectation `⟨ψ⁻| σZ⊗σZ |ψ⁻⟩` is exactly `−1` — perfect anticorrelation, the
`θ = 0` value of `BellTheorem.quantumCorrelation_singlet`. -/

/-- The (unnormalized) two-qubit Bell singlet `|01⟩ − |10⟩` on `Fin 2 × Fin 2`.
The eigenvalue is scale-invariant, so the `1/√2` normalization is omitted. -/
def singletState : (Fin 2 × Fin 2) → ℂ := vKron e0 e1 - vKron e1 e0

/-- **The singlet is a `σZ ⊗ σZ` eigenstate with eigenvalue `−1`.** Since `σZ`
flips the sign on `|1⟩` only, `σZ⊗σZ` acts on `|01⟩` and `|10⟩` each by a single
`−1`, so it fixes `|ψ⁻⟩ = |01⟩ − |10⟩` up to the overall sign `−1`. The joint
`Z`-correlation `⟨σZ⊗σZ⟩ = −1` is read off this eigenvalue (perfect
anticorrelation), the operator-level companion to `quantumCorrelation_singlet`. -/
theorem ZZ_mulVec_singlet : (σZ ⊗ₖ σZ) *ᵥ singletState = (-1 : ℂ) • singletState := by
  simp only [singletState, Matrix.mulVec_sub, kron_mulVec_vKron,
    σZ_mulVec_e0, σZ_mulVec_e1, smul_vKron_left, smul_vKron_right, smul_smul]
  module

/-! ## The Bell basis + superdense-coding corrections

Superdense coding (Bennett–Wiesner 1992) sends two classical bits with one
qubit: Alice applies one of four local Pauli corrections to her half of the
shared pair `|Φ⁺⟩ = |00⟩ + |11⟩`, rotating it to one of the four mutually
orthogonal Bell states; Bob's Bell-state measurement then resolves
`log₂ 4 = 2` bits. The four corrections and the Bell-basis orthogonality are
computed here on concrete vectors, reusing the same `vKron` /
`kron_mulVec_vKron` machinery. `|Ψ⁻⟩` is `singletState` above. -/

/-- Bell state `|Φ⁺⟩ = |00⟩ + |11⟩` (unnormalized). -/
def bellPhiPlus : (Fin 2 × Fin 2) → ℂ := vKron e0 e0 + vKron e1 e1
/-- Bell state `|Ψ⁺⟩ = |01⟩ + |10⟩` (unnormalized). -/
def bellPsiPlus : (Fin 2 × Fin 2) → ℂ := vKron e0 e1 + vKron e1 e0
/-- Bell state `|Φ⁻⟩ = |00⟩ − |11⟩` (unnormalized). -/
def bellPhiMinus : (Fin 2 × Fin 2) → ℂ := vKron e0 e0 - vKron e1 e1

/-- Identity correction fixes `|Φ⁺⟩` (Alice's message `00`). -/
theorem sdc_correction_I :
    ((1 : Matrix (Fin 2) (Fin 2) ℂ) ⊗ₖ (1 : Matrix (Fin 2) (Fin 2) ℂ)) *ᵥ bellPhiPlus
      = bellPhiPlus := by
  simp only [bellPhiPlus, Matrix.mulVec_add, kron_mulVec_vKron, Matrix.one_mulVec]

/-- `σX` correction rotates `|Φ⁺⟩ → |Ψ⁺⟩` (Alice's message `01`). -/
theorem sdc_correction_X :
    (σX ⊗ₖ (1 : Matrix (Fin 2) (Fin 2) ℂ)) *ᵥ bellPhiPlus = bellPsiPlus := by
  simp only [bellPhiPlus, bellPsiPlus, Matrix.mulVec_add, kron_mulVec_vKron,
    σX_mulVec_e0, σX_mulVec_e1, Matrix.one_mulVec]
  module

/-- `σZ` correction rotates `|Φ⁺⟩ → |Φ⁻⟩` (Alice's message `10`). -/
theorem sdc_correction_Z :
    (σZ ⊗ₖ (1 : Matrix (Fin 2) (Fin 2) ℂ)) *ᵥ bellPhiPlus = bellPhiMinus := by
  simp only [bellPhiPlus, bellPhiMinus, Matrix.mulVec_add, kron_mulVec_vKron,
    σZ_mulVec_e0, σZ_mulVec_e1, Matrix.one_mulVec, smul_vKron_left]
  module

/-- `σY` correction rotates `|Φ⁺⟩ → −i|Ψ⁻⟩` (Alice's message `11`; the `−i` is a
global phase, irrelevant to distinguishability). -/
theorem sdc_correction_Y :
    (σY ⊗ₖ (1 : Matrix (Fin 2) (Fin 2) ℂ)) *ᵥ bellPhiPlus
      = (-Complex.I) • singletState := by
  simp only [bellPhiPlus, singletState, Matrix.mulVec_add, kron_mulVec_vKron,
    σY_mulVec_e0, σY_mulVec_e1, Matrix.one_mulVec, smul_vKron_left, smul_sub]
  module

/-- **The four Bell states are pairwise orthogonal** under the Hermitian inner
product `⟨u,v⟩ = (star u) ⬝ᵥ v`. Hence Bob's Bell-state measurement distinguishes
all four messages perfectly, giving `log₂ 4 = 2` bits — the operator basis for
the superdense-coding quantum maximum. -/
theorem bell_basis_pairwise_orthogonal :
    (star bellPhiPlus) ⬝ᵥ bellPsiPlus = 0 ∧
    (star bellPhiPlus) ⬝ᵥ bellPhiMinus = 0 ∧
    (star bellPhiPlus) ⬝ᵥ singletState = 0 ∧
    (star bellPsiPlus) ⬝ᵥ bellPhiMinus = 0 ∧
    (star bellPsiPlus) ⬝ᵥ singletState = 0 ∧
    (star bellPhiMinus) ⬝ᵥ singletState = 0 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    simp [bellPhiPlus, bellPsiPlus, bellPhiMinus, singletState, vKron, e0, e1,
      dotProduct, Fintype.sum_prod_type, Fin.sum_univ_two]

assert_no_sorry mermin_all_versus_nothing
assert_no_sorry mermin_product_eq_neg_one
assert_no_sorry kron_mulVec_vKron
assert_no_sorry mermin_ghz_value
assert_no_sorry ZZ_mulVec_singlet
assert_no_sorry sdc_correction_I
assert_no_sorry sdc_correction_X
assert_no_sorry sdc_correction_Z
assert_no_sorry sdc_correction_Y
assert_no_sorry bell_basis_pairwise_orthogonal

end PhysProof.Quantum.MerminGHZ
