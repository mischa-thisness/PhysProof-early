/- @dashboard
id: cloning_optimality_substrate
label: Cloning Optimality — Symmetric-Subspace Substrate
domain: quantum_info
phase: 10
difficulty: medium
blockedBy: buzek_hillery_cloner
blocks: quantum_cloning_test
desc: The kinematic substrate for the optimality half of the optimal-cloning theorem (no universal 1→2 cloner exceeds fidelity 5/6, Werner 1998 / Bruß-Ekert-Macchiavello 1998). Builds the two-qubit exchange operator SWAP and the symmetric/antisymmetric projectors P± = (1 ± SWAP)/2 with their full projector algebra (involution, idempotence, orthogonality, Hermiticity, traces 3 and 1 = the dimensions of Sym² and Λ²), defines the Bužek-Hillery TWO-CLONE JOINT state ρ_AB by partial trace over the machine only, and proves the structural theorem the optimality argument consumes — ρ_AB is supported in the symmetric subspace (P₊ρ_AB = ρ_AB = ρ_ABP₊, P₋ρ_AB = 0) — plus consistency (both single-clone marginals of ρ_AB are exactly the cloneA/cloneB of BuzekHillery.lean; trace 1; Hermitian).
relevance: Werner's optimality proof runs through the symmetric subspace — the optimal universal N→M cloner is the normalized compression P_sym(ρ⊗1)P_sym, and the fidelity ceiling (2N+1)/(3N) falls out of symmetric-projector trace identities. This module builds that stage for the 1→2 qubit case and proves the Bužek-Hillery output actually lives on it, turning "the BH cloner is the symmetric-subspace cloner" from prose into kernel-checked structure. The optimality theorem itself — quantified over ALL universal cloners, which requires channel (CPTP/Choi) formalism — remains the honestly-open multi-session referent, named here, NOT stated as a stub (a statement quantified over anything narrower than all channels would be witness-shallow, per docs/WITNESS-DEPTH.md).
ref: Werner, PRA 58, 1827 (1998); Bruß, Ekert & Macchiavello, PRL 81, 2598 (1998); Scarani, Iblisdir, Gisin, Acín, Rev. Mod. Phys. 77, 1225 (2005) §II
url: https://doi.org/10.1103/PhysRevA.58.1827
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Two copies coming out of the best quantum photocopier are perfectly interchangeable — swap them and nothing changes. This file builds the "swap test" as an honest mathematical object: an operator that exchanges the two copies, and a pair of sieves (projectors) that split any two-copy state into its swap-proof part and its swap-hating part. We prove the sieves behave like sieves (sifting twice = sifting once, the two sieves catch disjoint grain, together they catch everything, and their mesh sizes are 3 and 1), and then prove the actual Bužek-Hillery copier output passes ENTIRELY through the swap-proof sieve. That is the stage on which the "no copier can beat five-sixths" argument plays out; the argument itself (quantified over every possible copier) is the named next act, not yet performed here.
confidence: 78
breaks: The sieve picture suggests physically separating grains; projectors act on amplitudes and the "mesh sizes" are subspace dimensions, not hole widths. Also "swap-proof" is exact permutation symmetry of the joint state, a stronger and sharper notion than everyday interchangeability — and nothing here yet bounds what other copiers can do.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="14" y="10" width="14" height="10" rx="1" stroke="var(--green)"/>
  <rect x="52" y="10" width="14" height="10" rx="1" stroke="var(--green)"/>
  <path d="M 30 13 C 38 6, 42 6, 50 13" stroke="var(--amber)"/>
  <polyline points="46 10 50 13 46 16" stroke="var(--amber)"/>
  <path d="M 50 18 C 42 25, 38 25, 30 18" stroke="var(--amber)"/>
  <polyline points="34 21 30 18 34 15" stroke="var(--amber)"/>
  <line x1="16" y1="38" x2="64" y2="38" stroke="var(--text2)"/>
  <line x1="22" y1="34" x2="22" y2="42" stroke="var(--text2)"/>
  <line x1="34" y1="34" x2="34" y2="42" stroke="var(--text2)"/>
  <line x1="46" y1="34" x2="46" y2="42" stroke="var(--text2)"/>
  <line x1="58" y1="34" x2="58" y2="42" stroke="var(--text2)"/>
  <line x1="24" y1="46" x2="40" y2="60" stroke="var(--green)"/>
  <line x1="40" y1="46" x2="40" y2="60" stroke="var(--green)"/>
  <line x1="56" y1="46" x2="40" y2="60" stroke="var(--green)"/>
  <rect x="34" y="60" width="12" height="10" rx="1" stroke="var(--green)"/>
  <text x="40" y="68" font-size="6.5" fill="var(--green)" stroke="none" text-anchor="middle">Sym</text>
  <line x1="66" y1="46" x2="66" y2="58" stroke="var(--red)" stroke-dasharray="2 2"/>
  <text x="66" y="66" font-size="6.5" fill="var(--red)" stroke="none" text-anchor="middle">0</text>
