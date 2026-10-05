import PhysProof.Foundations.ItFromBit.ItFromBit
import PhysProof.Foundations.Interpretability.FuelBoundedAgreeBF

/-! Scoping file (2026-10-04), PROBER output for candidate c15
(`hasGap_eq_gapFromPrefix` / `it_from_bit_short`). Not a tracked module.

Sections 1-2 are the designer's proved general half, carried over verbatim from
`design_physics_bridge_07_gaplaw.lean`. Sections 3-6 are new in this file: the
input-tail independence lemma for `bfRun`, and with it the three targets the
candidate listed as UNCOMPILED. -/

set_option autoImplicit false
namespace PhysProof.SchmidhuberScope.C15Skeptic

open PhysProof

/-- Candidate closed form of the gap verdict on the unary tape: cell 0 is "present"
    (2), cell 1 is "absent" (1), and a third cell exists. -/
def gapFromPrefix (enc : List UInt8) : Bool :=
  match enc with
  | a :: b :: _ :: _ => a == 2 && b == 1
  | _ => false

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


/-! ### 3. The 30-instruction program -/

/-- `,[-[[-],[--[[-],[[-]>+<]]]]]>.` -/
def shortGapDetector : List BFInstruction :=
  [ .input,
    .loop [ .decrement,
      .loop [ .loop [.decrement], .input,
        .loop [ .decrement, .decrement,
          .loop [ .loop [.decrement], .input,
            .loop [ .loop [.decrement], .moveRight, .increment, .moveLeft ] ] ] ] ],
    .moveRight, .output ]

/-! ### 4. Input-tail independence for `bfRun` (GENERAL, any program)

If a run halts with a NONEMPTY input buffer, it never executed `,` on an empty
buffer (the buffer only shrinks, and empty stays empty), so appending any tail to
the input changes nothing but the leftover buffer. -/

/-- Append `t` to the unread input. -/
def addTail (s : BFState) (t : List UInt8) : BFState :=
  { s with inputBuf := s.inputBuf ++ t }

