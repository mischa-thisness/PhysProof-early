# Branching-state fidelity handoff

The submission derives the sharp product-fidelity ceiling of a balanced state with nonorthogonal local branches, then computes the actual photon-5 bipartition of the ideal six-qubit target for Chen setting B. The explicit normalized product reaches `(5 + sqrt(5)) / 8`. A convex mixture of that product and a crossed zero-fidelity product reproduces every scalar in the retained B measurement interval. Consequently the stored scalar alone does not certify genuine multipartite entanglement. This does not identify the experimental density matrix or assert that the experimental state is separable.

Worker branch: `codex/branching-state-fidelity`. Task: `branching-state-fidelity-2026-10-17`. Exact reviewed predecessor: `fb5104bd273bf8963cfdf2a7aeea486ae4fd73ea`, dependency task `ghz-bipartition-map-2026-10-17`. The signed commit containing this handoff and the registry submission identify the fixed candidate SHA. Integration must retain the predecessor dependency.

Owned paths:

- `PhysProof/Physics/Quantum/BranchingStateFidelity.lean`
- `PhysProof/Validation/QuantumInfo/QDBranchingBBridge.lean`
- `META/branching-state-fidelity-2026-10-17/`

No existing Lean file, measurement, type, proof body, admission, root import, or canonical generated store was changed. Four predecessor theory/validation files are separately byte-compared in `scoped-checks.json`; the whole tracked diff before staging was empty because this task adds only new files.

Validation:

- Target build 15: exit 0, 8351 jobs, 29 pure-kernel guards. Final header-only correction followed, bound in `metadata-correction.json`.
- Full build 16: `bash scripts/lake-build.sh PhysProof PhysProof.Physics.Quantum.BranchingStateFidelity PhysProof.Validation.QuantumInfo.QDBranchingBBridge`; exit 0, 9083 jobs. Environment unsets `PHYSPROOF_SESSION_ID`, sets worker identity/investigation and `LAKE_NO_EMIT=1`. Both new sources remained byte-identical before/after the full run.
- Exact full log: archive member `build-16-full.log` in `logs.tar.gz`; raw log and archive hashes bind in `full-build-receipt.json` and `logs-manifest.json`. All 12 failed build attempts remain archived. Exact failed candidate sources are preserved from attempt 11 onward; earlier failures retain diagnostic logs, not invented source snapshots.
- Scoped conditional-form, axiom-discharge and exfalso checks: no findings, 37 declarations scanned. No new sorry, axiom or native decision procedure.
- Science-audit helper self-tests: 6 suites and 20 tests passed. Offline untitled audit exits 0 but retains 56 pre-existing suspected reference mismatches.
- Independent root review PASS at frozen mathematical sources, then metadata-only correction verified separately. `review.md` and `source-audit.md` state the correspondence and limits.

Final source SHA-256:

- Theory: `7f41a00125c059456130e1aabf8da3e76c98dad6101fd13b0f323b30b672239a`
- Bridge: `bb0ee9a23c497cae5c83475d368e9f195b9e3ed80b059a879e49f90a2b3fd697`

The product bound is sharp at one explicit physical cut. It supplies a lower bound on any valid global biseparable ceiling; it is not a formal upper bound over all 31 nontrivial unordered cuts. Calibration, statistical coverage, tomography reconstruction and density-operator ensemble equivalence remain outside this result. The source's stored interval is not promoted to a confidence guarantee. Local cached compilation is not clean-room replay, hosted CI, integration or publication.

Publication and main integration remain with the named integrator. This worker used no global session lifecycle, activity emitter, canonical regeneration, deployment or external messaging. See `journal.md` and `reflection.md` for authored process and limitations.
