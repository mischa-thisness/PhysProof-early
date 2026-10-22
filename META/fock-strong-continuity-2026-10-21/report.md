# Fock implementer strong continuity

The new generic theorem proves continuous orbits on the completed Bose Fock
space from continuous one-particle label orbits, vacuum invariance and genuine
finite-particle Segal covariance. The label set needs dense complex span, not
density as a set. No translation generator, Stone tie, domain invariance of the
implementer or continuity of an unbounded Segal field is assumed.

This is a supporting mathematical result. It does not itself remove a ScalarField
axiom, construct a representation, establish the actual mass-shell phase law or
claim integration/publication. Those adapters remain with their respective owners.

## Source and ownership

- Author: Codex, agent `/root/axiom_triage_foundations`.
- Investigation: `fock-strong-continuity-2026-10-21`; no session assigned.
- Worktree: `/home/mischa/.codex/worktrees/fock-strong-continuity/PhysProof`.
- Branch: `codex/fock-strong-continuity-2026-10-21`.
- Exact reviewed dependency base: `93e2ea0a2b73d85174f12f3d8038e297c269c3f0`,
  submitted FockIsometricIntertwiner. This is an explicit dependency lane rather
  than unrelated work based on a private branch.
- Owned source: `PhysProof/Physics/QFT/FreeField/FockStrongContinuity.lean`.
- Owned evidence: this META directory. No existing Lean files changed.
- Source SHA256: `16d7200aa2ae508570211910b9c8bfceaba82a212fed1478f0924c46bf38d012`.

Gemini retains its Validation scopes and canonical session 989. Claude's Lean
4.35 assessment is separate. This worker does not run global lifecycle, reserve
a session, update canonical reports, integrate to main or publish.

## Mathematics and consumer API

Namespace `PhysProof.FockStrongContinuity` exports:

1. `continuous_orbit_of_dense_isometry`: a neighborhood-based three-epsilon
   argument for an arbitrary topological parameter space and pseudometric
   source/target spaces. Isometries give a uniform error bound independent of
   the parameter.
2. `continuous_orbit_pureSpan_of_covariance`: the existing exact pure-tensor
   action and the bounded continuous multilinear pure-tensor map give continuous
   orbits on allowed tensors, then linear induction gives their span.
3. `continuous_orbit_of_covariance`: the actual completed pure-span density and
   the existing covariance-to-isometry theorem discharge the generic completion
   argument. No assumption of the full-Fock conclusion is introduced.
4. `continuous_orbit_of_indexed_covariance`: the same theorem with `R : ι → h`
   and dense complex span of `Set.range R`, for direct consumption by ScalarField.

The indexed theorem takes `T : α → h →ₗᵢ[ℂ] h`, bounded complex-linear maps
`U : α → BoseFockSpace h →L[ℂ] BoseFockSpace h`, vacuum invariance and covariance
on every finite-particle vector, and continuity of each `a ↦ T a (R f)`. It proves
continuity of `a ↦ U a x` for every completed Fock vector `x`.

Consumer order: establish the actual mass-shell translation label continuity,
instantiate the already submitted one-particle rigidity isometry, apply this
theorem, and bundle actual translations as a strongly continuous unitary group.
The existing energy-momentum data and Stone tie must not be used to prove those
continuity premises.

## Validation and controls

`python3 META/fock-strong-continuity-2026-10-21/run-build.py build04` runs exactly
`bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.FockStrongContinuity`
with `LAKE_NO_EMIT=1`, explicit worker identity and session unset.

- Final wrapper: **PASS, 8,276 jobs**, exit 0, 7.024 seconds.
- All **878** captured Lean/config input hashes unchanged through the build.
- **Nine strict `assert_pure_kernel` guards** pass. The printed indexed theorem
  closure is exactly `propext`, `Classical.choice`, `Quot.sound`.
- No warnings in the owned source; inherited dependency warnings remain in the
  complete logs and are not described as globally clean.
- Final uncompressed log SHA256:
  `438c2c10999e86467d423a8fa5f7be39b652457b703ca1f2c4623a24549b8e47`.
- All attempts retained as gzip logs with original hash receipts: build01 failed
  on an inferred neighborhood type and `.continuous` versus `.cont`; build02
  passed the core; build03 passed initial controls; build04 added and passed the
  explicit nonconstant-curve control. No failed attempt is presented as a pass.
- Scoped conditional-form, axiom-discharge, exfalso-vacuity and unused-hypothesis
  scans have zero findings. The additional degenerate-witness corpus scan has
  zero findings but deliberately has no project registry or sorry database;
  it is not a global registry audit. See `scans.json` and raw outputs.
- `git diff --check` passed.

The controls include real labels inside complex one-mode Fock space, the actual
nonzero vacuum, a continuous two-particle curve whose values at zero and one are
proved distinct, and a discontinuous family of genuine real isometries fixing
zero. The last family has continuous orbits on the zero singleton but not on
all vectors, demonstrating that the dense-set premise in the completion step
cannot be omitted.

The cache is a private writable copy-on-write seed from the completed intertwiner
worktree. No cache symlink, publishing credentials or fabricated timestamps were
used. Lake checked the dependency graph and compiled this new module. This is
local wrapper-build and strict dependency-closure evidence, not an independent
clean checkout kernel replay.

## Independent review and handoff

Parent `/root` read the full mathematical source and imported interfaces, then
independently rehashed all 878 final inputs and the final build log. Its final
review passes at the exact source hash above, including the genuine nonconstant
two-particle control. Physics independently reviewed the core, indexed interface
and initial controls. Exact review scope is retained in `independent-review.json`.

Integrate only the fixed signed submission from the registry after the consumer
owner verifies the interface and the combined wrapper build. No root import or
canonical count edit is included in this worker's scope.

In plain language: the action is first checked on finite combinations of simple
particle states. Every completed state can be approximated by these, and an
isometry never magnifies the approximation error. That uniform bound lets
continuity pass to the whole space. Analogy confidence: 95/100; the analogy omits
the neighborhood formulation needed for arbitrary parameter topologies.

The useful change in expectation is that strong continuity does not require
passing an unbounded field through a limit. Exact pure tensors and the already
proved bounded implementer isometry suffice. Actual Fourier-phase continuity
and the canonical generator construction remain separate proof obligations.

## Final review followup — 2026-10-22 UTC

Signed, pushed source checkpoint: `a58200f49005723b6816725e6edea53b8bff7cd5`.
Physics independently confirmed the final source hash and the added explicit
nonconstant-curve proof, and rehashed the build04 log against its receipt. Both
independent reviewers therefore pass the final source, with no requested changes.
The normal commit hooks passed; the sorry-db guard emitted its expected
nonblocking drift warning because canonical catalogue regeneration belongs to
the integrator. This worker did not modify that catalogue.
