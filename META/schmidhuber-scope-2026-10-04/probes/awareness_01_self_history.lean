/-
Scoping instrument (awareness map reader, 2026-10-04). NOT project source.
Tests which "compressor of own history => self-symbol => A1" statements are
actually provable against the UNCHANGED Core definitions.
-/
import PhysProof.Foundations.Awareness.Rich
import PhysProof.Foundations.Awareness.AlphabetRelativity

set_option autoImplicit false

namespace SchmidhuberScope.AwarenessSelfHistory

open PhysProof.Awareness PhysProof.Awareness.PhysicalAwareSystem

/-- Raw self-history: the output words the alphabetizer emits along a list of states. -/
def rawSelfHistory (S : PhysicalAwareSystem) (ps : List S.P.state) : List (List S.A.sym) :=
  ps.map S.f.f

/-- Replay of a history from ONE code word plus the encoded states. -/
def replay (S : PhysicalAwareSystem) (code : List S.A.sym) (ps : List S.P.state) :
    List (List S.A.sym) :=
  ps.map (fun p => S.f.interp code (S.f.enc p))

/-- (H1) A1 <-> one code replays EVERY finite self-history.  Near-definitional:
    the <- direction is the singleton history.  Disclosed as repackaging. -/
theorem closure_iff_uniform_replay (S : PhysicalAwareSystem) :
    AlphabetizationClosure S ↔
      ∃ code : List S.A.sym, ∀ ps : List S.P.state, replay S code ps = rawSelfHistory S ps := by
  constructor
  · rintro ⟨code, h⟩
    refine ⟨code, fun ps => ?_⟩
    simp only [replay, rawSelfHistory]
    exact List.map_congr_left (fun p _ => h p)
  · rintro ⟨code, h⟩
    refine ⟨code, fun p => ?_⟩
    have := h [p]
    simpa [replay, rawSelfHistory] using this

/-- Orbit under the substrate's own `evolution` (the field A1-A4 never read). -/
def orbit (S : PhysicalAwareSystem) (p₀ : S.P.state) (n : Nat) : List S.P.state :=
  List.iterate S.P.evolution p₀ n

