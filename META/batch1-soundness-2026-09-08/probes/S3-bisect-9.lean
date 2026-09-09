import PhysProof.Foundations.ComputableAnalysis.FiniteDimSpectral
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry

namespace PhysProof

private def sturmCounterexampleMatrix : Matrix (Fin 3) (Fin 3) ℚ :=
  !![-1, 0, -2; 0, -2, 0; -2, 0, 1]

/-! ### The classical Sturm hypothesis

`signChanges` counts a `(0, nonzero)` pair as one change and a `(0, 0)` pair as
none.  For a general symmetric matrix that convention is simply wrong at a
threshold where a leading minor vanishes, which is what
`no_eigenvalue_labelling_matches_countEigsBelow` (above) and the two
`*_hypothesis_yields_false` theorems record.  For an **unreduced tridiagonal**
matrix it is exactly right: the leading minors then satisfy the three-term
recurrence `p (k+1) = (a k - t) * p k - (b k)^2 * p (k-1)`, so `p k = 0` forces
`p (k+1) = -(b k)^2 * p (k-1)` — consecutive zeros are impossible and the
neighbours of a zero always have opposite signs, which is precisely the case in
which this implementation's convention agrees with the classical
"a zero inherits the sign of its predecessor" rule.

This is the hypothesis the two theorems below carry, and it is the hypothesis
the classical algorithm has always carried (Parlett, *The Symmetric Eigenvalue
Problem* (1998), §8.4; Golub & Van Loan, *Matrix Computations*, §8.4.1). -/

/-- `A` is tridiagonal with no vanishing off-diagonal neighbour entry. -/
def IsUnreducedTridiagonal {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) : Prop :=
  (∀ i j : Fin n, i.val + 1 < j.val ∨ j.val + 1 < i.val → A i j = 0) ∧
  (∀ i : Fin n, ∀ h : i.val + 1 < n, A i ⟨i.val + 1, h⟩ ≠ 0)

instance {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) :
    Decidable (IsUnreducedTridiagonal A) := by
  unfold IsUnreducedTridiagonal; infer_instance

/-- **The countermodel fails the hypothesis**, so the restatements below are
not refuted by it: `A 0 2 = -2 ≠ 0` while `0 + 1 < 2`. -/
theorem sturmCounterexample_not_unreducedTridiagonal :
    ¬ IsUnreducedTridiagonal sturmCounterexampleMatrix := by
  decide

/-- **The hypothesis is not vacuous.**  Without this the restatements would be
a `sorry` on an unsatisfiable premise, which is the trap the `∀ t` lift of
`countEigsBelow_eq_spectrum_count`'s `hminors` falls into
(`hminors_forall_threshold_unsatisfiable`, below). -/
def pathTridiag3 : Matrix (Fin 3) (Fin 3) ℚ := !![0, 1, 0; 1, 0, 1; 0, 1, 0]

theorem pathTridiag3_isUnreducedTridiagonal :
    IsUnreducedTridiagonal pathTridiag3 := by
  decide

/-- **Why the obvious repair is not available.**  The parent
`countEigsBelow_eq_spectrum_count` was guarded on 2026-08-06 with
`hminors : ∀ k : Fin (n + 1), k.val ≠ 0 → leadingMinorSeq (H.entries - t • 1) k ≠ 0`
at a FIXED `t`.  The two theorems below quantify over no `t`, so the only way to
carry that guard is to demand it at every threshold — and that demand is
unsatisfiable for every rational Hermitian matrix of positive dimension, because
the `k = 1` minor is `H 0 0 - t` and vanishes at the rational `t = H 0 0`.
A `sorry` under it would be a `sorry` under `False`. -/
theorem hminors_forall_threshold_unsatisfiable
    {n : ℕ} (hn : 0 < n) (H : RatHermitian n) :
    ¬ (∀ t : ℚ, ∀ k : Fin (n + 1), k.val ≠ 0 →
        leadingMinorSeq (H.entries - t • 1) k ≠ 0) := by
  intro h
  refine h (H.entries ⟨0, hn⟩ ⟨0, hn⟩) ⟨1, by omega⟩ (by simp) ?_
  rw [leadingMinorSeq, dif_neg (by simp)]
  rw [Matrix.det_fin_one]
  simp [Fin.castLE]

