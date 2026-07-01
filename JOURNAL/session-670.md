# Session 670 — 2026-06-18

> _The bravest thing the new gate did was not let me close the target —
> it made me look long enough to see the target was the wrong shape._

Regime: PROOF · interactive · scope: dogfood the never-give-up rebuild — run the
loop on the most-neglected target `horizontalLift_exists_unconditional`, make the
first genuine attempt it has ever had, and follow the evidence.

## Goal

Run the freshly-rebuilt effort loop on `horizontalLift_exists_unconditional` (the
target the rot detector named "most neglected, NEVER genuinely attempted") and
either advance it or learn precisely why it resists — with a *genuine* attempt,
not another postmortem re-read.

## What we proved

No new closed theorem — and that is the honest outcome. The genuine attempt
(brute-force tactic sweep, the first this target has had in 3 prior sessions of
recon/postmortem/verification bails) plus a 3-agent Mathlib + architecture recon
established that the target as stated is *not honestly closeable*: it is
vacuous-or-false over an arbitrary topological bundle. That is a
statement-verification result, not a proof.

## What we advanced

- Ran the first genuine proof attempt this target has ever had: the full 19-tactic `brute-prove.py` sweep (each its own `lake build`, ~96s) — none closed `∃ hp : HorizontalPath ω γ, hp.lift 0 = p₀`, exactly as an existence-of-a-structure goal demands.
- Established (3-agent recon) that the topological `_unconditional` statement is mis-formed: `ConnectionForm.form` is valued in `LieAlgebraOf G = {coords : ℕ → ℝ}` (no bracket/norm/vector space) and `pathVelocity_coords` is `Classical.choose`-opaque with a witness that can be identically zero — so the conclusion is trivially satisfiable in some models and out of reach in others.
- Mapped Mathlib's ODE-existence API precisely: `IsPicardLindelof.of_contDiffAt_one` → `exists_eq_forall_mem_Icc_hasDerivWithinAt`, Gronwall uniqueness, manifold integral curves — all needing `NormedSpace`+`CompleteSpace`+C¹; confirmed NO Lie-group/exp-map shortcut exists.
- Located the architectural decision (Option C): a NEW theorem `horizontalLift_exists_smooth` over a genuinely smooth model, blast-radius-contained to `Connection.lean`, leaving the topological marker as the honest open admission it is meant to be.
- Wrote the validated build blueprint `META/horizontal-lift-ode-blueprint.md` (brick sequence, Mathlib decls, the Layer-4-vs-Layer-7 doc-conflict flag).

## What worked

- The rebuilt loop did exactly its job: it refused to let the target keep hiding behind bail-attempts, forced a genuine attempt, and the genuine attempt is what surfaced the statement bug — the prior three sessions never ran the sweep and so never had to confront the shape of the goal.
- Read-only recon agents on `Explore` (no worktree) returned exact Mathlib decl names + signatures and the precise `ConnectionForm`/`pathVelocity_coords` types, which grounded the architectural call instead of guessing.
- Independently confirming the load-bearing facts (the opaque-zero velocity witness, the single axiom call-site, the contained blast radius) before committing to a build path prevented a ~900-LOC typeclass refactor down the wrong road (Option A).

## Proof patterns discovered

- A theorem can be "blocked" for a deeper reason than missing infrastructure: its *statement* can be satisfiable-or-false depending on the model, so that closing it at all would be vacuous — the Statement Verification Protocol's vacuity + type-constraint checks catch this only if you actually instantiate the conclusion, which the brute sweep effectively forced.
- The honest move against a mis-stated `_unconditional` target is not to close it but to build the genuinely-stated theorem beside it (Option C), preserving the open marker as the honest record that the original abstraction never carried the analytic content.

## Difficulty calibration

