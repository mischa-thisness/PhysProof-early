/- @dashboard
id: buzek_hillery_cloner
label: Bužek-Hillery Universal Cloner — 5/6 Achieved
domain: quantum_info
phase: 10
difficulty: medium
blockedBy:
blocks: quantum_cloning_test
desc: The explicit Bužek-Hillery 1→2 universal cloning machine as a concrete three-qubit amplitude table, with both clone reduced density matrices computed by hand-rolled partial trace and proved equal to the shrinking-factor form (2/3)|ψ⟩⟨ψ| + (1/6)·1 — hence clone fidelity exactly 5/6 for EVERY unit input. The achievability half of the optimal-cloning theorem, kernel-checked.
relevance: The no-cloning theorem forbids perfect copying; Bužek-Hillery 1996 constructed the machine that copies as well as quantum mechanics allows — fidelity 5/6, universally. QuantumCloningTest.lean asserts that ceiling as a Measurement literal and prices Werner's (2N+1)/(3N) law; this module supplies the missing witness-depth half — an explicit state whose two clones PROVABLY carry fidelity 5/6 with an arbitrary input, so the "5/6 is achievable" claim is a theorem, not a citation. Optimality (no universal cloner exceeds 5/6, Werner 1998 / Bruß-Ekert-Macchiavello 1998) remains an honestly-open multi-session build; achievability is what this module closes.
ref: Bužek & Hillery, PRA 54, 1844 (1996); Werner, PRA 58, 1827 (1998); Scarani, Iblisdir, Gisin, Acín, Rev. Mod. Phys. 77, 1225 (2005)
url: https://doi.org/10.1103/PhysRevA.54.1844
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
A quantum photocopier can never make a perfect copy of an unknown page — but there is a best possible copier, and this file builds it, gear by gear. Feed it one page (top slot) and it produces two copies plus one internal scratch sheet (the machine's memory). We compute exactly what each copy looks like by summing over everything we can't see (the other copy and the scratch sheet), and prove both copies come out five-sixths faithful — not roughly, not on average over lucky inputs, but exactly 5/6 for EVERY possible page. The green 5/6 line the experiments in the cloning benchmark press against is here shown to be genuinely reachable, by an explicit machine.
confidence: 80
breaks: The photocopier picture suggests the machine reads the page; really it is a fixed linear map applied blindly, and "five-sixths faithful" is an overlap probability, not a fraction of readable text. The proof covers achievability only — that the best copier is no better than 5/6 (optimality) is cited, not proved here.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="26" y="30" width="28" height="20" rx="2" stroke="var(--text2)"/>
  <line x1="40" y1="12" x2="40" y2="30" stroke="var(--amber)"/>
  <polyline points="36 26 40 30 44 26" stroke="var(--amber)"/>
  <rect x="34" y="6" width="12" height="8" rx="1" stroke="var(--amber)"/>
  <line x1="30" y1="50" x2="22" y2="64" stroke="var(--green)"/>
  <line x1="50" y1="50" x2="58" y2="64" stroke="var(--green)"/>
  <rect x="14" y="64" width="14" height="10" rx="1" stroke="var(--green)"/>
  <rect x="52" y="64" width="14" height="10" rx="1" stroke="var(--green)"/>
  <text x="21" y="72" font-size="7" fill="var(--green)" stroke="none" text-anchor="middle">5/6</text>
  <text x="59" y="72" font-size="7" fill="var(--green)" stroke="none" text-anchor="middle">5/6</text>
  <line x1="40" y1="50" x2="40" y2="58" stroke="var(--text2)" stroke-dasharray="2 2"/>
  <rect x="35" y="58" width="10" height="8" rx="1" stroke="var(--text2)" stroke-dasharray="2 2"/>
</svg>
-/
/-
# The Bužek-Hillery universal 1→2 cloner — achievability of 5/6

The no-cloning theorem forbids `F = 1`; Bužek & Hillery (PRA 54, 1844
(1996)) constructed the optimal *approximate* universal cloning machine.
This module formalizes the **achievability half** of the optimal-cloning
theorem: an explicit three-qubit state (two clones + machine ancilla)
whose clone marginals carry fidelity **exactly `5/6`** with an arbitrary
unit input — universally, i.e. independent of the input state.

## Construction

For input `ψ = α|0⟩ + β|1⟩`, the cloner's action (standard form, e.g.
Scarani-Iblisdir-Gisin-Acín RMP 77 (2005) §II; ancilla kets labeled up to
the conventional anti-clone relabeling, which leaves both clone marginals
invariant) is

    |0⟩ ↦ √(2/3)|00⟩|0̃⟩ + √(1/6)(|01⟩ + |10⟩)|1̃⟩
    |1⟩ ↦ √(2/3)|11⟩|1̃⟩ + √(1/6)(|01⟩ + |10⟩)|0̃⟩

