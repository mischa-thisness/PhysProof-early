import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel

/-!
# Finite support of a bundled TM2's reachable alphabets

A finite control program with finite internal state can only push finitely many
symbols. Adding its finite input alphabet therefore bounds all symbols in every
reachable configuration, independently of input length and running time.

The restriction constructs a machine with finite work alphabets, proves exact-step
simulation, and preserves any polynomial-time computation whose output alphabet
is finite. Input/output encodings and the time polynomial are unchanged. This
removes the work-alphabet obstacle; certificate framing remains a separate bridge.
-/
namespace PhysProof.TM2FiniteAlphabet
open Turing StateTransition

variable {K : Type} {Γ : K → Type} {Λ σ : Type}

/-- All symbols that a statement can push, over every internal state. -/
def written : TM2.Stmt Γ Λ σ → Set (Sigma Γ)
  | .push k f q => Set.range (fun v => Sigma.mk k (f v)) ∪ written q
  | .peek _ _ q | .pop _ _ q | .load _ q => written q
  | .branch _ q r => written q ∪ written r
  | .goto _ | .halt => ∅

theorem written_finite [Finite σ] (q : TM2.Stmt Γ Λ σ) : (written q).Finite := by
  induction q with
  | push k f q ih => exact (Set.finite_range _).union ih
  | peek k f q ih => exact ih
  | pop k f q ih => exact ih
  | load f q ih => exact ih
  | branch f q r ihq ihr => exact ihq.union ihr
  | goto f => exact Set.finite_empty
  | halt => exact Set.finite_empty

/-- Every stack entry belongs to the indicated set of tagged symbols. -/
def Within (A : Set (Sigma Γ)) (S : ∀ k, List (Γ k)) : Prop :=
  ∀ k a, a ∈ S k → Sigma.mk k a ∈ A

variable [DecidableEq K]

theorem stepAux_within (q : TM2.Stmt Γ Λ σ) {A : Set (Sigma Γ)}
    (hA : written q ⊆ A) (v : σ) (S : ∀ k, List (Γ k)) (hS : Within A S) :
    Within A (TM2.stepAux q v S).stk := by
  induction q generalizing v S with
  | push k f q ih =>
    apply ih (fun _ hx => hA (Or.inr hx))
    intro j a ha
    by_cases hj : j = k
    · subst j
      rw [Function.update_self] at ha
      rcases List.mem_cons.mp ha with (rfl | ha)
      · exact hA (Or.inl ⟨v, rfl⟩)
      · exact hS k a ha
    · rw [Function.update_of_ne hj] at ha
      exact hS j a ha
  | peek k f q ih => exact ih hA _ _ hS
  | pop k f q ih =>
    apply ih hA
    intro j a ha
    by_cases hj : j = k
    · subst j
      rw [Function.update_self] at ha
      exact hS k a (List.mem_of_mem_tail ha)
    · rw [Function.update_of_ne hj] at ha
      exact hS j a ha
  | load f q ih => exact ih hA _ _ hS
  | branch f q r ihq ihr =>
    cases hv : f v
    · simpa only [TM2.stepAux, hv, Bool.cond_false] using
        ihr (fun _ hx => hA (Or.inr hx)) v S hS
    · simpa only [TM2.stepAux, hv, Bool.cond_true] using
        ihq (fun _ hx => hA (Or.inl hx)) v S hS
  | goto f => exact hS
  | halt => exact hS

theorem step_within (M : Λ → TM2.Stmt Γ Λ σ) {A : Set (Sigma Γ)}
    (hM : ∀ l, written (M l) ⊆ A) {c d : TM2.Cfg Γ Λ σ}
    (hc : Within A c.stk) (hd : d ∈ TM2.step M c) : Within A d.stk := by
  rcases c with ⟨l,v,S⟩
  cases l with
  | none => simp [TM2.step] at hd
  | some l =>
    have he : TM2.stepAux (M l) v S = d := by simpa [TM2.step] using hd
    rw [← he]
    exact stepAux_within (M l) (hM l) v S hc

theorem reaches_within (M : Λ → TM2.Stmt Γ Λ σ) {A : Set (Sigma Γ)}
    (hM : ∀ l, written (M l) ⊆ A) {c d : TM2.Cfg Γ Λ σ}
    (hc : Within A c.stk) (hd : Reaches (TM2.step M) c d) : Within A d.stk := by
  induction hd with
  | refl => exact hc
  | tail hstep h ih => exact step_within M hM ih h

