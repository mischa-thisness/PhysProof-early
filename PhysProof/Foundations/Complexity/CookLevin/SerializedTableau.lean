import PhysProof.Foundations.Complexity.CookLevin.CNFSerialization

/-!
# Polynomial-size serialized CNF for an NP verifier

This joins the checked tableau, Boolean codec, indexed CNF expansion and lossless
serialization. Acceptance and satisfiability coincide and the number of output
bits has an explicit polynomial bound. No TM2 runtime for generating these bits
is asserted here, so this is not yet a polynomial-time Cook–Levin reduction.
-/
namespace PhysProof.CookLevin.SerializedTableau
open CNFExpansion
attribute [local instance] Turing.FinTM2.ΛFin

abbrev Alphabet (V : NPVerifier) :=
  Atom V.computation.tm.Γ V.computation.tm.Λ V.computation.tm.σ

noncomputable def codec (V : NPVerifier) : FiniteCodec (Alphabet V) := by
  letI : Finite (Alphabet V) := NPTableau.atom_finite V
  letI : Fintype (Alphabet V) := Fintype.ofFinite _
  letI : Nonempty (Alphabet V) := NPTableau.atom_nonempty V
  exact oneHotCodec (Alphabet V)

noncomputable def width (V : NPVerifier) : ℕ :=
  Fintype.card (TableauSlot V.computation.tm) * (codec V).width

def variableEquiv (H S w : ℕ) : TracePosition H S × Fin w ≃ Fin ((H + 1) * (S + 1) * w) :=
  (Equiv.prodCongr finProdFinEquiv (Equiv.refl _)).trans finProdFinEquiv

def unitEquiv : Unit ≃ Fin 1 where
  toFun _ := 0
  invFun _ := ()
  left_inv u := by cases u; rfl
  right_inv i := by exact (Fin.eq_zero i).symm

def eventEquiv (H S : ℕ) : TableauEvent H S ≃ Fin ((S + 1) + (H * (S + 1) + 1)) :=
  (Equiv.sumCongr (Equiv.refl _) ((Equiv.sumCongr finProdFinEquiv unitEquiv).trans
    finSumFinEquiv)).trans finSumFinEquiv

noncomputable def slotEquiv (V : NPVerifier) :
    TableauSlot V.computation.tm × Fin (codec V).width ≃ Fin (width V) :=
  (Equiv.prodCongr (Fintype.equivFin _) (Equiv.refl _)).trans finProdFinEquiv

noncomputable def variableCount (V : NPVerifier) (n : ℕ) : ℕ :=
  (NPTableau.horizon V n + 1) * (NPTableau.capacity V n + 1) * (codec V).width

noncomputable def events (V : NPVerifier) (n : ℕ) : ℕ :=
  (NPTableau.capacity V n + 1) +
    (NPTableau.horizon V n * (NPTableau.capacity V n + 1) + 1)

attribute [local implicit_reducible] variableCount events width

noncomputable def indexed (V : NPVerifier) (input : List Bool) :
    LocalCSP Bool (Fin (variableCount V input.length)) (Fin (events V input.length))
      (Fin (width V)) :=
  ((NPTableau.tests V input).booleanize (codec V)).reindex
    (variableEquiv _ _ _) (eventEquiv _ _) (slotEquiv V)

theorem indexed_satisfiable_iff (V : NPVerifier) (input : List Bool) :
    (indexed V input).Satisfiable ↔ V.Accepts input := by
  rw [indexed, LocalCSP.reindex_satisfiable_iff, LocalCSP.booleanize_satisfiable_iff,
    NPTableau.tests_satisfiable_iff]

noncomputable def formula (V : NPVerifier) (input : List Bool) : Formula ℕ :=
  CNFSerialization.numberVariables (compile (indexed V input))

noncomputable def bits (V : NPVerifier) (input : List Bool) : List Bool :=
  CNFSerialization.encode (formula V input)

theorem formula_satisfiable_iff (V : NPVerifier) (input : List Bool) :
    (formula V input).Satisfiable ↔ V.Accepts input := by
  rw [formula, CNFSerialization.numbered_satisfiable_iff, satisfiable_iff,
    indexed_satisfiable_iff]

