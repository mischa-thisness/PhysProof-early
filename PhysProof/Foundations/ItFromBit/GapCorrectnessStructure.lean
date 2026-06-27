/- @dashboard
id: gap_corr_structure
label: BF Gap Correctness -- Active Targets
phase: 0
difficulty: hard
blocks: bf_gap_correctness
blockedBy: gap_corr_structure_scan_checks, gap_corr_frames
desc: The lightweight algebraic portion of the bitmap correctness proof. Contains only the active sorrys -- scan-body state equality, loop induction, bitmap-canonical-form lemmas.
relevance: Where the actual proof work happens. No native_decide proofs here, so edits are cheap. Any remaining open sorrys block bf_gap_correctness.
ref: GapDetector.lean lines 484-504
integrity: 100
findings: 0
contagion: 0
---
# GapCorrectnessStructure

Active proof targets for the bitmap correctness proof.
-/

/- NARRATIVE
This file is the human-edited front face of the bitmap gap-detector
correctness proof. While the three sibling modules accumulate the 30+
native_decide checks that characterize the BF program's tape behavior on
each byte pair and each loop iteration, this file is kept deliberately
lightweight -- pure Lean tactic mode, zero native_decide -- so that iterating
on the active sorrys is fast. The main theorems it owns are scanBody_stateEq
(the exact post-state equality combining tape, wide-tape, and tape-preservation-
at-infinity lemmas), bitmapScanLoop_postState (the induction on tail length
that turns single-byte correctness into full-loop correctness), and
bitmap_nonzero_tail_eq_canonical (the bridge from computed output to the
canonical bitmap expected by downstream BF code). Any open sorry here blocks
bf_gap_correctness, which is the critical-path node for the entire It-from-Bit
bootstrap.
-/

/- PLAIN
Imagine proving that a tiny vending machine — whichever of thousands of coins you feed it, and wherever you start — always leaves its inner dials (the row of memory cells) in **exactly** the right configuration, and checking every one of those 7,936 coin-and-position combinations so there's no doubt. This file does that for a tiny program: one inner step always lands the active cell on the **exact** expected value, and those steps are then chained, byte after byte, to certify the whole scan never goes wrong.
confidence: 80
breaks: the vending-machine dials don't capture the bi-infinite tape (distant cells must stay zero) or the adversarial worst-case-tail equivalence behind "exact state".
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="3" y1="14" x2="10" y2="14" stroke="var(--text2)"/>
  <polyline points="7,11 10,14 7,17" stroke="var(--text2)"/>
  <rect x="13" y="8" width="11" height="12" rx="1" stroke="var(--text2)"/>
  <rect x="25" y="8" width="11" height="12" rx="1" stroke="var(--text2)"/>
  <rect x="37" y="8" width="11" height="12" rx="1" fill="var(--green)" stroke="var(--green)"/>
  <rect x="49" y="8" width="11" height="12" rx="1" stroke="var(--text2)"/>
  <rect x="61" y="8" width="11" height="12" rx="1" stroke="var(--text2)"/>
  <rect x="9" y="42" width="26" height="26" rx="1" stroke="var(--green)"/>
  <line x1="22" y1="42" x2="22" y2="68" stroke="var(--green)"/>
  <line x1="9" y1="55" x2="35" y2="55" stroke="var(--green)"/>
  <polyline points="12,52 15,55 20,46" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="45" cy="58" r="3" stroke="var(--text2)"/>
  <line x1="48" y1="58" x2="54" y2="58" stroke="var(--text2)"/>
  <circle cx="57" cy="58" r="3" stroke="var(--text2)"/>
  <line x1="60" y1="58" x2="65" y2="58" stroke="var(--green)"/>
  <circle cx="69" cy="58" r="4" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: GapDetector.lean lines 484-504 (scan loop body)
  url: https://doi.org/10.5040/9781350875371
  doi: 10.5040/9781350875371
-/

import PhysProof.Foundations.ItFromBit.GapCorrectnessStructureScanChecks
import Mathlib.Util.AssertNoSorry

/-!
# GapCorrectnessStructure: Active Proof Targets

The lightweight, frequently-edited portion of the bitmap correctness proof.
Contains only algebraic proofs and the active sorrys. No `native_decide` proofs.
Imports verified scan body properties from `GapCorrectnessStructureScanChecks`.

## Active sorrys

- **scanBody_stateEq**: full post-state equality (field unification gap, session 186)
- **bitmapScanLoop_postState**: scan loop induction on tail length
- **bitmap_nonzero_tail_eq_canonical**: LHS = canonical output
-/

set_option autoImplicit false

namespace PhysProof
-- session 187: split for build speed (0 native_decide in this file)