We store the output **scaled by `√6`** so every amplitude is an integer
multiple of `α` or `β` (`2α, α, α, 2β, β, β`) — no square roots anywhere;
the `1/6` normalization reappears in the reduced density matrices. The
scaling is disclosed in `bhOutput`'s docstring and factored into every
statement.

## Main results (all axiom-clean, sorry-free)

* `cloneA_eq` / `cloneB_eq` — both clone reduced density matrices (partial
  traces, hand-rolled as explicit `Fin 2` sums) equal the **shrinking-factor
  form** `(2/3)·|ψ⟩⟨ψ| + (1/6)·1` for unit input: the universal cloner
  output with shrinking factor `η = 2/3`.
* `cloneA_fidelity` / `cloneB_fidelity` — `⟨ψ|ρ|ψ⟩ = 5/6` for **every**
  unit input: universality is proved, not sampled. (The underlying
  polynomial identity `⟨ψ|ρ|ψ⟩ = (5/6)‖ψ‖⁴` is `fidelityA_polynomial`.)
* `cloneA_eq_cloneB` — the two clones are literally the same matrix
  (symmetric cloner), with no normalization hypothesis.
* `bhOutput_inner_map` — the defining map preserves inner products up to
  the disclosed factor `6`: `⟨Φ(ψ), Φ(ψ')⟩ = 6⟨ψ, ψ'⟩`. Hence the
  `√6`-normalized map is an isometry `ℂ² → ℂ⁸` and extends to a unitary
  on the three-qubit space (the extension is standard linear algebra,
  not formalized here).
* `cloneA_trace` / `cloneA_isHermitian` — the clone marginal is a genuine
  density matrix: trace `1`, Hermitian. (Positive semidefiniteness is
  displayed by the mixture form `(2/3)|ψ⟩⟨ψ| + (1/6)·1` — both terms are
  PSD — but not separately formalized.)

## Honest scope

