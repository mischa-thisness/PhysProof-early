import PhysProof.Foundations.Complexity.CookLevin.CNFExpansion
import PhysProof.Foundations.Complexity.CookLevin.Encoding

/-!
# A lossless Boolean serialization of CNF

Literals carry polarity followed by a unary variable index. Clauses and formulas
carry unary list lengths. The zero-clause formula differs from the formula with
one empty clause. Round-trip and output-size proofs do not assert a TM2 runtime;
an actual generator for the tableau reduction remains a separate construction.
-/
namespace PhysProof.CookLevin.CNFSerialization
open CNFExpansion

def encodeList {α : Type} (encode : α → List Bool) (xs : List α) : List Bool :=
  natBits xs.length ++ xs.flatMap encode

def readMany {α : Type} (read : List Bool → Option (α × List Bool)) :
    ℕ → List Bool → Option (List α × List Bool)
  | 0, bits => some ([], bits)
  | n + 1, bits => do
    let (a, rest) ← read bits
    let (xs, tail) ← readMany read n rest
    some (a :: xs, tail)

def readList {α : Type} (read : List Bool → Option (α × List Bool))
    (bits : List Bool) : Option (List α × List Bool) := do
  let (n, rest) ← readHeader bits
  readMany read n rest

theorem readMany_append {α : Type} (encode : α → List Bool)
    (read : List Bool → Option (α × List Bool))
    (h : ∀ a rest, read (encode a ++ rest) = some (a, rest))
    (xs : List α) (rest : List Bool) :
    readMany read xs.length (xs.flatMap encode ++ rest) = some (xs, rest) := by
  induction xs with
  | nil => rfl
  | cons a xs ih =>
    simp only [List.length_cons, List.flatMap_cons, List.append_assoc, readMany]
    rw [h]
    simp [ih]

theorem readList_append {α : Type} (encode : α → List Bool)
    (read : List Bool → Option (α × List Bool))
    (h : ∀ a rest, read (encode a ++ rest) = some (a, rest))
    (xs : List α) (rest : List Bool) :
    readList read (encodeList encode xs ++ rest) = some (xs, rest) := by
  simpa [readList, encodeList, List.append_assoc, readHeader_natBits] using
    readMany_append encode read h xs rest

def encodeLiteral (literal : Literal ℕ) : List Bool := literal.2 :: natBits literal.1

def readLiteral : List Bool → Option (Literal ℕ × List Bool)
  | [] => none
  | b :: bits => (readHeader bits).map (fun p => ((p.1, b), p.2))

theorem readLiteral_append (literal : Literal ℕ) (rest : List Bool) :
    readLiteral (encodeLiteral literal ++ rest) = some (literal, rest) := by
  simp [encodeLiteral, readLiteral, readHeader_natBits]

def encodeClause : Clause ℕ → List Bool := encodeList encodeLiteral
def readClause : List Bool → Option (Clause ℕ × List Bool) := readList readLiteral
def encode : Formula ℕ → List Bool := encodeList encodeClause

def decode (bits : List Bool) : Option (Formula ℕ) := do
  let (formula, rest) ← readList readClause bits
  if rest.isEmpty then some formula else none

theorem readClause_append (clause : Clause ℕ) (rest : List Bool) :
    readClause (encodeClause clause ++ rest) = some (clause, rest) :=
  readList_append encodeLiteral readLiteral readLiteral_append clause rest

theorem decode_encode (formula : Formula ℕ) : decode (encode formula) = some formula := by
  have h := readList_append encodeClause readClause readClause_append formula []
  simpa [decode, encode, List.append_nil, h] using congrArg
    (fun result : Option (Formula ℕ × List Bool) => result.bind fun p =>
      if p.2.isEmpty then some p.1 else none) h

theorem encode_injective : Function.Injective encode := by
  intro x y h
  exact Option.some.inj (by simpa only [decode_encode] using congrArg decode h)

def numberVariables {n : ℕ} (formula : Formula (Fin n)) : Formula ℕ :=
  formula.map (fun clause => clause.map (fun literal => (literal.1.val, literal.2)))

theorem numbered_holds_iff {n : ℕ} (formula : Formula (Fin n)) (assignment : ℕ → Bool) :
    Formula.Holds assignment (numberVariables formula) ↔
      Formula.Holds (fun v => assignment v.val) formula := by
  simp [numberVariables, Formula.Holds, Clause.Holds]

