# Session 867 — 2026-08-20 (the lifts exist, there is only one, and the convention is now forced)

## Goal

Sessions 854–866 built the transport group out of statements that all begin
"given a lift `g` …". That is honest and it is incomplete twice over: a group
whose members are *endpoints of lifts* says nothing until lifts are known to
exist, and nothing well-defined until they are known to be unique.

s865 added a second gap of the same kind. `rectHolonomy` was a **definition**
recording a convention — its docstring said so — because there was no
two-parameter connection object to derive the four edges from.

Both gaps close here, and the second closes *because* the first does.

## What we proved

**Every admissible connection has a transport.**
`exists_transport_of_coefficient`. Picard–Lindelöf at the general-linear Banach
grade (s850's `exists_horizontalLift_Icc_of_linear`) carried across by reading
`a ↦ A t · a` as a bounded multiplication operator: a continuous, norm-bounded,
anti-Hermitian coefficient on `[0, T]` has a lift from `1`, and its endpoint is
a member of the transport group.

**And only one.** `transport_unique`. Grönwall at the same grade
(`horizontalLift_Icc_unique_of_linear`): two lifts agreeing at `0` agree on the
window. So `g T` is a function of the *coefficient*, not of the choice of lift.

**The constant-coefficient transport IS the exponential.**
`transport_const_eq_exp`. s864's `isTransport_exp` showed `exp a` is *a*
transport; this shows it is *the* one — every lift of `A ≡ a` from `1` equals
`t ↦ exp(−t·a)` on the window, because that curve solves the same ODE from the
same start and uniqueness leaves no room.

**And therefore s865's `rectHolonomy` is not a convention.**
`rectHolonomy_eq_edge_composite`: for a connection with constant components `a`
and `b`, take **arbitrary** lifts `gb`, `gr` of the two edge ODEs from `1`. The
bottom and top edges carry the same coefficient, and the left and right the
same; traversing the two return edges backwards contributes their stars
(`star_exp_of_skew`), and the composite in the s854 order is

```
star (gr T) · star (gb S) · gr T · gb S  =  rectHolonomy a b S T
```

exactly. The s865 docstring, which recorded the identification as "by
construction, not by theorem", has been amended in place with a pointer rather
than left to become false.

## What we advanced but didn't complete

**The general (non-constant) planar connection** still has no object. What is
proved here is the *constant* case, where the two edge coefficients are
literally the same function on opposite sides of the rectangle. A genuine
`PlanarConnection` — `A₁, A₂ : ℝ → ℝ → 𝔸` with the four edges as four distinct
restrictions — would let the holonomy be defined for a connection that actually
varies, and is the prerequisite for the `O(ε²)` expansion. The existence and
uniqueness lemmas landed here are exactly what such a definition needs, so the
remaining work is structural rather than analytic.

**The `O(ε²)` expansion** is untouched, and remains the Ambrose–Singer entry.

## What worked / what didn't

- **Translating once, at the operator level** — `opNorm_mulOp_le` is the whole bridge between the algebra-valued ODE and the Banach-space one, and factoring it out meant existence and uniqueness were each four lines on top of s850.
- **Closing existence and uniqueness in the same session** — either alone is misleading: existence without uniqueness leaves "the" transport undefined, and uniqueness without existence is vacuous.
- **The uniqueness theorem was what upgraded the previous session's definition** — `rectHolonomy_eq_edge_composite` is not new analysis, it is s865's definition re-derived from arbitrary lifts, and it only became statable once `transport_const_eq_exp` existed.
- **Amending the stale docstring in place** — s865's claim that the identification was "by construction, not by theorem" became false the moment `rectHolonomy_eq_edge_composite` landed; nothing in the build checks a docstring, so it was corrected by hand with an explicit "(s865, since superseded)" marker.
- **`hasDerivAt_exp_smul_const'` needed a `congr_of_eventuallyEq`** — Mathlib gives the derivative of `u ↦ exp(u • x)`, and the target was `u ↦ exp(−(u • a))`; `smul_neg` under a `filter_upwards` reconciled the two forms.

**All five declarations compiled on the first attempt.** The one build failure
was a `#check` block placed before the section it referenced — a file-ordering
slip, not mathematics.

## Proof patterns discovered

- **Existence and uniqueness are one brick, not two** — shipping either alone leaves the object it is about either undefined or vacuous, and the second is usually cheap once the first has done the translation.
- **A uniqueness theorem is how a previous session's definition becomes a theorem** — the pattern is: define by convention, then later prove that *any* object satisfying the specification agrees with the convention.
- **Take the hypotheses as arbitrary, not as the ones you built** — `rectHolonomy_eq_edge_composite` quantifies over any lifts of the edge ODEs, which is what makes it a statement about rectangles rather than about the particular curves this file happens to construct.
- **A docstring that a later theorem falsifies is a defect** — nothing in the build checks it, so amend it in the same session that supersedes it, with the supersession marked rather than silently erased.

## Difficulty calibration

- `exists_transport_of_coefficient`: rated MEDIUM, actual EASY — the proof is the first half of the existing `exists_solOdeUnitary`, with `1` in place of a general start point.
- `transport_unique`: rated MEDIUM, actual EASY — `horizontalLift_Icc_unique_of_linear` took the bound on `Ico`, which `Set.mem_Icc_of_Ico` supplies.
- `transport_const_eq_exp`: rated MEDIUM, actual MEDIUM — the only real work was reconciling `exp(u • (-a))` with `exp(-(u • a))` under the derivative.
- `rectHolonomy_eq_edge_composite`: rated MEDIUM, actual EASY — four rewrites and an `rfl` once the two identifications were in hand.

The s864–s866 bias repeated exactly: everything I rated MEDIUM on
mathematical grounds was EASY, and the single failure was file ordering. Four
sessions is enough to call it settled — the risk in this repository is
plumbing, not proof.

## Literature

- **Picard (1890) / Lindelöf (1894)** — existence for the linear ODE, here via the s850 Banach-grade construction rather than re-derived.
- **Grönwall (1919), *Ann. of Math.* 20, 292–296** — the inequality behind `horizontalLift_Icc_unique_of_linear`.
- **Kobayashi & Nomizu I, Prop. II.3.1–3.2** — existence and uniqueness of the horizontal lift. What landed here is the algebra-grade instance of exactly those two propositions, which the `Connection.lean` marker `horizontalLift_unique` names as its referent.
- **Hall, *Lie Groups, Lie Algebras, and Representations*, §3.2** — the one-parameter subgroup `t ↦ exp(tX)` as the unique solution of `g' = Xg` with `g(0) = 1`; `transport_const_eq_exp` is that statement with the sign convention of this file.

## Formalization insights

**Reading an algebra as its own multiplication operators is the whole
translation.** `ContinuousLinearMap.mul ℝ 𝔸` turns `g' = −A(t)·g` into
`g' = −(𝕄 t)(g)` for a bounded-operator-valued `𝕄`, and
`ContinuousLinearMap.opNorm_mul_apply_le` gives the norm bound for free. Every
Banach-space ODE result in the repository becomes available at the algebra
grade through that one map.

**`congr_of_eventuallyEq` beats fighting the normal form.** Mathlib's
`hasDerivAt_exp_smul_const'` is about `u ↦ exp(u • x)`; the target here is
`u ↦ exp(−(u • a))`. Rather than restate the Mathlib lemma, `filter_upwards`
plus `smul_neg` shows the two functions are equal everywhere, and the derivative
transfers.

## In plain language

Two sessions ago this project could say: *if* someone hands you a path that
carries an arrow around, here is what its endpoint satisfies. That is a real
statement, but it leaves an obvious question unasked — does such a path exist,
and if it does, is there only one?

Both answers are now proved. Given a rule for how the arrow turns (continuous,
bounded, and of the right shape), a path exists, and any two paths obeying the
same rule from the same start are the same path.

The second answer is the useful one, because it turns a *choice* into a *fact*.
Last session's rectangle was built by writing down four specific turns and
saying "these are the four sides". This session shows that anyone who solves the
four side-rules honestly, however they solve them, gets exactly those four
turns. The convention was right, and now it is not a convention.

(Confidence: 90. "Exists and is unique" is exactly what the two theorems say,
and "any honest solution agrees" is exactly uniqueness. Where it breaks: the
rectangle here still has *constant* rules on its sides — opposite sides carry
literally the same rule — so "rectangle" is doing more work in the sentence than
in the formalisation.)

## How this connects to the mass gap

`Connection.lean`'s `horizontalLift_unique` — the briefing's ranked #1 target
for several sessions — carries an in-source note saying what separates it from
a proof: not ODE mathematics, but a type gap (bare topological total space,
`Classical.choose` velocity), with the honest work filed under charter Layer 7.

This session is that Layer-7 work at the algebra grade. `transport_unique` is
Kobayashi & Nomizu II.3.2 for a `u(n)`-valued connection, stated over genuine
`HasDerivWithinAt` derivatives rather than a chosen velocity, and
`exists_transport_of_coefficient` is II.3.1. Neither closes the topological
marker — the types are different, and saying otherwise would be the
`horizontalLift_ode_uniqueness` mistake s840 deleted — but they are the content
the marker is waiting on, one grade down.

## What should happen next

1. **`PlanarConnection`** — `A₁, A₂ : ℝ → ℝ → 𝔸` with bounds, continuity and
   anti-Hermitian-ness, and the four edges as four *distinct* restrictions. The
   existence/uniqueness lemmas landed here are exactly its input; the work is
   structural.
2. **The `O(ε²)` expansion** on that object — still the Ambrose–Singer entry.
3. **The bundle grade** — `exists_bundle_horizontalLift_unitary` should inherit
   uniqueness now that the algebra grade has it.

## Open questions

- `transport_unique` is stated on `[0, T]` from `0`. Does the same argument give
  uniqueness from an arbitrary interior point, and is that needed for the
  concatenation laws (s854) to be *canonical* rather than merely closed?
- The constant-component rectangle needed only two lifts because opposite sides
  share a coefficient. For a varying connection the four are genuinely
  different — does the composite still land in the transport group by the same
  three laws, or does the seam condition (s854's `RestsAtEnds`, shown free in
  s864) reappear in a new form at the corners?
- Every uniqueness statement here is on a *compact* window. The transport group
  is defined by finite windows only; is there anything to say about `T → ∞`, or
  is that a different object?

## Sorry status changes

None. Five sorry-free declarations added (plus one private helper), all
`assert_no_sorry` and `assert_pure_kernel` guarded.

## Session audit (22 dimensions)

Manual observations:

- Full build clean: 8698 jobs, 0 errors, 10856 declarations, six linters green.
- No new imports; the session used what `HorizontalLiftPicard` already exposed.
- One stale docstring corrected in place (s865's `rectHolonomy` header), with
  the supersession marked rather than erased.
- Non-vacuity: `exists_transport_of_coefficient` is what stops the whole
  transport-group development from being a set of statements about objects
  nobody has shown exist. It is the first theorem in the arc whose absence
  would have made everything before it conditional.
- Over-claiming guarded: the journal states explicitly that this does **not**
  close `horizontalLift_unique` (different types), and that the rectangle
  result is the constant case only.

## Files modified

```
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean | 145 ++++++++++++
```

## Activity log highlights

- `proved exists_transport_of_coefficient` — every admissible connection has a transport, and only one
- `proved rectHolonomy_eq_edge_composite` — s865's convention is now forced
