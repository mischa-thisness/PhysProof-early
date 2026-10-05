import PhysProof.Foundations.ItFromBit.ItFromBit

/-! Scoping file (2026-10-04), lens physics_bridge, candidate C9 (evidence only).
Paper S1: "there is no general way of finding the shortest program computing any
given data". The in-tree law-as-program is the 102-instruction gap detector
(`it_from_bit`, `ItFromBit.lean:323`). Hand analysis says the verdict it computes
depends only on a THREE-BYTE PREFIX of the unary tape; this file kernel-checks that
on a finite family and states the general claim WITHOUT proof (uncompiled claim is
in the design note, not here). Not a tracked module. -/

set_option autoImplicit false
namespace PhysProof.SchmidhuberScope.PhysicsBridge

open PhysProof

/-- Candidate closed form of the gap verdict on the unary tape: cell 0 is "present"
    (2), cell 1 is "absent" (1), and a third cell exists. -/
def gapFromPrefix (enc : List UInt8) : Bool :=
  match enc with
  | a :: b :: _ :: _ => a == 2 && b == 1
  | _ => false

/-- All spectra with entries in `{0,…,4}` and length at most 3 (156 lists). -/
def smallSpectra : List FiniteSpectrum :=
  let xs : List Nat := [0, 1, 2, 3, 4]
  [[]] ++ xs.map (fun a => [a])
    ++ (xs.flatMap fun a => xs.map fun b => [a, b])
    ++ (xs.flatMap fun a => xs.flatMap fun b => xs.map fun c => [a, b, c])

example : smallSpectra.length = 156 := by decide +kernel

/-- Kernel-checked on the finite family (evidence, not the general theorem). -/
theorem gap_verdict_reads_three_bytes_on_smallSpectra :
    smallSpectra.all (fun s => hasGap s == gapFromPrefix (encodeUnary s)) = true := by
  decide +kernel

#print axioms gap_verdict_reads_three_bytes_on_smallSpectra

/-! ### The law in closed form (GENERAL, proved) -/

/-- The left side of `it_from_bit` is a three-clause membership condition: ground
    level present, level 1 absent, some level at or above 2 present. Pure logic over
    the in-tree definition `FiniteSpectrumHasGap` (`ItFromBit.lean:154`). -/
