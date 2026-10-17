# Local nonlinear torsional trajectories and energy confinement

Author: Codex Casimir energy confinement worker, 2026-10-17.
Task: `casimir-energy-confinement-2026-10-17`.
Branch: `codex/casimir-energy-confinement`.

This additive lane constructs a local nonlinear torsional trajectory from C1
force regularity on positive gaps, derives conservation from the actual torque
integral and equation of motion, and proves nonescape from strict two-sided
energy barriers on any existing physical solution interval. It adds a moving
nonlinear example and two falsifiers; it does not modify stored observations
or predecessor statements.

The exact reviewed dependency is `f7ce094cc74d7854cf049028f54d04eed69dda11`, task
`casimir-finite-motion-2026-10-17`. Starting from that submitted dependency lets
the example reuse its explicit curved force and tangent-dynamics definition.
The only source additions are
`PhysProof/Physics/CondensedMatter/TorsionalEnergy.lean` and
`PhysProof/Validation/CondensedMatter/CasimirEnergyBridge.lean`.
The canonical checkout, root imports and generated stores are unchanged.

## Mathematical result and populated controls

`exists_local_trajectory` applies the pinned Mathlib local Picard–Lindelöf
theorem to `(q,v) ↦ (v, torque(q)/I)` and shrinks its positive-length interval
to preserve positive gap. The supplied force need only be C1 on positive gaps;
the theorem does not require inverse powers to be smooth through contact.
The quotient vector field is algebraically defined at zero inertia. Its
Newtonian interpretation and energy conservation require nonzero inertia;
the barrier theorem requires positive inertia.

`potential_derivative` derives the potential derivative by the fundamental
theorem of calculus on a physical integration segment. `energy_derivative`
and `energy_conserved` then derive conservation from dynamics, without a
conservation premise. `barrier_confinement` uses the intermediate value theorem
and nonnegative kinetic energy to exclude either boundary. This is a theorem
on any supplied solution interval and is distinct from shrinking the existence
interval. It does not prove continuation for all time.

The synthetic example has torque `−3q−q²`, potential `3q²/2+q³/3`, positive
inertia 1, and nonzero initial displacement and velocity both `1/10`.
Its initial energy `61/3000` lies strictly below both unequal barriers
`43/750` and `47/750` at `−1/5` and `1/5`. `nonlinear_confined_solution`
constructs an actual positive-length solution with this constant energy and
`|q(t)| < 1/5`. The acceleration at the initial point differs from the exact
tangent oscillator. A separate path with `q(t)=t`, `v(t)=1` satisfies
kinematics but changes energy by `23/1500` at `t=1/10`, showing why the
force equation matters.

## Validation and reproducible evidence

All compilation used the repository wrapper, a private reflink cache, explicit
worker identity, an unset session, and `LAKE_NO_EMIT=1`. No other worker cache
was linked writable. `private-cache.json` records the donor and checks.

- Target `build-04`: exit 0, 3,343 jobs, zero warnings in the new sources.
- Separate `build-preflight-01`: exit 0; `--no-build` cache-plan check only.
- Normal `build-full-01`: exit 0, 9,083 jobs, with `PhysProof` and both new
  modules explicit. The root's six linters reported zero errors.
- All 12 strict pure-kernel guards passed. The principal guards transitively
  cover their helper proofs. Scoped conditional-form, axiom-discharge,
  exfalso and sorry checks found no issues; both PLAIN blocks passed.
- The scholarly selftest passed six suites; enrichment selftest passed 20/20.
  The untitled audit output was redirected into this owned META directory.
- `check-preservation.py` verifies twelve predecessor, observation, root,
  toolchain and report files byte-for-byte against the exact dependency.
- Root independently reviewed the initial complete candidate and final
  differences, with PASS bound to the following exact source hashes.

| File | SHA256 |
| --- | --- |
| `TorsionalEnergy.lean` | `676f657d514bfbf28684fd23cb3f558facf5a9603d976bd6d3c7d76202491e8d` |
| `CasimirEnergyBridge.lean` | `f93b225c1c06d992e1269450e74281039f95b406717281114a7bf69f2b9e3341` |
| `build-full-01.log` | `5454b17618b7f9725ad12ec1b7b3c483f9614e63714ca4137b369db8b644a5bd` |

`validation.json`, `target-build-receipt.json`, `full-build-receipt.json`,
`independent-review.json`, `preservation.json` and `scoped-audits-final.json`
bind these results. `logs.tar.gz` and `logs-manifest.json` retain and hash
every archived raw log and attempted source snapshot. Attempts 01–03 failed
for the documented API and normalization issues; their logs, snapshots and
receipts are retained. Attempt 03 passed the theory before two bridge proof
normalizations were repaired. No statement or guard was weakened.

After unpacking the archive if needed, the evidence can be checked without
rerunning compilation:

```sh
python3 META/casimir-energy-confinement-2026-10-17/check-preservation.py
python3 META/casimir-energy-confinement-2026-10-17/finalize-evidence.py
```

To reproduce compilation separately, use the wrapper with explicit targets
and worker identity; the normal full command is recorded verbatim in the
full receipt. The recorded validation is incremental private-cache checking,
not an independent clean replay or hosted CI run.

## Source mapping and remaining work

`source-audit.md`, `primary-inputs.json` and `identifier-lookup.json` retain the
science-audit provenance for Decca et al., PRL 91, 050402 (2003),
[primary full text](https://arxiv.org/html/quant-ph/0306136v2).
Its small-angle geometry, small-amplitude/high-Q resonance and calibrated
apparatus constants do not establish this nonlinear conservative model or
identify its parameters. The ideal sphere-plane inverse-cube force and the
related gradient/pressure remain distinct observables. No new pressure or
sign conversion is asserted.

Global continuation, return time, periodicity, frequency fitting, damping,
drive, material force response, geometry/pressure conversion and laboratory
uncertainty calibration remain open here. The generic cubic remainder-to-
barrier estimate in the prior queue is also deferred; this lane evaluates its
nonlinear example's potential exactly. No new empirical values are claimed.

The integrator still owns dependency ordering, combined landing validation,
root-import decisions and publication. A signed worker submission is not an
integration or deployment receipt.
