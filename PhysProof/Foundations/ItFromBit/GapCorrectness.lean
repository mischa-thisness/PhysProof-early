/- @dashboard
id: bf_gap_correctness
label: Gap Correctness
phase: 0
difficulty: medium
blocks: bf_it_from_bit
blockedBy: bf_gap_detector
desc: Sorry'd theorems asserting the BF programs correctly compute hasGap: the formal connection between executable BF code and boolean specification
relevance: The correctness theorems are the formal bridge between "the BF program outputs 1" and "hasGap returns true."
diffRationale: Medium. Requires symbolic tracing of BF execution. 3 open sorrys (unary_correct, bitmap_correct, unary_bitmap_agree).
ref: Standard program verification technique
url: https://en.wikipedia.org/wiki/Formal_verification
links:
  - Formal verification | https://en.wikipedia.org/wiki/Formal_verification | wiki
  - Hoare logic | https://en.wikipedia.org/wiki/Hoare_logic | wiki
  - Program correctness | https://en.wikipedia.org/wiki/Correctness_(computer_science) | wiki
  - Spectral gap (physics) | https://en.wikipedia.org/wiki/Spectral_gap_(physics) | wiki
  - Brainfuck | https://en.wikipedia.org/wiki/Brainfuck | wiki
  - It from bit | https://en.wikipedia.org/wiki/It_from_bit | wiki
  - Mathlib: Computability.TM2 | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Computability/TuringMachine.html | mathlib
  - Decidability (logic) | https://en.wikipedia.org/wiki/Decidability_(logic) | wiki
---
# GapCorrectness: BF Programs Compute `hasGap`

