import PhysProof.Foundations.Complexity.CookLevin.PortChecks

/-!
# Explicit CNF expansion of fixed-width local constraints

Each rejected local bit pattern contributes a clause forbidding that pattern.
Enumeration is explicit and false-first. Repeated variable queries and zero
slots are allowed. This is a data-level construction with a size bound, not a
polynomial-time TM2 serializer. The exponential factor is in the slot width;
it is a constant only when the verifier and local width are fixed.
-/
namespace PhysProof.CookLevin.CNFExpansion

abbrev Literal (I : Type) := I × Bool
abbrev Clause (I : Type) := List (Literal I)
abbrev Formula (I : Type) := List (Clause I)

def Clause.Holds {I : Type} (assignment : I → Bool) (clause : Clause I) : Prop :=
  ∃ literal ∈ clause, assignment literal.1 = literal.2

def Formula.Holds {I : Type} (assignment : I → Bool) (formula : Formula I) : Prop :=
  ∀ clause ∈ formula, Clause.Holds assignment clause

def Formula.Satisfiable {I : Type} (formula : Formula I) : Prop :=
  ∃ assignment, Formula.Holds assignment formula

def patterns : (k : ℕ) → List (Fin k → Bool)
  | 0 => [fun i => Fin.elim0 i]
  | k + 1 => (patterns k).map (Fin.cons false) ++ (patterns k).map (Fin.cons true)

theorem patterns_length (k : ℕ) : (patterns k).length = 2 ^ k := by
  induction k with
  | zero => rfl
  | succ k ih => simp [patterns, ih, pow_succ]; omega

theorem mem_patterns {k : ℕ} (pattern : Fin k → Bool) : pattern ∈ patterns k := by
  induction k with
  | zero =>
    have h : pattern = (fun i => Fin.elim0 i) := by funext i; exact Fin.elim0 i
    simp [patterns, h]
  | succ k ih =>
    have ht := ih (Fin.tail pattern)
    have hf := Fin.cons_self_tail pattern
    cases h : pattern 0 with
    | false =>
      apply List.mem_append_left
      exact List.mem_map.mpr ⟨Fin.tail pattern, ht, by simpa [h] using hf⟩
    | true =>
      apply List.mem_append_right
      exact List.mem_map.mpr ⟨Fin.tail pattern, ht, by simpa [h] using hf⟩

def blockingClause {I : Type} {k : ℕ} (query : Fin k → I)
    (pattern : Fin k → Bool) : Clause I :=
  (List.finRange k).map (fun j => (query j, !pattern j))

theorem blockingClause_length {I : Type} {k : ℕ} (query : Fin k → I)
    (pattern : Fin k → Bool) : (blockingClause query pattern).length = k := by
  simp [blockingClause]

theorem blockingClause_holds_iff {I : Type} {k : ℕ} (assignment : I → Bool)
    (query : Fin k → I) (pattern : Fin k → Bool) :
    Clause.Holds assignment (blockingClause query pattern) ↔
      ∃ j, assignment (query j) ≠ pattern j := by
  simp [Clause.Holds, blockingClause, Bool.eq_not_iff]

def eventClauses {I : Type} {m k : ℕ} (C : LocalCSP Bool I (Fin m) (Fin k))
    (event : Fin m) : Formula I :=
  ((patterns k).filter (fun pattern => !(C.accepts event pattern))).map
    (blockingClause (C.query event))

def compile {I : Type} {m k : ℕ} (C : LocalCSP Bool I (Fin m) (Fin k)) : Formula I :=
  (List.finRange m).flatMap (eventClauses C)

theorem mem_compile_iff {I : Type} {m k : ℕ} (C : LocalCSP Bool I (Fin m) (Fin k))
    (clause : Clause I) : clause ∈ compile C ↔
      ∃ event pattern, C.accepts event pattern = false ∧
        blockingClause (C.query event) pattern = clause := by
  simp [compile, eventClauses, mem_patterns]

theorem holds_iff {I : Type} {m k : ℕ} (C : LocalCSP Bool I (Fin m) (Fin k))
    (assignment : I → Bool) : Formula.Holds assignment (compile C) ↔
      ∀ event, C.accepts event (assignment ∘ C.query event) = true := by
  constructor
  · intro h event
    cases he : C.accepts event (assignment ∘ C.query event) with
    | true => rfl
    | false =>
      have hc : blockingClause (C.query event) (assignment ∘ C.query event) ∈ compile C :=
        (mem_compile_iff C _).2 ⟨event, assignment ∘ C.query event, he, rfl⟩
      obtain ⟨j, hj⟩ := (blockingClause_holds_iff _ _ _).1 (h _ hc)
      exact False.elim (hj rfl)
  · intro h clause hc
    obtain ⟨event, pattern, hp, rfl⟩ := (mem_compile_iff C clause).1 hc
    apply (blockingClause_holds_iff _ _ _).2
    by_contra hn
    have same : assignment ∘ C.query event = pattern := by
      funext j
      exact Classical.byContradiction (fun hj => hn ⟨j, hj⟩)
    have ht := h event
    rw [same, hp] at ht
    exact Bool.noConfusion ht

