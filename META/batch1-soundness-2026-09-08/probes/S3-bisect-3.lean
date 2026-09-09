import PhysProof.Foundations.ComputableAnalysis.FiniteDimSpectral
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry

namespace PhysProof

/-! ## Part A — the naive `∀ t` lift of `hminors` is VACUOUS

`countEigsBelow_eq_spectrum_count` carries, for a FIXED `t`,
  `hminors : ∀ k : Fin (n + 1), k.val ≠ 0 → leadingMinorSeq (H.entries - t • 1) k ≠ 0`.
The wrappers quantify over no `t` at all, so the only way to "add `hminors`" to
them is to quantify it over every `t` the bisection could visit.  The
strongest such lift — over ALL rational `t` — is unsatisfiable for EVERY
rational Hermitian matrix of positive dimension: the first leading minor is
`H 0 0 - t`, which vanishes at the rational `t = H 0 0`. -/
theorem hminors_forall_threshold_unsatisfiable
    {n : ℕ} (hn : 0 < n) (H : RatHermitian n) :
    ¬ (∀ t : ℚ, ∀ k : Fin (n + 1), k.val ≠ 0 →
        leadingMinorSeq (H.entries - t • 1) k ≠ 0) := by
  intro h
  refine h (H.entries ⟨0, hn⟩ ⟨0, hn⟩) ⟨1, by omega⟩ (by simp) ?_
  rw [leadingMinorSeq, dif_neg (by simp)]
  rw [Matrix.det_fin_one]
  simp [Fin.castLE]

assert_no_sorry hminors_forall_threshold_unsatisfiable
assert_pure_kernel hminors_forall_threshold_unsatisfiable

/-! ## Part B — the classical Sturm hypothesis: unreduced tridiagonal -/

/-- `A` is tridiagonal with no vanishing off-diagonal entry — the classical
hypothesis under which the leading-principal-minor sequence IS a Sturm
sequence (Parlett, *The Symmetric Eigenvalue Problem*, §8.4). -/
def IsUnreducedTridiagonal {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) : Prop :=
  (∀ i j : Fin n, i.val + 1 < j.val ∨ j.val + 1 < i.val → A i j = 0) ∧
  (∀ i : Fin n, ∀ h : i.val + 1 < n, A i ⟨i.val + 1, h⟩ ≠ 0)

instance {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) :
    Decidable (IsUnreducedTridiagonal A) := by
  unfold IsUnreducedTridiagonal; infer_instance

private def sturmCounterexampleMatrix' : Matrix (Fin 3) (Fin 3) ℚ :=
  !![-1, 0, -2; 0, -2, 0; -2, 0, 1]

/-- **The countermodel FAILS the classical hypothesis.**  `A 0 2 = -2 ≠ 0`
with `0 + 1 < 2`, so it is not tridiagonal at all. -/
theorem sturmCounterexample_not_unreducedTridiagonal :
    ¬ IsUnreducedTridiagonal sturmCounterexampleMatrix' := by
  decide

/-- **The classical hypothesis is NOT vacuous:** the 3×3 path Laplacian-shaped
matrix `!![0,1,0; 1,0,1; 0,1,0]` satisfies it. -/
def pathTridiag3 : Matrix (Fin 3) (Fin 3) ℚ := !![0, 1, 0; 1, 0, 1; 0, 1, 0]

theorem pathTridiag3_isUnreducedTridiagonal : IsUnreducedTridiagonal pathTridiag3 := by
  decide

/-- ... and it is genuinely Hermitian, so it is a `RatHermitian` witness. -/
def pathHermitian3 : RatHermitian 3 := ⟨pathTridiag3, by decide⟩

example : IsUnreducedTridiagonal pathHermitian3.entries := by decide

assert_no_sorry sturmCounterexample_not_unreducedTridiagonal
assert_no_sorry pathTridiag3_isUnreducedTridiagonal
assert_pure_kernel sturmCounterexample_not_unreducedTridiagonal
assert_pure_kernel pathTridiag3_isUnreducedTridiagonal

#print axioms hminors_forall_threshold_unsatisfiable
#print axioms sturmCounterexample_not_unreducedTridiagonal
#print axioms pathTridiag3_isUnreducedTridiagonal

end PhysProof
