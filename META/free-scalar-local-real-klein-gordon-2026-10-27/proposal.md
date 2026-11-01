# Proposed actual local-real Klein–Gordon annihilator bridge

Read-only proposal; no successor claim or source. Exact proposed dependency: reviewed signed submission d94ef86eca0565f7b3fbabf2a032e09e4c9b3b2d. One additive leaf PhysProof/Physics/QFT/FreeField/FreeScalarLocalRealKleinGordon.lean plus META/free-scalar-local-real-klein-gordon-2026-10-27. Unassigned/private/noemit/CPU22–23, fresh seats/registry/exact claim, unchanged wrapper/configuration and full retained attempts/review.

## Actual objects and intended statements

Let H be the existing OneParticleSpace m hm, with its unchanged norm, topology and completeness. Bundle the actual massShellRestriction as

    restrictionRealCLM : SchwartzSpace4 →L[ℝ] H

using ScalarField.massShellRestriction_add and massShellRestriction_smul (lines2828 and2862), together with FreeScalarCompactSmearingApproximation.continuous_massShellRestriction. Its action is definitionally the public restriction; no new Fourier transform or measure is introduced.

Define, for v:H,

    realFunctional v : SchwartzSpace4 →L[ℝ] ℝ
    realFunctional v f = (inner ℂ v (massShellRestriction m hm f)).re.

An exact implementation is Complex.reCLM composed with (innerSL ℂ v).restrictScalars ℝ and restrictionRealCLM. Mathlib Analysis/InnerProductSpace/LinearMap.lean:164–176 supplies innerSL and its exact application theorem. This is a genuine continuous real Schwartz functional. Do not identify it definitionally with Mathlib.TemperedDistribution: that pinned alias (Analysis/Distribution/TemperedDistribution.lean:52) uses complex Schwartz tests and complex-linear pointwise-topologized maps. A complexification/alias bridge is outside this leaf and unnecessary for the actual real annihilator argument.

Earn the actual L² identity

    massShellRestriction m hm (PauliJordan.kleinGordon m f) = 0

from PauliJordan.restriction_kleinGordon (PauliJordanWaveEquation.lean:102), which currently states the pointwise massShellRestrictionFn identity, and MemLp.toLp_congr / Lp extensionality. Then earn

    realFunctional v (PauliJordan.kleinGordon m f) = 0.

The differential operator is the existing ∂t²−Σ∂j²+(2πm)²; the normalization remains explicit and no PDE assumption is added.

For the real Hilbert geometry use exactly InnerProductSpace.rclikeToReal ℂ H (Basic.lean:929), reusing the same norm and scalar restriction. State explicitly

    inner ℝ v w = (inner ℂ v w).re

under that chosen realification, using real_inner_eq_re_inner (Basic.lean:944). Keep the instance local and named/guarded if introduced as a declaration; do not install a new global norm or silently substitute an independently inferred L² real inner product.

Define testsIn O : Submodule ℝ SchwartzSpace4 by

    f ∈ testsIn O ↔ Function.support f ⊆ WithLp.ofLp ⁻¹' O.

Zero, real scalar multiples and finite sums preserve this support condition. Define the actual unclosed local real one-particle space as the image

    localReal O := (testsIn O).map restrictionRealCLM.toLinearMap.

This retains actual single real test witnesses; no complex span or unsupported density is used. Earn its exact membership formula and

    v ∈ (localReal O)ᗮ ↔
      ∀ f, Function.support f ⊆ WithLp.ofLp ⁻¹' O → realFunctional v f = 0.

The orthogonal complement is over ℝ with the stated realification. Submodule.mem_orthogonal' (Orthogonal.lean:57) and mem_map give the route. Real symmetry handles orientation explicitly.

Earn equivalence of vanishing on these supported real Schwartz tests and on the compactly supported ones. The reverse direction uses the existing SchwartzCutoffApproximation.cutoff_compact (:79), cutoff_support (:82)/cutoff_support_region (:89), tendsto_cutoff (:232), and continuity of realFunctional. It does not assume a density theorem for tube-local one-particle vectors. This identifies precisely the local test class a future distributional unique-continuation theorem must act on, for arbitrary original Minkowski regions.

Earn the real dual closure criterion

    (localReal V).topologicalClosure ≤ (localReal U).topologicalClosure ↔
      ∀ v:H, (∀ f supported in U, realFunctional v f = 0) →
        (∀ g supported in V, realFunctional v g = 0).

Use Submodule.orthogonal_closure (Orthogonal.lean:202) and orthogonal_orthogonal_eq_closure (Projection/Submodule.lean:87), with the existing complete realified Hilbert space. A specialization U=tubeSequence n, V=separatedBox states the exact remaining finite-tube density criterion. It is an iff criterion, not a proof of either side.

## Nonvacuous controls

Use f0=FreeScalarCompactLocalMode.test (massShellEmbed m hm 0), with its existing compact support, unit-box support and massShell_test_ne_zero. For v0=massShellRestriction f0, prove

    realFunctional v0 f0 = ‖v0‖² > 0.

Thus the actual KG-annihilating real functional is nonzero; the local test and its actual mass-shell vector are not empty witnesses. Also earn the real/complex orthogonality distinction using the same nonzero v0:

    inner ℝ v0 (I • v0) = 0
    inner ℂ v0 (I • v0) ≠ 0.

Mathlib real_inner_I_smul_self (:948) supplies the first, and the complex value is I*‖v0‖². This directly guards against substituting the already earned unrestricted complex-span density theorem for the needed localized real one. Zero-functional and empty-region controls may be included as small explicit checks.

## What this closes and what remains

This constructs the actual real KG distributional functional and proves the precise localized real annihilator/closure interface, including compact test equivalence. It supplies the concrete analytic object and exact unique-continuation statement still required:

    for every n and v, vanishing of realFunctional v on compact real tests
    supported in tubeSequence n implies vanishing on such tests in separatedBox.

That implication is not proved here. Existing chronological diamond inclusion and KG annihilation alone do not entail it; it needs a genuine distributional KG unique-continuation argument and, if used, smooth fixed-endpoint timelike deformation. No Holmgren/Carleman or timelike-envelope theorem was found in the targeted pinned-code scan. A later operator transfer must still derive the fixed norm bound, using actual real one-particle approximation and SegalSmearingStrongContinuity/norm1 unitaries, then the actual local algebra construction. Neither real density nor TubeVacuumApproximation is assumed as an unconditional result. The original uniform-region HK interface, opaque Borchers identification and generic OS remain unchanged.
