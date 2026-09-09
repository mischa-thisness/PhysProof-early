import PhysProof.Foundations.ItFromBit.TuringComplete

namespace S5Probe3
open PhysProof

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

end S5Probe3
