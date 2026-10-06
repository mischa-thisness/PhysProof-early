import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import Batteries.Tactic.OpenPrivate

/-!
lensR_01_helper_identity.lean — refute-identify-I4-a (s913-stone-verify)

Run:
  cd /home/mischa/projects/PhysProof && timeout 300 lake env lean -DmaxHeartbeats=500000 \
    META/s913-stone-verify/refute-identify-I4-a/lensR_01_helper_identity.lean

Kernel checks:
  (K1) the three public s913 helpers (BorelGradeUnbounded.lean:2015/2022/2027) have statements
       that are inhabited by the PRIVATE SpectralMeasure.lean copies (:3395/:3281/:3274) —
       i.e. the statements are the same up to defeq (statement identity, direction private→public).
  (K2) the same for the PRIVATE BorelGradeCalculus.lean copies (:1624/:1473/:1465).
  (K3) `mul_bound_of_le`'s statement is inhabited by Mathlib's `norm_mul_le_of_le` with the
       `0 ≤ Ca` hypothesis UNUSED — Mathlib already subsumes all three `mul_bound*` copies.
  (K4) `indicator_mul_bound`'s `0 ≤ C` hypothesis is derivable from the other hypothesis
       (it is redundant in every copy).
-/

set_option autoImplicit false

/-- Statement of `PhysProof.BorelPVM.mul_bound_of_le`, spelled out. -/
abbrev MulStmt : Prop :=
  ∀ {a b : ℝ → ℂ} {Ca Cb : ℝ}, 0 ≤ Ca → (∀ t, ‖a t‖ ≤ Ca) → (∀ t, ‖b t‖ ≤ Cb) →
    ∀ t : ℝ, ‖a t * b t‖ ≤ Ca * Cb

/-- Statement of `PhysProof.BorelPVM.indicator_mul_measurable`, spelled out. -/
abbrev MeasStmt : Prop :=
  ∀ {S : Set ℝ}, MeasurableSet S → ∀ {g : ℝ → ℂ}, Measurable g →
    Measurable fun t => S.indicator (fun _ => (1 : ℂ)) t * g t

/-- Statement of `PhysProof.BorelPVM.indicator_mul_bound`, spelled out. -/
abbrev BndStmt : Prop :=
  ∀ {S : Set ℝ} {g : ℝ → ℂ} {C : ℝ}, 0 ≤ C → (∀ t, ‖g t‖ ≤ C) →
    ∀ t : ℝ, ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C

-- The public s913 copies inhabit the spelled-out statements (sanity: the abbrevs are right).
theorem pub_mul : MulStmt := @PhysProof.BorelPVM.mul_bound_of_le
theorem pub_meas : MeasStmt := @PhysProof.BorelPVM.indicator_mul_measurable
theorem pub_bnd : BndStmt := @PhysProof.BorelPVM.indicator_mul_bound

section SM
open private mul_bound indicator_mul_meas indicator_mul_bound
  from PhysProof.Analysis.UnboundedOperator.SpectralMeasure
#check @mul_bound
#check @indicator_mul_meas
#check @indicator_mul_bound
-- (K1)
theorem sm_mul : MulStmt := @mul_bound
theorem sm_meas : MeasStmt := @indicator_mul_meas
theorem sm_bnd : BndStmt := @indicator_mul_bound
end SM

section BGC
open private mul_boundB indicator_mul_measB indicator_mul_boundB
  from PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
#check @mul_boundB
#check @indicator_mul_measB
#check @indicator_mul_boundB
-- (K2)
theorem bgc_mul : MulStmt := @mul_boundB
theorem bgc_meas : MeasStmt := @indicator_mul_measB
theorem bgc_bnd : BndStmt := @indicator_mul_boundB
end BGC

-- (K3) Mathlib subsumes `mul_bound*`; the `0 ≤ Ca` hypothesis is not needed.
theorem mathlib_mul : MulStmt := fun _hCa ha hb t => norm_mul_le_of_le (ha t) (hb t)

-- (K4) `0 ≤ C` is derivable in `indicator_mul_bound`; a copy without it is still true.
theorem bnd_without_hC {S : Set ℝ} {g : ℝ → ℂ} {C : ℝ} (hg : ∀ t, ‖g t‖ ≤ C) (t : ℝ) :
    ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C :=
  PhysProof.BorelPVM.indicator_mul_bound ((norm_nonneg _).trans (hg 0)) hg t

#print axioms pub_mul
#print axioms pub_meas
#print axioms pub_bnd
#print axioms sm_mul
#print axioms sm_meas
#print axioms sm_bnd
#print axioms bgc_mul
#print axioms bgc_meas
#print axioms bgc_bnd
#print axioms mathlib_mul
#print axioms bnd_without_hC
