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

/- PLAIN
Imagine three sealed boxes, each with a dial that can read +1 or −1, and a fixed recipe that multiplies the three readings and checks them against a fourth box. If every box had secretly decided its answers in advance, the arithmetic would always settle on the **plus** sign. This file proves, written as matrices (the **Mermin-GHZ identity**), that the quantum rule lands on exactly the opposite — **minus** — sign, and that the gap between the everyday 'pre-decided' ceiling and the quantum maximum is precisely a factor of two.
confidence: 74
breaks: The dial picture cannot show why the quantum observables have no joint hidden values (their noncommutativity), nor that 4 is the exact operator-norm maximum over all states, not only the GHZ one.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="7" width="15" height="13" stroke="var(--text2)"/>
  <rect x="33" y="7" width="15" height="13" stroke="var(--text2)"/>
  <rect x="60" y="7" width="15" height="13" stroke="var(--text2)"/>
  <line x1="13.5" y1="17" x2="16.5" y2="10" stroke="var(--text2)"/>
  <line x1="40.5" y1="17" x2="37.5" y2="10" stroke="var(--text2)"/>
  <line x1="67.5" y1="17" x2="70.5" y2="10" stroke="var(--text2)"/>
  <line x1="13.5" y1="20" x2="39" y2="37" stroke="var(--text2)"/>
  <line x1="40.5" y1="20" x2="40" y2="37" stroke="var(--text2)"/>
  <line x1="67.5" y1="20" x2="41" y2="37" stroke="var(--text2)"/>
  <circle cx="40" cy="40" r="3.6" stroke="var(--text2)"/>
  <line x1="37.5" y1="42.5" x2="22" y2="54" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="12" y1="62" x2="30" y2="62" stroke="var(--green)" stroke-width="2.8"/>
  <line x1="42.5" y1="42.5" x2="58" y2="54" stroke="var(--red)"/>
  <line x1="52" y1="63" x2="68" y2="63" stroke="var(--red)"/>
  <line x1="60" y1="55" x2="60" y2="71" stroke="var(--red)"/>
</svg>
-/
import PhysProof.Physics.Quantum.Pauli
import PhysProof.Physics.Quantum.TsirelsonBound
import Mathlib.LinearAlgebra.Matrix.Kronecker
import Mathlib.Analysis.CStarAlgebra.Matrix
import Mathlib.Util.AssertNoSorry

open scoped Kronecker Matrix
-- The L2-operator (spectral) norm makes `Op3 = Matrix idx idx ℂ` a genuine
-- C*-algebra (`Matrix.instL2OpNormedRing` + `Matrix.instCStarRing`); it is the
-- only matrix norm under which `‖merminOp‖` means the operator norm, hence the
-- only one for which the quantum Mermin ceiling `‖M‖ ≤ 4` is the physically
-- correct statement. Mirrors `PauliCHSH.lean` (the CHSH sibling).
open scoped Matrix.Norms.L2Operator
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

/-! ## The operator-norm ceiling: `‖M‖ = 4` (the quantum Mermin bound)

`mermin_ghz_value` shows the GHZ state *attains* the value `4`. The
operator-norm ceiling is the complementary, stronger statement that `4` is the
*maximum* the Mermin parameter reaches over **all** states — the three-qubit
analogue of the Tsirelson ceiling `‖C‖ ≤ 2√2` for CHSH. Under the L2-operator
norm, `Op3` is a (nontrivial) C\*-algebra, and:

* **Upper bound** `‖M‖ ≤ 4`: each term `XYY, YXY, YYX, XXX` is a self-adjoint
  involution (`Xᴴ = X`, `X² = 1`), so each has operator norm `≤ 1`
  (`Tsirelson.norm_selfAdjoint_involution_le_one`); the triangle inequality then
  bounds `M = XYY + YXY + YYX − XXX` by `1 + 1 + 1 + 1 = 4`.
* **Lower bound** `4 ≤ ‖M‖` (saturation): the GHZ state is an eigenvector with
  eigenvalue `4` (`mermin_ghz_value`), and `‖M v‖ ≤ ‖M‖·‖v‖` forces
  `4·‖GHZ‖ ≤ ‖M‖·‖GHZ‖`, i.e. `4 ≤ ‖M‖`.