/-- (H1') Under A1 the self-history along the system's own orbit is replayed by one code. -/
theorem closure_replays_orbit (S : PhysicalAwareSystem) (h : AlphabetizationClosure S) :
    ∃ code : List S.A.sym, ∀ (p₀ : S.P.state) (n : Nat),
      replay S code (orbit S p₀ n) = rawSelfHistory S (orbit S p₀ n) := by
  obtain ⟨code, hc⟩ := (closure_iff_uniform_replay S).mp h
  exact ⟨code, fun p₀ n => hc _⟩

/-- Symbol count of the raw output stream of a history. -/
def rawCost (S : PhysicalAwareSystem) (ps : List S.P.state) : Nat :=
  (ps.map (fun p => (S.f.f p).length)).sum

/-- (H2) Break-even: if every output word is nonempty, the raw stream of a history
    longer than the self-code costs strictly more symbols than the self-code. -/
theorem selfCode_pays_off (S : PhysicalAwareSystem) (code : List S.A.sym)
    (hne : ∀ p : S.P.state, 1 ≤ (S.f.f p).length) (ps : List S.P.state)
    (hlong : code.length < ps.length) : code.length < rawCost S ps := by
  have hle : ∀ qs : List S.P.state, qs.length ≤ rawCost S qs := by
    intro qs
    unfold rawCost
    induction qs with
    | nil => simp
    | cons a t ih =>
      simp only [List.map_cons, List.sum_cons, List.length_cons]
      have := hne a
      omega
  have := hle ps
  omega

/-- (H2-stub) The declared-grade witness has NOTHING to compress: every self-history
    of `physproofSystem` has raw cost 0. -/
theorem stub_rawCost_zero (ps : List physproofSystem.P.state) :
    rawCost physproofSystem ps = 0 := by
  unfold rawCost
  induction ps with
  | nil => rfl
  | cons a t ih =>
    simp only [List.map_cons, List.sum_cons]
    rw [ih]; rfl

/-- (H2-rich) On the BF-witnessed system each verdict is one byte, so raw cost = length. -/
theorem rich_rawCost_eq_length (ps : List physproofRichBase.P.state) :
    rawCost physproofRichBase ps = ps.length := by
  unfold rawCost
  induction ps with
  | nil => rfl
  | cons a t ih =>
    simp only [List.map_cons, List.sum_cons, List.length_cons]
    have h1 : (physproofRichBase.f.f a).length = 1 := by
      show (gapOutput a).length = 1
      rfl
    rw [h1]
    rw [ih]; omega

/-- (H2-rich') The 102-byte gap-detector self-code beats the raw verdict stream
    exactly on histories longer than 102 spectra. -/
theorem rich_selfCode_breakeven (ps : List physproofRichBase.P.state)
    (hlong : 102 < ps.length) : gapCode.length < rawCost physproofRichBase ps := by
  rw [rich_rawCost_eq_length]
  have : gapCode.length = 102 := by decide +kernel
  omega

/-! ## (H3) Separation: every finite history replayable, yet no A1 closure -/

/-- Table-lookup interpreter: the code is a lookup table indexed by input length. -/
def tableAlph : Alphabetizer { state := Nat, evolution := Nat.succ, temperature := 295 }
    AlphabetRelativity.boolAlphabet where
  interp := fun code input => [code.getD input.length false]
  enc := fun n => List.replicate n true
  f := fun _ => [true]

def tableSystem : PhysicalAwareSystem where
  P := { state := Nat, evolution := Nat.succ, temperature := 295 }
  A := AlphabetRelativity.boolAlphabet
  f := tableAlph
  classifier := AlphabetRelativity.boolClassifier
  benchmark := AlphabetRelativity.sharedBenchmark

/-- Any bounded set of states is replayed by a big-enough table. -/
theorem table_replays_bounded (N : Nat) :
    ∃ code : List Bool, ∀ n : Nat, n < N →
      tableSystem.f.interp code (tableSystem.f.enc n) = tableSystem.f.f n := by
  refine ⟨List.replicate N true, fun n hn => ?_⟩
  simp only [tableSystem, tableAlph, List.length_replicate, List.getD]
  have h : ((List.replicate N true : List Bool)[n]?).getD false = true := by
    rw [List.getElem?_replicate]; simp [hn]
  exact congrArg (fun b : Bool => [b]) h

/-- But there is no uniform code: A1 fails. -/
theorem table_not_closure : ¬ AlphabetizationClosure tableSystem := by
  rintro ⟨code, h⟩
  have := h code.length
  simp [tableSystem, tableAlph, List.getD] at this

theorem mem_lt_bound : ∀ (ps : List Nat) (p : Nat), p ∈ ps →
    p < ps.foldr (fun a b => max (a + 1) b) 0
  | [], _, hp => by cases hp
  | a :: t, p, hp => by
    have key : (a :: t).foldr (fun a b => max (a + 1) b) 0
        = max (a + 1) (t.foldr (fun a b => max (a + 1) b) 0) := rfl
    rw [key]
    rcases List.mem_cons.mp hp with rfl | h
    · omega
    · have := mem_lt_bound t p h; omega

/-- (H3) "The history so far is compressible by a self-code" does not give A1. -/
theorem finite_replay_does_not_imply_closure :
    ∃ S : PhysicalAwareSystem,
      (∀ ps : List S.P.state, ∃ code : List S.A.sym,
          replay S code ps = rawSelfHistory S ps) ∧
      ¬ AlphabetizationClosure S := by
  refine ⟨tableSystem, fun ps => ?_, table_not_closure⟩
  obtain ⟨code, hc⟩ := table_replays_bounded (List.foldr (fun a b => max (a + 1) b) 0 ps)
  exact ⟨code, List.map_congr_left (fun p hp => hc p (mem_lt_bound ps p hp))⟩

/-! ## (H4) "could be called conscious": any rich-grade property is marker-silent -/

/-- Whatever structural property `Q` (e.g. "its compressor holds an active self-code")
    the rich witness has, `Q ∧ IsAwareRich` still fixes no §4 marker.
    Tautology-of-construction: the marker is a free field. -/
theorem any_structural_property_marker_silent
    (Q : RichAwareSystem → Prop) (hQ : Q physproofRichSystem) (m : PhilosophicalMarker) :
    ∃ D₁ D₂ : MarkedRichSystem, D₁.sys = D₂.sys ∧
      Q D₁.sys ∧ Q D₂.sys ∧ IsAwareRich D₁.sys ∧ IsAwareRich D₂.sys ∧
      (D₁.Carries m ∧ ¬ D₂.Carries m) := by
  refine ⟨⟨physproofRichSystem, fun _ => true⟩, ⟨physproofRichSystem, fun _ => false⟩,
    rfl, hQ, hQ, physproof_isAwareRich, physproof_isAwareRich, rfl, ?_⟩
  simp [MarkedRichSystem.Carries]

end SchmidhuberScope.AwarenessSelfHistory

open SchmidhuberScope.AwarenessSelfHistory in
#print axioms closure_iff_uniform_replay
open SchmidhuberScope.AwarenessSelfHistory in
#print axioms selfCode_pays_off
open SchmidhuberScope.AwarenessSelfHistory in
#print axioms rich_selfCode_breakeven
open SchmidhuberScope.AwarenessSelfHistory in
#print axioms stub_rawCost_zero
open SchmidhuberScope.AwarenessSelfHistory in
#print axioms finite_replay_does_not_imply_closure
open SchmidhuberScope.AwarenessSelfHistory in
#print axioms any_structural_property_marker_silent
