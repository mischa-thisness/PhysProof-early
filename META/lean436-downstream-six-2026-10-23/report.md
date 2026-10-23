# Lean 4.36 downstream compatibility: geometry, measure, and dynamics

Worker `codex/lean436-trust-audit-2026-10-23`; base
`a1386fddfc45ea6d05658a2470c226073400942d`. This base merges the reviewed
`4d89209fc0d1ca6ffcdad3ca970c1c00a06edea3` dependency chain after the submitted
computation port `a0fe4503dcba37d7ce09174c7da5f93f49175e3a`.

The six claimed modules are Curvature, MatrixHorizontalLift, MinlosSupport,
CylindricalExtension, HilleYosida, and Hamiltonian. The port preserves their
existing definitions, theorem statements and 817 `assert_pure_kernel` /
`assert_no_sorry` command lines. No admissions, axioms, native-evaluation tactics,
or global transparency compatibility options were added.

Curvature explicitly installs Mathlib's associative-ring Lie bracket instance
locally, and unfolds the existing complex Jacobi sum in the real-cast proof.
MatrixHorizontalLift uses renamed Unitary/order APIs, explicit function and norm
coercion conversions, and the existing conjugate-transpose continuity proof
registered for the topology projected from `Matrix.linftyOpNormedRing`. The
matrix norm and derivative hypotheses stay the same. The measure modules use
the new finite-sum names, product measurability characterization, and probability
map instance. Function evaluation in HilleYosida and composition in Hamiltonian
are made explicit. No-progress simplifications are removed.

`build06-command.json` records the final combined command, inputs, environment,
exit and before/after source stability. The successful combined wrapper build
ends with `Build completed successfully (18149 jobs).` and exit 0. The final
source whitespace check passes. The previous diagnostic builds are retained,
including failed elaboration attempts and the successful matrix-only build.
Existing module-system, style and deprecation warnings remain visible.

All builds use the absolute worker `scripts/lake-build.sh`, `LAKE_NO_EMIT=1`,
`LAKE_QUIET=1`, and `LEAN_NUM_THREADS=2`. The private package/project cache is
reused from the previous computation batch; there are no shared writable cache
symlinks. The coordinator's completed Adjoint, Lagrangian, DeterminantDerivative,
and PrincipalBundle source repairs were privately copied only for validation.
Their exact hashes are recorded alongside the effective 4.36 toolchain,
lakefile and manifest. These four dependency files and all three root config
files are restored before this worker commit; the coordinator owns their
integration. The commit therefore requires the upgrade configuration and those
repairs, and does not upgrade the baseline's pins on its own.

This receipt establishes a local combined targeted build and execution of the
existing purity/no-sorry assertions. It does not establish a clean full-project
build, external strict multi-kernel certification, integration, or publication.
