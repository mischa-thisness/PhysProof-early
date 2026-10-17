# Autonomous experimental derivation queue

This is a worker continuation record, not a canonical session journal or a claim
that experimental observations follow from mathematics. The user's instruction
on 2026-10-17 authorizes continued experimental derivation alongside Gemini and
Claude. The recurring Codex heartbeat `derive-experimental-validation` checks
every 30 minutes. It resumes owned unfinished work first, then selects a narrow,
unclaimed derivation. Quiet checks do not need a user notification.

## Ownership and restart procedure

Gemini's running loop is the canonical integrator. Workers do not reserve a
session, invoke global startup/closeout, regenerate canonical dashboard stores,
merge main or publish. Claude's existing claims, including stale claims, remain
reserved. Re-observe seats and the shared registry on every continuation; this
record is not proof of current ownership.

1. Read current AGENTS, DIRECTIVES, AUTONOMY, SESSION-CONTINUITY and routed manuals.
2. Run `python3 scripts/seats.py --fetch --live` and inspect
   `python3 scripts/coordination.py status`. Use filtered output for the large
   registry; never expose private claim tokens.
3. Resume the exact owned checkout and claim if unfinished. For a new task,
   search current declarations and attempt history before creating an isolated
   checkout from fetched `origin/main`. Record a fixed predecessor SHA if a
   reviewed worker dependency is intentionally used instead.
4. Claim exact source and evidence paths atomically before editing. No root
   import or generated reports in these worker scopes. Assign explicit worker
   identity and investigation; leave session ID unset until assigned by the
   coordinator, and use `LAKE_NO_EMIT=1` for builds.
5. Derive an observable from an explicit inhabited physical model. Do not
   substitute a final formula or the desired bound as a premise. Preserve all
   original values, errors, theorem signatures, proof bodies and admissions.
6. Include positive examples, denominator/domain checks, and a falsifying
   control showing which conclusion fails when a relevant assumption is lost.
   Separate finite-window models from experimental estimators and their
   calibration. Check primary literature using the science-audit skill.
7. Use a private writable Lake cache and `bash scripts/lake-build.sh`. Freeze
   source during each build, retain failed evidence, and record final source
   hashes, dependency revisions, preservation checks and independent review.
8. Commit owned paths with normal hooks/signing, push a worker branch without
   rewriting it, and submit fixed-SHA evidence through the shared registry.
   Integration, hosted CI, publication, and public readback remain separate.

For every batch, append a new dated outcome record. Preserve this initial plan
and prior records; do not convert earlier limitations into success statements.

## Current batch

The initial worker checkouts all start at
`5dd1fec875bca46e4a78c1936f4999d69168072e`. Their registry task IDs are:

| Task | Substantive derivation | Source scope |
| --- | --- | --- |
| `semiclassical-photon-counting-2026-10-17` | Poisson-mixture count moments, factorial correlation, gain invariance and threshold-detector counterexample | SemiclassicalPhotonCounting; AntibunchingSourceTest |
| `fqhe-partition-noise-2026-10-17` | Finite Bernoulli trial variance, finite-window charge noise, positive-domain charge inference and correlation/nonidentifiability controls | PartitionNoise; FQHEFractionalChargeTest |
| `neutron-gravity-phase-2026-10-17` | Momentum path integral, energy balance, de Broglie mass-ratio phase, finite-speed correction and independent-offset error propagation | NeutronGravityPhase; NeutronInterferometryTest |
| `sorkin-detector-response-2026-10-17` | Eight-setting background subtraction, actual normalization, detector calibration error bound and nonlinear/shutter controls | SorkinDetectorResponse; SorkinThreeSlitTest |

The signed heads and results belong in an appended batch outcome, not in an
assumption that these branches are already integrated. Two earlier HOM lanes
are also submitted: classical phase model
`5c39326c06d2e013a3d61303010ad50ebbb4675b`, detector response
`d075c609caed9c35f2803760126de53a5b92d5f0`.

## Candidate queue after the current batch

These are research directions, not new claims or promised theorem statements.
Recheck current source and ownership before selecting one. Prefer the first
substantive unclaimed gap that survives statement verification.

| Priority | Candidate | Required advance and limits |
| --- | --- | --- |
| 1 | Photon signal plus independent background | Derive the factorial moment of a sum from a product count distribution, then the dilution relation `g2_observed = 1 + rho^2 * (g2_signal - 1)` for Poisson background. The detector and temporal estimator model remain explicit; do not assume the relation as the input definition. Check whether the current photon branch has landed before using it as a dependency. |
| 2 | Information-engine feedback work | Inspect InformationEngineTest and existing thermodynamics modules. `szilard_ceiling_matches_derived` and the Toyabe/Koski exact-band bridge establish the log-two constant/interval, not the general feedback-work inequality. Seek a finite canonical feedback model with a relative-entropy proof and explicit work/sign conventions. The old Toyabe record has an efficiency-versus-work quantity concern; preserve it and audit the primary source separately before any correction. |
| 3 | GHZ entanglement fidelity witness | QuantumDarwinismTest cites a one-half biseparable fidelity threshold. Its existing ideal GHZ plateau ratio and full-environment ratio do not derive that general witness. Prove a Schmidt/product overlap bound, then convex mixtures across bipartitions with the actual target state's assumptions. Do not infer generic branching-state entanglement from an ideal GHZ theorem without a checked mapping. |
| 4 | Gravitational redshift bridge | Inspect current gravity and validation modules first. Derive a nontrivial clock observable from a stated metric/proper-time model with a controlled weak-field remainder. Independently verify the named experiment's estimator, potential model and source numbers; an exact substitution into an assumed final redshift formula is insufficient. |
| 5 | Josephson dynamics beyond an affine phase definition | Existing JosephsonRelation already proves flux quantization and the derivative of `josephsonPhase`. Only proceed if a gap remains between a declared coupled quantum dynamics and relative phase evolution. Do not count re-proving the derivative of an affine definition as a new experimental derivation. |
| 6 | FQHE apparatus bridge | Current partition noise is finite-window mathematics with a supplied quasiparticle charge. Stationarity/long-time spectral normalization, finite-temperature crossover and transmission calibration remain possible extensions. These would not by themselves derive fractional quasiparticles or identify a microscopic topological phase. |
| 7 | Three-slit ensemble estimator | The detector lane treats one shutter cycle. Kauten equation 5 uses a ratio of ensemble means. A next step may derive weighted-cycle residual/normalization bounds and distinguish the mean of ratios from the ratio of means with an explicit bias control. Data correction and covariance calibration remain independent obligations. |

## Results already derived: avoid duplicate work

The old experimental roadmaps predate these declarations. Verify current bodies,
but do not blindly reopen their earlier missing-work entries:

- `ClassicalTeleportationBound.classical_teleportation_optimal` and the separate
  PostselectedTeleportation module cover the deterministic two-thirds benchmark
  and its postselection qualification.
- `UniversalCloningBound.universal_cloning_optimal` derives the universal cloning
  benchmark. A numerical five-sixths rewrite is not new progress.
- HOM state evolution, classical phase comparison and detector response are
  separate layers. Check their pending submissions before adding another HOM
  ceiling derivation.
- The QuantumDarwinism GHZ mutual-information plateau already exists. A new
  entanglement witness must prove a different, properly scoped statement.

Generated catalogue row totals and witness labels are not a theorem-gap oracle.
Use source declarations and exact-commit evidence. Mathematical derivation,
source transcription, empirical calibration, local compilation, hosted CI and
publication are different evidence grades.
