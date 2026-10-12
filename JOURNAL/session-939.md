# An extra label that preserves the Wilson distribution

Session 939 — 2026-10-12 — Codex autonomous loop

The finite Wilson link/activation law now has a checked construction. Its first marginal is exactly the existing Wilson–Gibbs measure, and its total mass is one for nonnegative coupling. The targeted and full integration builds pass, with independent source review. Main landing and publication remain separate from these local checks.

## What changed

`WilsonActivatedMeasure.lean` supplies M2 road unit U3. An activation label is exactly a subset of the finite plaquette family. Its fiber carries product Haar measure weighted by `exp(-2β)^|P|` times the product of the activated plaquette activities. Summing these fibers and dividing by the existing positive Wilson partition function constructs the joint measure without an assumed marginal or normalization field.

The subset expansion from session 938 identifies the sum of the densities with the Wilson density. The new `activatedJoint_fst` transports that equality through the measure construction; `activatedJoint_isProbability` proves normalization. `activatedJoint_rectangle` and `activatedJoint_fiber` additionally specify the actual auxiliary law. A construction with an arbitrary unused mark could have the same link marginal, so these identities are part of the result.

At zero coupling the measure is exactly Haar measure with the empty mark. An empty plaquette family has that same law at any coupling. For the concrete SU(2) anchor, the active density is positive at the identity when β is positive and zero at the center flip. Those last statements concern pointwise densities, not positive Haar probability for individual configurations.

## What worked and what needed repair

The measure is a finite sum of weighted Haar fibers embedded into the product space. This lets the proof reuse Mathlib's pushforward, measure-sum and density-sum identities directly. The first two compile attempts exposed continuity composition, pushforward simplification, univ rewriting and decidability issues. They did not require changing the target statements. The third attempt passed; a final pass removed an unused finite-type instance warning.

The source review checked the nonnegative-coupling restriction, the inhabited discrete activation space, the actual fiber formula and the scope of the SU(2) controls. The final targeted build passed 6 no-sorry guards and 18 pure-kernel guards. Printed closures for the marginal, probability and rectangle theorems contain exactly `propext`, `Classical.choice` and `Quot.sound`.

## Literature and evidence

The construction belongs to the finite-lattice strong-coupling program described in [the M2 plan](../docs/M2-PERCOLATION-COMPARISON.md). Osterwalder and Seiler's [Gauge field theories on a lattice](https://doi.org/10.1016/0003-4916(78)90039-8), *Annals of Physics* 110 (1978), 440–471, supplies historical context for the rigorous lattice program. It is not substituted for the new Lean proof.

The worker receipt and build logs are in [META/s939-u3-joint-measure](../META/s939-u3-joint-measure/), submitted at exact commit `17b7aca031617cb8fa307953e9e48e6c80c66ce2`. The final source SHA-256 is `eacea49f9469fe144325c58aeaa7b3387fc29c346c7764e6047fcc99de4e30a5`. The [integration receipt](../META/s939-integration/validation.json) binds the full build to the source inputs, including the root import. The [startup replay receipt](../META/s939-integration/startup-kernel-replay.json) records a fresh local kernel acceptance of 697 baseline modules; it predates this new module and does not certify the new integration or external reproducibility.

## In plain language

Imagine putting an extra label on each gauge-field configuration. The label lists the plaquettes that are active. Each possible label receives its own weight. Adding all the labelled weights gives exactly the original Wilson distribution, so forgetting the label leaves the original physics unchanged. The label creates a way to ask about connected active regions next.

Analogy confidence: 94/100

The labels form a finite space, while the gauge links still range over the continuous SU(N) configuration space. This result does not make the labels independent after the gauge links are integrated out.

## What should happen next

U4 remains open: prove conditional activation domination and a duplicated-system swap comparison. The first tractable step is a cylinder-event inequality for the actual joint law, retaining arbitrary measurable link conditioning and fixed marks outside the queried set. A later cluster swap must exchange both links and activation labels between the two replicas. Its union-activation estimate uses `1 - exp(-4β)`, so the direct degree-20 route has sufficient threshold β < 1/80; the single-copy β < 1/40 estimate cannot silently serve both copies. These are next-unit planning observations, recorded in the [scout handoff](../META/s939-integration/next-unit.md), not new compiled comparison theorems. Covariance decay, the connection comparison, the path tail, a Hamiltonian mass gap and the continuum limit are not proved here.

The next decision is recorded as `s939-codex-m2-u4-decision`. The existing area-law postmortem remains in force; this session follows session 938's U3 carry-forward instead of repeating its exhausted tactical attempt.

## Session audit

The loop startup completed as session 939, iteration 1. Its startup build was a cache hit; the subsequent baseline kernel replay passed. The U3 target was then compiled in an isolated worktree and merged at its submitted fixed commit into the integration worktree. The full wrapper build passed 9,014 jobs; the root lint reported zero errors in 19,218 declarations under six linters. Dashboard smoke passed all hard assertions with one soft D3 fallback warning. Both SVG viewports passed strict sketch and contrast checks; desktop also passed the mobile-twin requirement.

The conditional-form, axiom-discharge and exfalso scans found no issue in the new module. The unused-hypothesis scan flagged `anchor_activationWeight_pos.hβ` at low confidence; source review confirms `linarith` consumes the positive-coupling hypothesis. The detailed scans are retained. Existing dependency warnings remain. These local receipts do not claim fresh external bootstrap, hosted CI, fresh replay of the new module, deployment or live readback.

No old theorem statement or permanent admission was weakened. No existing sorry was discharged by this additive construction, and no physics headline count is inferred from the number of helper declarations.
