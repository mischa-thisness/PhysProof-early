import PhysProof.Foundations.Complexity.CookLevin.OutputDefinability
import PhysProof.Foundations.Complexity.CookLevin.CNFSerialization

/-!
# A timed printer for explicitly definable CNF families

The inputs to this compiler are expression witnesses for clause counts, widths,
variable indices and polarities. It constructs a finite-alphabet TM2 that writes
our exact nested-list encoding in polynomial time. Instantiating these witnesses
for the full NP tableau remains separate work. No runtime hypothesis is assumed.
-/
namespace PhysProof.CookLevin.CNFFamilyMachine
open BoundedExpr CNFExpansion

/-- A formula family whose enumeration is described in the bounded language.
The two arguments of literal expressions are literal index, then clause index. -/
structure Family where
  clauses : List Bool → ℕ
  width : List Bool → ℕ → ℕ
  index : List Bool → ℕ → ℕ → ℕ
  polarity : List Bool → ℕ → ℕ → Bool
  clauses_def : Def (fun x (_ : Fin 0 → ℕ) => clauses x)
  width_def : Def (fun x (a : Fin 1 → ℕ) => width x (a 0))
  index_def : Def (fun x (a : Fin 2 → ℕ) => index x (a 1) (a 0))
  polarity_def : FDef (fun x (a : Fin 2 → ℕ) => polarity x (a 1) (a 0))

namespace Family

def clause (F : Family) (x : List Bool) (i : ℕ) : Clause ℕ :=
  (List.range (F.width x i)).map (fun j => (F.index x i j, F.polarity x i j))

def formula (F : Family) (x : List Bool) : Formula ℕ :=
  (List.range (F.clauses x)).map (F.clause x)

theorem literal_def (F : Family) :
    OutDef (fun x (a : Fin 2 → ℕ) =>
      CNFSerialization.encodeLiteral (F.index x (a 1) (a 0), F.polarity x (a 1) (a 0))) := by
  apply OutDef.congr
    (OutDef.finiteBind F.polarity_def
      (fun b x a => [b] ++ natBits (F.index x (a 1) (a 0)))
      (fun b => (OutDef.bit b).append (OutDef.nat F.index_def)))
  intro x a
  rfl

theorem clause_def (F : Family) :
    OutDef (fun x (a : Fin 1 → ℕ) => CNFSerialization.encodeClause (F.clause x (a 0))) := by
  apply ((OutDef.nat F.width_def).append
    (OutDef.loop F.width_def F.literal_def)).congr
  intro x a
  simp [CNFSerialization.encodeClause, CNFSerialization.encodeList, clause,
    List.flatMap_map, Function.comp_def, natBits]

theorem bits_def (F : Family) :
    OutDef (fun x (_ : Fin 0 → ℕ) => CNFSerialization.encode (F.formula x)) := by
  apply ((OutDef.nat F.clauses_def).append
    (OutDef.loop F.clauses_def F.clause_def)).congr
  intro x a
  simp [CNFSerialization.encode, CNFSerialization.encodeList, formula,
    List.flatMap_map, Function.comp_def, natBits]

/-- A concrete finite machine is obtained from the expression witness. -/
noncomputable def computation (F : Family) :
    Turing.TM2ComputableInPolyTime id CNFSerialization.encode F.formula :=
  Output.realizes CNFSerialization.encode F.formula
    (Classical.choose F.bits_def) (fun x => Classical.choose_spec F.bits_def x Fin.elim0)

theorem computation_alphabet (F : Family) : FiniteAlphabet F.computation.tm :=
  Output.realizes_alphabet CNFSerialization.encode F.formula
    (Classical.choose F.bits_def) (fun x => Classical.choose_spec F.bits_def x Fin.elim0)

theorem decode_output (F : Family) (x : List Bool) :
    CNFSerialization.decode (CNFSerialization.encode (F.formula x)) = some (F.formula x) :=
  CNFSerialization.decode_encode _

end Family

/-- One clause containing the input bits as polarities. Empty input produces one
empty clause, which is unsatisfiable; this exercises the serializer's boundary. -/
def inputClause : Family where
  clauses := fun _ => 1
  width := fun x _ => x.length
  index := fun _ _ j => j
  polarity := fun x _ j => x[j]?.getD false
  clauses_def := Def.lit 1
  width_def := Def.length
  index_def := Def.arg 0
  polarity_def := FDef.bool ((Def.arg 0).bit)

/-- One unit clause per input bit. Empty input produces zero clauses. -/
def inputUnits : Family where
  clauses := List.length
  width := fun _ _ => 1
  index := fun _ i _ => i
  polarity := fun x i _ => x[i]?.getD false
  clauses_def := Def.length
  width_def := Def.lit 1
  index_def := Def.arg 1
  polarity_def := FDef.bool ((Def.arg 1).bit)

example : inputClause.formula [] = [[]] := rfl
example : inputUnits.formula [] = [] := rfl
example : inputClause.formula [false, true] = [[(0, false), (1, true)]] := rfl
example : inputUnits.formula [false, true] = [[(0, false)], [(1, true)]] := rfl
example : CNFSerialization.encode (inputClause.formula []) = [true, false, false] := rfl
example : CNFSerialization.encode (inputUnits.formula []) = [false] := rfl
example : ¬(inputClause.formula []).Satisfiable := by
  simp [inputClause, Family.formula, Family.clause, Formula.Satisfiable,
    Formula.Holds, Clause.Holds]
example : (inputUnits.formula []).Satisfiable := by
  exact ⟨fun _ => false, by simp [inputUnits, Family.formula, Formula.Holds]⟩

#check inputClause.computation.outputsFun
#check inputUnits.computation.outputsFun
assert_pure_kernel Family.computation
assert_pure_kernel Family.computation_alphabet
assert_pure_kernel Family.decode_output
assert_pure_kernel BoundedExpr.Output.program_run
assert_pure_kernel BoundedExpr.Output.steps_le_time
assert_pure_kernel StackDSL.Code.Exec.trace
end PhysProof.CookLevin.CNFFamilyMachine
