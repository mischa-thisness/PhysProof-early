/-
Scoping instrument (designer, lens compiled_paper, 2026-10-04). NOT project source.
Paper S3.2 compiled against the UNCHANGED Core A1 definition.
Reading: `enc p` = what the agent observes in state p, `f p` = what it emits (acts),
`interp code` = its fixed decoder, `code` = the candidate self-symbol.
-/
import PhysProof.Foundations.Awareness.Rich
import PhysProof.Foundations.Awareness.AlphabetRelativity

set_option autoImplicit false

namespace SchmidhuberScope.CompiledPaper.Bridge

open PhysProof.Awareness PhysProof.Awareness.PhysicalAwareSystem

/-- The emitted stream along a list of states. -/
def rawSelfHistory (S : PhysicalAwareSystem) (ps : List S.P.state) : List (List S.A.sym) :=
  ps.map S.f.f

/-- Replay of the emitted stream from ONE code plus the encoded states. -/
def replay (S : PhysicalAwareSystem) (code : List S.A.sym) (ps : List S.P.state) :
    List (List S.A.sym) :=
  ps.map (fun p => S.f.interp code (S.f.enc p))

/-- Symbols in the emitted (action) stream. -/
def actCost (S : PhysicalAwareSystem) (ps : List S.P.state) : Nat :=
  (ps.map (fun p => (S.f.f p).length)).sum

/-- Symbols in the encoded-observation stream. -/
def obsCost (S : PhysicalAwareSystem) (ps : List S.P.state) : Nat :=
  (ps.map (fun p => (S.f.enc p).length)).sum

/-- Verbatim storage of observations and emissions. -/
def rawHistoryCost (S : PhysicalAwareSystem) (ps : List S.P.state) : Nat :=
  obsCost S ps + actCost S ps

/-- Storage with a self-symbol: observations plus one code. -/
def selfModelCost (S : PhysicalAwareSystem) (code : List S.A.sym) (ps : List S.P.state) : Nat :=
  code.length + obsCost S ps

/-- The two-part ledger: the self-symbol saves iff it is shorter than the emitted stream. -/
theorem selfModel_saves_iff (S : PhysicalAwareSystem) (code : List S.A.sym)
    (ps : List S.P.state) :
    selfModelCost S code ps < rawHistoryCost S ps ↔ code.length < actCost S ps := by
  unfold selfModelCost rawHistoryCost; omega

/-- UNIFORM compile of S3.2: one code replays every finite self-history losslessly and
    its saving over verbatim storage is unbounded. -/
def SelfCodeProfits (S : PhysicalAwareSystem) : Prop :=
  ∃ code : List S.A.sym,
    (∀ ps : List S.P.state, replay S code ps = rawSelfHistory S ps) ∧
    ∀ B : Nat, ∃ ps : List S.P.state, selfModelCost S code ps + B < rawHistoryCost S ps

/-- HISTORY-WISE compile of S3.2: arbitrarily long histories each admit SOME lossless
    code that saves on that history. -/
def HistorywiseProfit (S : PhysicalAwareSystem) : Prop :=
  ∀ N : Nat, ∃ (ps : List S.P.state) (code : List S.A.sym),
    N ≤ ps.length ∧ replay S code ps = rawSelfHistory S ps ∧
      selfModelCost S code ps < rawHistoryCost S ps

theorem actCost_replicate (S : PhysicalAwareSystem) (n : Nat) (p : S.P.state) :
    actCost S (List.replicate n p) = n * (S.f.f p).length := by
  unfold actCost
  rw [List.map_replicate, List.sum_replicate, smul_eq_mul]

theorem actCost_eq_zero_of_silent (S : PhysicalAwareSystem) (h : ∀ p, S.f.f p = [])
    (ps : List S.P.state) : actCost S ps = 0 := by
  unfold actCost
  induction ps with
  | nil => rfl
  | cons a t ih => simp [h a] at ih ⊢; exact ih

