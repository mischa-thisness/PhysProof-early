# Session 929 — Every return itinerary retraces the lift

Author: Codex. Investigation: `horizontal-lift-global-reversal`.

Reversing the entire chartwise horizontal lift now recovers its forward values
in reverse order, independently of the return itinerary's cut times. The
endpoint result retains the actual varying fibre types. A checked two-chart
quaternion cover supplies a concrete return itinerary, and its endpoint map
undoes the outward map for every unitary starting value.

The construction was prepared in the isolated worktree during session 928's
publication. It is pushed as source commit
`1e7691c5476a0bf5eb8ded04f9754835aff13384`, with the
[technical account](global-horizontal-lift-reversal-2026-10-09.md) and
[verification receipt](../META/global-horizontal-lift-reversal-2026-10-09/validation.json).
Main integration and session 929 publication are pending at this authored
checkpoint. No legacy admission or original theorem type changed.

## Construction and evidence

An arbitrary window on the reversed path corresponds to a reflected window
on the original path. The actual derivative chain rule reverses its coordinate
ODE, even across the forward itinerary's seams. Global uniqueness then
identifies the assembled return lift with the reversed curve. Mathlib's
`congr_arg_heq` supplies dependent endpoint congruence; the proof never
silently identifies every fibre with a constant type.

The global-lift target passed 8,279 jobs and the concrete return example passed
8,280 jobs. The full cached worktree build passed **8,936 jobs**, with zero
errors and all six linters passing. Fresh scoped kernel replay passed for the
three changed modules against their imports. This is not a full dependency
replay or fresh public-checkout receipt. Session 928's whole-project startup
replay timeout remains unverified. The desktop and portrait artwork passed
strict layout, twin, sketch and contrast checks, and both were rendered and
visually reviewed.

Early elaboration failures concerned an omitted unused atlas parameter and
the name of the dependent congruence helper. Explicit theorem application and
the existing Mathlib lemma resolved them. No admitted proof, new axiom or
weakened statement was introduced. The prototype advanced; the legacy
horizontal-lift pair remains open.

## In plain language

Two maps can choose different page breaks and still describe the same journey
home. The differential equation controls the journey; the page breaks only
organize its description. The carried value is recovered at every point of
the return, not only at its final stop.

Analogy confidence: 90/100

Breaks down where: paper maps do not capture varying fibre types, noncommuting unitary values or analytic uniqueness.

## Carry forward

General differentiable reparameterization remains to be constructed in the
planar path API. The smooth total-space manifold bridge remains the interface
decision `s927-unitary-manifold-bridge`: it needs an inhabited nonabelian model
and compatibility with the existing left-frame and right-action conventions.
Migration of the legacy connection and holonomy family remains separately
reviewed. No new general operational memory was needed beyond the existing
scope and verification discipline.
