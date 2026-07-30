/- @dashboard
id: pauli_algebra
label: Pauli Matrix Algebra
domain: quantum_info
phase: 10
difficulty: medium
blockedBy:
blocks: mermin_ghz_operator, tsirelson_operator_bound
desc: The single-qubit Pauli matrices σx, σy, σz as concrete 2x2 complex matrices, with their full algebra proved in-house — involutions σi*σi=1, the cyclic products σxσy=iσz, the commutators [σx,σy]=2iσz, anticommutation, Hermiticity, and tracelessness.
relevance: The Pauli matrices generate the single-qubit observable algebra su(2)/SU(2) and are the building blocks of every two-level quantum system. This module supplies the concrete, computational σx/σy/σz that the Bell/CHSH (Tsirelson) and Mermin/GHZ validation nodes assert constants about — the path that turns "the quantum bound is 2√2 / the Mermin value is 4" from a hardcoded literal into something derivable from matrix algebra. A witness-depth foundation brick (docs/WITNESS-DEPTH.md) for the quantum-information validation cluster, and the concrete substrate for instantiating the abstract C*-algebra Tsirelson ceiling in TsirelsonBound.lean.
ref: Pauli, Z. Phys. 43, 601 (1927); Sakurai & Napolitano, Modern Quantum Mechanics, Ch. 3
url: https://en.wikipedia.org/wiki/Pauli_matrices
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Every question you can put to a single quantum bit is built from just three basic 'measuring dials', the **Pauli matrices** — drawn here as three dials at the corners of a triangle. This file writes those three little 2x2 grids of numbers down concretely and proves their complete multiplication table by hand: each dial undoes itself when applied twice, and following the green cycle, any two dials in sequence produce the third — with a quarter-turn twist (the amber arrow, standing in for the factor i). No two of them quite commute. These checked rules are the Lego bricks that the Bell/CHSH and Mermin/GHZ quantum-bound results are later snapped together from.
confidence: 76
breaks: 'Measuring dials' plus a cyclic triangle lose non-commutativity and the SU(2) double-cover of rotations; the amber quarter-turn only loosely encodes the factor i, and the involutions, Hermiticity and tracelessness are not depicted.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="15" r="7" stroke="var(--green)"/>
  <line x1="40" y1="15" x2="44" y2="10" stroke="var(--text2)"/>
  <circle cx="63" cy="59" r="7" stroke="var(--green)"/>
  <line x1="63" y1="59" x2="67" y2="54" stroke="var(--text2)"/>
  <circle cx="17" cy="59" r="7" stroke="var(--green)"/>
  <line x1="17" y1="59" x2="21" y2="54" stroke="var(--text2)"/>
  <path d="M48 20 Q63 30 62 51" stroke="var(--green)" stroke-width="2"/>
  <polyline points="59 47 62 52 65 47" stroke="var(--green)" stroke-width="2"/>
  <path d="M57 64 Q40 73 23 64" stroke="var(--green)" stroke-width="2"/>
  <polyline points="27 60 22 64 27 68" stroke="var(--green)" stroke-width="2"/>
  <path d="M18 51 Q17 30 32 20" stroke="var(--green)" stroke-width="2"/>
  <polyline points="28 21 33 19 33 25" stroke="var(--green)" stroke-width="2"/>
  <path d="M36 45 A7 7 0 0 1 43 38" stroke="var(--amber)"/>
  <polyline points="40 37 43 38 44 41" stroke="var(--amber)"/>
</svg>
-/
/-
# The Pauli matrix algebra

The three Pauli matrices are the concrete `2 × 2` complex matrices

    σx = [[0, 1], [1, 0]]    σy = [[0, -i], [i, 0]]    σz = [[1, 0], [0, -1]]

together with the identity `σ0 = 1`. They are the generators of the
single-qubit observable algebra: every `2 × 2` Hermitian matrix (every
single-qubit observable) is a real-linear combination `a·σ0 + b·σx + c·σy +
d·σz`, and the unitary group they generate is `SU(2)`, the double cover of
the rotation group `SO(3)`.

