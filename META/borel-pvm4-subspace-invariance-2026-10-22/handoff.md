# Joint Borel projection invariance from coordinate marginals

For a genuine four-component Borel PVM on a complete complex Hilbert space, preservation of a closed linear subspace by every coordinate marginal projection implies preservation by every joint Borel projection. The theorem covers arbitrary Borel sets and full completed Hilbert spaces. It does not assume joint invariance, a spectral support condition, or a generator relation.

- Base: `17f197c73417a9710c358e8d4728b5e81f939bfa`.
- Branch: `codex/borel-pvm4-subspace-invariance-2026-10-22`.
- Exact owned paths: new `PhysProof/Analysis/SpectralTheory/BorelPVM4SubspaceInvariance.lean` and this META directory.
- Final source SHA256: `0f73f52eb2148b766d4f1c822898774b036562751f1b86389fd53836a7b3187d`.
- Final wrapper: `bash scripts/lake-build.sh PhysProof.Analysis.SpectralTheory.BorelPVM4SubspaceInvariance`, build04, exit 0, **2928 jobs**.
- Full log SHA256: `10d25fef2732c91453b4b79a3c9bc7427330f4690faba5c200f5375e6a1e51d7`.
- All 893 Lean/config input hashes and actual mtimes were unchanged during the build. Private COW cache, no assigned session, `LAKE_NO_EMIT=1`, four Lean threads. This is a local targeted wrapper build, not an independent clean replay or full integration build.
- Nine strict pure-kernel guards. The printed main closure contains only `propext`, `Classical.choice`, `Quot.sound`. Zero owned-source warnings; inherited dependency warnings remain visible in the complete log.
- Four exact-source scoped honesty scans: zero findings. No axiom or hole added; no existing source or statement changed.

## API and mathematical route

Primary export: `PhysProof.BorelPVM4SubspaceInvariance.proj_mem_of_marginals Q K hK hcoord S hS x hx`. Here `hK` is actual closedness of the submodule, and `hcoord` states preservation only by the four coordinate marginal PVMs. No finite dimensionality, separability, or finite-support hypothesis appears.

The good sets explicitly include original Borel measurability. Complement closure follows from binary additivity, intersection from the PVM product law, and arbitrary countable unions from disjointification plus strong convergence into the closed subspace. The coordinate slabs generate the actual product measurable space by Mathlib's `MeasurableSpace.pi_eq_generateFrom_projections`.

Supporting exports `PhysProof.BorelPVM4.proj_finite_sum`, `proj_pair_add`, and `proj_compl` adapt existing one-dimensional repository arguments to the actual four-component PVM. No original file was edited.

The concrete control uses a proper nonzero closed coordinate axis in complex two-space and a genuine atomic PVM. It proves preservation of the axis and an actually retained nonzero vector. It is explicitly an atomic control, not a continuous-spectrum or free-field construction.

## Coordination, evidence, and limits

Fresh seats/status and shared claims were inspected before writing. The exact claim remains owned by `Codex Borel PVM subspace worker`; its private credential is outside the checkout. Gemini Validation and Claude scopes were preserved. No canonical checkout, lifecycle, publication, or other agent's source was changed.

Failed build01–03 logs and input manifests are retained. The repairs supplied an explicit intersection measurability argument and simplified the atomic control; no statement was weakened. Parent and analysis peer independently reviewed the entire mathematical source. The analysis review was rebound to the final source and log; see `independent-review.md`.

This support theorem itself retires no existing axiom. It supplies the all-Borel invariance step for the separately constructed symmetric-sector PVM. Full integration, the Scalar adapter, eventual axiom retirement, and publication remain distinct coordinator obligations.
