# Connections under a change of base coordinates — 2026-10-09

`NormedBasePullback.lean` constructs pullback of the connection through a base
map using its actual Fréchet derivative. It maps the interval path with the
actual chain-rule velocity, proves identity/composition laws for the pulled-back
coefficients, and identifies both coordinate horizontal equations.

On the quaternion product manifold, the base map has the proved genuine total
differential `(v,w) ↦ (Df(v),w)`. The total connection form transforms under
that actual tangent map, and the manifold horizontality conditions agree.
A four-dimensional shear mixes the first two coordinates: its second direction
becomes `(1,1,0,0)`, the pulled-back coefficient at `(1,1,1,1)` is `2i+j`, and
the first velocity of the mapped polynomial path at time one is three. These
controls exercise the off-diagonal derivative contribution.

Source commit `515cdcd38ded16828d819e26ff4eb138ab7dc31d` passed the targeted
8,286-job build, eleven pure-kernel guards, the full cached 8,949-job isolated
build and fresh one-module replay. Six linters find zero errors in 18,241
declarations plus 20,147 generated ones. The
[source-bound receipt](../META/normed-base-transport-2026-10-09/pullback/validation.json)
retains input hashes and compressed logs. Main integration remains pending.

## Regularity and scope

The pinned Mathlib distinguishes `∞` from `ω`: `⊤ : WithTop ℕ∞` is `ω`.
Thus the existing prototype connection, frame and pullback interfaces using
`ContDiff ℝ ⊤` require analytic data (including the derivative regularity in
that definition). The displayed total tangent forms are proved smooth. The
word "smooth" in the earlier accounts describes a consequence of those
stronger inputs; these checkpoints do not claim all merely `C∞` data. This
observation comes from `Mathlib/Analysis/Calculus/ContDiff/Defs.lean`, including
its notation explanation at lines 90–91 and definition of the analytic case.

The inputs are global analytic base maps and local analytic connection forms
on open normed-space domains. Local base-chart maps, arbitrary manifold atlas
assembly and legacy migration are still separate work. No old admission or
public theorem is changed.
