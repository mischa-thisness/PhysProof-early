# Actual finite-torus nondegeneracy

Investigation: m2-torus-nondegenerate-2026-10-12. Submission session: 943. All completed builds: explicitly unassigned.
Owner: Codex torus-nondegeneracy proof worker.
Branch: codex/m2-torus-nondegenerate.
Worktree: /home/mischa/.codex/worktrees/m2-torus-nondegenerate/PhysProof.
Approved predecessor: 8fb3a5bb632cffe4dc3e4a1660ae5312b106cbbd.
The registry submission binds the fixed signed commit containing this receipt.

Only PhysProof/Physics/QFT/Constructive/WilsonTorusNondegenerate.lean and this
META folder are added. Existing statements and canonical records are preserved.

The generic theorem proves positive variance for a continuous nonconstant real
observable on finite SU(N) configurations under the actual Wilson law at every
real beta. Its continuous weighted centered square is integrable by compactness;
a nonconstant witness makes it positive somewhere, and open-positive product Haar
makes its integral positive. Exact Gibbs normalization transfers this to variance.

The concrete witnesses are the existing separated d2,L4 pair and a genuine d4,L4
SU(2) pair in plane01 at (0,0,0,0) and (2,1,0,0). The latter have actual disjoint
four-link supports and disjoint touching sets. Their normalized traces are
continuous, bounded by 1, local on those supports, invariant under actual siteGauge,
and equal to both 1 and -1 on explicit configurations. Each individual variance
is strictly positive for every real beta. Zero and negative coupling controls are
included; no claim about positive singleton Haar mass or nonzero cross covariance
is made.

## Validation

Final source SHA256:
1dd7b0f360d3affbd9ddd7d1edc130c1d3c9a98a4e0938bdf2593cb963393fa0.

```sh
env -u PHYSPROOF_SESSION_ID -u SESSION_ID \
  PHYSPROOF_AGENT="Codex torus-nondegeneracy proof worker" \
  PHYSPROOF_INVESTIGATION_ID=m2-torus-nondegenerate-2026-10-12 LAKE_NO_EMIT=1 \
  bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonTorusNondegenerate
```

Attempt 3 passed 3364 jobs, with an actual new-module build of 57 seconds and no
module warnings or errors. Six no-sorry and 21 pure-kernel guards passed; four
printed closures contain only propext, Classical.choice and Quot.sound.
Full logs for all three attempts are losslessly compressed, with exact source
snapshots, source hashes, command/environment records, exits and compressed/raw
log hashes. build-summary.log is explicitly an excerpt. The first failure and
second warning were only docstring/comment placement; theorem statements and
proof bodies were unchanged. Every attempt remains attributed to a null session. The coordinator assigned
session 943 only after all builds, for subsequent submission actions.

Independent mathematical draft review and final exact-source/evidence review
are recorded separately in validation.json. The compiler/cache slot was released
after the final target completed.

## Integration

Requested root import:
`import PhysProof.Physics.QFT.Constructive.WilsonTorusNondegenerate`.
The named integrator owns root imports, full build, canonical records and publication.
This worker has not run lifecycle or canonical report generation.

The generic strong-coupling decay consumer is a separate worker unit. An explicit
four-dimensional SeparatedAt 1 and covariance instantiation can consume this geometry
once that dependency is integrated. These results do not prove a continuum limit,
positive cross covariance or a mass gap.