/-- One finite symbol set works for every input and every reachable state. -/
theorem exists_finite_reachable_alphabet (tm : FinTM2) :
    ∃ A : Set (Sigma tm.Γ), A.Finite ∧
      ∀ (input : List (tm.Γ tm.k₀)) (c : tm.Cfg),
        Reaches tm.step (initList tm input) c → Within A c.stk := by
  letI := tm.ΛFin
  letI := tm.σFin
  letI := tm.Γk₀Fin
  let A : Set (Sigma tm.Γ) :=
    Set.range (fun a : tm.Γ tm.k₀ => Sigma.mk tm.k₀ a) ∪ ⋃ l, written (tm.m l)
  have hA : A.Finite := (Set.finite_range _).union
    (Set.finite_iUnion (fun l => written_finite (tm.m l)))
  refine ⟨A, hA, ?_⟩
  intro input c hc
  apply reaches_within tm.m (fun l a ha => Or.inr (Set.mem_iUnion.mpr ⟨l,ha⟩)) ?_ hc
  intro k a ha
  by_cases hk : k = tm.k₀
  · subst k
    exact Or.inl ⟨a,rfl⟩
  · simp [initList, hk] at ha

#check exists_finite_reachable_alphabet
assert_pure_kernel exists_finite_reachable_alphabet


