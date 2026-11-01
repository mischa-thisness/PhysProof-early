import PhysProof.Foundations.Pregeometry.FourQutritPerfectTensor

/-!
# One share reveals nothing; two recover the quantum secret

The proved four-qutrit perfect tensor becomes an encoder after its one-to-three
flattening is scaled by sqrt3. Over ZMod 3 the resulting map sends |a⟩ to
`(1 / sqrt3) ∑ b, |b, a+b, a+2b⟩`. Each share is uniformly mixed for every input,
yet any two shares recover the entire logical density matrix and its entanglement
with an arbitrary finite reference. The information lives in the correlations.

Three explicit reversible decoders establish recovery without a correctability
premise. Complementary partial traces establish secrecy, and two distinct inputs
rule out every universal decoder from one share. A recovered Bell coherence of
1/3 distinguishes preserved joint information from independent uniform noise.

This is a concrete building block for tensor-network reconstruction. It makes no
claim about an arbitrary network or the original opaque HaPPY specification.
-/

noncomputable section
open BigOperators ComplexConjugate Braket
namespace PhysProof.ThreeQutritErasureCode
open FourQutritPerfectTensor

abbrev Triple := Qutrit × Pair

def coordinates : Triple ≃ Triple where
  toFun x := (x.2.1, (x.1 + x.2.1, x.1 + 2 * x.2.1 + x.2.2))
  invFun x := (x.2.1 - x.1, (x.1, x.2.2 - x.2.1 - x.1))
  left_inv := by intro x; ext <;> ring
  right_inv := by intro x; ext <;> ring

/-- Uniform auxiliary b and a fixed zero constraint coordinate. -/
def ancilla : Ket Pair where
  vec x := if x.2 = 0 then (Real.sqrt 3 : ℂ)⁻¹ else 0
  normalized' := by norm_num [Fintype.sum_prod_type, apply_ite]

@[simp]
theorem ancilla_apply (x : Pair) :
    ancilla x = if x.2 = 0 then (Real.sqrt 3 : ℂ)⁻¹ else 0 := rfl

theorem scale_sq : (Real.sqrt 3 : ℂ)⁻¹ * conj (Real.sqrt 3 : ℂ)⁻¹ = 1 / 3 := by
  have hs : (Real.sqrt 3 : ℂ) ^ 2 = 3 := by
    exact_mod_cast Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 3)
  simp only [map_inv₀, Complex.conj_ofReal]
  rw [← mul_inv, ← pow_two, hs]
  norm_num

/-- Encoding by a pure ancillary pair and an explicit reversible coordinate map. -/
def encode (ρ : MState Qutrit) : MState Triple :=
  (ρ.prod (MState.pure ancilla)).relabel coordinates.symm

theorem encode_matrix (ρ : MState Qutrit) (x y : Triple) :
    (encode ρ).m x y =
      if x.2.2 - x.2.1 - x.1 = 0 ∧ y.2.2 - y.2.1 - y.1 = 0
      then ρ.m (x.2.1 - x.1) (y.2.1 - y.1) / 3 else 0 := by
  change ρ.m _ _ * (ancilla _ * conj (ancilla _)) = _
  simp only [coordinates, ancilla_apply]
  have hs : (Real.sqrt 3 : ℂ)⁻¹ * (Real.sqrt 3 : ℂ)⁻¹ = 1 / 3 := by
    simpa only [map_inv₀, Complex.conj_ofReal] using scale_sq
  split_ifs <;> simp_all [div_eq_mul_inv]

/-- The actual tensor flattening, including its necessary sqrt3 scale. -/
def encoder : Matrix Triple Qutrit ℂ := fun x a =>
  (Real.sqrt 3 : ℂ) * permutationKet abCD ((a, x.1), x.2)

