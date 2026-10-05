# c14 probe checkpoint

- Read in-tree deps: dlReal ParetoMDL.lean:293, fitDescriptionLength :298, mercury_perihelion_residual ClassicalAndPTATest.lean:176, mercuryGRPrecession_matches_measured :421, hulse_taylor_ratio PrecisionGRTest.lean:230, gr_prediction_not_mem_hulse_taylor_1sigma :407. Base probe design_physics_bridge_01_mercury.lean already kernel-checks all sketched statements.
- Wrote probes/c14.lean = base statements verbatim + adversarial controls section (uncompiled at this point).
- Compile 1: one error (0 <= 9/10000 side goal in the eps=0 control); compile 2: exit 0, no error/warning/sorry lines. Output saved to probes/c14.out. 22 `#print axioms` lines, all exactly [propext, Classical.choice, Quot.sound]. File 529 lines, 0 sorry.
- All nine sketched statements stand verbatim and kernel-check (statement text unchanged from the sketch / base probe).
- Counterexample search results, each kept as a kernel-checked theorem:
  - `mercury_gt_15_false_without_positivity`: dropping `0 < eps` makes the 15-bit claim FALSE (eps = 0: `dlReal 0 r = 0`, `residualBitsSaved_zero_resolution`). Hypothesis is load-bearing.
  - `antitone_false_without_residual_order`: dropping `|new - v| <= |old - v|` makes antitonicity FALSE (eps 1 -> 2, old = v = 0, new = 1). Hypothesis is load-bearing; `mercury_saving_antitone` discharges it for the Mercury pair from in-tree facts.
  - `mercury_gt_16_mutant_false`: 15 -> 16 mutant refuted as a negation.
  - `gr_ledger_lt_24_bits`: ledger 23 -> 24 mutant refuted (needs actual GR value, `mercuryGR_residual_gt`: GR - v > 0.0007).
  - `hulse_taylor_saving_lt_9_bits`: "8 cannot be 9" now compiled.
  - `mercury_coarse_half_bit_attained`: the half-bit coarse bound is attained at eps = anomaly with a perfect theory.
- Strengthening found: `mercury_discovery_lt_16_bits_every_resolution` — for the actual GR value the saving is < 16 at EVERY eps > 0 (the sketch had it only at eps = sigma, for arbitrary `new`). `mercury_discovery_bits_bracket` gives (15, 16) on all 0 < eps <= sigma.
- Disguise test: `two_part_progress_iff` shows `gr_two_part_progress_iff` is generic one-datum algebra (no Mercury/GR content); `consistency_without_progress` second conjunct is definitional (lookup-table cost stipulated). Both should be labelled so if landed.
- Not checked: Park 2017 / Weisberg-Huang 2016 literals against the source papers (unfetched; taken from in-tree Measurements); the "Newton predicts 0" defs are assumptions carried in names.
DONE
