# Borel spectral invariance from all-time evolution

The exact new helper `PhysProof.BorelPVMInvariantSubspace.projection_mem_of_expOp_invariant`
is proved for every complex Hilbert space, including the zero space. Its premise is
that a closed complex subspace is invariant under all real-time exponentials of an
actual Borel PVM; its conclusion is invariance under every Borel spectral projection.
No physical model, generator premise, or spectral-projection invariance is assumed.
No axiom declaration is added or retired in this support leaf.

## Scope and provenance

Base: fresh fetched origin/main `17f197c73417a9710c358e8d4728b5e81f939bfa`.
Branch: `codex/borel-pvm-invariant-subspace-2026-10-22`.
Owned source: `PhysProof/Analysis/UnboundedOperator/BorelPVMInvariantSubspace.lean`. Other writes are only this META directory.
Existing source bytes are unchanged. The initial proof was copied from the first
block of the author's immutable `compression-stage.lean.txt` draft in the prior
symmetric-sector investigation; the actual compression portion belongs to the
separate foundations agent and is not duplicated here. No unlanded helper imports
are needed: all dependencies are present at the recorded base.

The worker is unassigned (`PHYSPROOF_SESSION_ID` unset), explicitly identified,
with `LAKE_NO_EMIT=1`. Canonical checkout, Gemini Validation, lifecycle, reports
and publication were not touched. The private writable .lake is a reflink copy
of the completed, stopped symmetric-sector cache. This is a targeted local proof
check; full integration and publication remain the named integrator's work.

## Mathematical construction

Negative-time invariance supplies adjoint invariance. Uniqueness of the actual
orthogonal projection onto the closed subspace then proves that projection commutes
with every exponential. Reflection `2P-I` is unitary and commutes with the full
Stone generator. The PVM's own `unitaryGroup_generator` theorem supplies its genuine
representation witness, so existing Borel spectral uniqueness gives commutation
with every spectral projection. Cancelling the nonzero factor two and applying
`P x = x` establishes membership. A separate subsingleton branch handles the zero
Hilbert space without adding a Nontrivial hypothesis.

Controls use a proper closed coordinate axis in complex two-space, containing the
nonzero first basis vector. The atomic spectral evolution at energy one acts by
its exact scalar phase; at pi/2 it changes that vector by I, and the resulting
nonidentity proof compares imaginary parts. The main theorem is instantiated on
this actual axis and arbitrary Borel sets.

## Validation

`bash scripts/lake-build.sh PhysProof.Analysis.UnboundedOperator.BorelPVMInvariantSubspace`
through the preserved source-bound `build.py 05` harness: **PASS 2978 jobs**,
exit 0, all **893** Lean/config input hashes unchanged (including root PhysProof.lean
and all three configuration files), nine strict `assert_pure_kernel` guards and
zero warnings in the owned source. Inherited AntiunitaryBorelConjugation style
warnings are not altered. The printed headline closure is exactly `propext`,
`Classical.choice`, `Quot.sound`.

Source SHA256: `06221fd56e8cda0f2a02ea2bead142d58aa0b438d29e18dd094ace9b7602af72`.
Log SHA256: `0e57389fb974e834e1e487637b4b9ce5e244807c745edbe28662715b14b98851`.
Build start: `2026-10-23T02:42:16.278911+00:00`; finish: `2026-10-23T02:42:57.677641+00:00`.

All five scoped honesty scanners have zero findings. The degenerate-witness scan
runs on the owned source copy without the global classification registry, so it
establishes only that scoped source result. These heuristics supplement the explicit
mathematical review and kernel guards. Normal hooks and signing are retained.

Build01's composition rewrite failure, build02's control namespace failures and
build03's final complex-coordinate simplification failure are preserved. Build04
already passed; build05 replaces a flexible simp dependency with a typed equality.
No source was modified during any build. `preservation.json`, build manifests,
logs and independent review records form the reproducible handoff.
