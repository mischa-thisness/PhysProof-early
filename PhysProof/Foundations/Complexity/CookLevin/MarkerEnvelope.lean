import PhysProof.Foundations.Complexity.CookLevin.CertificatePadding

/-!
# A right-readable certificate envelope

Each payload bit b is escaped as 0b. The marker 11 immediately before this
escaped payload can therefore be recognized from the right, even when the
question itself contains 11. The parser below rejects malformed escapes.
These are data-level correctness and length theorems. Polynomial-time machine
execution of the parser and the assembled reverse NP verifier remain separate.
-/
namespace PhysProof.CookLevin.MarkerEnvelope

def escape (bits : List Bool) : List Bool := bits.flatMap (fun b => [false,b])

@[simp] theorem escape_append (x y : List Bool) :
    escape (x ++ y) = escape x ++ escape y := by simp [escape]

@[simp] theorem escape_length (bits : List Bool) : (escape bits).length = 2 * bits.length := by
  induction bits with
  | nil => rfl
  | cons b bits ih => simp [escape, List.flatMap_cons] at *; omega

def pack (question envelope : List Bool) : List Bool :=
  question ++ [true,true] ++ escape envelope

/-- Read reversed input in two-bit units: b0 is payload, 11 is the boundary.
The remaining reversed prefix is the question; anything else is malformed. -/
def readReverse : List Bool → Option (List Bool × List Bool)
  | true :: true :: rest => some (rest.reverse, [])
  | b :: false :: rest => (readReverse rest).map (fun p => (p.1, p.2 ++ [b]))
  | _ => none

def unpack (bits : List Bool) : Option (List Bool × List Bool) := readReverse bits.reverse

theorem readReverse_sound (bits question envelope : List Bool)
    (h : readReverse bits = some (question, envelope)) :
    bits.reverse = pack question envelope := by
  induction bits using List.twoStepInduction generalizing question envelope with
  | nil => simp [readReverse] at h
  | singleton b => cases b <;> simp [readReverse] at h
  | cons_cons a b bits ih _ =>
    cases b with
    | true =>
      cases a with
      | false => simp [readReverse] at h
      | true =>
        simp only [readReverse, Option.some.injEq, Prod.mk.injEq] at h
        rcases h with ⟨rfl,rfl⟩
        simp [pack, escape, List.reverse_cons, List.append_assoc]
    | false =>
      cases he : readReverse bits with
      | none => cases a <;> simp [readReverse, he] at h
      | some p =>
        rcases p with ⟨x,e⟩
        have hh : x = question ∧ e ++ [a] = envelope := by
          cases a <;> simpa [readReverse, he] using h
        rcases hh with ⟨rfl,rfl⟩
        simpa [pack, escape_append, escape, List.reverse_cons, List.append_assoc] using
          congrArg (· ++ [false,a]) (ih x e he)

theorem unpack_sound (bits question envelope : List Bool)
    (h : unpack bits = some (question, envelope)) : bits = pack question envelope := by
  simpa [List.reverse_reverse] using readReverse_sound bits.reverse question envelope h

theorem unpack_pack (question envelope : List Bool) :
    unpack (pack question envelope) = some (question, envelope) := by
  induction envelope using List.reverseRecOn with
  | nil => simp [unpack, pack, escape, readReverse, List.reverse_append]
  | append_singleton envelope b ih =>
    have h : (pack question (envelope ++ [b])).reverse =
        b :: false :: (pack question envelope).reverse := by
      simp [pack, escape, List.reverse_append, List.append_assoc]
    unfold unpack at *
    rw [h]
    cases b <;> simp [readReverse, ih]

noncomputable def witnessPolynomial (p : Polynomial ℕ) : Polynomial ℕ := 4 * p + 4

def witness (bound : ℕ) (certificate : List Bool) : List Bool :=
  [true,true] ++ escape (CertificatePadding.pad bound certificate)

theorem witness_length (p : Polynomial ℕ) (x w : List Bool)
    (hw : w.length ≤ p.eval x.length) :
    (witness (p.eval x.length) w).length = (witnessPolynomial p).eval x.length := by
  simp [witness, witnessPolynomial, CertificatePadding.pad_length _ _ hw]
  omega

/-- The polynomial total-length invariant rules out a wrong question split,
including in adversarial raw certificates of the required exact length. -/
theorem recovered_question (p : Polynomial ℕ) (x w y envelope : List Bool)
    (hw : w.length = (witnessPolynomial p).eval x.length)
    (hs : unpack (x ++ w) = some (y, envelope))
    (he : envelope.length = 2 * p.eval y.length + 1) : x = y := by
  have hl : ([true,true] ++ escape envelope).length =
      (witnessPolynomial p).eval y.length := by
    simp [witnessPolynomial, he]
    omega
  exact (exactConcatenation_injective (witnessPolynomial p) hw hl
    (by simpa [pack, List.append_assoc] using unpack_sound (x ++ w) y envelope hs)).1

example : unpack (pack [true,true,true] [false,true,false]) =
    some ([true,true,true],[false,true,false]) := unpack_pack _ _
example : unpack [false,true] = none := rfl
example : unpack [true] = none := rfl
example : unpack [true,true] = some ([],[]) := rfl

#check recovered_question
assert_pure_kernel unpack_sound
assert_pure_kernel unpack_pack
assert_pure_kernel witness_length
assert_pure_kernel recovered_question
end PhysProof.CookLevin.MarkerEnvelope
