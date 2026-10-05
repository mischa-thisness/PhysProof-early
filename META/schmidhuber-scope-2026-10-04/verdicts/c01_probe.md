# c01 probe checkpoint (Kc_not_computable)
- Read designer file probes/design_algorithmic_core_01_K_uncomputable.lean and in-tree KolmogorovComplexity.lean:159 (UniversalInterpreter), :176 (kolmogorovComplexity), :320 (K_not_computable, no Computable in type - confirmed).
- Wrote probes/c01.lean = designer file (namespace SchmidhuberScope.C01) + additions: Kc_zero, Kc_one_pos, no_computable_unbounded_lower_bound, no_computable_near_shortest_program, no_computable_shortest_program_finder.
- Statement elaborates unchanged against the tree (no repair needed).
- Counterexample search: statements have no hypotheses; sanity values Kc_zero (Kc 0 = 0) and Kc_one_pos (0 < Kc 1) proved, so Kc is a non-constant, genuinely defined function.
- Compile: exit 0, ~2 s, no error, no sorry token in file. Output in probes/c01.out.
- #print axioms: every theorem (Kc_not_computable, bitLen_Kc_not_computable, kolmogorovComplexity_codeInterp_not_computable, Kc_injective, Kc_zero, Kc_one_pos, no_computable_unbounded_lower_bound, no_computable_near_shortest_program, no_computable_shortest_program_finder, kolmogorovComplexity_codeInterp) = [propext, Classical.choice, Quot.sound].
- New (prober): no_computable_unbounded_lower_bound (general Berry/Kleene form), no_computable_near_shortest_program (finder form: no computable g returning a program within index factor 2), no_computable_shortest_program_finder (bit-length-optimal finder).
- Control: probes/c01_control_mutant.lean (pigeonhole range b+2 -> b+1) FAILS with 1 error, exit 1; clean exit of c01 is load-bearing.
- Caveats: one concrete machine (Mathlib Code on input 0), not an abstract universal interpreter; codeInterp is a classical totalisation; in-tree K reached only via unary dataOf.
DONE
