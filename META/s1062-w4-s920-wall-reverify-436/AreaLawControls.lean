import PhysProof.Targets.GridAreaLaw
import PhysProof.Targets.GridCheeger
import PhysProof.Targets.GridGapOnlyAreaObstruction
import PhysProof.Targets.GridAGSPLocalHamiltonian
import PhysProof.Physics.Quantum.GridBellGate
import PhysProof.Util.AssertPureKernel

/-!
# s1062: `uniform_area_law_unconditional` is not degenerate in any of the s920 senses

META evidence for the open decisions `s920-statement-finding-walls-open-count` (what the
published "Open: 8" counts) and `s937-area-law-port-route` (whether to port an external proof
of this target). The eighth open sorry, `PhysProof.GridAreaLaw.uniform_area_law_unconditional :
UniformAreaLaw` (`Targets/GridAreaLaw.lean`), postdates s920. This file tests it against the
three ways s920 found the other seven walls degenerate or ill-posed, on the target's own
predicates (`IsGridHamiltonian`, `UniqueGround`, `FullSystemGap`, `vonNeumannEntropy`,
`boundary`), on Lean `v4.36.0-rc2`, against main's build.

| s920 failure mode | test here | result |
|---|---|---|
| hypotheses never satisfiable | product Hamiltonian, all `q ≥ 2`, `L`; `J = Δ = 1` | satisfiable |
| conclusion true without the hypotheses | drop every Hamiltonian hypothesis | false |
| a hypothesis decorative | replace locality by a global norm bound | false |
| existential gamed by a witness | let `C` depend on `L` | true, so all content is uniformity |

Facts used and where they live (all in-tree, all checked here by instantiation):

* non-vacuity (checked at `J = Δ = 1` only): `GridQuantumState.productHamiltonian_isGrid`,
  `_uniqueGround`, `_gap`;
* hypothesis-free conclusion false: `GridAreaLaw.not_uniform_all_state_qudit_linear_entropy_bound`;
* locality-free statement false: `GridAreaLaw.not_uniform_unitGap_linear_entropy_bound`, restated
  below in the target's exact shape as `not_globalNormAreaLaw`;
* `L`-dependent coefficient for every state (Cheeger):
  `GridAreaLaw.vonNeumannEntropy_le_half_mul_log_boundary`, restated below in the target's
  exact shape as `sizeDependentAreaLaw_holds`;
* the constant has a positive floor on the hypothesis set: the Bell grid
  (`GridQuantumState.bellGrid_ground_gap`, `bellGridState_entropy`) forces `C ≥ log 2 / 2` at
  `q = 2`, `J = 2`, `Δ = 1`.

## What this shows and what it does not

It shows that the statement is not provable by any of the three degenerate readings that
settle the five PROVABLE_AS_STATED_DEGENERATE walls (vacuous hypotheses, a conclusion that
holds without them, an existential a fixed witness can game). Choice-dependence, the defect of
the horizontal-lift pair, is not tested here; by reading, `UniformAreaLaw` is a `Prop` over
defined matrices with no value fixed only by a `Classical.choose` specification, and the one
library choice inside it, the enumeration of eigenvalues in `vonNeumannEntropy`, enters
through a sum over all eigenvalues (its order-independence is not kernel-checked here). Its
truth is the two-dimensional gapped area law, uniform in the lattice size at fixed `q`, `J`,
`Δ`: genuine mathematics.

It does not prove or refute `UniformAreaLaw`, and it says nothing about which way a proof
must go beyond the two refuted mutants. The counterexample family behind the global-norm
mutant has `opNorm H ≤ 1`, so it satisfies every norm bound `opNorm H ≤ J'` with `J' ≥ 1`,
including the volume-sized bound a grid Hamiltonian obeys (`opNorm_hamiltonian_le_card`).
Hence no argument that uses only Hermiticity, a unique ground state, the gap and a norm bound
can prove the target: a proof has to use the onsite/edge (local) structure. And a proof has to
use some hypothesis beyond normalisation (the hypothesis-free mutant is false). Whether the
gap hypothesis alone, with locality kept, can be dropped is not tested here (that needs a
gapless local family with growing entropy), and neither is dropping ground-state uniqueness
alone; so these controls do not show that every hypothesis does work.
"Open" here means open in this tree, not open in the literature. A proof is claimed in an
unrefereed manuscript (OpenAI family 265, 2026-09-24), and the META package
`META/claude-uniform-area-law-2026-10-26/` records a kernel-checked derivation of a mirrored
copy of this exact `UniformAreaLaw` from the external TNLean formalisation, in a separate
Lean `v4.35.0-rc3` package; its own report says the TNLean closure did not yet build on this
tree's `v4.36.0-rc2` Mathlib as of 2026-11-06. None of that is re-run here. Whether and how to
land it is the owner's decision `s937-area-law-port-route`.

