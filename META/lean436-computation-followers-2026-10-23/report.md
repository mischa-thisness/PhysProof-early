# Lean 4.36 computation follower migration

Twelve computation modules compile on Lean/Mathlib 4.36.0-rc1 with their original statements and guards. This worker branch starts at frozen canonical `d51a094084613af61f0ade24dea61fe793e8312c` and depends on the root upgrade task `lean436-upgrade-2026-10-23`. Ownership is recorded by `lean436-computation-followers-2026-10-23` (eleven files and this evidence directory) and `lean436-tableau-indexing-2026-10-23` (the additional exact TableauIndexing file).

The changes expose bundled machine/configuration and matrix definitions locally to Lean 4.36's implicit transparency mode. Trace proofs explicitly discharge definitional equalities emitted by `convert`; other fixes normalize list replication, zero headers, function composition, identity maps, and the decoder's Option bind. Tableau indexing states the intermediate composition at its exact dependent type. No machine program, numerical runtime bound, theorem statement, finite spectral countermodel, admission, global option, or axiom was changed.

`build04-final.log` reports **Build completed successfully (6821 jobs)**, exit 0, for all twelve named targets. The check ran through the absolute `scripts/lake-build.sh` wrapper with `LAKE_NO_EMIT=1`, `LAKE_QUIET=1`, `LEAN_NUM_THREADS=2`, and process affinity restricted to CPUs 2 and 3. The final before/after receipt confirms stable hashes for all twelve owned files and all 98 borrowed inputs. The lexical statement audit and reviewed source diff preserve **475 declaration headers**, **114 assertion commands**, all existing options, and **zero sorry tokens** before and after.

Validation privately reused 95 compatibility source ports, three Lean/Lake pin files, and completed dependency/build artifacts from the coordinator's frozen downstream preview. `borrowed-inputs.json` records the hashes and provenance; no shared cache or source symlink was used. All 98 borrowed source/config files were restored to the canonical branch base before committing. They are validation dependencies, not part of this submission. Earlier private worker cache directories were preserved. The canonical ten-file frontier is reserved by a separate task and remains unmodified by this commit.

This is a local incremental compilation result, including the modules' existing in-source purity checks. It is not a clean build, a complete repository build, strict multi-kernel certification, canonical integration, or publication. Existing deprecation/style warnings remain. `git diff --check` passed for the twelve changed Lean files; raw logs are retained without rewriting diagnostic whitespace.

Evidence:

- `baseline.json`: frozen canonical source hashes and exact scopes.
- `borrowed-inputs.json`: private validation dependency identities.
- `statement-audit.json`: per-file header, assertion, option and admission comparison.
- `build-receipt.json`: final command, environment, source hashes, stability and exit status.
- `build04-final.log`: successful combined target build.
- `validate.py`: reproducible audit/build command after reconstructing recorded borrowed inputs.

The integrator must apply these twelve ports along with the recorded 4.36 prerequisite ports and pins, then perform repository-wide validation and the separately scoped kernel checks.