- `horizontalLift_exists_unconditional`: rated "charter Layer 4, ~600 LOC ODE theory" (per its docstring), actually a deeper architectural problem — the charter files it under Layer 7, AND the target is mis-stated, so the real work is "design a smooth-bundle model + a new theorem", not "prove an ODE lemma in place." Recalibrated: harder and differently-shaped than billed.

## Literature

- Kobayashi & Nomizu, *Foundations of Differential Geometry* Vol. I, Thm II.3.1
  (the horizontal-lift ODE-existence step) — the genuine theorem Option C will
  formalize; the docstring already cites it.
- Mathlib (2024–2025) `Mathlib/Analysis/ODE/PicardLindelof.lean` (`IsPicardLindelof`,
  `IsPicardLindelof.of_contDiffAt_one`, `exists_eq_forall_mem_Icc_hasDerivWithinAt`)
  and `Mathlib/Geometry/Manifold/IntegralCurve/ExistUnique.lean`
  (`exists_isMIntegralCurveAt_of_contMDiffAt`) — the existence API and its
  `NormedSpace`+`CompleteSpace`+C¹ hypotheses.

## Formalization insights

- `LieAlgebraOf G = { coords : ℕ → ℝ }` and `TangentData = { basePoint, coords : ℕ → ℝ }`
  are coordinate-only placeholders with no algebraic/analytic structure; any ODE
  theory needs them re-typed as a real `NormedSpace`/`TangentSpace I` before
  Mathlib applies.
- `PrincipalBundle.Trivialization` is a single GLOBAL homeomorphism (no local
  atlas), so chart-patching (Option B) is blocked until atlas data is added —
  which is why the clean route (Option C) builds a fresh smooth model rather than
  retrofitting the existing bundle.

## In plain language
Imagine being handed a task to prove you can always trace a continuous route across a map, then discovering the "map" is a blank sheet listing only place-names — no roads, distances, or scale. With so little pinned down, the task is trivially "done" under one reading (point anywhere and call it a route) and flatly impossible under another, so no honest answer exists at all. The standard route-finding tools also need a properly surveyed map to grip, and this sheet gives them nothing to work with. The session's real result was catching that the question itself was under-specified, and choosing to draft a fully surveyed map beside it rather than pretend the blank one could be solved.
Analogy confidence: 78/100

## How this connects to the mass gap

The horizontal-lift / parallel-transport / holonomy stack is the geometric spine
under Wilson loops and the continuum gauge theory that the Yang-Mills construction
ultimately needs. Getting an honest ODE-existence theorem (Option C) is a real
brick of that spine — and learning that the current topological scaffolding can't
carry it is exactly the kind of architectural truth the charter's in-house
construction commitment is meant to surface early rather than late.

## What should happen next

- Fresh session: start Option C — `PhysProof/Geometry/FiberBundle/HorizontalLiftPicard.lean`,
  brick 1 (smooth model fiber) + brick 2 (chart-local existence via
  `IsPicardLindelof.of_contDiffAt_one`), build-verified. Follow `META/horizontal-lift-ode-blueprint.md`.
- Fix the Layer-4-vs-Layer-7 doc conflict (charter is authoritative: Layer 7).
- Consider whether `horizontalLift_exists_unconditional` should be re-stated with
  smooth hypotheses or formally tagged as a permanent honest marker.

## Sorry status changes

- No sorry closed or introduced. `horizontalLift_exists_unconditional` gained its
  first genuine attempts (19 `brute:` builds + a POSTMORTEM) on record — rot
  status moved from "NEVER attempted" to attempted; the most-neglected pointer
  rotated to `haagKastler_is_lcqft_on_minkowski_unconditional`. Open: 12. Done: 677.

## Session audit

Dogfood + recon session: ran `make session` (670), the genuine brute sweep
(reverted byte-clean), a 3-agent read-only recon, and produced the blueprint. No
`.lean` changed (the sweep reverts), so no build regression. The loop behaved as
designed end to end: surfaced the neglected target, forced a genuine attempt, and
the attempt produced a real finding instead of a bail.
