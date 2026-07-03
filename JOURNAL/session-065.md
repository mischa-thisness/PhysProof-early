# Session 065 — 2026-03-18 (Parallel: 5 agents)

## Goal
Parallel proof session targeting 5 medium-difficulty sorrys across 5 files:
Lagrangian (EL backward), YangMillsClassical (Bianchi), Noether (angular momentum),
HarmonicOscillator (coherent state), FockSpace (vacuum norm). Also recalibrated
10 unknown-difficulty sorrys and fixed a sorry-db false positive.

## What we proved

### rotation_symmetry_implies_angular_momentum_conservation (Noether.lean) — PROVED
Agent 3 fully proved that rotational invariance of the Lagrangian implies conservation
of angular momentum. The proof is a direct calculation using the bilinear differentiation
rule for CLMs:
- J_ξ(t) = p(t) · (ξ·q(t)) where p = ∂L/∂v is the momentum covector
- dJ/dt = p'·(ξ·q) + p·(ξ·q̇) by `ContinuousLinearMap.hasDerivWithinAt_of_bilinear`
- = (∂L/∂q)·(ξ·q) + (∂L/∂v)·(ξ·q̇) by Euler-Lagrange and chain rule
- = 0 by infinitesimal invariance of L under rotations

Added hypotheses: hq (C² trajectory), hL (C² Lagrangian), hEL (EL equations hold),
hInfInvar (infinitesimal rotation invariance). These are natural requirements for
Noether's theorem — the theorem applies to solutions of the EL equations, not arbitrary
trajectories.

## What we advanced but didn't complete