theorem encoder_formula (x : Triple) (a : Qutrit) :
    encoder x a = if x.2.1 = a + x.1 ∧ x.2.2 = a + 2 * x.1
      then (Real.sqrt 3 : ℂ)⁻¹ else 0 := by
  have hs : (Real.sqrt 3 : ℂ) ^ 2 = 3 := by
    exact_mod_cast Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 3)
  have hn : (Real.sqrt 3 : ℂ) ≠ 0 := by exact_mod_cast Real.sqrt_ne_zero'.mpr (by norm_num)
  rcases x with ⟨b, c, e⟩
  simp only [encoder, state_amplitude]
  split_ifs
  · apply eq_inv_of_mul_eq_one_left
    calc
      _ = (Real.sqrt 3 : ℂ) ^ 2 / 3 := by ring
      _ = _ := by rw [hs]; norm_num
  · simp

/-- Each erased location has its own actual surviving-pair/erased-site partition. -/
def split (k : Fin 3) : (Pair × Qutrit) ≃ Triple := Equiv.ofBijective
  (fun x => ![(x.2, x.1), (x.1.1, (x.2, x.1.2)), (x.1.1, (x.1.2, x.2))] k)
  (by fin_cases k <;> decide)

/-- Reversible decoder coordinates: logical qutrit and the erased site's value. -/
def decoder (k : Fin 3) : Pair ≃ Pair := Equiv.ofBijective
  (fun x => ![(x.1 + x.2, x.1 + 2 * x.2),
    (x.2 - x.1, 2 * x.2 - x.1),
    (2 * (x.2 - x.1), 2 * x.2 - x.1)] k)
  (by fin_cases k <;> decide)

/-- Trace out the specified output qutrit, then apply the reversible pair decoder. -/
def decoded (k : Fin 3) (ρ : MState Qutrit) : MState Pair :=
  ((encode ρ).relabel (split k)).traceRight.relabel (decoder k)

theorem decoder_constraint (k : Fin 3) (i : Pair) (s : Qutrit) :
    (split k (decoder k i, s)).2.2 - (split k (decoder k i, s)).2.1 -
      (split k (decoder k i, s)).1 = 0 ↔ s = i.2 := by
  rcases i with ⟨a, t⟩
  fin_cases k
  · change a + 2 * t - (a + t) - s = 0 ↔ s = t
    rw [show a + 2 * t - (a + t) - s = t - s by ring, sub_eq_zero, eq_comm]
  · change 2 * t - a - s - (t - a) = 0 ↔ s = t
    rw [show 2 * t - a - s - (t - a) = t - s by ring, sub_eq_zero, eq_comm]
  · change s - (2 * t - a) - 2 * (t - a) = 0 ↔ s = t
    have h3 : (3 : Qutrit) = 0 := by decide
    rw [show s - (2 * t - a) - 2 * (t - a) = s - t + 3 * (a - t) by ring,
      h3, zero_mul, add_zero, sub_eq_zero]

theorem decoder_logical (k : Fin 3) (i : Pair) :
    (split k (decoder k i, i.2)).2.1 - (split k (decoder k i, i.2)).1 = i.1 := by
  fin_cases k <;> dsimp [split, decoder] <;> ring

theorem decoded_matrix (k : Fin 3) (ρ : MState Qutrit) (i j : Pair) :
    (decoded k ρ).m i j = if i.2 = j.2 then ρ.m i.1 j.1 / 3 else 0 := by
  change (∑ s : Qutrit, (encode ρ).m (split k (decoder k i, s))
    (split k (decoder k j, s))) = _
  simp only [encode_matrix, decoder_constraint, ite_and, Finset.sum_ite_eq',
    Finset.mem_univ, ↓reduceIte, decoder_logical]
  by_cases h : i.2 = j.2
  · simp only [h, ↓reduceIte, decoder_logical]
  · simp [h]

/-- The full decoded density matrix preserves all logical coherences. -/
theorem decoded_eq_prod (k : Fin 3) (ρ : MState Qutrit) :
    decoded k ρ = ρ.prod (MState.uniform : MState Qutrit) := by
  apply MState.ext_m
  ext i j
  rw [decoded_matrix]
  change _ = ρ.m i.1 j.1 * (MState.uniform : MState Qutrit).m i.2 j.2
  rw [uniform_matrix]
  by_cases h : i.2 = j.2 <;> simp [h, div_eq_mul_inv]

/-- A recovery operation on the surviving pair, independent of the encoded state. -/
def recover (k : Fin 3) (σ : MState Pair) : MState Qutrit :=
  (σ.relabel (decoder k)).traceRight

