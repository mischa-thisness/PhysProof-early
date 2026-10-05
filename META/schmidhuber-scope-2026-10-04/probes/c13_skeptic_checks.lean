/- SKEPTIC checks for c13 (2026-10-05). Scoping instrument, not project source.
   Re-states the c13 definitions verbatim (cannot import a file outside the build). -/
import PhysProof.Foundations.Awareness.Rich
import PhysProof.Foundations.Awareness.AlphabetRelativity

set_option autoImplicit false

namespace SchmidhuberScope.C13Skeptic

open PhysProof.Awareness PhysProof.Awareness.PhysicalAwareSystem

def rawSelfHistory (S : PhysicalAwareSystem) (ps : List S.P.state) : List (List S.A.sym) :=
  ps.map S.f.f
def replay (S : PhysicalAwareSystem) (code : List S.A.sym) (ps : List S.P.state) :
    List (List S.A.sym) := ps.map (fun p => S.f.interp code (S.f.enc p))
def actCost (S : PhysicalAwareSystem) (ps : List S.P.state) : Nat :=
  (ps.map (fun p => (S.f.f p).length)).sum
def obsCost (S : PhysicalAwareSystem) (ps : List S.P.state) : Nat :=
  (ps.map (fun p => (S.f.enc p).length)).sum
def rawHistoryCost (S : PhysicalAwareSystem) (ps : List S.P.state) : Nat :=
  obsCost S ps + actCost S ps
def selfModelCost (S : PhysicalAwareSystem) (code : List S.A.sym) (ps : List S.P.state) : Nat :=
  code.length + obsCost S ps
def SelfCodeProfits (S : PhysicalAwareSystem) : Prop :=
  ∃ code : List S.A.sym,
    (∀ ps : List S.P.state, replay S code ps = rawSelfHistory S ps) ∧
    ∀ B : Nat, ∃ ps : List S.P.state, selfModelCost S code ps + B < rawHistoryCost S ps
def HistorywiseProfit (S : PhysicalAwareSystem) : Prop :=
  ∀ N : Nat, ∃ (ps : List S.P.state) (code : List S.A.sym),
    N ≤ ps.length ∧ replay S code ps = rawSelfHistory S ps ∧
      selfModelCost S code ps < rawHistoryCost S ps

theorem actCost_replicate (S : PhysicalAwareSystem) (n : Nat) (p : S.P.state) :
    actCost S (List.replicate n p) = n * (S.f.f p).length := by
  unfold actCost
  rw [List.map_replicate, List.sum_replicate, smul_eq_mul]

/-- (K1) HistorywiseProfit collapses to a ONE-STATE fact: some non-empty emission is hit by
    the decoder at its own observation. No history, no length, no cost survives. -/
theorem historywiseProfit_iff_pointwise (S : PhysicalAwareSystem) :
    HistorywiseProfit S ↔
      ∃ (p : S.P.state) (code : List S.A.sym),
        S.f.interp code (S.f.enc p) = S.f.f p ∧ S.f.f p ≠ [] := by
  constructor
  · intro h
    obtain ⟨ps, code, -, hrep, hlt⟩ := h 0
    have hact : 0 < actCost S ps := by
      unfold selfModelCost rawHistoryCost at hlt; omega
    -- some state in ps emits a non-empty word
    have : ∃ p ∈ ps, S.f.f p ≠ [] := by
      by_contra hno
      have hall : ∀ p ∈ ps, (S.f.f p).length = 0 := by
        intro p hp
        by_contra hne
        exact hno ⟨p, hp, fun h0 => hne (by simp [h0])⟩
      have : actCost S ps = 0 := by
        unfold actCost
        apply List.sum_eq_zero
        intro x hx
        obtain ⟨p, hp, rfl⟩ := List.mem_map.mp hx
        exact hall p hp
      omega
    obtain ⟨p, hp, hne⟩ := this
    refine ⟨p, code, ?_, hne⟩
    have := List.map_inj_left.mp hrep p hp
    exact this
  · rintro ⟨p, code, hc, hne⟩ N
    refine ⟨List.replicate (code.length + N + 1) p, code, by simp; omega, ?_, ?_⟩
    · simp only [replay, rawSelfHistory]
      exact List.map_congr_left (fun q hq => by rw [List.eq_of_mem_replicate hq]; exact hc)
    · have hlen : 1 ≤ (S.f.f p).length := by
        cases h : S.f.f p with
        | nil => exact absurd h hne
        | cons a t => simp
      have := actCost_replicate S (code.length + N + 1) p
      have hge : code.length + N + 1 ≤ (code.length + N + 1) * (S.f.f p).length :=
        Nat.le_mul_of_pos_right _ hlen
      unfold selfModelCost rawHistoryCost
      omega

