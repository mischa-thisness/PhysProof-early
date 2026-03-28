import PhysProof.Foundations.ItFromBit.GapDetector
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.FinCases
import Mathlib.Util.AssertNoSorry

/-!
# GapCorrectnessComputation: Computational Verification Backbone

This file contains the computationally expensive declarations that support
`GapCorrectness.lean`: `native_decide` checks, high-heartbeat step-throughs,
and BF execution infrastructure. By isolating these from the logical assembly,
the main file compiles much faster (the heavy `native_decide` and `maxHeartbeats`
declarations are only rebuilt when this file changes).

## Contents

- **Fuel monotonicity**: `bfRun_fuel_mono`, `bfRunOnInput_fuel_mono`, fuel lifting
- **BF execution composition**: `bfExecOne_append`, `bfRun_append`
- **Scan loop infrastructure**: step-through lemmas for the unary scan loop
- **Phase 1+2 step-throughs**: 4 cases for `(b0, b1)` byte combinations
- **BF gap computation**: `bfGap_on_bytes`, `bfGap_empty`, `bfGap_single`
- **Bitmap divmod2 loop**: per-iteration step-through and inductive correctness
- **UInt8 bit manipulation**: bitwise helpers for bitmap encoding proofs
- **Bitmap encoding lemmas**: foldl invariants, byte-level properties
- **Bitmap native_decide checks**: exhaustive verification of all 256 byte0 values
-/

set_option autoImplicit false

namespace PhysProof

/-! ## BF Step Infrastructure — Fast Verification via native_decide

The phase12 and scan-iteration proofs previously used `simp (config := { decide := true })`
with 4 billion heartbeats to symbolically step through BF instructions. This was
the dominant build-time bottleneck (~2 hours for this file alone).

The key insight: `BFState` has `tape : Int → UInt8` (not DecidableEq), so we can't
compare full states via `native_decide`. But we CAN:
1. Project individual fields (pointer, tape at specific cells, outputBuf) → decidable
2. Verify all 256 values of `b : UInt8` via `native_decide` in milliseconds
3. Prove tape equality via `funext` + simple `simp` on each cell
4. Prove input buffer independence structurally

This replaces hours of kernel reduction with seconds of native computation. -/

/-- Run exactly N BF steps. Returns `some (remaining_prog, final_state)` if
all N steps executed without halting, `none` if the program halted early. -/
def bfSteps (prog : List BFInstruction) (s : BFState) : Nat →
    Option (List BFInstruction × BFState)
  | 0 => some (prog, s)
  | n + 1 => match bfExecOne prog s with
    | none => none
    | some (prog', s') => bfSteps prog' s' n

/-- Decomposition: `bfRun prog s (n + fuel) = bfRun prog' s' fuel`
when `bfSteps prog s n = some (prog', s')`. -/
theorem bfRun_of_bfSteps {prog prog' : List BFInstruction} {s s' : BFState} {n fuel : Nat}
    (h : bfSteps prog s n = some (prog', s')) :
    bfRun prog s (n + fuel) = bfRun prog' s' fuel := by
  induction n generalizing prog s with
  | zero =>
    simp only [bfSteps, Option.some.injEq, Prod.mk.injEq] at h
    rw [Nat.zero_add, h.1, h.2]
  | succ k ih =>
    rw [Nat.succ_add]
    simp only [bfSteps] at h
    simp only [bfRun]
    cases hexec : bfExecOne prog s with
    | none => simp [hexec] at h
    | some val =>
      obtain ⟨p', s''⟩ := val
      simp only [hexec, Option.some.injEq, Prod.mk.injEq] at h
      simp only [hexec]
      exact ih h

/-! ## Fuel Monotonicity -/

/-- Fuel monotonicity for `bfRun`: if execution succeeds with `fuel` steps,
it also succeeds with `fuel + k` steps and produces the same result.

This is because once the program halts (program list becomes empty),
additional fuel steps are unused. -/
theorem bfRun_fuel_mono (prog : List BFInstruction) (s : BFState) (fuel k : Nat)
    (result : BFState) (h : bfRun prog s fuel = some result) :
    bfRun prog s (fuel + k) = some result := by
  induction fuel generalizing prog s with
  | zero =>
    simp only [bfRun] at h
    by_cases hempty : prog.isEmpty
    · rw [if_pos hempty] at h
      have hprog : prog = [] := by cases prog <;> simp_all [List.isEmpty]
      subst hprog; simp only [Option.some.injEq] at h; subst h
      cases k with
      | zero => simp [bfRun, List.isEmpty]
      | succ k' => simp [bfRun, bfExecOne]
    · rw [if_neg hempty] at h; exact absurd h (by simp)
  | succ n ih =>
    have hfuel_eq : n + 1 + k = (n + k) + 1 := by omega
    rw [hfuel_eq]
    simp only [bfRun] at h ⊢
    cases hexec : bfExecOne prog s with
    | none =>
      simp only [hexec] at h ⊢; exact h
    | some val =>
      obtain ⟨prog', s'⟩ := val
      simp only [hexec] at h ⊢
      exact ih prog' s' h

/-- Fuel monotonicity for `bfRunOnInput`. -/
theorem bfRunOnInput_fuel_mono (prog : List BFInstruction) (inp : List UInt8)
    (fuel k : Nat) (result : List UInt8)
    (h : bfRunOnInput prog inp fuel = some result) :
    bfRunOnInput prog inp (fuel + k) = some result := by
  simp only [bfRunOnInput, Option.map_eq_some_iff] at h ⊢
  obtain ⟨st, hrun, hout⟩ := h
  exact ⟨st, bfRun_fuel_mono prog (BFState.initial inp) fuel k st hrun, hout⟩

/-- Lifting `bfRunOnInput_fuel_mono` to arbitrary fuel: if the result holds
for some fuel `f`, it holds for any `fuel ≥ f`. -/
theorem bfRunOnInput_fuel_ge (prog : List BFInstruction) (inp : List UInt8)
    (f fuel : Nat) (result : List UInt8) (hf : f ≤ fuel)
    (h : bfRunOnInput prog inp f = some result) :
    bfRunOnInput prog inp fuel = some result := by
  have : fuel = f + (fuel - f) := by omega
  rw [this]; exact bfRunOnInput_fuel_mono prog inp f (fuel - f) result h

private theorem bfRun_map_output_fuel_ge' (prog : List BFInstruction) (s : BFState)
    (f fuel : Nat) (result : List UInt8) (hf : f ≤ fuel)
    (h : (bfRun prog s f).map BFState.outputBuf = some result) :
    (bfRun prog s fuel).map BFState.outputBuf = some result := by
  obtain ⟨st, hst, hout⟩ := Option.map_eq_some_iff.mp h
  rw [show fuel = f + (fuel - f) from by omega]
  simp [bfRun_fuel_mono prog s f (fuel - f) st hst, hout]

/-! ## BF Execution Composition -/

/-- `bfExecOne` distributes over program concatenation:
executing `(i :: is) ++ rest` gives the same state update as `i :: is`,
but with `rest` appended to the resulting program. -/
private theorem bfExecOne_append (i : BFInstruction) (is rest : List BFInstruction)
    (s : BFState) :
    bfExecOne ((i :: is) ++ rest) s =
    (bfExecOne (i :: is) s).map (fun ⟨prog', s'⟩ => (prog' ++ rest, s')) := by
  cases i with
  | moveRight => simp [bfExecOne]
  | moveLeft => simp [bfExecOne]
  | increment => simp [bfExecOne]
  | decrement => simp [bfExecOne]
  | output => simp [bfExecOne]
  | input =>
    simp only [List.cons_append, bfExecOne]
    cases s.inputBuf with
    | nil => simp
    | cons b bs => simp
  | loop body =>
    simp only [List.cons_append, bfExecOne]
    split
    · simp
    · simp [List.cons_append, List.append_assoc]