/-- The single-byte bfRun on scanBody gives the EXACT expected state.
Combines three sources:
- scanBody_tapeCheck: tape equality at cells {-1, ..., 21}
- scanBody_wideTapeCheck: tape = 0 at cells {-601, ..., -2} and {22, ..., 614}
- bfRun_tape_far: tape preserved at cells |j-13| > 600 (i.e., j < -587 or j > 613)
Together, these cover all of Int for the tape function. -/
private theorem scanBody_stateEq (c8 c9 c10 counter v : UInt8)
    (hc8 : c8 = 0 ∨ c8 = 1) (hc9 : c9 = 0 ∨ c9 = 1)
    (hc10 : c10 = 0 ∨ c10 = 1) (hctr : 1 ≤ counter.toNat ∧ counter.toNat ≤ 31) :
    bfRun scanBody
      (mkBitmapScanState c8 c9 c10 counter [v]) 600 =
    some (mkBitmapScanState c8 c9 (cell10Update c10 v) (counter - 1) []) := by
  -- Step 1: Get the result state and field properties
  obtain ⟨r, hr_run, hr8, hr9, hr10, hr12, hr13, hr_ptr, hr_out⟩ :=
    scanBody_postState_single c8 c9 c10 counter v hc8 hc9 hc10 hctr
  -- Rewrite goal LHS: unfold mkBitmapScanState only on the LHS to match hr_run
  conv_lhs => rw [show mkBitmapScanState c8 c9 c10 counter [v] =
    { tape := fun j =>
        if j == 8 then c8 else if j == 9 then c9
        else if j == 10 then c10 else if j == 11 then (0 : UInt8)
        else if j == 12 then 0 else if j == 13 then counter
        else 0,
      pointer := 13, inputBuf := [v], outputBuf := [] }
    from rfl]
  rw [hr_run]
  -- Goal: some r = some (mkBitmapScanState c8 c9 (cell10Update c10 v) (counter-1) [])
  congr 1
  -- Step 2: Extract tape checks (about the same bfRun result r)
  have htapeCheck := scanBody_tapeCheck_correct c8 c9 hc8 hc9
  unfold scanBody_tapeCheck at htapeCheck
  rw [List.all_eq_true] at htapeCheck
  have hc10_mem : c10.toNat ∈ ([0, 1] : List Nat) := by
    rcases hc10 with rfl | rfl <;> simp
  have hc10_check := htapeCheck c10.toNat hc10_mem
  rw [List.all_eq_true] at hc10_check
  have hcIdx_mem : counter.toNat - 1 ∈ List.range 31 := by
    rw [List.mem_range]; omega
  have hcIdx_check := hc10_check (counter.toNat - 1) hcIdx_mem
  rw [List.all_eq_true] at hcIdx_check
  have hv_mem : v.toNat ∈ List.range 256 := by
    rw [List.mem_range]; exact Nat.lt_of_lt_of_le v.toNat_lt (by omega)
  have hv_check := hcIdx_check v.toNat hv_mem
  have hctr_eq : (counter.toNat - 1 + 1).toUInt8 = counter := by
    have : counter.toNat - 1 + 1 = counter.toNat := Nat.sub_add_cancel hctr.1
    rw [this, Nat.toUInt8, UInt8.ofNat_toNat]
  have hc10_eq : c10.toNat.toUInt8 = c10 := by
    rw [Nat.toUInt8, UInt8.ofNat_toNat]
  have hv_eq : v.toNat.toUInt8 = v := by
    rw [Nat.toUInt8, UInt8.ofNat_toNat]
  simp (config := { zeta := true }) only [] at hv_check
  simp only [hctr_eq, hc10_eq, hv_eq] at hv_check
  -- Connect tapeCheck to r via hr_run
  rw [hr_run] at hv_check
  simp only [Bool.and_eq_true, beq_iff_eq] at hv_check
  obtain ⟨⟨⟨htape_range, htape_neg1⟩, htape_21⟩, hinpBuf⟩ := hv_check
  rw [List.all_eq_true] at htape_range
  simp only [beq_iff_eq] at htape_range
  -- Step 3: Wide tape zeroes
  obtain ⟨hwide_neg, hwide_pos⟩ :=
    scanBody_wideTape_extract c8 c9 c10 counter v hc8 hc9 hc10
      hctr r hr_run
  -- Step 4: Far tape preservation
  have hfar : ∀ (j : Int), (j - 13).natAbs > 600 →
      r.tape j = (mkBitmapScanState c8 c9 c10 counter [v]).tape j := by
    intro j hj
    exact bfRun_tape_far scanBody
      (mkBitmapScanState c8 c9 c10 counter [v]) 600 r
      hr_run j (by simp [mkBitmapScanState]; exact hj)
  -- Step 5: Assemble BFState equality
  apply BFState.eq_of_all_eq
  · -- tape
    funext j
    simp only [mkBitmapScanState, beq_iff_eq]
    by_cases hj_near : ∃ n : Nat, n < 21 ∧ j = (n : Int)
    · obtain ⟨n, hn_lt, rfl⟩ := hj_near
      exact htape_range n (List.mem_range.mpr hn_lt)
    · by_cases hj_neg1 : j = -1
      · subst hj_neg1; exact htape_neg1
      · by_cases hj_21 : j = 21
        · subst hj_21; exact htape_21
        · -- j outside {-1, ..., 21}
          have hj_outside : j < -1 ∨ j > 21 := by
            by_contra h
            push_neg at h
            obtain ⟨hlo, hhi⟩ := h
            apply hj_near
            exact ⟨(j - 0).toNat, by omega, by omega⟩
          -- Expected tape at j outside {8,...,13} is 0
          have hj_exp : (if j = 8 then c8
              else if j = 9 then c9
              else if j = 10 then cell10Update c10 v
              else if j = 11 then (0 : UInt8)
              else if j = 12 then (0 : UInt8)
              else if j = 13 then (counter - 1)
              else (0 : UInt8)) = 0 := by
            split_ifs with h8 h9 h10 h11 h12 h13
            -- j=8..13 contradicts hj_outside; else branch is 0=0
            all_goals first
              | rfl
              | (rcases hj_outside with hlt | hgt <;> omega)
          rw [hj_exp]
          -- r.tape j = 0: three cases based on range
          by_cases hj_lo : j ≥ -601
          · by_cases hj_hi : j ≤ 614
            · rcases hj_outside with hlt | hgt
              · -- j in [-601, -2]
                have : (-j - 2).toNat < 600 := by omega
                have := hwide_neg (-j - 2).toNat this
                convert this using 1; congr 1; omega
              · -- j in [22, 614]
                have : (j - 22).toNat < 593 := by omega
                have := hwide_pos (j - 22).toNat this
                convert this using 1; congr 1; omega
            · -- j > 614, so |j - 13| > 600
              rw [hfar j (by omega)]
              simp only [mkBitmapScanState, beq_iff_eq]
              split_ifs <;> first | rfl | omega
          · -- j < -601, so |j - 13| > 600
            rw [hfar j (by omega)]
            simp only [mkBitmapScanState, beq_iff_eq]
            split_ifs <;> first | rfl | omega
  · -- pointer
    exact hr_ptr
  · -- inputBuf
    exact hinpBuf
  · -- outputBuf
    exact hr_out

/-- Stepping through the 3 prefix instructions of scanBody reduces to scanBodySuffix
at fuel n. For any `buf` (the remaining inputBuf after reading `v`):
  bfRun scanBody (mkBitmapScanState c8 c9 c10 counter (v :: buf)) (n + 3) =
  bfRun scanBodySuffix mid_state n
where mid_state has tape updated by decrement+input, pointer at 12, inputBuf = buf. -/
private theorem scanBody_prefix_step (c8 c9 c10 counter v : UInt8) (buf : List UInt8)
    (hctr : counter ≠ 0) (n : Nat) :
    bfRun scanBody (mkBitmapScanState c8 c9 c10 counter (v :: buf)) (n + 3) =
    bfRun scanBodySuffix
      { tape := fun j =>
          if j == 8 then c8 else if j == 9 then c9
          else if j == 10 then c10 else if j == 11 then (0 : UInt8)
          else if j == 12 then v else if j == 13 then (counter - 1)
          else 0,
        pointer := 12, inputBuf := buf, outputBuf := [] } n := by
  -- Unfold scanBody to expose the 3 prefix instructions
  unfold scanBody
  -- Step 1: .decrement at pointer 13 -> tape[13] := counter - 1
  rw [show n + 3 = (n + 2) + 1 from by omega,
      bfRun_succ_exec _ _ (n + 2) _ _ rfl]
  -- Step 2: .moveLeft -> pointer := 12
  rw [show n + 2 = (n + 1) + 1 from by omega,
      bfRun_succ_exec _ _ (n + 1) _ _ rfl]
  -- Step 3: .input reads v from inputBuf -> tape[12] := v, inputBuf := buf
  rw [show n + 1 = n + 1 from rfl,
      bfRun_succ_exec _ _ n _ _ rfl]
  -- Now goal: bfRun scanBodySuffix computed_state n = bfRun scanBodySuffix target_state n
  -- The computed state after 3 steps should match the target state.
  -- The remaining program after 3 steps is [.loop [...], .moveRight] = scanBodySuffix
  change bfRun scanBodySuffix _ n = bfRun scanBodySuffix _ n
  congr 1
  apply BFState.eq_of_all_eq
  · -- tape equality: nested writes at 12, 13 over mkBitmapScanState = flat if-chain
    funext j
    simp only [BFState.write, BFState.current, mkBitmapScanState]
    split_ifs <;> simp_all [beq_iff_eq]
  · -- pointer = 12
    simp [BFState.write, mkBitmapScanState]
  · -- inputBuf = buf
    simp [BFState.write, mkBitmapScanState]
  · -- outputBuf = []
    simp [BFState.write, mkBitmapScanState]

