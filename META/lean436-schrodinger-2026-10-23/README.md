# Schrödinger proof migration to Lean 4.36

Base: signed `e4036e68416bb19ebc35301af2ab526afba8c4c0`. Owned source: `PhysProof/Physics/Quantum/SchrodingerEquation.lean`.

Two private proof bodies now normalize the operator scalar action explicitly and transport the derivative through `HasDerivAt.congr_deriv`. Definitions, theorem types and physical scope are unchanged. `audit-source.py` reproduces preservation of **13 named headers, four computational definitions, six guards and all existing options**. Admission, axiom, native_decide and unsafe code tokens remain zero.

`build01` passes the module through the absolute owned wrapper: **18,269 jobs, exit 0, 83.51 seconds, all source/config hashes unchanged**. The final tracked source matches the passing private-preview source. Normal dependency/module/header/deprecation warnings remain.

The private cache was copied from this worker's completed quantum-three preview; all tracked Lean sources and Lake config were replaced by exact signed e403 bytes before the proof edit. Ten package revisions match the manifest and tracked package sources are clean. The other 79 modules in the recursive PhysProof import closure match signed e403. No root or canonical checkout was changed.

Full-project validation, external kernel replay, canonical integration and publication remain separate. Materials review updates are deferred at the coordinator's request.