This file builds them as honest, computable `Matrix (Fin 2) (Fin 2) ℂ`
literals and proves the defining algebraic relations from Mathlib's matrix
multiplication — no axioms, no `sorry`:

* **Involutions.** `σx*σx = σy*σy = σz*σz = 1`. Physically: measuring the
  same spin component twice is the identity; the eigenvalues are `±1`.
* **Cyclic products.** `σx*σy = i·σz`, `σy*σz = i·σx`, `σz*σx = i·σy`. This
  is the structure constant `ε_{ijk}` of the rotation algebra made concrete.
* **Commutators.** `[σx, σy] = 2i·σz` and cyclically — the `su(2)` Lie
  bracket, the source of the angular-momentum commutation relations.
* **Anticommutators.** `{σx, σy} = 0` and cyclically; with the involutions
  this is the full Clifford relation `{σi, σj} = 2δij·1`.
* **Hermiticity & tracelessness.** Each `σi` is Hermitian (a genuine
  observable) with `trace = 0` (eigenvalues `+1` and `-1` in balance).

## Why this is a validation brick

The Bell/CHSH cluster (`TsirelsonBound.lean`, `BellTest.lean`) and the
Mermin/GHZ cluster (`MerminGHZTest.lean`) currently assert their quantum
ceilings (`2√2`, `4`) as hardcoded `Measurement` literals. The Pauli
algebra here is the concrete substrate from which those numbers are
*computed*: the CHSH operator and the Mermin operator are explicit
polynomials in tensor products of these `σi`, and the abstract C*-algebra
ceiling `PhysProof.Tsirelson.chsh_tsirelson_ceiling` is waiting to be
instantiated at `Matrix (Fin 4) (Fin 4) ℂ` with Pauli-built observables.

(An unrelated `pauliMatrix` family lives in
`PhysProof/Physics/QFT/Axioms/PoincareGroup.lean` as a `Fin 4 → Matrix …`
bundle used for the `SL(2,ℂ) ↔ Minkowski` isomorphism. We deliberately do
not import the QFT-axioms layer into the more foundational `Quantum/`
directory; these named involutions are the quantum-information-facing copy.)
-/

import Mathlib.LinearAlgebra.Matrix.Hermitian
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Matrix.ConjTranspose
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Data.Complex.Basic
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false
-- The @dashboard YAML block carries long prose/DOI lines by design.
set_option linter.style.longLine false

namespace PhysProof.Quantum.Pauli

open Matrix

/-- The `2 × 2` identity matrix, written `σ0` in the Pauli basis. -/
def σI : Matrix (Fin 2) (Fin 2) ℂ := !![1, 0; 0, 1]

/-- Pauli `X` (σ₁): the bit-flip / quantum NOT. -/
def σX : Matrix (Fin 2) (Fin 2) ℂ := !![0, 1; 1, 0]

/-- Pauli `Y` (σ₂). -/
def σY : Matrix (Fin 2) (Fin 2) ℂ := !![0, -Complex.I; Complex.I, 0]

/-- Pauli `Z` (σ₃): the phase-flip; diagonal in the computational basis. -/
def σZ : Matrix (Fin 2) (Fin 2) ℂ := !![1, 0; 0, -1]

/-- `σ0 = 1`: the named identity coincides with the matrix identity. -/
theorem σI_eq_one : σI = 1 := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [σI]

-- ─────────────────────────────────────────────────────────────────
-- Involutions: σi² = 1. Eigenvalues are ±1.
-- ─────────────────────────────────────────────────────────────────

/-- `σx² = 1`: the bit-flip is its own inverse; eigenvalues `±1`. -/
theorem σX_mul_σX : σX * σX = 1 := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [σX]

/-- `σy² = 1`. -/
theorem σY_mul_σY : σY * σY = 1 := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [σY, Complex.I_mul_I]

/-- `σz² = 1`: the phase-flip is its own inverse; eigenvalues `±1`. -/
theorem σZ_mul_σZ : σZ * σZ = 1 := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [σZ]