Together these give `‖M‖ = 4` **exactly** — the same exact-norm result as the
CHSH sibling `PauliCHSH.chsh_pauli_norm` (`‖C‖ = 2√2`, equality since s694 via
the `|Ψ⁺⟩` eigenvector of `C²`; here the GHZ state supplies the maximal
eigenvector for free). This is the kernel-checked operator content
behind the quantum Mermin bound `[0, 4]` that
`Validation/QuantumInfo/MerminGHZTest.lean` validates the Pan et al. (2000)
measurement against. -/

/-- `XYY = σx ⊗ σy ⊗ σy` is Hermitian: the conjugate transpose distributes over
the (left-associated) Kronecker product, and each Pauli factor is Hermitian. -/
theorem XYY_isHermitian : XYY.IsHermitian := by
  change XYYᴴ = XYY
  unfold XYY
  rw [Matrix.conjTranspose_kronecker, Matrix.conjTranspose_kronecker,
      show σXᴴ = σX from σX_isHermitian, show σYᴴ = σY from σY_isHermitian]

/-- `YXY = σy ⊗ σx ⊗ σy` is Hermitian. -/
theorem YXY_isHermitian : YXY.IsHermitian := by
  change YXYᴴ = YXY
  unfold YXY
  rw [Matrix.conjTranspose_kronecker, Matrix.conjTranspose_kronecker,
      show σYᴴ = σY from σY_isHermitian, show σXᴴ = σX from σX_isHermitian]

/-- `YYX = σy ⊗ σy ⊗ σx` is Hermitian. -/
theorem YYX_isHermitian : YYX.IsHermitian := by
  change YYXᴴ = YYX
  unfold YYX
  rw [Matrix.conjTranspose_kronecker, Matrix.conjTranspose_kronecker,
      show σYᴴ = σY from σY_isHermitian, show σXᴴ = σX from σX_isHermitian]

/-- `XXX = σx ⊗ σx ⊗ σx` is Hermitian. -/
theorem XXX_isHermitian : XXX.IsHermitian := by
  change XXXᴴ = XXX
  unfold XXX
  rw [Matrix.conjTranspose_kronecker, Matrix.conjTranspose_kronecker,
      show σXᴴ = σX from σX_isHermitian]

theorem XYY_isSelfAdjoint : IsSelfAdjoint XYY := XYY_isHermitian.isSelfAdjoint
theorem YXY_isSelfAdjoint : IsSelfAdjoint YXY := YXY_isHermitian.isSelfAdjoint
theorem YYX_isSelfAdjoint : IsSelfAdjoint YYX := YYX_isHermitian.isSelfAdjoint
theorem XXX_isSelfAdjoint : IsSelfAdjoint XXX := XXX_isHermitian.isSelfAdjoint

/-- **The Mermin operator-norm ceiling** `‖M‖ ≤ 4`. Each of the four observables
`XYY, YXY, YYX, XXX` is a self-adjoint involution, hence has operator norm `≤ 1`
(`Tsirelson.norm_selfAdjoint_involution_le_one`); the triangle inequality bounds
the Mermin operator `M = XYY + YXY + YYX − XXX` by `4`. The `4` interval endpoint
in `MerminGHZTest.lean` is therefore the kernel-checked operator-norm ceiling, not
a hand-typed bound. -/
theorem norm_merminOp_le_four : ‖merminOp‖ ≤ 4 := by
  have hXYY : ‖XYY‖ ≤ 1 :=
    PhysProof.Tsirelson.norm_selfAdjoint_involution_le_one XYY XYY_isSelfAdjoint XYY_sq
  have hYXY : ‖YXY‖ ≤ 1 :=
    PhysProof.Tsirelson.norm_selfAdjoint_involution_le_one YXY YXY_isSelfAdjoint YXY_sq
  have hYYX : ‖YYX‖ ≤ 1 :=
    PhysProof.Tsirelson.norm_selfAdjoint_involution_le_one YYX YYX_isSelfAdjoint YYX_sq
  have hXXX : ‖XXX‖ ≤ 1 :=
    PhysProof.Tsirelson.norm_selfAdjoint_involution_le_one XXX XXX_isSelfAdjoint XXX_sq
  have htri : ‖merminOp‖ ≤ ‖XYY‖ + ‖YXY‖ + ‖YYX‖ + ‖XXX‖ := by
    unfold merminOp
    have h1 : ‖XYY + YXY + YYX - XXX‖ ≤ ‖XYY + YXY + YYX‖ + ‖XXX‖ := norm_sub_le _ _
    have h2 : ‖XYY + YXY + YYX‖ ≤ ‖XYY + YXY‖ + ‖YYX‖ := norm_add_le _ _
    have h3 : ‖XYY + YXY‖ ≤ ‖XYY‖ + ‖YXY‖ := norm_add_le _ _
    linarith
  linarith

