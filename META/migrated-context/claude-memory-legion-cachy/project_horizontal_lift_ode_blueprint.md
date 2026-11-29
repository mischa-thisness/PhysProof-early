---
name: project_horizontal_lift_ode_blueprint
description: horizontalLift_exists_unconditional is mis-stated (vacuous-or-false); honest build = Option C new smooth theorem in HorizontalLiftPicard.lean; bricks 1+2 s671, abelian existence/uniqueness s673, holonomy+cocycle patching s674 — all axiom-clean; topological marker STAYS OPEN by design
metadata: 
  node_type: memory
  type: project
  originSessionId: 74a98f42-12f2-49ab-82a5-e7dc4de5b72e
---

**s670 (2026-06-18)** — dogfooded the never-give-up loop on the most-neglected
target `horizontalLift_exists_unconditional` (`Connection.lean:1471`). Ran the
FIRST genuine attempt it ever had (19-tactic `brute-prove.py` sweep — none closed
it) + a 3-agent recon. **Key finding: the target as stated is NOT honestly
closeable — it is vacuous-or-false, not merely hard.** Over an arbitrary
topological bundle, `ConnectionForm.form` is valued in `LieAlgebraOf G =
{coords : ℕ→ℝ}` (no bracket/norm/vector space), `TangentData` is coordinate-only,
and `pathVelocity_coords` is `Classical.choose`-opaque with a witness that can be
identically zero. s252 already called it "provably unprovable in-place." DO NOT
try to close it as stated — that would be vacuous/dishonest.

**Honest build = Option C** (blueprint: `META/horizontal-lift-ode-blueprint.md`):
a NEW theorem `horizontalLift_exists_smooth` in a NEW file
`PhysProof/Geometry/FiberBundle/HorizontalLiftPicard.lean`, over a genuinely
smooth model (G a normed/Banach Lie group; bundle locally G×U), proved from
Mathlib's real Picard-Lindelöf — leaving the topological axiom + `_unconditional`
marker untouched. **Blast radius is contained to Connection.lean** (the axiom
`horizontalLift_ode_existence` has ONE call site, `horizontalLift_exists`; the 6
importers use only the static `ConnectionForm` structure, never transport).

Rejected: Option A (add SmoothManifoldWithCorners to existing bundle — ripples
~900 LOC + 6 importers for zero benefit); Option B (chart-patch — blocked,
`PrincipalBundle.Trivialization` is a single GLOBAL homeomorphism, no atlas).

**Mathlib API to build on:** `IsPicardLindelof.of_contDiffAt_one`
(PicardLindelof.lean:687) → `exists_eq_forall_mem_Icc_hasDerivWithinAt` (:742) for
chart-local existence; Gronwall `ODE_solution_unique_of_mem_Icc` for uniqueness;
manifold integral curves `exists_isMIntegralCurveAt_of_contMDiffAt`
(IntegralCurve/ExistUnique.lean:62, LOCAL only). All need
`NormedSpace`+`CompleteSpace`+C¹. NO Lie-group/exp-map shortcut exists.

**Doc bug:** FIXED s671 — Connection.lean docstring (1463/1484) + UPSTREAM-STRATEGY.md:52
now say Layer 7 (charter `YANG-MILLS-CONSTRUCTION.md` §"Layer 7" lines 294/303-305/319/605
is authoritative; Layer 4 is Gaussian-free-field measures).

