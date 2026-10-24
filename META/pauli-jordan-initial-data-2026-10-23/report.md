# Pauli–Jordan equal-time construction

Author: Codex Pauli-Jordan worker. Task/investigation:
`pauli-jordan-initial-data-2026-10-23`.
Branch: `codex/pauli-jordan-initial-data-2026-10-23`.
Base: `d51a094084613af61f0ade24dea61fe793e8312c`, fetched `origin/main`.
The new work starts after the previously reviewed distribution and
Klein–Gordon submissions were integrated. Those sources and submissions are fixed.
Session assignment was null at claim creation and during the first build;
`PHYSPROOF_SESSION_ID` was unset, with `LAKE_NO_EMIT=1` and worker identity.

Owned paths are only `PhysProof/Physics/QFT/FreeField/PauliJordanInitialData.lean`
and this evidence directory. The worker does not own the aggregator, main,
canonical reports, global lifecycle, or publication.

## Mathematical scope

For real spatial Schwartz tests `h`, the actual family under construction is

```text
D_t(h) = 2 Im ∫ exp(2π i t ω(p)) (F⁻¹ h)(p) dμ_m(p),
dμ_m(p) = d³p / (2ω(p)),   ω(p) = sqrt(‖p‖² + m²),   m > 0.
```

The target initial conditions are `D_0 = 0` and
`HasDerivAt (fun t => D_t(h)) (2 * Real.pi * h 0) 0`.
The positive sign comes from the positive-exponent inverse Fourier convention.
The coefficient follows by differentiating the phase: `2π i ω / (2ω) = π i`;
then `2 Im` and Fourier inversion at the origin give `2π h(0)`.

The testwise derivative proof uses the integrable uniform majorant
`π * ‖F⁻¹h(p)‖`, after converting the actual mass-shell integral to its
Lebesgue density. No differential equation or support theorem is assumed.
The zero-time displacement uses conjugate Fourier values at opposite momenta,
the even density, and invariance of Lebesgue measure under negation.
Continuity as a functional of the test is established by a Schwartz seminorm
bound on the actual mass-shell L¹ integral.

The derivative assertion concerns each scalar pairing, not differentiability
in the strong topology of distributions. There is no inference of locality
from initial data alone. The missing bridge to the existing four-dimensional
`distribution` is a real-Schwartz time-slicing/Fubini identity. After that,
a suitable Cauchy uniqueness/finite-propagation result and approximation for
Schwartz tails and causal-boundary flatness are still needed. The preceding
`correlation_spacelike` theorem controls nonzero points; it does not prove
closed-support separation from the light cone.

## Statement and prior-attempt review

The real-test check from the prior investigation still applies:
`SchwartzSpace4` is real-valued; multiplying a test by `i` is not an admissible
counterexample. The spatial test space here is likewise real-valued.
The existing CCR/locality reductions were not duplicated.
The actual fixed shell density, mass, and Fourier sign are preserved.

`python3 scripts/attempt-log.py freeScalarField_locality_axiom --show` returned
“No sorry found matching”; the named axiom has no matching sorry attempt record.
The prior source-bound records, including the exhaustive 29-declaration Physics
axiom inventory, remain in `META/pauli-jordan-locality-2026-10-23` and the
Klein–Gordon attempts in `META/pauli-jordan-wave-equation-2026-10-23`.
This investigation adds its own evidence rather than editing canonical history.

## Preflight

Live seats and shared coordination registry were inspected before claiming.
The canonical session loop and closeout owned main and its dirty generated
records. The new source/META claim did not overlap another writer. A managed
worktree was created and the exact base above recorded. Its writable `.lake`
was copied using `cp -a --reflink=auto` from the prior validated KG worker cache;
no shared build-directory symlink or hardlink was introduced.

The path-specific mandatory-docs command selected AGENTS, DIRECTIVES,
AUTONOMY, SESSION-CONTINUITY, PROTOCOLS, EFFORT-PROTOCOL, GOTCHAS,
AUDIT-PROTOCOL, WITNESS-DEPTH, COORDINATION, ARCHITECTURE, and
YANG-MILLS-CONSTRUCTION. These were reread, including the in-house construction
commitment and proof-grade/statement-integrity constraints. The worker follows
the proof-session-end skill for handoff, leaving global closeout to the parent.

Parent build-go authorized one targeted private wrapper at a time with
`LEAN_NUM_THREADS=2`, no emitter, and no session assignment. The first build
recompiled dependencies changed at the new base, including Borel/Stone modules;
this is an incremental dependency check, not a clean replay claim.

Validation results and source hashes are recorded separately at handoff.