theorem recover_erasure (k : Fin 3) (ρ : MState Qutrit) :
    recover k ((encode ρ).relabel (split k)).traceRight = ρ := by
  change (decoded k ρ).traceRight = ρ
  rw [decoded_eq_prod, MState.traceRight_prod_eq]

theorem encoder_logical (x : Triple) (a : Qutrit) :
    encoder x a = if x.2.1 - x.1 = a ∧ x.2.2 - x.2.1 - x.1 = 0
      then (Real.sqrt 3 : ℂ)⁻¹ else 0 := by
  rw [encoder_formula]
  congr 1
  apply propext
  constructor
  · rintro ⟨h1, h2⟩
    rw [h1, h2]
    constructor <;> ring
  · rintro ⟨h1, h2⟩
    have h3 : x.2.1 = a + x.1 := (sub_eq_iff_eq_add).1 h1
    refine ⟨h3, ?_⟩
    rw [h3] at h2
    linear_combination h2

/-- The mixed-state encoding is the actual conjugation by the tensor flattening. -/
theorem encode_eq_matrix (ρ : MState Qutrit) :
    (encode ρ).m = encoder * ρ.m * encoder.conjTranspose := by
  ext x y
  rw [encode_matrix]
  simp only [Matrix.mul_apply, Matrix.conjTranspose_apply, encoder_logical,
    ite_and, ite_mul, zero_mul, Finset.sum_ite_eq, Finset.mem_univ,
    ↓reduceIte]
  by_cases hx : x.2.2 - x.2.1 - x.1 = 0
  · by_cases hy : y.2.2 - y.2.1 - y.1 = 0
    · simp only [hx, hy, ↓reduceIte]
      rw [Finset.sum_eq_single (y.2.1 - y.1)]
      · simp only [↓reduceIte]
        have hs : (Real.sqrt 3 : ℂ)⁻¹ * star (Real.sqrt 3 : ℂ)⁻¹ = 1 / 3 := scale_sq
        calc
          _ = (1 / 3 : ℂ) * ρ.m (x.2.1 - x.1) (y.2.1 - y.1) := by ring
          _ = _ := by rw [← hs]; ring
      · intro b _ hb
        simp [Ne.symm hb]
      · simp
    · simp [hy]
  · simp [hx]

/-- The actual one-to-three tensor flattening is an isometry. -/
theorem encoder_isometry : encoder.conjTranspose * encoder = 1 := by
  ext a b
  have hs : (Real.sqrt 3 : ℂ)⁻¹ * (Real.sqrt 3 : ℂ)⁻¹ = 1 / 3 := by
    simpa only [map_inv₀, Complex.conj_ofReal] using scale_sq
  by_cases h : a = b
  · subst b
    simp [Matrix.mul_apply, Matrix.conjTranspose_apply, encoder_formula,
      Fintype.sum_prod_type, ite_and, apply_ite, ite_mul, hs]
  · simp [Matrix.mul_apply, Matrix.conjTranspose_apply, encoder_formula,
      Fintype.sum_prod_type, ite_and, apply_ite, ite_mul, h, Ne.symm h]

/-- Before either trace, the decoder separates the logical indices from the constraint. -/
theorem encode_decoded_entry (k : Fin 3) (ρ : MState Qutrit)
    (i j : Pair) (s t : Qutrit) :
    (encode ρ).m (split k (decoder k i, s)) (split k (decoder k j, t)) =
      if s = i.2 ∧ t = j.2 then ρ.m i.1 j.1 / 3 else 0 := by
  simp only [encode_matrix, decoder_constraint]
  split_ifs with h
  · rcases h with ⟨rfl, rfl⟩
    rw [decoder_logical, decoder_logical]
  · rfl

