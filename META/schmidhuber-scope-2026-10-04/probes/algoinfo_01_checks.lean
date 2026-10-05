import PhysProof.Foundations.Probability.MartinLofRandomness
import PhysProof.Foundations.AlgorithmicInfo.AlgorithmicProbability

/-! Scoping checks for the algoinfo map (Schmidhuber scope 2026-10-04).
Scratch only; not part of the build. -/

set_option autoImplicit false

namespace PhysProof.SchmidhuberScope

open PhysProof

/-- A1. Any code word upper-bounds K (index units). -/
theorem K_le_of_eval (U : UniversalInterpreter) (p : ℕ) (x : List UInt8)
    (h : U.eval p = some x) : kolmogorovComplexity U x ≤ p := by
  unfold kolmogorovComplexity
  have hex : ∃ q, U.eval q = some x := ⟨p, h⟩
  rw [dif_pos hex]
  exact Nat.find_le h

/-- A2. "A compressor's code upper-bounds K up to the simulation constant":
the decoder is an interpreter `V`; `p` is the compressed code of `x`. -/
theorem K_le_compressor (U V : UniversalInterpreter) (c p : ℕ) (x : List UInt8)
    (hsim : CanSimulate U V c) (h : V.eval p = some x) :
    kolmogorovComplexity U x ≤ p + c := by
  have h1 := kolmogorov_simulate_le U V c hsim x ⟨p, h⟩
  have h2 := K_le_of_eval V p x h
  omega

/-- A3. CanSimulate is reflexive and transitive (constants add). -/
theorem canSimulate_refl (U : UniversalInterpreter) : CanSimulate U U 0 :=
  fun p _ h => ⟨p, h, by omega⟩

theorem canSimulate_trans (U V W : UniversalInterpreter) (c d : ℕ)
    (h1 : CanSimulate U V c) (h2 : CanSimulate V W d) : CanSimulate U W (c + d) := by
  intro p x hp
  obtain ⟨q, hq, hql⟩ := h2 p x hp
  obtain ⟨r, hr, hrl⟩ := h1 q x hq
  exact ⟨r, hr, by omega⟩

/-- A4. Prefixes of different lengths are different strings. -/
theorem seqPrefix_inj_len (s : InfSequence) (m n : ℕ)
    (h : seqPrefix s m = seqPrefix s n) : m = n := by
  have := congrArg List.length h
  simpa [seqPrefix_length] using this

/-- A5. DEGENERACY: for a universal interpreter EVERY sequence is
`EffectiveMLRandom` — the predicate carries no information there. -/
theorem effectiveMLRandom_of_universal (U : UniversalInterpreter)
    (hU : U.IsUniversal) (s : InfSequence) : EffectiveMLRandom U s := by
  intro T
  by_contra hfail
  unfold passes_test at hfail
  push_neg at hfail
  have hK := effective_test_failure_gives_K_bound U T s hfail
  -- m ↦ K_bits U (seqPrefix s m) is injective and bounded: impossible.
  have hmaps : ∀ m ∈ Finset.range (T.codeBound + 2),
      K_bits U (seqPrefix s m) ∈ Finset.range (T.codeBound + 1) := by
    intro m _
    exact Finset.mem_range.mpr (Nat.lt_succ_of_le (hK m))
  obtain ⟨a, _, b, _, hne, hab⟩ :=
    Finset.exists_ne_map_eq_of_card_lt_of_maps_to
      (by simp : (Finset.range (T.codeBound + 1)).card
          < (Finset.range (T.codeBound + 2)).card) hmaps
  exact hne (seqPrefix_inj_len s a b (K_bits_injective_of_universal U hU _ _ hab))

/-- The interpreter that never halts. -/
def nullInterp : UniversalInterpreter where
  eval := fun _ => none

theorem K_bits_null (w : List Bool) : K_bits nullInterp w = 0 := by
  unfold K_bits kolmogorovComplexity
  rw [dif_neg]
  rintro ⟨p, hp⟩
  simp [nullInterp] at hp

/-- A6. ... and for the never-halting interpreter NO sequence is. -/
theorem not_effectiveMLRandom_null (s : InfSequence) :
    ¬ EffectiveMLRandom nullInterp s := by
  intro h
  let T : EffectiveMLTest nullInterp :=
    { toMLTest := singletonTest s
      codeBound := 0
      codeBound_spec := fun _ w _ => by rw [K_bits_null] }
  obtain ⟨m, hm⟩ := h T
  exact hm rfl

/-- A7. ... and no sequence is incompressible for it either. -/
theorem not_isIncompressible_null (s : InfSequence) :
    ¬ isIncompressible nullInterp s := by
  rintro ⟨c, hc⟩
  have := hc (c + 1)
  rw [K_bits_null] at this
  omega

/-- A8. TRAP: `solomonoffPrior` sums over ALL p, not over `programs`, and the
Kraft field does not give summability. An interpreter with a halting program
for `x` can have prior 0 on `x`, so "M(x) ≥ 2^{-|p|}" is false as typed. -/
noncomputable def badPF : PrefixFreeInterpreter where
  programs := ∅
  length := fun _ => 0
  kraft_inequality := KraftInequalityHolds.empty_programs _
  eval := fun _ => some []

theorem badPF_prior_zero : solomonoffPrior badPF [] = 0 := by
  unfold solomonoffPrior
  apply tsum_eq_zero_of_not_summable
  simp [badPF, summable_const_iff]

theorem badPF_halts : badPF.eval 0 = some [] := rfl

/-- A9. K is injective on producible strings, so "K" here is a program INDEX:
at most `c` strings (of all lengths together) have K < c. -/
theorem K_lt_card (U : UniversalInterpreter) (hU : U.IsUniversal) (c : ℕ) :
    { w : List Bool | K_bits U w < c }.ncard ≤ c := by
  calc { w : List Bool | K_bits U w < c }.ncard
      ≤ (Set.Iio c).ncard := by
        apply Set.ncard_le_ncard_of_injOn (f := fun w => K_bits U w)
        · intro w hw; exact hw
        · intro w₁ _ w₂ _ heq
          exact K_bits_injective_of_universal U hU w₁ w₂ heq
    _ = c := Set.ncard_Iio_nat c

#print axioms K_le_compressor
#print axioms effectiveMLRandom_of_universal
#print axioms not_effectiveMLRandom_null
#print axioms badPF_prior_zero
#print axioms K_lt_card

end PhysProof.SchmidhuberScope