theorem decode_bits (V : NPVerifier) (input : List Bool) :
    CNFSerialization.decode (bits V input) = some (formula V input) :=
  CNFSerialization.decode_encode _

noncomputable def inputPolynomial (V : NPVerifier) : Polynomial ℕ :=
  2 * Polynomial.X + V.witnessBound + 1

noncomputable def horizonPolynomial (V : NPVerifier) : Polynomial ℕ :=
  V.computation.time.comp (inputPolynomial V)

noncomputable def capacityPolynomial (V : NPVerifier) : Polynomial ℕ :=
  inputPolynomial V + horizonPolynomial V * Polynomial.C (programRadius V.computation.tm.m)

noncomputable def variablePolynomial (V : NPVerifier) : Polynomial ℕ :=
  (horizonPolynomial V + 1) * (capacityPolynomial V + 1) * Polynomial.C (codec V).width

noncomputable def eventPolynomial (V : NPVerifier) : Polynomial ℕ :=
  (capacityPolynomial V + 1) + (horizonPolynomial V * (capacityPolynomial V + 1) + 1)

noncomputable def sizePolynomial (V : NPVerifier) : Polynomial ℕ :=
  eventPolynomial V * Polynomial.C (2 ^ width V) *
    (Polynomial.C (width V) * (variablePolynomial V + 2) + 2) + 1

theorem inputPolynomial_eval (V : NPVerifier) (n : ℕ) :
    (inputPolynomial V).eval n = NPTableau.inputBound V n := by
  simp [inputPolynomial, NPTableau.inputBound, NPTableau.certBound]

theorem horizonPolynomial_eval (V : NPVerifier) (n : ℕ) :
    (horizonPolynomial V).eval n = NPTableau.horizon V n := by
  simp [horizonPolynomial, Polynomial.eval_comp, inputPolynomial_eval, NPTableau.horizon]

theorem capacityPolynomial_eval (V : NPVerifier) (n : ℕ) :
    (capacityPolynomial V).eval n = NPTableau.capacity V n := by
  simp [capacityPolynomial, inputPolynomial_eval, horizonPolynomial_eval, NPTableau.capacity]

theorem variablePolynomial_eval (V : NPVerifier) (n : ℕ) :
    (variablePolynomial V).eval n = variableCount V n := by
  simp [variablePolynomial, horizonPolynomial_eval, capacityPolynomial_eval, variableCount]

theorem eventPolynomial_eval (V : NPVerifier) (n : ℕ) :
    (eventPolynomial V).eval n = events V n := by
  simp [eventPolynomial, horizonPolynomial_eval, capacityPolynomial_eval, events]

/-- A polynomial bound on output bits. This proves size, not generation time. -/
theorem bits_length_le (V : NPVerifier) (input : List Bool) :
    (bits V input).length ≤ (sizePolynomial V).eval input.length := by
  simpa [bits, formula, sizePolynomial, eventPolynomial_eval, variablePolynomial_eval] using
    CNFSerialization.compile_length_le (indexed V input)

/-- The literal bit string decodes to a satisfiable formula exactly on accepted
inputs; the decoded formula is exhibited, not assumed. Runtime remains open. -/
theorem accepted_iff_decodes_satisfiable (V : NPVerifier) (input : List Bool) :
    V.Accepts input ↔ ∃ f, CNFSerialization.decode (bits V input) = some f ∧ f.Satisfiable := by
  rw [decode_bits]
  simp only [Option.some.injEq]
  constructor
  · intro h
    exact ⟨formula V input, rfl, (formula_satisfiable_iff V input).2 h⟩
  · rintro ⟨f, he, hf⟩
    rw [← he] at hf
    exact (formula_satisfiable_iff V input).1 hf

#check bits_length_le
#check accepted_iff_decodes_satisfiable
assert_pure_kernel formula_satisfiable_iff
assert_pure_kernel decode_bits
assert_pure_kernel bits_length_le
assert_pure_kernel accepted_iff_decodes_satisfiable
end PhysProof.CookLevin.SerializedTableau