theorem numbered_satisfiable_iff {n : ℕ} (formula : Formula (Fin n)) :
    Formula.Satisfiable (numberVariables formula) ↔ Formula.Satisfiable formula := by
  constructor
  · rintro ⟨a, ha⟩
    exact ⟨fun v => a v.val, (numbered_holds_iff formula a).1 ha⟩
  · rintro ⟨a, ha⟩
    let b : ℕ → Bool := fun v => if h : v < n then a ⟨v, h⟩ else false
    refine ⟨b, (numbered_holds_iff formula b).2 ?_⟩
    simpa [b] using ha

theorem flatMap_length_le {α β : Type} (f : α → List β) (xs : List α) (bound : ℕ)
    (h : ∀ x ∈ xs, (f x).length ≤ bound) : (xs.flatMap f).length ≤ xs.length * bound := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    have hx := h x (by simp)
    have ht := ih (fun y hy => h y (by simp [hy]))
    simp only [List.flatMap_cons, List.length_append, List.length_cons, Nat.succ_mul]
    omega

theorem encodeClause_length_le (clause : Clause ℕ) (n : ℕ)
    (h : ∀ literal ∈ clause, literal.1 < n) :
    (encodeClause clause).length ≤ clause.length * (n + 2) + 1 := by
  have bound := flatMap_length_le encodeLiteral clause (n + 1) (fun literal hl => by
    have hv := h literal hl
    simp only [encodeLiteral, natBits, List.length_cons, List.length_append,
      List.length_replicate, List.length_nil]
    omega)
  simp only [encodeClause, encodeList, natBits, List.length_append, List.length_replicate,
    List.length_singleton]
  nlinarith

theorem encode_length_le (formula : Formula ℕ) (n k : ℕ)
    (hv : ∀ clause ∈ formula, ∀ literal ∈ clause, literal.1 < n)
    (hk : ∀ clause ∈ formula, clause.length ≤ k) :
    (encode formula).length ≤ formula.length * (k * (n + 2) + 2) + 1 := by
  have bound := flatMap_length_le encodeClause formula (k * (n + 2) + 1) (fun clause hc =>
    (encodeClause_length_le clause n (hv clause hc)).trans
      (Nat.add_le_add_right (Nat.mul_le_mul_right (n + 2) (hk clause hc)) 1))
  simp only [encode, encodeList, natBits, List.length_append, List.length_replicate,
    List.length_singleton]
  nlinarith

theorem compile_length_le {n m k : ℕ} (C : LocalCSP Bool (Fin n) (Fin m) (Fin k)) :
    (encode (numberVariables (compile C))).length ≤ m * 2 ^ k * (k * (n + 2) + 2) + 1 := by
  have hv : ∀ clause ∈ numberVariables (compile C), ∀ literal ∈ clause, literal.1 < n := by
    intro clause hc literal hl
    obtain ⟨c, _, rfl⟩ := List.mem_map.1 hc
    obtain ⟨l, _, rfl⟩ := List.mem_map.1 hl
    exact l.1.isLt
  have hk : ∀ clause ∈ numberVariables (compile C), clause.length ≤ k := by
    intro clause hc
    obtain ⟨c, hc0, rfl⟩ := List.mem_map.1 hc
    simp [clause_length C hc0]
  have h := encode_length_le (numberVariables (compile C)) n k hv hk
  have hm : (numberVariables (compile C)).length ≤ m * 2 ^ k := by
    simpa [numberVariables] using clauses_length_le C
  exact h.trans (Nat.add_le_add_right (Nat.mul_le_mul_right _ hm) 1)

example : encode [] = [false] := rfl
example : encode [[]] = [true, false, false] := rfl
example : decode [true, false, false] = some [[]] := rfl
example : decode [false, true] = none := rfl
example : decode (encode [[(0, true), (2, false)], []]) = some [[(0, true), (2, false)], []] :=
  decode_encode _

#check compile_length_le
assert_pure_kernel decode_encode
assert_pure_kernel encode_injective
assert_pure_kernel numbered_satisfiable_iff
assert_pure_kernel compile_length_le
end PhysProof.CookLevin.CNFSerialization
