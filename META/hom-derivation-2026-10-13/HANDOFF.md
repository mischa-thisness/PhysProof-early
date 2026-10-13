# HOM state derivation handoff

The prior validation evaluated an asserted coincidence polynomial. This change
builds a unitary two-mode transformation, acts with its tensor square on an
explicit normalized symmetric input, and derives that polynomial from Born
probabilities. A symmetrized internal-polarization extension gives balanced
visibility equal to squared overlap, with arbitrary complex polarization
amplitudes. The original balanced proofs now use these state results.

Source commit: `5716ef0f720aae44f8e5d85c6db017d2ff416a7a` (signature G).
Base: `add8b652ac539b04de6490baabed89bc7f7070ca`, fetched origin/main.
Branch: `codex/hom-derivation`; task: `hom-derivation-2026-10-13`.
This is an unassigned investigation; it does not borrow session 954.

Owned source:
- `PhysProof/Physics/Quantum/HongOuMandel.lean`
- `PhysProof/Validation/QuantumInfo/HOMDipTest.lean`
- this `META/hom-derivation-2026-10-13/` evidence directory.

Validation: targeted consumer build 8,272 jobs PASS; full wrapper build 9,055
jobs PASS with all linting checks passed; 22 pure-kernel assertions; explicit
balanced/nonvacuity, fully transmitting and wrong exchange-sign controls.
Independent read-only model review accepted both frozen hashes. Preservation
check confirms 26 original named interfaces, all three Measurement definitions,
all three TestablePrediction instances and the byte-identical experiment block.
The normal signed source commit passed hooks. Its catalogue-freshness advisory
is expected; canonical generated stores belong to the integrator.

The API-preserving bridge is not a new measurement, an experimental source
audit, or a derivation of the cited universal classical-field visibility limit.
The modern row keeps its existing citation defect. Continuous spectra, temporal
profiles, losses, detector behavior, arbitrary mixed inputs and full Fock-space
operators remain outside this finite model. Every visibility in [0,1] is
constructible here; this explicitly exposes model flexibility rather than
predicting the recorded .83 or .99 values.

For integration, merge the fixed submitted SHA after inspecting its scoped diff
and the source/hash receipt in `validation.json`. The new module is already
reachable through the existing root import of HOMDipTest; no independent root
import is needed. Regenerate canonical scientific/graph/reference/validation
reports on the combined tip and review source pins as required. No generated
store, dashboard code, registry data or public deployment was changed by this
worker. Branch submission, integration and public readback are separate stages.