**Proved here:** achievability — the explicit cloner attains `F = 5/6`
on both clones for every unit input, with the isometry witness.
**Cited, NOT proved here:** optimality — that no universal 1→2 cloner
exceeds `5/6` (Werner PRA 58 (1998); Bruß-Ekert-Macchiavello PRL 81
(1998)). The symmetric-subspace optimality argument is a genuine
multi-session build; its kinematic substrate (SWAP, the P± projector
algebra, and the two-clone joint state's symmetric-subspace support)
landed in `PhysProof/Physics/Quantum/CloningOptimality.lean` (s709),
and the channel-quantified bound remains open there. Until it lands,
the "ceiling" reading of `5/6` in `QuantumCloningTest.lean` rests on
the citation, while "the ceiling is attained" is kernel-checked. The
fidelity here is the standard single-clone Bloch fidelity
`⟨ψ|ρ_clone|ψ⟩`.

Companion validation wiring: `buzek_hillery_achievability_matches_derived`
in `PhysProof/Validation/QuantumCloningTest.lean`.
-/

import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Matrix.Hermitian
import Mathlib.Data.Complex.Basic
import Mathlib.Tactic.LinearCombination
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false
-- The @dashboard YAML block carries long prose/DOI lines by design.
set_option linter.style.longLine false

namespace PhysProof.Quantum.BuzekHillery

open Matrix

/-- The Bužek-Hillery cloner output for input `ψ = α|0⟩ + β|1⟩`, **scaled
    by `√6`** so all amplitudes are integer multiples of `α`, `β` (the
    normalization `1/6` is restored explicitly in `cloneA`/`cloneB`).
    Index order: `(clone A, clone B, machine)`. Nonzero amplitudes:

        Φ(0,0,0) = 2α   Φ(0,1,1) = α   Φ(1,0,1) = α
        Φ(1,1,1) = 2β   Φ(0,1,0) = β   Φ(1,0,0) = β

    encoding `√6·[α(√(2/3)|00⟩|0̃⟩ + √(1/6)(|01⟩+|10⟩)|1̃⟩)
    + β(√(2/3)|11⟩|1̃⟩ + √(1/6)(|01⟩+|10⟩)|0̃⟩)]`. -/
noncomputable def bhOutput (α β : ℂ) : Fin 2 → Fin 2 → Fin 2 → ℂ :=
  ![![![2 * α, 0], ![β, α]], ![![β, α], ![0, 2 * β]]]

/-- Reduced density matrix of **clone A**: partial trace of
    `|Φ⟩⟨Φ|/6` over clone B and the machine, as an explicit finite sum
    `ρ_A(i,j) = (1/6)·∑_{b,m} Φ(i,b,m)·conj Φ(j,b,m)`. -/
noncomputable def cloneA (α β : ℂ) : Matrix (Fin 2) (Fin 2) ℂ :=
  Matrix.of fun i j => (1 / 6 : ℂ) * ∑ b : Fin 2, ∑ m : Fin 2,
    bhOutput α β i b m * (starRingEnd ℂ) (bhOutput α β j b m)

/-- Reduced density matrix of **clone B**: partial trace over clone A
    and the machine. -/
noncomputable def cloneB (α β : ℂ) : Matrix (Fin 2) (Fin 2) ℂ :=
  Matrix.of fun i j => (1 / 6 : ℂ) * ∑ a : Fin 2, ∑ m : Fin 2,
    bhOutput α β a i m * (starRingEnd ℂ) (bhOutput α β a j m)

/-- The rank-one projector `|ψ⟩⟨ψ|` onto the input `ψ = (α, β)`,
    entrywise `ψ_i · conj ψ_j`. -/
noncomputable def inputProjector (α β : ℂ) : Matrix (Fin 2) (Fin 2) ℂ :=
  Matrix.of fun i j => ![α, β] i * (starRingEnd ℂ) (![α, β] j)

/-! ## Entry sanity probes (Core Principle 6) -/

example (α β : ℂ) : bhOutput α β 0 0 0 = 2 * α := by simp [bhOutput]
example (α β : ℂ) : bhOutput α β 0 1 1 = α := by simp [bhOutput]
example (α β : ℂ) : bhOutput α β 1 1 0 = 0 := by simp [bhOutput]
example (α β : ℂ) : bhOutput α β 1 0 0 = β := by simp [bhOutput]

/-! ## The unit-norm input bridge -/

/-- Unit input in the convenient ℂ-algebraic form: `α·conj α + β·conj β = 1`
    from the real normalization `|α|² + |β|² = 1`. -/
theorem unit_input_bridge {α β : ℂ}
    (h : Complex.normSq α + Complex.normSq β = 1) :
    α * (starRingEnd ℂ) α + β * (starRingEnd ℂ) β = 1 := by
  rw [Complex.mul_conj, Complex.mul_conj]
  exact_mod_cast congrArg Complex.ofReal h

/-! ## The shrinking-factor form of both clone marginals -/

/-- **Clone A is the universal-cloner output** with shrinking factor
    `η = 2/3`: for unit input, `ρ_A = (2/3)·|ψ⟩⟨ψ| + (1/6)·1`.
    The `1/6` on the identity is `(1-η)/2` — the isotropic remainder that
    optimal universal cloning necessarily mixes in. -/
theorem cloneA_eq {α β : ℂ} (h : Complex.normSq α + Complex.normSq β = 1) :
    cloneA α β = (2 / 3 : ℂ) • inputProjector α β + (1 / 6 : ℂ) • 1 := by
  have hS := unit_input_bridge h
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [cloneA, inputProjector, bhOutput, Matrix.one_apply,
      Fin.sum_univ_two, Complex.conj_ofNat] <;>
    first
      | ring1
      | linear_combination (1 / 6 : ℂ) * hS

/-- **Clone B is the same universal-cloner output** — the cloner is
    symmetric. -/
theorem cloneB_eq {α β : ℂ} (h : Complex.normSq α + Complex.normSq β = 1) :
    cloneB α β = (2 / 3 : ℂ) • inputProjector α β + (1 / 6 : ℂ) • 1 := by
  have hS := unit_input_bridge h
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [cloneB, inputProjector, bhOutput, Matrix.one_apply,
      Fin.sum_univ_two, Complex.conj_ofNat] <;>
    first
      | ring1
      | linear_combination (1 / 6 : ℂ) * hS

/-- The two clones are literally the same matrix — entrywise, with no
    normalization hypothesis. The Bužek-Hillery cloner is symmetric. -/
theorem cloneA_eq_cloneB (α β : ℂ) : cloneA α β = cloneB α β := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [cloneA, cloneB, bhOutput, Fin.sum_univ_two, Complex.conj_ofNat] <;>
    ring

/-! ## Fidelity: exactly 5/6, for every input -/

/-- The fidelity quadratic form as a **homogeneous polynomial identity**
    (no normalization hypothesis): `⟨ψ|ρ_A|ψ⟩ = (5/6)·‖ψ‖⁴`, with `‖ψ‖²`
    in the ℂ-algebraic form `α·conj α + β·conj β`. Pure `ring` — the
    algebra of the cloner, prior to any physics normalization. -/
theorem fidelityA_polynomial (α β : ℂ) :
    (∑ i : Fin 2, ∑ j : Fin 2,
      (starRingEnd ℂ) (![α, β] i) * cloneA α β i j * ![α, β] j) =
    (5 / 6 : ℂ) * (α * (starRingEnd ℂ) α + β * (starRingEnd ℂ) β) ^ 2 := by
  simp only [cloneA, Matrix.of_apply, bhOutput, Fin.sum_univ_two,
    Matrix.cons_val_zero, Matrix.cons_val_one, map_mul, map_ofNat, map_zero]
  ring

/-- **Bužek-Hillery achievability, clone A**: the clone fidelity
    `⟨ψ|ρ_A|ψ⟩` equals **exactly `5/6`** for every unit input
    `ψ = α|0⟩ + β|1⟩`. Universality is quantified, not sampled: the
    statement holds for all `(α, β)` on the unit sphere. -/
theorem cloneA_fidelity {α β : ℂ}
    (h : Complex.normSq α + Complex.normSq β = 1) :
    (∑ i : Fin 2, ∑ j : Fin 2,
      (starRingEnd ℂ) (![α, β] i) * cloneA α β i j * ![α, β] j) = 5 / 6 := by
  rw [fidelityA_polynomial, unit_input_bridge h]
  norm_num

/-- **Bužek-Hillery achievability, clone B**: same fidelity `5/6` — the
    cloner is symmetric. -/
theorem cloneB_fidelity {α β : ℂ}
    (h : Complex.normSq α + Complex.normSq β = 1) :
    (∑ i : Fin 2, ∑ j : Fin 2,
      (starRingEnd ℂ) (![α, β] i) * cloneB α β i j * ![α, β] j) = 5 / 6 := by
  rw [← cloneA_eq_cloneB]
  exact cloneA_fidelity h

/-! ## The isometry witness: the cloner is physical -/

/-- **Inner-product preservation** (Mathlib convention: conjugate-linear
    in the first slot): `⟨Φ(ψ), Φ(ψ')⟩ = 6·⟨ψ, ψ'⟩`. The factor `6` is
    exactly the disclosed `√6`-scaling squared, so the normalized map
    `ψ ↦ Φ(ψ)/√6` is an isometry `ℂ² → ℂ⁸` — it therefore extends to a
    unitary on the full three-qubit space (standard linear algebra; the
    extension is not formalized here). This is what makes the cloner a
    *physical* evolution rather than an arbitrary assignment. -/
theorem bhOutput_inner_map (α β α' β' : ℂ) :
    (∑ a : Fin 2, ∑ b : Fin 2, ∑ m : Fin 2,
      (starRingEnd ℂ) (bhOutput α β a b m) * bhOutput α' β' a b m) =
    6 * ((starRingEnd ℂ) α * α' + (starRingEnd ℂ) β * β') := by
  simp only [bhOutput, Fin.sum_univ_two, Matrix.cons_val_zero,
    Matrix.cons_val_one, map_mul, map_ofNat, map_zero]
  ring

/-- Norm of the scaled output on unit input: `‖Φ‖² = 6` (i.e. the
    physical state `Φ/√6` is normalized). -/
theorem bhOutput_norm {α β : ℂ}
    (h : Complex.normSq α + Complex.normSq β = 1) :
    (∑ a : Fin 2, ∑ b : Fin 2, ∑ m : Fin 2,
      (starRingEnd ℂ) (bhOutput α β a b m) * bhOutput α β a b m) = 6 := by
  rw [bhOutput_inner_map]
  linear_combination (6 : ℂ) * unit_input_bridge h

/-! ## Density-matrix sanity: trace and Hermiticity -/

/-- The clone marginal has unit trace for unit input — probability is
    conserved by the partial trace. -/
theorem cloneA_trace {α β : ℂ}
    (h : Complex.normSq α + Complex.normSq β = 1) :
    (cloneA α β).trace = 1 := by
  have hS := unit_input_bridge h
  simp only [Matrix.trace, Matrix.diag, cloneA, Matrix.of_apply, bhOutput,
    Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one,
    map_mul, map_ofNat, map_zero]
  linear_combination hS

/-- The clone marginal is Hermitian — a genuine observable-ready density
    matrix. (Positive semidefiniteness is displayed by the mixture form
    `cloneA_eq`; not separately formalized.) -/
theorem cloneA_isHermitian (α β : ℂ) : (cloneA α β).IsHermitian := by
  rw [Matrix.IsHermitian]
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [Matrix.conjTranspose_apply, cloneA, bhOutput, Fin.sum_univ_two,
      Complex.conj_ofNat, mul_comm] <;>
    ring

/-! ## Type checks -/

#check @bhOutput
#check @cloneA
#check @cloneB
#check @unit_input_bridge
#check @cloneA_eq
#check @cloneB_eq
#check @cloneA_eq_cloneB
#check @fidelityA_polynomial
#check @cloneA_fidelity
#check @cloneB_fidelity
#check @bhOutput_inner_map
#check @bhOutput_norm
#check @cloneA_trace
#check @cloneA_isHermitian

-- Axiom audit: the cloner algebra depends only on the standard logical
-- axioms (`propext`, `Classical.choice`, `Quot.sound`).
#print axioms cloneA_eq
#print axioms cloneA_fidelity
#print axioms bhOutput_inner_map

end PhysProof.Quantum.BuzekHillery

-- Sorry/axiom regression guards: the achievability layer is fully closed.
assert_no_sorry PhysProof.Quantum.BuzekHillery.cloneA_eq
assert_no_sorry PhysProof.Quantum.BuzekHillery.cloneB_eq
assert_no_sorry PhysProof.Quantum.BuzekHillery.cloneA_fidelity
assert_no_sorry PhysProof.Quantum.BuzekHillery.cloneB_fidelity
assert_no_sorry PhysProof.Quantum.BuzekHillery.bhOutput_inner_map
assert_no_sorry PhysProof.Quantum.BuzekHillery.cloneA_trace
assert_no_sorry PhysProof.Quantum.BuzekHillery.cloneA_isHermitian
