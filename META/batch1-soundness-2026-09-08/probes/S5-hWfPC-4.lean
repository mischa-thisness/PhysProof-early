import PhysProof.Foundations.ItFromBit.TuringComplete

namespace S5Probe4
open PhysProof

/-! Local PUBLIC copy of the private helper at TuringComplete.lean:4232,
    verbatim, so the probe can rebuild `multiStepSimulation` outside the file. -/
theorem rmStep_none_of_valid_pc'
    (rm : RegisterMachine) (s : RMState rm.numRegisters)
    (hstep : rmStep rm s = none)
    (hpc : s.pc < rm.instructions.length)
    (hWfDec : ∀ (idx : Nat) (r target : Nat),
      rm.instructions[idx]? = some (RMInstruction.decBranch r target) →
      r < rm.numRegisters) :
    rm.instructions[s.pc] = .halt := by
  have hinstr := List.getElem?_eq_getElem hpc
  match h : rm.instructions[s.pc] with
  | .halt => rfl
  | .inc r =>
    exfalso
    have : rmStep rm s = some ⟨s.pc + 1, fun i =>
        if i.val = r then s.regs i + 1 else s.regs i⟩ := by
      unfold rmStep; rw [hinstr, h]
    rw [this] at hstep; cases hstep
  | .decBranch r target =>
    exfalso
    have hr : r < rm.numRegisters := by
      exact hWfDec s.pc r target (by rw [hinstr, h])
    have : rmStep rm s ≠ none := by
      unfold rmStep
      rw [hinstr]
      rw [h]
      simp only
      rw [dif_pos hr]
      split <;> exact fun h => by cases h
    exact this hstep

/-! ## The REPAIRED multiStepSimulation.