/-- **Saturation of the Mermin ceiling** `4 ≤ ‖M‖`. The GHZ state `|000⟩ − |111⟩`
is a nonzero eigenvector of `M` with eigenvalue `4` (`mermin_ghz_value`); applying
`‖M v‖ ≤ ‖M‖·‖v‖` (the L2-operator-norm bound `Matrix.l2_opNorm_mulVec`) at the GHZ
state and cancelling `‖GHZ‖ > 0` gives the matching lower bound. The CHSH sibling gained the analogous
piece in s694 (`chsh_pauli_saturation`, via the `|Ψ⁺⟩` eigenvector of `C²`);
here the GHZ state supplies it directly. -/
theorem four_le_norm_merminOp : (4 : ℝ) ≤ ‖merminOp‖ := by
  have hne : ghzState ≠ 0 := by
    intro h
    have hc := congrFun h ((0, 0), 0)
    simp [ghzState, vKron, e0, e1] at hc
  have hvpos :
      0 < ‖(WithLp.toLp 2 ghzState : EuclideanSpace ℂ ((Fin 2 × Fin 2) × Fin 2))‖ := by
    rw [norm_pos_iff]
    simpa [WithLp.toLp_eq_zero] using hne
  -- `‖M v‖ ≤ ‖M‖·‖v‖` at the GHZ vector `v = toLp 2 |GHZ⟩`; the L2-op-norm lemma
  -- wraps its LHS in `(EuclideanSpace.equiv _ ℂ).symm` (= `WithLp.toLp 2`, rfl).
  have key := merminOp.l2_opNorm_mulVec (WithLp.toLp 2 ghzState)
  simp only [mermin_ghz_value, map_smul, norm_smul, Complex.norm_ofNat,
    PiLp.coe_symm_continuousLinearEquiv] at key
  -- key : 4 * ‖toLp 2 |GHZ⟩‖ ≤ ‖merminOp‖ * ‖toLp 2 |GHZ⟩‖
  exact le_of_mul_le_mul_right key hvpos

/-- **The exact quantum Mermin value** `‖M‖ = 4`. Combining the ceiling
`norm_merminOp_le_four` with its saturation `four_le_norm_merminOp`: the operator
norm of the Mermin operator is *exactly* `4`. Equivalently, the GHZ state is a
norm-attaining (maximal) eigenvector, so the quantum maximum of the Mermin
parameter is `4` and is reached. The exact-norm companion of the CHSH
result `chsh_pauli_norm` (`‖C‖ = 2√2`, s694). -/
theorem norm_merminOp_eq_four : ‖merminOp‖ = 4 :=
  le_antisymm norm_merminOp_le_four four_le_norm_merminOp

/-! ## The classical local-hidden-variable ceiling: `M ≤ 2`

The quantum side is done (`‖M‖ = 4`). The *classical* Mermin bound is the
complementary fact that no local-hidden-variable (local-realistic) theory can
exceed `2`. In a deterministic local model, party `i` predetermines outcomes
`xᵢ, yᵢ ∈ {±1}` for its X and Y measurements, independent of the others'
settings; the Mermin combination is then

  `M = x₁y₂y₃ + y₁x₂y₃ + y₁y₂x₃ − x₁x₂x₃`.

This is the deterministic-LHV pointwise quantity — the integrand of the averaged
Mermin correlation, exactly analogous to `BellTheorem.chsh_pointwise` for CHSH.
The GHZ "all-versus-nothing" punchline is sharper than an inequality: for *every*
±1 assignment `M` is **exactly `±2`** (the four product terms multiply to `+1`,
forcing an even number of `−1`s, so `M ∈ {−2, 2}`). Hence `|M| ≤ 2`, with `2`
attained — versus the quantum value `4`, a factor-2 gap that no local theory can
close. (The general bounded-outcome `|·| ≤ 1` model gives the same ceiling by
multilinearity; the deterministic ±1 case here is the standard, sufficient
formulation — Fine's theorem — and is what `MerminGHZTest`'s ceiling `2` encodes.) -/