-- Running scanBody on inputBuf = v :: rest at fuel 600 gives mkBitmapScanState
-- with updated c10 and decremented counter, with inputBuf = rest.
-- Uses scanBody_prefix_step + scanBody_stateEq + bfRun_agreeModInput_noInput.
private theorem scanBody_inputBuf_ext (c8 c9 c10 counter : UInt8) (v : UInt8) (rest : List UInt8)
    (hc8 : c8 = 0 ∨ c8 = 1) (hc9 : c9 = 0 ∨ c9 = 1)
    (hc10 : c10 = 0 ∨ c10 = 1) (hctr : 1 ≤ counter.toNat ∧ counter.toNat ≤ 31) :
    bfRun scanBody (mkBitmapScanState c8 c9 c10 counter (v :: rest)) 600 =
      some { (mkBitmapScanState c8 c9 (cell10Update c10 v) (counter - 1) []) with
             inputBuf := rest } := by
  have hctr_ne : counter ≠ 0 := by intro h; subst h; simp at hctr
  have hnoInput := scanBodySuffix_noInput
  let mid_tape : Int → UInt8 := fun j =>
    if j == 8 then c8 else if j == 9 then c9
    else if j == 10 then c10 else if j == 11 then (0 : UInt8)
    else if j == 12 then v else if j == 13 then (counter - 1)
    else 0
  let mid_single : BFState :=
    { tape := mid_tape, pointer := 12, inputBuf := [], outputBuf := [] }
  let mid_multi : BFState :=
    { tape := mid_tape, pointer := 12, inputBuf := rest, outputBuf := [] }
  let expected := mkBitmapScanState c8 c9 (cell10Update c10 v) (counter - 1) []
  -- From scanBody_stateEq: exact result for single input
  have hsingle := scanBody_stateEq c8 c9 c10 counter v hc8 hc9 hc10 hctr
  -- Step through prefix for single-input case: fuel 600 = 597 + 3
  have hstep_single : bfRun scanBody (mkBitmapScanState c8 c9 c10 counter [v]) 600 =
      bfRun scanBodySuffix mid_single 597 := by
    exact scanBody_prefix_step c8 c9 c10 counter v [] hctr_ne 597
  -- Derive suffix result on single input at exact fuel 597
  have hsuffix_597 : bfRun scanBodySuffix mid_single 597 = some expected := by
    rw [← hstep_single]; exact hsingle
  -- Step through prefix for multi-input case
  have hstep_multi : bfRun scanBody (mkBitmapScanState c8 c9 c10 counter (v :: rest)) 600 =
      bfRun scanBodySuffix mid_multi 597 := by
    exact scanBody_prefix_step c8 c9 c10 counter v rest hctr_ne 597
  -- agreeModInput: single and multi mid-states agree on tape, pointer, outputBuf
  have hmid_agree : BFState.agreeModInput mid_single mid_multi := ⟨rfl, rfl, rfl⟩
  -- Apply agreeModInput at the exact fuel 597
  have hagree := bfRun_agreeModInput_noInput scanBodySuffix
    mid_single mid_multi 597 hnoInput hmid_agree expected hsuffix_597
  obtain ⟨r2, hr2_run, hr2_agree⟩ := hagree
  have hr2_inp : r2.inputBuf = rest :=
    bfRun_noInput_preserves_inputBuf scanBodySuffix mid_multi 597 hnoInput r2 hr2_run
  -- Combine: bfRun scanBody s_multi 600 = bfRun suffix mid_multi 597 = some r2
  rw [hstep_multi, hr2_run]
  -- Show r2 = { expected with inputBuf := rest }
  congr 1
  obtain ⟨htape_eq, hptr_eq, hout_eq⟩ := hr2_agree
  apply BFState.eq_of_all_eq
  · rw [htape_eq]
  · rw [hptr_eq]
  · exact hr2_inp
  · rw [hout_eq]

/- Old proof sketch removed (session 182). The infrastructure is complete:
   scanBody_stateEq (sorry: tape frame condition) + bfRun_append decomposition +
   agreeModInput on suffix + noInput preservation. The remaining gap is proving
   that bfRun_append returns the same fuel remainder for both [v] and v::rest
   inputs (since the prefix is the same program on states differing only in inputBuf).
   An alternative approach (avoiding bfRun_append) is to manually step through
   the 3 prefix instructions via bfRun_succ_exec, but this requires proving
   the intermediate BFState equality after each step (50+ lines of by_cases on Int). -/
