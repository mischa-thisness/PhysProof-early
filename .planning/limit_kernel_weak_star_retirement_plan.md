# `mathlib_debt_limit_kernel_weak_star` retirement plan

**Stream**: C iter 15 (s346, 2026-04-28)
**File**: `PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean`
**Status**: PARTIAL (Tier 3 — structural typing landed)

## Iter-15 outcome

Per the iter-11 / iter-13 / iter-14 template, the conclusion of
`mathlib_debt_limit_kernel_weak_star` is now structurally typed via a
named `def LimitKernelWeakStarProperty : Prop`. The axiom returns this
property; the existential conclusion is otherwise unchanged.

Path β projections built on the property:

| Projection | Type | Source |
|------------|------|--------|
| `kernel` | `EuclideanSpace ℝ (Fin (4·2)) → ℝ` | `h.choose` |
| `representation` | `∀ f, schwinger_limit … 2 f = ∫ p, h.kernel p · f p` | `h.choose_spec.1` |
| `decay_bound` | `∀ x y, |h.kernel (combinePoints x y)| ≤ Cinf · exp(-Δ₀ · |x 0 - y 0|)` | `h.choose_spec.2` |
| `decay_bound_at` | pointwise specialisation | `h.decay_bound x y` |
| `kernel_bounded_at_coincident` | `|h.kernel (combinePoints x y)| ≤ Cinf` for `x 0 = y 0` | combines decay + `exp(-0) = 1` |
| `gap_pos` | `0 < Δ₀` | input `hΔ₀` |
| `bound_pos` | `0 < Cinf` | input `hCinf` |
| `exists_kernel_with_gap` | tuple shape consumed by `InfiniteVolumeLimitData.limit_hasMassGap` | composition |

**Net axiom count change**: 0 (kept the axiom; no decomposition).
**Build status**: PASS — `lake build` clean for the file.
**Bridge check**: `constructInfiniteVolumeLimit` continues to build via
`obtain` on the property — the `def` unfolds definitionally to the
existential, preserving the consumer's destructuring pattern.

## Mathematical content

The unit ball of `L^∞(ℝ⁸, w)` with weight `w(x,y) = exp(-Δ₀ · |x 0 - y 0|)`
is weak-* compact (Banach-Alaoglu). The family `{K_L}_L` lies in this
ball (uniform `Cinf` bound), so a subsequence converges weak-* to some
`Kinf` with `‖Kinf‖_w ≤ Cinf`. Since `f ↦ ∫ K_L · f` converges
pointwise on test functions (via `hdec`) and the limit is linear+
bounded, `Kinf` represents `schwinger_limit … 2`.

References:
- Reed & Simon, *Methods of Modern Mathematical Physics, Vol. I*, §IV.5
- Bogachev, *Measure Theory, Vol. II*, §6
- Glimm & Jaffe, *Quantum Physics*, Ch. 18.2

## Retirement path (Tier 1 future)

When Mathlib gains:

1. **Weighted-`L^∞` Banach-Alaoglu** — `Mathlib.Analysis.NormedSpace.WeakDual`
   provides `WeakDual` topology on `L^∞` but does not specialise to
   weighted norms `‖f‖_w := esssup |f · w⁻¹|`.
2. **Schwartz-class density on weighted L^∞ duals** — required for the
   pointwise-convergence-on-test-functions → weak-* limit step.
3. **Bochner integral as a continuous functional on weighted L^∞** —
   currently Mathlib has the unweighted version; the weighted version
   needs the appropriate measure-theoretic plumbing.

The path α (full retirement) requires roughly 2,000-3,000 lines of
weighted-L^∞ infrastructure. The iter-15 structural typing is the
correct mid-step: kernel-checkable property surface that survives the
eventual axiom retirement without consumer modification.

## Why iter-15 cannot retire fully

Same reason as iter-11 (`os_reconstruction_with_mass_gap_and_nontriviality_axiom`):
the axiom's content is a multi-step measure-theoretic construction
(weak-* compactness + dense pointwise convergence + bounded-functional
limit), and no sorry-free witness exists in Mathlib for *any* of the
three components in the *weighted* setting. Structural typing (named
`def`) is achievable; sorry-free proof is not.

## Cross-references

| Iter | Axiom / target | File | Pattern |
|------|----------------|------|---------|
| iter-6 | `wightman_reconstruction_antiunitary_axiom` | `CPTTheorem.lean` | `WightmanReconstructionAntiunitaryProperty` |
| iter-7 | `bargmann_hall_wightman_extension_axiom` | `CPTTheorem.lean` | retired (Tier 1 — no axiom needed) |
| iter-8 | `wightman_forward_tube_axiom` | `CPTTheorem.lean` | `WightmanForwardTubeProperty` |
| iter-11 | `os_reconstruction_with_mass_gap_and_nontriviality_axiom` | `Reconstruction.lean` | `OSReconstructionWithMassGapProperty` |
| iter-12 | `stones_bijection_nontrivial` | `StonesTheorem.lean` | `StonesBijectionNontrivialProperty` |
| iter-13 | `borchers_wightman_hk_net` + `borchers_wightman_hk_gap_transfer` | `HaagKastler.lean` | `BorchersWightmanHKNetProperty` |
| iter-14 | `cubitt_perez_wolf_encoding` triple | `SpectralGapUndecidability.lean` | `CubittPerezWolfEncodingProperty` |
| **iter-15** | **`mathlib_debt_limit_kernel_weak_star`** | **`ThermodynamicLimit.lean`** | **`LimitKernelWeakStarProperty`** |

Eight structural-typing instances now form a coherent campaign. The
"the verification IS the work at this depth" observation from
heartbeat 133 holds: Tier 3 is the predictable outcome for axioms whose
mathematical content is specifically a Mathlib gap with no current
sorry-free witness path.
