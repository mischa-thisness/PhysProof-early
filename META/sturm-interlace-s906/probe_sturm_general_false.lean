import PhysProof.Foundations.ComputableAnalysis.FiniteDimSpectral

open Finset Matrix
namespace PhysProof

/-- Candidate counterexample to the UNGUARDED strict-`<` Sturm count for general
Hermitian: block structure `(0) ⊕ [[0,1],[1,0]]`, eigenvalues `0, 1, -1`.
Three consecutive leading minors of `A - 0•1` vanish. -/
def sturmGenCex : Matrix (Fin 3) (Fin 3) ℚ :=
  !![0, 0, 0;
     0, 0, 1;
     0, 1, 0]

private lemma sturmGenCex_minors :
    leadingMinorSeq (sturmGenCex - (0 : ℚ) • 1) =
      fun k => if k.val = 0 then (1 : ℚ) else 0 := by
  funext k
  rcases k with ⟨kv, hkv⟩
  interval_cases kv
  · simp [leadingMinorSeq]
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_one]
    simp [Fin.castLE, sturmGenCex]
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_two]
    simp [Fin.castLE, sturmGenCex]
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_three]
    simp [sturmGenCex]

/-- The sign-change count at `t = 0` is ZERO. -/
theorem countEigsBelow_sturmGenCex_zero : countEigsBelow sturmGenCex 0 = 0 := by
  unfold countEigsBelow
  rw [sturmGenCex_minors]
  unfold signChanges
  rw [List.countP_eq_zero]
  intro k hk
  fin_cases k <;> simp

/-- But `-1` is an eigenvalue: `det (A - (-1)•1) = 0`. -/
theorem sturmGenCex_det_at_neg_one : (sturmGenCex - (-1 : ℚ) • 1).det = 0 := by
  rw [Matrix.det_fin_three]
  simp [sturmGenCex]

/-- **THE REFUTATION.** No faithful eigenvalue enumeration of `sturmGenCex` satisfies
`IsSturmCount`. Hypothesis form (the s800 discipline): the premise is that the
enumeration contains the genuine eigenvalue `-1`, which `sturmGenCex_det_at_neg_one`
establishes is one.

So the UNGUARDED, strict-`<`, for-every-`t` Sturm count is FALSE for general Hermitian
matrices, even though it is true for unreduced tridiagonal ones
(`sturm_count_of_unreducedTridiagonal`, s905). The obstruction is visible in
`sturmGenCex_minors`: three CONSECUTIVE leading minors vanish, and a sign-change count
cannot see an eigenvalue across a run of zeros. Unreduced tridiagonal matrices cannot do
this — their three-term recurrence forbids two consecutive zeros. -/
theorem sturm_count_general_refuted (e : Fin 3 → ℝ) (hneg : ∃ j, e j = -1) :
    ¬ IsSturmCount sturmGenCex e := by
  intro hs
  obtain ⟨j, hj⟩ := hneg
  have h0 := hs 0
  rw [countEigsBelow_sturmGenCex_zero] at h0
  have hmem : j ∈ Finset.univ.filter (fun k => e k < ((0 : ℚ) : ℝ)) := by
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, hj]
    norm_num
  have : 0 < (Finset.univ.filter (fun k => e k < ((0 : ℚ) : ℝ))).card :=
    Finset.card_pos.mpr ⟨j, hmem⟩
  omega

end PhysProof
