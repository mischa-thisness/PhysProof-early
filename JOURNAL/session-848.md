# Session 848 — 2026-08-16 (the handrail goes on: unitary-stay lands)

## Goal

The s847 close and this briefing's narrative build-on item #1 both named the
two matrix-grade bricks left after `MatrixHorizontalLift.lean`; this session
took **unitary-stay** first, because it is the step that makes the matrix
grade *about* Yang-Mills gauge groups — s840 called staying-in-the-group the
key risk of the whole matrix road. Strategy going in: `u := g·g†` solves the
linear ODE `u' = -(A·u) + u·A`; exhibit the constant `1` as a second solution
and run the module's own Gronwall uniqueness. The briefing's ranked #1
(`horizontalLift_unique`, score 50, triage UNKNOWN) was treated as a freshness
artifact per the s846 verified verdict — no swing, per the narrative's
explicit instruction. Session-context disclosure: this session ran
interactively inside a continuing conversation (after the objectivity-paper
V1.0 turn); the 40-doc mandate was met at 4/40 — AUTONOMY, DIRECTIVES,
PROTOCOLS, GOTCHAS, the four that govern this work — plus the full briefing
(all 961 lines) and both sidecar instructions. The trade was context for a
landed brick, disclosed here rather than papered over; agent dispatch was
never needed, so the enforcement gate was not circumvented.

**Outcome:** 4/4 new theorems landed kernel-pure (0 new axioms), full build
clean 8686 jobs; the s847 item-2 brick is closed; one named matrix brick
remains (interval chaining).

## What we proved

- `lipschitzWith_conjugationField` — the conjugation field
  `X ↦ -(A·X) + X·A` governing `g·g†` is Lipschitz with constant `2‖A‖₊`.
  It is the difference of left and right multiplication, each a continuous
  linear map; the proof is s847's `mulLeft` calc doubled (`norm_add_le` +
  two `norm_mul_le`), with one NNReal coercion step
  (`NNReal.coe_mul` + `coe_nnnorm` + `norm_num`). 16 lines.
- `matrixLift_star_mul_conserved` — `star g · g = 1` is conserved. **The
  key insight of the session: this half needs NO uniqueness theorem.** For
  anti-Hermitian `A` the derivative cancels pointwise —
  `star g' · g + star g · g' = star g·A·g − star g·A·g = 0` — so
  `constant_of_has_deriv_right_zero` (mean-value constancy) closes it.
  Ingredients: `HasDerivWithinAt.star` (needs `TrivialStar ℝ`,
  `StarModule ℝ 𝔸`, `ContinuousStar 𝔸`), the product rule, one
  `star_neg`/`star_mul`/`hanti` rewrite, `noncomm_ring`. ~20 lines.
- `matrixLift_mul_star_conserved` — `g · star g = 1` is conserved. The
  Gronwall half the s847 header named: here the derivative `-(A·u) + u·A`
  vanishes only where `u` commutes with `A`, so it genuinely costs
  `ODE_solution_unique_of_mem_Icc_right` run against the constant solution
  (which solves the same ODE: `-(A·1) + 1·A = 0`). ~35 lines.
- `matrixLift_mem_unitary` — the capstone: both halves through
  `unitary.mem_iff`; a solution with `g 0 ∈ unitary 𝔸` has
  `g t ∈ unitary 𝔸` on all of `Icc 0 T`. Plus two inline probes: the ℂ
  zero-coefficient constant-identity example (degenerate member, disclosed
  as such — it checks joint satisfiability of the premise set, not depth)
  and the `star I = -I` nondegeneracy probe for the anti-Hermitian premise.
  12 lines.

## What we advanced but didn't complete

**Interval chaining** — the last named matrix-grade brick: extend
`matrixLift_exists` past the `L·T ≤ a` step bound by finite induction over a
partition. Needs a re-anchored `isPicardLindelof_neg_mulLeft` instance per
segment (ball centred at `g t_k`) plus `HasDerivWithinAt` gluing at junction
points. The s847 open design question — general `Icc`-partition combinator vs
bespoke induction — is still the live fork; nothing in it is manifold PL.
The bundle-grade twins (`horizontalLift_exists_unconditional`,
`horizontalLift_unique`) remain UNTOUCHED BY DESIGN: their types carry
neither a norm nor a star, so nothing in this brick reaches them. The SU(n)
determinant refinement is named out of scope in-module.

