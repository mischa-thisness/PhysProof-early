import PhysProof.Physics.Quantum.HilbertSpaceQM
set_option autoImplicit false

/-! s920 structure census — `Observable`, general-H probe.
(A) `Observable H ≃ selfAdjoint (H →L[ℂ] H)`  — the structure IS Mathlib's self-adjoint subtype.
(B) an ℝ-indexed injective family (scalar observables r·1, ⟨r·1⟩_ψ = r) — NOT a subsingleton,
    in fact `Infinite`, for every nontrivial H.
(C) the `isSelfAdj` field constrains: `i·1` is a bounded operator that is NOT the `op` of any
    Observable (via the library's own `expectationValue_real`).
(D) degenerate parameter: H = 0 ⇒ Observable H subsingleton and QuantumState H empty (correct
    maths for the zero space, recorded for completeness). -/

namespace PhysProof.ObservableCensus
open PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Extensionality on the `op` field (the structure has no `@[ext]`). -/
theorem obs_ext {A B : Observable H} (h : A.op = B.op) : A = B := by
  cases A; cases B; cases h; rfl

/-- (A) The structure is exactly Mathlib's self-adjoint elements of `B(H)`. -/
noncomputable def obsEquivSelfAdjoint : Observable H ≃ selfAdjoint (H →L[ℂ] H) where
  toFun A := ⟨A.op, A.isSelfAdj⟩
  invFun T := ⟨T.1, T.2⟩
  left_inv A := by cases A; rfl
  right_inv T := rfl

/-- self-adjointness of a real multiple of the identity -/
theorem isSelfAdjoint_realSmul_one (r : ℝ) : IsSelfAdjoint ((r : ℂ) • (1 : H →L[ℂ] H)) := by
  show star ((r : ℂ) • (1 : H →L[ℂ] H)) = (r : ℂ) • (1 : H →L[ℂ] H)
  rw [star_smul, star_one, Complex.star_def, Complex.conj_ofReal]

/-- (B) scalar observable `r · 1` -/
noncomputable def scalarObs (r : ℝ) : Observable H :=
  ⟨(r : ℂ) • (1 : H →L[ℂ] H), isSelfAdjoint_realSmul_one r⟩

theorem scalarObs_expectation (r : ℝ) (ψ : QuantumState H) :
    expectationValue (scalarObs r) ψ = r := by
  unfold expectationValue scalarObs
  simp only [ContinuousLinearMap.smul_apply, ContinuousLinearMap.one_apply, inner_smul_right]
  rw [inner_self_eq_norm_sq_to_K, ψ.2]
  simp

/-- a unit vector exists in every nontrivial H -/
theorem quantumState_nonempty [Nontrivial H] : Nonempty (QuantumState H) := by
  obtain ⟨x, hx⟩ := exists_ne (0 : H)
  exact ⟨⟨(‖x‖⁻¹ : ℂ) • x, norm_smul_inv_norm hx⟩⟩

theorem scalarObs_injective [Nontrivial H] : Function.Injective (scalarObs (H := H)) := by
  intro r s hrs
  obtain ⟨ψ⟩ := quantumState_nonempty (H := H)
  have := congrArg (fun A => expectationValue A ψ) hrs
  simpa [scalarObs_expectation] using this

/-- (B') not a subsingleton — uncountably many distinct inhabitants, separated by the
physically meaningful datum ⟨A⟩_ψ. -/
theorem observable_infinite [Nontrivial H] : Infinite (Observable H) :=
  Infinite.of_injective _ scalarObs_injective

theorem observable_not_subsingleton [Nontrivial H] : ¬ Subsingleton (Observable H) := by
  intro h
  have := scalarObs_injective (H := H) (h.elim (scalarObs 0) (scalarObs 1))
  norm_num at this

/-- The two named inhabitants differ: identity vs zero observable. -/
noncomputable def zeroObs : Observable H := ⟨0, IsSelfAdjoint.zero _⟩

theorem identity_ne_zero [Nontrivial H] : (identityObservable : Observable H) ≠ zeroObs := by
  intro h
  obtain ⟨ψ⟩ := quantumState_nonempty (H := H)
  have h1 := identityObservable_expectation ψ
  rw [h] at h1
  simp [expectationValue, zeroObs] at h1

/-- (C) The `isSelfAdj` field genuinely constrains: `i · 1` is in `H →L[ℂ] H` but is the
`op` of no Observable (its expectation value has imaginary part 1, contradicting the
library's `expectationValue_real`). -/
theorem iOne_not_observable [Nontrivial H] :
    ¬ ∃ A : Observable H, A.op = Complex.I • (1 : H →L[ℂ] H) := by
  rintro ⟨A, hA⟩
  obtain ⟨ψ⟩ := quantumState_nonempty (H := H)
  have h := expectationValue_real A ψ
  rw [hA] at h
  simp only [ContinuousLinearMap.smul_apply, ContinuousLinearMap.one_apply,
    inner_smul_right] at h
  rw [inner_self_eq_norm_sq_to_K, ψ.2] at h
  simp at h

theorem iOne_not_selfAdjoint [Nontrivial H] :
    ¬ IsSelfAdjoint (Complex.I • (1 : H →L[ℂ] H)) :=
  fun h => iOne_not_observable ⟨⟨_, h⟩, rfl⟩

/-- (D) Degenerate parameter (correct maths, not a defect): the zero Hilbert space. -/
theorem observable_subsingleton_of_subsingleton [Subsingleton H] :
    Subsingleton (Observable H) :=
  ⟨fun A B => obs_ext (ContinuousLinearMap.ext fun x => Subsingleton.elim _ _)⟩

theorem quantumState_isEmpty_of_subsingleton [Subsingleton H] : IsEmpty (QuantumState H) :=
  ⟨fun ψ => by
    have h := ψ.2
    rw [Subsingleton.elim ψ.1 0, norm_zero] at h
    exact zero_ne_one h⟩

end PhysProof.ObservableCensus

open PhysProof.ObservableCensus
#print axioms obs_ext
#print axioms obsEquivSelfAdjoint
#print axioms scalarObs_expectation
#print axioms scalarObs_injective
#print axioms observable_infinite
#print axioms observable_not_subsingleton
#print axioms identity_ne_zero
#print axioms iOne_not_observable
#print axioms iOne_not_selfAdjoint
#print axioms observable_subsingleton_of_subsingleton
#print axioms quantumState_isEmpty_of_subsingleton