assert_no_sorry sturmCounterexample_not_unreducedTridiagonal
assert_no_sorry pathTridiag3_isUnreducedTridiagonal
assert_no_sorry hminors_forall_threshold_unsatisfiable
assert_pure_kernel sturmCounterexample_not_unreducedTridiagonal
assert_pure_kernel pathTridiag3_isUnreducedTridiagonal
assert_pure_kernel hminors_forall_threshold_unsatisfiable

/-- **RESTATED 2026-09-08 (audit unit S3, `prop-2026-09-08-001`).**  The
2026-04 form of this theorem quantified over every `RatHermitian` and was
discharged against `bisectLimit_is_eigenvalue_axiom`.  Both are gone: the axiom
is kernel-refuted (`bisectLimit_is_eigenvalue_hypothesis_yields_false`) and was
deleted, and the unhypothesised statement is FALSE — at
`sturmCounterexampleMatrix` the bisection at index 1 converges to `-1`, which is
not an eigenvalue.

The conclusion is unchanged.  What changed is that the theorem now carries the
classical hypothesis under which the algorithm it describes is the classical
algorithm.  `sturmCounterexample_not_unreducedTridiagonal` records that the
countermodel does not satisfy it; `pathTridiag3_isUnreducedTridiagonal` records
that something does.

-- NOTE: open. Proving this needs, in order: (i) the Sturm-sequence count
--   `countEigsBelow A t = (Finset.univ.filter (fun i => eigenvalues i < t)).card`
--   for unreduced tridiagonal `A` — the three-term recurrence for the leading
--   minors, consecutive-zero impossibility, and induction on the leading
--   principal submatrices (~600-900 LOC in-house, charter-style; Mathlib has no
--   Sturm sequence and no `Matrix.inertia`); (ii) the Gershgorin bracket lemma
--   `μ ∈ spectrum ℝ H.toRealMatrix → eigLowerBound H.entries hn < μ ∧
--   μ < eigUpperBound H.entries hn`, which the file does not yet have
--   (~60 LOC over Mathlib's `eigenvalue_mem_ball`); (iii) the bisection
--   invariant `count lo ≤ i < count hi` and its Archimedean limit
--   (~150-250 LOC; the template is in the refutation lemmas above).
--   A compiler `#eval` smoke sweep supports the statement but does NOT
--   establish it: `countEigsBelow` is monotone and runs `0 → n` on four
--   unreduced tridiagonal matrices and non-monotone on the countermodel. -/
theorem bisectLimit_is_eigenvalue {n : ℕ} (H : RatHermitian n) (hn : 0 < n)
    (htri : IsUnreducedTridiagonal H.entries) (i : Fin n) :
    (H.computableEigenvalues hn i).toReal ∈
      spectrum ℝ (H.toRealMatrix) := by
  sorry

/-- **RESTATED 2026-09-08 (audit unit S3, `prop-2026-09-08-001`).**  Same
treatment as its sibling above, and the refutation here was sharper: the axiom's
own three hypotheses (`hsorted`, `hspec`, `hcount`) are all satisfiable at the
countermodel by the TRUE sorted spectrum `![-√5, -2, √5]`, and the axiom then
forced `-2` where the bisection actually converges to `-1`
(`bisectNth_converges_to_ith_hypothesis_yields_false`).  The visible cost of
that falsity: `RatHermitian.computableSpectralGap` returns `1` on this matrix
while the true gap is `√5 - 2`.

`hcount` forces `eigenvalues_sorted` injective, i.e. `n` distinct eigenvalues.
That is consistent with `htri` rather than in tension with it: an unreduced
symmetric tridiagonal matrix has simple eigenvalues.

-- NOTE: open. Same three prerequisites as `bisectLimit_is_eigenvalue`; this
--   statement is the stronger of the two and implies it. -/
theorem bisectNth_converges_to_ith {n : ℕ} (H : RatHermitian n)
    (hn : 0 < n) (htri : IsUnreducedTridiagonal H.entries) (i : Fin n)
    (eigenvalues_sorted : Fin n → ℝ)
    (hsorted : Monotone eigenvalues_sorted)
    (hspec : ∀ j, eigenvalues_sorted j ∈ spectrum ℝ (H.toRealMatrix))
    (hcount : ∀ j, Finset.card
      (Finset.univ.filter (fun k => eigenvalues_sorted k ≤
          eigenvalues_sorted j)) = j.val + 1) :
    (H.computableEigenvalues hn i).toReal = eigenvalues_sorted i := by
  sorry

end PhysProof
