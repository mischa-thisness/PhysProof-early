# Lean 4.36: Sturm count and density operator

This worker ports two downstream consumers to Lean/Mathlib 4.36.0-rc1 while preserving all mathematical declarations and assertions. The predecessor is signed commit `d5443a06413977ddde4ffc01daa5451eff97df74`, chosen as the coordinator-assigned successor to the preceding computation-consumer batch.

`SturmCount.lean` locally exposes `Matrix` to implicit reducibility so finite decidability synthesis can elaborate the existing counterexamples. `DensityOperator.lean` gives the trace obligation in `toMState` its explicit matrix expression; the existing positivity, Hermitian membership, and trace argument remain intact.

The final targeted wrapper build in `build03-final.log` exited 0: **Build completed successfully (18226 jobs).** The command, two-CPU affinity, environment, wrapper digest, and all source/config hashes before and after the build are recorded in `build-receipt.json`. The source audit preserved **82 declaration headers, 41 assertion commands, all existing options, and zero sorry tokens** across the two files.

Validation privately reused completed dependency artifacts and 128 borrowed source/config inputs. `borrowed-inputs.json` records their final hashes; `borrowed-provenance.json` records their origin. The final dependency is clean QuantumInfo `abd2e3686654ea4790e44209f53e0404e7414c1e`, with the coordinator's completed preview pins; `final-quantuminfo-inputs.json` records the private replacement and changed pin hashes. The first build encountered the older QuantumInfo package, and the second exposed the remaining trace-elaboration issue. Both failed logs and receipts are retained separately. All borrowed tracked inputs were restored before this worker commit, so the migration pins and other workers' ports are not committed here.

This is a passing incremental local build with recorded inputs. It is not an independent clean build, whole-environment replay, strict multi-kernel certification, canonical integration, or publication. The named integrator must compose the submitted changes with the recorded dependency ports and perform final integration validation.