theorem bfExecOne_inputBuf_nil {prog p' : List BFInstruction} {s s1 : BFState}
    (h : bfExecOne prog s = some (p', s1)) (hs : s.inputBuf = []) : s1.inputBuf = [] := by
  match prog with
  | [] => simp [bfExecOne] at h
  | .moveRight :: rest | .moveLeft :: rest | .increment :: rest
  | .decrement :: rest | .output :: rest =>
    simp only [bfExecOne, Option.some.injEq, Prod.mk.injEq] at h
    rw [← h.2]; simpa [BFState.write] using hs
  | .input :: rest =>
    simp only [bfExecOne, hs, Option.some.injEq, Prod.mk.injEq] at h
    rw [← h.2]; simpa [BFState.write] using hs
  | .loop body :: rest =>
    simp only [bfExecOne] at h
    split at h <;>
      (simp only [Option.some.injEq, Prod.mk.injEq] at h; rw [← h.2]; exact hs)

theorem bfRun_inputBuf_nil (n : Nat) : ∀ (prog : List BFInstruction) (s s' : BFState),
    bfRun prog s n = some s' → s.inputBuf = [] → s'.inputBuf = [] := by
  induction n with
  | zero =>
    intro prog s s' h hs
    simp only [bfRun] at h
    split at h
    · cases h; exact hs
    · cases h
  | succ n ih =>
    intro prog s s' h hs
    unfold bfRun at h
    match hx : bfExecOne prog s with
    | none => rw [hx] at h; cases h; exact hs
    | some (p', s1) =>
      rw [hx] at h
      exact ih p' s1 s' h (bfExecOne_inputBuf_nil hx hs)

theorem bfExecOne_addTail (prog : List BFInstruction) (s : BFState) (t : List UInt8)
    (hs : s.inputBuf ≠ []) :
    bfExecOne prog (addTail s t)
      = (bfExecOne prog s).map (fun ps => (ps.1, addTail ps.2 t)) := by
  match prog with
  | [] => rfl
  | .moveRight :: rest | .moveLeft :: rest | .increment :: rest
  | .decrement :: rest | .output :: rest => rfl
  | .input :: rest =>
    match hb : s.inputBuf with
    | [] => exact absurd hb hs
    | b :: bs =>
      simp [bfExecOne, addTail, hb, BFState.write]
  | .loop body :: rest =>
    simp only [bfExecOne]
    have hc : (addTail s t).current = s.current := rfl
    rw [hc]
    split <;> rfl

/-- **Tail independence.** A run that halts with input to spare is unchanged by
    appending more input. -/
theorem bfRun_addTail (t : List UInt8) (n : Nat) :
    ∀ (prog : List BFInstruction) (s s' : BFState),
      bfRun prog s n = some s' → s'.inputBuf ≠ [] →
      bfRun prog (addTail s t) n = some (addTail s' t) := by
  induction n with
  | zero =>
    intro prog s s' h _
    simp only [bfRun] at h ⊢
    split at h
    · rename_i hp; cases h; rw [if_pos hp]
    · cases h
  | succ n ih =>
    intro prog s s' h hne
    have hs : s.inputBuf ≠ [] := fun h0 => hne (bfRun_inputBuf_nil (n + 1) prog s s' h h0)
    unfold bfRun at h ⊢
    rw [bfExecOne_addTail prog s t hs]
    match hx : bfExecOne prog s with
    | none => rw [hx] at h; cases h; rfl
    | some (p', s1) =>
      rw [hx] at h
      exact ih p' s1 s' h hne


/-! ### 5. Finite kernel checks -/

/-- All 15 tapes of length at most 3 with cells in `{1,2}`. -/
def shortTapes : List (List UInt8) :=
  let xs : List UInt8 := [1, 2]
  [[]] ++ xs.map (fun a => [a]) ++ (xs.flatMap fun a => xs.map fun b => [a, b])
    ++ (xs.flatMap fun a => xs.flatMap fun b => xs.map fun c => [a, b, c])

theorem shortGapDetector_correct_on_shortTapes :
    shortTapes.all (fun enc =>
      bfRunOnInput shortGapDetector enc 2000
        == some [if gapFromPrefix enc then 1 else 0]) = true := by
  decide +kernel

/-- All 16 tapes of length exactly 4 with cells in `{1,2}`. -/
def fourTapes : List (List UInt8) :=
  let xs : List UInt8 := [1, 2]
  xs.flatMap fun a => xs.flatMap fun b => xs.flatMap fun c => xs.map fun d => [a, b, c, d]

/-- On every four-cell tape the run halts with the right bit AND with unread input
    left over (the program reads at most three cells). -/
theorem shortGapDetector_fourTapes :
    fourTapes.all (fun enc =>
      (bfRun shortGapDetector (BFState.initial enc) 2000).map
          (fun s => (s.outputBuf, s.inputBuf.isEmpty))
        == some ([if gapFromPrefix enc then 1 else 0], false)) = true := by
  decide +kernel

/-! ### 6. General correctness (the candidate's three UNCOMPILED targets) -/

private theorem short_case (enc : List UInt8) (h : enc ∈ shortTapes) :
    bfRunOnInput shortGapDetector enc 2000 = some [if gapFromPrefix enc then 1 else 0] := by
  have := List.all_eq_true.mp shortGapDetector_correct_on_shortTapes enc h
  simpa using this

private theorem long_case (a b c d : UInt8) (t : List UInt8)
    (h : [a, b, c, d] ∈ fourTapes) :
    bfRunOnInput shortGapDetector (a :: b :: c :: d :: t) 2000
      = some [if gapFromPrefix (a :: b :: c :: d :: t) then 1 else 0] := by
  have h4 := List.all_eq_true.mp shortGapDetector_fourTapes _ h
  rw [beq_iff_eq, Option.map_eq_some_iff] at h4
  obtain ⟨s', hrun, hs'⟩ := h4
  rw [Prod.mk.injEq] at hs'
  have hne : s'.inputBuf ≠ [] := by
    intro h0; rw [h0] at hs'; exact absurd hs'.2 (by decide)
  have := bfRun_addTail t 2000 _ _ _ hrun hne
  have hinit : addTail (BFState.initial [a, b, c, d]) t
      = BFState.initial (a :: b :: c :: d :: t) := rfl
  rw [hinit] at this
  unfold bfRunOnInput
  rw [this]
  show some ((addTail s' t).outputBuf) = _
  have ho : (addTail s' t).outputBuf = s'.outputBuf := rfl
  rw [ho, hs'.1]
  rfl

/-- **Target 1.** On every tape with cells in `{1,2}` the 30-instruction program,
    at constant fuel 2000, prints exactly the three-byte predicate. -/
theorem shortGapDetector_correct_of_vals (enc : List UInt8) (hv : ∀ v ∈ enc, v = 1 ∨ v = 2) :
    bfRunOnInput shortGapDetector enc 2000 = some [if gapFromPrefix enc then 1 else 0] := by
  match enc, hv with
  | [], _ => exact short_case _ (by decide)
  | [a], hv =>
    rcases hv a (by simp) with rfl | rfl <;> exact short_case _ (by decide)
  | [a, b], hv =>
    rcases hv a (by simp) with rfl | rfl <;> rcases hv b (by simp) with rfl | rfl <;>
      exact short_case _ (by decide)
  | [a, b, c], hv =>
    rcases hv a (by simp) with rfl | rfl <;> rcases hv b (by simp) with rfl | rfl <;>
      rcases hv c (by simp) with rfl | rfl <;> exact short_case _ (by decide)
  | a :: b :: c :: d :: t, hv =>
    rcases hv a (by simp) with rfl | rfl <;> rcases hv b (by simp) with rfl | rfl <;>
      rcases hv c (by simp) with rfl | rfl <;> rcases hv d (by simp) with rfl | rfl <;>
      exact long_case _ _ _ _ t (by decide)

/-- **Target 2.** -/
theorem shortGapDetector_correct (spec : FiniteSpectrum) :
    bfRunOnInput shortGapDetector (encodeUnary spec) 2000 = some [if hasGap spec then 1 else 0] := by
  rw [hasGap_eq_gapFromPrefix]
  exact shortGapDetector_correct_of_vals _ (encodeUnary_mem_val spec)

/-- **Target 3.** The capstone equivalence with the 30-instruction law, at a fuel
    that does not depend on the spectrum. -/
theorem it_from_bit_short (spec : FiniteSpectrum) :
    (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
      bfRunOnInput shortGapDetector (encodeUnary spec) 2000 = some [1] := by
  rw [← hasGap_iff_finiteSpectrumHasGap, shortGapDetector_correct]
  cases hasGap spec <;> simp

/-- Same, at every fuel at or above 2000 (the shape of the in-tree `it_from_bit`,
    with the tape-length-dependent bound `25 * length + 1200` replaced by a constant). -/
theorem it_from_bit_short_fuel (spec : FiniteSpectrum) (fuel : Nat) (hfuel : 2000 ≤ fuel) :
    (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
      bfRunOnInput shortGapDetector (encodeUnary spec) fuel = some [1] := by
  have hc := PhysProof.Interpretability.bfRunOnInput_of_eq_some_of_le (shortGapDetector_correct spec) hfuel
  rw [← hasGap_iff_finiteSpectrumHasGap, hc]
  cases hasGap spec <;> simp

/-- The two detectors print the same output on every spectrum (each at its own fuel). -/
theorem shortGapDetector_iff_gapDetectorUnaryAST (spec : FiniteSpectrum) (fuel : Nat)
    (hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel) :
    bfRunOnInput shortGapDetector (encodeUnary spec) 2000 = some [1] ↔
      bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel = some [1] := by
  rw [← it_from_bit_short, it_from_bit spec fuel hfuel]

/-! ### 7. Controls (counterexample search that fired)

The `{1,2}` hypothesis of Target 1 is NOT removable: on the tape `[3,1,1]` the
program prints 1 while `gapFromPrefix` is false (the program tests `a ≠ 0 ∧ a ≠ 1`,
not `a = 2`). And 2000 is not minimal but a small constant fuel fails. -/

theorem shortGapDetector_wrong_off_alphabet :
    bfRunOnInput shortGapDetector [3, 1, 1] 2000 = some [1] ∧ gapFromPrefix [3, 1, 1] = false := by
  decide +kernel

theorem shortGapDetector_fuel_200_insufficient :
    bfRunOnInput shortGapDetector (encodeUnary [0, 2]) 200 = none := by
  decide +kernel

/-- Non-vacuity: both verdicts occur. -/
theorem it_from_bit_short_both_verdicts :
    bfRunOnInput shortGapDetector (encodeUnary [0, 2]) 2000 = some [1] ∧
    bfRunOnInput shortGapDetector (encodeUnary [0, 1, 2]) 2000 = some [0] := by
  decide +kernel

/-- Flat instruction count (a loop costs its two brackets plus its body). EVALUATED
    below, not kernel-checked. -/
def flatCount : List BFInstruction → Nat
  | [] => 0
  | .loop body :: rest => 2 + flatCount body + flatCount rest
  | _ :: rest => 1 + flatCount rest




/-! ## SKEPTIC ADDITIONS (2026-10-05): the third byte is redundant -/

/-- Two-byte closed form: no third-cell test. -/
def gapFromPrefix2 (enc : List UInt8) : Bool :=
  match enc with
  | a :: b :: _ => a == 2 && b == 1
  | _ => false

/-- The top level of a nonempty spectrum is present: an encoding of length 2 has 1 ∈ spec. -/
theorem one_mem_of_length_two (spec : FiniteSpectrum)
    (h : (encodeUnary spec).length = 2) : 1 ∈ spec := by
  cases spec with
  | nil => simp [encodeUnary_nil] at h
  | cons a as =>
    rw [encodeUnary_length_cons] at h
    rcases foldl_max_eq_or_mem a as with hm | hm
    · have : a = 1 := by omega
      subst this; exact List.mem_cons_self
    · have h1 : List.foldl Nat.max a as = 1 := by omega
      rw [h1] at hm; exact List.mem_cons_of_mem _ hm

theorem gapFromPrefix_eq_gapFromPrefix2_on_encodings (spec : FiniteSpectrum) :
    gapFromPrefix (encodeUnary spec) = gapFromPrefix2 (encodeUnary spec) := by
  have hget := encodeUnary_getElem spec
  have h2 := one_mem_of_length_two spec
  generalize encodeUnary spec = enc at hget h2
  match enc, hget, h2 with
  | [], _, _ => rfl
  | [_], _, _ => rfl
  | [a, b], hget, h2 =>
    have hb : b = if spec.contains 1 then (2 : UInt8) else 1 := hget 1 (by simp)
    have h1 : spec.contains 1 = true := by simpa using h2 rfl
    rw [h1] at hb
    subst hb
    simp [gapFromPrefix, gapFromPrefix2]
  | _ :: _ :: _ :: _, _, _ => rfl

/-- **The gap verdict is a predicate of the first TWO tape bytes.** -/
theorem hasGap_eq_gapFromPrefix2 (spec : FiniteSpectrum) :
    hasGap spec = gapFromPrefix2 (encodeUnary spec) := by
  rw [hasGap_eq_gapFromPrefix, gapFromPrefix_eq_gapFromPrefix2_on_encodings]

/-- The two closed forms differ off the image of the encoding. -/
theorem gapFromPrefix_ne_gapFromPrefix2 :
    gapFromPrefix [2, 1] = false ∧ gapFromPrefix2 [2, 1] = true := by decide

/-- `,[-[,[--[+>+<]]]]>.` : 19 instructions, two reads. -/
def tinyGapDetector : List BFInstruction :=
  [ .input,
    .loop [ .decrement,
      .loop [ .input,
        .loop [ .decrement, .decrement,
          .loop [ .increment, .moveRight, .increment, .moveLeft ] ] ] ],
    .moveRight, .output ]

def tapes012 : List (List UInt8) :=
  let xs : List UInt8 := [1, 2]
  [[]] ++ xs.map (fun a => [a]) ++ (xs.flatMap fun a => xs.map fun b => [a, b])

def tapes3 : List (List UInt8) :=
  let xs : List UInt8 := [1, 2]
  xs.flatMap fun a => xs.flatMap fun b => xs.map fun c => [a, b, c]

theorem tiny_short : tapes012.all (fun enc =>
    bfRunOnInput tinyGapDetector enc 100 == some [if gapFromPrefix2 enc then 1 else 0]) = true := by
  decide +kernel

theorem tiny_three : tapes3.all (fun enc =>
    (bfRun tinyGapDetector (BFState.initial enc) 100).map (fun s => (s.outputBuf, s.inputBuf.isEmpty))
      == some ([if gapFromPrefix2 enc then 1 else 0], false)) = true := by
  decide +kernel

theorem tinyGapDetector_correct_of_vals (enc : List UInt8) (hv : ∀ v ∈ enc, v = 1 ∨ v = 2) :
    bfRunOnInput tinyGapDetector enc 100 = some [if gapFromPrefix2 enc then 1 else 0] := by
  have short : ∀ e ∈ tapes012,
      bfRunOnInput tinyGapDetector e 100 = some [if gapFromPrefix2 e then 1 else 0] := by
    intro e he
    simpa using List.all_eq_true.mp tiny_short e he
  have long : ∀ (a b c : UInt8) (t : List UInt8), [a, b, c] ∈ tapes3 →
      bfRunOnInput tinyGapDetector (a :: b :: c :: t) 100
        = some [if gapFromPrefix2 (a :: b :: c :: t) then 1 else 0] := by
    intro a b c t h
    have h4 := List.all_eq_true.mp tiny_three _ h
    have hg : gapFromPrefix2 (a :: b :: c :: t) = gapFromPrefix2 [a, b, c] := rfl
    rw [hg]
    match hrun : bfRun tinyGapDetector (BFState.initial [a, b, c]) 100 with
    | none => rw [hrun] at h4; simp at h4
    | some s' =>
      rw [hrun] at h4
      simp only [Option.map_some, beq_iff_eq, Option.some.injEq, Prod.mk.injEq] at h4
      have hne : s'.inputBuf ≠ [] := by
        intro h0; rw [h0] at h4; simp at h4
      have := bfRun_addTail t 100 _ _ _ hrun hne
      have hinit : addTail (BFState.initial [a, b, c]) t = BFState.initial (a :: b :: c :: t) := rfl
      rw [hinit] at this
      unfold bfRunOnInput
      rw [this]
      show some ((addTail s' t).outputBuf) = _
      have ho : (addTail s' t).outputBuf = s'.outputBuf := rfl
      rw [ho, h4.1]
  match enc, hv with
  | [], _ => exact short _ (by decide)
  | [a], hv =>
    rcases hv a (by simp) with rfl | rfl <;> exact short _ (by decide)
  | [a, b], hv =>
    rcases hv a (by simp) with rfl | rfl <;> rcases hv b (by simp) with rfl | rfl <;>
      exact short _ (by decide)
  | a :: b :: c :: t, hv =>
    rcases hv a (by simp) with rfl | rfl <;> rcases hv b (by simp) with rfl | rfl <;>
      rcases hv c (by simp) with rfl | rfl <;> exact long _ _ _ t (by decide)

/-- The capstone with a 19-instruction law at constant fuel 100. -/
theorem it_from_bit_tiny (spec : FiniteSpectrum) :
    (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
      bfRunOnInput tinyGapDetector (encodeUnary spec) 100 = some [1] := by
  rw [← hasGap_iff_finiteSpectrumHasGap, hasGap_eq_gapFromPrefix2,
    tinyGapDetector_correct_of_vals _ (encodeUnary_mem_val spec)]
  cases gapFromPrefix2 (encodeUnary spec) <;> simp

#eval (flatCount tinyGapDetector, flatCount shortGapDetector, flatCount gapDetectorUnaryAST)

/-- Vacuity witnesses for the probe's headline theorems. -/
example : (∃ Δ : Nat, FiniteSpectrumHasGap [0, 2] Δ) := ⟨2, by decide, by decide, by decide, 2, by decide, by decide⟩
example : hasGap [0, 2] = true ∧ hasGap [0, 1, 2] = false ∧ hasGap [] = false ∧ hasGap [0] = false ∧
    hasGap [5, 0, 5] = true ∧ encodeUnary [5, 0, 5] = [2, 1, 1, 1, 1, 2] := by decide

-- Off-alphabet behaviour of the in-tree 102 detector (evaluated).
#eval bfRunOnInput gapDetectorUnaryAST [3, 1, 1] 5000
#eval bfRunOnInput gapDetectorUnaryAST [2, 1, 3] 5000
#eval bfRunOnInput shortGapDetector [2, 1, 3] 2000
#eval bfRunOnInput gapDetectorUnaryAST [2, 1] 5000
#eval bfRunOnInput shortGapDetector [2, 1] 2000

#print axioms hasGap_eq_gapFromPrefix2
#print axioms tinyGapDetector_correct_of_vals
#print axioms it_from_bit_tiny

end PhysProof.SchmidhuberScope.C15Skeptic