/-- Every individual physical share is identical for every logical input. -/
theorem single_share_uniform (k : Fin 3) (ρ : MState Qutrit) :
    ((encode ρ).relabel (split k)).traceLeft = MState.uniform := by
  apply MState.ext_m
  ext i j
  rw [uniform_matrix]
  change (∑ p : Pair, (encode ρ).m (split k (p, i)) (split k (p, j))) = _
  rw [← (decoder k).sum_comp]
  simp only [encode_decoded_entry, Fintype.sum_prod_type, ite_and,
    Finset.sum_ite_eq, Finset.mem_univ, ↓reduceIte]
  by_cases h : i = j
  · simp only [h, ↓reduceIte, ← Finset.sum_div]
    have ht : ∑ a : Qutrit, ρ.m a a = 1 := ρ.tr'
    norm_num [ht]
  · simp [h, Ne.symm h]

/-- After two erasures no function, even without physical restrictions, recovers all inputs. -/
theorem no_single_share_decoder (k : Fin 3) :
    ¬ ∃ D : MState Qutrit → MState Qutrit,
      ∀ ρ, D ((encode ρ).relabel (split k)).traceLeft = ρ := by
  rintro ⟨D, hD⟩
  have h0 := hD (MState.pure (Ket.basis (0 : Qutrit)))
  have h1 := hD (MState.pure (Ket.basis (1 : Qutrit)))
  rw [single_share_uniform] at h0 h1
  have he := congrArg (fun σ : MState Qutrit => σ.m 0 0) (h0.symm.trans h1)
  norm_num [MState.pure_apply, Ket.basis, Ket.apply] at he

section Reference
variable {R : Type*} [Fintype R] [DecidableEq R]

/-- The same encoder acts on the logical qutrit while retaining an arbitrary finite reference. -/
def encodeReference (ρ : MState (R × Qutrit)) : MState (R × Triple) :=
  (ρ.prod (MState.pure ancilla)).relabel
    (((Equiv.refl R).prodCongr coordinates.symm).trans (Equiv.prodAssoc R Qutrit Pair).symm)

theorem encodeReference_matrix (ρ : MState (R × Qutrit)) (x y : R × Triple) :
    (encodeReference ρ).m x y =
      if x.2.2.2 - x.2.2.1 - x.2.1 = 0 ∧ y.2.2.2 - y.2.2.1 - y.2.1 = 0
      then ρ.m (x.1, x.2.2.1 - x.2.1) (y.1, y.2.2.1 - y.2.1) / 3 else 0 := by
  change ρ.m _ _ * (ancilla _ * conj (ancilla _)) = _
  simp only [coordinates, ancilla_apply]
  have hs : (Real.sqrt 3 : ℂ)⁻¹ * (Real.sqrt 3 : ℂ)⁻¹ = 1 / 3 := by
    simpa only [map_inv₀, Complex.conj_ofReal] using scale_sq
  split_ifs <;> simp_all [div_eq_mul_inv]

/-- The erasure partition acts only on the three encoded output sites. -/
def referenceSplit (k : Fin 3) : ((R × Pair) × Qutrit) ≃ (R × Triple) :=
  (Equiv.prodAssoc R Pair Qutrit).trans ((Equiv.refl R).prodCongr (split k))

/-- Apply the same physical pair decoder, keeping reference and logical output together. -/
def referenceDecoder (k : Fin 3) : ((R × Qutrit) × Qutrit) ≃ (R × Pair) :=
  (Equiv.prodAssoc R Qutrit Qutrit).trans ((Equiv.refl R).prodCongr (decoder k))

def decodedReference (k : Fin 3) (ρ : MState (R × Qutrit)) :
    MState ((R × Qutrit) × Qutrit) :=
  ((encodeReference ρ).relabel (referenceSplit k)).traceRight.relabel (referenceDecoder k)

