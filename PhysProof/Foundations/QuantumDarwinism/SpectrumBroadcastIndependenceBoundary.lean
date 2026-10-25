/- @dashboard
id: qd_spectrum_broadcast_independence_boundary
label: Pairwise Records Do Not Force Joint Independence
phase: 9
difficulty: hard
blocks: qd_spectrum_broadcast
blockedBy:
desc: Perfect local records and independent conditional pairs coexist with a correlated triple.
relevance: Makes the corrected joint-independence condition explicit for a future SBS specification.
diffRationale: Partial traces, Born probabilities, entropy and distance use one actual joint state.
ref: Feller et al. (2021); Le and Olaya-Castro reply (2021)
url: https://arxiv.org/abs/2101.09186
-/

import QuantumInfo.Finite.Entanglement
import QuantumInfo.Finite.POVM
import QuantumInfo.Finite.Distance.TraceDistance
import PhysProof.Util.AssertPureKernel

/-!
# Perfect records do not eliminate higher conditional correlations

An actual diagonal qubit/three-qutrit state realizes the finite counterexample
of Feller, Roussel, Frérot and Degiovanni (arXiv:2101.09186). The conditional
three-fragment parity distribution has independent pairs but is not a product.
The original authors acknowledge the independence correction in arXiv:2101.10756.
This leaf preserves the original opaque approximation proposition. Its claims
concern the displayed pointer basis and a displayed product reference, not a
minimum distance over all spectrum-broadcast states or all pointer bases.
-/

/- PLAIN
Each of three records reveals the same system bit. Every pair looks independent
once that bit is known, but a parity rule still links all three records together.
The formal example uses actual finite quantum states and actual measurements.
confidence: 98
breaks: This is a displayed diagonal model and product reference. It does not
optimize over all SBS states or bases, or give meaning to an opaque proposition.
-/

set_option autoImplicit false

noncomputable section
open scoped BigOperators Matrix ComplexOrder InnerProductSpace

namespace PhysProof.QuantumDarwinism.SpectrumBroadcastIndependenceBoundary

abbrev Q := Fin 3
abbrev E := Q × Q × Q

/-- Push a finite classical distribution through an actual deterministic readout. -/
def push {α β : Type*} [Fintype α] [Fintype β] [DecidableEq β]
    (p : ProbDistribution α) (f : α → β) : ProbDistribution β :=
  .mk' (fun b => ∑ a, if f a = b then (p a : ℝ) else 0)
    (by
      intro b
      apply Finset.sum_nonneg
      intro a _
      split
      · exact Prob.zero_le_coe
      · exact le_rfl)
    (by rw [Finset.sum_comm]; simp)

@[simp] theorem push_apply {α β : Type*} [Fintype α] [Fintype β] [DecidableEq β]
    (p : ProbDistribution α) (f : α → β) (b : β) :
    (push p f b : ℝ) = ∑ a, if f a = b then (p a : ℝ) else 0 := rfl

@[simp] theorem classical_apply {α : Type*} [Fintype α] [DecidableEq α]
    (p : ProbDistribution α) (a b : α) :
    (MState.ofClassical p).m a b = if a = b then (p a : ℂ) else 0 := rfl

@[simp] theorem prod_apply {α β : Type*} [Fintype α] [Fintype β]
    [DecidableEq α] [DecidableEq β] (ρ : MState α) (σ : MState β)
    (a b : α) (c d : β) : (ρ.prod σ).m (a,c) (b,d) = ρ.m a b * σ.m c d := rfl

/-- Finite summation really is the partial trace of the diagonal quantum state. -/
theorem classical_traceRight {α β : Type*} [Fintype α] [Fintype β]
    [DecidableEq α] [DecidableEq β] (p : ProbDistribution (α × β)) :
    (MState.ofClassical p).traceRight = MState.ofClassical (push p Prod.fst) := by
  apply MState.ext_m
  ext a b
  change (∑ k, (MState.ofClassical p).m (a, k) (b, k)) = _
  by_cases h : a = b
  · subst b
    simp [classical_apply, push_apply, Fintype.sum_prod_type, Finset.sum_ite_irrel, apply_ite]
  · simp [classical_apply, h]

/-- The other partial trace is the other genuine classical marginal. -/
theorem classical_traceLeft {α β : Type*} [Fintype α] [Fintype β]
    [DecidableEq α] [DecidableEq β] (p : ProbDistribution (α × β)) :
    (MState.ofClassical p).traceLeft = MState.ofClassical (push p Prod.snd) := by
  apply MState.ext_m
  ext a b
  change (∑ k, (MState.ofClassical p).m (k, a) (k, b)) = _
  by_cases h : a = b
  · subst b
    simp [classical_apply, push_apply, Fintype.sum_prod_type]
  · simp [classical_apply, h]