Two new definitions and two new theorems; everything else is an `example`, a `#check` or a
print. Hypotheses inside the two definitions are the target's own, by design: each definition
is the target with exactly one change.
-/

namespace S1062WallReverify436

open PhysProof PhysProof.GridAreaLaw PhysProof.GridQuantumState

/-- **Mutant 1 of `UniformAreaLaw`: locality replaced by a global norm bound.**
Identical to `UniformAreaLaw` except that the grid-local Hamiltonian `Hamiltonian hv he` with
`IsGridHamiltonian J hv he` (onsite and nearest-neighbour terms, each of norm at most `J`) is
replaced by one Hermitian operator `H` with `opNorm H ≤ J`. Neither hypothesis set contains the
other (a local Hamiltonian's global norm grows with the volume). -/
def GlobalNormAreaLaw : Prop :=
  ∀ q : ℕ, 2 ≤ q → ∀ J Δ : ℝ, 0 < J → 0 < Δ →
    ∃ C : ℝ, 0 < C ∧ ∀ L : ℕ, 2 ≤ L →
      ∀ (H : Operator L q) (Ω : State L q) (E₀ : ℝ),
        H.IsHermitian → opNorm H ≤ J →
        UniqueGround H Ω E₀ →
        FullSystemGap H Ω E₀ Δ →
        ∀ A : Finset (Vertex L), vonNeumannEntropy Ω A ≤ C * boundary A

/-- **Mutant 1 is false.** At `q = 2`, `J = Δ = 1`, `E₀ = 0` it would give a size-uniform
linear entropy bound for ground states of bounded, gapped, non-local Hermitian matrices, which
the in-tree obstruction `not_uniform_unitGap_linear_entropy_bound` refutes (parent Hamiltonians
of volume-law states). So the conclusion of `UniformAreaLaw` does not follow from Hermiticity,
a unique ground state, a gap and a size-independent norm bound: a proof has to use locality. -/
theorem not_globalNormAreaLaw : ¬ GlobalNormAreaLaw := by
  intro h
  obtain ⟨C, -, hC⟩ := h 2 le_rfl 1 1 one_pos one_pos
  exact not_uniform_unitGap_linear_entropy_bound 2 le_rfl
    ⟨C, fun L hL H Ω hH hn hg hgap A => hC L hL H Ω 0 hH hn hg hgap A⟩

/-- **Mutant 2 of `UniformAreaLaw`: the constant may depend on the lattice size.**
Identical to `UniformAreaLaw` except that `∃ C` is moved after `∀ L`. -/
def SizeDependentAreaLaw : Prop :=
  ∀ q : ℕ, 2 ≤ q → ∀ J Δ : ℝ, 0 < J → 0 < Δ → ∀ L : ℕ, 2 ≤ L →
    ∃ C : ℝ, 0 < C ∧
      ∀ (hv : Vertex L → Operator L q) (he : Edge L → Operator L q)
        (Ω : State L q) (E₀ : ℝ),
        IsGridHamiltonian J hv he →
        UniqueGround (Hamiltonian hv he) Ω E₀ →
        FullSystemGap (Hamiltonian hv he) Ω E₀ Δ →
        ∀ A : Finset (Vertex L), vonNeumannEntropy Ω A ≤ C * boundary A

/-- **Mutant 2 is a theorem, and its proof uses only `‖Ω‖ = 1`.** The coefficient
`⌊L/2⌋ log q + 1` comes from the in-tree Cheeger bound, which holds for every normalized grid
state. So the whole content of `UniformAreaLaw` is the uniformity of `C` in `L`; with the
quantifiers swapped the locality, gap and uniqueness hypotheses do no work. -/
theorem sizeDependentAreaLaw_holds : SizeDependentAreaLaw := by
  intro q _ J Δ _ _ L _
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  refine ⟨((L / 2 : ℕ) : ℝ) * Real.log q + 1,
    add_pos_of_nonneg_of_pos (mul_nonneg (Nat.cast_nonneg _) hlog) one_pos, ?_⟩
  intro hv he Ω E₀ _ hground _ A
  have h1 := vonNeumannEntropy_le_half_mul_log_boundary Ω hground.1 A
  have hb : 0 ≤ boundary A := Targets.HolographicEntropyCone.cut_nonneg _ _
  calc vonNeumannEntropy Ω A ≤ ((L / 2 : ℕ) : ℝ) * Real.log q * boundary A := h1
    _ ≤ (((L / 2 : ℕ) : ℝ) * Real.log q + 1) * boundary A := by
      rw [add_mul, one_mul]
      linarith

assert_pure_kernel not_globalNormAreaLaw
assert_pure_kernel sizeDependentAreaLaw_holds

#print axioms not_globalNormAreaLaw
#print axioms sizeDependentAreaLaw_holds

/-! ## The target implies mutant 2 (so mutant 2 really is a weakening) -/

example : UniformAreaLaw → SizeDependentAreaLaw := by
  intro h q hq J Δ hJ hΔ L hL
  obtain ⟨C, hC, hall⟩ := h q hq J Δ hJ hΔ
  exact ⟨C, hC, hall L hL⟩

/-! ## Non-vacuity: at `J = Δ = 1` the hypotheses hold at every lattice size and every `q ≥ 2` -/

example (q : ℕ) (hq : 2 ≤ q) (L : ℕ) :
    ∃ (hv : Vertex L → Operator L q) (he : Edge L → Operator L q) (Ω : State L q),
      IsGridHamiltonian 1 hv he ∧ UniqueGround (Hamiltonian hv he) Ω 0 ∧
        FullSystemGap (Hamiltonian hv he) Ω 0 1 := by
  let c : Configuration L q := fun _ => ⟨0, by omega⟩
  exact ⟨productOnsite c, fun _ => 0, productGround c, productHamiltonian_isGrid c,
    productHamiltonian_uniqueGround c, productHamiltonian_gap c⟩

/-! ## The conclusion without the hypotheses is false (contrast with the degenerate walls) -/

example : ¬ ∀ q : ℕ, 2 ≤ q → ∃ C : ℝ, 0 < C ∧ ∀ L : ℕ, 2 ≤ L → ∀ Ω : State L q,
    ‖Ω‖ = 1 → ∀ A : Finset (Vertex L), vonNeumannEntropy Ω A ≤ C * boundary A := by
  intro h
  obtain ⟨C, -, hC⟩ := h 2 le_rfl
  exact not_uniform_all_state_qudit_linear_entropy_bound 2 le_rfl ⟨C, hC⟩

/-! ## The constant has a positive floor on the hypothesis set (Bell grid, `L = 2`) -/

example (C : ℝ)
    (h : ∀ (hv : Vertex 2 → Operator 2 2) (he : Edge 2 → Operator 2 2) (Ω : State 2 2)
      (E₀ : ℝ), IsGridHamiltonian 2 hv he → UniqueGround (Hamiltonian hv he) Ω E₀ →
      FullSystemGap (Hamiltonian hv he) Ω E₀ 1 →
      ∀ A : Finset (Vertex 2), vonNeumannEntropy Ω A ≤ C * boundary A) :
    Real.log 2 / 2 ≤ C := by
  have hg := bellGrid_ground_gap
  have hA := h bellOnsite bellInteraction bellGridState 0 hg.1 hg.2.1 hg.2.2 {(0, 1)}
  have hb : boundary ({(0, 1)} : Finset (Vertex 2)) = 2 := by
    norm_num [boundary, Targets.HolographicEntropyCone.cut, grid, ForwardAdjacent,
      Fintype.sum_prod_type, Fin.sum_univ_two]
    norm_cast
  rw [bellGridState_entropy, hb] at hA
  linarith

/-! ## The target and the in-tree results this file rests on -/

#check @uniform_area_law_unconditional
#check @not_uniform_unitGap_linear_entropy_bound
#check @not_uniform_all_state_qudit_linear_entropy_bound
#check @vonNeumannEntropy_le_half_mul_log_boundary
#check @grid_hamiltonian_richardson_entropy_le

#print axioms uniform_area_law_unconditional
#print axioms not_uniform_unitGap_linear_entropy_bound
#print axioms not_uniform_all_state_qudit_linear_entropy_bound
#print axioms vonNeumannEntropy_le_half_mul_log_boundary
#print axioms productHamiltonian_gap
#print axioms bellGrid_ground_gap
#print axioms grid_hamiltonian_richardson_entropy_le

end S1062WallReverify436
