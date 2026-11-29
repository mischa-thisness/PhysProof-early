---
name: cylindrical-l3-landed
description: "s850 (2026-08-17) — charter Layer 3 entry point PhysProof/Analysis/Measure/Cylindrical.lean landed (fdeac65dd): CylindricalMeasure = marginals + ONE linear-consistency law; Minlos = one axiom (existence only, bochner-compatible nuclearity); next slices Gaussian-from-covariance, charFn positive-definiteness, Schwartz nuclearity"
metadata:
  type: project
---

**2026-08-17, s850 (second seat), prop-2026-08-17-001 approved + executed.**
`PhysProof/Analysis/Measure/Cylindrical.lean` (commit fdeac65dd) is the
charter Layer 3 entry point.

**Design decisions (why, so the next slice does not relitigate):**
- `CylindricalMeasure E` = `marginal n f : Measure (Fin n → ℝ)` for every
  `f : Fin n → E`, all probability, + ONE field `consistent` under every real
  matrix (`marginal (M·f) = (marginal f).map M.mulVec`). NOT Mathlib's
  `Finset E`-indexed `IsProjectiveMeasureFamily`: restriction-only projectivity
  makes Minlos FALSE (⊗ N(0,1) is projective, no measure on E′ has those
  marginals); the linear law is what a genuine `ofMeasure ν` satisfies. A
  bridge lemma to `IsProjectiveMeasureFamily` is a fine follow-up, not needed.
- `charFn` is DEFINED from the 1-dim marginal (`∫ exp(i t₀) d(marginal 1 f)`),
  so no Bochner theorem is needed anywhere in the file. Local Mathlib
  (v4.30.0-rc1, 2026-04-04) has NO Bochner, NO general Kolmogorov extension
  (only `projectiveFamilyContent`, `infinitePi`, Ionescu–Tulcea), NO
  `MeasurableSpace` on `WeakDual`.
- Cylinder σ-algebra: global `instance WeakDual.cylinderMeasurableSpace :
  MeasurableSpace (WeakDual ℝ E) := ⨆ f, comap (ω ↦ ω f)`. Watch for a future
  Mathlib instance (diamond) at every Mathlib bump.
- Nuclearity (`Seminorm.IsHilbertian/innerProd/IsOrthonormalSeq/
  IsHilbertSchmidtEmbedding`, `IsHilbertNuclear`) is VERBATIM the
  Douglas–Hoback `bochner` repo (Minlos/NuclearSpace.lean) — root-namespaced on
  `Seminorm` deliberately, so porting their `minlos_theorem` (~8.3k LOC incl.
  Bochner ~4k + kolmogorov_extension4 residual ~0.6k, Mathlib v4.33.0-rc1) is a
  type bridge. Prior-art scratch copies were fetched to the scratchpad only.
- ONE axiom `minlos_extension_axiom` (existence only, weaker than bochner's ∃!),
  registered in `mathlibDebtItems`, stratification L2, charter §4.3 docstring
  naming Kolmogorov.lean + Minlos.lean as retirement targets.

**Measured:** full build 8688 clean; `#print axioms` on charFn_zero /
charFn_ofMeasure / ofMeasure_eq_of_extends / diracZero / ofMeasure /
WeakDual.measurable_eval = kernel three; honesty silent 0; orphan-check clean.

**Verified extension source (durable):** `~/.claude/plans/cylindrical-merged-verified.lean`
(499 lines, judge-elaborated against local Mathlib: 0 errors, 1 sorry) — Gaussian
cylindrical family via `multivariateGaussian` (projectivity FREE from
`measurePreserving_restrict₂_multivariateGaussian`, `charFun_multivariateGaussian`),
Kolmogorov Carathéodory glue `exists_isProjectiveLimit_of_isSigmaSubadditive`
(genuine; only `projectiveFamilyContent_isSigmaSubadditive_real` is the KE4 sorry),
σ-algebra lemmas (`cylinderMeasurableSpace_eq_comap`, `generateFrom_dualCylinders`).
Adaptation deltas to the landed API: `family J` (Finset) ↦ `marginal n f` (Fin/matrix);
`exp (x * I)` ↦ `exp (I * x)` (mul_comm). Judge verdict on the landed axiom: KEEP.

**Next slices (in order):** (1) Gaussian cylindrical measure from a covariance
form `C : E → E → ℝ` via `ProbabilityTheory.multivariateGaussian` — needs the
linear-pushforward lemma `(multivariateGaussian 0 S).map M = multivariateGaussian
0 (M S Mᵀ)` (charFun ext on EuclideanSpace; ~60–80 LOC) — this is the Layer-4
bridge into `FunctionalIntegral/GaussianMeasure.lean` (EXTEND, don't duplicate);
(2) `charFn` positive-definite + hermitian (theorem of this setup, ~80 LOC);
(3) `IsHilbertNuclear (SchwartzSpace n)` as its own charter axiom/brick
(gaussian-field's Hermite route ~8k); (4) uniqueness of the Minlos extension on
the cylinder σ-algebra (π-system + `Measure.ext_of_charFun` in finite dims).

Related: [[inhouse-grep-before-mathlib]] (the same day's lesson),
[[in_house_construction]], [[unread-surface-two-failures]].
