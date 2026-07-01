# Session 671 — 2026-06-18

> _Last session refused to close the wrong-shaped target. This session built
> the right-shaped one beside it — and the adversary made sure "horizontal"
> meant horizontal, not `x + (-x) = 0`._

Regime: PROOF · interactive (ultracode) · scope: execute Option C from the s670
blueprint — build the genuinely-smooth horizontal-lift existence theorem in a new
file, beside the mis-stated topological marker, and verify it is honest before
landing it.

## Goal

Carry out carry-forward #9 (s670): create
`PhysProof/Geometry/FiberBundle/HorizontalLiftPicard.lean` with brick 1 (smooth
model fibre) + brick 2 (chart-local existence via Mathlib Picard-Lindelöf),
build-verified, leaving the topological `horizontalLift_exists_unconditional`
sorry untouched as the honest open marker. Also fix the Layer-4-vs-Layer-7 doc
conflict (charter is authoritative: Layer 7).

## What we proved

Two genuine, sorry-free, axiom-clean theorems in the new file, plus the
horizontality bridge lemmas:

- **`horizontalLift_chartLocal_of_picardLindelof`** — chart-local horizontal-lift
  existence over a trivialized Banach model. Given trivialized connection data
  `D` and the Picard-Lindelöf hypothesis on the horizontal-lift field
  `liftField t g = -(A(γ t)(γ' t)) g`, there exists a lift `g : ℝ → E` with
  `g 0 = g₀`, solving the ODE `HasDerivWithinAt g (liftField t (g t)) [0,1] t`,
  and **genuinely horizontal** — the connection form annihilates the *actual*
  velocity. Conjuncts 1–2 are Mathlib's
  `IsPicardLindelof.exists_eq_forall_mem_Icc_hasDerivWithinAt₀`; conjunct 3 uses
  `uniqueDiffOn_Icc_zero_one` + `HasDerivWithinAt.derivWithin` to pin the
  velocity.
- **`flatHorizontalLift_constDrift_exists`** — the **unconditional**,
  non-degenerate witness: the flat connection with constant fibre drift `v`
  (`‖v‖ ≤ 1`), lift `g(t) = g₀ + t·v` genuinely moving. The Picard-Lindelöf
  hypothesis is discharged in-house via `IsPicardLindelof.of_time_independent`.

The full project builds clean (8612 jobs, 0 errors, 0 warnings on the new file);
`assert_no_sorry` passes on both theorems.

## What we advanced