/-- **(T1) Exact characterization.** The uniform S3.2 criterion is A1 plus non-silence. -/
theorem selfCodeProfits_iff (S : PhysicalAwareSystem) :
    SelfCodeProfits S ↔ AlphabetizationClosure S ∧ ∃ p : S.P.state, S.f.f p ≠ [] := by
  constructor
  · rintro ⟨code, hrep, hprofit⟩
    refine ⟨⟨code, fun p => ?_⟩, ?_⟩
    · have := hrep [p]
      simpa [replay, rawSelfHistory] using this
    · by_contra hsil
      have hsil' : ∀ p, S.f.f p = [] := by
        intro p; by_contra hp; exact hsil ⟨p, hp⟩
      obtain ⟨ps, hps⟩ := hprofit 0
      have h0 := actCost_eq_zero_of_silent S hsil' ps
      unfold selfModelCost rawHistoryCost at hps
      omega
  · rintro ⟨⟨code, hc⟩, p, hp⟩
    refine ⟨code, fun ps => ?_, fun B => ?_⟩
    · simp only [replay, rawSelfHistory]
      exact List.map_congr_left (fun q _ => hc q)
    · refine ⟨List.replicate (code.length + B + 1) p, ?_⟩
      have hlen : 1 ≤ (S.f.f p).length := by
        cases h : S.f.f p with
        | nil => exact absurd h hp
        | cons a t => simp
      have hact := actCost_replicate S (code.length + B + 1) p
      have hge : code.length + B + 1 ≤ actCost S (List.replicate (code.length + B + 1) p) := by
        rw [hact]; exact Nat.le_mul_of_pos_right _ hlen
      unfold selfModelCost rawHistoryCost
      omega

/-- (T3a) The rich grade implies the uniform criterion. -/
theorem a1Rich_selfCodeProfits (S : PhysicalAwareSystem) (h : A1Rich S) : SelfCodeProfits S := by
  rw [selfCodeProfits_iff]
  refine ⟨h.1, ?_⟩
  obtain ⟨⟨p, q, hpq⟩, -⟩ := h.2
  by_cases hp : S.f.f p = []
  · refine ⟨q, fun hq => hpq (hp.trans hq.symm)⟩
  · exact ⟨p, hp⟩

/-- (T3b) The uniform criterion implies declared-grade A1. -/
theorem selfCodeProfits_closure (S : PhysicalAwareSystem) (h : SelfCodeProfits S) :
    AlphabetizationClosure S := ((selfCodeProfits_iff S).mp h).1

/-- (T3c) The declared-grade capstone witness has no profitable self-symbol. -/
theorem stub_not_selfCodeProfits : ¬ SelfCodeProfits physproofSystem := by
  rw [selfCodeProfits_iff]
  rintro ⟨-, p, hp⟩
  exact hp rfl