-- ─────────────────────────────────────────────────────────────────
-- Cyclic products: σi σj = i σk for (i,j,k) a cyclic rotation of (x,y,z).
-- ─────────────────────────────────────────────────────────────────

/-- `σx σy = i σz`. -/
theorem σX_mul_σY : σX * σY = Complex.I • σZ := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [σX, σY, σZ]

/-- `σy σz = i σx`. -/
theorem σY_mul_σZ : σY * σZ = Complex.I • σX := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [σX, σY, σZ]

/-- `σz σx = i σy`. -/
theorem σZ_mul_σX : σZ * σX = Complex.I • σY := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [σX, σY, σZ]

/-- `σy σx = -i σz` (the reversed product; antisymmetry of the cyclic law). -/
theorem σY_mul_σX : σY * σX = (-Complex.I) • σZ := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [σX, σY, σZ]

/-- `σz σy = -i σx` (the reversed product on the y/z pair). -/
theorem σZ_mul_σY : σZ * σY = (-Complex.I) • σX := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [σX, σY, σZ]

-- ─────────────────────────────────────────────────────────────────
-- Commutators: [σi, σj] = 2 i σk. The su(2) Lie bracket.
-- ─────────────────────────────────────────────────────────────────

/-- `[σx, σy] = σx σy − σy σx = 2 i σz`: the angular-momentum commutation
    relation in concrete form (with `S = σ/2`, this is `[Sx, Sy] = i Sz`). -/
theorem σX_σY_commutator : σX * σY - σY * σX = (2 * Complex.I) • σZ := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [σX, σY, σZ] <;> ring

/-- `[σy, σz] = σy σz − σz σy = 2 i σx`: the cyclic companion of the angular-
    momentum commutator (`[Sy, Sz] = i Sx`). -/
theorem σY_σZ_commutator : σY * σZ - σZ * σY = (2 * Complex.I) • σX := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [σX, σY, σZ] <;> ring

/-- `[σz, σx] = σz σx − σx σz = 2 i σy`: the third cyclic commutator, completing
    the su(2) structure constants `[σi, σj] = 2 i εijk σk`. -/
theorem σZ_σX_commutator : σZ * σX - σX * σZ = (2 * Complex.I) • σY := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [σX, σY, σZ] <;> ring_nf <;> simp [Complex.I_sq]

-- ─────────────────────────────────────────────────────────────────
-- Anticommutators: {σi, σj} = 0 for i ≠ j. With σi² = 1 this is the
-- full Clifford relation {σi, σj} = 2 δij · 1.
-- ─────────────────────────────────────────────────────────────────

/-- `{σx, σy} = σx σy + σy σx = 0`. -/
theorem σX_σY_anticommutator : σX * σY + σY * σX = 0 := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [σX, σY]

/-- `{σy, σz} = 0`. -/
theorem σY_σZ_anticommutator : σY * σZ + σZ * σY = 0 := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [σY, σZ]

/-- `{σz, σx} = 0`. -/
theorem σZ_σX_anticommutator : σZ * σX + σX * σZ = 0 := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [σZ, σX]

-- ─────────────────────────────────────────────────────────────────
-- Hermiticity: each σi is a genuine observable (σiᴴ = σi).
-- ─────────────────────────────────────────────────────────────────

/-- `σx` is Hermitian. -/
theorem σX_isHermitian : σX.IsHermitian := by
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [σX, Matrix.conjTranspose_apply]

/-- `σy` is Hermitian: the off-diagonal `∓i` entries are exchanged by
    complex conjugation (`conj(i) = -i`), so `σyᴴ = σy`. -/
theorem σY_isHermitian : σY.IsHermitian := by
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [σY, Matrix.conjTranspose_apply, Complex.conj_I]

/-- `σz` is Hermitian. -/
theorem σZ_isHermitian : σZ.IsHermitian := by
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [σZ, Matrix.conjTranspose_apply]

