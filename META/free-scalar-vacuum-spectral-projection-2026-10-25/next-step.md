# Read-only successor proposal: actual Euclidean-time vacuum-subtracted decay

No successor source, claim or build has been started. A bounded useful next leaf is `FreeScalarEuclideanDecay.lean`, with its own metadata and exact dependent base after this submission is reviewed. This would use the actual energy PVM of `FreeScalarTranslationSpectrum`, not an arbitrary OS quotient or a spectral hypothesis supplied by the caller.

Let `E := (momentumPVM m hm).marginalPVMB 0`, `Ω` be the actual normalized vacuum, `PΩ := rankOne ℂ Ω Ω`, and `T(τ) := SpectralCorrelationDecay.laplaceOp E τ hτ`. For every `τ≥0` and completed Fock vector `v`, prove

`‖T(τ) v - PΩ v‖ ≤ exp (-(2πm) τ) * ‖v - PΩ v‖`.

The corresponding two-state target is

`‖⟨u,T(τ)v⟩ - ⟨u,Ω⟩⟨Ω,v⟩‖ ≤ exp (-(2πm) τ) * ‖u-PΩu‖ * ‖v-PΩv‖`.

The inspected `Constructive/SpectralCorrelationDecay.lean` provides proved bounded Borel calculus, `norm_laplaceOp_le_of_gapped`, exact zero-energy subtraction, zero-time/semigroup identities, and vacuum preservation once the zero-projection is earned. This submission's direct above-threshold complement identity supplies the actual centered-band support without any new gap or support premise. The actual positive mass and nonzero one-particle control then show strict norm decrease at any positive Euclidean time, excluding an identity toy semigroup. Its nonzero correlation at time zero provides another nonvacuity check. Guard the full closures despite the imported WickRotation interface.

This is Euclidean-time decay for the concrete free field. It is not `HKTheory.hasMassGap`, which quantifies spatially separated local observable correlations. That latter theorem still needs the analytic spatial-clustering bridge. No generic Schwartz OS quotient construction should be resumed. The existing private historical vacuum-uniqueness theorem was already retired using weak mixing, so merely repackaging uniqueness is a lower-value next target. A GNS representation identification is a distinct possible route, not included in this proposal.