/-- (K2) The interpreter is uncosted: absorb any closing code into the decoder and the
    EMPTY word becomes a profitable "self-symbol" for the same substrate, encoder and
    emission map. The length of the self-symbol therefore measures nothing. -/
def absorb (S : PhysicalAwareSystem) (code : List S.A.sym) : PhysicalAwareSystem where
  P := S.P
  A := S.A
  f := { interp := fun _ x => S.f.interp code x, enc := S.f.enc, f := S.f.f }
  classifier := S.classifier
  benchmark := S.benchmark

theorem absorb_empty_code_profits (S : PhysicalAwareSystem) (code : List S.A.sym)
    (hc : ∀ p : S.P.state, S.f.interp code (S.f.enc p) = S.f.f p)
    (p : S.P.state) (hp : S.f.f p ≠ []) :
    (∀ ps : List (absorb S code).P.state,
        replay (absorb S code) [] ps = rawSelfHistory (absorb S code) ps) ∧
    ∀ B : Nat, ∃ ps : List (absorb S code).P.state,
        selfModelCost (absorb S code) [] ps + B < rawHistoryCost (absorb S code) ps := by
  refine ⟨fun ps => List.map_congr_left (fun q _ => hc q), fun B => ?_⟩
  refine ⟨List.replicate (B + 1) p, ?_⟩
  have hlen : 1 ≤ (S.f.f p).length := by
    cases h : S.f.f p with
    | nil => exact absurd h hp
    | cons a t => simp
  have h1 := actCost_replicate (absorb S code) (B + 1) p
  have h2 : B + 1 ≤ (B + 1) * (S.f.f p).length := Nat.le_mul_of_pos_right _ hlen
  have h3 : ((absorb S code).f.f p).length = (S.f.f p).length := rfl
  rw [h3] at h1
  unfold selfModelCost rawHistoryCost
  simp only [List.length_nil]
  omega

/-! (K3) Histories that are actual trajectories of `P.evolution`. -/

/-- The first `n` states of the trajectory from `p`. -/
def orbit (S : PhysicalAwareSystem) : S.P.state → Nat → List S.P.state
  | _, 0 => []
  | p, n + 1 => p :: orbit S (S.P.evolution p) n

/-- The uniform criterion with histories restricted to trajectories. -/
def OrbitSelfCodeProfits (S : PhysicalAwareSystem) : Prop :=
  ∃ code : List S.A.sym,
    (∀ p n, replay S code (orbit S p n) = rawSelfHistory S (orbit S p n)) ∧
    ∀ B : Nat, ∃ p n, selfModelCost S code (orbit S p n) + B < rawHistoryCost S (orbit S p n)

/-- Emits one symbol at state 0 and is silent ever after; every closing code has length 2. -/
def blipAlph : Alphabetizer { state := Nat, evolution := Nat.succ, temperature := 295 }
    AlphabetRelativity.boolAlphabet where
  interp := fun code input =>
    if code.length = 2 ∧ input.length = 0 then [true] else []
  enc := fun n => List.replicate n true
  f := fun n => if n = 0 then [true] else []

def blipSystem : PhysicalAwareSystem where
  P := { state := Nat, evolution := Nat.succ, temperature := 295 }
  A := AlphabetRelativity.boolAlphabet
  f := blipAlph
  classifier := AlphabetRelativity.boolClassifier
  benchmark := AlphabetRelativity.sharedBenchmark