/-- The alphabet obtained by retaining just the indicated tagged symbols. -/
def Alphabet (A : Set (Sigma Γ)) (k : K) := {a : Γ k // Sigma.mk k a ∈ A}

/-- Restrict all pushes to the selected alphabet; reads forget the membership proof. -/
def restrictStmt (A : Set (Sigma Γ)) (q : TM2.Stmt Γ Λ σ)
    (hq : written q ⊆ A) : TM2.Stmt (Alphabet A) Λ σ :=
  match q with
  | .push k f q => .push k (fun v => ⟨f v, hq (Or.inl ⟨v, rfl⟩)⟩)
      (restrictStmt A q (fun _ hx => hq (Or.inr hx)))
  | .peek k f q => .peek k (fun v x => f v (x.map Subtype.val)) (restrictStmt A q hq)
  | .pop k f q => .pop k (fun v x => f v (x.map Subtype.val)) (restrictStmt A q hq)
  | .load f q => .load f (restrictStmt A q hq)
  | .branch f q r => .branch f
      (restrictStmt A q (fun _ hx => hq (Or.inl hx)))
      (restrictStmt A r (fun _ hx => hq (Or.inr hx)))
  | .goto f => .goto f
  | .halt => .halt

/-- Erase the membership proofs from each stack. -/
def eraseStacks {A : Set (Sigma Γ)} (S : ∀ k, List (Alphabet A k)) : ∀ k, List (Γ k) :=
  fun k => (S k).map Subtype.val

/-- Interpret a restricted configuration in the original machine. -/
def eraseCfg {A : Set (Sigma Γ)} (c : TM2.Cfg (Alphabet A) Λ σ) : TM2.Cfg Γ Λ σ :=
  ⟨c.l, c.var, eraseStacks c.stk⟩

theorem eraseStacks_update {A : Set (Sigma Γ)} (S : ∀ k, List (Alphabet A k))
    (k : K) (L : List (Alphabet A k)) :
    eraseStacks (Function.update S k L) =
      Function.update (eraseStacks S) k (L.map Subtype.val) := by
  funext j
  by_cases hj : j = k
  · subst j; simp [eraseStacks]
  · simp [eraseStacks, hj]

/-- Each restricted statement executes exactly its original statement. -/
theorem erase_stepAux (A : Set (Sigma Γ)) (q : TM2.Stmt Γ Λ σ) (hq : written q ⊆ A)
    (v : σ) (S : ∀ k, List (Alphabet A k)) :
    eraseCfg (TM2.stepAux (restrictStmt A q hq) v S) =
      TM2.stepAux q v (eraseStacks S) := by
  induction q generalizing v S with
  | push k f q ih =>
    simp only [restrictStmt, TM2.stepAux]
    erw [ih]
    simp only [eraseStacks_update]
    rfl
  | peek k f q ih =>
    simp only [restrictStmt, TM2.stepAux]
    erw [ih]
    simp only [eraseStacks]
    erw [List.head?_map]
    rfl
  | pop k f q ih =>
    simp only [restrictStmt, TM2.stepAux]
    erw [ih]
    simp only [eraseStacks_update, eraseStacks]
    erw [List.head?_map, List.map_tail]
    rfl
  | load f q ih => exact ih hq _ _
  | branch f q r ihq ihr =>
    cases hv : f v
    · simpa only [restrictStmt, TM2.stepAux, hv, Bool.cond_false] using
        ihr (fun _ hx => hq (Or.inr hx)) v S
    · simpa only [restrictStmt, TM2.stepAux, hv, Bool.cond_true] using
        ihq (fun _ hx => hq (Or.inl hx)) v S
  | goto f => rfl
  | halt => rfl

/-- Exact single-step simulation, including the halted case. -/
theorem erase_step (A : Set (Sigma Γ)) (M : Λ → TM2.Stmt Γ Λ σ)
    (hM : ∀ l, written (M l) ⊆ A) (c : TM2.Cfg (Alphabet A) Λ σ) :
    (TM2.step (fun l => restrictStmt A (M l) (hM l)) c).map eraseCfg =
      TM2.step M (eraseCfg c) := by
  rcases c with ⟨l,v,S⟩
  cases l with
  | none => rfl
  | some l => exact congrArg some (erase_stepAux A (M l) (hM l) v S)

omit [DecidableEq K] in
/-- Restriction does not identify different configurations. -/
theorem eraseCfg_injective {A : Set (Sigma Γ)} :
    Function.Injective (@eraseCfg K Γ Λ σ A) := by
  intro c d h
  cases c with | mk l v S =>
    cases d with | mk l' v' S' =>
      simp only [eraseCfg, TM2.Cfg.mk.injEq] at h
      obtain ⟨rfl, rfl, h⟩ := h
      congr 1
      funext k
      exact (List.map_injective_iff.mpr Subtype.val_injective) (congrFun h k)



/-- Iteration commutes with erasure, with the same number of steps. -/
theorem erase_iterate (A : Set (Sigma Γ)) (M : Λ → TM2.Stmt Γ Λ σ)
    (hM : ∀ l, written (M l) ⊆ A) (n : ℕ)
    (c : Option (TM2.Cfg (Alphabet A) Λ σ)) :
    ((fun x => x.bind (TM2.step (fun l => restrictStmt A (M l) (hM l))))^[n] c).map
        eraseCfg =
      (fun x => x.bind (TM2.step M))^[n] (c.map eraseCfg) := by
  have h : Function.Semiconj (Option.map eraseCfg)
      (fun x => x.bind (TM2.step (fun l => restrictStmt A (M l) (hM l))))
      (fun x => x.bind (TM2.step M)) := by
    intro c
    cases c with
    | none => rfl
    | some c => exact erase_step A M hM c
  exact h.iterate_right n c

/-- Lift a bounded execution to the restricted machine without any time overhead. -/
def restrictExecution (A : Set (Sigma Γ)) (M : Λ → TM2.Stmt Γ Λ σ)
    (hM : ∀ l, written (M l) ⊆ A) (c : TM2.Cfg (Alphabet A) Λ σ)
    (d : Option (TM2.Cfg (Alphabet A) Λ σ)) (n : ℕ)
    (h : EvalsToInTime (TM2.step M) (eraseCfg c) (d.map eraseCfg) n) :
    EvalsToInTime (TM2.step (fun l => restrictStmt A (M l) (hM l))) c d n where
  steps := h.steps
  steps_le_m := h.steps_le_m
  evals_in_steps := by
    apply (Option.map_injective eraseCfg_injective)
    exact (erase_iterate A M hM h.steps (some c)).trans h.evals_in_steps

/-- Include the full input and output alphabets, and every program write. -/
def allowed (tm : FinTM2) : Set (Sigma tm.Γ) :=
  Set.range (fun a : tm.Γ tm.k₀ => Sigma.mk tm.k₀ a) ∪
  Set.range (fun a : tm.Γ tm.k₁ => Sigma.mk tm.k₁ a) ∪ ⋃ l, written (tm.m l)

theorem allowed_finite (tm : FinTM2) [Finite (tm.Γ tm.k₁)] : (allowed tm).Finite := by
  letI := tm.Γk₀Fin
  letI := tm.ΛFin
  letI := tm.σFin
  exact ((Set.finite_range _).union (Set.finite_range _)).union
    (Set.finite_iUnion (fun l => written_finite (tm.m l)))

theorem allowed_written (tm : FinTM2) (l : tm.Λ) : written (tm.m l) ⊆ allowed tm :=
  fun _ hx => Or.inr (Set.mem_iUnion.mpr ⟨l,hx⟩)

instance alphabet_finite {A : Set (Sigma Γ)} [Finite A] (k : K) : Finite (Alphabet A k) :=
  Finite.of_injective (fun a => (⟨Sigma.mk k a.val, a.property⟩ : A))
    (by
      intro a b h
      apply Subtype.ext
      exact eq_of_heq (Sigma.mk.inj_iff.mp (congrArg Subtype.val h)).2)

/-- Repackage the program with finite work alphabets and unchanged control. -/
noncomputable def restrictMachine (tm : FinTM2) [Finite (tm.Γ tm.k₁)] : FinTM2 := by
  letI : Finite (allowed tm) := (allowed_finite tm).to_subtype
  exact {
    K := tm.K
    kDecidableEq := tm.kDecidableEq
    kFin := tm.kFin
    k₀ := tm.k₀
    k₁ := tm.k₁
    Γ := Alphabet (allowed tm)
    Λ := tm.Λ
    main := tm.main
    ΛFin := tm.ΛFin
    σ := tm.σ
    initialState := tm.initialState
    σFin := tm.σFin
    Γk₀Fin := Fintype.ofFinite _
    m := fun l => restrictStmt (allowed tm) (tm.m l) (allowed_written tm l) }

theorem restrictMachine_finite (tm : FinTM2) [Finite (tm.Γ tm.k₁)] (k : tm.K) :
    Finite ((restrictMachine tm).Γ k) := by
  letI : Finite (allowed tm) := (allowed_finite tm).to_subtype
  exact alphabet_finite k

/-- Whenever the set includes an entire stack alphabet, restriction is an equivalence there. -/
def alphabetEquiv (A : Set (Sigma Γ)) (k : K) (h : ∀ a, Sigma.mk k a ∈ A) :
    Alphabet A k ≃ Γ k where
  toFun := Subtype.val
  invFun a := ⟨a,h a⟩
  left_inv _ := rfl
  right_inv _ := rfl

def inputEquiv (tm : FinTM2) [Finite (tm.Γ tm.k₁)] :
    (restrictMachine tm).Γ tm.k₀ ≃ tm.Γ tm.k₀ :=
  alphabetEquiv (allowed tm) tm.k₀ (fun a => Or.inl (Or.inl ⟨a,rfl⟩))

def outputEquiv (tm : FinTM2) [Finite (tm.Γ tm.k₁)] :
    (restrictMachine tm).Γ tm.k₁ ≃ tm.Γ tm.k₁ :=
  alphabetEquiv (allowed tm) tm.k₁ (fun a => Or.inl (Or.inr ⟨a,rfl⟩))

theorem erase_initList (tm : FinTM2) [Finite (tm.Γ tm.k₁)] (L : List (tm.Γ tm.k₀)) :
    eraseCfg (initList (restrictMachine tm) (L.map (inputEquiv tm).symm)) = initList tm L := by
  change TM2.Cfg.mk _ _ _ = TM2.Cfg.mk _ _ _
  erw [TM2.Cfg.mk.injEq]
  refine ⟨rfl, rfl, ?_⟩
  funext k
  dsimp only [initList, eraseStacks, restrictMachine]
  split_ifs with hk
  · subst k
    change (L.map (fun a => (⟨a, _⟩ : Alphabet (allowed tm) tm.k₀))).map Subtype.val = L
    exact (List.map_map ..).trans (List.map_id L)
  · rfl

theorem erase_haltList (tm : FinTM2) [Finite (tm.Γ tm.k₁)] (L : List (tm.Γ tm.k₁)) :
    eraseCfg (haltList (restrictMachine tm) (L.map (outputEquiv tm).symm)) = haltList tm L := by
  change TM2.Cfg.mk _ _ _ = TM2.Cfg.mk _ _ _
  erw [TM2.Cfg.mk.injEq]
  refine ⟨rfl, rfl, ?_⟩
  funext k
  dsimp only [haltList, eraseStacks, restrictMachine]
  split_ifs with hk
  · subst k
    change (L.map (fun a => (⟨a, _⟩ : Alphabet (allowed tm) tm.k₁))).map Subtype.val = L
    exact (List.map_map ..).trans (List.map_id L)
  · rfl



/-- Restrict any polynomial-time computation with a finite output alphabet.
The input encoding, output encoding, function and time polynomial all remain unchanged. -/
noncomputable def restrictPolyTime {α β αΓ βΓ : Type} [Finite βΓ]
    {ea : α → List αΓ} {eb : β → List βΓ} {f : α → β}
    (h : TM2ComputableInPolyTime ea eb f) : TM2ComputableInPolyTime ea eb f := by
  letI : Finite (h.tm.Γ h.tm.k₁) := Finite.of_equiv βΓ h.outputAlphabet.symm
  exact {
    tm := restrictMachine h.tm
    inputAlphabet := (inputEquiv h.tm).trans h.inputAlphabet
    outputAlphabet := (outputEquiv h.tm).trans h.outputAlphabet
    time := h.time
    outputsFun := fun a => by
      let c := initList (restrictMachine h.tm)
        ((ea a).map (((inputEquiv h.tm).trans h.inputAlphabet).symm))
      let d := haltList (restrictMachine h.tm)
        ((eb (f a)).map (((outputEquiv h.tm).trans h.outputAlphabet).symm))
      apply restrictExecution (allowed h.tm) h.tm.m (allowed_written h.tm) c (some d)
      have hc : eraseCfg c = initList h.tm ((ea a).map h.inputAlphabet.symm) := by
        dsimp only [c]
        erw [← List.map_map (f := h.inputAlphabet.symm) (g := (inputEquiv h.tm).symm)]
        exact erase_initList h.tm ((ea a).map h.inputAlphabet.symm)
      have hd : eraseCfg d = haltList h.tm ((eb (f a)).map h.outputAlphabet.symm) := by
        dsimp only [d]
        erw [← List.map_map (f := h.outputAlphabet.symm) (g := (outputEquiv h.tm).symm)]
        exact erase_haltList h.tm ((eb (f a)).map h.outputAlphabet.symm)
      change EvalsToInTime _ (eraseCfg c) (some (eraseCfg d)) _
      rw [hc, hd]
      exact h.outputsFun a }

/-- All work alphabets of the restricted polynomial-time computation are finite. -/
theorem restrictPolyTime_finite {α β αΓ βΓ : Type} [Finite βΓ]
    {ea : α → List αΓ} {eb : β → List βΓ} {f : α → β}
    (h : TM2ComputableInPolyTime ea eb f) (k : (restrictPolyTime h).tm.K) :
    Finite ((restrictPolyTime h).tm.Γ k) := by
  letI : Finite (h.tm.Γ h.tm.k₁) := Finite.of_equiv βΓ h.outputAlphabet.symm
  exact restrictMachine_finite h.tm k

/-- The restriction preserves the actual time polynomial. -/
theorem restrictPolyTime_time {α β αΓ βΓ : Type} [Finite βΓ]
    {ea : α → List αΓ} {eb : β → List βΓ} {f : α → β}
    (h : TM2ComputableInPolyTime ea eb f) : (restrictPolyTime h).time = h.time := rfl

#check restrictPolyTime
assert_pure_kernel erase_iterate
assert_pure_kernel restrictPolyTime
assert_pure_kernel restrictPolyTime_finite
assert_pure_kernel restrictPolyTime_time



/-- A concrete identity machine with a genuinely infinite work alphabet.
Its one statement pushes and removes the natural number 7 before halting. -/
def natWorkIdentity : FinTM2 where
  K := Bool
  k₀ := false
  k₁ := false
  Γ := fun | false => Bool | true => ℕ
  Λ := Unit
  main := ()
  σ := Unit
  initialState := ()
  m _ := .push true (fun _ => 7) (.pop true (fun v _ => v) .halt)

example : Infinite (natWorkIdentity.Γ true) := inferInstanceAs (Infinite ℕ)

/-- The infinite-work-alphabet example computes identity in one step. -/
noncomputable def natWorkIdentityComputable : TM2ComputableInPolyTime
    (fun x : List Bool => x) (fun x : List Bool => x) id where
  tm := natWorkIdentity
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  time := 1
  outputsFun x := by
    refine ⟨⟨1, ?_⟩, by simp⟩
    change some (TM2.stepAux _ () _) = some (haltList natWorkIdentity _)
    congr 1
    change TM2.Cfg.mk _ _ _ = TM2.Cfg.mk _ _ _
    erw [TM2.Cfg.mk.injEq]
    refine ⟨rfl, rfl, ?_⟩
    funext k
    cases k <;> rfl

example : (restrictPolyTime natWorkIdentityComputable).time = 1 := rfl
example (k : (restrictPolyTime natWorkIdentityComputable).tm.K) :
    Finite ((restrictPolyTime natWorkIdentityComputable).tm.Γ k) :=
  restrictPolyTime_finite natWorkIdentityComputable k
assert_pure_kernel natWorkIdentityComputable

end PhysProof.TM2FiniteAlphabet
