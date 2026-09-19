# census unit Empirical — s905 relaunch
Structure: IntervalBenchmarkExperiment (PhysProof/Foundations/Awareness/Empirical.lean:116)

DONE:
- checkpoint read (none prior); worktree .lake set up (packages symlink + private build copy)
- binder sites read: RichBenchmark.lean toPoint / toPoint_anchored_of_consistent / toPoint_errorBound_pos; Empirical.lean IntervalBenchmark.experiments
- anonymous witnesses FOUND: nine `{ measured := …, predictedLo := …, predictedHi := … }` literals inside pdgCodataBenchmarkEmpirical — census-blind
- LIFTED the first (Rydberg 1S-2S) entry into named `rydbergIntervalExperiment` (non-degenerate), + `intervalBenchmarkExperiment_nonempty` (assert_no_sorry + assert_pure_kernel), + `rydbergIntervalExperiment_consistent` (consumers' side-hypothesis, reuses hydrogen_1s_2s_consistent_with_rydberg), + `rydbergIntervalExperiment_mem` (proves the witness IS the head of the benchmark list — a lift, not a copy)
- build PhysProof.Foundations.Awareness.Empirical: GREEN twice (0 error lines; only the pre-existing line-118 whitespace lint, identical at base)
- axiom probe (lake env lean, scratchpad): all four decls = [propext, Classical.choice, Quot.sound]
- census re-run: row GONE from findings / anonymous-witness-only / suppressed (0 hits in full report JSON; 1 hit at base)
- diff written: META/census-s904/Empirical.diff (git diff vs worktree base f3fa8b45a; NOT committed)

NEXT: nothing — unit complete. .done touched.