/-- **The Mermin local-hidden-variable ceiling** `M ≤ 2`. For any deterministic
local assignment of ±1 outcomes, the Mermin combination
`x₁y₂y₃ + y₁x₂y₃ + y₁y₂x₃ − x₁x₂x₃` is at most `2` — local realism can never
reach the quantum value `4`. -/
theorem mermin_lhv_le_two
    (x₁ x₂ x₃ y₁ y₂ y₃ : ℝ)
    (hx₁ : x₁ = 1 ∨ x₁ = -1) (hx₂ : x₂ = 1 ∨ x₂ = -1) (hx₃ : x₃ = 1 ∨ x₃ = -1)
    (hy₁ : y₁ = 1 ∨ y₁ = -1) (hy₂ : y₂ = 1 ∨ y₂ = -1) (hy₃ : y₃ = 1 ∨ y₃ = -1) :
    x₁ * y₂ * y₃ + y₁ * x₂ * y₃ + y₁ * y₂ * x₃ - x₁ * x₂ * x₃ ≤ 2 := by
  rcases hx₁ with h | h <;> rcases hx₂ with h' | h' <;> rcases hx₃ with h'' | h'' <;>
    rcases hy₁ with k | k <;> rcases hy₂ with k' | k' <;> rcases hy₃ with k'' | k'' <;>
    subst_vars <;> norm_num

/-- The Mermin combination is also bounded below by `−2`: combined with
`mermin_lhv_le_two`, every local-realistic value satisfies `|M| ≤ 2`. -/
theorem mermin_lhv_neg_two_le
    (x₁ x₂ x₃ y₁ y₂ y₃ : ℝ)
    (hx₁ : x₁ = 1 ∨ x₁ = -1) (hx₂ : x₂ = 1 ∨ x₂ = -1) (hx₃ : x₃ = 1 ∨ x₃ = -1)
    (hy₁ : y₁ = 1 ∨ y₁ = -1) (hy₂ : y₂ = 1 ∨ y₂ = -1) (hy₃ : y₃ = 1 ∨ y₃ = -1) :
    -2 ≤ x₁ * y₂ * y₃ + y₁ * x₂ * y₃ + y₁ * y₂ * x₃ - x₁ * x₂ * x₃ := by
  rcases hx₁ with h | h <;> rcases hx₂ with h' | h' <;> rcases hx₃ with h'' | h'' <;>
    rcases hy₁ with k | k <;> rcases hy₂ with k' | k' <;> rcases hy₃ with k'' | k'' <;>
    subst_vars <;> norm_num

/-- **The Mermin LHV ceiling `2` is sharp** (attained by the all-`+1` assignment):
`2` is exactly the local-realistic maximum, not a loose bound. So the classical
ceiling is `2` and the quantum ceiling is `4` — the factor-2 GHZ gap. -/
theorem mermin_lhv_attains_two :
    ∃ x₁ x₂ x₃ y₁ y₂ y₃ : ℝ,
      (x₁ = 1 ∨ x₁ = -1) ∧ (x₂ = 1 ∨ x₂ = -1) ∧ (x₃ = 1 ∨ x₃ = -1) ∧
      (y₁ = 1 ∨ y₁ = -1) ∧ (y₂ = 1 ∨ y₂ = -1) ∧ (y₃ = 1 ∨ y₃ = -1) ∧
      x₁ * y₂ * y₃ + y₁ * x₂ * y₃ + y₁ * y₂ * x₃ - x₁ * x₂ * x₃ = 2 :=
  ⟨1, 1, 1, 1, 1, 1, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num,
    by norm_num, by norm_num⟩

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
assert_no_sorry XYY_isHermitian
assert_no_sorry XXX_isHermitian
assert_no_sorry norm_merminOp_le_four
assert_no_sorry four_le_norm_merminOp
assert_no_sorry norm_merminOp_eq_four
assert_no_sorry mermin_lhv_le_two
assert_no_sorry mermin_lhv_neg_two_le
assert_no_sorry mermin_lhv_attains_two
assert_no_sorry ZZ_mulVec_singlet
assert_no_sorry sdc_correction_I
assert_no_sorry sdc_correction_X
assert_no_sorry sdc_correction_Z
assert_no_sorry sdc_correction_Y
assert_no_sorry bell_basis_pairwise_orthogonal

end PhysProof.Quantum.MerminGHZ
