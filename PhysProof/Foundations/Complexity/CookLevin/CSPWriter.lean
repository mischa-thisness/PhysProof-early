import PhysProof.Foundations.Complexity.CookLevin.CNFFamilyMachine

/-! A polynomial-time CNF printer for fixed-width local Boolean verifiers.
The raw event functions must have bounded-expression witnesses and agree with
the finite verifier on valid indices. These are constructive syntax obligations,
not assumptions of polynomial runtime or satisfiability. -/
noncomputable section
open scoped Classical
namespace PhysProof.CookLevin
open BoundedExpr CNFExpansion

structure NumberedCSP (k : ℕ) where
  «variables» : ℕ
  events : ℕ
  query : Fin events → Fin k → Fin «variables»
  accepts : Fin events → (Fin k → Bool) → Bool

namespace NumberedCSP
abbrev Pattern (k : ℕ) := Fin k → Bool

def constraints {k : ℕ} (C : NumberedCSP k) :
    LocalCSP Bool (Fin C.variables) (Fin C.events) (Fin k) := ⟨C.query, C.accepts⟩
def eventValue {k : ℕ} (C : NumberedCSP k) (a : Fin C.variables → Bool) (e : Fin C.events) : Bool :=
  C.accepts e (a ∘ C.query e)
end NumberedCSP

namespace CSPWriter
structure Family (k : ℕ) where
  verifier : List Bool → NumberedCSP k
  events_def : Def (fun x (_ : Fin 0 → ℕ) => (verifier x).events)
  query : Fin k → List Bool → ℕ → ℕ
  query_def : ∀ i, Def (fun x (a : Fin 1 → ℕ) => query i x (a 0))
  query_correct : ∀ x e i, query i x e.val = ((verifier x).query e i).val
  accepts : (Fin k → Bool) → List Bool → ℕ → Bool
  accepts_def : ∀ p, FDef (fun x (a : Fin 1 → ℕ) => accepts p x (a 0))
  accepts_correct : ∀ x e p, accepts p x e.val = (verifier x).accepts e p

namespace Family
variable {k : ℕ}

def clause (F : Family k) (x : List Bool) (e : ℕ) (p : Fin k → Bool) : Clause ℕ :=
  (List.finRange k).map (fun j => (F.query j x e, !p j))
def eventClauses (F : Family k) (x : List Bool) (e : ℕ) : Formula ℕ :=
  ((patterns k).filter (fun p => !(F.accepts p x e))).map (F.clause x e)
def formula (F : Family k) (x : List Bool) : Formula ℕ :=
  (List.range (F.verifier x).events).flatMap (F.eventClauses x)

theorem clause_def (F : Family k) (p : Fin k → Bool) :
    OutDef (fun x (a : Fin 1 → ℕ) => CNFSerialization.encodeClause (F.clause x (a 0) p)) := by
  apply ((OutDef.nat (Def.lit k)).append
    (OutDef.flatMap (List.finRange k)
      (fun j x a => [!p j] ++ natBits (F.query j x (a 0)))
      (fun j _ => (OutDef.bit (!p j)).append (OutDef.nat (F.query_def j))))).congr
  intro x a
  simp [CNFSerialization.encodeClause, CNFSerialization.encodeList,
    CNFSerialization.encodeLiteral, clause, List.flatMap_map, Function.comp_def, natBits]

theorem event_bits_def (F : Family k) :
    OutDef (fun x (a : Fin 1 → ℕ) =>
      (F.eventClauses x (a 0)).flatMap CNFSerialization.encodeClause) := by
  apply (OutDef.flatMap (patterns k)
    (fun p x a => if F.accepts p x (a 0) = false then
      CNFSerialization.encodeClause (F.clause x (a 0) p) else [])
    (fun p _ => ((F.clause_def p).when (F.accepts_def p false)).congr
      (by intro x a; dsimp only; split_ifs <;> rfl))).congr
  intro x a
  simp only [eventClauses, List.flatMap_map]
  induction patterns k with
  | nil => rfl
  | cons p ps ih => cases hp : F.accepts p x (a 0) <;> simp [hp, ih]

