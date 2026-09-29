/-
lensX_02_duplicates.lean — identify lens, s913-land-verify, I2 (duplicates introduced by
the landing). Each block kernel-checks whether a new lemma coincides with / is derivable
from an older one.
Run: cd /home/mischa/projects/PhysProof && timeout 300 lake env lean -DmaxHeartbeats=500000 META/s913-land-verify/identify/lensX_02_duplicates.lean
-/
import PhysProof.Analysis.UnboundedOperator.HilleYosida
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Analysis.SpectralTheory.SpectralUniqueness

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-! ### D1 — `UnboundedOperator.norm_le_of_mem_resolventSet` (Spectrum.lean, new) vs
`resolvent_left_inverse` (HilleYosida.lean:689). The old lemma is an IDENTITY
`R(z)((T−z)x) = x`; the new one is a NORM BOUND `‖x‖ ≤ C‖(T−z)x‖`. The bound is derivable
from the identity in three lines (below), so it is a corollary, not a restatement; and
HilleYosida is above Spectrum in the import order, so the corollary could not live there
for Spectrum-level consumers. -/
theorem lensX_norm_le_via_left_inverse (T : UnboundedOperator H) (z : ℂ)
    (hz : z ∈ T.resolventSet) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ x : T.domain, ‖(x : H)‖ ≤ C * ‖T.shiftByScalar z x‖ :=
  ⟨‖T.resolvent z hz‖, norm_nonneg _, fun x => by
    calc ‖(x : H)‖ = ‖T.resolvent z hz (T.shiftByScalar z x)‖ := by
          rw [resolvent_left_inverse T z hz x]
      _ ≤ ‖T.resolvent z hz‖ * ‖T.shiftByScalar z x‖ := (T.resolvent z hz).le_opNorm _⟩

/- The converse direction does NOT hold as a statement: the bound says nothing about
which operator inverts `T − z`. (No probe; different conclusion shape.) -/

/-! ### D1' — overlap with `BoundedTransformLift.abs_im_mul_norm_le_norm_sub_smul`
(SpectralUniqueness.lean:1079): for SELF-ADJOINT `T` and NON-REAL `z` that lemma gives the
new bound with the explicit constant `1/|Im z|`. Different hypotheses (any `T`, any
resolvent point vs. self-adjoint `T`, non-real `z`); the new lemma is what the §10 support
argument needs at REAL `r` in the resolvent set, where the old one is vacuous
(`|Im r| = 0`). -/
theorem lensX_norm_le_of_selfAdjoint_nonreal (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (z : ℂ) (hz : z.im ≠ 0) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ x : T.domain, ‖(x : H)‖ ≤ C * ‖T.shiftByScalar z x‖ :=
  ⟨1 / |z.im|, by positivity, fun x => by
    have h := BoundedTransformLift.abs_im_mul_norm_le_norm_sub_smul T hsa z x
    have hpos : 0 < |z.im| := abs_pos.mpr hz
    rw [div_mul_eq_mul_div, one_mul, le_div_iff₀ hpos, mul_comm]
    exact h⟩

/-! ### D3 — `ProjectionValuedMeasure.proj_eq_zero_of_subset_of_toBorelPVM`
(BorelGradeUnbounded.lean:1773) vs `proj_subset_zero` (SpectralMeasure.lean:618).
The wrapper's hypothesis is stated on `E.toBorelPVM.proj (Ioo a b) measurableSet_Ioo`; the
old lemma's on `E.proj (Ioo a b)`. These are definitionally the same term (`rfl` below), so
the wrapper IS `proj_subset_zero` specialised to `T := Ioo a b`, with the Borel-grade
spelling of the hypothesis. -/
example (E : ProjectionValuedMeasure H) (a b : ℝ) :
    E.toBorelPVM.proj (Set.Ioo a b) measurableSet_Ioo = E.proj (Set.Ioo a b) := rfl

theorem lensX_wrapper_from_old (E : ProjectionValuedMeasure H) (a b : ℝ)
    (h : E.toBorelPVM.proj (Set.Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero)
    (S : Set ℝ) (hS : S ⊆ Set.Ioo a b) : E.proj S = OrthogonalProjection.zero :=
  E.proj_subset_zero S (Set.Ioo a b) hS h

theorem lensX_old_from_wrapper (E : ProjectionValuedMeasure H) (a b : ℝ) (S : Set ℝ)
    (hS : S ⊆ Set.Ioo a b) (h : E.proj (Set.Ioo a b) = OrthogonalProjection.zero) :
    E.proj S = OrthogonalProjection.zero :=
  ProjectionValuedMeasure.proj_eq_zero_of_subset_of_toBorelPVM E a b h S hS

/-! ### D2 — the three §10 zero-projection lemmas vs the Borel-grade `proj_subset_zero`
(BoundedBorelIntegration.lean:86). That lemma is monotonicity of zero projections; the
three new ones are the projection ⇔ scalar-measure ⇔ pointwise-kernel equivalences. None
of them is derivable from `proj_subset_zero` alone (it needs a zero projection as INPUT),
and grep finds no `proj_eq_zero_iff`-shaped lemma in BorelPVM.lean /
BoundedBorelIntegration.lean / BorelGradeCalculus.lean. Sanity: the two directions
compose to an iff, which no tree lemma states. -/
theorem lensX_proj_eq_zero_iff_measure (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S) :
    E.proj S hS = OrthogonalProjection.zero ↔
      ∀ x : H, BorelPVM.scalarPVMMeasureB E x S = 0 :=
  ⟨fun h x => BorelPVM.scalarPVMMeasureB_eq_zero_of_proj_zero E hS h x,
   BorelPVM.proj_eq_zero_of_forall_measure_zero E hS⟩

#print axioms lensX_norm_le_via_left_inverse
#print axioms lensX_norm_le_of_selfAdjoint_nonreal
#print axioms lensX_wrapper_from_old
#print axioms lensX_old_from_wrapper
#print axioms lensX_proj_eq_zero_iff_measure

end PhysProof
