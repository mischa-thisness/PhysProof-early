# c03 probe checkpoint (prober)

- Read design_algorithmic_core_01/02 probes. In-tree grep: no def Kc/Kt/printsWithin/interest/UpperSemicomputable/bitLen exists under PhysProof/ (nothing to reuse; evaln appears only in Interpretability/VerificationAsymmetry + 4 restating files). c03.lean therefore carries Part A (c01 copy) itself, Mathlib-only imports.
- Iteration 1: assembled c03.lean = Part A + Part B (sketch statements unchanged) + Part C additions (first compile pending).
- Statement elaborates: all 12 sketch statements stand in c03.lean exactly as in the candidate sketch (no change needed). Only difference from sketch deps: file imports Mathlib only (no PhysProof import), Part A copied.
- Counterexample search: Nat-subtraction truncation ruled out by Kt_antitone (total_interest proved with omega from it); t = 0 degenerate case pinned by Kt_zero (Kt 0 x = encode (Code.const x), since evaln 0 = none); control boredom_time_exists_noncomputably proves the existential WITHOUT `Computable` is true, so the negation is carried by computability, not by vacuity; non-degeneracy strengthened from x = 1 to infinitely many x (interest_infinitely_often). No counterexample found.
- Iteration 1 compile: 2 failures (omega needed beta-reduction of the constant B; Primrec bitLen placeholder sorry). Iteration 2: fixed (show; primrec_two_pow + bitLen_computable via rfind). Iteration 3 (header text only): exit 0.
- Proved, all [propext, Classical.choice, Quot.sound], 22 #print axioms lines in probes/c03.out:
  sketch: Kt_computable, Kt_antitone, Kt_eventually_eq, eventually_boring, total_interest, no_computable_boredom_time, permanent_boredom_undecidable, Kc_upperSemicomputable, interest_nontrivial (+ c01 copies Kc_not_computable, bitLen_Kc_not_computable)
  added: Kt_zero, total_interest_limit, interest_computable, interest_infinitely_often, total_interest_pos_infinitely_often, bitLen_computable, no_computable_boredom_time_bits, boredom_time_exists_noncomputably, every_boredom_time_noncomputable, not_permanent_iff_witness, permanent_iff_eq_Kc
- Not done: bit-unit version of permanent_boredom_undecidable (uncompiled, not attempted); no bridge to in-tree kolmogorovComplexity in this file (that bridge lives in the c01 design probe); observer remains exhaustive search, not an adaptive compressor.
DONE
