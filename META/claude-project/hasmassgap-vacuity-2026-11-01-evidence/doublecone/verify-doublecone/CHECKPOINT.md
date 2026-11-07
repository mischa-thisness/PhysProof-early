# verify-doublecone checkpoint
## M1 recompiled DCCollar, L3_Rate, L3FramesCopy, DCFreeNet from byte copies in this dir (exit 0 for all). See DC*.out.
## M2 Controls.lean: parallel_uniform_constant, inplane_ratio_one, collarMax_is_hull_distance, mutant refutations, vacuous corners. See Controls.out.
## M3 Stmts.lean: all reported statements re-typed and closed by the named theorems (exit 0). num/indep.out: independent DE over full cones agrees with closed form; corner rows beat the colleague's optimiser values.
## M4 Controls.lean adds no_affine_collar_bound. num/more.out: dc_check domain contains ratio 0.105 and its sampler hits <0.73 at 3.25% (n=400); the earlier [0.73,..] is a sample-size effect.
## M5 final. Mutants: A same tilt, B in-plane, C ratioFactor sign (rerun with the two trivial lemmas sorried so an olean exists; ratio_gap and classGap_of_collarGap then fail), D rate 3 pi m, E hullAxis factor, F allPairs in parallel_gap. All fail where predicted. overlaycheck/CandTransfer.lean: classGap_of_collarGap applies to the patch's hk.hasCollarMassGap, Iff.rfl. lakeflags/: all four files compile under maxSynthPendingDepth=3.
Verdict: confirmed with corrections. Corrections are in the final report.