</svg>
-/
/-
# Cloning optimality — the symmetric-subspace substrate

`BuzekHillery.lean` (pass 23) closed the **achievability** half of the
optimal-cloning theorem: an explicit cloner attains fidelity `5/6`.
The **optimality** half — *no* universal 1→2 cloner exceeds `5/6`
(Werner PRA 58 (1998); Bruß-Ekert-Macchiavello PRL 81 (1998)) — is a
genuine multi-session build. This module lands its first bricks: the
symmetric-subspace kinematics the Werner argument runs through.

## What is proved here (all sorry-free, axiom-clean)

* **The exchange operator.** `swapOp` on `ℂ² ⊗ ℂ²` (indices
  `Fin 2 × Fin 2`) with `swapOp * swapOp = 1` and Hermiticity — the
  two-clone exchange symmetry as a concrete matrix.
* **The projector algebra.** `symProj = (1 + SWAP)/2` and
  `antiProj = (1 − SWAP)/2`: idempotent, Hermitian, mutually
  orthogonal, summing to `1`, with `trace symProj = 3` and
  `trace antiProj = 1` — the dimensions of the symmetric subspace
  `Sym²(ℂ²)` (the triplet) and the antisymmetric line (the singlet).
* **The two-clone joint state.** `cloneAB` — the Bužek-Hillery output's
  reduced density matrix on *both* clones (partial trace over the
  machine only), with trace `1` (unit input) and Hermiticity.
* **Marginal consistency.** Partial-tracing `cloneAB` over either clone
  recovers exactly `BuzekHillery.cloneA` / `cloneB` — the joint state
  built here sits strictly between the full three-qubit output and the
  single-clone marginals of the achievability module.
* **The support theorem** (`cloneAB_symProj_left/right`,
  `antiProj_mul_cloneAB`): the BH two-clone state is supported in the
  symmetric subspace — `P₊ ρ_AB = ρ_AB = ρ_AB P₊` and `P₋ ρ_AB = 0`.
  This is the structural property that characterizes the optimal
  universal cloner in Werner's proof.

## Honest scope — what is NOT proved here

**Optimality itself is neither proved nor stated.** The genuine
statement quantifies over *all* completely positive trade-preserving
cloning channels; PhysProof does not yet carry the CPTP/Choi-matrix
formalism to state it at that witness level, and stating it over any
narrower class (e.g. maps of the Bužek-Hillery algebraic shape) would
be a witness-shallow stub masquerading as the theorem
(docs/WITNESS-DEPTH.md). Named referent for the remaining build:
qubit-channel formalism (Choi matrix on `Matrix (Fin 2 × Fin 2) ℂ`,
complete positivity as PSD-ness of the Choi matrix) + the
universality/covariance reduction + the symmetric-subspace fidelity
bound, landing in this file across future sessions (~2-4 sessions
estimated). Until then the `≤ 5/6` reading of the ceiling in
`QuantumCloningTest.lean` rests on the Werner/BEM citations, as
disclosed there.
-/

import PhysProof.Physics.Quantum.BuzekHillery
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Matrix.Hermitian
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false
-- The @dashboard YAML block carries long prose/DOI lines by design.
set_option linter.style.longLine false

namespace PhysProof.Quantum.CloningOptimality

open Matrix PhysProof.Quantum.BuzekHillery

/-- The two-qubit **exchange (SWAP) operator** on `ℂ² ⊗ ℂ²`, indices
    `Fin 2 × Fin 2`: `SWAP|ij⟩ = |ji⟩`, i.e. entry `(p, q)` is `1` iff
    `p = (q.2, q.1)`. -/
def swapOp : Matrix (Fin 2 × Fin 2) (Fin 2 × Fin 2) ℂ :=
  Matrix.of fun p q => if p.1 = q.2 ∧ p.2 = q.1 then 1 else 0

/-- The **symmetric projector** `P₊ = (1 + SWAP)/2` onto the triplet
    (symmetric) subspace `Sym²(ℂ²) ⊂ ℂ² ⊗ ℂ²`. -/
