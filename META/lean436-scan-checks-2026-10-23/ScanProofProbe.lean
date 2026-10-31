import PhysProof.Foundations.ItFromBit.GapCorrectnessStructureNative
import Mathlib.Util.AssertNoSorry
set_option autoImplicit false
set_option maxRecDepth 100000
namespace PhysProof

theorem BFState.eq_of_all_eq (s1 s2 : BFState)
    (htape : s1.tape = s2.tape) (hptr : s1.pointer = s2.pointer)
    (hinp : s1.inputBuf = s2.inputBuf) (hout : s1.outputBuf = s2.outputBuf) :
    s1 = s2 := by
  cases s1; cases s2; simp at *; exact ⟨htape, hptr, hinp, hout⟩

def mkBitmapScanState (c8 c9 c10 : UInt8) (counter : UInt8)
    (inp : List UInt8) : BFState :=
  { tape := fun j =>
      if j == 8 then c8 else if j == 9 then c9
      else if j == 10 then c10 else if j == 11 then (0 : UInt8)
      else if j == 12 then (0 : UInt8) else if j == 13 then counter
      else 0,
    pointer := 13,
    inputBuf := inp,
    outputBuf := [] }

private theorem bfExecOne_noInput_preserves_inputBuf
    (prog : List BFInstruction) (s : BFState)
    (hnoInput : BFProg.noInput prog) (hne : prog ≠ [])
    (p' : List BFInstruction) (s' : BFState)
    (hexec : bfExecOne prog s = some (p', s')) :
    s'.inputBuf = s.inputBuf := by
  obtain ⟨instr, rest, rfl⟩ : ∃ i is, prog = i :: is := by
    cases prog with | nil => exact absurd rfl hne | cons i is => exact ⟨i, is, rfl⟩
  have hInstr := hnoInput instr (List.mem_cons_self ..)
  cases instr with
  | moveRight => simp [bfExecOne] at hexec; rw [← hexec.2]
  | moveLeft => simp [bfExecOne] at hexec; rw [← hexec.2]
  | increment => simp [bfExecOne] at hexec; rw [← hexec.2]; simp [BFState.write]
  | decrement => simp [bfExecOne] at hexec; rw [← hexec.2]; simp [BFState.write]
  | output => simp [bfExecOne] at hexec; rw [← hexec.2]
  | input => exact absurd hInstr (by simp [BFInstruction.noInput])
  | loop body =>
    cases hzero : s.current == 0 <;>
      simp [bfExecOne, hzero] at hexec <;> rw [← hexec.2]

def scanBodyPrefix : List BFInstruction :=
  [.decrement, .moveLeft, .input]

theorem scanBodyPrefix_run (c8 c9 c10 counter : UInt8) (v : UInt8)
    (rest : List UInt8) (hctr : counter ≠ 0) :
    bfRun scanBodyPrefix (mkBitmapScanState c8 c9 c10 counter (v :: rest)) 3 =
      some { tape := fun j =>
               if j == 8 then c8 else if j == 9 then c9
               else if j == 10 then c10 else if j == 11 then (0 : UInt8)
               else if j == 12 then v else if j == 13 then (counter - 1)
               else 0,
             pointer := 12,
             inputBuf := rest,
             outputBuf := [] } := by
  -- Decompose 3-step execution via bfRun_succ_exec
  unfold scanBodyPrefix
  -- Step 1: .decrement at pointer 13 → tape[13] := counter - 1
  rw [show (3 : Nat) = 2 + 1 from rfl,
      bfRun_succ_exec _ _ 2 _ _ rfl]
  -- Step 2: .moveLeft → pointer := 12
  rw [show (2 : Nat) = 1 + 1 from rfl,
      bfRun_succ_exec _ _ 1 _ _ rfl]
  -- Step 3: .input reads v from inputBuf → tape[12] := v, inputBuf := rest
  rw [show (1 : Nat) = 0 + 1 from rfl,
      bfRun_succ_exec _ _ 0 _ _ rfl]
  -- bfRun [] finalState 0 = some finalState, then reduce some X = some Y to X = Y
  simp only [bfRun, List.isEmpty, ite_true, Option.some.injEq]
  apply BFState.eq_of_all_eq
  · -- tape: nested writes at 12, 13 over mkBitmapScanState
    funext j
    simp only [BFState.write, BFState.current, mkBitmapScanState, beq_iff_eq]
    -- The computed tape has writes at 12, 13 wrapping the original;
    -- the expected tape has a flat if-chain. Both agree pointwise.
    split_ifs <;> simp_all
  · -- pointer = 12
    simp [BFState.write, mkBitmapScanState]
  · -- inputBuf = rest
    simp [BFState.write, mkBitmapScanState]
  · -- outputBuf = []
    simp [BFState.write, mkBitmapScanState]

assert_no_sorry bfExecOne_noInput_preserves_inputBuf
assert_no_sorry scanBodyPrefix_run
end PhysProof
