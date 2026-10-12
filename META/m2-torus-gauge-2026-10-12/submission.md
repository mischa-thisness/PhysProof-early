# Finite-torus gauge invariance and local observable controls

Investigation: m2-torus-gauge-2026-10-12. Assigned session: 942.
Owner: Codex torus-gauge proof worker.
Branch: codex/m2-torus-gauge.
Worktree: /home/mischa/.codex/worktrees/m2-torus-gauge/PhysProof.
Base commit: c608f8cf499495f4a6720ad008da9790b6692e54.
The coordination submission records the fixed signed tip containing this receipt.

## Owned paths and preserved statements

Only PhysProof/Physics/QFT/Constructive/WilsonTorusGauge.lean and
META/m2-torus-gauge-2026-10-12 are added. No existing Lean statement, canonical
report, journal, road record, or root import is modified.

The new module proves the actual siteGauge action on Edge d L SU(N) links,
its group laws and fixed-gauge continuity/measurability, conjugation of the
actual plaqTuple holonomy using its far corner, genuine matrix trace and
normalized observable/action invariance, and finite-sum full torus action
invariance. Locality is Mathlib's root-namespace DependsOn on actual plaqEdges.
The side-four SU(2) controls use full plaquette supports at (0,0) and (2,1):
each support has four links, each touching set has five plaquettes, the support
and touching sets are disjoint, and each observable attains both 1 and -1.
The generic invariance also applies to repeated links at side length one.

## Validation and review

Exact source SHA256:
e8dd4b783d5ec5667e49f0287acca70d075458fae87cacacea7ab616213b37ea.

Targeted wrapper:

```sh
env -u SESSION_ID PHYSPROOF_AGENT="Codex torus-gauge proof worker" \
  PHYSPROOF_INVESTIGATION_ID=m2-torus-gauge-2026-10-12 \
  PHYSPROOF_SESSION_ID=942 LAKE_NO_EMIT=1 \
  bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonTorusGauge
```

Attempt 3 passed: 3317 jobs, actual module built in 3.0 seconds, no module
warnings/errors, 6 no-sorry guards, 28 pure-kernel guards. Four printed
closures contain only propext, Classical.choice and Quot.sound.
Full lossless build logs, their source hashes, command/environment records and
exit codes are retained. Attempts 1 and 2 failed on elaboration and API details;
dependent placeholders were rejected by the guards. No statement was weakened.
validation.json binds the exact source to the successful compressed full log.
build-summary.log is explicitly an excerpt.

The coordinator independently reviewed the first draft as mathematically sound
within the approved scope. Final exact-source/evidence review is recorded in
validation.json. All builds were explicitly assigned to session 942; the initial
claim and source-preparation history remain null/unassigned.

## Integration and remaining work

Requested root import:
`import PhysProof.Physics.QFT.Constructive.WilsonTorusGauge`.
The designated integrator owns the full build, root import, integration and
publication. This worker has not run global lifecycle or report generation.

This unit makes no probability-law gauge invariance, general-loop invariance,
positive-variance, covariance, correlation-decay, continuum or mass-gap claim.
Pointwise nonconstancy does not assert positive singleton Haar mass. The
independent actual cluster-swap/covariance assembly remains separate work.