noncomputable def symProj : Matrix (Fin 2 × Fin 2) (Fin 2 × Fin 2) ℂ :=
  (1 / 2 : ℂ) • (1 + swapOp)

/-- The **antisymmetric projector** `P₋ = (1 − SWAP)/2` onto the singlet
    (antisymmetric) line `Λ²(ℂ²) ⊂ ℂ² ⊗ ℂ²`. -/
noncomputable def antiProj : Matrix (Fin 2 × Fin 2) (Fin 2 × Fin 2) ℂ :=
  (1 / 2 : ℂ) • (1 - swapOp)

/-! ## Entry sanity probes (Core Principle 6) -/

example : swapOp ((0 : Fin 2), (1 : Fin 2)) ((1 : Fin 2), (0 : Fin 2)) = 1 := by
  simp [swapOp]
example : swapOp ((0 : Fin 2), (1 : Fin 2)) ((0 : Fin 2), (1 : Fin 2)) = 0 := by
  simp [swapOp]
example : swapOp ((0 : Fin 2), (0 : Fin 2)) ((0 : Fin 2), (0 : Fin 2)) = 1 := by
  simp [swapOp]

/-! ## The exchange operator: involution + Hermiticity -/

/-- `SWAP² = 1` — exchanging the clones twice is the identity. -/
theorem swapOp_mul_self : swapOp * swapOp = 1 := by
  ext ⟨i, j⟩ ⟨k, l⟩
  fin_cases i <;> fin_cases j <;> fin_cases k <;> fin_cases l <;>
    simp [swapOp, Matrix.mul_apply, Fintype.sum_prod_type,
      Fin.sum_univ_two]

/-- The exchange operator is Hermitian. -/
theorem swapOp_isHermitian : swapOp.IsHermitian := by
  rw [Matrix.IsHermitian]
  ext ⟨i, j⟩ ⟨k, l⟩
  fin_cases i <;> fin_cases j <;> fin_cases k <;> fin_cases l <;>
    simp [swapOp, Matrix.conjTranspose_apply]

/-- `trace SWAP = 2` — the exchange operator's diagonal is `1` exactly on
    the two equal-index pairs `(00)`, `(11)`. (With `trace 1 = 4` this
    yields the subspace dimensions `3` and `1` below.) -/
theorem swapOp_trace : swapOp.trace = 2 := by
  rw [Matrix.trace, Fintype.sum_prod_type]
  norm_num [Matrix.diag_apply, swapOp, Fin.sum_univ_two, -Finset.sum_boole]

/-! ## The projector algebra -/

/-- `P₊ + P₋ = 1` — the symmetric and antisymmetric parts exhaust the
    two-clone space. -/
theorem symProj_add_antiProj : symProj + antiProj = 1 := by
  ext ⟨i, j⟩ ⟨k, l⟩
  fin_cases i <;> fin_cases j <;> fin_cases k <;> fin_cases l <;>
    simp [symProj, antiProj, swapOp] <;>
    norm_num

/-- `P₊² = P₊` — the symmetric projector is idempotent. -/
theorem symProj_idempotent : symProj * symProj = symProj := by
  ext ⟨i, j⟩ ⟨k, l⟩
  fin_cases i <;> fin_cases j <;> fin_cases k <;> fin_cases l <;>
    simp [symProj, swapOp, Matrix.mul_apply, Matrix.one_apply,
      Fintype.sum_prod_type, Fin.sum_univ_two] <;>
    norm_num

/-- `P₋² = P₋` — the antisymmetric projector is idempotent. -/
theorem antiProj_idempotent : antiProj * antiProj = antiProj := by
  ext ⟨i, j⟩ ⟨k, l⟩
  fin_cases i <;> fin_cases j <;> fin_cases k <;> fin_cases l <;>
    simp [antiProj, swapOp, Matrix.mul_apply, Matrix.one_apply,
      Fintype.sum_prod_type, Fin.sum_univ_two] <;>
    norm_num

/-- `P₊ · P₋ = 0` — the two projectors are orthogonal. -/
theorem symProj_mul_antiProj : symProj * antiProj = 0 := by
  ext ⟨i, j⟩ ⟨k, l⟩
  fin_cases i <;> fin_cases j <;> fin_cases k <;> fin_cases l <;>
    simp [symProj, antiProj, swapOp, Matrix.mul_apply, Matrix.one_apply,
      Fintype.sum_prod_type, Fin.sum_univ_two]

/-- The symmetric projector is Hermitian — a genuine orthogonal
    projector. -/