theorem finiteSpectrumHasGap_closed_form (spec : FiniteSpectrum) :
    (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
      (0 ∈ spec ∧ 1 ∉ spec ∧ ∃ e ∈ spec, 2 ≤ e) := by
  constructor
  · rintro ⟨Δ, h0, hΔ, hall, e, he, hle⟩
    refine ⟨h0, ?_, e, he, by omega⟩
    intro h1
    rcases hall 1 h1 with h | h <;> omega
  · rintro ⟨h0, h1, e, he, hle⟩
    refine ⟨2, h0, le_rfl, ?_, e, he, hle⟩
    intro x hx
    by_cases hx0 : x = 0
    · exact Or.inl hx0
    · right
      by_contra hlt
      have : x = 1 := by omega
      exact h1 (this ▸ hx)

#print axioms finiteSpectrumHasGap_closed_form

/-! ### The three-byte form (GENERAL, proved) -/

private theorem foldl_max_eq_or_mem (x : Nat) (xs : List Nat) :
    xs.foldl Nat.max x = x ∨ xs.foldl Nat.max x ∈ xs := by
  induction xs generalizing x with
  | nil => left; rfl
  | cons y ys ih =>
    simp only [List.foldl_cons]
    rcases ih (Nat.max x y) with h | h
    · rw [h]
      rcases Nat.le_total x y with hxy | hxy
      · right
        have h' : Nat.max x y = y := Nat.max_eq_right hxy
        rw [h']; exact List.mem_cons_self
      · left
        exact (Nat.max_eq_left hxy : Nat.max x y = x)
    · right; exact List.mem_cons_of_mem _ h

/-- Length formula, re-derived publicly (the in-tree one is private,
    `GapCorrectness.lean:319`). -/
theorem encodeUnary_length_cons (a : Nat) (as : List Nat) :
    (encodeUnary (a :: as)).length = as.foldl Nat.max a + 1 := by
  change (List.range (List.foldl Nat.max a as + 1) |>.map fun i =>
    if (a :: as).contains i then (2 : UInt8) else 1).length = _
  simp [List.length_map, List.length_range]

theorem exists_ge_two_of_three_le_length (spec : FiniteSpectrum)
    (h : 3 ≤ (encodeUnary spec).length) : ∃ e ∈ spec, 2 ≤ e := by
  cases spec with
  | nil => simp [encodeUnary_nil] at h
  | cons a as =>
    rw [encodeUnary_length_cons] at h
    rcases foldl_max_eq_or_mem a as with hm | hm
    · exact ⟨a, List.mem_cons_self, by omega⟩
    · exact ⟨_, List.mem_cons_of_mem _ hm, by omega⟩

/-- **The gap verdict is a predicate of the first three tape bytes** (general). -/
theorem hasGap_eq_gapFromPrefix (spec : FiniteSpectrum) :
    hasGap spec = gapFromPrefix (encodeUnary spec) := by
  rw [Bool.eq_iff_iff, hasGap_iff_finiteSpectrumHasGap, finiteSpectrumHasGap_closed_form]
  have hlt : ∀ x ∈ spec, x < (encodeUnary spec).length := spec_elem_lt_encodeLen spec
  have hget := encodeUnary_getElem spec
  have h3 := exists_ge_two_of_three_le_length spec
  generalize encodeUnary spec = enc at hlt hget h3
  match enc, hlt, hget, h3 with
  | [], hlt, _, _ =>
    simp only [gapFromPrefix]
    constructor
    · rintro ⟨h0, _, _⟩; exact absurd (hlt 0 h0) (by simp)
    · intro h; exact absurd h (by simp)
  | [_], hlt, _, _ =>
    simp only [gapFromPrefix]
    constructor
    · rintro ⟨_, _, e, he, hle⟩
      have := hlt e he; simp at this; omega
    · intro h; exact absurd h (by simp)
  | [_, _], hlt, _, _ =>
    simp only [gapFromPrefix]
    constructor
    · rintro ⟨_, _, e, he, hle⟩
      have := hlt e he; simp at this; omega
    · intro h; exact absurd h (by simp)
  | a :: b :: c :: t, _, hget, h3 =>
    have ha : a = if spec.contains 0 then (2 : UInt8) else 1 := hget 0 (by simp)
    have hb : b = if spec.contains 1 then (2 : UInt8) else 1 := hget 1 (by simp)
    have h3' := h3 (by simp)
    simp only [gapFromPrefix, Bool.and_eq_true, beq_iff_eq]
    constructor
    · rintro ⟨h0, h1, _⟩
      refine ⟨?_, ?_⟩
      · rw [ha, if_pos (by simpa using h0)]
      · rw [hb, if_neg (by simpa using h1)]
    · rintro ⟨h2, h1⟩
      refine ⟨?_, ?_, h3'⟩
      · by_contra hc
        rw [ha, if_neg (by simpa using hc)] at h2
        exact absurd h2 (by decide)
      · intro hc
        rw [hb, if_pos (by simpa using hc)] at h1
        exact absurd h1 (by decide)

#print axioms hasGap_eq_gapFromPrefix

/-! ### A shorter law (candidate; evidence-grade)

`,[-[[-],[--[[-],[[-]>+<]]]]]>.`  — 30 instructions in the flat serialization, against
102 for `gapDetectorUnaryAST`. Every loop is used as an `if` (its body leaves the
tested cell at 0), so the run length is bounded by a constant independent of the
tape length (the `[-]` clears run on byte values, at most 255 iterations each; fuel
2000 is used below and is NOT optimised: fuel 64 and 200 were tried first and FAIL on
`[0,2]` because `b - 2` wraps to 255). The in-tree detector's fuel bound is
`25 · length + 1200`. -/

/-- Read `a`; if `a ≠ 0` and `a - 1 ≠ 0` (i.e. `a = 2`), read `b`; if `b ≠ 0` and
    `b - 2 ≠ 0` (i.e. `b = 1`), read `c`; if `c ≠ 0` set the result cell; print it. -/
def shortGapDetector : List BFInstruction :=
  [ .input,
    .loop [ .decrement,
      .loop [ .loop [.decrement], .input,
        .loop [ .decrement, .decrement,
          .loop [ .loop [.decrement], .input,
            .loop [ .loop [.decrement], .moveRight, .increment, .moveLeft ] ] ] ] ],
    .moveRight, .output ]

/-- Flat instruction count (a loop costs its two brackets plus its body). -/
def flatCount : List BFInstruction → Nat
  | [] => 0
  | .loop body :: rest => 2 + flatCount body + flatCount rest
  | _ :: rest => 1 + flatCount rest

-- `decide` gets stuck on this nested-inductive recursion, so the two counts are
-- EVALUATED, not kernel-checked: expected output `30` and `102`.
#eval flatCount shortGapDetector
#eval flatCount gapDetectorUnaryAST

/-- Kernel-checked on the 156-spectrum family, at CONSTANT fuel 2000: the 30-instruction
    program returns exactly the bit the 102-instruction capstone program is proved to
    return. Evidence, not the general theorem. -/
theorem shortGapDetector_agrees_on_smallSpectra :
    smallSpectra.all (fun s =>
      bfRunOnInput shortGapDetector (encodeUnary s) 2000
        == some [if hasGap s then 1 else 0]) = true := by
  decide +kernel

#print axioms shortGapDetector_agrees_on_smallSpectra

/-! ### General correctness of the 30-instruction program: NOT PROVED HERE

Attempt recorded (2026-10-04): case-splitting the tape into `[]`, `[a]`, `[a,b]`,
`a :: b :: c :: t` with cells in `{1,2}` and closing each case by `rfl` FAILED — the
closed cases hit `maximum recursion depth`, and the open-tail cases were rejected by
the elaborator's defeq check (`decide +kernel` cannot be used with the free tail `t`).
What is missing is a tail-independence lemma (the program executes at most three
`input` instructions) or an input-free-suffix lemma. The three statements below are
the intended targets, left as comments so this file contains no `sorry`:

  theorem shortGapDetector_correct_of_vals (enc : List UInt8)
      (hv : ∀ v ∈ enc, v = 1 ∨ v = 2) :
      bfRunOnInput shortGapDetector enc 2000 = some [if gapFromPrefix enc then 1 else 0]

  theorem shortGapDetector_correct (spec : FiniteSpectrum) :
      bfRunOnInput shortGapDetector (encodeUnary spec) 2000
        = some [if hasGap spec then 1 else 0]

  theorem it_from_bit_short (spec : FiniteSpectrum) :
      (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
        bfRunOnInput shortGapDetector (encodeUnary spec) 2000 = some [1]

Given the first, the other two are three lines each (via the PROVED
`hasGap_eq_gapFromPrefix`, `encodeUnary_mem_val` and `hasGap_iff_finiteSpectrumHasGap`). -/

/-- Closed-tape half of the first target, kernel-checked: all 15 tapes of length
    at most 3 with cells in `{1,2}`. Together with `hasGap_eq_gapFromPrefix` this
    leaves exactly ONE gap: independence of the tail beyond the third cell. -/
def shortTapes : List (List UInt8) :=
  let xs : List UInt8 := [1, 2]
  [[]] ++ xs.map (fun a => [a]) ++ (xs.flatMap fun a => xs.map fun b => [a, b])
    ++ (xs.flatMap fun a => xs.flatMap fun b => xs.map fun c => [a, b, c])

theorem shortGapDetector_correct_on_shortTapes :
    shortTapes.all (fun enc =>
      bfRunOnInput shortGapDetector enc 2000
        == some [if gapFromPrefix enc then 1 else 0]) = true := by
  decide +kernel

#print axioms shortGapDetector_correct_on_shortTapes

-- Non-degeneracy of the family (EVALUATED): number of gapped spectra among the 156,
-- and the number of distinct tape lengths.
#eval (smallSpectra.filter hasGap).length
#eval ((smallSpectra.map fun s => (encodeUnary s).length).eraseDups).length


end PhysProof.SchmidhuberScope.PhysicsBridge