/-- The four odd-parity records in the nonzero qutrit alphabet. -/
def parityProb (e : E) : ℝ :=
  if (e.1.val = 1 ∧ e.2.1.val = 1 ∧ e.2.2.val = 1) ∨
      (e.1.val = 1 ∧ e.2.1.val = 2 ∧ e.2.2.val = 2) ∨
      (e.1.val = 2 ∧ e.2.1.val = 1 ∧ e.2.2.val = 2) ∨
      (e.1.val = 2 ∧ e.2.1.val = 2 ∧ e.2.2.val = 1)
  then 1 / 4 else 0

/-- An actual normalized conditional distribution. -/
def parityDist : ProbDistribution E := .mk' parityProb
  (fun _ => by unfold parityProb; split <;> norm_num)
  (by norm_num [parityProb, Fintype.sum_prod_type, Fin.sum_univ_succ, Q, Fin.reduceFinMk])

/-- The conditional parity density matrix. -/
def parityState : MState E := MState.ofClassical parityDist

/-- One fragment is uniform on records 1 and 2. -/
def recordDist : ProbDistribution Q := .mk' (fun a => if a.val = 0 then 0 else 1 / 2)
  (fun a => by dsimp; split <;> norm_num) (by norm_num [Fin.sum_univ_succ])

/-- The actual one-fragment state in the parity branch. -/
def recordState : MState Q := MState.ofClassical recordDist

/-- The product control has the same single-fragment records. -/
def independentState : MState E := recordState.prod (recordState.prod recordState)

/-- Zero records signal the other system value. -/
def zeroState : MState E := MState.ofClassical (ProbDistribution.constant (0, 0, 0))

/-- Conditional states for the two system outcomes. -/
def conditionalState (s : Fin 2) : MState E := if s = 0 then zeroState else parityState

/-- Swapping the last two qutrit labels is a genuine tensor-factor relabeling. -/
def swapLast : E ≃ E := Equiv.prodCongr (Equiv.refl Q) (Equiv.prodComm Q Q)

/-- Three actual two-fragment partial traces. -/
def pair12 (ρ : MState E) : MState (Q × Q) := ρ.assoc'.traceRight
def pair13 (ρ : MState E) : MState (Q × Q) := (ρ.relabel swapLast).assoc'.traceRight
def pair23 (ρ : MState E) : MState (Q × Q) := ρ.traceLeft

/-- One representative marginal, computed from the actual matrix. -/
theorem parity_pair23 : pair23 parityState = recordState.prod recordState := by
  apply MState.ext_m
  ext a b
  rcases a with ⟨a, c⟩; rcases b with ⟨b, d⟩
  change (∑ k, (MState.ofClassical parityDist).m (k, a, c) (k, b, d)) = _
  fin_cases a <;> fin_cases b <;> fin_cases c <;> fin_cases d <;>
    simp only [prod_apply, recordState, classical_apply]
  all_goals norm_num [parityDist, parityProb, ProbDistribution.mk',
    Fin.sum_univ_succ, recordDist, Q, Fin.reduceFinMk]

/-- Another actual two-fragment marginal. -/
theorem parity_pair12 : pair12 parityState = recordState.prod recordState := by
  apply MState.ext_m
  ext a b
  rcases a with ⟨a, c⟩; rcases b with ⟨b, d⟩
  change (∑ k, (MState.ofClassical parityDist).m (a, c, k) (b, d, k)) = _
  fin_cases a <;> fin_cases b <;> fin_cases c <;> fin_cases d <;>
    simp only [prod_apply, recordState, classical_apply]
  all_goals norm_num [parityDist, parityProb, ProbDistribution.mk',
    Fin.sum_univ_succ, recordDist, Q, Fin.reduceFinMk]

/-- Another actual two-fragment marginal. -/
theorem parity_pair13 : pair13 parityState = recordState.prod recordState := by
  apply MState.ext_m
  ext a b
  rcases a with ⟨a, c⟩; rcases b with ⟨b, d⟩
  change (∑ k, (MState.ofClassical parityDist).m (a, k, c) (b, k, d)) = _
  fin_cases a <;> fin_cases b <;> fin_cases c <;> fin_cases d <;>
    simp only [prod_apply, recordState, classical_apply]
  all_goals norm_num [parityDist, parityProb, ProbDistribution.mk',
    Fin.sum_univ_succ, recordDist, Q, Fin.reduceFinMk]

/-- The parity state has the same local records on all three tensor factors. -/
theorem parity_singles : parityState.traceRight = recordState ∧
    parityState.traceLeft.traceRight = recordState ∧
    parityState.traceLeft.traceLeft = recordState := by
  constructor
  · simpa [pair12] using congrArg MState.traceRight parity_pair12
  · constructor
    · simpa [pair23] using congrArg MState.traceRight parity_pair23
    · simpa [pair23] using congrArg MState.traceLeft parity_pair23

