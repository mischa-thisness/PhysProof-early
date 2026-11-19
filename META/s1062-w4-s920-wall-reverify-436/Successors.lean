import PhysProof.Geometry.FiberBundle.HorizontalLiftChoice
import PhysProof.Geometry.FiberBundle.NormedBaseAtlas
import PhysProof.Geometry.FiberBundle.NormedAtlasLegacyShape
import PhysProof.Geometry.FiberBundle.BundleAtlasBridge
import PhysProof.Geometry.FiberBundle.HorizontalVelocity
import PhysProof.Geometry.FiberBundle.HorizontalLiftPicard
import PhysProof.Physics.QFT.Axioms.OSTheoryCollapse
import PhysProof.Physics.QFT.Axioms.SchwartzMassiveControl
import PhysProof.Physics.QFT.FreeField.FreeScalarSchwartzTie
import PhysProof.Physics.QFT.Axioms.CausalMixin
import PhysProof.Physics.QFT.Axioms.LCQFTCausalLocality
import PhysProof.Foundations.Metatheory.Soundness
import PhysProof.Physics.QFT.Constructive.LatticeLimitStatementAudit
import PhysProof.Physics.QFT.Constructive.LatticeGapRung4Objects
import PhysProof.Targets.LatticeGapStatementAuditTargets
import PhysProof.Physics.QFT.Constructive.RenormalizationGroupStatementAudit
import PhysProof.Physics.QFT.Constructive.WilsonBlockLink
import PhysProof.Physics.QFT.Constructive.WilsonDecimationRG

/-!
# s1062: in-tree successors of the seven s920 walls, checked to exist on Lean 4.36

META evidence for the open decision `s920-statement-finding-walls-open-count`. For each of the
seven walls s920 classified as statement findings, this file names the in-tree declarations
that now carry the honest version of what the wall was meant to say (its "successors"), and
checks on `v4.36.0-rc2`, against main's build, that each one exists, has the type printed
below, and has the closure printed below. Where a successor bears on the live wall itself, an
`example` ties the two by type.

No new declaration: every item is an `example`, a `#check` or a `#print axioms`.

A successor is not a closure of its wall. None of these declarations proves, restates, retires
or re-points a wall, and several are proved at a narrower grade than the wall's statement
(abelian or matrix structure group, one chart, a monoid rather than a C*-algebra, the
strong-coupling window, a defined block map without the RG bound). The README's table says,
per successor, what it covers and what it does not.

The eighth open sorry, `uniform_area_law_unconditional`, is handled in `AreaLawControls.lean`.
-/

/-! ## Horizontal-lift pair (CHOICE_DEPENDENT in s920)

The in-tree record of joint unsatisfiability still applies to the live walls. -/

example (hex : type_of% @PhysProof.horizontalLift_exists_unconditional.{0, 0, 0})
    (huq : type_of% @PhysProof.horizontalLift_unique.{0, 0, 0}) : False :=
  PhysProof.HorizontalLiftChoice.live_pair_unsat hex huq

#check @PhysProof.HorizontalLiftChoice.pair_unsat
#check @PhysProof.UnitaryBundleLift.NormedTransportAtlas.existsUnique_horizontal
#check @PhysProof.UnitaryBundleLift.NormedTransportAtlas.horizontal_exists_of_start
#check @PhysProof.UnitaryBundleLift.NormedTransportAtlas.horizontal_eq_of_start
#check @PhysProof.UnitaryBundleLift.BundleConnection.horizontalLift_exists_bundle
#check @PhysProof.UnitaryBundleLift.BundleConnection.horizontalLift_unique_bundle
#check @PhysProof.horizontalLift_deriv_existence
#check @PhysProof.horizontalLift_deriv_uniqueness
#check @PhysProof.exists_horizontalLift_Icc_zero_one_of_linear
#check @PhysProof.horizontalLift_Icc_unique_of_linear

#print axioms PhysProof.HorizontalLiftChoice.live_pair_unsat
#print axioms PhysProof.UnitaryBundleLift.NormedTransportAtlas.existsUnique_horizontal
#print axioms PhysProof.UnitaryBundleLift.NormedTransportAtlas.horizontal_exists_of_start
#print axioms PhysProof.UnitaryBundleLift.NormedTransportAtlas.horizontal_eq_of_start
#print axioms PhysProof.UnitaryBundleLift.BundleConnection.horizontalLift_exists_bundle
#print axioms PhysProof.UnitaryBundleLift.BundleConnection.horizontalLift_unique_bundle
#print axioms PhysProof.horizontalLift_deriv_existence
#print axioms PhysProof.horizontalLift_deriv_uniqueness