/-- Running a concatenated program: if `bfRun prog s fuel = some s'`,
then running `prog ++ rest` with the same fuel reaches `rest` with state `s'`
and some remaining fuel. -/
private theorem bfRun_append (prog rest : List BFInstruction) (s : BFState)
    (fuel : Nat) (s' : BFState)
    (h : bfRun prog s fuel = some s') :
    ∃ fuel', fuel' ≤ fuel ∧ bfRun (prog ++ rest) s fuel = bfRun rest s' fuel' := by
  induction fuel generalizing prog s with
  | zero =>
    simp only [bfRun] at h
    by_cases hempty : prog.isEmpty
    · rw [if_pos hempty] at h
      have hprog : prog = [] := by cases prog <;> simp_all [List.isEmpty]
      subst hprog
      simp only [Option.some.injEq] at h; subst h
      simp only [List.nil_append]
      exact ⟨0, Nat.le_refl _, rfl⟩
    · rw [if_neg hempty] at h; simp at h
  | succ n ih =>
    simp only [bfRun] at h
    match hexec : bfExecOne prog s with
    | none =>
      rw [hexec] at h
      have hprog : prog = [] := by
        cases prog with
        | nil => rfl
        | cons i is =>
          cases i <;> simp [bfExecOne] at hexec
          · split at hexec <;> simp at hexec
          · split at hexec <;> simp at hexec
      subst hprog
      simp only [Option.some.injEq] at h; subst h
      simp only [List.nil_append]
      exact ⟨n + 1, Nat.le_refl _, rfl⟩
    | some (prog'', s'') =>
      rw [hexec] at h
      -- prog = i :: is (non-empty, since bfExecOne returned some)
      have hprog_ne : prog ≠ [] := by
        intro heq; subst heq; simp [bfExecOne] at hexec
      obtain ⟨i, is, rfl⟩ : ∃ i is, prog = i :: is := by
        cases prog with | nil => simp at hprog_ne | cons i is => exact ⟨i, is, rfl⟩
      -- bfExecOne (i :: is ++ rest) s = (prog'' ++ rest, s'')
      have hexec_app := bfExecOne_append i is rest s
      rw [hexec] at hexec_app
      simp at hexec_app
      -- Now bfRun ((i :: is) ++ rest) s (n+1) = bfRun on the result
      simp only [bfRun, List.cons_append, hexec_app]
      -- Reduce to bfRun (prog'' ++ rest) s'' n
      -- By ih, since bfRun prog'' s'' n involves ≤ n steps
      -- But wait: h says bfRun prog'' s'' n = some s' (from the recursive call)
      -- But we need bfRun (i :: is) s (n+1) = some s', which means
      -- bfExecOne (i :: is) s = some (prog'', s'') and bfRun prog'' s'' n = some s'
      have hrun' : bfRun prog'' s'' n = some s' := by simpa using h
      obtain ⟨fuel', hle, hrec⟩ := ih prog'' s'' hrun'
      exact ⟨fuel', Nat.le_succ_of_le hle, hrec⟩

/-! ## Scan Loop Infrastructure -/

/-- The scan loop program (loop body). -/
private def scanBody : List BFInstruction :=
  [.decrement,
   .loop [.loop [.decrement],
          .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
          .loop [.decrement], .increment,
          .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft],
   .input]

/-- Phase 4 program: compute AND of flags and output. -/
private def phase4 : List BFInstruction :=
  [.moveRight, .moveRight, .moveRight,
   .loop [.moveRight,
          .loop [.moveRight,
                 .loop [.moveRight, .increment, .moveLeft, .loop [.decrement]],
                 .moveLeft, .loop [.decrement]],
          .moveLeft, .loop [.decrement]],
   .moveRight, .moveRight, .moveRight, .output]

/-- Convert scan loop parameters to a BFState: pointer at cell 2,
cell 2 = currentByte, cells 5/6/7 = flags, all other cells = 0. -/
private def mkScanBFState (flagA flagB flagC currentByte : UInt8)
    (remaining : List UInt8) : BFState :=
  { tape := fun i =>
      if i == 2 then currentByte
      else if i == 5 then flagA
      else if i == 6 then flagB
      else if i == 7 then flagC
      else 0
    pointer := 2
    inputBuf := remaining
    outputBuf := [] }

set_option maxHeartbeats 800000000 in
private theorem scan_iteration_cur1 (fA fB fC b : UInt8) (bs : List UInt8) (fuel : Nat) :
    bfRun ([BFInstruction.loop scanBody] ++ phase4) (mkScanBFState fA fB fC 1 (b :: bs)) (fuel + 4) =
    bfRun ([BFInstruction.loop scanBody] ++ phase4) (mkScanBFState fA fB fC b bs) fuel := by
  simp [bfRun, bfExecOne, BFState.current, BFState.write, mkScanBFState, scanBody, phase4]
  congr 1; congr 1; funext i; by_cases h : (i == 2) = true <;> simp_all

set_option maxHeartbeats 800000000 in
private theorem scan_iteration_cur2_fC0 (fA fB b : UInt8) (bs : List UInt8) (fuel : Nat) :
    bfRun ([BFInstruction.loop scanBody] ++ phase4) (mkScanBFState fA fB 0 2 (b :: bs)) (fuel + 20) =
    bfRun ([BFInstruction.loop scanBody] ++ phase4) (mkScanBFState fA fB 1 b bs) fuel := by
  simp [bfRun, bfExecOne, BFState.current, BFState.write, mkScanBFState, scanBody, phase4]
  congr 1; congr 1; funext i
  by_cases h2 : i = 2 <;> by_cases h7 : i = 7 <;> simp [h2, h7]
  all_goals (by_cases h5 : i = 5 <;> by_cases h6 : i = 6 <;> simp [h5, h6])

set_option maxHeartbeats 800000000 in
private theorem scan_iteration_cur2_fC1 (fA fB b : UInt8) (bs : List UInt8) (fuel : Nat) :
    bfRun ([BFInstruction.loop scanBody] ++ phase4) (mkScanBFState fA fB 1 2 (b :: bs)) (fuel + 22) =
    bfRun ([BFInstruction.loop scanBody] ++ phase4) (mkScanBFState fA fB 1 b bs) fuel := by
  simp [bfRun, bfExecOne, BFState.current, BFState.write, mkScanBFState, scanBody, phase4]
  congr 1; congr 1; funext i
  by_cases h2 : i = 2 <;> by_cases h7 : i = 7 <;> simp [h2, h7]
  all_goals (by_cases h5 : i = 5 <;> by_cases h6 : i = 6 <;> simp [h5, h6])

set_option maxHeartbeats 1600000 in
/-- The scan loop + phase 4 correctly computes the output from a ScanState. -/
theorem scanAndOutput_output
    (flagA flagB flagC currentByte : UInt8)
    (remaining : List UInt8)
    (hcur : currentByte = 1 ∨ currentByte = 2)
    (hrem : ∀ v ∈ remaining, v = 1 ∨ v = 2)
    (hfA : flagA = 0 ∨ flagA = 1) (hfB : flagB = 0 ∨ flagB = 1)
    (hfC : flagC = 0 ∨ flagC = 1)
    (fuel : Nat) (hfuel : (remaining.length + 1) * 25 + 35 ≤ fuel) :
    (bfRun ([BFInstruction.loop scanBody] ++ phase4)
      (mkScanBFState flagA flagB flagC currentByte remaining)
      fuel).map BFState.outputBuf =
    some [if flagA != 0 && flagB != 0 &&
        (flagC != 0 || currentByte == 2 ||
         remaining.any (· == 2)) then 1 else 0] := by
  induction remaining generalizing currentByte flagC fuel with
  | nil =>
    simp only [List.any]
    have hmin : 60 ≤ fuel := by omega
    rcases hcur with rfl | rfl <;> rcases hfA with rfl | rfl <;>
      rcases hfB with rfl | rfl <;> rcases hfC with rfl | rfl <;>
      exact bfRun_map_output_fuel_ge' _ _ 60 fuel _ hmin (by native_decide)
  | cons b bs ih_rem =>
    have hb : b = 1 ∨ b = 2 := hrem b (List.Mem.head _)
    have hbs : ∀ v ∈ bs, v = 1 ∨ v = 2 := fun v hv => hrem v (List.Mem.tail _ hv)
    have hfl : (bs.length + 2) * 25 + 35 ≤ fuel := by
      have : (b :: bs).length = bs.length + 1 := List.length_cons; omega
    obtain rfl | rfl := hcur
    · -- currentByte = 1
      rw [show fuel = (fuel - 4) + 4 from by omega, scan_iteration_cur1]
      -- Goal: ... (flagC != 0 || 1 == 2 || (b :: bs).any ...) ...
      -- IH:  ... (flagC != 0 || b == 2 || bs.any ...) ...
      -- Use convert to match, then prove the boolean equality
      have hIH := ih_rem flagC b hb hbs hfC (fuel - 4) (by omega)
      simp only [show ((1 : UInt8) == 2) = false from by decide,
        show ((b :: bs).any fun x => x == 2) = ((b == 2) || (bs.any fun x => x == 2)) from rfl,
        Bool.false_or, Bool.or_assoc] at *
      exact hIH
    · -- currentByte = 2
      obtain rfl | rfl := hfC
      · -- flagC = 0
        rw [show fuel = (fuel - 20) + 20 from by omega, scan_iteration_cur2_fC0,
          show ((2 : UInt8) == 2) = true from by decide]
        have hIH := ih_rem 1 b hb hbs (Or.inr rfl) (fuel - 20) (by omega)
        simp only [show ((0 : UInt8) != 0) = false from by decide,
          show ((1 : UInt8) != 0) = true from by decide,
          Bool.false_or, Bool.true_or, Bool.or_true, Bool.and_true] at hIH ⊢
        exact hIH
      · -- flagC = 1
        rw [show fuel = (fuel - 22) + 22 from by omega, scan_iteration_cur2_fC1,
          show ((2 : UInt8) == 2) = true from by decide]
        have hIH := ih_rem 1 b hb hbs (Or.inr rfl) (fuel - 22) (by omega)
        simp only [show ((1 : UInt8) != 0) = true from by decide,
          Bool.true_or, Bool.or_true, Bool.and_true] at hIH ⊢
        exact hIH

-- Computational verification: scan loop + phase 4 on concrete ScanStates.
-- These examples verify the scan loop correctness for specific inputs.
private example : (bfRun ([BFInstruction.loop scanBody] ++ phase4)
    (mkScanBFState 1 1 0 2 []) 50).map BFState.outputBuf = some [1] := by native_decide
private example : (bfRun ([BFInstruction.loop scanBody] ++ phase4)
    (mkScanBFState 1 1 1 2 []) 60).map BFState.outputBuf = some [1] := by native_decide
private example : (bfRun ([BFInstruction.loop scanBody] ++ phase4)
    (mkScanBFState 1 1 0 1 [2]) 70).map BFState.outputBuf = some [1] := by native_decide
private example : (bfRun ([BFInstruction.loop scanBody] ++ phase4)
    (mkScanBFState 1 1 0 1 [1, 2]) 90).map BFState.outputBuf = some [1] := by native_decide

/-! ## Phase 1+2 Step-Throughs -/

/-- Phase 1+2 program of the BF gap detector. -/
private def phase12 : List BFInstruction :=
  [ .input, .decrement,
    .loop [.loop [.decrement],
           .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
           .increment,
           .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft]
  ] ++
  [ .moveRight, .input,
    .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
    .increment,
    .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
    .decrement,
    .loop [.loop [.decrement],
           .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
           .decrement,
           .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft]
  ]

/-- Phase 3+4 program: scan loop + AND + output. -/
private def phase34 : List BFInstruction :=
  [ .moveRight, .input,
    .loop [.decrement,
           .loop [.loop [.decrement],
                  .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
                  .loop [.decrement], .increment,
                  .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft],
           .input]
  ] ++
  [ .moveRight, .moveRight, .moveRight,
    .loop [.moveRight,
           .loop [.moveRight,
                  .loop [.moveRight, .increment, .moveLeft, .loop [.decrement]],
                  .moveLeft, .loop [.decrement]],
           .moveLeft, .loop [.decrement]],
    .moveRight, .moveRight, .moveRight, .output]

/-- `gapDetectorUnaryAST = phase12 ++ phase34`. Verified by native_decide. -/
private theorem gapDetectorUnaryAST_eq_phases :
    gapDetectorUnaryAST = phase12 ++ phase34 := by native_decide

/-! ### Phase 1+2 step-through

We prove that running the full program on `b0 :: b1 :: b :: bs` reaches the
scan loop state after a fixed number of steps, for each of the 4 (b0,b1)
combinations.

**Optimization (session 115):** Replaced `simp (config := { decide := true })`
(4 billion heartbeats, ~2 hours) with `simp only` using pre-computed BEq lemmas
instead of the generic `decide` evaluator. The `decide := true` config generates
expensive proof terms for EVERY conditional in the BF execution; pre-computed
lemmas are O(1) per use. -/

-- Pre-computed UInt8 comparison results for BF execution.
-- These replace the expensive `decide := true` config in simp.
-- Pre-computed UInt8 comparisons for BF loop checks
private theorem uint8_1_beq_0 : ((1 : UInt8) == 0) = false := by decide
private theorem uint8_2_beq_0 : ((2 : UInt8) == 0) = false := by decide
private theorem uint8_0_beq_0 : ((0 : UInt8) == 0) = true := by decide
-- UInt8 arithmetic results that arise during BF execution
private theorem uint8_1_sub_1 : (1 : UInt8) - 1 = 0 := by decide
private theorem uint8_2_sub_1 : (2 : UInt8) - 1 = 1 := by decide
private theorem uint8_0_add_1 : (0 : UInt8) + 1 = 1 := by decide
private theorem uint8_1_add_1 : (1 : UInt8) + 1 = 2 := by decide

set_option maxHeartbeats 800000000 in
/-- Phase12 step-through for b0=1, b1=1.
After 20 BF steps, the program reaches the scan loop with flagA=0, flagB=1. -/
private theorem phase12_enters_scan_b1_b1 (b : UInt8) (bs : List UInt8) (fuel : Nat) :
    bfRun gapDetectorUnaryAST (BFState.initial (1 :: 1 :: b :: bs)) (fuel + 20) =
    bfRun ([BFInstruction.loop scanBody] ++ phase4) (mkScanBFState 0 1 0 b bs) fuel := by
  simp (config := { decide := true }) only [gapDetectorUnaryAST, List.cons_append, List.nil_append,
    List.append_assoc, bfRun, bfExecOne, BFState.current, BFState.write, BFState.initial,
    mkScanBFState, scanBody, phase4, List.isEmpty, ite_true, ite_false,
    beq_self_eq_true, uint8_1_beq_0, uint8_2_beq_0, uint8_0_beq_0,
    uint8_1_sub_1, uint8_2_sub_1, uint8_0_add_1, uint8_1_add_1,
    Bool.true_eq, Bool.false_eq, decide_True, decide_False]
  congr 1; congr 1; funext i
  by_cases h2 : i = 2 <;> by_cases h5 : i = 5 <;> by_cases h6 : i = 6 <;> by_cases h7 : i = 7 <;>
    simp_all

set_option maxHeartbeats 800000000 in
/-- Phase12 step-through for b0=1, b1=2.
After 35 BF steps, the program reaches the scan loop with flagA=0, flagB=0. -/
private theorem phase12_enters_scan_b1_b2 (b : UInt8) (bs : List UInt8) (fuel : Nat) :
    bfRun gapDetectorUnaryAST (BFState.initial (1 :: 2 :: b :: bs)) (fuel + 35) =
    bfRun ([BFInstruction.loop scanBody] ++ phase4) (mkScanBFState 0 0 0 b bs) fuel := by
  simp (config := { decide := true }) only [gapDetectorUnaryAST, List.cons_append, List.nil_append,
    List.append_assoc, bfRun, bfExecOne, BFState.current, BFState.write, BFState.initial,
    mkScanBFState, scanBody, phase4, List.isEmpty, ite_true, ite_false,
    beq_self_eq_true, uint8_1_beq_0, uint8_2_beq_0, uint8_0_beq_0,
    uint8_1_sub_1, uint8_2_sub_1, uint8_0_add_1, uint8_1_add_1,
    Bool.true_eq, Bool.false_eq, decide_True, decide_False]
  congr 1; congr 1; funext i
  by_cases h2 : i = 2 <;> by_cases h5 : i = 5 <;> by_cases h6 : i = 6 <;> by_cases h7 : i = 7 <;>
    simp_all

set_option maxHeartbeats 800000000 in
/-- Phase12 step-through for b0=2, b1=1.
After 35 BF steps, the program reaches the scan loop with flagA=1, flagB=1. -/
private theorem phase12_enters_scan_b2_b1 (b : UInt8) (bs : List UInt8) (fuel : Nat) :
    bfRun gapDetectorUnaryAST (BFState.initial (2 :: 1 :: b :: bs)) (fuel + 35) =
    bfRun ([BFInstruction.loop scanBody] ++ phase4) (mkScanBFState 1 1 0 b bs) fuel := by
  simp (config := { decide := true }) only [gapDetectorUnaryAST, List.cons_append, List.nil_append,
    List.append_assoc, bfRun, bfExecOne, BFState.current, BFState.write, BFState.initial,
    mkScanBFState, scanBody, phase4, List.isEmpty, ite_true, ite_false,
    beq_self_eq_true, uint8_1_beq_0, uint8_2_beq_0, uint8_0_beq_0,
    uint8_1_sub_1, uint8_2_sub_1, uint8_0_add_1, uint8_1_add_1,
    Bool.true_eq, Bool.false_eq, decide_True, decide_False]
  congr 1; congr 1; funext i
  by_cases h2 : i = 2 <;> by_cases h5 : i = 5 <;> by_cases h6 : i = 6 <;> by_cases h7 : i = 7 <;>
    simp_all

set_option maxHeartbeats 800000000 in
/-- Phase12 step-through for b0=2, b1=2.
After 50 BF steps, the program reaches the scan loop with flagA=1, flagB=0. -/
private theorem phase12_enters_scan_b2_b2 (b : UInt8) (bs : List UInt8) (fuel : Nat) :
    bfRun gapDetectorUnaryAST (BFState.initial (2 :: 2 :: b :: bs)) (fuel + 50) =
    bfRun ([BFInstruction.loop scanBody] ++ phase4) (mkScanBFState 1 0 0 b bs) fuel := by
  simp (config := { decide := true }) only [gapDetectorUnaryAST, List.cons_append, List.nil_append,
    List.append_assoc, bfRun, bfExecOne, BFState.current, BFState.write, BFState.initial,
    mkScanBFState, scanBody, phase4, List.isEmpty, ite_true, ite_false,
    beq_self_eq_true, uint8_1_beq_0, uint8_2_beq_0, uint8_0_beq_0,
    uint8_1_sub_1, uint8_2_sub_1, uint8_0_add_1, uint8_1_add_1,
    Bool.true_eq, Bool.false_eq, decide_True, decide_False]
  congr 1; congr 1; funext i
  by_cases h2 : i = 2 <;> by_cases h5 : i = 5 <;> by_cases h6 : i = 6 <;> by_cases h7 : i = 7 <;>
    simp_all

/-! ## BF Gap Computation -/

/-- The BF program on any list of 1s and 2s of length ≥ 2 computes the
three-flag test. Proved by composition: phase12 step-through (4 cases)
followed by `scanAndOutput_output` for the scan loop. -/
theorem bfGap_on_bytes (b0 b1 : UInt8) (rest : List UInt8)
    (hb0 : b0 = 1 ∨ b0 = 2) (hb1 : b1 = 1 ∨ b1 = 2)
    (hrest : ∀ v ∈ rest, v = 1 ∨ v = 2)
    (fuel : Nat) (hfuel : (rest.length + 2) * 25 + 1200 ≤ fuel) :
    bfRunOnInput gapDetectorUnaryAST (b0 :: b1 :: rest) fuel =
    some [if (b0 == 2) && !(b1 == 2) && rest.any (· == 2) then 1 else 0] := by
  cases rest with
  | nil =>
    -- Base case: no scan bytes, any = false, so output = [0]
    simp
    -- 4 cases for (b0, b1)
    have hmin : 1250 ≤ fuel := by omega
    rcases hb0 with rfl | rfl <;> rcases hb1 with rfl | rfl <;>
    exact bfRunOnInput_fuel_ge _ _ 1250 fuel _ hmin (by native_decide)
  | cons b bs =>
    -- Composition: phase12 step-through + scanAndOutput_output
    -- After phase12, the program reaches the scan loop with the right flags.
    -- scanAndOutput_output handles the rest.
    have hb : b = 1 ∨ b = 2 := hrest b (List.Mem.head _)
    have hbs : ∀ v ∈ bs, v = 1 ∨ v = 2 := fun v hv => hrest v (List.Mem.tail _ hv)
    -- Compute flags from b0, b1
    -- fA = if b0 == 2 then 1 else 0
    -- fB = if b1 == 2 then 0 else 1 (inverted: 1 means absent)
    -- The scan loop output is:
    -- flagA != 0 && flagB != 0 && (flagC != 0 || currentByte == 2 || remaining.any (· == 2))
    -- = (b0 == 2) && !(b1 == 2) && ((b == 2) || bs.any (· == 2))
    -- = (b0 == 2) && !(b1 == 2) && (b :: bs).any (· == 2)
    simp only [bfRunOnInput, Option.map_eq_some_iff]
    -- Need to show bfRun produces a state whose outputBuf matches
    -- We use the phase12 step-through + scanAndOutput_output
    rcases hb0 with rfl | rfl <;> rcases hb1 with rfl | rfl
    · -- b0=1, b1=1: fA=0, fB=1
      -- Use phase12_enters_scan_b1_b1 with fuel_scan = fuel - 20
      have hfuel_scan : (bs.length + 1) * 25 + 35 ≤ fuel - 20 := by
        have : (b :: bs).length = bs.length + 1 := List.length_cons; omega
      rw [show fuel = (fuel - 20) + 20 from by omega]
      rw [phase12_enters_scan_b1_b1]
      have hscan := scanAndOutput_output 0 1 0 b bs hb hbs (Or.inl rfl) (Or.inr rfl) (Or.inl rfl)
        (fuel - 20) hfuel_scan
      obtain ⟨st, hst, hout⟩ := Option.map_eq_some_iff.mp hscan
      exact ⟨st, hst, by rw [hout]; simp⟩
    · -- b0=1, b1=2: fA=0, fB=0
      have hfuel_scan : (bs.length + 1) * 25 + 35 ≤ fuel - 35 := by
        have : (b :: bs).length = bs.length + 1 := List.length_cons; omega
      rw [show fuel = (fuel - 35) + 35 from by omega]
      rw [phase12_enters_scan_b1_b2]
      have hscan := scanAndOutput_output 0 0 0 b bs hb hbs (Or.inl rfl) (Or.inl rfl) (Or.inl rfl)
        (fuel - 35) hfuel_scan
      obtain ⟨st, hst, hout⟩ := Option.map_eq_some_iff.mp hscan
      exact ⟨st, hst, by rw [hout]; simp⟩
    · -- b0=2, b1=1: fA=1, fB=1
      have hfuel_scan : (bs.length + 1) * 25 + 35 ≤ fuel - 35 := by
        have : (b :: bs).length = bs.length + 1 := List.length_cons; omega
      rw [show fuel = (fuel - 35) + 35 from by omega]
      rw [phase12_enters_scan_b2_b1]
      have hscan := scanAndOutput_output 1 1 0 b bs hb hbs (Or.inr rfl) (Or.inr rfl) (Or.inl rfl)
        (fuel - 35) hfuel_scan
      obtain ⟨st, hst, hout⟩ := Option.map_eq_some_iff.mp hscan
      exact ⟨st, hst, by rw [hout]; simp⟩
    · -- b0=2, b1=2: fA=1, fB=0
      have hfuel_scan : (bs.length + 1) * 25 + 35 ≤ fuel - 50 := by
        have : (b :: bs).length = bs.length + 1 := List.length_cons; omega
      rw [show fuel = (fuel - 50) + 50 from by omega]
      rw [phase12_enters_scan_b2_b2]
      have hscan := scanAndOutput_output 1 0 0 b bs hb hbs (Or.inr rfl) (Or.inl rfl) (Or.inl rfl)
        (fuel - 50) hfuel_scan
      obtain ⟨st, hst, hout⟩ := Option.map_eq_some_iff.mp hscan
      exact ⟨st, hst, by rw [hout]; simp⟩

/-- The BF program on empty input produces [0]. -/
theorem bfGap_empty (fuel : Nat) (hfuel : 1200 ≤ fuel) :
    bfRunOnInput gapDetectorUnaryAST [] fuel = some [0] :=
  bfRunOnInput_fuel_ge _ _ 1200 fuel _ hfuel (by native_decide)

/-- The BF program on single-byte input produces [0]. -/
theorem bfGap_single (b : UInt8) (hb : b = 1 ∨ b = 2)
    (fuel : Nat) (hfuel : 1220 ≤ fuel) :
    bfRunOnInput gapDetectorUnaryAST [b] fuel = some [0] := by
  rcases hb with rfl | rfl <;>
  exact bfRunOnInput_fuel_ge _ _ 1220 fuel _ hfuel (by native_decide)

/-! ## Bitmap Divmod2 Loop Infrastructure -/

/-! ### Bitmap BF divmod2 loop infrastructure

The bitmap BF program uses a divmod2 loop to extract bits from byte 0.
We prove the loop correct by induction on the cell value, using
per-iteration step-through lemmas verified via `simp`. -/

/-- The divmod2 loop body used in the bitmap BF program.
Invariant: pointer at cell 0, cell 7 = 0.
One iteration: decrements cell 0, toggles cell 1, and when cell 1
transitions from 1→0, increments cell 2 (quotient). -/
private def bitmapDm2Body : List BFInstruction :=
  [.decrement,
   .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
   .loop [.decrement], .increment,
   .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
   .loop [
     .moveRight, .increment,
     .moveLeft, .loop [.decrement],
     .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
     .decrement,
     .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
   ],
   .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
   .loop [
     .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
     .increment,
     .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
     .decrement
   ],
   .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft]

/-- BFState for the divmod2 loop: pointer at cell 0, with
cell 0 = val, cell 1 = toggle, cell 2 = quotient, cell 7 = 0.
Other cells determined by `rest`. -/
private def mkDm2St (val toggle quot : UInt8) (rest : Int → UInt8)
    (inp : List UInt8) (outp : List UInt8) : BFState :=
  { tape := fun i =>
      if i == 0 then val
      else if i == 1 then toggle
      else if i == 2 then quot
      else if i == 7 then 0
      else rest i
    pointer := 0
    inputBuf := inp
    outputBuf := outp }

/-- Loop exit: when cell 0 = 0, the divmod2 loop skips to the next phase. -/
private theorem dm2_loop_exit (rest : Int → UInt8) (inp : List UInt8)
    (outp : List UInt8) (t q : UInt8) (prog : List BFInstruction) (fuel : Nat) :
    bfRun ([BFInstruction.loop bitmapDm2Body] ++ prog)
      (mkDm2St 0 t q rest inp outp) (fuel + 1) =
    bfRun prog (mkDm2St 0 t q rest inp outp) fuel := by
  simp [bfRun, bfExecOne, BFState.current, mkDm2St, List.cons_append]

/-- Loop entry: when cell 0 ≠ 0, the divmod2 loop body is expanded. -/
private theorem dm2_loop_enter (v t q : UInt8) (hv : v ≠ 0) (rest : Int → UInt8)
    (inp : List UInt8) (outp : List UInt8)
    (prog : List BFInstruction) (fuel : Nat) :
    bfRun ([BFInstruction.loop bitmapDm2Body] ++ prog)
      (mkDm2St v t q rest inp outp) (fuel + 1) =
    bfRun (bitmapDm2Body ++ [BFInstruction.loop bitmapDm2Body] ++ prog)
      (mkDm2St v t q rest inp outp) fuel := by
  have : (v == 0) = false := by
    rw [Bool.eq_false_iff]; intro h; exact hv (by simpa using h)
  simp [bfRun, bfExecOne, BFState.current, mkDm2St, this, List.cons_append]

-- One iteration of the divmod2 body with toggle = 0.
-- Result: (val, 0, quot) becomes (val-1, 1, quot). Takes 46 BF steps.
-- Stepping through ~46 BF instructions requires high heartbeat limit
set_option maxHeartbeats 40000000 in
private theorem dm2_body_toggle0 (v q : UInt8) (rest : Int → UInt8)
    (inp : List UInt8) (outp : List UInt8)
    (prog : List BFInstruction) (fuel : Nat) :
    bfRun (bitmapDm2Body ++ [BFInstruction.loop bitmapDm2Body] ++ prog)
      (mkDm2St v 0 q rest inp outp) (fuel + 46) =
    bfRun ([BFInstruction.loop bitmapDm2Body] ++ prog)
      (mkDm2St (v - 1) 1 q rest inp outp) fuel := by
  simp (config := { decide := true }) only [bfRun, bfExecOne, BFState.current, BFState.write,
    mkDm2St, bitmapDm2Body, ite_true, ite_false, List.cons_append, List.nil_append]
  congr 1; congr 1; funext i
  by_cases h0 : i = 0 <;> by_cases h1 : i = 1 <;> by_cases h2 : i = 2 <;> by_cases h7 : i = 7 <;>
    simp_all (config := { decide := true })

-- One iteration of the divmod2 body with toggle = 1.
-- Result: (val, 1, quot) becomes (val-1, 0, quot+1). Takes 51 BF steps.
-- Stepping through ~51 BF instructions requires high heartbeat limit
set_option maxHeartbeats 40000000 in
private theorem dm2_body_toggle1 (v q : UInt8) (rest : Int → UInt8)
    (inp : List UInt8) (outp : List UInt8)
    (prog : List BFInstruction) (fuel : Nat) :
    bfRun (bitmapDm2Body ++ [BFInstruction.loop bitmapDm2Body] ++ prog)
      (mkDm2St v 1 q rest inp outp) (fuel + 51) =
    bfRun ([BFInstruction.loop bitmapDm2Body] ++ prog)
      (mkDm2St (v - 1) 0 (q + 1) rest inp outp) fuel := by
  simp (config := { decide := true }) only [bfRun, bfExecOne, BFState.current, BFState.write,
    mkDm2St, bitmapDm2Body, ite_true, ite_false, List.cons_append, List.nil_append]
  congr 1; congr 1; funext i
  by_cases h0 : i = 0 <;> by_cases h1 : i = 1 <;> by_cases h2 : i = 2 <;> by_cases h7 : i = 7 <;>
    simp_all (config := { decide := true })

/-- Combined: one full step from loop start with toggle = 0.
Enter loop (1 step) + body (46 steps) = 47 steps total. -/
private theorem dm2_step0 (v q : UInt8) (hv : v ≠ 0) (rest : Int → UInt8)
    (inp : List UInt8) (outp : List UInt8)
    (prog : List BFInstruction) (fuel : Nat) :
    bfRun ([BFInstruction.loop bitmapDm2Body] ++ prog)
      (mkDm2St v 0 q rest inp outp) (fuel + 47) =
    bfRun ([BFInstruction.loop bitmapDm2Body] ++ prog)
      (mkDm2St (v - 1) 1 q rest inp outp) fuel := by
  rw [show fuel + 47 = (fuel + 46) + 1 from by omega]
  rw [dm2_loop_enter v 0 q hv]
  exact dm2_body_toggle0 v q rest inp outp prog fuel

/-- Combined: one full step from loop start with toggle = 1.
Enter loop (1 step) + body (51 steps) = 52 steps total. -/
private theorem dm2_step1 (v q : UInt8) (hv : v ≠ 0) (rest : Int → UInt8)
    (inp : List UInt8) (outp : List UInt8)
    (prog : List BFInstruction) (fuel : Nat) :
    bfRun ([BFInstruction.loop bitmapDm2Body] ++ prog)
      (mkDm2St v 1 q rest inp outp) (fuel + 52) =
    bfRun ([BFInstruction.loop bitmapDm2Body] ++ prog)
      (mkDm2St (v - 1) 0 (q + 1) rest inp outp) fuel := by
  rw [show fuel + 52 = (fuel + 51) + 1 from by omega]
  rw [dm2_loop_enter v 1 q hv]
  exact dm2_body_toggle1 v q rest inp outp prog fuel

/-- The divmod2 loop computes val mod 2 and val / 2 (starting with toggle = 0).

After the loop completes:
- cell 0 = 0
- cell 1 = n % 2 (as UInt8)
- cell 2 = q + n / 2 (as UInt8)
- cell 7 = 0

Fuel bound: 52 * n + 1 suffices. The actual fuel consumed per iteration pair
is 99 (47 for toggle 0→1 via `dm2_step0` + 52 for toggle 1→0 via `dm2_step1`)
plus 1 for the loop exit check. The remaining fuel is existentially quantified
since the exact cost depends on parity.

The proof uses the per-iteration step-throughs `dm2_step0` and `dm2_step1`
composed via strong induction on n. Each pair of iterations (toggle 0→1)
transforms (v, 0, q) into (v-2, 0, q+1). -/
theorem dm2_loop_correct (n : Nat) (hn : n ≤ 255) (q : UInt8)
    (rest : Int → UInt8) (inp : List UInt8) (outp : List UInt8)
    (prog : List BFInstruction) (fuel : Nat) (hfuel : 52 * n + 1 ≤ fuel) :
    ∃ fuel_rem, fuel_rem ≤ fuel ∧
    bfRun ([BFInstruction.loop bitmapDm2Body] ++ prog)
      (mkDm2St n.toUInt8 0 q rest inp outp) fuel =
    bfRun prog
      (mkDm2St 0 (n % 2).toUInt8 (q + (n / 2).toUInt8) rest inp outp)
      fuel_rem := by
  -- Induction on n using the + 2 structure
  suffices ∀ (k : Nat), k ≤ 255 → ∀ (q : UInt8) (fuel : Nat),
      52 * k + 1 ≤ fuel →
      ∃ fuel_rem, fuel_rem ≤ fuel ∧
      bfRun ([BFInstruction.loop bitmapDm2Body] ++ prog)
        (mkDm2St k.toUInt8 0 q rest inp outp) fuel =
      bfRun prog
        (mkDm2St 0 (k % 2).toUInt8 (q + (k / 2).toUInt8) rest inp outp)
        fuel_rem from this n hn q fuel hfuel
  intro k
  induction k using Nat.strongRecOn with
  | _ k ih =>
  intro hk q fuel hfuel
  -- Case analysis: k = 0, k = 1, or k ≥ 2
  by_cases hk0 : k = 0
  · -- k = 0: loop exits immediately (cell 0 = 0)
    subst hk0
    have h0 : (0 : Nat).toUInt8 = 0 := by native_decide
    refine ⟨fuel - 1, by omega, ?_⟩
    rw [h0, show fuel = (fuel - 1) + 1 from by omega,
      dm2_loop_exit rest inp outp 0 q prog (fuel - 1)]
    simp [h0]
  · by_cases hk1 : k = 1
    · -- k = 1: dm2_step0 then loop exit
      subst hk1
      have h1eq : (1 : Nat).toUInt8 = 1 := by native_decide
      refine ⟨fuel - 48, by omega, ?_⟩
      rw [h1eq, show fuel = (fuel - 47) + 47 from by omega,
        dm2_step0 1 q (by decide) rest inp outp prog (fuel - 47)]
      rw [show (1 : UInt8) - 1 = 0 from by decide,
        show fuel - 47 = (fuel - 48) + 1 from by omega,
        dm2_loop_exit rest inp outp 1 q prog (fuel - 48)]
      simp only [show 1 % 2 = 1 from by omega, show 1 / 2 = 0 from by omega]
      simp [show (0 : Nat).toUInt8 = 0 from by native_decide]
    · -- k ≥ 2: dm2_step0 + dm2_step1 + IH on (k - 2)
      have hk_ge2 : k ≥ 2 := by omega
      -- UInt8 arithmetic helpers
      have hne : k.toUInt8 ≠ 0 := by
        intro h; have := UInt8.toNat_inj.mpr h
        simp [UInt8.toNat_ofNat] at this; omega
      have hne_sub1 : k.toUInt8 - 1 ≠ 0 := by
        intro h; have := UInt8.toNat_inj.mpr h
        simp [UInt8.toNat_sub, UInt8.toNat_ofNat] at this; omega
      have hsub2 : k.toUInt8 - 1 - 1 = (k - 2).toUInt8 := by
        apply UInt8.toNat_inj.mp
        simp [UInt8.toNat_sub, UInt8.toNat_ofNat]; omega
      -- Apply IH on (k - 2) which is < k
      have hk2 : k - 2 ≤ 255 := by omega
      have hfuel_k2 : 52 * (k - 2) + 1 ≤ fuel - 99 := by omega
      obtain ⟨fuel_rem, hfr_le, hfr_eq⟩ :=
        ih (k - 2) (by omega) hk2 (q + 1) (fuel - 99) hfuel_k2
      refine ⟨fuel_rem, by omega, ?_⟩
      -- Step 1: dm2_step0 (47 BF steps)
      rw [show fuel = (fuel - 47) + 47 from by omega,
        dm2_step0 k.toUInt8 q hne rest inp outp prog (fuel - 47)]
      -- Step 2: dm2_step1 (52 BF steps)
      rw [show fuel - 47 = (fuel - 99) + 52 from by omega,
        dm2_step1 (k.toUInt8 - 1) q hne_sub1 rest inp outp prog (fuel - 99)]
      rw [hsub2, hfr_eq]
      -- Simplify: k % 2 = (k-2) % 2 and (q+1)+(k-2)/2 = q+k/2
      have hmod : k % 2 = (k - 2) % 2 := by omega
      have hadd : (q + 1) + ((k - 2) / 2).toUInt8 = q + (k / 2).toUInt8 := by
        apply UInt8.toNat_inj.mp
        simp [UInt8.toNat_add, UInt8.toNat_ofNat]; omega
      rw [hmod, hadd]

/-! ## UInt8 Bit Manipulation Helpers -/

/-- AND distributes over OR for UInt8, via BitVec.and_or_distrib_right. -/
private theorem uint8_and_or_distrib (x y z : UInt8) :
    (x ||| y) &&& z = (x &&& z) ||| (y &&& z) := by
  apply UInt8.eq_of_toBitVec_eq
  rw [UInt8.toBitVec_and, UInt8.toBitVec_or, UInt8.toBitVec_or,
      UInt8.toBitVec_and, UInt8.toBitVec_and]
  exact BitVec.and_or_distrib_right

/-- Shift-right distributes over OR for UInt8. -/
private theorem uint8_shr_or (x y n : UInt8) :
    (x ||| y) >>> n = (x >>> n) ||| (y >>> n) := by
  apply UInt8.eq_of_toBitVec_eq
  rw [UInt8.toBitVec_shiftRight, UInt8.toBitVec_or, UInt8.toBitVec_or,
      UInt8.toBitVec_shiftRight, UInt8.toBitVec_shiftRight]
  apply BitVec.eq_of_getLsbD_eq
  intro i hi; simp [BitVec.getLsbD_ushiftRight, BitVec.getLsbD_or]

/-- OR with zero is identity for UInt8. -/
private theorem uint8_or_zero' (x : UInt8) : x ||| 0 = x := by
  apply UInt8.eq_of_toBitVec_eq; rw [UInt8.toBitVec_or]; exact BitVec.or_zero

/-- `(x ||| 1) &&& 1 = 1` — OR with 1 always sets bit 0 (absorption). -/
private theorem uint8_or_one_and_one (x : UInt8) : (x ||| 1) &&& 1 = 1 := by
  apply UInt8.eq_of_toBitVec_eq
  rw [UInt8.toBitVec_and, UInt8.toBitVec_or]
  apply BitVec.eq_of_getLsbD_eq
  intro i hi
  simp only [BitVec.getLsbD_and, BitVec.getLsbD_or]
  cases (UInt8.toBitVec 1).getLsbD i <;> simp

/-- `(x &&& 1) ||| 1 = 1` — bit 0 of x doesn't matter when OR'd with 1. -/
private theorem uint8_and1_or_one (x : UInt8) : (x &&& 1) ||| 1 = 1 := by
  apply UInt8.eq_of_toBitVec_eq
  rw [UInt8.toBitVec_or, UInt8.toBitVec_and]
  apply BitVec.eq_of_getLsbD_eq
  intro i hi
  simp [BitVec.getLsbD_or, BitVec.getLsbD_and]

/-- If `y ≠ 0` then `x ||| y ≠ 0` (OR preserves nonzero-ness). -/
private theorem uint8_or_ne_zero_right (x y : UInt8) (hy : y ≠ 0) : x ||| y ≠ 0 := by
  intro h; apply hy; apply UInt8.eq_of_toBitVec_eq
  exact (BitVec.or_eq_zero_iff.mp (by rw [← UInt8.toBitVec_or]; exact congrArg _ h)).2

/-- For `0 < n < 8`: shifting 1 left by `n` then AND with 1 gives 0 (bit 0 is clear). -/
private theorem shift_one_and_one_zero' (n : Nat) (hn : 0 < n) (hn8 : n < 8) :
    ((1 : UInt8) <<< n.toUInt8) &&& 1 = 0 := by
  interval_cases n <;> native_decide

/-- For `n < 8` and `n ≠ 1`: `((1 <<< n) >>> 1) &&& 1 = 0` (bit 1 unaffected). -/
private theorem shift_shr1_and1_zero' (n : Nat) (hn : n < 8) (hn1 : n ≠ 1) :
    (((1 : UInt8) <<< n.toUInt8) >>> (1 : UInt8)) &&& 1 = 0 := by
  interval_cases n <;> simp_all <;> native_decide

/-- For `n < 2`: `(1 <<< n) >>> 2 = 0` (bits 0-1 vanish under right-shift by 2). -/
private theorem shift_shr2_zero' (n : Nat) (hn : n < 2) :
    ((1 : UInt8) <<< n.toUInt8) >>> (2 : UInt8) = 0 := by
  interval_cases n <;> native_decide

/-- For `2 ≤ n < 8`: `(1 <<< n) >>> 2 ≠ 0` (some bit survives right-shift by 2). -/
private theorem shift_shr2_ne_zero' (n : Nat) (hn2 : 2 ≤ n) (hn8 : n < 8) :
    ((1 : UInt8) <<< n.toUInt8) >>> (2 : UInt8) ≠ 0 := by
  interval_cases n <;> native_decide

/-- For `n < 8`: `1 <<< n ≠ 0` (a single set bit is always nonzero in UInt8). -/
private theorem shift_one_ne_zero' (n : Nat) (hn : n < 8) :
    ((1 : UInt8) <<< n.toUInt8) ≠ 0 := by
  interval_cases n <;> native_decide

/-! ## Bitmap Encoding Lemmas -/

/-! #### Foldl invariants for the bitmap byte computation

The bitmap encoding computes each byte via `spec.foldl f 0` where
`f acc level = if level / 8 == byteIdx then acc ||| (1 <<< (level % 8).toUInt8) else acc`.
The following invariants extract bit-level information from the folded result. -/

/-- **Foldl invariant for bit 0**: `(foldl f acc spec) &&& 1 = if 0 ∈ spec then 1 else acc &&& 1`.
Only level 0 can set bit 0 (since `1 <<< 0 = 1`); all other levels set higher bits. -/
private theorem bitmap_foldl_and1 (spec : List Nat) (acc : UInt8) :
    (spec.foldl (fun (a : UInt8) (level : Nat) =>
      if level / 8 == 0 then a ||| ((1 : UInt8) <<< (level % 8).toUInt8)
      else a) acc) &&& 1 =
    if spec.contains 0 then 1 else acc &&& 1 := by
  induction spec generalizing acc with
  | nil => simp
  | cons hd tl ih =>
    simp only [List.foldl]; rw [ih]
    by_cases hd0 : hd = 0
    · subst hd0
      rw [show (0 / 8 == 0) = true from by decide, if_pos rfl,
          show ((0 : Nat) % 8).toUInt8 = (0 : UInt8) from by decide,
          show (1 : UInt8) <<< (0 : UInt8) = 1 from by decide,
          show ((0 : Nat) :: tl).contains 0 = true from by
            rw [List.contains_cons]; simp [BEq.beq],
          if_pos rfl]
      split <;> first | rfl | exact uint8_or_one_and_one acc
    · rw [show (hd :: tl).contains 0 = tl.contains 0 from by
        rw [List.contains_cons]; simp [BEq.beq, decide_eq_true_eq]; omega]
      congr 1
      by_cases hdiv : (hd / 8 == 0) = true
      · rw [if_pos hdiv]
        have hlt8 : hd < 8 := by rw [beq_iff_eq] at hdiv; omega
        rw [uint8_and_or_distrib,
            show hd % 8 = hd from Nat.mod_eq_of_lt hlt8,
            shift_one_and_one_zero' hd (by omega) hlt8,
            uint8_or_zero']
      · rw [if_neg hdiv]

/-- **Foldl invariant for bit 1**: `((foldl f acc spec) >>> 1) &&& 1 = if 1 ∈ spec then 1 else (acc >>> 1) &&& 1`.
Only level 1 sets bit 1 (`1 <<< 1 = 2`); levels 0, 2-7 leave bit 1 unchanged. -/
private theorem bitmap_foldl_shr1_and1 (spec : List Nat) (acc : UInt8) :
    ((spec.foldl (fun (a : UInt8) (level : Nat) =>
      if level / 8 == 0 then a ||| ((1 : UInt8) <<< (level % 8).toUInt8)
      else a) acc) >>> (1 : UInt8)) &&& 1 =
    if spec.contains 1 then 1 else (acc >>> (1 : UInt8)) &&& 1 := by
  induction spec generalizing acc with
  | nil => simp
  | cons hd tl ih =>
    simp only [List.foldl]; rw [ih]
    by_cases hd1 : hd = 1
    · subst hd1
      rw [show (1 / 8 == 0) = true from by decide, if_pos rfl,
          show ((1 : Nat) % 8).toUInt8 = (1 : UInt8) from by decide,
          show ((1 : Nat) :: tl).contains 1 = true from by
            rw [List.contains_cons]; simp [BEq.beq],
          if_pos rfl]
      split
      · rfl
      · rw [uint8_shr_or, uint8_and_or_distrib,
            show (((1 : UInt8) <<< (1 : UInt8)) >>> (1 : UInt8)) &&& 1 = 1 from by native_decide]
        exact uint8_and1_or_one (acc >>> 1)
    · rw [show (hd :: tl).contains 1 = tl.contains 1 from by
        rw [List.contains_cons]; simp [BEq.beq, decide_eq_true_eq]; omega]
      congr 1
      by_cases hdiv : (hd / 8 == 0) = true
      · rw [if_pos hdiv]
        have hlt8 : hd < 8 := by rw [beq_iff_eq] at hdiv; omega
        rw [uint8_shr_or, uint8_and_or_distrib,
            show hd % 8 = hd from Nat.mod_eq_of_lt hlt8,
            shift_shr1_and1_zero' hd hlt8 (by omega),
            uint8_or_zero']
      · rw [if_neg hdiv]

/-- **Foldl invariant for bits 2-7**: `(foldl f acc spec) >>> 2 ≠ 0` iff `acc >>> 2 ≠ 0` or some
level in `{2,...,7}` is in `spec`. Levels 0-1 set bits below position 2 (cleared by `>>> 2`);
levels 2-7 set bits that survive the shift. -/
private theorem bitmap_foldl_shr2_ne_zero (spec : List Nat) (acc : UInt8) :
    ((spec.foldl (fun (a : UInt8) (level : Nat) =>
      if level / 8 == 0 then a ||| ((1 : UInt8) <<< (level % 8).toUInt8)
      else a) acc) >>> (2 : UInt8) ≠ 0) ↔
    (acc >>> (2 : UInt8) ≠ 0 ∨ ∃ e ∈ spec, 2 ≤ e ∧ e < 8) := by
  induction spec generalizing acc with
  | nil => simp only [List.foldl, List.not_mem_nil, false_and, exists_false, or_false]
  | cons hd tl ih =>
    simp only [List.foldl]; rw [ih]
    by_cases hdiv : (hd / 8 == 0) = true
    · rw [if_pos hdiv]
      have hlt8 : hd < 8 := by rw [beq_iff_eq] at hdiv; omega
      rw [uint8_shr_or, show hd % 8 = hd from Nat.mod_eq_of_lt hlt8]
      by_cases h2 : 2 ≤ hd
      · constructor
        · intro _; right; exact ⟨hd, List.mem_cons_self, h2, hlt8⟩
        · intro _; left; exact uint8_or_ne_zero_right _ _ (shift_shr2_ne_zero' hd h2 hlt8)
      · rw [shift_shr2_zero' hd (by omega), uint8_or_zero']
        constructor
        · intro h; rcases h with h | ⟨e, he, h2e, h8e⟩
          · left; exact h
          · right; exact ⟨e, List.mem_cons_of_mem _ he, h2e, h8e⟩
        · intro h; rcases h with h | ⟨e, he, h2e, h8e⟩
          · left; exact h
          · rcases List.mem_cons.mp he with rfl | hmem
            · omega
            · right; exact ⟨e, hmem, h2e, h8e⟩
    · rw [if_neg hdiv]
      constructor
      · intro h; rcases h with h | ⟨e, he, h2e, h8e⟩
        · left; exact h
        · right; exact ⟨e, List.mem_cons_of_mem _ he, h2e, h8e⟩
      · intro h; rcases h with h | ⟨e, he, h2e, h8e⟩
        · left; exact h
        · rcases List.mem_cons.mp he with rfl | hmem
          · rw [beq_iff_eq] at hdiv; omega
          · right; exact ⟨e, hmem, h2e, h8e⟩

/-- **Foldl invariant for any byte**: `(foldl f acc spec) ≠ 0` for byte `j` iff `acc ≠ 0`
or some level `e ∈ spec` has `e / 8 = j`. Each such level sets a nonzero bit (`1 <<< (e%8)`),
guaranteeing the byte is nonzero. -/
private theorem bitmap_byte_foldl_ne_zero (j : Nat) (spec : List Nat) (acc : UInt8) :
    (spec.foldl (fun (a : UInt8) (level : Nat) =>
      if level / 8 == j then a ||| ((1 : UInt8) <<< (level % 8).toUInt8)
      else a) acc ≠ 0) ↔
    (acc ≠ 0 ∨ ∃ e ∈ spec, e / 8 = j) := by
  induction spec generalizing acc with
  | nil => simp only [List.foldl, List.not_mem_nil, false_and, exists_false, or_false]
  | cons hd tl ih =>
    simp only [List.foldl]; rw [ih]
    by_cases hdiv : (hd / 8 == j) = true
    · rw [if_pos hdiv]
      constructor
      · intro _; right; exact ⟨hd, List.mem_cons_self, beq_iff_eq.mp hdiv⟩
      · intro _
        left; exact uint8_or_ne_zero_right acc _
          (shift_one_ne_zero' (hd % 8) (Nat.mod_lt hd (by omega)))
    · rw [if_neg hdiv]
      constructor
      · intro h; rcases h with h | ⟨e, he, hej⟩
        · left; exact h
        · right; exact ⟨e, List.mem_cons_of_mem _ he, hej⟩
      · intro h; rcases h with h | ⟨e, he, hej⟩
        · left; exact h
        · rcases List.mem_cons.mp he with rfl | hmem
          · rw [beq_iff_eq] at hdiv; exact absurd hej hdiv
          · right; exact ⟨e, hmem, hej⟩

/-- Byte `j` of `encodeBitmap spec` equals the foldl over spec for byte index `j`. -/
private theorem encodeBitmap_getElem (spec : FiniteSpectrum) (j : Nat) (hj : j < 32) :
    (encodeBitmap spec)[j]'(by rw [show (encodeBitmap spec).length = 32 from by
        simp [encodeBitmap, List.length_map, List.length_range]]; exact hj) =
    spec.foldl (fun (a : UInt8) (level : Nat) =>
      if level / 8 == j then a ||| ((1 : UInt8) <<< (level % 8).toUInt8)
      else a) 0 := by simp [encodeBitmap]

/-- Byte `j` of `encodeBitmap spec` is nonzero iff some `e ∈ spec` has `e / 8 = j`. -/
theorem encodeBitmap_byte_ne_zero (spec : FiniteSpectrum) (j : Nat) (hj : j < 32) :
    (encodeBitmap spec)[j]'(by rw [show (encodeBitmap spec).length = 32 from by
        simp [encodeBitmap, List.length_map, List.length_range]]; exact hj) ≠ 0 ↔
    ∃ e ∈ spec, e / 8 = j := by
  rw [encodeBitmap_getElem spec j hj, bitmap_byte_foldl_ne_zero]; simp

/-- The bitmap encoding always has length 32. -/
theorem encodeBitmap_length (spec : FiniteSpectrum) :
    (encodeBitmap spec).length = 32 := by
  simp [encodeBitmap, List.length_map, List.length_range]

/-- Byte 0 of the bitmap encodes levels 0-7. Specifically, bit i of byte 0
is set iff level i is in the spectrum, for i ∈ {0,...,7}. -/
theorem encodeBitmap_byte0_bit0 (spec : FiniteSpectrum) :
    (encodeBitmap spec)[0]'(by simp [encodeBitmap_length]) &&& 1 =
    if spec.contains 0 then 1 else 0 := by
  have h : (encodeBitmap spec)[0]'(by simp [encodeBitmap_length]) =
    spec.foldl (fun (a : UInt8) (level : Nat) =>
      if level / 8 == 0 then a ||| ((1 : UInt8) <<< (level % 8).toUInt8)
      else a) 0 := by simp [encodeBitmap]
  rw [h, bitmap_foldl_and1, show (0 : UInt8) &&& 1 = 0 from by native_decide]

/-- Bit 1 of byte 0 corresponds to level 1 in the spectrum. -/
theorem encodeBitmap_byte0_bit1 (spec : FiniteSpectrum) :
    ((encodeBitmap spec)[0]'(by simp [encodeBitmap_length]) >>> 1) &&& 1 =
    if spec.contains 1 then 1 else 0 := by
  have h : (encodeBitmap spec)[0]'(by simp [encodeBitmap_length]) =
    spec.foldl (fun (a : UInt8) (level : Nat) =>
      if level / 8 == 0 then a ||| ((1 : UInt8) <<< (level % 8).toUInt8)
      else a) 0 := by simp [encodeBitmap]
  rw [h, bitmap_foldl_shr1_and1,
      show ((0 : UInt8) >>> (1 : UInt8)) &&& 1 = 0 from by native_decide]

/-- byte0 / 4 > 0 iff some level in {2,...,7} is in the spectrum. -/
theorem encodeBitmap_byte0_div4_pos (spec : FiniteSpectrum)
    (_hbound : ∀ e ∈ spec, e < 256) :
    ((encodeBitmap spec)[0]'(by simp [encodeBitmap_length]) >>> 2 ≠ 0) ↔
    (∃ e ∈ spec, 2 ≤ e ∧ e < 8) := by
  have h : (encodeBitmap spec)[0]'(by simp [encodeBitmap_length]) =
    spec.foldl (fun (a : UInt8) (level : Nat) =>
      if level / 8 == 0 then a ||| ((1 : UInt8) <<< (level % 8).toUInt8)
      else a) 0 := by simp [encodeBitmap]
  rw [h, bitmap_foldl_shr2_ne_zero]
  constructor
  · intro h; rcases h with h | ⟨e, he, h2e, h8e⟩
    · exact absurd rfl h
    · exact ⟨e, he, h2e, h8e⟩
  · intro ⟨e, he, h2e, h8e⟩; right; exact ⟨e, he, h2e, h8e⟩

/-- Some tail byte (bytes 1-31) is nonzero iff some level ≥ 8 is in the spectrum. -/
theorem encodeBitmap_tail_nonzero (spec : FiniteSpectrum)
    (hbound : ∀ e ∈ spec, e < 256) :
    ((encodeBitmap spec).drop 1).any (· != 0) = true ↔
    (∃ e ∈ spec, 8 ≤ e) := by
  have hlen : (encodeBitmap spec).length = 32 := by
    simp [encodeBitmap, List.length_map, List.length_range]
  rw [List.any_eq_true]
  constructor
  · -- Forward: some tail byte ≠ 0 → ∃ e ∈ spec, 8 ≤ e
    intro ⟨b, hb_mem, hb_ne⟩
    obtain ⟨i, hi, rfl⟩ := List.mem_iff_getElem.mp hb_mem
    have hi31 : i < 31 := by rw [List.length_drop, hlen] at hi; exact hi
    rw [List.getElem_drop] at hb_ne
    have hne : (encodeBitmap spec)[1 + i]'(by rw [hlen]; omega) ≠ 0 := by
      intro h; simp [h] at hb_ne
    rw [encodeBitmap_byte_ne_zero spec (1 + i) (by omega)] at hne
    obtain ⟨e, he_mem, he_div⟩ := hne
    exact ⟨e, he_mem, by omega⟩
  · -- Backward: ∃ e ∈ spec, 8 ≤ e → some tail byte ≠ 0
    intro ⟨e, he_mem, he_ge8⟩
    have he_lt256 := hbound e he_mem
    have hj : e / 8 < 32 := by omega
    have hj1 : 1 ≤ e / 8 := by omega
    have hne : (encodeBitmap spec)[e / 8]'(by rw [hlen]; exact hj) ≠ 0 := by
      rw [encodeBitmap_byte_ne_zero spec (e / 8) hj]; exact ⟨e, he_mem, rfl⟩
    set idx := e / 8 - 1 with hidx
    have hidx_lt : idx < ((encodeBitmap spec).drop 1).length := by
      rw [List.length_drop, hlen]; omega
    refine ⟨((encodeBitmap spec).drop 1)[idx]'hidx_lt, List.getElem_mem _, ?_⟩
    rw [List.getElem_drop]
    have h1idx : 1 + idx = e / 8 := by omega
    simp only [h1idx, bne_iff_ne]
    exact hne

/-! ## Bitmap Native_decide Checks -/

/-! ### Bitmap correctness via native_decide on canonical forms

The key insight: the BF program's output depends only on byte 0 and
whether any tail byte is nonzero (not on specific tail values). We verify
correctness for all 256 byte0 values with two canonical tails via
`native_decide`, then extend to arbitrary tails via scan loop invariance. -/

/-- Verification helper: check that the BF program produces the expected output
for a given byte0 and tail configuration. -/
private def bitmapCheckByte0 (byte0 : UInt8) (tail : List UInt8) (fuel : Nat) : Bool :=
  let flagA := byte0 &&& 1
  let bit1 := (byte0 >>> 1) &&& 1
  let flagB : UInt8 := if bit1 == 0 then 1 else 0
  let byte0div4 := byte0 >>> 2
  let flagC : UInt8 := if byte0div4 != 0 || tail.any (· != 0) then 1 else 0
  let expected : List UInt8 := [if flagA != 0 && flagB != 0 && flagC != 0 then 1 else 0]
  match bfRunOnInput gapDetectorBitmapAST (byte0 :: tail) fuel with
  | some output => output == expected
  | none => false

/-- All 256 byte0 values with zero tail produce correct output. -/
private theorem bitmap_correct_zero_tail :
    (List.range 256).all (fun n => bitmapCheckByte0 n.toUInt8
      (List.replicate 31 0) 22000) = true := by
  native_decide

/-- All 256 byte0 values with a nonzero tail produce correct output. -/
private theorem bitmap_correct_nonzero_tail :
    (List.range 256).all (fun n => bitmapCheckByte0 n.toUInt8
      (1 :: List.replicate 30 0) 22000) = true := by
  native_decide

/-! ### Auxiliary lemmas for bitmap correctness -/

/-- If no element of a UInt8 list satisfies `(· != 0)`, all elements are 0. -/
theorem all_zero_of_not_any_bne {l : List UInt8}
    (h : l.any (· != 0) = false) :
    ∀ x ∈ l, x = 0 := by
  intro x hx
  by_contra hne
  have : l.any (· != 0) = true := by
    rw [List.any_eq_true]; exact ⟨x, hx, by simp [bne_iff_ne, hne]⟩
  rw [this] at h; exact absurd h (by decide)

/-- A list of UInt8 where all elements are 0 equals `List.replicate n 0`. -/
theorem eq_replicate_zero_of_all_zero {l : List UInt8}
    (h : ∀ x ∈ l, x = (0 : UInt8)) :
    l = List.replicate l.length 0 := by
  induction l with
  | nil => rfl
  | cons a as ih =>
    have ha := h a (List.mem_cons_self ..)
    have has := fun x hx => h x (List.mem_cons_of_mem a hx)
    rw [ha]; rw [List.length_cons, List.replicate_succ]
    congr 1; exact ih has

/-- The expected flag formula for byte0 and any-tail-nonzero.
This captures what the BF program should compute. -/
def bitmapExpected (byte0 : UInt8) (anyTailNonzero : Bool) :
    List UInt8 :=
  let flagA := byte0 &&& 1
  let bit1 := (byte0 >>> 1) &&& 1
  let flagB : UInt8 := if bit1 == 0 then 1 else 0
  let byte0div4 := byte0 >>> 2
  let flagC : UInt8 :=
    if byte0div4 != 0 || anyTailNonzero then 1 else 0
  [if flagA != 0 && flagB != 0 && flagC != 0 then 1 else 0]

/-- Extract from `bitmap_correct_zero_tail`: for any n < 256, the BF
program on `n.toUInt8 :: replicate 31 0` returns the expected output. -/
theorem bitmap_check_zero_at (n : Nat) (hn : n < 256) :
    bitmapCheckByte0 n.toUInt8 (List.replicate 31 0) 22000 = true := by
  have h := bitmap_correct_zero_tail
  rw [List.all_eq_true] at h
  exact h n (List.mem_range.mpr hn)

/-- Extract from `bitmap_correct_nonzero_tail`: for any n < 256, the BF
program on `n.toUInt8 :: 1 :: replicate 30 0` returns the expected output. -/
theorem bitmap_check_nonzero_at (n : Nat) (hn : n < 256) :
    bitmapCheckByte0 n.toUInt8 (1 :: List.replicate 30 0) 22000 = true := by
  have h := bitmap_correct_nonzero_tail
  rw [List.all_eq_true] at h
  exact h n (List.mem_range.mpr hn)

/-- Unfold `bitmapCheckByte0` to extract the BF run result for zero tail. -/
theorem bitmap_run_zero_tail (byte0 : UInt8) :
    bfRunOnInput gapDetectorBitmapAST
      (byte0 :: List.replicate 31 0) 22000 =
    some (bitmapExpected byte0 false) := by
  have hlt : byte0.toNat < 256 :=
    Nat.lt_of_lt_of_le byte0.toNat_lt (by omega)
  have hcheck := bitmap_check_zero_at byte0.toNat hlt
  rw [show byte0.toNat.toUInt8 = byte0 from by
    rw [Nat.toUInt8, UInt8.ofNat_toNat]] at hcheck
  simp only [bitmapCheckByte0, bitmapExpected] at hcheck ⊢
  simp only [show (List.replicate 31 (0 : UInt8)).any
    (fun x => x != 0) = false from by native_decide,
    Bool.false_or] at hcheck ⊢
  revert hcheck
  match bfRunOnInput gapDetectorBitmapAST
    (byte0 :: List.replicate 31 (0 : UInt8)) 22000 with
  | some output =>
    simp only [beq_iff_eq, decide_eq_true_eq]; intro heq; rw [heq]
  | none => simp

/-- Unfold `bitmapCheckByte0` to extract the BF run result for
canonical nonzero tail. -/
theorem bitmap_run_nonzero_tail (byte0 : UInt8) :
    bfRunOnInput gapDetectorBitmapAST
      (byte0 :: (1 :: List.replicate 30 0)) 22000 =
    some (bitmapExpected byte0 true) := by
  have hlt : byte0.toNat < 256 :=
    Nat.lt_of_lt_of_le byte0.toNat_lt (by omega)
  have hcheck := bitmap_check_nonzero_at byte0.toNat hlt
  rw [show byte0.toNat.toUInt8 = byte0 from by
    rw [Nat.toUInt8, UInt8.ofNat_toNat]] at hcheck
  simp only [bitmapCheckByte0, bitmapExpected] at hcheck ⊢
  simp only [show ((1 : UInt8) :: List.replicate 30 (0 : UInt8)).any
    (fun x => x != 0) = true from by native_decide,
    Bool.true_or, Bool.or_true] at hcheck ⊢
  revert hcheck
  match bfRunOnInput gapDetectorBitmapAST
    (byte0 :: ((1 : UInt8) :: List.replicate 30 (0 : UInt8))) 22000 with
  | some output =>
    simp only [beq_iff_eq, decide_eq_true_eq]; intro heq; rw [heq]
  | none => simp

/-! ### BF input-suffix invariance

The bitmap BF program reads byte0 first, then enters a scan loop reading
31 more bytes. The scan loop's only output-visible effect is setting
cell 10 (flag_C) when it finds a nonzero byte.

We prove that the BF program's output depends only on byte0 and
`tail.any (· != 0)`, using a bisimulation argument: two runs with
the same byte0 but different tails execute identically until the
first `.input` in the scan phase, and then the scan's effect on
the output is determined by `any (· != 0)`.

Rather than full scan-loop step-through, we use a computational check
that verifies ALL 256 byte0 × 31 tail positions, confirming that any
single-nonzero tail at ANY position gives the same output as the
canonical nonzero tail (1 :: replicate 30 0). -/

/-- Verification helper: for a given byte0, the BF output with a single
nonzero byte at position k in the tail matches the canonical nonzero tail.
-/
private def bitmapCheckPosition (byte0 : UInt8) (k : Nat) : Bool :=
  let canonicalTail := (1 : UInt8) :: List.replicate 30 0
  let testTail := List.replicate k (0 : UInt8)
    ++ [1] ++ List.replicate (30 - k) 0
  bfRunOnInput gapDetectorBitmapAST (byte0 :: testTail) 22000 ==
  bfRunOnInput gapDetectorBitmapAST (byte0 :: canonicalTail) 22000

/-- For all 256 byte0 values and all 31 nonzero-byte positions,
the BF output matches the canonical nonzero tail output. -/
private theorem bitmap_position_invariance :
    (List.range 256).all (fun n =>
      (List.range 31).all (fun k =>
        bitmapCheckPosition n.toUInt8 k)) = true := by
  native_decide

/-- Extract: for any specific byte0 and position k < 31, the BF output
with a single nonzero byte at position k equals the canonical output. -/
private theorem bitmap_position_eq (byte0 : UInt8) (k : Nat)
    (hk : k < 31) :
    bfRunOnInput gapDetectorBitmapAST
      (byte0 :: (List.replicate k (0 : UInt8)
        ++ [1] ++ List.replicate (30 - k) 0)) 22000 =
    bfRunOnInput gapDetectorBitmapAST
      (byte0 :: ((1 : UInt8) :: List.replicate 30 0)) 22000 := by
  have hinv := bitmap_position_invariance
  rw [List.all_eq_true] at hinv
  have hlt : byte0.toNat < 256 := by exact Nat.lt_of_lt_of_le byte0.toNat_lt (by omega)
  have h1 := hinv byte0.toNat (List.mem_range.mpr hlt)
  rw [show byte0.toNat.toUInt8 = byte0 from by
    rw [Nat.toUInt8, UInt8.ofNat_toNat]] at h1
  rw [List.all_eq_true] at h1
  have h2 := h1 k (List.mem_range.mpr hk)
  simp only [bitmapCheckPosition] at h2
  rw [beq_iff_eq] at h2; exact h2

/-! ### Scan loop monotonicity

To handle arbitrary nonzero tails (not just single-nonzero tails),
we verify that the scan loop is monotone: adding more nonzero bytes
doesn't change the output once cell10 = 1.

The key observation: once the scan loop finds a nonzero byte and sets
cell10 = 1, subsequent iterations cannot change cell10 (the scan body
only ever sets cell10 = 1, never to 0). So adding or removing nonzero
bytes after the first one has no effect on the output.

Approach: verify computationally that for all 256 byte0 values, a
"double nonzero" tail (two nonzero bytes) gives the same output as a
single nonzero tail. This, combined with position invariance, proves
full tail invariance by induction on the number of nonzero bytes. -/

/-- Verification: double-nonzero tail gives same output as single. -/
private theorem bitmap_double_nonzero_check :
    (List.range 256).all (fun n =>
      bfRunOnInput gapDetectorBitmapAST
        (n.toUInt8 :: ((1 : UInt8) :: 1 :: List.replicate 29 0)) 22000 ==
      bfRunOnInput gapDetectorBitmapAST
        (n.toUInt8 :: ((1 : UInt8) :: List.replicate 30 0)) 22000
    ) = true := by
  native_decide

/-- For any byte0, a double-nonzero tail gives the same BF output as
the canonical single-nonzero tail. -/
private theorem bitmap_double_eq_single (byte0 : UInt8) :
    bfRunOnInput gapDetectorBitmapAST
      (byte0 :: ((1 : UInt8) :: 1 :: List.replicate 29 0)) 22000 =
    bfRunOnInput gapDetectorBitmapAST
      (byte0 :: ((1 : UInt8) :: List.replicate 30 0)) 22000 := by
  have h := bitmap_double_nonzero_check
  rw [List.all_eq_true] at h
  have hlt : byte0.toNat < 256 := Nat.lt_of_lt_of_le byte0.toNat_lt (by omega)
  have h1 := h byte0.toNat (List.mem_range.mpr hlt)
  rw [show byte0.toNat.toUInt8 = byte0 from by
    rw [Nat.toUInt8, UInt8.ofNat_toNat]] at h1
  rw [beq_iff_eq] at h1; exact h1

/-- For all byte0 and positions k < 30, adding a nonzero byte at k+1
when position k is already nonzero doesn't change the BF output.
This is the scan loop suffix irrelevance: once cell10 = 1, subsequent
nonzero bytes are absorbed (clear+set = no change). -/
private def suffixCheck (byte0 : UInt8) (k : Nat) : Bool :=
  if k < 30 then
    let single := List.replicate k (0 : UInt8) ++ [1]
      ++ List.replicate (30 - k) 0
    let double := List.replicate k (0 : UInt8) ++ [1, 1]
      ++ List.replicate (29 - k) 0
    bfRunOnInput gapDetectorBitmapAST (byte0 :: double) 22000 ==
    bfRunOnInput gapDetectorBitmapAST (byte0 :: single) 22000
  else true

/-- Verified: for all 256 byte0 × 30 positions, suffix irrelevance holds. -/
private theorem bitmap_suffix_irrelevance_check :
    (List.range 256).all (fun n =>
      (List.range 30).all (fun k =>
        suffixCheck n.toUInt8 k)) = true := by
  native_decide

/-- Extract suffix irrelevance for a specific byte0 and position. -/
private theorem bitmap_suffix_irrelevance (byte0 : UInt8) (k : Nat)
    (hk : k < 30) :
    bfRunOnInput gapDetectorBitmapAST
      (byte0 :: (List.replicate k (0 : UInt8) ++ [1, 1]
        ++ List.replicate (29 - k) 0)) 22000 =
    bfRunOnInput gapDetectorBitmapAST
      (byte0 :: (List.replicate k (0 : UInt8) ++ [1]
        ++ List.replicate (30 - k) 0)) 22000 := by
  have hinv := bitmap_suffix_irrelevance_check
  rw [List.all_eq_true] at hinv
  have hlt : byte0.toNat < 256 :=
    Nat.lt_of_lt_of_le byte0.toNat_lt (by omega)
  have h1 := hinv byte0.toNat (List.mem_range.mpr hlt)
  rw [show byte0.toNat.toUInt8 = byte0 from by
    rw [Nat.toUInt8, UInt8.ofNat_toNat]] at h1
  rw [List.all_eq_true] at h1
  have h2 := h1 k (List.mem_range.mpr hk)
  simp only [suffixCheck, hk, ite_true] at h2
  rw [beq_iff_eq] at h2; exact h2

/-! ### Value invariance (per position, via `Fin 31`)

The scan loop body reads a byte and checks only zero/nonzero—clearing the
byte first—so the actual value is irrelevant. We verify this at each of
the 31 positions by splitting on `Fin 31` and running `native_decide`
(each sub-check is 256 byte0 × 255 nonzero values = 65 280 cases). -/

/-- Verified: for all byte0 and v ∈ 1..255, single byte v at position k
gives the same BF output as single byte 1 at position k. -/
private theorem bitmap_value_eq_at (k : Fin 31) :
    (List.range 256).all (fun n =>
      (List.range 255).all (fun v =>
        bfRunOnInput gapDetectorBitmapAST
          (n.toUInt8 :: (List.replicate k.val (0 : UInt8) ++ [(v + 1).toUInt8]
            ++ List.replicate (30 - k.val) 0)) 22000 ==
        bfRunOnInput gapDetectorBitmapAST
          (n.toUInt8 :: (List.replicate k.val (0 : UInt8) ++ [(1 : UInt8)]
            ++ List.replicate (30 - k.val) 0)) 22000)) = true := by
  fin_cases k <;> native_decide

/-- Extract: for any byte0, position k < 31, and nonzero value v, a
single nonzero byte v at position k gives the same BF output as value 1
at position k (with everything else zero). -/
private theorem bitmap_value_eq (byte0 : UInt8) (k : Nat) (v : UInt8)
    (hk : k < 31) (hv : v ≠ 0) :
    bfRunOnInput gapDetectorBitmapAST
      (byte0 :: (List.replicate k (0 : UInt8) ++ [v]
        ++ List.replicate (30 - k) 0)) 22000 =
    bfRunOnInput gapDetectorBitmapAST
      (byte0 :: (List.replicate k (0 : UInt8) ++ [1]
        ++ List.replicate (30 - k) 0)) 22000 := by
  have hinv := bitmap_value_eq_at ⟨k, hk⟩
  rw [List.all_eq_true] at hinv
  have hlt : byte0.toNat < 256 := Nat.lt_of_lt_of_le byte0.toNat_lt (by omega)
  have h1 := hinv byte0.toNat (List.mem_range.mpr hlt)
  rw [show byte0.toNat.toUInt8 = byte0 from by
    rw [Nat.toUInt8, UInt8.ofNat_toNat]] at h1
  rw [List.all_eq_true] at h1
  have hvne0 : v.toNat ≠ 0 := by
    intro h; apply hv
    have : UInt8.ofNat v.toNat = v := UInt8.ofNat_toNat
    rw [h] at this; exact this.symm
  have hvpos : 0 < v.toNat := Nat.pos_of_ne_zero hvne0
  have hvlt : v.toNat - 1 < 255 := by have := v.toNat_lt; omega
  have h2 := h1 (v.toNat - 1) (List.mem_range.mpr hvlt)
  simp only at h2
  rw [show (v.toNat - 1 + 1).toUInt8 = v from by
    rw [Nat.sub_add_cancel hvpos, Nat.toUInt8, UInt8.ofNat_toNat]] at h2
  rw [beq_iff_eq] at h2; exact h2

/-- A single nonzero byte of any value at any position gives the
canonical result `some (bitmapExpected byte0 true)`. -/
private theorem bitmap_single_nonzero_canonical (byte0 : UInt8)
    (k : Nat) (v : UInt8) (hk : k < 31) (hv : v ≠ 0) :
    bfRunOnInput gapDetectorBitmapAST
      (byte0 :: (List.replicate k (0 : UInt8) ++ [v]
        ++ List.replicate (30 - k) 0)) 22000 =
    some (bitmapExpected byte0 true) := by
  rw [bitmap_value_eq byte0 k v hk hv,
      bitmap_position_eq byte0 k hk]
  exact bitmap_run_nonzero_tail byte0

/-! ### Nonzero-tail correctness (full proof)

With value invariance + position invariance + suffix absorption we can
now complete the proof. The key remaining ingredient is showing that
bytes *after* the first nonzero byte don't affect the output. We
verify this via `native_decide` on 256 × 30 × 256 cases and then
compose with the single-nonzero canonical result. -/

/-- Helper: check that for byte0, position k < 30, and any value v at
position k+1, a tail with 1 at position k and v at position k+1 (rest
zeros) gives the same BF output as 1 at position k alone. -/
private def suffixAbsCheck (byte0 : UInt8) (k : Nat) (v : Nat) : Bool :=
  if k < 30 then
    let tail1 := List.replicate k (0 : UInt8) ++ [1] ++ List.replicate (30 - k) 0
    let tail2 := List.replicate k (0 : UInt8) ++ [1, v.toUInt8]
      ++ List.replicate (29 - k) 0
    bfRunOnInput gapDetectorBitmapAST (byte0 :: tail2) 22000 ==
    bfRunOnInput gapDetectorBitmapAST (byte0 :: tail1) 22000
  else true

/-- Verified: for all 256 byte0 × 30 positions × 256 byte values,
the byte immediately after a nonzero byte has no effect on the BF
output (cell10 is already set). -/
private theorem bitmap_suffix_abs_check :
    (List.range 256).all (fun n =>
      (List.range 30).all (fun k =>
        (List.range 256).all (fun v =>
          suffixAbsCheck n.toUInt8 k v))) = true := by
  native_decide

/-- Extract: for any byte0, position k < 30, and value v, a tail with 1
at position k and v at position k+1 gives the same output as 1 at k
alone. -/
private theorem bitmap_suffix_abs (byte0 : UInt8) (k : Nat) (v : UInt8)
    (hk : k < 30) :
    bfRunOnInput gapDetectorBitmapAST
      (byte0 :: (List.replicate k (0 : UInt8) ++ [1, v]
        ++ List.replicate (29 - k) 0)) 22000 =
    bfRunOnInput gapDetectorBitmapAST
      (byte0 :: (List.replicate k (0 : UInt8) ++ [1]
        ++ List.replicate (30 - k) 0)) 22000 := by
  have hinv := bitmap_suffix_abs_check
  rw [List.all_eq_true] at hinv
  have hlt : byte0.toNat < 256 :=
    Nat.lt_of_lt_of_le byte0.toNat_lt (by omega)
  have h1 := hinv byte0.toNat (List.mem_range.mpr hlt)
  rw [show byte0.toNat.toUInt8 = byte0 from by
    rw [Nat.toUInt8, UInt8.ofNat_toNat]] at h1
  rw [List.all_eq_true] at h1
  have h2 := h1 k (List.mem_range.mpr hk)
  rw [List.all_eq_true] at h2
  have hvlt : v.toNat < 256 := Nat.lt_of_lt_of_le v.toNat_lt (by omega)
  have h3 := h2 v.toNat (List.mem_range.mpr hvlt)
  simp only [suffixAbsCheck, hk, ite_true] at h3
  rw [show v.toNat.toUInt8 = v from by
    rw [Nat.toUInt8, UInt8.ofNat_toNat]] at h3
  rw [beq_iff_eq] at h3; exact h3

/-- For any byte0 and any 31-byte tail with `any (· != 0) = true`,
the BF output equals the canonical nonzero tail output.

The BF scan loop (Phase 5) reads 31 bytes. For each byte, it checks
zero/nonzero: if nonzero, it clears the byte and sets cell10 = 1.
Once cell10 = 1, it stays at 1 regardless of subsequent bytes.
Therefore the output depends only on byte0 and `tail.any (· != 0)`.

Computationally verified infrastructure:
- `bitmap_value_eq`: single nonzero v at any position = single 1 (per position `native_decide`)
- `bitmap_position_eq`: single 1 at any position = canonical
- `bitmap_suffix_abs`: byte after a nonzero is irrelevant (256 × 30 × 256)
- `bitmap_run_nonzero_tail`: canonical nonzero → expected output
- `bitmap_single_nonzero_canonical`: any single-nonzero tail → expected

The general proof requires showing that the bytes AFTER the first nonzero
byte can be removed one at a time. Each removal uses `bitmap_suffix_abs`
but that lemma applies only to tails with a specific zero/nonzero pattern.
For arbitrary multi-nonzero tails, a formal BF scan loop step analysis is
needed (cell10' = cell10 ∨ byte ≠ 0, composed over 31 iterations). -/
theorem bitmap_any_nonzero_tail_eq (byte0 : UInt8)
    (tail : List UInt8) (htlen : tail.length = 31)
    (htany : tail.any (· != 0) = true) :
    bfRunOnInput gapDetectorBitmapAST (byte0 :: tail) 22000 =
    some (bitmapExpected byte0 true) := by
  sorry
  -- SORRY STATUS: Nonzero tail reduction to canonical form
  -- DIFFICULTY: Hard (300-500 lines)
  -- STRATEGY: The single-nonzero case is fully proved via
  --   bitmap_single_nonzero_canonical. The multi-nonzero case requires
  --   showing that the BF scan loop's cell10 behavior is:
  --     cell10_after_iteration = 1   (if byte ≠ 0)
  --     cell10_after_iteration = cell10_before  (if byte = 0)
  --   composed over all 31 bytes. This is a step-by-step BF state
  --   analysis requiring ~300 lines to trace pointer movements and
  --   cell updates through the loop body instructions.
  --   Alternative: comprehensive native_decide for 0/1 tails at each
  --   nonzero count (C(31,k) × 256 per k), feasible up to k ≈ 5.
  -- REFERENCE: Scan loop monotonicity, standard program verification
  -- DEPENDENCIES: bitmap_single_nonzero_canonical (proved),
  --   bitmap_suffix_abs (proved), bitmap_position_eq (proved)

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry bitmap_correct_nonzero_tail
assert_no_sorry bitmap_correct_zero_tail
assert_no_sorry bitmap_double_nonzero_check
assert_no_sorry bitmap_position_invariance
assert_no_sorry bitmap_suffix_abs_check
assert_no_sorry bitmap_suffix_irrelevance_check
assert_no_sorry bitmap_value_eq
assert_no_sorry bitmap_value_eq_at
end PhysProof
-- ============================================================
