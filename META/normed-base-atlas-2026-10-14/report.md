# Normed-Base Open-Chart Transport Atlas (`NormedBaseAtlas.lean`)

- **Task:** `normed-base-atlas-2026-10-14`
- **Owner:** `Gemini lead`
- **Branch:** `gemini/normed-base-atlas`
- **Base commit (`origin/main`):** `dfdcdf4141ae4d94573de65b72c0f802dff430f4`
- **Authored module:** `PhysProof/Geometry/FiberBundle/NormedBaseAtlas.lean`
- **Source SHA256:** `a06cdb30836469764005fdc98318599d349460797265cc55924e8a67c1e37327`

## Mathematical Scope

This module completes the multi-chart open-domain transport atlas over a general real normed space `E` for the derivative-based Yang–Mills horizontal-lift replacement pipeline (`docs/STATEMENT-REPAIR-PROTOTYPES.md`, YM Construction Charter Layer 7):

1. **`OpenBaseFrameChange`:** Local unitary frame changes between open-chart connections `P, Q : OpenBaseConnection E 𝔸` over the chart overlap `P.domain ∩ Q.domain`, proving local ODE gauge covariance (`OpenBaseFrameChange.horizontal`) and unitary endpoint transport covariance (`OpenBaseFrameChange.transport`) via uniqueness of the chart-local ODE solution (`OpenBaseConnection.horizontal_unique`).
2. **`NormedTransportAtlas`:** Multi-chart unitary fiber bundle transport atlas over a general normed space `E` with open chart domains `U_i ⊆ E`, local trivializations `coord i x : F x ≃ unitary 𝔸`, and overlap gauge laws `u_{ij}(γ(t)) * A_i(γ(t))(γ'(t)) * u_{ij}(γ(t))* - Du_{ij}(γ'(t)) * u_{ij}(γ(t))*`.
3. **`NormedTransportAtlas.ofFrames`:** Canonical gauge-Atlas constructor from a family of `BaseUnitaryFrame E 𝔸` frames restricted to open sets `U_i ⊆ E`, verifying cocycle laws (`transition_refl`, `transition_comp`) and overlap inhomogeneous gauge laws (`BaseUnitaryFrame.transform_gaugeForm_apply`).
4. **Compactness-Based Automatic Subdivision (`NormedTransportAtlas.exists_itinerary`):** Any `BaseIntervalPath E a b` covered by the open domains `U_i` admits a finite chronological chart itinerary `B.Itinerary γ a b` via compactness of `Icc a b` (`IntervalTransportSystem.exists_chain_of_open_cover`).
5. **Global Glued Horizontal Lift Existence, Uniqueness & Time-Reversal:**
   - `NormedTransportAtlas.transport_independent`: Parallel transport is independent of chart assignment and subdivision timestamps.
   - `NormedTransportAtlas.existsUnique_horizontal`: Every covered path admits a unique global horizontal section `f : (t : Icc a b) → F (γ.pos t)` with prescribed initial fiber point `f ⟨a, _⟩ = z`.
   - `NormedTransportAtlas.IsHorizontal.reverse`, `gluedLift_reverse`, `gluedLift_reverse_final`: Reversing a horizontal lift yields the unique horizontal lift along `γ.reverse`, and round-trip transport recovers the initial fiber value (`≍ z`).
6. **`FourDimAtlasExample`:** An inhabited 4D spacetime (`Fin 4 → ℝ`) two-chart noncommutative quaternion (`SU(2) ≅ unitary (Quaternion ℝ)`) bundle over overlapping open half-spaces `x₀ < 3/4` and `x₀ > 1/4` where neither chart contains the curve `t ↦ (t, t², t³, t⁴)` (`no_single_chart`), proving global lift existence/uniqueness (`unique_lift`), seam-switch independence (`seam_switch_independent`), round-trip return (`return_journey`), and the inhomogeneous negative control (`conjugation_alone_wrong_4d`).

## Validation Evidence

- **Command:** `PHYSPROOF_AGENT="Gemini lead" PHYSPROOF_INVESTIGATION_ID="normed-base-atlas-2026-10-14" LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Geometry.FiberBundle.NormedBaseAtlas`
- **Result:** Exit `0` (`Built PhysProof.Geometry.FiberBundle.NormedBaseAtlas (6.3s)`, 8290 jobs, 0 warnings, 0 errors).
- **Guards:** 8 `assert_no_sorry` and 8 `assert_pure_kernel` guards pass; `#print axioms` confirms only `{propext, Classical.choice, Quot.sound}`.

## Integrator Handoff

- Owned paths: `PhysProof/Geometry/FiberBundle/NormedBaseAtlas.lean`, `META/normed-base-atlas-2026-10-14/`.
- Requested integrator action at merge: add `import PhysProof.Geometry.FiberBundle.NormedBaseAtlas` to `PhysProof.lean`.