/-  have hctr_ne : counter ≠ 0 := by intro h; subst h; simp at hctr
  -- Define intermediate states after prefix
  let mid_tape : Int → UInt8 := fun j =>
    if j == 8 then c8 else if j == 9 then c9
    else if j == 10 then c10 else if j == 11 then (0 : UInt8)
    else if j == 12 then v else if j == 13 then (counter - 1)
    else 0
  let mid_single : BFState := { tape := mid_tape, pointer := 12, inputBuf := [], outputBuf := [] }
  let mid_multi : BFState := { tape := mid_tape, pointer := 12, inputBuf := rest, outputBuf := [] }
  have hmid_agree : BFState.agreeModInput mid_single mid_multi := ⟨rfl, rfl, rfl⟩
  -- Prefix runs: both produce mid states at fuel 3
  have hprefix_single := scanBodyPrefix_run c8 c9 c10 counter v [] hctr_ne
  have hprefix_multi := scanBodyPrefix_run c8 c9 c10 counter v rest hctr_ne
  -- Lift prefix runs to fuel 600 using fuel_mono
  have hprefix_single_600 : bfRun scanBodyPrefix (mkBitmapScanState c8 c9 c10 counter [v]) 600 =
      some mid_single := by
    rw [show (600 : Nat) = 3 + 597 from by omega]
    exact bfRun_fuel_mono _ _ 3 597 _ (by convert hprefix_single)
  have hprefix_multi_600 : bfRun scanBodyPrefix (mkBitmapScanState c8 c9 c10 counter (v :: rest)) 600 =
      some mid_multi := by
    rw [show (600 : Nat) = 3 + 597 from by omega]
    exact bfRun_fuel_mono _ _ 3 597 _ (by convert hprefix_multi)
  -- Use bfRun_append to decompose scanBody = prefix ++ suffix at fuel 600
  -- This gives us: bfRun scanBody s 600 = bfRun scanBodySuffix mid fuel'
  have happend_single := bfRun_append scanBodyPrefix scanBodySuffix
    (mkBitmapScanState c8 c9 c10 counter [v]) 600 mid_single hprefix_single_600
  obtain ⟨fuel_s, hfuel_s, happend_single_eq⟩ := happend_single
  have happend_multi := bfRun_append scanBodyPrefix scanBodySuffix
    (mkBitmapScanState c8 c9 c10 counter (v :: rest)) 600 mid_multi hprefix_multi_600
  obtain ⟨fuel_m, hfuel_m, happend_multi_eq⟩ := happend_multi
  -- From scanBody_stateEq: the full result on [v] input is known
  have hsingle_full := scanBody_stateEq c8 c9 c10 counter v hc8 hc9 hc10 hctr
  -- Rewrite to get: bfRun scanBodySuffix mid_single fuel_s = some expected
  rw [scanBody_eq_prefix_suffix, happend_single_eq] at hsingle_full
  let expected := mkBitmapScanState c8 c9 (cell10Update c10 v) (counter - 1) []
  -- Use agreeModInput on suffix: mid_single ≃ mid_multi, suffix has no input
  have hnoInput := scanBodySuffix_noInput
  have hagree_result := bfRun_agreeModInput_noInput scanBodySuffix
    mid_single mid_multi fuel_s hnoInput hmid_agree expected hsingle_full
  obtain ⟨r2, hr2_run, hr2_agree⟩ := hagree_result
  -- r2 agrees with expected on tape/pointer/output
  -- r2.inputBuf = rest (preserved by no-input suffix)
  have hr2_inp : r2.inputBuf = rest :=
    bfRun_noInput_preserves_inputBuf scanBodySuffix mid_multi fuel_s hnoInput r2 hr2_run
  -- Build the exact expected result
  have hr2_eq : r2 = { expected with inputBuf := rest } := by
    obtain ⟨htape_eq, hptr_eq, hout_eq⟩ := hr2_agree
    apply BFState.eq_of_all_eq
    · rw [htape_eq]; rfl
    · rw [hptr_eq]; rfl
    · exact hr2_inp
    · rw [hout_eq]; rfl
  -- KEY STEP: Show bfRun scanBodySuffix mid_multi fuel_m = some r2
  -- We have: bfRun scanBodySuffix mid_multi fuel_s = some r2 (hr2_run)
  -- We need it at fuel_m. Lift hr2_run to fuel 600, then show fuel_m result matches.
  -- bfRun suffix mid_multi 600 = some r2 (by fuel_mono from fuel_s ≤ 600)
  have hr2_run_600 : bfRun scanBodySuffix mid_multi 600 = some r2 := by
    rw [show (600 : Nat) = fuel_s + (600 - fuel_s) from by omega]
    exact bfRun_fuel_mono _ _ fuel_s (600 - fuel_s) r2 hr2_run
  -- happend_multi_eq: bfRun scanBody s_multi 600 = bfRun suffix mid_multi fuel_m
  -- We also have: bfRun scanBody s_multi 600 rewrites to bfRun suffix mid_multi fuel_m
  -- And bfRun suffix mid_multi 600 = some r2.
  -- Since fuel_m ≤ 600, we use fuel_mono to lift from fuel_m to 600:
  -- IF bfRun suffix mid_multi fuel_m = some r2' THEN
  --   bfRun suffix mid_multi 600 = some r2' (by fuel_mono)
  --   And we know bfRun suffix mid_multi 600 = some r2
  --   So r2' = r2.
  -- But we don't yet know bfRun at fuel_m gives some result.
  -- HOWEVER: we know the LHS (bfRun scanBody s_multi 600) gives some result:
  -- From happend_multi_eq, it equals bfRun suffix mid_multi fuel_m.
  -- And bfRun suffix mid_multi 600 = some r2.
  -- So bfRun suffix mid_multi fuel_m = some r2' for some r2', and
  -- fuel_mono gives bfRun suffix mid_multi 600 = some r2'.
  -- Since also = some r2, we get r2' = r2 by Option.some.inj.
  -- But how to show fuel_m gives some result? From the overall program:
  -- bfRun scanBody s_multi 600 = bfRun suffix mid_multi fuel_m (happend_multi_eq)
  -- We need to show the LHS gives some result.
  -- We can verify this from the following: the scanBody runs the same instructions
  -- as for the single input case, but with different inputBuf for the suffix.
  -- Actually, we know bfRun scanBody s_multi 600 is well-defined.
  -- Let's just check if it gives some:
  -- We know bfRun suffix mid_multi 600 = some r2. Since fuel_m ≤ 600,
  -- the suffix might need more than fuel_m steps. But actually the suffix
  -- takes the same number of steps regardless of inputBuf (no-input program!).
  -- bfRun suffix mid_single fuel_s = some expected (from hsingle_full)
  -- So the suffix terminates in ≤ fuel_s steps on mid_single.
  -- Since mid_multi has the same tape/pointer/output, the suffix takes the same steps.
  -- So bfRun suffix mid_multi fuel_s = some r2 (already proved: hr2_run).
  -- Since the suffix terminates in the same number of steps on both states,
  -- fuel_s = fuel_m (both represent 600 - prefix_steps, and prefix takes same steps).
  -- Let's prove fuel_s = fuel_m directly by observing the prefix is the same program:
  -- bfRun_append constructs fuel' from the induction in bfRun. The fuel consumed
  -- depends only on the bfExecOne steps of the prefix, which are determined by
  -- the prefix program and the tape/pointer (not inputBuf for decrement, moveLeft).
  -- For .input, it depends on whether inputBuf is nonempty.
  -- Both [v] and (v :: rest) are nonempty, so .input takes 1 step in both cases.
  -- Therefore the prefix takes the same number of steps => fuel_s = fuel_m.
  --
  -- CONCRETE PROOF: compute fuel_s and fuel_m exactly.
  -- bfRun [.decrement, .moveLeft, .input] s 600 takes exactly 3 steps (each instruction
  -- is one bfExecOne step). After bfExecOne, the remaining program shrinks by 1 instruction.
  -- bfRun_append unfolds: fuel' = fuel - (number of bfRun steps consumed by prefix) = 600 - 3 = 597.
  -- But bfRun_append's inductive proof doesn't give us this directly.
  --
  -- PRAGMATIC FIX: prove the prefix takes exactly 3 steps by proving
  -- bfRun (prefix ++ suffix) s 600 = bfRun suffix mid (600 - 3) directly.
  -- Actually, I'll just prove bfRun scanBody s_multi 600 = some {expected with inputBuf := rest}
  -- by combining the prefix run and suffix run without using bfRun_append.
  -- APPROACH: Unfold bfRun at fuel 600 for the full scanBody, step through the prefix
  -- manually (3 steps: decrement, moveLeft, input), then use bfRun_fuel_mono + hr2_run.
  -- scanBody s_multi 600 takes 1 step (decrement) leaving scanBody[1:] at fuel 599
  -- then 1 step (moveLeft) leaving scanBody[2:] at fuel 598
  -- then 1 step (input) leaving scanBodySuffix at fuel 597 with mid_multi
  -- So bfRun scanBody s_multi 600 = bfRun scanBodySuffix mid_multi 597
  -- And since bfRun suffix mid_multi fuel_s = some r2 with fuel_s ≤ 600,
  -- we just need fuel_s ≤ 597.
  -- fuel_s comes from bfRun_append with total fuel 600. The prefix uses 3 fuel steps.
  -- bfRun_append's proof peels off 3 succ steps => fuel_s = 600 - 3 = 597.
  -- So fuel_s = 597 and bfRun suffix mid_multi 597 = some r2.
  --
  -- Actually, let me just use bfRun directly. The scanBody is a concrete 5-element list.
  -- After 3 bfRun steps (decrement, moveLeft, input), we're left with scanBodySuffix at fuel 597.
  -- Let me prove: bfRun scanBody s 600 = bfRun scanBodySuffix mid 597
  -- where mid is the state after 3 prefix steps.
  -- This avoids bfRun_append entirely!
  have hstep1 : bfRun scanBody (mkBitmapScanState c8 c9 c10 counter (v :: rest)) 600 =
      bfRun scanBodySuffix mid_multi 597 := by
    -- scanBody = [.decrement, .moveLeft, .input, .loop [...], .moveRight]
    -- = scanBodyPrefix ++ scanBodySuffix
    -- Step through 3 bfRun steps manually
    simp only [scanBody, bfRun, bfExecOne, BFState.current, BFState.write, mkBitmapScanState]
    simp only [show ((13 : Int) == 8) = false from by decide,
      show ((13 : Int) == 9) = false from by decide,
      show ((13 : Int) == 10) = false from by decide,
      show ((13 : Int) == 11) = false from by decide,
      show ((13 : Int) == 12) = false from by decide,
      show ((13 : Int) == 13) = true from by decide,
      show ((12 : Int) == 13) = false from by decide,
      show ((12 : Int) == 12) = true from by decide,
      ite_true, ite_false, List.isEmpty]
    -- After the 3 steps, we have bfRun scanBodySuffix mid_multi 597
    -- Need to show the remaining bfRun matches
    congr 1
    · rfl  -- scanBodySuffix
    · -- mid_multi: show the intermediate state matches
      congr 1  -- BFState
      funext j
      simp only [mid_tape]
      by_cases h13 : j = 13
      · subst h13; simp [show ((13 : Int) == 12) = false from by decide,
          show ((13 : Int) == 13) = true from by decide]; rfl
      · by_cases h12 : j = 12
        · subst h12; simp [show ((12 : Int) == 12) = true from by decide,
            show ((12 : Int) == 13) = false from by decide]
        · simp only [show (j == 12) = false from by simp [beq_iff_eq, h12],
            show (j == 13) = false from by simp [beq_iff_eq, h13], ite_false]
          by_cases h8 : j = 8
          · subst h8; simp [show ((8 : Int) == 13) = false from by decide,
              show ((8 : Int) == 8) = true from by decide]
          · by_cases h9 : j = 9
            · subst h9; simp [show ((9 : Int) == 13) = false from by decide,
                show ((9 : Int) == 8) = false from by decide,
                show ((9 : Int) == 9) = true from by decide]
            · by_cases h10 : j = 10
              · subst h10; simp [show ((10 : Int) == 13) = false from by decide,
                  show ((10 : Int) == 8) = false from by decide,
                  show ((10 : Int) == 9) = false from by decide,
                  show ((10 : Int) == 10) = true from by decide]
              · by_cases h11 : j = 11
                · subst h11; simp [show ((11 : Int) == 13) = false from by decide,
                    show ((11 : Int) == 8) = false from by decide,
                    show ((11 : Int) == 9) = false from by decide,
                    show ((11 : Int) == 10) = false from by decide,
                    show ((11 : Int) == 11) = true from by decide]
                · simp [show (j == 8) = false from by simp [beq_iff_eq, h8],
                    show (j == 9) = false from by simp [beq_iff_eq, h9],
                    show (j == 10) = false from by simp [beq_iff_eq, h10],
                    show (j == 11) = false from by simp [beq_iff_eq, h11],
                    show (j == 13) = false from by simp [beq_iff_eq, h13]]
  rw [hstep1]
  -- Now goal: bfRun scanBodySuffix mid_multi 597 = some {expected with inputBuf := rest}
  -- We have hr2_run: bfRun scanBodySuffix mid_multi fuel_s = some r2
  -- and hr2_eq: r2 = {expected with inputBuf := rest}
  -- We need to show fuel_s ≥ 597 (not generally true) OR directly prove the 597 case.
  -- Actually: the single-input case gives us:
  -- bfRun scanBody (mkBitmapScanState ... [v]) 600 = some expected
  -- By the same 3-step prefix unfolding:
  -- bfRun scanBodySuffix mid_single 597 = some expected
  -- Then bfRun_agreeModInput_noInput at fuel 597 gives us:
  -- bfRun scanBodySuffix mid_multi 597 = some r2'
  -- with r2' agreeing with expected on tape/ptr/out.
  -- And bfRun_noInput_preserves_inputBuf gives r2'.inputBuf = rest.
  -- So r2' = {expected with inputBuf := rest}. Done!
  have hstep1_single : bfRun scanBody (mkBitmapScanState c8 c9 c10 counter [v]) 600 =
      bfRun scanBodySuffix mid_single 597 := by
    simp only [scanBody, bfRun, bfExecOne, BFState.current, BFState.write, mkBitmapScanState]
    simp only [show ((13 : Int) == 8) = false from by decide,
      show ((13 : Int) == 9) = false from by decide,
      show ((13 : Int) == 10) = false from by decide,
      show ((13 : Int) == 11) = false from by decide,
      show ((13 : Int) == 12) = false from by decide,
      show ((13 : Int) == 13) = true from by decide,
      show ((12 : Int) == 13) = false from by decide,
      show ((12 : Int) == 12) = true from by decide,
      ite_true, ite_false, List.isEmpty]
    congr 1; · rfl
    · congr 1; funext j; simp only [mid_tape]
      by_cases h13 : j = 13
      · subst h13; simp [show ((13 : Int) == 12) = false from by decide,
          show ((13 : Int) == 13) = true from by decide]; rfl
      · by_cases h12 : j = 12
        · subst h12; simp [show ((12 : Int) == 12) = true from by decide,
            show ((12 : Int) == 13) = false from by decide]
        · simp only [show (j == 12) = false from by simp [beq_iff_eq, h12],
            show (j == 13) = false from by simp [beq_iff_eq, h13], ite_false]
          by_cases h8 : j = 8
          · subst h8; simp [show ((8 : Int) == 13) = false from by decide,
              show ((8 : Int) == 8) = true from by decide]
          · by_cases h9 : j = 9
            · subst h9; simp [show ((9 : Int) == 13) = false from by decide,
                show ((9 : Int) == 8) = false from by decide,
                show ((9 : Int) == 9) = true from by decide]
            · by_cases h10 : j = 10
              · subst h10; simp [show ((10 : Int) == 13) = false from by decide,
                  show ((10 : Int) == 8) = false from by decide,
                  show ((10 : Int) == 9) = false from by decide,
                  show ((10 : Int) == 10) = true from by decide]
              · by_cases h11 : j = 11
                · subst h11; simp [show ((11 : Int) == 13) = false from by decide,
                    show ((11 : Int) == 8) = false from by decide,
                    show ((11 : Int) == 9) = false from by decide,
                    show ((11 : Int) == 10) = false from by decide,
                    show ((11 : Int) == 11) = true from by decide]
                · simp [show (j == 8) = false from by simp [beq_iff_eq, h8],
                    show (j == 9) = false from by simp [beq_iff_eq, h9],
                    show (j == 10) = false from by simp [beq_iff_eq, h10],
                    show (j == 11) = false from by simp [beq_iff_eq, h11],
                    show (j == 13) = false from by simp [beq_iff_eq, h13]]
  -- Now: bfRun scanBody (... [v]) 600 = some expected (scanBody_stateEq)
  -- And: bfRun scanBody (... [v]) 600 = bfRun suffix mid_single 597 (hstep1_single)
  -- So: bfRun suffix mid_single 597 = some expected
  have hsuffix_single : bfRun scanBodySuffix mid_single 597 = some expected := by
    rw [← hstep1_single]; exact scanBody_stateEq c8 c9 c10 counter v hc8 hc9 hc10 hctr
  -- Apply agreeModInput at fuel 597
  have hnoInput := scanBodySuffix_noInput
  have hagree := bfRun_agreeModInput_noInput scanBodySuffix
    mid_single mid_multi 597 hnoInput hmid_agree expected hsuffix_single
  obtain ⟨r2, hr2_run, hr2_agree⟩ := hagree
  have hr2_inp : r2.inputBuf = rest :=
    bfRun_noInput_preserves_inputBuf scanBodySuffix mid_multi 597 hnoInput r2 hr2_run
  rw [hr2_run]
  congr 1
  obtain ⟨htape_eq, hptr_eq, hout_eq⟩ := hr2_agree
  apply BFState.eq_of_all_eq
  · rw [htape_eq]; rfl
  · rw [hptr_eq]; rfl
  · exact hr2_inp
  · rw [hout_eq]; rfl
  -/

