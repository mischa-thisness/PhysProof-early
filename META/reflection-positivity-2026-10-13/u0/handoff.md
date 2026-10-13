# U0 rectangle audit handoff — session 954

U0 is locally validated. `PhysProof.WilsonRectangleAudit` ports the scratch backtracking and zero-row identities to a production module and transfers the existing full-action SU(2) unit-plaquette positivity to both rectangle direction orders. It preserves every source statement and measure/geometry definition. The degenerate `WilsonLoopExpectation` constructor appears only as one anonymous example.

The exact branch submission commit is pinned by the shared registry. The validation receipt binds this source by SHA-256 and names its exact base commit. Source and evidence are the complete owned diff.

- Owner: Codex U0 rectangle-audit worker.
- Task: `rp-u0-rectangle-audit-2026-10-13`.
- Branch: `codex/wilson-rectangle-audit`.
- Base: `f965fdf8438e21d9178a0a6d2ea298c49b904fdf`, fetched `origin/main` before dispatch.
- Owned paths: `PhysProof/Physics/QFT/Constructive/WilsonRectangleAudit.lean` and this evidence directory only.
- Validation: wrapper build succeeded, 3369 jobs; 9 standard-axiom guards and 4 no-sorry guards. Concrete controls instantiate both direction orders, both zero rows, coincident-direction extent 5, and the Haar-zero obstruction to dropping positive coupling.

## Frozen interface

The namespace exports `loopHolonomy_reverseWalk`, `forwardLeg_zero`, `forwardLeg_add`, `loopExpectation_eq_one_of_trivial`, `wilsonW_self`, `wilsonW_I_zero`, `wilsonW_zero_J`, `wilsonW_one_one_pos`, and the concrete `unit_square_haar_control`. Generic expectation equalities retain `0 < N` and `[NeZero L]`; the strict positivity result retains `β > 0` and `μ ≠ ν` on the full SU(2), dimension-four, side-four torus.

## Integration request and limits

After reviewing the exact submitted commit, import this module from `PhysProof.lean` in the integrator-owned scope and run the full integration build. A1 can import the module as a dependency if its path reversal proof needs it. This worker does not change `PhysProof.lean`, the road record, shared session records, or publication state. No larger-rectangle positivity, reflection positivity, transfer-matrix construction or mass-gap result is claimed here.

The successful build log contains the target output; the compressed companion preserves the complete wrapper output, including replayed dependency messages. The first failed build is preserved separately; it exposed only the wrong namespace on the newly added Haar control and was corrected before validation.

## Reflection for the session record

The zero-area identities are useful boundary data, but the same cancellation can fill every field of a stronger-looking interface when both directions coincide. Keeping that construction anonymous preserves its value as an audit control without turning it into the intended Wilson rectangle producer. In plain language, walking out and retracing the same route checks cancellation; it does not test what happens inside a square. Analogy confidence: 95/100.
