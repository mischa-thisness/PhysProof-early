import PhysProof.Foundations.Complexity.CookLevin.Encoding

/-!
# Bounded certificates inside fixed-length envelopes

These are data-level normalization theorems. A certificate of length at most B
is framed and padded to length 2B+1, and decoding any valid frame of that length
returns a certificate of length at most B. This proves the encoding's semantic
equivalence, not polynomial-time computation of a whole NP verifier.
-/
namespace PhysProof.CookLevin.CertificatePadding

theorem readHeader_sound (bits : List Bool) (n : ℕ) (rest : List Bool)
    (h : readHeader bits = some (n, rest)) : bits = natBits n ++ rest := by
  induction bits generalizing n with
  | nil => simp [readHeader] at h
  | cons b bits ih =>
    cases b with
    | false =>
      simp only [readHeader, Option.some.injEq, Prod.mk.injEq] at h
      rcases h with ⟨rfl, rfl⟩
      rfl
    | true =>
      cases he : readHeader bits with
      | none => simp [readHeader, he] at h
      | some p =>
        rcases p with ⟨m, tail⟩
        simp only [readHeader, he, Option.map_some, Option.some.injEq, Prod.mk.injEq] at h
        rcases h with ⟨rfl, rfl⟩
        simpa [natBits, List.replicate_succ, List.append_assoc] using
          congrArg (true :: ·) (ih m he)

theorem unpairBits_sound (bits x y : List Bool)
    (h : unpairBits bits = some (x, y)) : bits = pairBits (x, y) := by
  cases he : readHeader bits with
  | none => simp [unpairBits, he] at h
  | some p =>
    rcases p with ⟨n, rest⟩
    by_cases hn : n ≤ rest.length
    · simp [unpairBits, he, hn] at h
      rcases h with ⟨rfl, rfl⟩
      rw [readHeader_sound bits n rest he]
      simp [pairBits, List.length_take, Nat.min_eq_left hn, List.append_assoc]
    · simp [unpairBits, he, hn] at h

/-- The payload is framed; the unused capacity is twice the remaining bound. -/
def pad (bound : ℕ) (certificate : List Bool) : List Bool :=
  pairBits (certificate, List.replicate (2 * (bound - certificate.length)) false)

def decode (bits : List Bool) : Option (List Bool) := (unpairBits bits).map Prod.fst

theorem pad_length (bound : ℕ) (certificate : List Bool)
    (h : certificate.length ≤ bound) : (pad bound certificate).length = 2 * bound + 1 := by
  simp only [pad, pairBits, natBits, List.length_append, List.length_replicate,
    List.length_singleton]
  omega

/-- Decoding recovers the certificate, including every false data bit. -/
theorem decode_pad (bound : ℕ) (certificate : List Bool) :
    decode (pad bound certificate) = some certificate := by
  simp [decode, pad, unpairBits_pairBits]

theorem pad_injective (bound : ℕ) : Function.Injective (pad bound) := by
  intro x y h
  exact Option.some.inj (by simpa only [decode_pad] using congrArg decode h)

/-- A fixed-size well-formed frame cannot hide an overlong certificate. -/
theorem decoded_length_le (bound : ℕ) (bits certificate : List Bool)
    (hl : bits.length = 2 * bound + 1) (hd : decode bits = some certificate) :
    certificate.length ≤ bound := by
  cases he : unpairBits bits with
  | none => simp [decode, he] at hd
  | some p =>
    rcases p with ⟨x, y⟩
    simp only [decode, he, Option.map_some, Option.some.injEq] at hd
    subst certificate
    rw [unpairBits_sound bits x y he] at hl
    simp only [pairBits, natBits, List.length_append, List.length_replicate,
      List.length_singleton] at hl
    omega

/-- Semantic conversion between bounded witnesses and exact-length envelopes.
The predicate is arbitrary; this theorem does not assert it is computable. -/
theorem bounded_iff_exact_envelope (bound : ℕ) (accepts : List Bool → Prop) :
    (∃ certificate, certificate.length ≤ bound ∧ accepts certificate) ↔
      ∃ bits, bits.length = 2 * bound + 1 ∧
        ∃ certificate, decode bits = some certificate ∧ accepts certificate := by
  constructor
  · rintro ⟨certificate, hc, ha⟩
    exact ⟨pad bound certificate, pad_length bound certificate hc,
      certificate, decode_pad bound certificate, ha⟩
  · rintro ⟨bits, hl, certificate, hd, ha⟩
    exact ⟨certificate, decoded_length_le bound bits certificate hl hd, ha⟩

example : pad 3 [false, true] = [true, true, false, false, true, false, false] := rfl
example : decode (pad 3 [false, true]) = some [false, true] := decode_pad _ _
example : decode [true, true, false, true] = none := rfl
example : (pad 0 []).length = 1 := rfl

#check bounded_iff_exact_envelope
assert_pure_kernel pad_injective
assert_pure_kernel decoded_length_le
assert_pure_kernel bounded_iff_exact_envelope
end PhysProof.CookLevin.CertificatePadding
