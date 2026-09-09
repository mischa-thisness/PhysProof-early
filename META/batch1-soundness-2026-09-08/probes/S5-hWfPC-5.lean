import PhysProof.Foundations.ItFromBit.TuringComplete

namespace S5Probe5
open PhysProof

/-- Program-level well-formedness: no instruction can transfer control out
    of the instruction list.  (`halt` is then the only way to stop.) -/
def RMPCClosed (rm : RegisterMachine) : Prop :=
  ∀ (idx : Nat) (i : RMInstruction), rm.instructions[idx]? = some i →
    (∀ r, i = RMInstruction.inc r → idx + 1 < rm.instructions.length) ∧
    (∀ r t, i = RMInstruction.decBranch r t →
      idx + 1 < rm.instructions.length ∧ t < rm.instructions.length)

theorem rmStep_pc_lt (rm : RegisterMachine) (hwf : RMPCClosed rm)
    (s s' : RMState rm.numRegisters)
    (hpc : s.pc < rm.instructions.length)
    (hstep : rmStep rm s = some s') :
    s'.pc < rm.instructions.length := by
  have hinstr := List.getElem?_eq_getElem hpc
  match h : rm.instructions[s.pc] with
  | .halt =>
    exfalso
    unfold rmStep at hstep; rw [hinstr, h] at hstep; cases hstep
  | .inc r =>
    have hbound := (hwf s.pc (RMInstruction.inc r) (by rw [hinstr, h])).1 r rfl
    unfold rmStep at hstep; rw [hinstr, h] at hstep
    injection hstep with he
    have hpc' : s'.pc = s.pc + 1 := by rw [← he]
    rw [hpc']; exact hbound
  | .decBranch r t =>
    have hb := (hwf s.pc (RMInstruction.decBranch r t) (by rw [hinstr, h])).2 r t rfl
    unfold rmStep at hstep; rw [hinstr, h] at hstep
    simp only at hstep
    by_cases hr : r < rm.numRegisters
    · rw [dif_pos hr] at hstep
      by_cases hpos : s.regs ⟨r, hr⟩ > 0
      · rw [if_pos hpos] at hstep
        injection hstep with he
        have hpc' : s'.pc = s.pc + 1 := by rw [← he]
        rw [hpc']; exact hb.1
      · rw [if_neg hpos] at hstep
        injection hstep with he
        have hpc' : s'.pc = t := by rw [← he]
        rw [hpc']; exact hb.2
    · exfalso; rw [dif_neg hr] at hstep; cases hstep

theorem rmRun_pc_lt (rm : RegisterMachine) (hwf : RMPCClosed rm) :
    ∀ (fuel : Nat) (s sₙ : RMState rm.numRegisters),
      s.pc < rm.instructions.length →
      rmRun rm s fuel = some sₙ → sₙ.pc < rm.instructions.length := by
  intro fuel
  induction fuel with
  | zero => intro s sₙ _ h; simp [rmRun] at h
  | succ n ih =>
    intro s sₙ hpc h
    unfold rmRun at h
    match hstep : rmStep rm s with
    | none =>
      rw [hstep] at h
      simp only [Option.some.injEq] at h
      rw [← h]; exact hpc
    | some s₁ =>
      rw [hstep] at h
      exact ih s₁ sₙ (rmStep_pc_lt rm hwf s s₁ hpc hstep) h

/-- Witness: `RMPCClosed` is satisfiable by a machine that does real work. -/
def rmJ : RegisterMachine := ⟨[RMInstruction.decBranch 0 1, RMInstruction.halt], 1⟩

theorem rmJ_pcClosed : RMPCClosed rmJ := by
  intro idx i h
  match idx with
  | 0 =>
    have hi : i = RMInstruction.decBranch 0 1 := by simpa [rmJ] using h.symm
    subst hi
    constructor
    · intro r hc
      exact absurd hc (by simp)
    · intro r t heq
      injection heq with h1 h2
      subst h1; subst h2
      exact ⟨by simp [rmJ], by simp [rmJ]⟩
  | 1 =>
    have hi : i = RMInstruction.halt := by simpa [rmJ] using h.symm
    subst hi
    constructor
    · intro r hc
      exact absurd hc (by simp)
    · intro r t hc
      exact absurd hc (by simp)
  | (n + 2) => simp [rmJ] at h

#print axioms rmStep_pc_lt
#print axioms rmRun_pc_lt
#print axioms rmJ_pcClosed

end S5Probe5