/-- The scan loop produces the expected post-state after processing n bytes.
By induction on n: each iteration runs scanBody (which produces a determined
post-state by scanBody_stateEq), then re-enters the loop with counter decremented. -/
private theorem bitmapScanLoop_postState (c8 c9 c10 : UInt8) (tail : List UInt8) (n : Nat)
    (hc8 : c8 = 0 ∨ c8 = 1) (hc9 : c9 = 0 ∨ c9 = 1)
    (hc10 : c10 = 0 ∨ c10 = 1) (htlen : tail.length = n) (hn : n ≤ 31)
    (fuel : Nat) (hfuel : n * 602 + 1 ≤ fuel) :
    ∃ s', bfRun bitmapScanLoop
      (mkBitmapScanState c8 c9 c10 n.toUInt8 tail) fuel = some s' ∧
      s'.tape 8 = c8 ∧ s'.tape 9 = c9 ∧
      s'.tape 10 = cell10AfterScan c10 tail ∧
      s'.tape 12 = 0 ∧ s'.tape 13 = 0 ∧
      s'.pointer = 13 ∧ s'.outputBuf = [] ∧ s'.inputBuf = [] := by
  induction n generalizing c10 tail fuel with
  | zero =>
    -- tail = [], counter = 0. Loop exits immediately.
    have htail_nil : tail = [] := by
      cases tail with | nil => rfl | cons _ _ => simp at htlen
    subst htail_nil
    -- Nat.toUInt8 0 = 0
    have h0 : Nat.toUInt8 0 = (0 : UInt8) := by decide
    rw [h0, bitmapScanLoop_eq_loop_scanBody]
    have hcur : (mkBitmapScanState c8 c9 c10 0 []).tape
        (mkBitmapScanState c8 c9 c10 0 []).pointer = 0 := by
      simp [mkBitmapScanState]
    obtain ⟨fuel', rfl⟩ : ∃ k, fuel = k + 1 := ⟨fuel - 1, by omega⟩
    rw [bfRun_loop_exit scanBody (mkBitmapScanState c8 c9 c10 0 [])
      fuel' hcur]
    exact ⟨_, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  | succ m ih =>
    -- tail = v :: rest, counter = (m+1).toUInt8
    obtain ⟨v, rest, rfl⟩ : ∃ v rest, tail = v :: rest := by
      cases tail with
      | nil => simp at htlen
      | cons v rest => exact ⟨v, rest, rfl⟩
    have hrest_len : rest.length = m := by simp at htlen; exact htlen
    -- cell10Update preserves the {0,1} invariant
    have hc10' : cell10Update c10 v = 0 ∨ cell10Update c10 v = 1 := by
      unfold cell10Update; split_ifs <;> [exact hc10; exact Or.inr rfl]
    -- Counter: (m+1).toUInt8
    set counter := Nat.toUInt8 (m + 1) with hcounter_def
    have hctr_toNat : counter.toNat = m + 1 :=
      Nat.mod_eq_of_lt (by omega : m + 1 < 256)
    have hctr_ne : counter ≠ 0 := by
      intro h; have : counter.toNat = 0 := by rw [h]; rfl
      omega
    have hctr_range : 1 ≤ counter.toNat ∧ counter.toNat ≤ 31 := by
      rw [hctr_toNat]; omega
    -- counter - 1 = m.toUInt8
    have hctr_pred : counter - 1 = Nat.toUInt8 m := by
      show Nat.toUInt8 (m + 1) - 1 = Nat.toUInt8 m
      simp [Nat.toUInt8]
    -- Step 1: Unfold bitmapScanLoop as [.loop scanBody]
    rw [bitmapScanLoop_eq_loop_scanBody]
    -- Step 2: Loop step -- counter ≠ 0 so loop enters
    obtain ⟨fuel', rfl⟩ : ∃ k, fuel = k + 1 := ⟨fuel - 1, by omega⟩
    have htape_ptr : (mkBitmapScanState c8 c9 c10 counter (v :: rest)).tape
        (mkBitmapScanState c8 c9 c10 counter (v :: rest)).pointer ≠ 0 := by
      simp [mkBitmapScanState]; exact hctr_ne
    rw [bfRun_loop_step scanBody _ _ htape_ptr]
    -- Step 3: scanBody produces the expected intermediate state
    have hscan := scanBody_inputBuf_ext c8 c9 c10 counter v rest hc8 hc9 hc10 hctr_range
    -- Decompose via bfRun_append_fuel_ge
    obtain ⟨fuel'', hfuel''_ge, happend⟩ := bfRun_append_fuel_ge scanBody [.loop scanBody]
      (mkBitmapScanState c8 c9 c10 counter (v :: rest)) 600 (fuel' - 600)
      _ hscan
    rw [show 600 + (fuel' - 600) = fuel' from by omega] at happend
    rw [happend]
    -- Step 4: The intermediate state equals mkBitmapScanState with updated fields
    have hs_mid_eq :
        { (mkBitmapScanState c8 c9 (cell10Update c10 v) (counter - 1) []) with
          inputBuf := rest } =
        mkBitmapScanState c8 c9 (cell10Update c10 v) (Nat.toUInt8 m) rest := by
      simp [mkBitmapScanState, hctr_pred]
    rw [← bitmapScanLoop_eq_loop_scanBody, hs_mid_eq]
    -- Step 5: cell10AfterScan unfolds over cons
    have hc10_scan : cell10AfterScan c10 (v :: rest) =
        cell10AfterScan (cell10Update c10 v) rest := by
      simp [cell10AfterScan, List.foldl]
    rw [hc10_scan]
    -- Step 6: Apply induction hypothesis
    have hm_le : m ≤ 31 := by omega
    set_option maxRecDepth 4096 in
    have hfuel_ih : m * 602 + 1 ≤ fuel'' := by omega
    exact ih (cell10Update c10 v) rest hc10' hrest_len hm_le fuel'' hfuel_ih

/-- Full-state version: the scan loop maps mkBitmapScanState to mkBitmapScanState.
Direct induction proof — same structure as bitmapScanLoop_postState but gives
exact BFState equality (not just individual cell values). -/
private theorem bitmapScanLoop_fullState (c8 c9 c10 : UInt8) (tail : List UInt8) (n : Nat)
    (hc8 : c8 = 0 ∨ c8 = 1) (hc9 : c9 = 0 ∨ c9 = 1)
    (hc10 : c10 = 0 ∨ c10 = 1) (htlen : tail.length = n) (hn : n ≤ 31)
    (fuel : Nat) (hfuel : n * 602 + 1 ≤ fuel) :
    bfRun bitmapScanLoop
      (mkBitmapScanState c8 c9 c10 n.toUInt8 tail) fuel =
    some (mkBitmapScanState c8 c9 (cell10AfterScan c10 tail) 0 []) := by
  induction n generalizing c10 tail fuel with
  | zero =>
    have htail_nil : tail = [] := by
      cases tail with | nil => rfl | cons _ _ => simp at htlen
    subst htail_nil
    have h0 : Nat.toUInt8 0 = (0 : UInt8) := by decide
    rw [h0, bitmapScanLoop_eq_loop_scanBody]
    have hcur : (mkBitmapScanState c8 c9 c10 0 []).tape
        (mkBitmapScanState c8 c9 c10 0 []).pointer = 0 := by
      simp [mkBitmapScanState]
    obtain ⟨fuel', rfl⟩ : ∃ k, fuel = k + 1 := ⟨fuel - 1, by omega⟩
    rw [bfRun_loop_exit scanBody (mkBitmapScanState c8 c9 c10 0 []) fuel' hcur]
    simp [cell10AfterScan]
  | succ m ih =>
    obtain ⟨v, rest, rfl⟩ : ∃ v rest, tail = v :: rest := by
      cases tail with | nil => simp at htlen | cons v rest => exact ⟨v, rest, rfl⟩
    have hrest_len : rest.length = m := by simp at htlen; exact htlen
    have hc10' : cell10Update c10 v = 0 ∨ cell10Update c10 v = 1 := by
      unfold cell10Update; split_ifs <;> [exact hc10; exact Or.inr rfl]
    set counter := Nat.toUInt8 (m + 1) with hcounter_def
    have hctr_toNat : counter.toNat = m + 1 :=
      Nat.mod_eq_of_lt (by omega : m + 1 < 256)
    have hctr_ne : counter ≠ 0 := by
      intro h; have : counter.toNat = 0 := by rw [h]; rfl
      omega
    have hctr_range : 1 ≤ counter.toNat ∧ counter.toNat ≤ 31 := by
      rw [hctr_toNat]; omega
    have hctr_pred : counter - 1 = Nat.toUInt8 m := by
      show Nat.toUInt8 (m + 1) - 1 = Nat.toUInt8 m
      simp [Nat.toUInt8]
    rw [bitmapScanLoop_eq_loop_scanBody]
    obtain ⟨fuel', rfl⟩ : ∃ k, fuel = k + 1 := ⟨fuel - 1, by omega⟩
    have htape_ptr : (mkBitmapScanState c8 c9 c10 counter (v :: rest)).tape
        (mkBitmapScanState c8 c9 c10 counter (v :: rest)).pointer ≠ 0 := by
      simp [mkBitmapScanState]; exact hctr_ne
    rw [bfRun_loop_step scanBody _ _ htape_ptr]
    have hscan := scanBody_inputBuf_ext c8 c9 c10 counter v rest hc8 hc9 hc10 hctr_range
    obtain ⟨fuel'', hfuel''_ge, happend⟩ := bfRun_append_fuel_ge scanBody [.loop scanBody]
      (mkBitmapScanState c8 c9 c10 counter (v :: rest)) 600 (fuel' - 600)
      _ hscan
    rw [show 600 + (fuel' - 600) = fuel' from by omega] at happend
    rw [happend]
    have hs_mid_eq :
        { (mkBitmapScanState c8 c9 (cell10Update c10 v) (counter - 1) []) with
          inputBuf := rest } =
        mkBitmapScanState c8 c9 (cell10Update c10 v) (Nat.toUInt8 m) rest := by
      simp [mkBitmapScanState, hctr_pred]
    rw [← bitmapScanLoop_eq_loop_scanBody, hs_mid_eq]
    have hc10_scan : cell10AfterScan c10 (v :: rest) =
        cell10AfterScan (cell10Update c10 v) rest := by
      simp [cell10AfterScan, List.foldl]
    rw [hc10_scan]
    have hm_le : m ≤ 31 := by omega
    set_option maxRecDepth 4096 in
    have hfuel_ih : m * 602 + 1 ≤ fuel'' := by omega
    exact ih (cell10Update c10 v) rest hc10' hrest_len hm_le fuel'' hfuel_ih

private theorem bitmap_nonzero_tail_eq_canonical (byte0 : UInt8)
    (tail : List UInt8) (htlen : tail.length = 31)
    (htany : tail.any (· != 0) = true) :
    bfRunOnInput gapDetectorBitmapAST (byte0 :: tail) 40000 =
    bfRunOnInput gapDetectorBitmapAST
      (byte0 :: (1 : UInt8) :: List.replicate 30 (0 : UInt8)) 40000 := by
  -- Both sides are bfRunOnInput on the same program with the same byte0.
  -- We show both equal some (bitmapExpected byte0 true).
  -- RHS: by bitmap_run_nonzero_tail lifted to fuel 40000.
  have hRHS : bfRunOnInput gapDetectorBitmapAST
      (byte0 :: (1 : UInt8) :: List.replicate 30 (0 : UInt8)) 40000 =
      some (bitmapExpected byte0 true) := by
    rw [show (40000 : Nat) = 22000 + 18000 from by omega]
    exact bfRunOnInput_fuel_mono _ _ 22000 18000 _ (bitmap_run_nonzero_tail byte0)
  rw [hRHS]
  -- Goal: bfRunOnInput gapDetectorBitmapAST (byte0 :: tail) 40000 =
  --       some (bitmapExpected byte0 true)
  -- Strategy: decompose program into phases14 ++ scanLoop ++ phase6,
  -- chain through each phase using bfRun_append_fuel_ge.

  -- Step 1: Decompose program
  have hdecomp := gapDetectorBitmapAST_decomp
  -- gapDetectorBitmapAST = bitmapPhases14 ++ bitmapScanLoop ++ bitmapPhase6

  -- Step 2: Get post-phases14 state via phases14_eq_mkBitmapScanState
  obtain ⟨c8, c9, c10, hc8, hc9, hc10, hphases14⟩ :=
    phases14_eq_mkBitmapScanState byte0 tail

  -- Step 3: Get post-scan state via bitmapScanLoop_fullState
  have hc10_after := cell10AfterScan_nonzero c10 tail htany
  have hfuel_scan : 31 * 602 + 1 ≤ 18663 := by omega
  have hscan := bitmapScanLoop_fullState c8 c9 c10 tail 31 hc8 hc9 hc10
    htlen (by omega) 18663 hfuel_scan
  rw [hc10_after] at hscan
  -- hscan : bfRun bitmapScanLoop (mkBitmapScanState c8 c9 c10 31 tail) 18663 =
  --         some (mkBitmapScanState c8 c9 1 0 [])
  -- But we need Nat.toUInt8 31 = 31
  have h31 : Nat.toUInt8 31 = (31 : UInt8) := by decide
  rw [h31] at hscan

  -- Step 4: Get phase6 result
  -- phase6_output_on_scanResult gives bfRun phase6 on mkBitmapScanState c8 c9 1 0 []
  obtain ⟨r6, hr6_run, hr6_out⟩ := phase6_output_on_scanResult c8 c9 hc8 hc9

  -- Save hphases14 before it gets modified by rewrites in the c_eq proof
  have hphases14_orig := hphases14

  -- Step 5: Get bitmapExpected correspondence
  -- Need canonical phases14 result to use phases14_phase6_gives_expected
  obtain ⟨c8', c9', c10', hc8', hc9', hc10', hphases14_can⟩ :=
    phases14_eq_mkBitmapScanState_canonical byte0

  -- Save hphases14_can before it gets modified
  have hphases14_can_orig := hphases14_can

  -- Show c8 = c8', c9 = c9' via agreeModInput
  have hc_eq : c8 = c8' ∧ c9 = c9' := by
    rw [bitmapPhases14_split] at hphases14_can hphases14
    -- Peel .input via bfRun_succ_exec for both (exact fuel 20999)
    have hexec_tail : bfExecOne ([BFInstruction.input] ++ bitmapPhases24)
        (BFState.initial (byte0 :: tail)) =
        some (bitmapPhases24,
          { tape := fun j => if j == (0 : Int) then byte0 else 0,
            pointer := 0, inputBuf := tail, outputBuf := [] }) := by
      simp [bfExecOne, BFState.initial, BFState.write, BFState.current]
    have hexec_can : bfExecOne ([BFInstruction.input] ++ bitmapPhases24)
        (BFState.initial (byte0 :: List.replicate 31 0)) =
        some (bitmapPhases24,
          { tape := fun j => if j == (0 : Int) then byte0 else 0,
            pointer := 0, inputBuf := List.replicate 31 0, outputBuf := [] }) := by
      simp [bfExecOne, BFState.initial, BFState.write, BFState.current]
    rw [show (21000 : Nat) = 20999 + 1 from by omega,
        bfRun_succ_exec _ _ 20999 _ _ hexec_tail] at hphases14
    rw [show (21000 : Nat) = 20999 + 1 from by omega,
        bfRun_succ_exec _ _ 20999 _ _ hexec_can] at hphases14_can
    -- Both now at exact fuel 20999
    let pt : BFState := { tape := fun i => if i == (0 : Int) then byte0 else 0,
                           pointer := 0, inputBuf := tail, outputBuf := [] }
    let pc : BFState := { tape := fun i => if i == (0 : Int) then byte0 else 0,
                           pointer := 0, inputBuf := List.replicate 31 0, outputBuf := [] }
    have ⟨r, hr_run, hr_agree⟩ := bfRun_agreeModInput_noInput bitmapPhases24
      pc pt 20999 bitmapPhases24_noInput (⟨rfl, rfl, rfl⟩ : BFState.agreeModInput pc pt)
      (mkBitmapScanState c8' c9' c10' 31 (List.replicate 31 0)) hphases14_can
    obtain ⟨htape_eq, _, _⟩ := hr_agree
    -- hr_run at same fuel as hphases14
    rw [hr_run] at hphases14
    have hr_eq := Option.some.inj hphases14
    rw [hr_eq] at htape_eq
    constructor
    · have := congr_fun htape_eq 8; simp [mkBitmapScanState] at this; exact this.symm
    · have := congr_fun htape_eq 9; simp [mkBitmapScanState] at this; exact this.symm
  obtain ⟨hc8_eq, hc9_eq⟩ := hc_eq
  subst hc8_eq; subst hc9_eq

  -- Now use phases14_phase6_gives_expected to link output to bitmapExpected
  have hout_eq := phases14_phase6_gives_expected byte0 c8 c9 c10' hc8 hc9 hc10' hphases14_can_orig
  -- hout_eq : [if c8 != 0 && c9 != 0 && 1 != 0 then 1 else 0] = bitmapExpected byte0 true
  -- hr6_out : r6.outputBuf = [if c8 != 0 && c9 != 0 && 1 != 0 then 1 else 0]
  have hr6_expected : r6.outputBuf = bitmapExpected byte0 true := by
    rw [hr6_out, hout_eq]

  -- Step 6: Chain the three phases using bfRun_append_fuel_ge
  unfold bfRunOnInput
  rw [hdecomp]
  rw [show bitmapPhases14 ++ bitmapScanLoop ++ bitmapPhase6 =
      bitmapPhases14 ++ (bitmapScanLoop ++ bitmapPhase6) from List.append_assoc _ _ _]
  have happend1 := bfRun_append_fuel_ge bitmapPhases14 (bitmapScanLoop ++ bitmapPhase6)
    (BFState.initial (byte0 :: tail)) 21000 (40000 - 21000)
    (mkBitmapScanState c8 c9 c10 31 tail) hphases14_orig
  rw [show 21000 + (40000 - 21000) = 40000 from by omega] at happend1
  obtain ⟨fuel1, hfuel1_ge, happend1_eq⟩ := happend1
  rw [happend1_eq]
  have happend2 := bfRun_append_fuel_ge bitmapScanLoop bitmapPhase6
    (mkBitmapScanState c8 c9 c10 31 tail) 18663 (fuel1 - 18663)
    (mkBitmapScanState c8 c9 1 0 []) hscan
  rw [show 18663 + (fuel1 - 18663) = fuel1 from by omega] at happend2
  obtain ⟨fuel2, hfuel2_ge, happend2_eq⟩ := happend2
  rw [happend2_eq]
  have hr6_lifted : bfRun bitmapPhase6 (mkBitmapScanState c8 c9 1 0 []) fuel2 = some r6 := by
    rw [show fuel2 = 100 + (fuel2 - 100) from by omega]
    exact bfRun_fuel_mono _ _ 100 (fuel2 - 100) r6 hr6_run
  rw [hr6_lifted]
  simp [hr6_expected]

/-- Main theorem: any nonzero tail of length 31 produces the canonical output.

For any nonzero tail, the scan loop sets cell 10 = 1 (monotone flag-setter),
cells 8, 9 are preserved from Phase 1-4, and Phase 6 computes
`flag_A AND flag_B AND flag_C` where flag_C = cell 10 = 1. The output is
therefore `bitmapExpected byte0 true`. -/
theorem bitmap_nonzero_any_tail (byte0 : UInt8) (tail : List UInt8)
    (htlen : tail.length = 31) (htany : tail.any (· != 0) = true) :
    bfRunOnInput gapDetectorBitmapAST (byte0 :: tail) 40000 =
    some (bitmapExpected byte0 true) := by
  rw [bitmap_nonzero_tail_eq_canonical byte0 tail htlen htany]
  -- bitmap_run_nonzero_tail proves the result at fuel=22000.
  -- Lift to fuel=40000 via fuel monotonicity.
  have h22 := bitmap_run_nonzero_tail byte0
  rw [show (40000 : Nat) = 22000 + 18000 from by omega]
  exact bfRunOnInput_fuel_mono _ _ 22000 18000 _ h22

/-! ### Algebraic Scan Loop Invariance (supporting infrastructure)

The scan loop invariant framework below was the original approach to proving
scan_loop_full_invariance algebraically. It is retained as supporting infrastructure
and for documenting the BF program's invariant structure. The actual proof above
uses computational verification (native_decide) instead of step-by-step algebraic
BF execution. -/

/-- Loop invariant for the Phase 5 scan loop.
It relates the current BF state during the scan phase to the logical property:
cell 10 is 1 if any byte processed so far was non-zero, or if it was already 1. -/
def ScanLoopInvariant (st : BFState)
    (cell10_initial : UInt8)
    (bytes_processed : List UInt8) : Prop :=
  st.tape 10 =
    if cell10_initial ≠ 0 ∨ bytes_processed.any (· ≠ 0)
    then 1 else 0

/-- Inductive step: a single iteration of the scan loop maintains the invariant.

Fixed version (session 147): the original statement (pre-session-147) used the SAME `st`
for both pre- and post-condition, but the scan loop MODIFIES `st.tape 10`. That statement
was provably false.

The corrected statement relates two states: given `st` satisfying the invariant, the state
`st'` resulting from one scan iteration satisfies the invariant with the new byte appended.
The two states are connected by: `st'` agrees with `st` except cell 10 may transition
from 0 to 1 (when the byte is nonzero), and cell 12 is cleared after processing. -/
theorem scan_loop_step_invariant
    (st st' : BFState) (byte : UInt8)
    (cell10_initial : UInt8) (bytes_processed : List UInt8)
    (hpre : ScanLoopInvariant st cell10_initial bytes_processed)
    (hpost_tape10 : st'.tape 10 =
      if st.tape 10 ≠ 0 ∨ byte ≠ 0 then 1 else 0) :
    ScanLoopInvariant st' cell10_initial
      (bytes_processed ++ [byte]) := by
  unfold ScanLoopInvariant at hpre ⊢
  rw [hpost_tape10]
  -- The goal involves `List.any` which uses `BEq` and `decide`.
  -- We work at the level of Bool/if-then-else matching.
  congr 1; ext
  constructor
  · intro h
    rcases h with htape | hbyte
    · -- st.tape 10 ≠ 0
      rw [hpre] at htape
      split at htape
      · -- The `if` condition was true, meaning
        -- cell10_initial ≠ 0 ∨ bytes_processed.any ...
        rename_i hcond
        rcases hcond with hinit | hproc
        · left; exact hinit
        · right
          simp only [List.any_append, Bool.or_eq_true]
          left; exact hproc
      · exact absurd rfl htape
    · -- byte ≠ 0
      right
      simp only [List.any_append, List.any_cons, List.any_nil,
        Bool.or_false, Bool.or_eq_true]
      right; simpa using hbyte
  · intro h
    rcases h with hinit | hany
    · left; rw [hpre, if_pos (Or.inl hinit)]; decide
    · simp only [List.any_append, List.any_cons, List.any_nil,
        Bool.or_false, Bool.or_eq_true] at hany
      rcases hany with hproc | hbyte
      · left; rw [hpre, if_pos (Or.inr hproc)]; decide
      · right; simpa using hbyte

/-- By composing the scan loop invariant over all 31 bytes, the final cell 10 state
is 1 if any byte in the tail is nonzero. -/
theorem scan_loop_full_invariance (byte0 : UInt8) (tail : List UInt8) (htlen : tail.length = 31) :
    bfRunOnInput gapDetectorBitmapAST (byte0 :: tail) 40000 =
    if tail.any (· != 0) then
      some (bitmapExpected byte0 true)
    else
      some (bitmapExpected byte0 false) := by
  by_cases htail : tail.any (· != 0) = true
  · -- Nonzero tail case: arbitrary nonzero tail gives same result as canonical.
    simp only [htail, ite_true]
    exact bitmap_nonzero_any_tail byte0 tail htlen htail
  · -- Zero tail case: all bytes are 0, so tail = replicate 31 0
    have htailf : tail.any (· != 0) = false := by
      simpa using htail
    simp only [htailf]
    have hall : ∀ x ∈ tail, x = (0 : UInt8) :=
      all_zero_of_not_any_bne htailf
    have htail_eq : tail = List.replicate 31 0 := by
      rw [eq_replicate_zero_of_all_zero hall, htlen]
    rw [htail_eq]
    -- bitmap_run_zero_tail proves at fuel=22000; lift to 40000
    have h22 := bitmap_run_zero_tail byte0
    rw [show (40000 : Nat) = 22000 + 18000 from by omega]
    exact bfRunOnInput_fuel_mono _ _ 22000 18000 _ h22

/-- For any byte0 and any 31-byte tail with `any (· != 0) = true`,
the BF output equals the canonical nonzero tail output. -/
theorem bitmap_any_nonzero_tail_eq (byte0 : UInt8)
    (tail : List UInt8) (htlen : tail.length = 31)
    (htany : tail.any (· != 0) = true) :
    bfRunOnInput gapDetectorBitmapAST (byte0 :: tail) 40000 =
    some (bitmapExpected byte0 true) := by
  rw [scan_loop_full_invariance byte0 tail htlen, htany]
  simp

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry scanBody_inputBuf_ext
assert_no_sorry scanBody_stateEq
-- NOTE (2026-06-12 audit): bitmap_nonzero_any_tail guard re-enabled. Its
-- skip justification ("transitive sorry via bitmap_nonzero_tail_eq_canonical",
-- session 188) was contradicted by the active guard on
-- bitmap_nonzero_tail_eq_canonical immediately below, which already passes —
-- the transitive sorry is long gone.
assert_no_sorry bitmap_nonzero_any_tail
assert_no_sorry bitmapScanLoop_postState
assert_no_sorry bitmap_nonzero_tail_eq_canonical
end PhysProof
-- ============================================================