/-- A retained diagonal entry detects the three-fragment correlation. -/
theorem parity_entry : parityState.m (1,1,1) (1,1,1) = (1 / 4 : ℂ) := by
  norm_num [parityState, classical_apply, parityDist, parityProb, ProbDistribution.mk']

/-- The corresponding entry in the genuine product reference. -/
theorem independent_entry : independentState.m (1,1,1) (1,1,1) = (1 / 8 : ℂ) := by
  simp only [independentState, prod_apply, recordState, classical_apply, ite_true]
  norm_num [recordDist, ProbDistribution.mk']

/-- All product factors would be fixed by the marginals; their joint entry is wrong. -/
theorem parity_not_product : ¬ ∃ a b c : MState Q, parityState = a.prod (b.prod c) := by
  rintro ⟨a, b, c, h⟩
  have ha : a = recordState := by
    simpa [h] using parity_singles.1
  have hb : b = recordState := by
    simpa [h] using parity_singles.2.1
  have hc : c = recordState := by
    simpa [h] using parity_singles.2.2
  subst a; subst b; subst c
  have he := congrArg (fun ρ : MState E => ρ.m (1,1,1) (1,1,1)) h
  change parityState.m (1,1,1) (1,1,1) = independentState.m (1,1,1) (1,1,1) at he
  rw [parity_entry, independent_entry] at he
  norm_num at he

/-- Uniformly mix actual conditional distributions with a recorded qubit label. -/
def broadcastDist {α : Type*} [Fintype α] (q : Fin 2 → ProbDistribution α) :
    ProbDistribution (Fin 2 × α) :=
  .mk' (fun x => (1 / 2 : ℝ) * (q x.1 x.2 : ℝ))
    (fun _ => mul_nonneg (by norm_num) Prob.zero_le_coe)
    (by simp [Fintype.sum_prod_type, ← Finset.mul_sum])

/-- The actual system-conditioned finite distributions. -/
def conditionalDist (s : Fin 2) : ProbDistribution E :=
  if s = 0 then ProbDistribution.constant (0,0,0) else parityDist

/-- The independently generated conditional reference distributions. -/
def referenceDist (s : Fin 2) : ProbDistribution E :=
  if s = 0 then ProbDistribution.constant (0,0,0)
  else recordDist.prod (recordDist.prod recordDist)

/-- The actual 54-dimensional quantum state, not an entropy profile oracle. -/
def jointState : MState (Fin 2 × E) := MState.ofClassical (broadcastDist conditionalDist)

/-- Its conditional-product reference with the same pointer probabilities. -/
def jointReference : MState (Fin 2 × E) := MState.ofClassical (broadcastDist referenceDist)

/-- The normalized conditional states are recovered from the actual diagonal blocks. -/
theorem joint_blocks (s t : Fin 2) (e f : E) :
    jointState.m (s,e) (t,f) =
      if s = t then (1 / 2 : ℂ) * (conditionalState s).m e f else 0 := by
  simp only [jointState, classical_apply, conditionalState, conditionalDist, zeroState,
    parityState, broadcastDist, ProbDistribution.mk', ProbDistribution.funlike_apply]
  split_ifs <;> simp_all

/-- The constructed full states disagree at a specific recorded configuration. -/
theorem joint_entry_gap : jointState.m (1,1,1,1) (1,1,1,1) = (1/8 : ℂ) ∧
    jointReference.m (1,1,1,1) (1,1,1,1) = (1/16 : ℂ) := by
  constructor <;> norm_num [jointState, jointReference, classical_apply, broadcastDist,
    conditionalDist, referenceDist, parityDist, parityProb, recordDist,
    ProbDistribution.prod, ProbDistribution.mk']

/-- The existing matrix trace distance separates distinct density matrices. -/
theorem traceDistance_pos_of_ne {d : Type*} [Fintype d] [DecidableEq d]
    (ρ σ : MState d) (hne : ρ ≠ σ) : 0 < TrDistance ρ σ := by
  change 0 < (1/2 : ℝ) * (ρ.m - σ.m).traceNorm
  apply mul_pos (by norm_num)
  refine lt_of_le_of_ne (Matrix.traceNorm_nonneg _) ?_
  intro h
  exact hne (MState.ext_m (sub_eq_zero.mp ((Matrix.traceNorm_zero_iff _).mp h.symm)))

/-- Positive distance is earned for the displayed reference, not minimized over SBS. -/
theorem joint_traceDistance_pos : 0 < TrDistance jointState jointReference := by
  apply traceDistance_pos_of_ne
  intro h
  have he := congrArg (fun ρ : MState (Fin 2 × E) => ρ.m (1,1,1,1) (1,1,1,1)) h
  change jointState.m (1,1,1,1) (1,1,1,1) =
    jointReference.m (1,1,1,1) (1,1,1,1) at he
  rw [joint_entry_gap.1, joint_entry_gap.2] at he
  norm_num at he

/-- The physical record-reading measurement: zero versus the nonzero subspace. -/
def recordPOVM : POVM (Fin 2) Q where
  mats s := HermitianMat.diagonal ℂ (fun a : Q =>
    if (s.val = 0 ↔ a.val = 0) then (1 : ℝ) else 0)
  nonneg s := by
    rw [HermitianMat.zero_le_iff]
    apply Matrix.posSemidef_diagonal_iff.mpr
    intro a
    dsimp
    split <;> norm_num
  normalized := by
    rw [Fin.sum_univ_two, ← HermitianMat.diagonal_add_apply, ← HermitianMat.diagonal_one]
    congr 1
    funext a
    by_cases h : a.val = 0 <;> simp [h]

/-- Actual Born probabilities identify the parity branch with certainty. -/
theorem record_readout : recordPOVM.measure recordState = ProbDistribution.constant 1 := by
  apply ProbDistribution.ext
  intro s
  apply Subtype.ext
  change ⟪recordPOVM.mats s, recordState.M⟫_ℝ = _
  rw [HermitianMat.inner_eq_re_trace]
  fin_cases s <;>
    norm_num [recordPOVM, recordState, recordDist, MState.coe_ofClassical,
      HermitianMat.diagonal_mat, Matrix.diagonal_mul_diagonal, Matrix.trace_diagonal,
      Fin.sum_univ_succ, ProbDistribution.mk', ProbDistribution.constant]

/-- The other branch carries a genuinely different local density state. -/
def zeroRecord : MState Q := MState.ofClassical (ProbDistribution.constant 0)

/-- The same measurement identifies the zero branch with certainty. -/
theorem zero_readout : recordPOVM.measure zeroRecord = ProbDistribution.constant 0 := by
  apply ProbDistribution.ext
  intro s
  apply Subtype.ext
  change ⟪recordPOVM.mats s, zeroRecord.M⟫_ℝ = _
  rw [HermitianMat.inner_eq_re_trace]
  fin_cases s <;>
    norm_num [recordPOVM, zeroRecord, MState.coe_ofClassical,
      HermitianMat.diagonal_mat, Matrix.diagonal_mul_diagonal, Matrix.trace_diagonal,
      Fin.sum_univ_succ, ProbDistribution.constant]
  all_goals norm_num [Fin.ext_iff]
  all_goals rfl

/-- The branches' local records have orthogonal supports, as matrices. -/
theorem records_orthogonal : zeroRecord.m * recordState.m = 0 := by
  change Matrix.diagonal _ * Matrix.diagonal _ = _
  rw [Matrix.diagonal_mul_diagonal]
  ext a b
  fin_cases a <;> fin_cases b <;>
    norm_num [Matrix.diagonal, recordDist, ProbDistribution.mk', ProbDistribution.constant]

/-- The actual spectral entropy of the parity branch. -/
theorem parity_entropy : Sᵥₙ parityState = 2 * Real.log 2 := by
  rw [parityState, Sᵥₙ_ofClassical]
  norm_num [Hₛ, H₁, parityDist, parityProb, ProbDistribution.mk',
    Fintype.sum_prod_type, Fin.sum_univ_succ, Q, Real.negMulLog, Real.log_div,
    show Real.log 4 = 2 * Real.log 2 by
      rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]; norm_num]
  ring

/-- The actual one-fragment spectral entropy. -/
theorem record_entropy : Sᵥₙ recordState = Real.log 2 := by
  rw [recordState, Sᵥₙ_ofClassical]
  norm_num [Hₛ, H₁, recordDist, ProbDistribution.mk', Fin.sum_univ_succ,
    Real.negMulLog, Real.log_div]
  ring

/-- Classical products agree with actual quantum tensor products. -/
theorem classical_prod {α β : Type*} [Fintype α] [Fintype β]
    [DecidableEq α] [DecidableEq β] (p : ProbDistribution α) (q : ProbDistribution β) :
    (MState.ofClassical p).prod (MState.ofClassical q) = MState.ofClassical (p.prod q) := by
  apply MState.ext_m
  ext ⟨a, c⟩ ⟨b, d⟩
  by_cases h : a = b <;> by_cases k : c = d <;>
    simp [prod_apply, classical_apply, h, k, ProbDistribution.prod]

/-- Identical independent records have the expected three actual pair marginals. -/
theorem homogeneous_pairs (σ : MState Q) :
    pair12 (σ.prod (σ.prod σ)) = σ.prod σ ∧
    pair13 (σ.prod (σ.prod σ)) = σ.prod σ ∧
    pair23 (σ.prod (σ.prod σ)) = σ.prod σ := by
  have h12 : pair12 (σ.prod (σ.prod σ)) = σ.prod σ := by
    unfold pair12
    rw [MState.prod_assoc]
    change ((σ.prod σ).prod σ).assoc.assoc'.traceRight = _
    rw [MState.assoc'_assoc, MState.traceRight_prod_eq]
  have hs : (σ.prod (σ.prod σ)).relabel swapLast = σ.prod (σ.prod σ) := by
    apply MState.ext_m
    ext ⟨a, c, e⟩ ⟨b, d, f⟩
    change σ.m a b * (σ.m e f * σ.m c d) = σ.m a b * (σ.m c d * σ.m e f)
    ring
  exact ⟨h12, by simpa [pair13, hs] using h12, by simp [pair23]⟩

/-- The independent reference has independent pairs, computed by partial trace. -/
theorem independent_pairs : pair12 independentState = recordState.prod recordState ∧
    pair13 independentState = recordState.prod recordState ∧
    pair23 independentState = recordState.prod recordState := homogeneous_pairs recordState

/-- Actual normalized conditional states of the displayed reference. -/
def referenceConditional (s : Fin 2) : MState E := MState.ofClassical (referenceDist s)

theorem referenceConditional_eq (s : Fin 2) :
    referenceConditional s = if s = 0 then zeroState else independentState := by
  by_cases h : s = 0 <;>
    simp [referenceConditional, referenceDist, h, zeroState, independentState,
      recordState, classical_prod]

/-- Every conditioned pair agrees, including the deterministic zero branch. -/
theorem conditional_pairs (s : Fin 2) :
    pair12 (conditionalState s) = pair12 (referenceConditional s) ∧
    pair13 (conditionalState s) = pair13 (referenceConditional s) ∧
    pair23 (conditionalState s) = pair23 (referenceConditional s) := by
  rw [referenceConditional_eq]
  by_cases h : s = 0
  · simp [conditionalState, h]
  · simp only [conditionalState, h, if_false]
    exact ⟨parity_pair12.trans independent_pairs.1.symm,
      parity_pair13.trans independent_pairs.2.1.symm,
      parity_pair23.trans independent_pairs.2.2.symm⟩

/-- The reference really is a block-diagonal mixture of its conditional states. -/
theorem reference_blocks (s t : Fin 2) (e f : E) :
    jointReference.m (s,e) (t,f) =
      if s = t then (1 / 2 : ℂ) * (referenceConditional s).m e f else 0 := by
  simp only [jointReference, classical_apply, referenceConditional, broadcastDist,
    ProbDistribution.mk', ProbDistribution.funlike_apply]
  split_ifs <;> simp_all

/-- Keep the system and fragments 1 and 2, tracing out fragment 3. -/
def jointPair12 (ρ : MState (Fin 2 × E)) : MState (Fin 2 × Q × Q) :=
  ρ.assoc'.assoc'.traceRight.assoc

/-- Keep the system and fragments 1 and 3, tracing out fragment 2. -/
def jointPair13 (ρ : MState (Fin 2 × E)) : MState (Fin 2 × Q × Q) :=
  jointPair12 (ρ.relabel (Equiv.prodCongr (Equiv.refl (Fin 2)) swapLast))

/-- Reorder actual tensor coordinates before tracing out fragment 1. -/
def swapSystemFirst : (Q × (Fin 2 × Q × Q)) ≃ (Fin 2 × E) where
  toFun x := (x.2.1, x.1, x.2.2)
  invFun x := (x.2.1, x.1, x.2.2)
  left_inv _ := rfl
  right_inv _ := rfl

/-- Keep the system and fragments 2 and 3, tracing out fragment 1. -/
def jointPair23 (ρ : MState (Fin 2 × E)) : MState (Fin 2 × Q × Q) :=
  (ρ.relabel swapSystemFirst).traceLeft

/-- The pair agreement survives inclusion of the actual system register. -/
theorem joint_pair12 : jointPair12 jointState = jointPair12 jointReference := by
  apply MState.ext_m
  ext ⟨s, a, c⟩ ⟨t, b, d⟩
  change (∑ k, jointState.m (s,a,c,k) (t,b,d,k)) =
    ∑ k, jointReference.m (s,a,c,k) (t,b,d,k)
  simp_rw [joint_blocks, reference_blocks]
  by_cases h : s = t
  · subst t
    simp only [ite_true, ← Finset.mul_sum]
    congr 1
    exact congrArg (fun ρ : MState (Q × Q) => ρ.m (a,c) (b,d)) (conditional_pairs s).1
  · simp [h]

theorem joint_pair13 : jointPair13 jointState = jointPair13 jointReference := by
  apply MState.ext_m
  ext ⟨s, a, c⟩ ⟨t, b, d⟩
  change (∑ k, jointState.m (s,a,k,c) (t,b,k,d)) =
    ∑ k, jointReference.m (s,a,k,c) (t,b,k,d)
  simp_rw [joint_blocks, reference_blocks]
  by_cases h : s = t
  · subst t
    simp only [ite_true, ← Finset.mul_sum]
    congr 1
    exact congrArg (fun ρ : MState (Q × Q) => ρ.m (a,c) (b,d)) (conditional_pairs s).2.1
  · simp [h]

theorem joint_pair23 : jointPair23 jointState = jointPair23 jointReference := by
  apply MState.ext_m
  ext ⟨s, a, c⟩ ⟨t, b, d⟩
  change (∑ k, jointState.m (s,k,a,c) (t,k,b,d)) =
    ∑ k, jointReference.m (s,k,a,c) (t,k,b,d)
  simp_rw [joint_blocks, reference_blocks]
  by_cases h : s = t
  · subst t
    simp only [ite_true, ← Finset.mul_sum]
    congr 1
    exact congrArg (fun ρ : MState (Q × Q) => ρ.m (a,c) (b,d)) (conditional_pairs s).2.2
  · simp [h]

/-- The deterministic branch is also an actual three-factor product. -/
theorem zero_product : zeroState = zeroRecord.prod (zeroRecord.prod zeroRecord) := by
  simp only [zeroState, zeroRecord, classical_prod]
  congr 1
  apply ProbDistribution.ext
  rintro ⟨a, b, c⟩
  apply Subtype.ext
  by_cases ha : (0 : Q) = a <;> by_cases hb : (0 : Q) = b <;>
    by_cases hc : (0 : Q) = c <;>
      simp_all [ProbDistribution.prod, ProbDistribution.constant]

/-- Both conditional local records, with their actual density matrices. -/
def localRecord (s : Fin 2) : MState Q := if s = 0 then zeroRecord else recordState

/-- The reference meets full conditional product independence, not only pair tests. -/
theorem reference_product (s : Fin 2) : referenceConditional s =
    (localRecord s).prod ((localRecord s).prod (localRecord s)) := by
  rw [referenceConditional_eq]
  by_cases h : s = 0 <;> simp [localRecord, h, zero_product, independentState]

/-- Every actual conditional single-fragment marginal is the advertised record. -/
theorem conditional_singles (s : Fin 2) :
    (conditionalState s).traceRight = localRecord s ∧
    (conditionalState s).traceLeft.traceRight = localRecord s ∧
    (conditionalState s).traceLeft.traceLeft = localRecord s := by
  by_cases h : s = 0
  · simp [conditionalState, localRecord, h, zero_product]
  · simpa [conditionalState, localRecord, h] using parity_singles

/-- Genuine pair factorization holds in both conditioned branches. -/
theorem conditional_pair_products (s : Fin 2) :
    pair12 (conditionalState s) = (localRecord s).prod (localRecord s) ∧
    pair13 (conditionalState s) = (localRecord s).prod (localRecord s) ∧
    pair23 (conditionalState s) = (localRecord s).prod (localRecord s) := by
  by_cases h : s = 0
  · simpa [conditionalState, localRecord, h, zero_product] using homogeneous_pairs zeroRecord
  · simpa [conditionalState, localRecord, h] using
      And.intro parity_pair12 (And.intro parity_pair13 parity_pair23)

/-- The same physical measurement reads either system value from any local record. -/
theorem local_readout (s : Fin 2) : recordPOVM.measure (localRecord s) =
    ProbDistribution.constant s := by
  fin_cases s
  · simpa [localRecord] using zero_readout
  · simpa [localRecord] using record_readout

/-- A genuine system-plus-one-fragment reduced state. -/
def jointSingle (ρ : MState (Fin 2 × E)) : MState (Fin 2 × Q) := ρ.assoc'.traceRight

/-- The reduced record distribution includes the same actual system label. -/
def jointRecordDist : ProbDistribution (Fin 2 × Q) :=
  broadcastDist (fun s => if s = 0 then ProbDistribution.constant 0 else recordDist)

def jointRecord : MState (Fin 2 × Q) := MState.ofClassical jointRecordDist

theorem jointRecord_blocks (s t : Fin 2) (a b : Q) :
    jointRecord.m (s,a) (t,b) =
      if s = t then (1/2 : ℂ) * (localRecord s).m a b else 0 := by
  simp only [jointRecord, jointRecordDist, classical_apply, localRecord, zeroRecord,
    recordState, broadcastDist, ProbDistribution.mk', ProbDistribution.funlike_apply]
  split_ifs <;> simp_all

/-- The computed single-fragment state really is a partial trace of the full example. -/
theorem joint_single : jointSingle jointState = jointRecord := by
  apply MState.ext_m
  ext ⟨s, a⟩ ⟨t, b⟩
  change (∑ k : Q × Q, jointState.m (s,a,k) (t,b,k)) = _
  simp_rw [joint_blocks, jointRecord_blocks]
  by_cases h : s = t
  · subst t
    simp only [ite_true, ← Finset.mul_sum]
    congr 1
    exact congrArg (fun ρ : MState Q => ρ.m a b) (conditional_singles s).1
  · simp [h]

/-- The other two system-plus-single-fragment reduced density states. -/
def jointSingle2 (ρ : MState (Fin 2 × E)) : MState (Fin 2 × Q) :=
  (jointPair23 ρ).assoc'.traceRight

def jointSingle3 (ρ : MState (Fin 2 × E)) : MState (Fin 2 × Q) :=
  ((jointPair23 ρ).relabel
    (Equiv.prodCongr (Equiv.refl (Fin 2)) (Equiv.prodComm Q Q))).assoc'.traceRight

/-- All three fragments have the same full joint state with the system. -/
theorem joint_singles : jointSingle jointState = jointRecord ∧
    jointSingle2 jointState = jointRecord ∧ jointSingle3 jointState = jointRecord := by
  refine ⟨joint_single, ?_, ?_⟩
  · apply MState.ext_m
    ext ⟨s, a⟩ ⟨t, b⟩
    change (∑ l, ∑ k, jointState.m (s,k,a,l) (t,k,b,l)) = _
    simp_rw [joint_blocks, jointRecord_blocks]
    by_cases h : s = t
    · subst t
      simp only [ite_true, ← Finset.mul_sum]
      congr 1
      exact congrArg (fun ρ : MState Q => ρ.m a b) (conditional_singles s).2.1
    · simp [h]
  · apply MState.ext_m
    ext ⟨s, a⟩ ⟨t, b⟩
    change (∑ l, ∑ k, jointState.m (s,k,l,a) (t,k,l,b)) = _
    simp_rw [joint_blocks, jointRecord_blocks]
    by_cases h : s = t
    · subst t
      simp only [ite_true, ← Finset.mul_sum]
      congr 1
      exact congrArg (fun ρ : MState Q => ρ.m a b) (conditional_singles s).2.2
    · simp [h]

/-- Normalization of any conditional distributions gives a genuinely uniform system. -/
theorem broadcast_system {α : Type*} [Fintype α] [DecidableEq α]
    (q : Fin 2 → ProbDistribution α) :
    (MState.ofClassical (broadcastDist q)).traceRight = MState.uniform := by
  rw [classical_traceRight]
  congr 1
  apply ProbDistribution.ext
  intro s
  apply Subtype.ext
  simp [push_apply, broadcastDist, ProbDistribution.mk', Fintype.sum_prod_type,
    Finset.sum_ite_irrel, ← Finset.mul_sum, ProbDistribution.uniform]

/-- The recorded system has strictly positive entropy, rather than a single fixed label. -/
theorem system_entropy : Sᵥₙ jointState.traceRight = Real.log 2 := by
  rw [jointState, broadcast_system, MState.uniform, Sᵥₙ_ofClassical, Hₛ_uniform]
  norm_num

theorem joint_entropy : Sᵥₙ jointState = 2 * Real.log 2 := by
  rw [jointState, Sᵥₙ_ofClassical]
  norm_num [Hₛ, H₁, broadcastDist, conditionalDist, parityDist, parityProb,
    ProbDistribution.mk', ProbDistribution.constant, Fintype.sum_prod_type,
    Fin.sum_univ_succ, Q, Real.negMulLog, Real.log_div,
    show Real.log 8 = 3 * Real.log 2 by
      rw [show (8 : ℝ) = 2 ^ 3 by norm_num, Real.log_pow]; norm_num]
  all_goals norm_num [Fin.ext_iff]
  all_goals ring

theorem jointRecord_entropy : Sᵥₙ jointRecord = (3/2 : ℝ) * Real.log 2 := by
  rw [jointRecord, Sᵥₙ_ofClassical]
  norm_num [Hₛ, H₁, jointRecordDist, broadcastDist, recordDist,
    ProbDistribution.mk', ProbDistribution.constant, Fintype.sum_prod_type,
    Fin.sum_univ_succ, Q, Real.negMulLog, Real.log_div,
    show Real.log 4 = 2 * Real.log 2 by
      rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]; norm_num]
  all_goals norm_num [Fin.ext_iff]
  all_goals rw [Real.log_div (by norm_num : (1 : ℝ) ≠ 0) (by norm_num : (4 : ℝ) ≠ 0),
    Real.log_one,
    show Real.log 4 = 2 * Real.log 2 by
      rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]; norm_num]
  all_goals ring

theorem local_mixture_entropy : Sᵥₙ jointRecord.traceLeft = (3/2 : ℝ) * Real.log 2 := by
  rw [jointRecord, classical_traceLeft, Sᵥₙ_ofClassical]
  norm_num [Hₛ, H₁, push_apply, jointRecordDist, broadcastDist, recordDist,
    ProbDistribution.mk', ProbDistribution.constant, Fintype.sum_prod_type,
    Fin.sum_univ_succ, Q, Real.negMulLog, Real.log_div,
    show Real.log 4 = 2 * Real.log 2 by
      rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]; norm_num]
  all_goals norm_num [Fin.ext_iff]
  all_goals rw [Real.log_div (by norm_num : (1 : ℝ) ≠ 0) (by norm_num : (4 : ℝ) ≠ 0),
    Real.log_one,
    show Real.log 4 = 2 * Real.log 2 by
      rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]; norm_num]
  all_goals ring

/-- Actual quantum mutual information, earned from the actual reduced density state. -/
theorem single_mutualInfo : qMutualInfo (jointSingle jointState) = Real.log 2 := by
  rw [joint_single, qMutualInfo, local_mixture_entropy, jointRecord_entropy]
  have hs : Sᵥₙ jointRecord.traceRight = Real.log 2 := by
    rw [jointRecord, jointRecordDist, broadcast_system, MState.uniform,
      Sᵥₙ_ofClassical, Hₛ_uniform]
    norm_num
  rw [hs]
  ring

/-- Each actual fragment carries exactly the full nonzero system information. -/
theorem all_single_mutualInfo :
    qMutualInfo (jointSingle jointState) = Sᵥₙ jointState.traceRight ∧
    qMutualInfo (jointSingle2 jointState) = Sᵥₙ jointState.traceRight ∧
    qMutualInfo (jointSingle3 jointState) = Sᵥₙ jointState.traceRight := by
  have h := single_mutualInfo
  rw [joint_singles.1] at h
  simp only [joint_singles.1, joint_singles.2.1, joint_singles.2.2, system_entropy, h,
    and_self]

/-- The full multipartite conditional-correlation expression is strictly positive. -/
theorem conditional_total_correlation :
    Sᵥₙ (jointSingle jointState) + Sᵥₙ (jointSingle2 jointState) +
      Sᵥₙ (jointSingle3 jointState) - 2 * Sᵥₙ jointState.traceRight - Sᵥₙ jointState =
        (1/2 : ℝ) * Real.log 2 := by
  rw [joint_singles.1, joint_singles.2.1, joint_singles.2.2,
    jointRecord_entropy, system_entropy, joint_entropy]
  ring

theorem conditional_total_correlation_pos :
    0 < Sᵥₙ (jointSingle jointState) + Sᵥₙ (jointSingle2 jointState) +
      Sᵥₙ (jointSingle3 jointState) - 2 * Sᵥₙ jointState.traceRight - Sᵥₙ jointState := by
  rw [conditional_total_correlation]
  exact mul_pos (by norm_num) (Real.log_pos (by norm_num))

/-- The triple carries a strictly positive conditional correlation missed by pair tests. -/
theorem triple_entropy_gap :
    3 * Sᵥₙ recordState - Sᵥₙ parityState = Real.log 2 ∧ 0 < Real.log 2 := by
  constructor
  · rw [record_entropy, parity_entropy]; ring
  · exact Real.log_pos (by norm_num)

#check jointState
#check parity_not_product
assert_pure_kernel parity_pair12
assert_pure_kernel parity_pair13
assert_pure_kernel parity_pair23
assert_pure_kernel parity_not_product
assert_pure_kernel joint_blocks
assert_pure_kernel joint_traceDistance_pos
assert_pure_kernel record_readout
assert_pure_kernel zero_readout
assert_pure_kernel records_orthogonal
assert_pure_kernel parity_entropy
assert_pure_kernel record_entropy
assert_pure_kernel conditional_pairs
assert_pure_kernel joint_pair12
assert_pure_kernel joint_pair13
assert_pure_kernel joint_pair23
assert_pure_kernel reference_product
assert_pure_kernel conditional_singles
assert_pure_kernel local_readout
assert_pure_kernel joint_single
assert_pure_kernel system_entropy
assert_pure_kernel joint_entropy
assert_pure_kernel single_mutualInfo
assert_pure_kernel triple_entropy_gap
assert_pure_kernel joint_singles
assert_pure_kernel all_single_mutualInfo
assert_pure_kernel conditional_total_correlation
assert_pure_kernel conditional_pair_products
assert_pure_kernel conditional_total_correlation_pos
#print axioms parity_not_product
#print axioms joint_traceDistance_pos
#print axioms parity_entropy
#print axioms record_readout
#print axioms conditional_pair_products
#print axioms reference_product
#print axioms joint_singles
#print axioms all_single_mutualInfo
#print axioms conditional_total_correlation
#print axioms conditional_total_correlation_pos

end PhysProof.QuantumDarwinism.SpectrumBroadcastIndependenceBoundary