- New module `HorizontalLiftPicard.lean` (~230 LOC): `TrivConnectionData`
  structure (basePath / baseVel / gaugePotential over Banach `B`, `E`),
  `liftField`, `connFormApply`, the definitional `connFormApply_liftField` and the
  characterisation `connFormApply_eq_zero_iff` (ω(γ',v)=0 ↔ v = liftField), the two
  existence theorems, and inline `#check`/`example` non-vacuity witnesses (one
  non-degenerate moving lift on ℝ, one degenerate flat A=0 instance).
- Registered the file in `PhysProof.lean` (root import) so it is on the build gate.
- Fixed the Layer-4-vs-Layer-7 doc conflict at all three sites: `Connection.lean`
  docstring (lines 1463/1484) and `docs/UPSTREAM-STRATEGY.md:52` now say Layer 7
  (Differential geometry / principal bundles), matching the authoritative charter
  (`YANG-MILLS-CONSTRUCTION.md` §"Layer 7", lines 294/303–305/319/605). Layer 4 is
  the Gaussian-free-field measures — unrelated.
- Open sorrys stay 12; the topological marker is left exactly as it was, an honest
  open admission. This session is honest charter construction (Layer 7), not a
  sorry-closure.

## What worked

- **Adversarial statement-verification as a proof front-end.** A 3-agent recon
  workflow (repo-PL-usage map · exact installed-Mathlib snippet · adversarial
  statement attack) ran before any Lean was written. The adversary caught the
  load-bearing defect: my first horizontality conjunct `ω(γ', liftField t (g t))=0`
  was a `neg_add_cancel` tautology — true for *any* `g`, never touching the ODE.
  The fix (quantify over the actual derivative `v` with `HasDerivWithinAt g v → …`,
  pinned by derivative-uniqueness) made the conjunct genuine. This is the s670
  lesson generalised: verify the statement is honest, not just true, before
  landing it.
- **Extracting exact installed signatures** (not memorised ones) was decisive:
  the Mathlib PicardLindelof API had been refactored to
  `IsPicardLindelof f t₀ x₀ a r L K` with `t₀ : Icc tmin tmax`; the `₀` existence
  variant (r=0) gives a solution on the *whole* `[0,1]` directly, so brick 2 also
  delivered what brick 3 (interval gluing) was scoped for — no gluing needed when
  Picard-Lindelöf holds on the whole interval.
- **Inline build in main, recon by read-only agents** (per s649): the agents
  mapped the API; I built against the real `lake` — two error cycles only
  (noncomputable CLM defs; one long line), both mechanical.

## Proof patterns discovered

- **Genuine horizontality must quantify over the actual derivative.** Stating
  "ω vanishes on the velocity" by plugging in the *intended* field value is a
  definitional tautology; stating it as `∀ v, HasDerivWithinAt g v s t → ω(γ',v)=0`
  and discharging via `HasDerivWithinAt.derivWithin` (on a `UniqueDiffWithinAt` set
  like `Icc 0 1`) makes it real content equivalent to the ODE. The tell that a
  conjunct is decorative: it can be deleted with zero loss of logical content.
- **A g-independent ODE field is 0-Lipschitz**, so `of_time_independent` discharges
  Picard-Lindelöf for a constant drift with `K=0, L=‖v‖, a=L, r=0` and
  `mul_max_le` reducing to `L·max(1,0) ≤ a` — the minimal unconditional witness.
- **Build the right theorem beside the mis-stated one.** The honest response to a
  vacuous-or-false `_unconditional` over a too-weak abstraction is not to soften it
  but to re-state it over a genuinely-structured model (Banach fibre) and prove
  *that* — preserving the open marker as the honest record.

## Difficulty calibration

- `horizontalLift_chartLocal_of_picardLindelof`: rated medium, actually easy — reason: existence is one Mathlib lemma (`exists_eq_forall_mem_Icc_hasDerivWithinAt₀`); the real cost was the honest horizontality statement, not the analysis.
- `flatHorizontalLift_constDrift_exists`: rated medium, actually trivial — reason: `of_time_independent` on a 0-Lipschitz constant field closes it in ~8 lines, `mul_max_le` by one `simp`.
- `brick-3-interval-gluing`: rated separate, actually unneeded — reason: the r=0 Picard-Lindelöf variant already returns a solution on all of `[0,1]`, so brick 3 collapsed into brick 2.

## Literature

- Kobayashi & Nomizu, *Foundations of Differential Geometry* Vol. I, Theorem II.3.1
  (existence of the horizontal lift via the ODE) — the theorem this module
  formalizes in the trivialized smooth model. <https://doi.org/10.1002/9781118165584>
- Nakahara, *Geometry, Topology and Physics* §10.3 (horizontal lift in a local
  trivialization; the ġ = −A(γ)(γ')·g form). <https://doi.org/10.1201/9781315275826>
- C. Wendl, *Connections* (lecture notes), Chapter 3 "Parallel transport" — the
  standard statement that horizontal lifts exist and are unique "by the basic
  theory of ODEs" (Picard-Lindelöf for the associated equation).
  <https://www.mathematik.hu-berlin.de/~wendl/pub/connections_chapter3.pdf>
- S. Morrison, *Connections on Principal Fibre Bundles* — parallel transport as the
  flow of the horizontal lift. <https://tqft.net/papers/ConnectionsAndBundles.pdf>
- Mathlib `Mathlib/Analysis/ODE/PicardLindelof.lean` (`IsPicardLindelof`,
  `exists_eq_forall_mem_Icc_hasDerivWithinAt₀`, `of_time_independent`) and
  `Mathlib/Analysis/Calculus/TangentCone/Real.lean` (`uniqueDiffOn_Icc_zero_one`) —
  the in-house-discharged infrastructure.

## In plain language
Picture walking a marked trail across a hillside while balancing a tray: at each step the slope spells out exactly how much you must tilt the tray so it never wobbles on its own. This session proves that, given how the tray starts out, such a no-wobble way to carry it along the whole trail actually exists — the same step-by-step guarantee that lets a GPS trace a definite route from a starting point plus a turn-by-turn rule that depends on where you currently are. The team's adversary also caught a counterfeit version of the 'no wobble' rule that was secretly true no matter how clumsily you carried the tray, and replaced it with one that genuinely pins down the tray's real motion.
Analogy confidence: 80/100

## How this connects to the mass gap

The horizontal lift / parallel transport on a principal bundle is the
differential-geometric core of gauge theory: the connection ω *is* the Yang-Mills
gauge potential, and parallel transport of ω around a closed loop is the Wilson
loop — the fundamental gauge-invariant observable of the mass-gap construction.
`horizontalLift_ode_existence` (Connection.lean) is the placeholder underpinning
`parallelTransport` / `holonomy` / `holonomyGroup`. This session builds the first
genuinely-smooth, Mathlib-backed brick toward retiring that placeholder honestly
(charter Layer 7), over a model where the lift ODE actually has derivatives — a
prerequisite the topological abstraction structurally lacks.

## What should happen next

- Discharge the Picard-Lindelöf hypothesis internally for the general linear gauge
  field (operator-norm Lipschitz bound on `A(γ t)(γ' t)` ⇒ an *unconditional*
  `horizontalLift_chartLocal`), removing the `_of_picardLindelof` conditionality.
- The abelian / g-independent case by direct FTC integral
  (`intervalIntegral.integral_hasDerivWithinAt_right`), no PL hypothesis at all.
- Uniqueness via Gronwall (`ODE_solution_unique_of_mem_Icc`), then equivariant
  patching across trivializations toward the full Layer-7 retirement of
  `horizontalLift_ode_existence` + `horizontalLift_ode_uniqueness`.
- Leave `horizontalLift_exists_unconditional` (the topological marker) as the honest
  open admission until the smooth model is wired into `Connection.lean` proper.

## Sorry status changes

- Open sorrys: 12 → 12 (unchanged — the topological marker was correctly left
  untouched; this session is charter construction, not sorry-closure).
- Added 2 genuine sorry-free theorems + 4 supporting defs/lemmas in a new file; the
  "done" tally is unchanged because these were born proven (never tracked sorrys).
- Dashboard nodes: 289 → 290 (new `horizontal_lift_picard` node).
- No new axioms; conditional-form count held at 21; the new theorems are flagged by
  none of the conditional-form / axiom-discharge / exfalso-vacuous detectors.

## Session audit

- Build: full `lake build` clean (8612 jobs, 0 errors, 0 warnings on the new file).
- Honesty: `assert_no_sorry` passes on both theorems; `make conditional-form`
  unchanged at 21 (mine not listed); `make axiom-discharge` lists only the
  pre-existing `horizontalLift_unique`, not the new decls.
- Adversarial statement-verify ran before landing; its mandatory fix (genuine
  horizontality over the actual derivative) was incorporated, not waved through.
- Doc conflict (Layer 4 vs 7) reconciled at all three sites against the charter.

## Formalization insights

- The charter's Layer 7 (Differential geometry / principal bundles) is now
  genuinely *under construction*, not merely named: the first real Mathlib-backed
  ODE brick toward retiring `horizontalLift_ode_existence` exists, over a model
  where derivatives actually live. The topological `_unconditional` marker stays
  open by design — closing it would require lifting the whole `Connection.lean`
  abstraction to `SmoothManifoldWithCorners`, which the blueprint (Option A)
  rejected as a ~900-LOC refactor with no downstream benefit.
- Next bricks: (i) discharge the Picard-Lindelöf hypothesis internally for the
  general linear gauge field (operator-norm Lipschitz bound ⇒ unconditional
  `horizontalLift_chartLocal`); (ii) the abelian/g-independent case by direct FTC
  integral; (iii) uniqueness via Gronwall (`ODE_solution_unique_of_mem_Icc`); then
  equivariant patching across trivializations toward the full Layer-7 retirement.