**s671 (2026-06-18) — Option C bricks 1+2 LANDED, build-verified, axiom-clean.**
New file `HorizontalLiftPicard.lean` (registered in PhysProof.lean root). Two genuine
theorems + bridge lemmas, full `lake build` clean (8612 jobs):
- `horizontalLift_chartLocal_of_picardLindelof` — chart-local existence over Banach E,
  CONDITIONAL on a `IsPicardLindelof D.liftField ⟨0,_⟩ g₀ a 0 L K` hypothesis (name
  discloses it). liftField t g = -(A(γt)(γ't)) g; connFormApply = ω(b,g)(vb,vg)=vg+A·g.
- `flatHorizontalLift_constDrift_exists` — UNCONDITIONAL, non-degenerate (constant
  drift v, g(t)=g₀+t·v), PL discharged in-house via `of_time_independent`.
- **Mathlib API as actually installed (v4.30.0-rc1):** `IsPicardLindelof f t₀ x₀ a r L K`
  with t₀:Icc tmin tmax (tmin/tmax inferred from t₀). Use
  `hPL.exists_eq_forall_mem_Icc_hasDerivWithinAt₀` (r=0 ⇒ solution on ALL of [0,1], so
  brick 3 gluing UNNEEDED). `of_time_independent` for constant fields. dot-notation works.
- **ADVERSARY CAUGHT (s671 key lesson):** first horizontality conjunct ω(γ',liftField)=0
  was a `neg_add_cancel` TAUTOLOGY (never touched the ODE). Genuine fix: quantify over the
  ACTUAL derivative — `∀v, HasDerivWithinAt g v (Icc 0 1) t → ω(γ',v)=0`, pinned via
  `uniqueDiffOn_Icc_zero_one` + `HasDerivWithinAt.derivWithin`. Tell: a conjunct deletable
  with zero logical loss was never content.
- gotchas: liftField/connFormApply need `noncomputable` (CLM over ℝ); dashboard YAML lines
  ≤100 chars (longLine linter checks comments).

**s673 — abelian existence + uniqueness LANDED** (in `HorizontalLiftPicard.lean`, axiom-clean):
`AbelianTrivConnectionData` (gauge potential is **E-valued** `B→L E`, NOT `E→L E` — a
g-independent `E→L E` would be constant⇒0, so genuinely distinct Layer-7 math, not a matrix
special case). `abelianHorizontalLift_exists` via FTC (`integral_hasDerivAt_right`; NO
Picard/Lipschitz/smallness; horizontality pinned to the ACTUAL derivative per the s671
lesson) + `abelianHorizontalLift_unique` via `constant_of_derivWithin_zero` (FTC uniqueness,
not Gronwall — g-independent).

**s674 — abelian holonomy + cocycle PATCHING LANDED** (equivariant-patching layer, s673
carry-forward #8; all axiom-clean `[propext,choice,Quot.sound]`, file made fully lint-clean):
`holonomy s t := ∫ₛᵗ liftField` (Wilson-line displacement) + `holonomy_add_adjacent`
(path-composition cocycle via `intervalIntegral.integral_add_adjacent_intervals`) +
`abelianHorizontalLift_eq_holonomy` (every solution = `g 0 + hol(0,·)`, via uniqueness vs the
FTC witness) + `transitionHolonomy` + `transitionHolonomy_cocycle` (triple-overlap Čech
1-cocycle θ₁₂+θ₂₃+θ₃₁=0, **automatically a coboundary** of `D↦hol_D` ⇒ NO holonomy
obstruction) + `abelianLift_transition_law` (two lifts differ by initial offset + transition
holonomy). Insight: the Čech cocycle is exact BECAUSE abelian transport has a global
primitive (the Wilson line) — same reason abelian needs no PL where non-abelian (YM) does.
Stays chart-level over a COMMON base path; does NOT do base-chart overlap gluing, marker open.
Lint: replace goal-changing `show` with term-mode/`simp` (linter.style.show flags it).

**Next bricks:** discharge PL internally for the general **linear** gauge field (operator-norm
Lipschitz ⇒ unconditional `horizontalLift_chartLocal`; `mul_max_le` smallness blocks single-shot
PL — needs Gronwall global existence / interval gluing, multi-session); non-abelian uniqueness
via `ODE_solution_unique_of_mem_Icc_right`; then **base-chart overlap gluing** (true bundle
equivariant patching across DIFFERENT base charts, beyond the s674 common-base-path transition
law) → full Layer-7 retirement of `horizontalLift_ode_existence`. The topological
`_unconditional` marker STAYS OPEN by design.

**s674 process note:** #1 ranked target `Wightman_massGap_implies_OS_massGap` was a verified
gameable-existential statement-blocker (trivialOSTheory K=0 closes it from 0<Δ alone, _qft dead;
named referent = in-house WickRotation module, Streater-Wightman §2.4) — same masked-orphan
phantom shape as haagKastler. The attackable pool is verified-dry; charter construction beside
the walls is the honest move (s673 "third door").

See [[project_never_give_up_rebuild_2026_06_18]], [[project_concurrent_committer_main]]
(make end dropped the new file as 'foreign' s671 — had to re-commit + re-push BOTH remotes),
[[feedback_effort_protocol]].
