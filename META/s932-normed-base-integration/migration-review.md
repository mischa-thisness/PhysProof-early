# Normed-base prototype: scope for review

Author: Codex. Session 932. Source branch: `codex/normed-base-pullback`.
This is an additive review input; the public migration decision
`s920-horizontal-lift-restatement` remains open.

The five completed modules extend coordinate transport to a real normed base,
then realize its tangent condition on the actual product manifold `E × S³`.
The base need not be the plane. A four-dimensional example moves in every
coordinate and has nonzero coefficients in every base direction; two of those
coefficients do not commute. A proper open-domain example ensures that domain
containment carries mathematical content.

Moving unitary frames act by genuine product-manifold diffeomorphisms. The
connection satisfies the derivative correction, composition and inverse laws.
The right fibre action is smooth, free and transitive; its division map is
smooth. The total connection reproduces vertical generators and has the
adjoint transformation law under the actual action differential.

Pullback through a base map uses its Fréchet derivative and maps the base path
with the actual chain-rule velocity. On the product manifold, the base-map
differential and total connection law agree. The shear control mixes two base
directions and detects the off-diagonal term. Coordinate and manifold
horizontality equivalences preserve the same curve, interval and initial value.

## Regularity is part of the claim

The coefficient, frame and base-map fields use `ContDiff(On) ℝ ⊤`. In the
pinned Mathlib, this is the analytic order `ω : WithTop ℕ∞`, stronger than
smooth order `∞`. Therefore these interfaces cover analytic data. The proved
smoothness of the total tangent-bundle form is a consequence of those inputs;
it does not establish transport for all merely smooth input fields. This
boundary is recorded without changing an existing type.

The manifold curve theorems use `a < b`, include both endpoints, and require
actual manifold differentiability plus vanishing of the connection form.
The ODE is derived from that geometric condition. The older singleton-velocity
counterexample remains a regression explaining the strict inequality.

## Remaining decisions

The concrete product result does not give an arbitrary manifold atlas or a
manifold structure on every legacy fibre family. Global analytic base-map
pullback does not yet implement arbitrary local base-chart transition maps.
The legacy family still has choice-dependent velocities and needs the joint
signature review and consumer migration specified in
`docs/STATEMENT-REPAIRS.md`. No legacy admission, public count or permanent gap
is changed by these five additions.

At creation, full isolated builds and individual module replays pass, and
premerge dashboard smoke passes every hard assertion. Integration evidence is
recorded separately after the main build and scoped replay complete.