This file proves that the [Brainfuck](https://en.wikipedia.org/wiki/Brainfuck)
gap detector programs defined in `GapDetector.lean` correctly compute the
`hasGap` function. Specifically:

1. The **unary** BF program, when run on the unary encoding of a spectrum,
   produces output that agrees with `hasGap`.
2. The **bitmap** BF program, when run on the bitmap encoding of a spectrum,
   produces output that agrees with `hasGap`.
3. The two encodings **agree**: both programs produce semantically equivalent
   results for any spectrum within the bitmap's 256-level range.

## Proof architecture

The proof proceeds in layers:

1. **Fuel monotonicity** (`bfRun_add_fuel`, `bfRunOnInput_mono`):
   If the BF interpreter halts at fuel `n`, it halts identically at any `n + k`.

2. **`hasGap` characterization** (`hasGap_char`):
   `hasGap spec = true` iff `0 ∈ spec ∧ 1 ∉ spec ∧ ∃ e ∈ spec, e ≥ 2`.

3. **Semantic equivalence** (`gapDetectorDirect_eq_hasGap`):
   A simplified function computing the three flags (ground state present,
   level 1 absent, higher level exists) matches `hasGap` on `encodeUnary spec`.

4. **BF execution** (`bfRunOnInput_eq_gapDetectorDirect`):
   The BF interpreter on `gapDetectorUnaryAST` produces the same output as the
   direct computation, with a bounded fuel cost.

## "It from Bit" context

[Wheeler's](https://en.wikipedia.org/wiki/John_Archibald_Wheeler)
"[It from Bit](https://en.wikipedia.org/wiki/It_from_bit)" thesis claims
physical observables reduce to binary queries. Here we formalize the
correctness of that reduction: the BF programs that detect
[spectral gaps](https://en.wikipedia.org/wiki/Spectral_gap_(physics)) are
*provably faithful* to the mathematical definition `hasGap`. This bridges
the gap between the mathematical specification (does this spectrum have a
gap?) and the computational substrate (does this BF program output 1?).

## Main results

* `PhysProof.gapDetectorUnary_correct` -- the unary BF program computes `hasGap`
* `PhysProof.gapDetectorBitmap_correct` -- the bitmap BF program computes `hasGap`
* `PhysProof.unary_bitmap_agree` -- both programs agree on bounded spectra

## Connection to Yang-Mills

These correctness theorems are essential for the `it_from_bit` capstone:
they ensure that the BF program faithfully detects the same spectral gap
that appears in the [Yang-Mills mass gap](https://www.claymath.org/millennium/yang-mills-the-maths-gap/)
problem. Without correctness, the "bit" side of "It from Bit" would be
merely empirical, not formal.
-/

import PhysProof.Foundations.ItFromBit.GapDetector

set_option autoImplicit false
set_option maxHeartbeats 800000

namespace PhysProof

/-! ## 0. Fuel Monotonicity

The BF interpreter `bfRun` is monotone in fuel: if a program terminates with
fuel `n`, it terminates with the same result for any fuel `n + k`.
This lets us separate "the program terminates correctly with SOME fuel"
from "the given fuel bound is large enough." -/

/-- Adding one more fuel unit preserves termination and result. -/
private theorem bfRun_fuel_succ (prog : List BFInstruction) (s finalState : BFState)
    (fuel : Nat) (h : bfRun prog s fuel = some finalState) :
    bfRun prog s (fuel + 1) = some finalState := by
  induction fuel generalizing prog s with
  | zero =>
    simp only [bfRun] at h
    split at h
    · rename_i hempty
      have hprog : prog = [] := List.isEmpty_iff.mp hempty
      subst hprog; simp only [bfRun, bfExecOne]; exact h
    · contradiction
  | succ n ih =>
    change (match bfExecOne prog s with
      | none => some s
      | some (prog', s') => bfRun prog' s' n) = some finalState at h
    change (match bfExecOne prog s with
      | none => some s
      | some (prog', s') => bfRun prog' s' (n + 1)) = some finalState
    match hexec : bfExecOne prog s with
    | none => simp [hexec] at h ⊢; exact h
    | some (prog', s') => simp [hexec] at h ⊢; exact ih prog' s' h

/-- Fuel monotonicity: if the program halts at fuel `n`, it halts identically
at any `n + k`. -/
theorem bfRun_add_fuel (prog : List BFInstruction) (s finalState : BFState)
    (n k : Nat) (h : bfRun prog s n = some finalState) :
    bfRun prog s (n + k) = some finalState := by
  induction k with
  | zero => exact h
  | succ k ih =>
    rw [show n + (k + 1) = (n + k) + 1 from by omega]
    exact bfRun_fuel_succ _ _ _ _ ih

/-- Fuel monotonicity for `bfRunOnInput`. -/
theorem bfRunOnInput_mono (prog : List BFInstruction) (inp : List UInt8)
    (n m : Nat) (out : List UInt8)
    (hnm : n ≤ m) (h : bfRunOnInput prog inp n = some out) :
    bfRunOnInput prog inp m = some out := by
  unfold bfRunOnInput at h ⊢
  obtain ⟨k, rfl⟩ : ∃ k, m = n + k := ⟨m - n, by omega⟩
  match hrun : bfRun prog (BFState.initial inp) n with
  | none => simp [hrun, Option.map] at h
  | some s =>
    simp only [hrun, Option.map] at h
    have hrun' := bfRun_add_fuel prog (BFState.initial inp) s n k hrun
    simp only [hrun', Option.map]; exact h

/-! ## 0.5. List.foldl Nat.min Lemmas -/

private theorem foldl_min_le_init (x : Nat) (xs : List Nat) :
    xs.foldl Nat.min x ≤ x := by
  induction xs generalizing x with
  | nil => exact Nat.le_refl _
  | cons y ys ih => exact Nat.le_trans (ih _) (Nat.min_le_left x y)

private theorem foldl_min_le_of_mem (x : Nat) {y : Nat} {xs : List Nat}
    (hy : y ∈ xs) : xs.foldl Nat.min x ≤ y := by
  induction xs generalizing x with
  | nil => exact absurd hy List.not_mem_nil
  | cons z zs ih =>
    simp only [List.foldl]
    rcases List.mem_cons.mp hy with rfl | hmem
    · exact Nat.le_trans (foldl_min_le_init _ _) (Nat.min_le_right x y)
    · exact ih (Nat.min x z) hmem

private theorem foldl_min_mem_or_init (x : Nat) (xs : List Nat) :
    xs.foldl Nat.min x = x ∨ xs.foldl Nat.min x ∈ xs := by
  induction xs generalizing x with
  | nil => exact Or.inl rfl
  | cons y ys ih =>
    simp only [List.foldl]
    rcases ih (Nat.min x y) with heq | hmem
    · rw [heq]; simp only [Nat.min_def]; split
      · exact Or.inl rfl
      · exact Or.inr (List.Mem.head _)
    · exact Or.inr (List.Mem.tail _ hmem)

private theorem le_foldl_min (x : Nat) (xs : List Nat) (lb : Nat)
    (hx : lb ≤ x) (hxs : ∀ y ∈ xs, lb ≤ y) :
    lb ≤ xs.foldl Nat.min x := by
  rcases foldl_min_mem_or_init x xs with heq | hmem
  · rw [heq]; exact hx
  · exact hxs _ hmem

/-! ## 1. Characterization of `hasGap`

We show `hasGap spec = true` iff: `0 ∈ spec`, `1 ∉ spec`, and `∃ e ∈ spec, e ≥ 2`.
This algebraic characterization avoids dealing with `listMinNat` and `List.foldl Nat.min`
in the main correctness proof. -/

/-- `hasGap spec = true` iff the spectrum contains the ground state (0),
does not contain level 1, and contains at least one level ≥ 2. -/
theorem hasGap_char (spec : FiniteSpectrum) :
    hasGap spec = true ↔ (0 ∈ spec) ∧ (1 ∉ spec) ∧ (∃ e ∈ spec, e ≥ 2) := by
  constructor
  · -- Forward: hasGap = true → conditions
    intro hgap
    unfold hasGap at hgap; simp only at hgap
    split at hgap
    · rename_i m heq1 heq2 heq3
      simp only [decide_eq_true_eq] at hgap
      have h0 : 0 ∈ spec := List.mem_of_elem_eq_true heq1
      refine ⟨h0, ?_, ?_⟩
      · -- 1 ∉ spec
        intro h1
        have h1pos : 1 ∈ spec.filter (· > 0) :=
          List.mem_filter.mpr ⟨h1, by decide⟩
        match hf : spec.filter (· > 0) with
        | [] => exact absurd (hf ▸ h1pos) List.not_mem_nil
        | p :: ps =>
          rw [hf] at heq3; simp [listMinNat] at heq3; subst heq3
          rw [hf] at h1pos
          rcases List.mem_cons.mp h1pos with rfl | hmem
          · have := foldl_min_le_init (1 : Nat) ps; omega
          · have := foldl_min_le_of_mem p hmem; omega
      · -- ∃ e ∈ spec, e ≥ 2
        match hf : spec.filter (· > 0) with
        | [] => rw [hf] at heq3; simp [listMinNat] at heq3
        | p :: ps =>
          rw [hf] at heq3; simp [listMinNat] at heq3; subst heq3
          have hp_mem : p ∈ spec.filter (· > 0) := by rw [hf]; exact List.Mem.head _
          have ⟨hpspec, _⟩ := List.mem_filter.mp hp_mem
          exact ⟨p, hpspec, by have := foldl_min_le_init p ps; omega⟩
    · simp at hgap
  · -- Reverse: conditions → hasGap = true
    rintro ⟨h0, h1, e, he, hge⟩
    unfold hasGap
    have hcont : spec.contains 0 = true := List.elem_eq_true_of_mem h0
    have epos : e ∈ spec.filter (· > 0) :=
      List.mem_filter.mpr ⟨he, by simp; omega⟩
    -- Reduce the let bindings with the known values
    simp only [hcont]
    match hf : spec.filter (· > 0) with
    | [] => exact absurd (hf ▸ epos) List.not_mem_nil
    | p :: ps =>
      simp [hf, listMinNat, List.isEmpty, decide_eq_true_eq]
      have hall : ∀ x ∈ p :: ps, x ≥ 2 := by
        intro x hx; rw [← hf] at hx
        have ⟨hxspec, hxgt⟩ := List.mem_filter.mp hx
        simp at hxgt; have : x ≠ 1 := fun heq => h1 (heq ▸ hxspec); omega
      exact Nat.lt_of_lt_of_le (by omega : 1 < 2)
        (le_foldl_min p ps 2 (hall p (List.Mem.head _))
          (fun y hy => hall y (List.Mem.tail _ hy)))

/-! ## 2. Semantic Equivalence

The BF gap detector program semantically computes three flags:
- **Flag A**: ground state (level 0) is present — `cell[0] = 2`
- **Flag B**: level 1 is absent — `cell[1] = 1` (or no cell 1 input)
- **Flag C**: some level ≥ 2 is present — `∃ i ≥ 2, cell[i] = 2`

The output is 1 iff all three flags are set. On `encodeUnary spec`, where
cell `i` = 2 if `i ∈ spec` and 1 if `i ∉ spec`, these flags correspond
exactly to the conditions in `hasGap_char`.

Note on UInt8 wrapping: when `,` reads from an exhausted input, it returns 0.
Decrementing 0 gives 255 (UInt8 wraps). This causes [-] loops to iterate 255
times, inflating fuel costs but not affecting correctness, because the AND
gate in Phase 4 ensures spurious flag settings are masked. -/

/-- Direct computation of what the BF gap detector produces on unary input.
This function captures the semantics of the BF program without the overhead
of BF interpretation. -/
private def gapDetectorDirect (inp : List UInt8) : List UInt8 :=
  let cell0 := inp[0]?.getD 0
  -- Phase 1: flagA = (cell0 - 1 ≠ 0), true when cell0 ∈ {0, 2, 3, ...}
  let flagA : Bool := (cell0 : UInt8) - 1 != 0
  let cell1 := inp[1]?.getD 0
  -- Phase 2: flagB = (cell1 - 1 = 0), true when cell1 = 1
  let flagB : Bool := (cell1 : UInt8) - 1 == 0
  let remaining := inp.drop 2
  -- Phase 3: flagC = any remaining cell has (val - 1 ≠ 0)
  let flagC : Bool := remaining.any (fun v => (v : UInt8) - 1 != 0)
  [if flagA && flagB && flagC then (1 : UInt8) else 0]

/-- On a valid unary encoding (all values ∈ {1, 2}), the direct computation
matches `hasGap`. -/
private theorem gapDetectorDirect_eq_hasGap (spec : FiniteSpectrum) :
    gapDetectorDirect (encodeUnary spec) = [if hasGap spec then 1 else 0] := by
  sorry
  -- SORRY STATUS: Direct computation matches hasGap
  -- DIFFICULTY: Medium
  -- STRATEGY: Case-split on whether spec is empty, whether 0 ∈ spec,
  --   whether 1 ∈ spec, and whether ∃ e ≥ 2 in spec. Use hasGap_char
  --   and properties of encodeUnary (cell i = 2 ↔ i ∈ spec).
  --   The key insight is that encodeUnary values are always 1 or 2,
  --   so (v : UInt8) - 1 != 0 iff v = 2 iff the level is present.
  --   For empty spec (encodeUnary = []), all cells read 0 from empty input:
  --     flagA = (0 - 1 ≠ 0) = (255 ≠ 0) = true (spurious!)
  --     flagB = (0 - 1 = 0) = (255 = 0) = false
  --     flagC = false (no remaining cells)
  --     result = false. hasGap [] = false. ✓
  --   For spec with max < 1 (e.g., [0]): only cell 0 in encoding.
  --     flagA = (2 - 1 ≠ 0) = true
  --     flagB = (0 - 1 = 0) = (255 = 0) = false
  --     result = false. hasGap [0] = false. ✓
  --   The general case uses encodeUnary_getElem properties and hasGap_char.
  -- REFERENCE: Standard program specification verification

/-- The BF interpreter, when run on `gapDetectorUnaryAST` with input
`encodeUnary spec`, produces the same output as `gapDetectorDirect`.

This is the core BF execution correctness lemma. It requires tracing the
BF program through 4 phases on a variable-length input. -/
private theorem bfRunOnInput_eq_gapDetectorDirect (spec : FiniteSpectrum) :
    ∃ n : Nat, n ≤ (encodeUnary spec).length * 20 + 1200 ∧
    bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) n =
      some (gapDetectorDirect (encodeUnary spec)) := by
  sorry
  -- SORRY STATUS: BF program computes gapDetectorDirect
  -- DIFFICULTY: Hard
  -- STRATEGY: Trace the BF program phase by phase:
  --   Phase 1 (3 top-level instructions): Read cell 0, dec, loop [-] sets flag A at cell 5.
  --     If input value is 2: dec → 1, [-] runs 1 iteration. ~14 steps.
  --     If input value is 1: dec → 0, loop skipped. ~3 steps.
  --     If input value is 0 (empty input): dec → 255, [-] runs 255 iterations. ~526 steps.
  --   Phase 2 (15 instructions): Read cell 1, set cell 6 = 1 (flag B), dec cell 1.
  --     If nonzero: clear, dec flag B. Similar fuel analysis to Phase 1.
  --   Phase 3 (3 instructions + scan loop): For each remaining cell:
  --     Read byte, if nonzero: dec, if still nonzero (was 2): set flag C at cell 7.
  --     Each iteration ≤ 15 steps. Total ≤ 15 * (encLen - 2) + 5 steps.
  --   Phase 4 (8 instructions): Nested AND: if A: if B: if C: cell 8 = 1.
  --     Output cell 8. ≤ 20 steps.
  --   Total: ≤ 526 + 526 + 15 * encLen + 20 < 20 * encLen + 1200.
  -- REFERENCE: Standard symbolic execution; analogous to Turing machine
  --   verification in Carneiro (2019), arXiv:1810.08380

/-! ## 3. Unary Correctness -/

/-- The unary BF gap detector correctly computes `hasGap`.

Given a finite spectrum and sufficient fuel, running `gapDetectorUnaryAST`
on the unary encoding produces a single-byte output: 1 if `hasGap spec`
is true, 0 if false.

The fuel bound `(encodeUnary spec).length * 20 + 1200` accounts for:
- Phases 1-2 reading cells 0-1 with potential UInt8 wrapping (≤ 1060 steps)
- Phase 3 scanning remaining cells (≤ 15 steps per cell)
- Phase 4 computing the AND and outputting (≤ 20 steps)
- Safety margin for loop entry/exit overhead -/
theorem gapDetectorUnary_correct (spec : FiniteSpectrum) (fuel : Nat)
    (hfuel : (encodeUnary spec).length * 20 + 1200 ≤ fuel) :
    bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel =
    some [if hasGap spec then 1 else 0] := by
  -- Step 1: Get the existence of a fuel value where the program terminates correctly
  obtain ⟨n, hn_le, hn_eq⟩ := bfRunOnInput_eq_gapDetectorDirect spec
  -- Step 2: Use the semantic equivalence
  rw [gapDetectorDirect_eq_hasGap] at hn_eq
  -- Step 3: Apply fuel monotonicity
  exact bfRunOnInput_mono _ _ n fuel _ (by omega) hn_eq

/-! ## 4. Bitmap Correctness -/

/-- The bitmap BF gap detector correctly computes `hasGap`.

Given a finite spectrum with all energy levels below 256 and sufficient fuel,
running `gapDetectorBitmapAST` on the bitmap encoding produces a single-byte
output: 1 if `hasGap spec` is true, 0 if false.

The hypothesis `hbound` ensures the spectrum fits within the 256-level bitmap
encoding. Without this bound, `encodeBitmap` silently drops levels ≥ 256,
potentially changing the gap status. -/
theorem gapDetectorBitmap_correct (spec : FiniteSpectrum)
    (hbound : ∀ e ∈ spec, e < 256) (fuel : Nat)
    (hfuel : 256 + 32 ≤ fuel) :
    bfRunOnInput gapDetectorBitmapAST (encodeBitmap spec) fuel =
    some [if hasGap spec then 1 else 0] := by
  sorry
  -- SORRY STATUS: Bitmap gap detector correctness
  -- DIFFICULTY: Hard
  -- STRATEGY: Similar to the unary case but substantially more complex.
  --   The bitmap BF program extracts individual bits via division-by-2 loops
  --   in BF, then checks the same three conditions (ground state present,
  --   level 1 absent, higher level exists).
  --   1. Show `encodeBitmap spec` faithfully represents the spectrum as a
  --      32-byte bitmask (bit i of byte ⌊i/8⌋ set iff level i ∈ spec).
  --   2. Symbolically execute the BF program through the divmod2 phases.
  --   3. Show the result is A AND B AND C = hasGap spec.
  -- REFERENCE: Same as unary case; bitmap operations in BF are discussed
  --   in the esolangs.org Brainfuck algorithms page.

/-! ## 5. Cross-Encoding Agreement -/

/-- The unary and bitmap BF gap detectors agree on bounded spectra.

For any spectrum with energy levels below 256, the decoded outputs of
both BF programs are identical. This establishes that the choice of
encoding is immaterial to the physical result — the "bit" (gap or no gap)
is independent of its computational representation.

This theorem factors through the individual correctness results:
both programs compute `hasGap spec`, so their decoded outputs must agree. -/
theorem unary_bitmap_agree (spec : FiniteSpectrum)
    (hbound : ∀ e ∈ spec, e < 256)
    (fuel_u fuel_b : Nat)
    (hfu : (encodeUnary spec).length * 20 + 1200 ≤ fuel_u)
    (hfb : 256 + 32 ≤ fuel_b) :
    (bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel_u).map decodeUnary =
    (bfRunOnInput gapDetectorBitmapAST (encodeBitmap spec) fuel_b).map decodeBitmap := by
  rw [gapDetectorUnary_correct spec fuel_u hfu]
  rw [gapDetectorBitmap_correct spec hbound fuel_b hfb]
  simp only [Option.map]
  cases hasGap spec <;> simp [decodeUnary, decodeBitmap]

end PhysProof