/-- (T3c') Nor does the in-tree thermostat. -/
theorem thermostat_not_selfCodeProfits : ¬ SelfCodeProfits thermostatSystem := by
  rw [selfCodeProfits_iff]
  rintro ⟨-, p, hp⟩
  exact hp rfl

/-- (T3d) The rich capstone witness does. -/
theorem rich_selfCodeProfits : SelfCodeProfits physproofRichSystem.base :=
  a1Rich_selfCodeProfits _ physproof_isAwareRich.1

/-- A system that emits the same one-symbol word forever (a "hum"). -/
def humSystem : PhysicalAwareSystem where
  P := { state := Unit, evolution := id, temperature := 295 }
  A := AlphabetRelativity.boolAlphabet
  f := { interp := fun _ _ => [true], enc := fun _ => [], f := fun _ => [true] }
  classifier := AlphabetRelativity.boolClassifier
  benchmark := AlphabetRelativity.sharedBenchmark

/-- (T3e) Strictness above: the hum has a profitable self-symbol and is not rich. -/
theorem hum_profits_not_rich : SelfCodeProfits humSystem ∧ ¬ A1Rich humSystem := by
  refine ⟨?_, fun h => not_nonDegenerate_of_constant_f humSystem (fun _ _ => rfl) h.2⟩
  rw [selfCodeProfits_iff]
  exact ⟨⟨[], fun _ => rfl⟩, (), by simp [humSystem]⟩

/-! ## (T2) The history-wise criterion is independent of A1 -/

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

theorem table_not_closure : ¬ AlphabetizationClosure tableSystem := by
  rintro ⟨code, h⟩
  have := h code.length
  simp [tableSystem, tableAlph, List.getD] at this

theorem table_historywiseProfit : HistorywiseProfit tableSystem := by
  intro N
  refine ⟨List.replicate (N + 2) (0 : Nat), [true], by simp, ?_, ?_⟩
  · simp [replay, rawSelfHistory, tableSystem, tableAlph, List.getD]
  · rw [selfModel_saves_iff, actCost_replicate]
    simp [tableSystem, tableAlph]

theorem stub_not_historywiseProfit : ¬ HistorywiseProfit physproofSystem := by
  intro h
  obtain ⟨ps, code, -, -, hlt⟩ := h 0
  rw [selfModel_saves_iff, actCost_eq_zero_of_silent physproofSystem (fun _ => rfl)] at hlt
  exact Nat.not_lt_zero _ hlt

/-- **(T2) Independence.** A1 does not give a history-wise profitable self-symbol, and a
    history-wise profitable self-symbol does not give A1. -/
theorem historywiseProfit_independent_of_closure :
    (∃ S : PhysicalAwareSystem, AlphabetizationClosure S ∧ ¬ HistorywiseProfit S) ∧
    (∃ S : PhysicalAwareSystem, HistorywiseProfit S ∧ ¬ AlphabetizationClosure S) :=
  ⟨⟨physproofSystem, physproof_isAware_unconditional.1, stub_not_historywiseProfit⟩,
   ⟨tableSystem, table_historywiseProfit, table_not_closure⟩⟩

/-- (T1') The uniform criterion implies the history-wise one. -/
theorem selfCodeProfits_historywise (S : PhysicalAwareSystem) (h : SelfCodeProfits S) :
    HistorywiseProfit S := by
  obtain ⟨⟨code, hc⟩, p, hp⟩ := (selfCodeProfits_iff S).mp h
  intro N
  refine ⟨List.replicate (code.length + N + 1) p, code, by simp; omega, ?_, ?_⟩
  · simp only [replay, rawSelfHistory]
    exact List.map_congr_left (fun q _ => hc q)
  · rw [selfModel_saves_iff, actCost_replicate]
    have hlen : 1 ≤ (S.f.f p).length := by
      cases h : S.f.f p with
      | nil => exact absurd h hp
      | cons a t => simp
    calc code.length < code.length + N + 1 := by omega
      _ ≤ (code.length + N + 1) * (S.f.f p).length := Nat.le_mul_of_pos_right _ hlen

/-! ## (T4) "could be called conscious": the profitable self-symbol fixes no marker -/

theorem selfCodeProfits_marker_silent (m : PhilosophicalMarker) :
    ∃ D₁ D₂ : MarkedRichSystem, D₁.sys = D₂.sys ∧
      SelfCodeProfits D₁.sys.base ∧ IsAwareRich D₁.sys ∧ IsAwareRich D₂.sys ∧
      (D₁.Carries m ∧ ¬ D₂.Carries m) := by
  refine ⟨⟨physproofRichSystem, fun _ => true⟩, ⟨physproofRichSystem, fun _ => false⟩,
    rfl, rich_selfCodeProfits, physproof_isAwareRich, physproof_isAwareRich, rfl, ?_⟩
  simp [MarkedRichSystem.Carries]

/-! ## Controls: two strengthening mutants of (T1), each PROVED FALSE -/

/-- Mutant A (drop non-silence): false, by the declared stub. -/
theorem mutant_drop_nonsilence_false :
    ¬ ∀ S : PhysicalAwareSystem, (SelfCodeProfits S ↔ AlphabetizationClosure S) := fun h =>
  stub_not_selfCodeProfits ((h physproofSystem).mpr physproof_isAware_unconditional.1)

/-- Mutant B (replace A1 by the rich grade): false, by the hum. -/
theorem mutant_rich_grade_false :
    ¬ ∀ S : PhysicalAwareSystem, (SelfCodeProfits S ↔ A1Rich S) := fun h =>
  hum_profits_not_rich.2 ((h humSystem).mp hum_profits_not_rich.1)

end SchmidhuberScope.CompiledPaper.Bridge

open SchmidhuberScope.CompiledPaper.Bridge in
#print axioms selfCodeProfits_iff
open SchmidhuberScope.CompiledPaper.Bridge in
#print axioms historywiseProfit_independent_of_closure
open SchmidhuberScope.CompiledPaper.Bridge in
#print axioms hum_profits_not_rich
open SchmidhuberScope.CompiledPaper.Bridge in
#print axioms stub_not_selfCodeProfits
open SchmidhuberScope.CompiledPaper.Bridge in
#print axioms rich_selfCodeProfits
open SchmidhuberScope.CompiledPaper.Bridge in
#print axioms selfCodeProfits_marker_silent
open SchmidhuberScope.CompiledPaper.Bridge in
#print axioms mutant_drop_nonsilence_false
open SchmidhuberScope.CompiledPaper.Bridge in
#print axioms mutant_rich_grade_false