/-! ## `Wightman_massGap_implies_OS_massGap`

The wall's conclusion is exactly `0 < Δ` because `OSTheory` has one inhabitant; the repaired
specification lives over Schwartz test functions. -/

example (Δ : ℝ) : (∃ os : PhysProof.OSTheory, os.hasMassGap Δ) ↔ 0 < Δ :=
  PhysProof.OSTheoryCollapse.exists_hasMassGap_iff Δ

#check @PhysProof.OSTheoryCollapse.OSTheory_eq_trivial
#check @PhysProof.Physics.QFT.Axioms.SchwartzOSReconstructionWithMassGapSpec
#check @PhysProof.FreeScalarSchwartzTie.freeWightman_reconstruction_instance

#print axioms PhysProof.OSTheoryCollapse.OSTheory_eq_trivial
#print axioms PhysProof.OSTheoryCollapse.exists_hasMassGap_iff
#print axioms PhysProof.FreeScalarSchwartzTie.freeWightman_reconstruction_instance

/-! ## `haagKastler_is_lcqft_on_minkowski_unconditional`

The corrected wall (commutation of embedded observables over causally separated regions, on a
monoid-valued theory with a non-commutative model) and the s799 causal companion. -/

#check @PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_causal
#check @PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_local
#check @PhysProof.LCQFT.trace_mink_timelike_noncomm
#check @PhysProof.LCQFT.freeFunctor_fails_locality

#print axioms PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_causal
#print axioms PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_local
#print axioms PhysProof.LCQFT.trace_mink_timelike_noncomm
#print axioms PhysProof.LCQFT.freeFunctor_fails_locality

/-! ## `self_verification_chain`

The in-tree degeneracy certificate proves the live wall with its three links unused, and the
pinned-input repair is blocked by a cardinality theorem, not by effort. -/

example : type_of% @PhysProof.Metatheory.self_verification_chain :=
  fun _ _ _ => PhysProof.Metatheory.self_verification_chain_conclusion_degenerate

#check @PhysProof.Metatheory.no_injective_venv_byte_encoder

#print axioms PhysProof.Metatheory.self_verification_chain_conclusion_degenerate
#print axioms PhysProof.Metatheory.no_injective_venv_byte_encoder

/-! ## `latticeGapSurvivesContinuumLimit_unconditional`

As typed the conclusion is `∃ x : ℝ, 0 < x`; the honest open question is the rung-4 shape over
a coupling map fixed without the gap, a theorem at `SU(0)` and `SU(1)` and open for `N ≥ 2`. -/

#check @PhysProof.Constructive.LatticeLimitStatementAudit.targetConclusion_iff_exists_pos
#check @PhysProof.Constructive.LatticeLimitStatementAudit.targets_near_continuum_iff
#check @PhysProof.LatticeGapRung4Objects.LatticeGapRung4
#check @PhysProof.LatticeGapRung4Objects.latticeGapRung4_one
#check @PhysProof.LatticeGapRung4Objects.rung4_inequality_on_strong_window

#print axioms PhysProof.Constructive.LatticeLimitStatementAudit.targetConclusion_iff_exists_pos
#print axioms PhysProof.Constructive.LatticeLimitStatementAudit.targets_near_continuum_iff
#print axioms PhysProof.LatticeGapRung4Objects.latticeGapRung4_one
#print axioms PhysProof.LatticeGapRung4Objects.rung4_inequality_on_strong_window

/-! ## `uv_stability`

The in-tree gaming witness proves the live wall with `N`, `2 ≤ N` and the package unused; the
named referent of a restatement (a defined block map of the Wilson action) now exists, without
any RG bound. -/

section uv
open PhysProof.Constructive RenormalizationGroupStatementAudit

example : type_of% @PhysProof.Constructive.uv_stability :=
  fun _ _ _ => uv_stability_conclusion_is_gameable

#check @rate_bounded_conclusion_still_gameable
#check @PhysProof.WilsonBlockLink.blockLink
#check @PhysProof.WilsonDecimationRG.blockEffAction

#print axioms uv_stability_conclusion_is_gameable
#print axioms rate_bounded_conclusion_still_gameable
#print axioms PhysProof.WilsonBlockLink.blockLink
#print axioms PhysProof.WilsonDecimationRG.blockEffAction

end uv
