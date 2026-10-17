# Finite Page–Wootters clock POVM

Author: Codex finite clock POVM worker, 2026-10-17.
Task: `page-wootters-clock-povm-2026-10-17`.
Branch: `codex/page-wootters-clock-povm`.
Reviewed dependency: `859b96dfef81e16890ff3da48723b809daeca0a7`
(`page-wootters-conditioning-2026-10-17`).

## Result and assumptions

The new theory constructs actual positive, complete two-outcome clock effects
and four-outcome joint effects from a finite normalized distribution of angular
offsets. A normalized bipartite amplitude matrix is mapped to a density matrix;
its joint Born probabilities are derived before conditioning. For the singlet,
the clock event has probability one half at every setting. The conditional fringe
then follows from the doubled-angle cosine and sine moments of the response.
The response law and its independence from the input are explicit model inputs.

The bridge proves attained extrema at zero and pi/2 when the sine moment is zero
and the cosine moment is nonnegative, with contrast equal to the cosine moment.
An inhabited equal-offset +/-pi/6 response has contrast one half and an effect
with diagonal entries three quarters and one quarter, so it is nonprojective.
Every one of its four joint outcomes has positive probability. A sharp clock on
a different, explicitly normalized mixed state has exactly the same four-outcome
law at every setting. This is a nonidentification result for the restricted
readout, not a claim that all quantum measurements fail to distinguish the states.

No earlier source file, stored observation, theorem type, root import or toolchain
file was changed. `preservation.json` records nine exact file comparisons to the
dependency; `check-preservation.py` reproduces them and checks final source hashes.
Only the two new Lean modules and this task's META directory are owned additions.

## Validation and review

- Final target `build-11`: PASS, 8,320 jobs, both modules, zero owned warnings.
- Normal full `build-full-01`: PASS, 9,083 jobs, explicit `PhysProof` and both new
  modules, zero errors from the six root linters.
- All 38 strict `assert_pure_kernel` guards passed. No guard or linter is disabled.
- Separate `build-preflight-01 --no-build` confirmed the cache plan; it is not used
  as the normal full-build result.
- Scoped conditional-form, axiom-discharge and exfalso audits found no issues;
  both PLAIN blocks are valid. Scholarly and enrichment self-tests passed.
- Independent collaborator `/root/dashboard_refresh_audit` reviewed the actual
  measurements, normalization, phase moments, nonidentification control and
  primary-source boundaries. `independent-review.json` binds the final exact bytes.

Theory SHA256:
`555bfa56264bc75ade86d3c7619cd4d61b1f80ad41b79d2a6c93545b2c1ba412`.
Bridge SHA256:
`8d00a4ea8fa709e00276fb27215e2d038bac7b3100a0690f42e4cae5cfd48c91`.

The full receipt names the exact wrapper command, frozen before/after source
hashes and final raw log. `logs.tar.gz` retains successful, failed and interrupted
attempt logs, wrapper sidecars, source snapshots and diagnostic output;
`logs-manifest.json` verifies every archived member and the archive itself.
These are local incremental private-cache builds and axiom-closure checks, not an
independent clean-environment replay or hosted CI result.

## Failures retained and repaired

Early attempts exposed representation rewrites and costly expanded matrix proofs.
A diagnostic checkpoint indentation error initially hid progress; absent files
did not establish an import bottleneck. Working checkpoints then localized the
joint-completeness expansion, which was replaced by entrywise reuse of the already
proved clock completeness. A later true-clock branch needed explicit finite-index
normalization. Attempt 06's captured stream was still rendering an error when its
verified owned child was interrupted; profiler overhead remains unproven.

The first simp-only cleanup missed required unfolding and strict guards correctly
rejected its dependent failed proofs. A passing baseline was preserved before
final lint cleanup. The final proof reuses the inherited rotation-unitarity
identity, with its name qualified and line wrapped. All source statements and
model premises are preserved. See `diagnostic-04.md`, failed attempt receipts,
termination records, snapshots and `reflections.md`; no diagnostic IO or profiling
options remain in the final Lean source.

## Source and permanent limits

The primary source is Moreva et al., [arXiv:1310.4691v1](https://arxiv.org/html/1310.4691v1),
Physical Review A 89, 052122 (2014), DOI 10.1103/PhysRevA.89.052122. The inspected
PDF and text hashes were rechecked against the reviewed dependency. Its general
POVM conditioning framework motivates this model; its GPPT initial projection
and abstract-time-averaged two-time estimator are not identified with a random
setting-offset law. The v1 Eq. 11 integral/right-side mismatch at zero delay is
explicitly retained and no false source equality is imported.

The old 0.85 +/-0.10 and 0.95 +/-0.05 uncertainty provenance, observer-label
reversal, global-fidelity versus reduced-state distinction, experimental delays,
losses, tomography and two-time calibration remain unresolved. No mixed-density
dynamical stationarity bridge or opaque Wheeler–DeWitt mechanism is discharged.
The response example does not recalibrate or authenticate historical observations.

The designated integrator remains responsible for dependency ordering, any root
imports, combined landing checks and publication. This worker has no assigned
session and used `LAKE_NO_EMIT=1`; no global lifecycle or deployment was run.