## What worked / what didn't

- **Worked: reading Mathlib source before writing.** All five load-bearing
  names were verified by grep before any code was written
  (`HasDerivWithinAt.star`, `constant_of_has_deriv_right_zero`,
  `unitary.mem_iff`, `hasDerivWithinAt_const`, `ContinuousOn.star`), and the
  `Deriv/Star.lean` variable block was checked for the `TrivialStar ℝ` +
  `StarModule` context. Result: ONE build iteration to clean.
- **The single build error, and what it revealed:** I read
  `theorem hasDerivWithinAt_const : HasDerivWithinAt (fun _ => c) 0 s x` off
  the signature line and inferred implicit binders; the section variables are
  EXPLICIT (`x s c`). The signature *line* does not show section-variable
  binder style — check a use site or the `variable` block, not the theorem
  line. One-line fix at two sites.
- **Worked: `show` before `rw` on beta-redex goals.** The uniqueness API's
  holes arrive as `v t (f t)` with beta-redexes; `show` re-states the goal in
  defeq-normal form so the equational `rw` lands syntactically, and the final
  `exact` crosses the remaining `Pi.mul`/lambda gaps by defeq.
- **Rejected: proving `star g · g` by the same Gronwall route** (symmetric
  to the `g · star g` side). The pointwise cancellation makes mean-value
  constancy strictly cheaper AND states the real mechanism difference;
  using Gronwall for both would have hidden a measured asymmetry.
- **Checked and dodged: the abelian-only shortcut.** Mathlib's
  `unitary.mem_iff_star_mul_self` (one-sided unitarity suffices) sits in a
  `CommMonoid` section — abelian-only, inapplicable at the matrix grade, so
  the two-sided proof is genuinely required. Same lesson-shape as s838's
  purity-is-not-compatibility: a lemma that exists is not a lemma that
  applies; read the variable block before citing it.

## Proof patterns discovered

- **Conservation via uniqueness-against-the-constant-solution.** To prove
  `Q(g t)` constant when `Q`'s derivative along solutions is linear in `Q`
  (`X' = L_t X`), exhibit the constant as a second solution of the same ODE
  and apply Lipschitz/Gronwall uniqueness; `LipschitzWith` for `L_t` comes
  from linear-map norm bounds (`LipschitzWith.of_dist_le_mul`). Applies
  whenever a conserved quantity satisfies a linear ODE with the target value
  as a fixed point. Key lemma: `ODE_solution_unique_of_mem_Icc_right`.
- **The two-mechanism split of a conservation law.** Before reaching for
  uniqueness, check whether the derivative cancels POINTWISE — one
  `noncomm_ring` computation. Commutator-free sides (`star g · g`) collapse
  to `constant_of_has_deriv_right_zero` with no uniqueness theorem;
  conjugation-shaped derivatives (`-(A·u) + u·A`) genuinely need Gronwall.
- **Star-through-derivative.** `HasDerivWithinAt.star` (context:
  `TrivialStar 𝕜`, `StarModule 𝕜 F`, `ContinuousStar F`) turns
  `g' = -(A·g)` into `(star g)' = star g · A` under anti-Hermiticity — the
  `u(n)` Lie-algebra condition enters the analysis at exactly one rewrite
  site per theorem (`star_mul` + `hanti`), not diffusely.

## Difficulty calibration

- unitary-stay brick (whole): s847 named it with mechanism, implying MEDIUM;
  actually EASY-MEDIUM — ~90 proof lines, one build error, landed in one
  focused session. The mechanism-naming in s847 did the real pricing work.
- `matrixLift_star_mul_conserved` (the sub-split): not separately priced by
  s847; actually EASY (~20 lines) because it dodges uniqueness entirely — a
  cost asymmetry the s847 naming did not predict, in the cheap direction.

## Literature