theorem filter_length_def {r : ℕ} {A : Type} (l : List A)
    (b : A → List Bool → (Fin r → ℕ) → Bool) (hb : ∀ v, FDef (b v)) :
    Def (fun x a => (l.filter (fun v => b v x a)).length) := by
  induction l with
  | nil => exact Def.lit 0
  | cons v l ih =>
    apply (Def.ite (hb v true) ih (ih.add (Def.lit 1))).congr
    intro x a
    cases h : b v x a <;> simp [h]

theorem event_count_def (F : Family k) :
    Def (fun x (a : Fin 1 → ℕ) => (F.eventClauses x (a 0)).length) := by
  simpa only [eventClauses, List.length_map] using
    filter_length_def (patterns k) (fun p x a => !(F.accepts p x (a 0)))
      (fun p => (F.accepts_def p).map Bool.not)

theorem bits_def (F : Family k) :
    OutDef (fun x (_ : Fin 0 → ℕ) => CNFSerialization.encode (F.formula x)) := by
  have count_def := Def.sum F.events_def F.event_count_def
  apply ((OutDef.nat count_def).append (OutDef.loop F.events_def F.event_bits_def)).congr
  intro x a
  simp only [CNFSerialization.encode, CNFSerialization.encodeList, formula,
    Output.length_range_flatMap, List.flatMap_assoc, natBits, Fin.cons_zero]

theorem formula_eq (F : Family k) (x : List Bool) :
    F.formula x = CNFSerialization.numberVariables (compile (F.verifier x).constraints) := by
  unfold formula
  rw [← List.map_coe_finRange_eq_range (n := (F.verifier x).events), List.flatMap_map]
  simp only [compile, CNFSerialization.numberVariables, List.map_flatMap]
  congr 1
  funext e
  simp [eventClauses, CNFExpansion.eventClauses, clause, blockingClause,
    NumberedCSP.constraints, F.accepts_correct, F.query_correct, List.map_map,
    Function.comp_def]

theorem satisfiable_iff (F : Family k) (x : List Bool) :
    (F.formula x).Satisfiable ↔ (F.verifier x).constraints.Satisfiable := by
  rw [formula_eq, CNFSerialization.numbered_satisfiable_iff, CNFExpansion.satisfiable_iff]

noncomputable def computation (F : Family k) :
    Turing.TM2ComputableInPolyTime id CNFSerialization.encode F.formula :=
  Output.realizes CNFSerialization.encode F.formula
    (Classical.choose F.bits_def) (fun x => Classical.choose_spec F.bits_def x Fin.elim0)

theorem computation_finite (F : Family k) : FiniteAlphabet F.computation.tm :=
  Output.realizes_alphabet CNFSerialization.encode F.formula
    (Classical.choose F.bits_def) (fun x => Classical.choose_spec F.bits_def x Fin.elim0)

#check computation
assert_pure_kernel computation
assert_pure_kernel computation_finite
assert_pure_kernel satisfiable_iff
end Family

/-- A zero-slot event tests the distinction between printing an empty clause and
printing no clause. Both cases still have actual timed machines. -/
def zeroSlots (accept : Bool) : Family 0 where
  verifier := fun _ => {
    «variables» := 0
    events := 1
    query := fun _ i => Fin.elim0 i
    accepts := fun _ _ => accept }
  events_def := Def.lit 1
  query := fun i => Fin.elim0 i
  query_def := fun i => Fin.elim0 i
  query_correct := fun _ _ i => Fin.elim0 i
  accepts := fun _ _ _ => accept
  accepts_def := fun _ => FDef.const accept
  accepts_correct := fun _ _ _ => rfl

example : (zeroSlots false).formula [] = [[]] := rfl
example : (zeroSlots true).formula [] = [] := rfl
example : CNFSerialization.encode ((zeroSlots false).formula []) = [true, false, false] := rfl
example : CNFSerialization.encode ((zeroSlots true).formula []) = [false] := rfl
#check (zeroSlots false).computation.outputsFun
#check (zeroSlots true).computation.outputsFun
assert_pure_kernel zeroSlots
end CSPWriter
end PhysProof.CookLevin
end
