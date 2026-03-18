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

## "It from Bit" context

[Wheeler's](https://en.wikipedia.org/wiki/John_Archibald_Wheeler)
"[It from Bit](https://en.wikipedia.org/wiki/It_from_bit)" thesis claims
physical observables reduce to binary queries. Here we formalize the
correctness of that reduction: the BF programs that detect
[spectral gaps](https://en.wikipedia.org/wiki/Spectral_gap_(physics)) are
*provably faithful* to the mathematical definition `hasGap`. This bridges
the gap between the mathematical specification (does this spectrum have a
gap?) and the computational substrate (does this BF program output 1?).

The proof technique is
[program verification](https://en.wikipedia.org/wiki/Formal_verification)
via symbolic execution: trace the BF program through all possible inputs
and show each path produces the correct output. This is analogous to
[Hoare logic](https://en.wikipedia.org/wiki/Hoare_logic) reasoning about
loop invariants and postconditions.

## Proof decomposition

The correctness proof is factored into two independent results:

1. **`gapDetectorDirect_eq_hasGap`** (proved): A simplified "direct" function
   capturing the BF program's three-flag logic agrees with `hasGap`. This is
   pure list/boolean reasoning with no BF execution.

2. **`gapDetectorUnary_correct`** (sorry'd): The BF interpreter, when run on
   the concrete gap detector program with the unary encoding, produces the
   same result as the direct function. This requires symbolic tracing of the
   BF interpreter.

## Main results

* `PhysProof.gapDetectorDirect` -- simplified direct computation matching BF logic
* `PhysProof.gapDetectorDirect_eq_hasGap` -- the direct function equals `hasGap` (proved)
* `PhysProof.bfRun_fuel_mono` -- fuel monotonicity for `bfRun` (proved)
* `PhysProof.bfRunOnInput_fuel_mono` -- fuel monotonicity for `bfRunOnInput` (proved)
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

namespace PhysProof

/-! ## 0. Auxiliary: foldl Nat.min lemmas

These duplicate lemmas in `ItFromBit.lean` (which are `private`).
We re-prove them here for use in `gapDetectorDirect_eq_hasGap`. -/

/-- `foldl Nat.min x xs ≤ x` -/
private theorem foldl_min_le_init (x : Nat) (xs : List Nat) :
    xs.foldl Nat.min x ≤ x := by
  induction xs generalizing x with
  | nil => exact Nat.le_refl _
  | cons y ys ih => exact Nat.le_trans (ih _) (Nat.min_le_left x y)

/-- `foldl Nat.min x xs ≤ y` for any `y ∈ xs` -/
private theorem foldl_min_le_of_mem (x : Nat) {y : Nat} {xs : List Nat}
    (hy : y ∈ xs) : xs.foldl Nat.min x ≤ y := by
  induction xs generalizing x with
  | nil => exact absurd hy List.not_mem_nil
  | cons z zs ih =>
    simp only [List.foldl]
    rcases List.mem_cons.mp hy with rfl | hmem
    · exact Nat.le_trans (foldl_min_le_init _ _) (Nat.min_le_right x y)
    · exact @ih (Nat.min x z) hmem

/-- The result of `foldl Nat.min x xs` is either `x` or some element of `xs`. -/
private theorem foldl_min_mem_or_eq (x : Nat) (xs : List Nat) :
    xs.foldl Nat.min x = x ∨ xs.foldl Nat.min x ∈ xs := by
  induction xs generalizing x with
  | nil => exact Or.inl rfl
  | cons y ys ih =>
    simp only [List.foldl]
    rcases @ih (Nat.min x y) with heq | hmem
    · rw [heq]; simp only [Nat.min_def]; split
      · exact Or.inl rfl
      · exact Or.inr (List.Mem.head _)
    · exact Or.inr (List.Mem.tail _ hmem)

/-! ## 1. Direct Gap Computation

We factor the correctness proof through a "direct" computation function
that captures the BF program's logic in a simple functional form, without
BF interpretation overhead. -/

/-- Direct computation of the gap detector's result on a finite spectrum.

This function captures the BF program's logic directly:
- Flag A: ground state (0) is present in the spectrum
- Flag B: level 1 is NOT present in the spectrum
- Flag C: some energy level >= 2 exists in the spectrum
Result = A AND B AND C

This is logically equivalent to `hasGap` but structured to mirror
the BF program's flag-based computation. -/
def gapDetectorDirect (spec : FiniteSpectrum) : Bool :=
  spec.contains 0 && !(spec.contains 1) && spec.any (· ≥ 2)

/-! ## 2. Direct Function Equals `hasGap` -/

/-- The direct gap detector agrees with `hasGap` on all spectra.

The proof proceeds by case analysis:
- **No ground state** (`contains 0 = false`): both return false.
- **No positive levels** (filter empty): both return false; the key step is
  showing `any (>= 2) = false` when no positives exist.
- **Positive levels exist**: the core equivalence is
  `min(positives) > 1 ↔ (1 ∉ spec ∧ ∃ e ∈ spec, e ≥ 2)`.
  Forward: if min > 1, all positives >= 2, so 1 is not among them.
  Backward: if 1 ∉ spec and some e >= 2 exists, all positives are >= 2. -/
theorem gapDetectorDirect_eq_hasGap (spec : FiniteSpectrum) :
    gapDetectorDirect spec = hasGap spec := by
  simp only [gapDetectorDirect, hasGap]
  cases hc0 : spec.contains 0 with
  | false => simp
  | true =>
    simp only [Bool.true_and]
    cases hfilt : spec.filter (fun x => decide (x > 0)) with
    | nil =>
      -- No positive elements: any(≥2) must also be false
      have hany_false : (spec.any fun x => decide (x ≥ 2)) = false := by
        rw [Bool.eq_false_iff]; intro h
        rw [List.any_eq_true] at h
        obtain ⟨x, hx_spec, hx_ge2⟩ := h
        simp only [decide_eq_true_eq] at hx_ge2
        have hmem : x ∈ spec.filter (fun x => decide (x > 0)) :=
          List.mem_filter.mpr ⟨hx_spec, by simp; omega⟩
        rw [hfilt] at hmem; exact absurd hmem List.not_mem_nil
      simp [hany_false, List.isEmpty, listMinNat]
    | cons p ps =>
      -- Positive elements exist: reduce to iff between min>1 and the flags
      simp only [List.isEmpty, Bool.not_false, listMinNat]
      have hp_filt : p ∈ spec.filter (fun x => decide (x > 0)) := by
        rw [hfilt]; exact List.Mem.head _
      have hp_spec : p ∈ spec := (List.mem_filter.mp hp_filt).1
      have hp_gt0 : p > 0 := by
        have := (List.mem_filter.mp hp_filt).2; simp at this; exact this
      -- Reduce to: (!(contains 1) && any(≥2)) = true ↔ foldl > 1
      suffices h : (!(spec.contains 1) && spec.any (· ≥ 2)) = true ↔
          ps.foldl Nat.min p > 1 by
        cases hdec : decide (ps.foldl Nat.min p > 1) with
        | false =>
          simp at hdec
          rw [Bool.eq_false_iff]; intro hc; exact (Nat.not_lt.mpr hdec) (h.mp hc)
        | true =>
          simp at hdec; exact h.mpr hdec
      constructor
      · -- Forward: !(contains 1) && any(≥2) → foldl > 1
        intro h
        rw [Bool.and_eq_true] at h
        obtain ⟨hno1, _⟩ := h
        simp only [Bool.not_eq_true'] at hno1
        -- All elements of p::ps are ≥ 2 (they're positive and ≠ 1)
        have hall : ∀ x, x ∈ p :: ps → x ≥ 2 := by
          intro x hx
          have hx_filt : x ∈ spec.filter (fun x => decide (x > 0)) := by
            rw [hfilt]; exact hx
          have hx_spec := (List.mem_filter.mp hx_filt).1
          have hx_gt0 : x > 0 := by
            have := (List.mem_filter.mp hx_filt).2; simp at this; exact this
          have hx_ne1 : x ≠ 1 := by
            intro heq; rw [heq] at hx_spec
            have : spec.contains 1 = true := List.contains_iff_mem.mpr hx_spec
            rw [this] at hno1; simp at hno1
          omega
        -- min of elements all ≥ 2 is ≥ 2 > 1
        rcases foldl_min_mem_or_eq p ps with heq | hmem
        · rw [heq]; exact hall p (List.Mem.head _)
        · exact hall _ (List.Mem.tail _ hmem)
      · -- Backward: foldl > 1 → !(contains 1) && any(≥2)
        intro hgt
        rw [Bool.and_eq_true]
        constructor
        · -- !(contains 1): if 1 ∈ spec, then 1 ∈ positives, contradicting min > 1
          simp only [Bool.not_eq_true']
          rw [Bool.eq_false_iff]
          intro h1
          have h1_spec := List.contains_iff_mem.mp h1
          have h1_filt : (1 : Nat) ∈ spec.filter (fun x => decide (x > 0)) :=
            List.mem_filter.mpr ⟨h1_spec, by simp⟩
          rw [hfilt] at h1_filt
          rcases List.mem_cons.mp h1_filt with rfl | hmem
          · have := foldl_min_le_init 1 ps; omega
          · have := @foldl_min_le_of_mem p 1 ps hmem; omega
        · -- any(≥2): p ∈ spec and p ≥ 2 (since min ≤ p and min > 1)
          rw [List.any_eq_true]
          exact ⟨p, hp_spec, by simp; have := foldl_min_le_init p ps; omega⟩

/-! ## 3. Fuel Monotonicity -/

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

/-! ## 4. Unary Correctness -/

/-- The unary BF gap detector correctly computes `hasGap`.

Given a finite spectrum and sufficient fuel, running `gapDetectorUnaryAST`
on the unary encoding produces a single-byte output: 1 if `hasGap spec`
is true, 0 if false.

The fuel bound uses `(encodeUnary spec).length` (which equals `max(spec) + 1`
for non-empty spectra). The per-byte factor 20 accounts for the BF instructions
per scan loop iteration, and the constant 1200 accounts for:
- Worst-case clear loops in Phases 1 and 2 (up to 255 iterations each when
  reading past end of input, due to UInt8 wrapping on `0 - 1 = 255`)
- Phase 4 flag-checking and output (~20 instructions) -/
theorem gapDetectorUnary_correct (spec : FiniteSpectrum) (fuel : Nat)
    (hfuel : (encodeUnary spec).length * 20 + 1200 ≤ fuel) :
    bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel =
    some [if hasGap spec then 1 else 0] := by
  sorry
  -- SORRY STATUS: Unary gap detector correctness
  -- DIFFICULTY: Hard
  -- STRATEGY: Two-phase decomposition:
  --   1. Rewrite RHS using ← gapDetectorDirect_eq_hasGap to replace `hasGap`
  --      with `gapDetectorDirect`, which mirrors the BF program's flag logic.
  --   2. Prove the BF interpreter computes `gapDetectorDirect` by tracing
  --      4 phases of the program:
  --      Phase 1 (flag A): read cell 0, check if ground state present
  --      Phase 2 (flag B): read cell 1, check if level 1 absent
  --      Phase 3 (flag C): scan remaining cells for any present level ≥ 2
  --      Phase 4: compute A AND B AND C, output result
  --   Each phase is a bounded BF computation. The Phase 3 scan loop requires
  --   an inductive argument over the remaining encoding bytes.
  --   Use `bfRun_fuel_mono` to handle the `fuel` parameter: prove correctness
  --   for the minimum sufficient fuel, then extend to larger fuel values.
  -- REFERENCE: Verification of BF programs by symbolic execution;
  --   see Turing machine verification in Carneiro (2019), "Formalizing
  --   computability theory via partial recursive functions" (arXiv:1810.08380)

/-! ## 5. Bitmap Correctness -/

/-- The bitmap BF gap detector correctly computes `hasGap`.

Given a finite spectrum with all energy levels below 256 and sufficient fuel,
running `gapDetectorBitmapAST` on the bitmap encoding produces a single-byte
output: 1 if `hasGap spec` is true, 0 if false.

The fuel bound `256 + 32` accounts for:
- Reading 32 input bytes (the bitmap encoding is always 32 bytes)
- Bit-level scanning over up to 256 bit positions
- Flag checking at the end

The hypothesis `hbound` ensures the spectrum fits within the 256-level bitmap
encoding. Without this bound, `encodeBitmap` silently drops levels >= 256,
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
  --   The proof would proceed via gapDetectorDirect_eq_hasGap:
  --   1. Show `encodeBitmap spec` faithfully represents the spectrum as a
  --      32-byte bitmask (bit i of byte floor(i/8) set iff level i in spec).
  --   2. Symbolically execute the BF program, tracking:
  --      - Bit 0 of byte 0 -> ground state present (flag A)
  --      - Bit 1 of byte 0 -> level 1 absent (flag B)
  --      - Any other set bit -> higher level present (flag C)
  --   3. Show the result is A AND B AND C = hasGap spec.
  --   The bit-manipulation loops in BF (division by 2, modular arithmetic)
  --   each require separate loop invariant arguments.
  -- REFERENCE: Same as unary case; bitmap operations in BF are discussed
  --   in the esolangs.org Brainfuck algorithms page.

/-! ## 6. Cross-Encoding Agreement -/

/-- The unary and bitmap BF gap detectors agree on bounded spectra.

For any spectrum with energy levels below 256, the decoded outputs of
both BF programs are identical. This establishes that the choice of
encoding is immaterial to the physical result -- the "bit" (gap or no gap)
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
  -- Once both correctness theorems are proved, this follows by rewriting
  rw [gapDetectorUnary_correct spec fuel_u hfu,
      gapDetectorBitmap_correct spec hbound fuel_b hfb]
  -- Both sides are now: some (decode [if hasGap spec then 1 else 0])
  simp only [Option.map_some]
  -- decodeUnary and decodeBitmap both check if the first byte is nonzero
  unfold decodeUnary decodeBitmap
  cases hasGap spec <;> simp

end PhysProof