theorem blip_closure_nonsilent :
    AlphabetizationClosure blipSystem ∧ ∃ p : blipSystem.P.state, blipSystem.f.f p ≠ [] := by
  refine ⟨⟨[true, true], fun p => ?_⟩, (0 : Nat), by simp [blipSystem, blipAlph]⟩
  cases p with
  | zero => simp [blipSystem, blipAlph]
  | succ n => simp [blipSystem, blipAlph]

/-- Any closing code of the blip has length exactly 2 (so it can never be beaten by 1 symbol). -/
theorem blip_code_length (code : List Bool)
    (h : ∀ p : Nat, blipAlph.interp code (blipAlph.enc p) = blipAlph.f p) : code.length = 2 := by
  have := h 0
  by_contra hne
  simp [blipAlph] at this
  exact hne this

theorem actCost_cons (S : PhysicalAwareSystem) (p : S.P.state) (ps : List S.P.state) :
    actCost S (p :: ps) = (S.f.f p).length + actCost S ps := rfl

theorem blip_len_succ (p : Nat) : (blipSystem.f.f (Nat.succ p)).length = 0 := by
  simp [blipSystem, blipAlph]

theorem blip_len_le (p : Nat) : (blipSystem.f.f p).length ≤ 1 := by
  cases p <;> simp [blipSystem, blipAlph]

theorem blip_actCost_succ (n : Nat) : ∀ p : Nat,
    actCost blipSystem (orbit blipSystem (Nat.succ p) n) = 0 := by
  induction n with
  | zero => intro p; rfl
  | succ n ih =>
    intro p
    change actCost blipSystem (Nat.succ p :: orbit blipSystem (Nat.succ (Nat.succ p)) n) = 0
    rw [actCost_cons, ih, blip_len_succ]

theorem blip_actCost_le_one (p : Nat) (n : Nat) :
    actCost blipSystem (orbit blipSystem p n) ≤ 1 := by
  cases n with
  | zero => exact Nat.zero_le _
  | succ n =>
    change actCost blipSystem (p :: orbit blipSystem (Nat.succ p) n) ≤ 1
    rw [actCost_cons, blip_actCost_succ]
    exact blip_len_le p

/-- (K3) On trajectory histories the (←) half of `selfCodeProfits_iff` is FALSE:
    A1 ∧ non-silence holds for the blip, yet no code saves even 2 symbols on any trajectory. -/
theorem blip_not_orbitProfits : ¬ OrbitSelfCodeProfits blipSystem := by
  rintro ⟨code, -, hprofit⟩
  obtain ⟨p, n, h⟩ := hprofit 1
  have hle := blip_actCost_le_one p n
  unfold selfModelCost rawHistoryCost at h
  omega

/-- (K3') Sharper: the blip's closing code never saves ANYTHING on a trajectory. -/
theorem blip_no_saving_on_orbit (code : List Bool)
    (hc : ∀ p : Nat, blipAlph.interp code (blipAlph.enc p) = blipAlph.f p) (p n : Nat) :
    ¬ selfModelCost blipSystem code (orbit blipSystem p n)
        < rawHistoryCost blipSystem (orbit blipSystem p n) := by
  have hlen : code.length = 2 := blip_code_length code hc
  have hle := blip_actCost_le_one p n
  have h2 : 2 ≤ List.length (α := blipSystem.A.sym) code := hlen.ge
  unfold selfModelCost rawHistoryCost
  omega

end SchmidhuberScope.C13Skeptic

open SchmidhuberScope.C13Skeptic in
#print axioms historywiseProfit_iff_pointwise
open SchmidhuberScope.C13Skeptic in
#print axioms absorb_empty_code_profits
open SchmidhuberScope.C13Skeptic in
#print axioms blip_closure_nonsilent
open SchmidhuberScope.C13Skeptic in
#print axioms blip_not_orbitProfits
open SchmidhuberScope.C13Skeptic in
#print axioms blip_no_saving_on_orbit
