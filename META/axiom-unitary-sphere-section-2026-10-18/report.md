# SU(n) sphere-section construction

The new `UnitarySphereSection.lean` constructs continuous special-unitary sections of the first-column map over both punctured complex unit spheres, in every matrix dimension at least two. The rank-one reflection has the prescribed column; a correction on the second diagonal entry gives determinant one. The second chart uses the antipodal map and a fixed special-unitary pole reversal.

This is a complete proof component for the parent SU(n) simple-connectivity retirement. It does not itself replace the existing axiom. No existing theorem statement or source file was modified.

## API

Namespace `PhysProof.SpecialUnitarySphere`:

- `SU n` is Mathlib's `Matrix.specialUnitaryGroup (Fin n) ℂ`.
- `Sphere n` is the unit sphere in `EuclideanSpace ℂ (Fin n)`.
- `pole n`, `firstColumn n`, `firstColumn_apply`, `pole_apply`, `continuous_firstColumn`.
- `northBase n = {pole n}ᶜ`, `southBase n = {-pole n}ᶜ`, with openness and cover proofs.
- `northSection n : C(northBase (n+1), SU(n+2))` and `southSection n`.
- `firstColumn_northSection`, `firstColumn_southSection`, and `firstColumn_surjective`.
- `northSection_quarterTurn`: at the second unit vector in ℂ², the section equals the genuine rotation matrix `[[0,-1],[1,0]]`.

## Validation

Targeted wrapper build 08 succeeded with 3287 jobs. All ten pure-kernel guards passed, including both continuous sections, both right-inverse equations, surjectivity, and the explicit SU(2) matrix control. The file has no axiom declarations and no admitted proof terms. The only project import is the kernel-dependency guard command; mathematical dependencies are Mathlib.

Builds 01–04 fixed pinned Mathlib API/simplifier differences. Build 05 passed the full sections. Builds 06–07 exposed only simplification issues in the explicit matrix control. Build 08 passed the final source. All successful and failed logs are retained. Full root-module validation and axiom retirement belong to the assembly/integration lane.

## Ownership and provenance

Fresh worktree started from `738ac9695d006856147b3abe485aed8c36e7ecd3` (fetched `origin/main`), with private copy-on-write `.lake`. Exact source and META paths were claimed before writing. This worker was not assigned a session number and used `LAKE_NO_EMIT=1`. Gemini's SU2Sphere/SOConnectivity/SU2Irreps and Claude's submitted scopes were preserved.

The rank-one construction and Lean proofs were authored for this task. No external Lean source was ported. `validation.json` binds the successful log to the exact source hash. Commit, push, submission, integration, and publication are distinct grades.

In plain language: each unit vector can be completed continuously to a volume-preserving unitary coordinate frame, provided one pole is removed. Two choices of removed pole cover the entire sphere. Confidence in this analogy: 95/100; “volume-preserving” here means complex determinant one, not an assertion about a physical gauge model.