theorem decodedReference_matrix (k : Fin 3) (ρ : MState (R × Qutrit))
    (i j : (R × Qutrit) × Qutrit) :
    (decodedReference k ρ).m i j = if i.2 = j.2 then ρ.m i.1 j.1 / 3 else 0 := by
  change (∑ s : Qutrit, (encodeReference ρ).m
    (i.1.1, split k (decoder k (i.1.2, i.2), s))
    (j.1.1, split k (decoder k (j.1.2, j.2), s))) = _
  simp only [encodeReference_matrix, decoder_constraint, ite_and,
    Finset.sum_ite_eq', Finset.mem_univ, ↓reduceIte, decoder_logical]
  by_cases h : i.2 = j.2
  · simp only [h, ↓reduceIte, decoder_logical]
  · simp [h]

/-- Exact recovery preserves arbitrary entanglement with the retained reference. -/
theorem decodedReference_eq_prod (k : Fin 3) (ρ : MState (R × Qutrit)) :
    decodedReference k ρ = ρ.prod (MState.uniform : MState Qutrit) := by
  apply MState.ext_m
  ext i j
  rw [decodedReference_matrix]
  change _ = ρ.m i.1 j.1 * (MState.uniform : MState Qutrit).m i.2 j.2
  rw [uniform_matrix]
  by_cases h : i.2 = j.2 <;> simp [h, div_eq_mul_inv]

theorem recoverReference_erasure (k : Fin 3) (ρ : MState (R × Qutrit)) :
    (decodedReference k ρ).traceRight = ρ := by
  rw [decodedReference_eq_prod, MState.traceRight_prod_eq]
end Reference

/-- A visible joint coherence survives every erasure and recovery. The reference
and logical marginals alone would not distinguish this state from independent noise. -/
theorem recovered_bell_coherence (k : Fin 3) :
    ((decodedReference k (MState.pure (Ket.MES Qutrit))).traceRight).m
      (0, 0) (1, 1) = 1 / 3 := by
  rw [recoverReference_erasure, MState.pure_apply]
  norm_num [Ket.MES, Ket.apply, div_eq_mul_inv]
  simpa only [map_inv₀, Complex.conj_ofReal] using scale_sq

theorem independent_noise_no_coherence :
    ((MState.uniform : MState Qutrit).prod (MState.uniform : MState Qutrit)).m
      (0, 0) (1, 1) = 0 := by
  change (MState.uniform : MState Qutrit).m 0 1 *
    (MState.uniform : MState Qutrit).m 0 1 = 0
  norm_num [uniform_matrix]

example : recover 0 ((encode (MState.pure (Ket.basis (0 : Qutrit)))).relabel
    (split 0)).traceRight = MState.pure (Ket.basis (0 : Qutrit)) := recover_erasure _ _

example : ((decodedReference 2 (MState.pure (Ket.MES Qutrit))).traceRight).m
    (0, 0) (1, 1) = 1 / 3 := recovered_bell_coherence 2

#check encode
#check decoded
#check recoverReference_erasure
#check no_single_share_decoder
assert_pure_kernel coordinates
assert_pure_kernel Triple
assert_pure_kernel ancilla
assert_pure_kernel ancilla_apply
assert_pure_kernel scale_sq
assert_pure_kernel encode
assert_pure_kernel encode_matrix
assert_pure_kernel encoder
assert_pure_kernel encoder_formula
assert_pure_kernel split
assert_pure_kernel decoder
assert_pure_kernel decoded
assert_pure_kernel decoded_matrix
assert_pure_kernel decoder_constraint
assert_pure_kernel decoder_logical
assert_pure_kernel decoded_eq_prod
assert_pure_kernel recover
assert_pure_kernel recover_erasure
assert_pure_kernel encoder_logical
assert_pure_kernel encode_eq_matrix
assert_pure_kernel encoder_isometry
assert_pure_kernel encode_decoded_entry
assert_pure_kernel single_share_uniform
assert_pure_kernel no_single_share_decoder
assert_pure_kernel encodeReference
assert_pure_kernel encodeReference_matrix
assert_pure_kernel referenceSplit
assert_pure_kernel referenceDecoder
assert_pure_kernel decodedReference
assert_pure_kernel decodedReference_matrix
assert_pure_kernel decodedReference_eq_prod
assert_pure_kernel recoverReference_erasure
assert_pure_kernel recovered_bell_coherence
assert_pure_kernel independent_noise_no_coherence
#print axioms encoder_isometry
#print axioms single_share_uniform
#print axioms no_single_share_decoder
#print axioms recovered_bell_coherence
#print axioms independent_noise_no_coherence
#print axioms recoverReference_erasure
#print axioms recover_erasure
#print axioms encode_eq_matrix
#print axioms decoded_matrix
#print axioms encoder_formula
end PhysProof.ThreeQutritErasureCode