theorem satisfiable_iff {I : Type} {m k : ℕ} (C : LocalCSP Bool I (Fin m) (Fin k)) :
    Formula.Satisfiable (compile C) ↔ C.Satisfiable := by
  simp only [Formula.Satisfiable, LocalCSP.Satisfiable, holds_iff]

theorem event_length_le {I : Type} {m k : ℕ} (C : LocalCSP Bool I (Fin m) (Fin k))
    (event : Fin m) : (eventClauses C event).length ≤ 2 ^ k := by
  simpa [eventClauses, patterns_length] using
    List.length_filter_le (fun pattern => !(C.accepts event pattern)) (patterns k)

theorem clauses_length_le {I : Type} {m k : ℕ} (C : LocalCSP Bool I (Fin m) (Fin k)) :
    (compile C).length ≤ m * 2 ^ k := by
  have bound (events : List (Fin m)) :
      (events.flatMap (eventClauses C)).length ≤ events.length * 2 ^ k := by
    induction events with
    | nil => simp
    | cons e events ih =>
      have he := event_length_le C e
      simp only [List.flatMap_cons, List.length_append, List.length_cons, Nat.succ_mul]
      omega
  simpa [compile] using bound (List.finRange m)

theorem clause_length {I : Type} {m k : ℕ} (C : LocalCSP Bool I (Fin m) (Fin k))
    {clause : Clause I} (h : clause ∈ compile C) : clause.length = k := by
  obtain ⟨event, pattern, _, rfl⟩ := (mem_compile_iff C clause).1 h
  exact blockingClause_length _ _

def literalCount {I : Type} (formula : Formula I) : ℕ := (formula.map List.length).sum

theorem literalCount_eq {I : Type} {k : ℕ} (formula : Formula I)
    (h : ∀ clause ∈ formula, clause.length = k) : literalCount formula = formula.length * k := by
  induction formula with
  | nil => simp [literalCount]
  | cons c formula ih =>
    have hc := h c (by simp)
    have ht := ih (fun d hd => h d (by simp [hd]))
    simp only [literalCount, List.map_cons, List.sum_cons, List.length_cons, Nat.succ_mul] at *
    omega

theorem literalCount_le {I : Type} {m k : ℕ} (C : LocalCSP Bool I (Fin m) (Fin k)) :
    literalCount (compile C) ≤ m * 2 ^ k * k := by
  rw [literalCount_eq (compile C) (fun _ h => clause_length C h)]
  exact Nat.mul_le_mul_right k (clauses_length_le C)

def xorExample : LocalCSP Bool (Fin 2) (Fin 1) (Fin 2) where
  query _ j := j
  accepts _ bits := Bool.xor (bits 0) (bits 1)

example : (compile xorExample).length = 2 := by decide
example : literalCount (compile xorExample) = 4 := by decide
example : ¬ Formula.Holds (fun _ => false) (compile xorExample) := by
  rw [holds_iff]
  simp [xorExample]
example : Formula.Holds (fun j => decide (j = 0)) (compile xorExample) := by
  rw [holds_iff]
  intro event
  rfl

def repeatedQuery : LocalCSP Bool (Fin 1) (Fin 1) (Fin 2) where
  query _ _ := 0
  accepts _ bits := Bool.xor (bits 0) (bits 1)

example : ¬ Formula.Satisfiable (compile repeatedQuery) := by
  rw [satisfiable_iff]
  rintro ⟨a, ha⟩
  have h := ha 0
  simp [repeatedQuery, Function.comp_def] at h

/-- An impossible zero-slot constraint produces the empty, false clause. -/
def zeroSlotReject : LocalCSP Bool Unit (Fin 1) (Fin 0) where
  query _ := Fin.elim0
  accepts _ _ := false

example : compile zeroSlotReject = [[]] := by decide

#check satisfiable_iff
assert_pure_kernel satisfiable_iff
assert_pure_kernel clauses_length_le
assert_pure_kernel literalCount_le
end PhysProof.CookLevin.CNFExpansion