theorem symProj_isHermitian : symProj.IsHermitian := by
  rw [Matrix.IsHermitian]
  ext ⟨i, j⟩ ⟨k, l⟩
  fin_cases i <;> fin_cases j <;> fin_cases k <;> fin_cases l <;>
    simp [symProj, swapOp, Matrix.conjTranspose_apply] <;>
    norm_num

/-- `trace P₊ = 3` — the symmetric subspace `Sym²(ℂ²)` (the triplet) is
    three-dimensional. -/
theorem symProj_trace : symProj.trace = 3 := by
  unfold symProj
  rw [Matrix.trace_smul, Matrix.trace_add, Matrix.trace_one, swapOp_trace]
  norm_num

/-- `trace P₋ = 1` — the antisymmetric line (the singlet) is
    one-dimensional. -/
theorem antiProj_trace : antiProj.trace = 1 := by
  unfold antiProj
  rw [Matrix.trace_smul, Matrix.trace_sub, Matrix.trace_one, swapOp_trace]
  norm_num

/-! ## The Bužek-Hillery two-clone joint state -/

/-- The Bužek-Hillery **two-clone joint state** `ρ_AB`: partial trace of
    `|Φ⟩⟨Φ|/6` over the machine ancilla ONLY, as an explicit finite sum
    `ρ_AB((a,b),(a',b')) = (1/6)·∑_m Φ(a,b,m)·conj Φ(a',b',m)`. This is
    the object the symmetric-subspace optimality argument constrains —
    it sits strictly between the full three-qubit output and the
    single-clone marginals `cloneA` / `cloneB` of `BuzekHillery.lean`. -/
noncomputable def cloneAB (α β : ℂ) :
    Matrix (Fin 2 × Fin 2) (Fin 2 × Fin 2) ℂ :=
  Matrix.of fun p q => (1 / 6 : ℂ) * ∑ m : Fin 2,
    bhOutput α β p.1 p.2 m * (starRingEnd ℂ) (bhOutput α β q.1 q.2 m)

/-- The Bužek-Hillery amplitude table is **exchange-symmetric in the two
    clone slots** for every machine index: `Φ(i,j,m) = Φ(j,i,m)`. (The
    off-diagonal amplitudes are `α,α` and `β,β` by construction.) -/
theorem bhOutput_clone_symm (α β : ℂ) (i j m : Fin 2) :
    bhOutput α β i j m = bhOutput α β j i m := by
  fin_cases i <;> fin_cases j <;> fin_cases m <;> simp [bhOutput]

/-! ## Support in the symmetric subspace -/

/-- `SWAP · ρ_AB = ρ_AB` — exchanging the clones leaves the joint state
    invariant from the left. -/
theorem swapOp_mul_cloneAB (α β : ℂ) : swapOp * cloneAB α β = cloneAB α β := by
  ext ⟨i, j⟩ ⟨k, l⟩
  simp only [Matrix.mul_apply, Fintype.sum_prod_type, Fin.sum_univ_two,
    swapOp, cloneAB, Matrix.of_apply]
  fin_cases i <;> fin_cases j <;>
    simp [bhOutput_clone_symm α β]

/-- `ρ_AB · SWAP = ρ_AB` — exchange invariance from the right. -/
theorem cloneAB_mul_swapOp (α β : ℂ) : cloneAB α β * swapOp = cloneAB α β := by
  ext ⟨i, j⟩ ⟨k, l⟩
  simp only [Matrix.mul_apply, Fintype.sum_prod_type, Fin.sum_univ_two,
    swapOp, cloneAB, Matrix.of_apply]
  fin_cases k <;> fin_cases l <;>
    simp [bhOutput_clone_symm α β]

/-- **The support theorem, left**: `P₊ · ρ_AB = ρ_AB`. The Bužek-Hillery
    two-clone output lies in the symmetric subspace — the structural
    property Werner's optimality argument singles out. -/
theorem symProj_mul_cloneAB (α β : ℂ) : symProj * cloneAB α β = cloneAB α β := by
  unfold symProj
  rw [Matrix.smul_mul, add_mul, one_mul, swapOp_mul_cloneAB]
  rw [show cloneAB α β + cloneAB α β = (2 : ℂ) • cloneAB α β from
    (two_smul ℂ _).symm]
  rw [smul_smul]
  norm_num

/-- **The support theorem, right**: `ρ_AB · P₊ = ρ_AB`. -/
theorem cloneAB_mul_symProj (α β : ℂ) : cloneAB α β * symProj = cloneAB α β := by
  unfold symProj
  rw [Matrix.mul_smul, mul_add, mul_one, cloneAB_mul_swapOp]
  rw [show cloneAB α β + cloneAB α β = (2 : ℂ) • cloneAB α β from
    (two_smul ℂ _).symm]
  rw [smul_smul]
  norm_num

