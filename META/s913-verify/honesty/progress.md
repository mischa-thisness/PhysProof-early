# progress
- started 2026-09-25T20:04:38-06:00
- reading BorelGradeUnbounded.lean
- H-01 written; probe A being recompiled; probe C (y-counterexample) next
- H-02, H-03 written; probe C (y-counterexample) in progress
- H-04 written (design point kernel-checked). Next: placement/import check, PhysProof.lean pins, PVMRepresentsBorel defs, energy-clause probe
- H-05..H-09 written. All four probes compiled:
  lensA_01_hreal_loadbearing.lean rc=0 (3 decls pure kernel)
  lensA_02_nontrivial_inherited.lean rc=0 (3 decls pure kernel)
  lensA_03_y_offdomain_counterexample.lean rc=0 (2 headline decls pure kernel)
  lensA_04_energy_clause_redundant.lean rc=1 ONLY from the deliberate failing #check (placement control); 3 decls pure kernel
- DONE