-- ─────────────────────────────────────────────────────────────────
-- Tracelessness: trace σi = 0 (eigenvalues +1 and -1 balance), trace 1 = 2.
-- ─────────────────────────────────────────────────────────────────

/-- `tr σx = 0`. -/
theorem trace_σX : Matrix.trace σX = 0 := by
  simp [Matrix.trace_fin_two, σX]

/-- `tr σy = 0`. -/
theorem trace_σY : Matrix.trace σY = 0 := by
  simp [Matrix.trace_fin_two, σY]

/-- `tr σz = 0`: the eigenvalues `+1` and `-1` sum to zero. -/
theorem trace_σZ : Matrix.trace σZ = 0 := by
  simp [Matrix.trace_fin_two, σZ]

/-- `tr 1 = 2`: a single qubit is a two-dimensional system. -/
theorem trace_σI : Matrix.trace σI = 2 := by
  rw [σI_eq_one, Matrix.trace_one, Fintype.card_fin]; norm_num

-- ─────────────────────────────────────────────────────────────────
-- The Casimir invariant: σx² + σy² + σz² = 3·1. With the spin operators
-- S = σ/2 this reads S² = (3/4)·1 = s(s+1)·1 for s = 1/2 — the total-spin
-- quantum number of a single qubit, derived from the involution law.
-- ─────────────────────────────────────────────────────────────────

/-- **Spin-½ Casimir.** `σx² + σy² + σz² = 3·1`. Dividing by 4 (the `S = σ/2`
    normalization) gives `S² = (3/4)·1`, i.e. the eigenvalue `s(s+1) = 3/4`
    of the total-spin operator for `s = 1/2`. This is a *derived* invariant:
    it follows entirely from the three involution laws `σi² = 1`. -/
theorem casimir_spin_half :
    σX * σX + σY * σY + σZ * σZ = (3 : ℂ) • (1 : Matrix (Fin 2) (Fin 2) ℂ) := by
  rw [σX_mul_σX, σY_mul_σY, σZ_mul_σZ]
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [Matrix.smul_apply, Matrix.add_apply] <;> norm_num

-- ─────────────────────────────────────────────────────────────────
-- Smoke tests (CLAUDE.md principle 6) and axiom audit.
-- ─────────────────────────────────────────────────────────────────

-- The cyclic law reproduces the structure constant: σz appears with
-- coefficient +i in σx σy, and -i in the reversed product σy σx.
example : σX * σY + σY * σX = 0 := σX_σY_anticommutator
example : σX * σY - σY * σX = (2 * Complex.I) • σZ := σX_σY_commutator

-- The Clifford relation {σx, σx} = 2·1 follows from the involution.
example : σX * σX + σX * σX = (2 : ℂ) • (1 : Matrix (Fin 2) (Fin 2) ℂ) := by
  rw [σX_mul_σX]; ext i j; fin_cases i <;> fin_cases j <;>
    simp [Matrix.smul_apply, Matrix.add_apply] <;> norm_num

#check @σX_mul_σX
#check @σX_mul_σY
#check @σX_σY_commutator
#check @σX_isHermitian
#check @trace_σZ

-- Axiom audit: the Pauli algebra depends only on the standard logical
-- axioms (`propext`, `Classical.choice`, `Quot.sound`).
#print axioms σX_mul_σY
#print axioms σX_σY_commutator
#print axioms σY_isHermitian

end PhysProof.Quantum.Pauli

-- Sorry/axiom regression guards: the single-qubit Pauli algebra is fully closed.
assert_no_sorry PhysProof.Quantum.Pauli.σX_mul_σX
assert_no_sorry PhysProof.Quantum.Pauli.σX_mul_σY
assert_no_sorry PhysProof.Quantum.Pauli.σX_σY_commutator
assert_no_sorry PhysProof.Quantum.Pauli.σX_σY_anticommutator
assert_no_sorry PhysProof.Quantum.Pauli.σY_isHermitian
assert_no_sorry PhysProof.Quantum.Pauli.trace_σZ
assert_no_sorry PhysProof.Quantum.Pauli.casimir_spin_half