/-- **The singlet component vanishes**: `P₋ · ρ_AB = 0`. Nothing of the
    Bužek-Hillery output leaks into the antisymmetric line. -/
theorem antiProj_mul_cloneAB (α β : ℂ) : antiProj * cloneAB α β = 0 := by
  unfold antiProj
  rw [Matrix.smul_mul, sub_mul, one_mul, swapOp_mul_cloneAB, sub_self,
    smul_zero]

/-! ## Marginal consistency with the achievability module -/

/-- Partial-tracing the joint state over clone B recovers **exactly**
    `BuzekHillery.cloneA` — the substrate built here is consistent with
    the achievability module's marginals. -/
theorem cloneAB_marginal_fst (α β : ℂ) (i k : Fin 2) :
    ∑ b : Fin 2, cloneAB α β (i, b) (k, b) = cloneA α β i k := by
  simp only [cloneAB, cloneA, Matrix.of_apply, Fin.sum_univ_two]
  ring

/-- Partial-tracing the joint state over clone A recovers **exactly**
    `BuzekHillery.cloneB`. -/
theorem cloneAB_marginal_snd (α β : ℂ) (j l : Fin 2) :
    ∑ a : Fin 2, cloneAB α β (a, j) (a, l) = cloneB α β j l := by
  simp only [cloneAB, cloneB, Matrix.of_apply, Fin.sum_univ_two]
  ring

/-! ## Density-matrix sanity -/

/-- The joint state has unit trace for unit input. -/
theorem cloneAB_trace {α β : ℂ}
    (h : Complex.normSq α + Complex.normSq β = 1) :
    (cloneAB α β).trace = 1 := by
  have hS := unit_input_bridge h
  simp only [Matrix.trace, Matrix.diag, cloneAB, Matrix.of_apply,
    Fintype.sum_prod_type, Fin.sum_univ_two, bhOutput,
    Matrix.cons_val_zero, Matrix.cons_val_one, map_mul, map_ofNat, map_zero]
  linear_combination hS

/-- The joint state is Hermitian. -/
theorem cloneAB_isHermitian (α β : ℂ) : (cloneAB α β).IsHermitian := by
  rw [Matrix.IsHermitian]
  ext ⟨i, j⟩ ⟨k, l⟩
  fin_cases i <;> fin_cases j <;> fin_cases k <;> fin_cases l <;>
    simp [Matrix.conjTranspose_apply, cloneAB, bhOutput, Fin.sum_univ_two,
      Complex.conj_ofNat, mul_comm]

/-! ## Type checks -/

#check @swapOp
#check @symProj
#check @antiProj
#check @swapOp_mul_self
#check @swapOp_isHermitian
#check @swapOp_trace
#check @symProj_add_antiProj
#check @symProj_idempotent
#check @antiProj_idempotent
#check @symProj_mul_antiProj
#check @symProj_isHermitian
#check @symProj_trace
#check @antiProj_trace
#check @cloneAB
#check @bhOutput_clone_symm
#check @swapOp_mul_cloneAB
#check @cloneAB_mul_swapOp
#check @symProj_mul_cloneAB
#check @cloneAB_mul_symProj
#check @antiProj_mul_cloneAB
#check @cloneAB_marginal_fst
#check @cloneAB_marginal_snd
#check @cloneAB_trace
#check @cloneAB_isHermitian

-- Axiom audit: the substrate depends only on the standard logical axioms.
#print axioms symProj_mul_cloneAB
#print axioms cloneAB_marginal_fst
#print axioms cloneAB_trace

end PhysProof.Quantum.CloningOptimality

-- Sorry/axiom regression guards: the substrate layer is fully closed.
assert_no_sorry PhysProof.Quantum.CloningOptimality.swapOp_mul_self
assert_no_sorry PhysProof.Quantum.CloningOptimality.symProj_idempotent
assert_no_sorry PhysProof.Quantum.CloningOptimality.symProj_trace
assert_no_sorry PhysProof.Quantum.CloningOptimality.symProj_mul_cloneAB
assert_no_sorry PhysProof.Quantum.CloningOptimality.antiProj_mul_cloneAB
assert_no_sorry PhysProof.Quantum.CloningOptimality.cloneAB_marginal_fst
assert_no_sorry PhysProof.Quantum.CloningOptimality.cloneAB_trace
