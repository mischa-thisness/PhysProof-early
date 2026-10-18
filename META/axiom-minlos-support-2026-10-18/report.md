# Minlos Gaussian and Hilbertian support port

This worker ports the finite-dimensional Gaussian averaging estimates and
Hilbertian-seminorm identities needed by the Minlos concentration construction.
It proves a concrete real-line nuclear-space control. It does not itself replace
`minlos_extension_axiom`; concentration, measurable projection and assembly are
separate worker lanes.

## Scope and dependency

- Worker: `Codex Minlos support worker`.
- Investigation and registry task: `axiom-minlos-support-2026-10-18`.
- Worktree: `/home/mischa/.codex/worktrees/axiom-minlos-support/PhysProof`.
- Branch: `codex/axiom-minlos-support-2026-10-18`.
- Claimed source: `PhysProof/Analysis/Measure/MinlosSupport.lean`.
- Claimed records: `META/axiom-minlos-support-2026-10-18`.
- Base: `738ac9695d006856147b3abe485aed8c36e7ecd3` from fetched `origin/main`.
- Reviewed predecessor: `eb766033457c5648df1e812f4d7879d916f0c0d4`, the
  `CylindricalBasic.lean` extraction. The definitions match the pre-Minlos portion
  of the original cylindrical module exactly; the extracted section has its own
  namespace end and kernel guards. This dependency prevents an import cycle.

The active Gemini lifecycle owns session 977. This is an unassigned worker lane:
builds set `LAKE_NO_EMIT=1` and do not assign themselves that session. The worker
uses a private copy-on-write `.lake` cache and waits for the existing machine-wide
`lean4checker` process before starting compilation. Concurrent concentration,
projection/assembly, ScalarField and Claude claims are outside this worker's scope.

## Mathematical content and source

The upstream is [Douglas's bochner repository](https://github.com/mrdouglasny/bochner)
at exact revision `58405ecd328cf8383a1c0b53d37605fe61a0b3f6`. The relevant
source snapshots and the upstream Apache 2.0 license are preserved in `upstream/`.
Their hashes, source paths and adaptation notes are in `provenance.json`.

The port retains the Gaussian-density integrability and positive normalization
lemmas, Gaussian/characteristic-function Fubini identity, positive-operator
quadratic-form moment bound, and quadratic-form integrability. The latter bound
uses finite-dimensional spectral decomposition and Gaussian directional second
moments. It assumes neither Minlos nor the existence of a continuous-dual measure.

For Hilbertian seminorms it retains polarization, additivity, real homogeneity,
symmetry and finite Pythagoras for orthonormal families. These root-namespaced
`Seminorm` declarations reuse the definitions in `CylindricalBasic` unchanged.

The real-line control uses the constant norm-seminorm family. Its topology is the
usual norm topology. In the Hilbert-Schmidt estimate an orthonormal pair would
have two nonzero real values whose product is zero, a contradiction; hence every
orthonormal family has at most one member and squared norm sum at most one.

No theorem is weakened, no premise assumes Minlos, and no axiom or `sorry` is
introduced. Four concrete inline examples check positive Gaussian normalization,
polarization at 3 and 4, the real parallelogram identity, and one-vector Pythagoras.
Strict `assert_pure_kernel` commands check the public supporting results and the
real nuclear-space control transitively.

## Validation

The targeted wrapper build passed with exit code 0: `Build completed successfully
(3468 jobs).` The 14 transitive pure-kernel guards and four inline examples passed,
including `PhysProof.isHilbertNuclear_real`. Source/dependency hashes captured
before the successful run still match. `validation.json` binds the source hashes,
command and complete `build-03.log` hash. This is local targeted compilation,
not exact-commit `lean4checker` replay.

Two failed attempts remain preserved. Build 01 revealed the explicit
`ProbabilityMeasure` import and pinned `integral_finset_sum` name; build 02 exposed
an obsolete `Pi.mul_apply` rewrite and an implicit natural scalar in the inline
example. These compatibility issues were repaired without altering theorem
statements. The successful build retains upstream flexible-tactic and
`show`/`change` style warnings, with no errors.

The requested command is:

```sh
env PHYSPROOF_AGENT='Codex Minlos support worker' \
  PHYSPROOF_COORDINATION_ROLE=worker \
  PHYSPROOF_INVESTIGATION_ID=axiom-minlos-support-2026-10-18 \
  LAKE_NO_EMIT=1 LAKE_QUIET=1 \
  LAKE_BUILD_LOG=META/axiom-minlos-support-2026-10-18/build-03.log \
  bash scripts/lake-build.sh PhysProof.Analysis.Measure.MinlosSupport
```

## Integration handoff

The concentration worker needs this leaf before compiling its construction. The
assembly worker will integrate the final exact submitted SHA and perform the full
build and final Minlos axiom audit. Worker compilation, integration, exact-commit
kernel replay, hosted CI and publication remain separate grades of evidence.