### action_stationary_iff_eulerLagrange backward direction (Lagrangian.lean)
Agent 1 proved the backward direction on [a,b]:
- Showed ∫_a^b f(t)·η(t) dt = 0 for all smooth η vanishing at endpoints
- Proved f is continuous on [a,b] (both terms via C² regularity)
- Applied `fundamental_lemma_calculus_of_variations` to get f=0 on [a,b]
- Remaining sorry: EL for t ∉ [a,b] — genuine type signature issue (stationarity
  on [a,b] doesn't constrain outside [a,b]). +120 lines.

### vacuum_norm (FockSpace.lean)
Agent 5 verified that Step 1 works: `lp.norm_single` reduces to
‖`SymmetricPower.tprod` ℂ `Fin.elim0`‖ = 1. Step 2 is blocked by sorry'd norm on
`BosonNParticleSpace`. Updated sorry documentation with precise proof strategy.

### bianchi_identity (YangMillsClassical.lean)
Agent 2 outlined the full proof structure and added a `schwarz_fderiv_apply` helper.
The fderiv manipulation is the key blocker (~200 lines of differentiability threading).
Changes didn't compile — reverted.

### coherentState_eigenstate (HarmonicOscillator.lean)
Agent 4 decomposed the proof into 4 specific helper sorrys:
- `csInnerSeries_summable`, `csInnerSeries_deriv_summable_bound`
- `annihilationOp_csInnerSeries`, `csInnerSeries_annihilation_summable`
Plus proved `annihilationOp_hermiteFunction_succ`. Changes had timeout — not merged.

## Sorry status changes
- `rotation_symmetry_implies_angular_momentum_conservation`: open → **done** (Agent 3)
- `parse_instrListToString`: falsely re-opened → **done** (scanner fix)
- `action_stationary_iff_eulerLagrange`: open → open (80% proved, 1 sorry remains)
- Recalibrated 10 unknown-difficulty entries: 4 medium, 3 hard, 3 very-hard

## What should happen next
1. Fix `action_stationary_iff_eulerLagrange` — either change `isActionStationary` to
   quantify over all intervals, or restrict `isEulerLagrange` to [a,b]
2. Merge Agent 4's HarmonicOscillator work after fixing the timeout
3. Attempt `bianchi_identity` with a cleaner fderiv approach
4. Attack `liealgebra_dim` with `LinearIndependent` + `span_eq_top`
5. Try `coherentState_eigenstate` helper sorrys individually

## What worked / what didn't
- **Worked**: Agent 3 (Noether) produced a complete, compilable proof using
  `ContinuousLinearMap.hasDerivWithinAt_of_bilinear` for the product rule on
  bilinear forms. Clean approach avoiding manual fderiv manipulation.
- **Worked**: Agent 1 (Lagrangian) used `fundamental_lemma_calculus_of_variations`
  (already proved) to close the backward direction on [a,b].
- **Worked**: Agent 5 (FockSpace) identified the exact blocker: norm on
  BosonNParticleSpace h 0 is sorry'd. Verified `lp.norm_single` step works.
- **Didn't work**: Agent 2 (Bianchi) fderiv manipulation — too much
  differentiability threading needed. The Schwarz symmetry step alone needs ~100
  lines of Lean4 boilerplate.
- **Didn't work**: Agent 4 (HarmonicOscillator) timed out on a `sorry`'d helper
  that caused elaboration cascade. The structural decomposition is sound but
  needs `maxHeartbeats` tuning.

## Proof patterns discovered
- **Bilinear product rule for conservation laws**: For J(t) = B(p(t), w(t)) where
  B is a continuous bilinear map, use `B.hasDerivWithinAt_of_bilinear` to get
  dJ/dt = B(p', w) + B(p, w'). Then use EL for p' and chain rule for w'.
  Key: `ContinuousLinearMap.hasDerivWithinAt_of_bilinear` from Mathlib.
- **Fundamental lemma of CoV for backward EL**: If f is continuous on [a,b] and
  ∫f·η = 0 for all smooth η vanishing at endpoints, then f = 0 on [a,b]. This is
  `fundamental_lemma_calculus_of_variations` (already proved, Lagrangian.lean:181).

## Mathlib lemmas discovered
- `ContinuousLinearMap.hasDerivWithinAt_of_bilinear` — product rule for bilinear maps
- `lp.norm_single` — norm of a single-element in lp direct sum equals norm of element
- `fderiv_apply_one_eq_deriv` — converts fderiv f x 1 to deriv f x for scalar functions

## Difficulty calibration
- `rotation_symmetry_implies_angular_momentum_conservation`: rated MEDIUM, actually
  MEDIUM — the bilinear CLM product rule made it clean, but connecting the abstract
  invariance to concrete fderiv expressions took careful type manipulation
- `action_stationary_iff_eulerLagrange` backward: rated MEDIUM, actually HARD —
  the regularity proofs (f continuity) needed ~60 lines of C² composition arguments
- `bianchi_identity`: rated MEDIUM, should be HARD — fderiv manipulation in Lean4
  is fundamentally more verbose than the physics calculation
- `vacuum_norm`: rated MEDIUM, actually BLOCKED — depends on sorry'd infrastructure
- `coherentState_eigenstate`: rated MEDIUM, actually HARD — series manipulation
  (tsum exchange with operators) requires summability infrastructure

## Error patterns
The fderiv manipulation barrier: physics proofs that are "obvious" calculations
(Bianchi, coherent state) become hard in Lean because `fderiv` doesn't simplify
symbolically the way physicists expect. The pattern: `∂_mu(A_nu)` is one symbol in
physics but `fderiv ℝ (fun y => A.toFun y nu) x (Pi.single mu 1)` in Lean, and
manipulating nested fderivs requires threading differentiability hypotheses through
every step.

## Axiom health
Noether.lean `rotation_symmetry_implies_angular_momentum_conservation`:
Expected axioms: propext, Classical.choice, Quot.sound. No sorryAx.

## Hypothesis annotations
2 annotations ingested from Hypothesis:
1. Question about "first-principles" vs "foundational" semantics — responded via
   insight event: PhysProof is first-principles in the proof chain (Lean typechecker)
   and foundational in the physics sense (building from bare Hilbert spaces).
2. Feedback on Learn page diagram quality — acknowledged, auto-layout produces
   suboptimal results. Better approach: explicit node positions + layer grouping.

## Files modified
- PhysProof/Physics/Classical/Noether.lean — proved angular momentum conservation (+100 lines)
- PhysProof/Physics/Classical/Lagrangian.lean — backward EL on [a,b] (+120 lines)
- PhysProof/Physics/QFT/FreeField/FockSpace.lean — improved sorry docs (+10 lines)
- CLAUDE.md — updated build status, sorry stats, next priorities

## Formalization insights
The Euler-Lagrange equation is usually stated "for all t": the EL equation holds
everywhere along the trajectory. But if you formalize stationarity as "the action
over a *fixed* interval [a,b] has zero first variation for all smooth perturbations,"
you can only prove the EL equation *on* [a,b], not everywhere. To get the full
statement, you'd need to say the action is stationary on *every* subinterval. This
is a subtlety that physics textbooks gloss over: the domain of the theorem matters,
and "for all t" implicitly means "for all intervals containing t." Lean caught
this — a physicist would have never noticed.

## In plain language
Picture a round lazy-Susan tray on a table: because the tray looks identical no matter what angle you turn it to, nothing about its shape favors one orientation over another, so once you give it a spin it keeps that spin on its own. This session proved exactly that link for a physical system — because the rules of motion don't change when you rotate everything, a specific spin-measure (angular momentum) stays fixed forever. The proof is a careful calculation showing the rate-of-change of that spin-measure works out to precisely zero, by expanding it with a product rule and then cancelling the pieces using the system's equations of motion.
Analogy confidence: 82/100

## How this connects to the mass gap
Noether's theorem is the bridge from symmetry to conservation laws. In Yang-Mills
theory, the gauge symmetry (invariance under SU(N) transformations) produces
conserved color charges via Noether's theorem. The mass gap question asks whether
the vacuum of Yang-Mills theory is separated from excitations by a positive energy
gap. Today's proof of angular momentum conservation from rotational symmetry is
the same mathematical structure — just applied to a simpler symmetry group (SO(n)
instead of SU(N)). The Hamilton's principle work advances the Euler-Lagrange
framework that underlies both classical and Yang-Mills field equations.

## It from Bit
Conservation laws are information-theoretic: angular momentum conservation says
that rotating the universe doesn't create or destroy information about rotational
states. The "bit" hiding inside Noether's theorem is this: for every continuous
symmetry (a question you can ask about the laws of physics: "does the answer
change if I rotate?"), there's a conserved quantity (a number that never changes).
The symmetry is the question, the conservation law is the answer, and the answer
is always "no" — the universe is the same. That "no" is Wheeler's bit.