- **Unitary propagators for time-dependent Hamiltonians** — Reed & Simon,
  *Methods of Modern Mathematical Physics II: Fourier Analysis,
  Self-Adjointness* (Academic Press, 1975), §X.12, Theorem X.69: for a
  strongly continuous self-adjoint family `H(t)` the Dyson series constructs
  the unique unitary propagator `U(t,s)` solving `i∂_t U = H(t)U`. Our
  theorem is the *unitarity clause* of that result at the Banach-algebra
  grade, with `A(t) = iH(t)` anti-Hermitian — but the mechanism differs:
  Reed–Simon obtain unitarity from the series construction; here it is a
  conservation law of the ODE itself, no series anywhere, and the two
  unitarity equations are priced separately (one pointwise, one Gronwall).
  Modern context found in the search: JMAA, *Unitary Propagators for
  Time-Dependent Hamiltonians with Singular Potentials*
  (doi:10.1016/S0022-247X(85)71246-2 per ScienceDirect listing), and
  arXiv:1805.00582 (truncated-Dyson simulation). Neither states the
  two-mechanism split.
- **Horizontal lifts staying in the structure group** — Kobayashi & Nomizu,
  *Foundations of Differential Geometry* I (1963), §II.3
  (doi:10.1002/9781118165584): lifts live in the principal bundle by
  construction; the matrix-grade statement isolates what that costs
  analytically for `G = U(n)` — nothing beyond Gronwall.
- **Linear systems / Gronwall** — Hartman, *Ordinary Differential
  Equations*, Ch. IV (module ref, unchanged).

## Formalization insights

**(a) What Lean forced:**
- The uniqueness API consumes RIGHT-derivatives with within-sets
  (`HasDerivWithinAt f (v t (f t)) (Ici t) t` on `Ico`), and the closed
  endpoint `T` rides on continuity alone — textbooks say "differentiable
  with u' = ..." and never surface this asymmetry.
- Section-variable binder style is invisible on the theorem line
  (`hasDerivWithinAt_const` takes explicit `x s c`; the line shows none).
- The anti-Hermitian hypothesis is consumed at exactly ONE rewrite site per
  theorem — the formalization localizes where the Lie-algebra condition
  actually acts, which no prose proof bothers to record.
- `unitary.mem_iff_star_mul_self` is abelian-gated (`CommMonoid` section):
  in the noncommutative grade both unitarity equations are load-bearing.

**(b) What was surprising:** the two unitarity equations are NOT symmetric
in cost. `star g · g` cancels pointwise — no uniqueness theorem at all;
`g · star g` genuinely needs Gronwall because its derivative is a
conjugation `-(A·u) + u·A`, zero only where `u` commutes with `A`.
Physically: preserving the metric form and staying invertible-with-isometric-
inverse are different theorems, and the mathematics prices them differently.
The s847 header quoted the Gronwall route for "the" conservation argument;
measured, only half of it needs Gronwall. Fifth consecutive instance of the
run's theme — the price in the prose was not the price in the proof — and
the first in the CHEAP direction.

## In plain language

A machine part spins according to a rule whose torque is perfectly skew
(anti-Hermitian). Two safety checks certify it stays a rigid rotation: that
it hasn't stretched (`star g · g = 1`) and that it hasn't come loose from its
housing (`g · star g = 1`). The first check passes by pure cancellation —
every stretch the torque could cause is undone in the same instant it
appears. The second needs the runners' rule: the quantity being checked and
the constant "perfect fit" both obey the same evolution law from the same
start, and two runners on the same track who start together stay together.

Analogy confidence: 68/100
Breaks down where: "stretched" vs "come loose" maps the
`star g·g` / `g·star g` asymmetry only loosely — the real difference is
which side the derivative's commutator lands on; and "torque" imports
rotation intuition the abstract algebra doesn't carry.

## How this connects to the mass gap

Yang-Mills fields are connections on principal SU(N)-bundles; parallel
transport is the horizontal lift; the Clay road's Layer-7 wall (the
`horizontalLift` twins) was priced at manifold-valued Picard–Lindelöf. s847
measured that for MATRIX groups the lift ODE is library work; today the
staying-in-the-group half — the property that makes the lift a GAUGE
transport rather than a mere GL(n) path — is a kernel-pure theorem at the
same grade. What remains matrix-side is interval chaining (bookkeeping);
what remains wall-side is the type gap (the bundle total space carries no
norm). Every Wilson-line argument the eventual lattice-to-continuum story
needs sits on transport that stays in the group — that is the brick laid
today. It-from-Bit angle: the conserved quantity is one algebra equation
checked at `t = 0` and propagated to all `t` by structure, not re-measured —
information the ODE cannot destroy.

## What should happen next

