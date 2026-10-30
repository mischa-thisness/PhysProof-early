# Lean 4.36 computation consumers

UnaryDecision, WordSelectors and QMAClassical compile together on Lean/Mathlib 4.36.0-rc1. This is the explicitly assigned successor task `lean436-computation-consumers-2026-10-23`, based on signed canonical-frontier checkpoint `0e6ad0bba1970b4ae175fd08f68c0da1a4b097d2` while the independent FockSpace and BoundedTransformLift ports finish.

The proof changes expose the relevant bundled machine, matrix and concrete circuit types locally; explicitly normalize the zero unary header and the CNOT permutation application; discharge definitional equalities from `convert`; and finish the tail-machine equality by reflexivity. Every machine program, circuit, theorem statement, execution bound and existing assertion remains intact.

The combined wrapper build in `build02-final.log` passed **6517 jobs**, exit 0. Its receipt records stable before/after hashes for all three owned sources and 128 borrowed compatibility sources/configs. The audit preserves **63 declaration headers**, **17 assertion commands**, all options, and **zero sorry tokens** before and after. Source whitespace validation passed. Normal Git hooks and signing were used; canonical generated catalogues remain the integrator's responsibility.

Validation used the absolute `scripts/lake-build.sh` wrapper, `LAKE_NO_EMIT=1`, `LAKE_QUIET=1`, `LEAN_NUM_THREADS=2`, and a two-CPU affinity cap. The private reused cache and the borrowed dependency source provenance are recorded in `borrowed-provenance.json`; `borrowed-inputs.json` records the complete hash set. All 128 borrowed source/config files were restored before committing. Only these three Lean files and this evidence directory belong to this submission.

This is an incremental local build with the existing in-source purity assertions, not a clean repository build, independent multi-kernel certification, canonical integration or publication. The five source repairs in the predecessor checkpoint remain a separately scoped dependency. Reconstruct the recorded compatibility inputs before running `validate.py`; the branch intentionally does not carry the global 4.36 pin changes.