Only one binder changes: the unsatisfiable
`hWfPC : ∀ s, rmStep rm s = none → s.pc < rm.instructions.length`
becomes `hHaltPC : sₙ.pc < rm.instructions.length` — a statement about the
ACTUAL final state named by `hrun`, hence satisfiable.  The proof body is
verbatim except for the one `have hpc` line. -/
theorem multiStepSimulation'
    (rm : RegisterMachine)
    (s₀ : RMState rm.numRegisters)
    (fuel : Nat)
    (sₙ : RMState rm.numRegisters)
    (hrun : rmRun rm s₀ fuel = some sₙ)
    (hSmall : rm.instructions.length ≤ 256 := by omega)
    (hWfInc : ∀ (idx : Nat) (r : Nat),
      rm.instructions[idx]? = some (RMInstruction.inc r) →
      r < rm.numRegisters)
    (hHaltPC : sₙ.pc < rm.instructions.length)
    (hWfDec : ∀ (idx : Nat) (r target : Nat),
      rm.instructions[idx]? = some (RMInstruction.decBranch r target) →
      r < rm.numRegisters)
    (hRegsSmall : rmTraceSmall rm s₀ fuel) :
    ∃ (nSteps : Nat) (bfFinal : BFState),
      BFMultiStep nSteps
        ([.loop (compileLoopBody rm)], mkBFState rm.numRegisters s₀)
        ([], bfFinal) := by
  induction fuel generalizing s₀ with
  | zero =>
    simp [rmRun] at hrun
  | succ n ih =>
    unfold rmRun at hrun
    have hRegsSmall₀ : ∀ i, s₀.regs i < 256 := rmTraceSmall_head rm s₀ (n + 1) hRegsSmall
    match hstep : rmStep rm s₀ with
    | none =>
      rw [hstep] at hrun
      simp only [Option.some.injEq] at hrun
      have hcurrent : (mkBFState rm.numRegisters s₀).current ≠ 0 := by
        simp only [BFState.current, mkBFState, beq_self_eq_true, ↓reduceIte]
        decide
      -- THE ONE CHANGED LINE: hrun : s₀ = sₙ transports the final-state bound.
      have hpc : s₀.pc < rm.instructions.length := by rw [hrun]; exact hHaltPC
      have hhalt_instr := rmStep_none_of_valid_pc' rm s₀ hstep hpc hWfDec
      obtain ⟨nHalt, bfF, hHalt⟩ := haltSimulation_of_halt rm s₀ hpc hhalt_instr hSmall
      have hlistEq : compileLoopBody rm ++ [BFInstruction.loop (compileLoopBody rm)] ++ [] =
                     compileLoopBody rm ++ [BFInstruction.loop (compileLoopBody rm)] := by
        simp
      have hHalt' : BFMultiStep nHalt
          (compileLoopBody rm ++ [BFInstruction.loop (compileLoopBody rm)] ++ [],
           mkBFState rm.numRegisters s₀)
          ([], bfF) := by rw [hlistEq]; exact hHalt
      refine ⟨1 + nHalt, bfF, ?_⟩
      exact bfMultiStep_trans
        (BFMultiStep.step 0 _ _ _ (BFStep.loop_nonzero _ _ _ hcurrent) (BFMultiStep.refl _))
        hHalt'
    | some s₁ =>
      rw [hstep] at hrun
      have hsmall_s₁ : rmTraceSmall rm s₁ n :=
        rmTraceSmall_tail rm s₀ s₁ n hRegsSmall hstep
      obtain ⟨nRest, bfFinalRest, hRest⟩ := ih s₁ hrun hsmall_s₁
      obtain ⟨nStep, _, hStep⟩ := singleStepSimulation rm s₀ s₁ hstep hSmall
        (fun r hr => hWfInc s₀.pc r hr) hRegsSmall₀
      have hcurrent : (mkBFState rm.numRegisters s₀).current ≠ 0 := by
        simp only [BFState.current, mkBFState, beq_self_eq_true, ↓reduceIte]
        decide
      have hlistEq : compileLoopBody rm ++ [BFInstruction.loop (compileLoopBody rm)] ++ [] =
                     compileLoopBody rm ++ [BFInstruction.loop (compileLoopBody rm)] := by
        simp
      have hStep' : BFMultiStep nStep
          (compileLoopBody rm ++ [BFInstruction.loop (compileLoopBody rm)] ++ [],
           mkBFState rm.numRegisters s₀)
          ([BFInstruction.loop (compileLoopBody rm)], mkBFState rm.numRegisters s₁) := by
        rw [hlistEq]; exact hStep
      have htotal : 1 + (nStep + nRest) = 1 + nStep + nRest := by omega
      refine ⟨1 + nStep + nRest, bfFinalRest, htotal ▸ ?_⟩
      exact bfMultiStep_trans
        (BFMultiStep.step 0 _ _ _ (BFStep.loop_nonzero _ _ _ hcurrent) (BFMultiStep.refl _))
        (bfMultiStep_trans hStep' hRest)

/-! ## The REPAIRED headline, body verbatim. -/
theorem brainfuck_simulates_register_machine_from_zero'
    (rm : RegisterMachine)
    (fuel : Nat)
    (sₙ : RMState rm.numRegisters)
    (hrun : rmRun rm (rmInitialState rm.numRegisters) fuel = some sₙ)
    (hSmall : rm.instructions.length ≤ 256 := by omega)
    (hWfInc : ∀ (idx : Nat) (r : Nat),
      rm.instructions[idx]? = some (RMInstruction.inc r) →
      r < rm.numRegisters)
    (hHaltPC : sₙ.pc < rm.instructions.length)
    (hWfDec : ∀ (idx : Nat) (r target : Nat),
      rm.instructions[idx]? = some (RMInstruction.decBranch r target) →
      r < rm.numRegisters)
    (hTraceSmall : rmTraceSmall rm (rmInitialState rm.numRegisters) fuel) :
    ∃ (n : Nat) (bfFinal : BFState),
      BFMultiStep n (compile rm, BFState.initial []) ([], bfFinal) := by
  rw [compile_eq]
  have hincStep : BFStep
    ([.increment, .loop (compileLoopBody rm)], BFState.initial [])
    ([.loop (compileLoopBody rm)],
     (BFState.initial []).write ((BFState.initial []).current + 1)) :=
    BFStep.increment [.loop (compileLoopBody rm)] (BFState.initial [])
  have hstateEq := initialBFState_eq_mkBFState_zero rm.numRegisters
  obtain ⟨nLoop, bfF, hLoop⟩ :=
    multiStepSimulation' rm (rmInitialState rm.numRegisters) fuel sₙ hrun hSmall
      hWfInc hHaltPC hWfDec hTraceSmall
  refine ⟨1 + nLoop, bfF, ?_⟩
  exact bfMultiStep_trans
    (BFMultiStep.step 0 _ _ _ hincStep (BFMultiStep.refl _))
    (hstateEq ▸ hLoop)


/-! ### (a) The proposed replacement hypothesis is SATISFIABLE. -/

/-- Trivial witness: a one-instruction machine that halts at pc = 0. -/
def rmH : RegisterMachine := ⟨[RMInstruction.halt], 1⟩

example : rmRun rmH (rmInitialState 1) 1 = some (rmInitialState 1) := rfl
example : (rmInitialState 1).pc < rmH.instructions.length := by decide

/-- Non-trivial witness: a machine whose `decBranch` actually JUMPS
    (register 0 is zero, so control transfers to target 1), then halts. -/
def rmJ : RegisterMachine := ⟨[RMInstruction.decBranch 0 1, RMInstruction.halt], 1⟩

def sJ : RMState 1 := { (rmInitialState 1) with pc := 1 }

example : rmStep rmJ (rmInitialState 1) = some sJ := rfl
example : rmRun rmJ (rmInitialState 1) 2 = some sJ := rfl
example : sJ.pc < rmJ.instructions.length := by decide

/-! ### (b) The REPAIRED headline is non-vacuous: it fires on `rmJ`. -/

theorem rmJ_hWfInc : ∀ (idx r : Nat),
    rmJ.instructions[idx]? = some (RMInstruction.inc r) → r < rmJ.numRegisters := by
  intro idx r h
  match idx with
  | 0 => simp [rmJ] at h
  | 1 => simp [rmJ] at h
  | (n + 2) => simp [rmJ] at h

theorem rmJ_hWfDec : ∀ (idx r target : Nat),
    rmJ.instructions[idx]? = some (RMInstruction.decBranch r target) →
      r < rmJ.numRegisters := by
  intro idx r target h
  match idx with
  | 0 => simp [rmJ] at h ⊢; omega
  | 1 => simp [rmJ] at h
  | (n + 2) => simp [rmJ] at h

theorem rmJ_trace : rmTraceSmall rmJ (rmInitialState 1) 2 :=
  ⟨fun _ => by show (0:Nat) < 256; decide, ⟨fun _ => by show (0:Nat) < 256; decide, trivial⟩⟩

/-- The OLD hypothesis cannot be supplied for `rmJ` (it cannot be supplied
    for anything); the NEW one can, and every other hypothesis of the
    headline is dischargeable, so the repaired theorem has a real instance. -/
example : True := by
  -- all five side conditions of the repaired headline, at rmJ:
  have h1 : rmRun rmJ (rmInitialState 1) 2 = some sJ := rfl
  have h2 : rmJ.instructions.length ≤ 256 := by decide
  have h3 := rmJ_hWfInc
  have h4 : sJ.pc < rmJ.instructions.length := by decide
  have h5 := rmJ_hWfDec
  have h6 := rmJ_trace
  trivial



/-! ### END-TO-END: the repaired headline actually FIRES and yields the
    real conclusion "the compiled BF program halts" for `rmJ`. -/
theorem rmJ_bf_halts :
    ∃ (n : Nat) (bfFinal : BFState),
      BFMultiStep n (compile rmJ, BFState.initial []) ([], bfFinal) :=
  brainfuck_simulates_register_machine_from_zero' rmJ 2 sJ rfl (by decide)
    rmJ_hWfInc (by decide) rmJ_hWfDec rmJ_trace

#print axioms multiStepSimulation'
#print axioms brainfuck_simulates_register_machine_from_zero'
#print axioms rmJ_bf_halts

end S5Probe4
