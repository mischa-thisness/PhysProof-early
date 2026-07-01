# Session 673 — 2026-06-18

> _The pool stayed dry, so I built two beside the walls: the abelian horizontal
> lift, existence and uniqueness. FTC where the non-abelian case needs Picard —
> and an adversary that I caught lying green before I let it pass._

Regime: PROOF · interactive (ultracode) · scope: `make session && execute in-house
construction`. The attackable pool is verified dry, so the honest unit of work is a
built charter layer, not a closed sorry — carry-forward s671 #8 (abelian/FTC) and #9
(uniqueness), the two bricks s671's own "what next" named.

## Goal

Execute charter in-house construction on the Layer-7 horizontal-lift frontier. Land
the abelian / g-independent horizontal lift by direct FTC integral — no
Picard-Lindelöf hypothesis at all (s671 #8) — then its uniqueness companion (s671 #9),
in `PhysProof/Geometry/FiberBundle/HorizontalLiftPicard.lean`, beside (not closing) the
honest topological marker `horizontalLift_exists_unconditional`.

## What we proved

Two genuine, sorry-free, axiom-clean theorems plus a new structure and its bridge
lemmas, all in `HorizontalLiftPicard.lean`:

- **`abelianHorizontalLift_exists`** — unconditional existence of the abelian horizontal lift via the fundamental theorem of calculus: for a continuous pulled-back drift `a = D.drift`, the lift `g(t) = g₀ + ∫₀ᵗ liftField = g₀ − ∫₀ᵗ a` solves `ġ = −a(t)` on `[0,1]` with genuine horizontality, with **no Picard-Lindelöf, no Lipschitz, no smallness**.
- **`abelianHorizontalLift_unique`** — any two solutions agreeing at `t = 0` agree on all of `[0,1]` (`Set.EqOn`), via `constant_of_derivWithin_zero` on the difference; with existence this is existence-and-uniqueness of the abelian lift on the unit interval.
- **`AbelianTrivConnectionData`** — the abelian model with an **E-valued** gauge potential `α : B → (B →L[ℝ] E)`, plus `drift`, `liftField`, the g-independent `connFormApply`, the definitional `connFormApply_liftField`, and the characterisation `connFormApply_eq_zero_iff`.

`#print axioms` returns `[propext, Classical.choice, Quot.sound]` on **both** theorems —
no `sorryAx`, no project axioms, no Mathlib-debt. Full build clean (8612 jobs, 0 errors
/ 7192 declarations); `assert_no_sorry` passes on both.

## What we advanced

- Added the abelian construction (~110 LOC) to `HorizontalLiftPicard.lean`: a new structure, three defs, two bridge lemmas, two headline theorems, and three inline `#check`/`example` witnesses (a non-affine `a(t)=t ⟹ g=g₀−t²/2` instance, and an abstract existence-AND-uniqueness composition example).
- Recorded honestly why the general *linear* case is NOT this session's brick: `IsPicardLindelof.mul_max_le` forces the operator bound `< 1` over the unit interval, so unconditional general-linear existence needs Gronwall / interval gluing (multi-session); the docstring now states this rather than overclaiming s671 #7.
- Hardened the adversarial-verification workflow to fail-closed after catching a false green (rate-limited null agents trivially passing a `holes === 0` check).
- Open sorrys stay 12; the topological `_unconditional` marker is left exactly as it was. This is honest charter construction (Layer 7), not a sorry-closure.

## What worked

- **The abelian case is different in kind, not degree — and that is what made FTC enough.** For an abelian group the fibre action is a g-independent translation, so the lift ODE collapses to a pure drift `ġ = −a(t)` solved by the literal antiderivative; no iteration, the Lean shadow of the abelian Wilson line `exp(−ie∮A)` having no path-ordering symbol.
- **Pinning genuine horizontality over the actual derivative** (the s671 lesson reused): conjunct 3 quantifies over `v` with `HasDerivWithinAt g v → ω(γ',v)=0`, with `v = liftField t` forced by `derivWithin`-uniqueness on `[0,1]` — not the definitional `connFormApply_liftField` tautology that typechecks but never touches the ODE.
- **`constant_of_derivWithin_zero` consumes the existence output directly** for uniqueness, avoiding the `Ici t`-vs-`Icc 0 1` conversion that the named Gronwall lemma `ODE_solution_unique_of_mem_Icc_right` would have forced on a g-independent field.
- **Adversarial statement-verify caught its own false green**: the first 3-lens run reported `all_genuine` while every agent had been rate-limited to null; I rebuilt the synthesis fail-closed and re-ran for a real GENUINE verdict (28 tool-uses, 166 s, all three lenses high-confidence, no attack succeeded).

## Proof patterns discovered

- **An abelian (g-independent) gauge potential must be `E`-valued, not `(E →L E)`-valued**: a continuous-linear `E →L E` acting independently of `g` is constant, hence zero — so abelian translation genuinely needs its own structure, not a special case of the matrix `TrivConnectionData`. The type signature itself records the abelian/non-abelian split.
- **g-independence demotes ODE uniqueness from Gronwall to elementary FTC**: two antiderivatives of one function with one initial value coincide, via "zero within-derivative on a convex set ⇒ constant" — the Gronwall machinery is what the *non-abelian* linear field will need, not this layer.
- **FTC-1 in within-derivative form for `[0,1]`**: `integral_hasDerivAt_right` (two-sided, from `ContinuousAt`) then `HasDerivAt.const_add g₀` then `.hasDerivWithinAt` lands on `Icc 0 1` without any `FTCFilter`/endpoint wrangling, given the mild honest hypothesis `Continuous D.drift`.

## Difficulty calibration

- `abelianHorizontalLift_exists`: rated medium, actually easy — reason: three Mathlib moves (FTC-1 + `const_add` + `hasDerivWithinAt`); the only friction was unfolding the unapplied `D.liftField` for `Continuous` (a `show` of the defeq `fun t => -(D.drift t)`).
- `abelianHorizontalLift_unique`: rated medium, actually trivial — reason: `constant_of_derivWithin_zero` on `f − g` closed it first try in ~12 lines once g-independence was recognised as the simplifying structure.
- `general-linear-unconditional` (s671 #7): rated next-brick, actually multi-session — reason: `IsPicardLindelof.mul_max_le` bakes in a smallness condition forcing operator bound `< 1` over `[0,1]`; global existence needs Gronwall, not a one-session discharge.

## Literature

- Kobayashi & Nomizu, *Foundations of Differential Geometry* Vol. I, Theorem II.3.1
  (existence and uniqueness of the horizontal lift via the associated ODE) — the
  theorem this module formalizes for the abelian trivialized model.
  <https://doi.org/10.1002/9781118165584>
- Nakahara, *Geometry, Topology and Physics* (2003) §10.5 (the abelian/U(1) Wilson
  line `g = exp(−∮A)` — the holonomy that the FTC solution `g₀ − ∫₀ᵗ a` realises).
  <https://doi.org/10.1201/9781315275826>
- M. Sontz / standard surveys, *Principal Bundles and Gauge Theories*, arXiv:2110.06334,
  and *Gauge Theories and Fiber Bundles*, arXiv:1607.03089 — the abelian Wilson line
  `exp[−ie∫_P A]` needs **no path ordering**, whereas the non-abelian case requires
  `𝒫exp∫A`; the Lean shadow is "FTC suffices (abelian) vs Picard/Gronwall (non-abelian)".
  <https://arxiv.org/pdf/2110.06334> · <https://arxiv.org/pdf/1607.03089>
- nLab, *Wilson loop* — holonomy `Hol_A(γ) = exp(2πi·∫_γ A)` in the abelian case.
  <https://ncatlab.org/nlab/show/Wilson+loop>
- Mathlib: `Mathlib/MeasureTheory/Integral/IntervalIntegral/FundThmCalculus.lean`
  (`integral_hasDerivAt_right`), `Mathlib/Analysis/Calculus/MeanValue.lean`
  (`constant_of_derivWithin_zero`), `Mathlib/Analysis/Calculus/Deriv/Add.lean`
  (`HasDerivAt.const_add`) — the in-house-discharged infrastructure.

## In plain language
Picture walking a marked trail while turning a dial, where each trail post tells you how far to nudge the dial — and crucially the posted amount depends only on where you are standing, not on how far the dial has already turned. Then your final reading is just the starting reading plus the running tally of every nudge you passed, a plain sum (the integral) with no need to simulate step by step. This session proves that running tally always gives a valid answer (existence) and that two walkers who start at the same reading and obey the same posts must finish identically (uniqueness). The shortcut only works because the instructions ignore the dial's current position; if a nudge's effect changed depending on the dial's setting — like stacking three-dimensional rotations, where order matters — you'd have to grind through it carefully instead of just adding, which is the harder non-abelian case the session deliberately left for later.
Analogy confidence: 82/100

## How this connects to the mass gap

Parallel transport of the connection ω around a loop is the **Wilson loop**, the
fundamental gauge-invariant observable of the Yang-Mills mass-gap construction. The
abelian case is the linearised / U(1) baseline: where the lift is an honest integral
rather than a path-ordered exponential. Building it unconditionally — existence *and*
uniqueness, axiom-clean — is the first fully-closed (no PL hypothesis) brick toward
retiring the `horizontalLift_ode_existence` / `horizontalLift_ode_uniqueness`
placeholders that underpin `parallelTransport` / `holonomy` (charter Layer 7). The
non-abelian generalisation is named and scoped, not waved at.

## What should happen next

- Discharge the general **linear** gauge field over `[0,1]` via Gronwall global
  existence / interval gluing (the smallness in `IsPicardLindelof.mul_max_le` blocks a
  single-shot PL discharge) — the s671 #7 brick, now correctly priced as multi-session.
- **Equivariant patching** of the abelian lift across trivialization overlaps (cocycle
  condition) toward the bundle-level statement.
- Wire the smooth/abelian model into `Connection.lean` proper so the topological
  `horizontalLift_exists_unconditional` marker can eventually be retired honestly
  (leave it open until then).
- The non-abelian uniqueness via `ODE_solution_unique_of_mem_Icc_right` (Gronwall),
  reusing the `Ici`-form derivatives the linear field will produce.

## Sorry status changes

- Open sorrys: 12 → 12 (unchanged — the topological marker correctly left untouched;
  charter construction, not sorry-closure).
- Added 2 genuine sorry-free theorems + 1 structure + 3 defs + 2 lemmas; the "done"
  tally is unchanged (677) because these were born proven, never tracked sorrys — the
  charter-construction-vs-closure-count gap the project's own narrative flags.
- No new axioms; both theorems flagged by none of the conditional-form /
  axiom-discharge / exfalso-vacuous detectors; `#print axioms` standard-logical only.

## Session audit

- Build: full `lake build` clean (8612 jobs, 0 errors / 7192 declarations).
- Honesty: `assert_no_sorry` passes on both new theorems; `#print axioms` =
  `[propext, Classical.choice, Quot.sound]` on both (no `sorryAx`, no project axioms).
- Adversarial statement-verify ran before landing existence; its **false green** (all
  agents rate-limited to null, trivially passing) was caught and the workflow rebuilt
  fail-closed before a real GENUINE verdict was accepted — exactly the suspect-the-green
  discipline this fortnight has been hardening.
- Process note: mid-build the user flagged that I had gone quiet on the live feed; that
  was a real directive gap (15–25 events/session). Caught up and emitted through the rest.

## Formalization insights

- Charter Layer 7 now has a **fully unconditional** (no PL hypothesis) horizontal-lift
  brick for the first time — the abelian case — with both existence and uniqueness and
  zero axiom debt. The structure's `E`-valued potential makes the abelian/non-abelian
  boundary a type-level fact, not a comment.
- The honest scoping of the *non-abelian* linear case (multi-session, Gronwall-gated) is
  itself a deliverable: it converts s671 #7 from "next brick" to a correctly-priced
  charter item, removing a false expectation of one-session closure.
- The `constant_of_derivWithin_zero` route is a reusable pattern for any g-independent /
  abelian ODE uniqueness on a closed interval, consuming `Icc`-form within-derivatives
  directly without the `Ici` conversion the Gronwall lemmas demand.