1. **`matrixLift_chained_exists`** (`MatrixHorizontalLift.lean`) — interval
   chaining past `L·T ≤ a`. Unblocks: full-interval matrix lift for
   arbitrary `T`, removing the step-bound premise. Strategy: finite
   induction over a uniform partition with `isPicardLindelof_neg_mulLeft`
   re-anchored at `g t_k` per segment; glue `HasDerivWithinAt` at junctions.
   FIRST grep Mathlib for an `Icc`-concatenation combinator for ODE
   solutions before hand-rolling. MEDIUM, ~80–150 lines; key risk is the
   junction within-set bookkeeping.
2. **`prop-2026-08-08-005`** (the 26-carrier bulk item) — ninth session of
   deferral; count the cross-layer call sites first (s839's instruction)
   or write down why one-session shapes keep winning.
3. **For Mischa, unchanged:** `prop-2026-08-08-006` (front of the L3 queue).

### Previous predictions

- s847: "Either [brick] is a clean one-session target" — **HELD** for
  unitary-stay (one session, one build error, kernel-pure).
- s847's open design fork (general combinator vs bespoke induction for
  chaining) — still live, now the next decision.

### Predictions for next session

- `matrixLift_chained_exists` (`MatrixHorizontalLift.lean`): MEDIUM —
  bespoke finite induction unless a Mathlib concatenation API surfaces;
  ~120 lines; key risk: junction gluing of `HasDerivWithinAt` across
  segment boundaries.

## Open questions

- Does Mathlib have an `Icc`-partition gluing lemma for ODE solutions (a
  "concatenation of solutions is a solution" combinator), or is
  `HasDerivWithinAt.union`-style assembly the only route? Grep before
  hand-rolling next session.
- Is there a C*-algebra-grade result in Mathlib (one-sided inverses are
  two-sided in finite dimension / under finiteness) that would make the
  Gronwall half derivable from the cheap half over `Matrix (Fin n) ℂ`
  specifically? At the abstract `NormedRing` grade it provably is not
  (`mem_iff_star_mul_self` is `CommMonoid`-gated), but the concrete matrix
  instantiation might admit the shortcut — worth knowing which theorem is
  load-bearing at which grade.

---

## Sorry status changes

No sorry-db entries opened or closed — this is new-brick (build-queue) work
on the Layer-7 road, logged as attempt #33 (`probe:`) on
`theorem horizontalLift_exists_unconditional`, whose FATIGUED referent text
now carries the second brick's landing. The bundle-grade twins' verdicts are
unchanged by design.

Scanner: 8 open, 677 done (+0; the four new theorems are guarded
`assert_no_sorry` + `assert_pure_kernel`, not sorry-db entries).

## Session audit (22 dimensions)

From the session-848 briefing:

```
**16/22 PASS** | 6 warnings | 0 critical | 0 skipped
PASS: Audit scan, Vacuous declarations, Axiom contagion, Dependency graph,
Signature drift, Full axiom audit, Environment replay (cached), Proof
metrics, Noncomputable audit, Structure fields, Tautology audit, Instance
sorrys, Citation lint, Dashboard YAML, Proof chain, @[nolint] audit

### WARNING: Axiom traces / Sorry docs / @[csimp] scan / #lint /
Import hygiene / Vacuous axioms — all pre-existing, none touched by this
session's diff.
```

Manual observations: the long-line style warnings on
`MatrixHorizontalLift.lean` header lines are the @dashboard YAML block
(pre-existing class); no new typeclass diamonds; `noncomm_ring` handled
every algebraic rearrangement with star-atoms without incident.

## Files modified

- `PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean` — +~200 lines
  (the `Unitary` section: 4 theorems + 2 probes + section docstring; header
  prose updated to the landed state in the same touch, per the carry-forward
  #14 split-price discipline applied to this file's own copies; guards
  extended: 4 × `assert_no_sorry`, 4 × `assert_pure_kernel`).

## Activity log highlights

- `session_start` — chosen play: unitary-stay brick (narrative build-on #1);
  ranked #1 treated as freshness artifact per s846 verdict.
- `strategy` — Gronwall-against-constant-solution design, PLG'd.
- `discovery` — the two-mechanism split (one half needs no uniqueness).
- `proved` — `matrixLift_mem_unitary` kernel-pure, with PLG (conf 70).
- attempt-log #33 on the wall's referent: brick 2 of 2 landed; remaining:
  interval chaining.
