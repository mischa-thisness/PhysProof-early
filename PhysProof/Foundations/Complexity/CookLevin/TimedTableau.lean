import PhysProof.Foundations.Complexity.CookLevin.TableauAcceptance
import PhysProof.Foundations.Complexity.CookLevin.ReverseVerifier

/-!
# A polynomial-time reduction from NP to encoded CNF satisfiability

The fixed-width tableau's query arithmetic and local tests have explicit bounded
expression witnesses. The compiler constructs an actual finite-alphabet TM2
printing CNF, and its formula is satisfiable exactly when the verifier accepts.
The original exact-certificate NP class is connected by the proved encoding
bridge. This is NP hardness of the specified encoded CNF language. SAT membership
in NP, a 3-CNF conversion, P versus NP, and byte-Brainfuck simulation are separate.
-/
namespace PhysProof.CookLevin.TimedTableau
open BoundedExpr NPTableau

noncomputable def family (V : NPVerifier) : CSPWriter.Family (queryNumber V) where
  verifier := canonicalVerifier V
  events_def := (((capacity_def V).add (Def.lit 1)).add
    ((horizon_def V).mul ((capacity_def V).add (Def.lit 1)))).add (Def.lit 1)
  query := fun i => rawQuery V ((slotIndex V).symm i)
  query_def := fun i => rawQuery_def V ((slotIndex V).symm i)
  query_correct := rawQuery_correct V
  accepts := rawAccepts V
  accepts_def := rawAccepts_def V
  accepts_correct := rawAccepts_correct V

noncomputable def formula (V : NPVerifier) (input : List Bool) : CNFExpansion.Formula ℕ :=
  (family V).formula input

noncomputable def bits (V : NPVerifier) (input : List Bool) : List Bool :=
  CNFSerialization.encode (formula V input)

theorem formula_satisfiable_iff (V : NPVerifier) (input : List Bool) :
    (formula V input).Satisfiable ↔ V.Accepts input := by
  rw [formula, CSPWriter.Family.satisfiable_iff]
  exact canonicalVerifier_satisfiable_iff V input

noncomputable def computation (V : NPVerifier) :
    Turing.TM2ComputableInPolyTime id id (bits V) where
  tm := (family V).computation.tm
  inputAlphabet := (family V).computation.inputAlphabet
  outputAlphabet := (family V).computation.outputAlphabet
  time := (family V).computation.time
  outputsFun x := (family V).computation.outputsFun x

theorem computation_finite (V : NPVerifier) : FiniteAlphabet (computation V).tm :=
  (family V).computation_finite

theorem decode_bits (V : NPVerifier) (input : List Bool) :
    CNFSerialization.decode (bits V input) = some (formula V input) :=
  CNFSerialization.decode_encode _

/-- Malformed encodings are outside this language. Formula satisfiability is the
usual existence of a Boolean assignment to its natural-numbered variables. -/
def EncodedSAT (input : List Bool) : Prop :=
  ∃ f, CNFSerialization.decode input = some f ∧ f.Satisfiable

theorem accepts_iff (V : NPVerifier) (input : List Bool) :
    V.Accepts input ↔ EncodedSAT (bits V input) := by
  simp only [EncodedSAT, decode_bits, Option.some.injEq]
  constructor
  · intro h
    exact ⟨formula V input, rfl, (formula_satisfiable_iff V input).2 h⟩
  · rintro ⟨f, he, hf⟩
    rw [← he] at hf
    exact (formula_satisfiable_iff V input).1 hf

/-- A many-one reduction with its actual timed machine and finite work alphabets. -/
structure Reduction (source target : List Bool → Prop) where
  map : List Bool → List Bool
  computation : Turing.TM2ComputableInPolyTime id id map
  finiteAlphabet : FiniteAlphabet computation.tm
  correct : ∀ input, source input ↔ target (map input)

noncomputable def verifierReduction (V : NPVerifier) : Reduction V.Accepts EncodedSAT :=
  ⟨bits V, computation V, computation_finite V, accepts_iff V⟩

/-- Every original exact-concatenation NP language reduces to this same encoded
CNF language. Neither NP definition is changed or assumed equivalent here. -/
theorem originalNP_reduces (L : Complexity.DecisionProblem) (hL : Complexity.InNP L) :
    Nonempty (Reduction (fun input => L input = true) EncodedSAT) := by
  obtain ⟨V, hV⟩ := (ReverseVerifier.inNP_iff_framed L).1 hL
  exact ⟨⟨bits V, computation V, computation_finite V,
    fun input => (hV input).trans (accepts_iff V input)⟩⟩

example : Nonempty (Reduction (fun _ : List Bool => true = true) EncodedSAT) :=
  originalNP_reduces _ Complexity.inNP_const_true
example : ¬EncodedSAT [true, false, false] := by
  simp [EncodedSAT, CNFSerialization.decode, CNFSerialization.readList,
    CNFSerialization.readMany, CNFSerialization.readClause, readHeader,
    CNFExpansion.Formula.Satisfiable, CNFExpansion.Formula.Holds, CNFExpansion.Clause.Holds]
example : ¬EncodedSAT [false, true] := by
  simp [EncodedSAT, CNFSerialization.decode, CNFSerialization.readList,
    CNFSerialization.readMany, readHeader]

#check computation
#check originalNP_reduces
assert_pure_kernel formula_satisfiable_iff
assert_pure_kernel computation
assert_pure_kernel computation_finite
assert_pure_kernel decode_bits
assert_pure_kernel accepts_iff
assert_pure_kernel originalNP_reduces
end PhysProof.CookLevin.TimedTableau
