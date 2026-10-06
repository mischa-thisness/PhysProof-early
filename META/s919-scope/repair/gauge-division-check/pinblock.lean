-- ============================================================
-- `gaugeElement_inv_continuous_axiom`: kernel-refuted, then RETIRED (session 919)
-- ============================================================
-- The s239 axiom asserted that every gauge transformation of every
-- `PrincipalBundle` has a continuous inverse. Through s918 `PrincipalBundle` did
-- not require the division map to be continuous, and on a bundle over a point with
-- a coset topology on `Perm ℚ` the inverse `p ↦ p σ` of the continuous gauge
-- transformation `p ↦ p σ⁻¹` (`σ x = 2x`) is discontinuous. Owner-approved repair
-- (s919): `PrincipalBundle` gained the field `division_continuous` (Husemoller,
-- Fibre Bundles, Ch. 4 §2: the translation function is continuous), the inverse's
-- continuity is the theorem `GaugeTransformation.continuous_gaugeElement_inv_smul`,
-- and the axiom is DELETED. The refutation stays kernel-checkable as a frozen record
-- over a verbatim copy of the s918 field set
-- (`GaugeInvRefutation.PrincipalBundleWithoutDivision`, related to the current
-- structure by `GaugeInvRefutation.principalBundleEquiv`), and
-- `division_hypothesis_is_necessary` shows the new field cannot be dropped.
-- The retirement gate below must sit HERE (the root), per its docstring.
assert_axiom_retired "PhysProof.gaugeElement_inv_continuous_axiom"
assert_pure_kernel PhysProof.GaugeTransformation.continuous_gaugeElement_inv_smul
assert_pure_kernel PhysProof.GaugeTransformation.inv'
assert_pure_kernel PhysProof.instGroupGaugeTransformation
assert_pure_kernel PhysProof.hasContinuousDivision_of_local_coords
assert_pure_kernel PhysProof.gaugeElement_inv_continuous_hypothesis_yields_false
assert_pure_kernel PhysProof.division_hypothesis_is_necessary
assert_pure_kernel PhysProof.GaugeInvRefutation.principalBundleEquiv
assert_pure_kernel PhysProof.GaugeInvRefutation.cexGauge
assert_pure_kernel PhysProof.GaugeInvRefutation.rmul_doubling_not_continuous
assert_pure_kernel PhysProof.GaugeInvRefutation.cexBundle_not_hasContinuousDivision
