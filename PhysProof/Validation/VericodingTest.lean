/- @dashboard
id: vericoding_test
label: Vericoding Validation (Tegmark IPAM 2026)
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction
witness_level: intended
domain: metamathematics
desc: The empirical anchor for "The Extractable Fraction, Compiled", the paper compiled from Max Tegmark's IPAM lecture "Neural network interpretability: symmetry, geometry and formal verification" (recorded 2026-09-01). Records, as exact-count Measurements, the benchmark sizes and solve counts the lecture leans on (DafnyBench 782; vericoding 12,504 = 3,029 Dafny + 2,334 Verus + 7,141 Lean; the 423-spec Lean subset behind the "95 %" headline; MIPS 32 of 62 against GPT-4's 30; AI Feynman 100 of 100 against Eureqa's 71; the Engels et al. month and weekday accuracies; 4,833 benchmark-defect findings of which 398 certified), the published rates without denominators as ℚ defs, and PhysProof's own honest-count profile at commit 2a36cb2d5 — 557 genuine of a 657 headline (extractable fraction 557/657, between 84 % and 85 %) and 123 spec-level failures among 680 kernel-accepted closures (between 18 % and 19 %). Thirty-nine Measurements, thirteen ℚ defs, forty-five theorems, one TestablePrediction on the spec-failure count, two named falsifiers.
relevance: The lecture's thesis is that formal verification makes AI output trustworthy. The paper's reply is that a kernel checks a proof against a specification and never the specification against intent, so the trustworthy part of any verified corpus is its extractable fraction — the closures whose specification says what was meant. This file measures that fraction on the one corpus it can audit completely (PhysProof itself, through .proof-kind-summary.json) and sets it beside the vericoding paper's manual audit of successful outputs (9 % weak specifications + 15 % poor translations = 24 %). Two independent corpora put spec-level failure above one in seven. None of the benchmark numbers is evidence for any theorem here and no theorem here is evidence for a benchmark number; vericodingAnchoringScope says which is which.
diffRationale: Thirty-nine Measurement records (exact counts, DOIs where the source has one, the ProofEconomyTest self-measurement idiom where the instrument is PhysProof's own), thirteen ℚ defs for published rates and derived totals, forty-five theorems including the extractable-fraction and spec-failure-rate identities with two-sided brackets, a TestablePrediction over the spec-failure count with a band violable in both directions, and two falsifiers. Zero sorrys, zero axioms.
ref: M. Tegmark, "Neural network interpretability: symmetry, geometry and formal verification", IPAM lecture (2026-09-01), YouTube nRrt7AczYV4; Loughridge et al., arXiv:2406.08467 (2024); Bursuc et al., arXiv:2509.22908 (2025); Yao, arXiv:2605.27485 (2026); Michaud et al., arXiv:2402.05110 (2024); Udrescu & Tegmark, Sci. Adv. 6, eaay2631 (2020); Engels et al., ICLR 2025, arXiv:2405.14860; Ammanamanchi, Bhat & Biderman, arXiv:2606.29493 (2026); PhysProof .proof-kind-summary.json at 2a36cb2d5
url: https://physproof.thisness.us/extractable-fraction
links:
  - The Extractable Fraction, Compiled (paper) | https://physproof.thisness.us/extractable-fraction | paper
  - Tegmark, IPAM 2026 lecture (YouTube) | https://www.youtube.com/watch?v=nRrt7AczYV4 | node
  - DafnyBench (arXiv:2406.08467) | https://arxiv.org/abs/2406.08467 | paper
  - A benchmark for vericoding (arXiv:2509.22908) | https://arxiv.org/abs/2509.22908 | paper
  - Yao, agent-guided tree search (arXiv:2605.27485) | https://arxiv.org/abs/2605.27485 | paper
  - MIPS, program synthesis via mechanistic interpretability (arXiv:2402.05110) | https://arxiv.org/abs/2402.05110 | paper
  - AI Feynman (Science Advances 2020) | https://doi.org/10.1126/sciadv.aay2631 | paper
  - Engels et al., ICLR 2025 (arXiv:2405.14860) | https://arxiv.org/abs/2405.14860 | paper
  - Faults in Our Formal Benchmarking (arXiv:2606.29493) | https://arxiv.org/abs/2606.29493 | paper
  - Validation as Proof (methodology paper) | https://physproof.thisness.us/validation-as-proof | paper
-/

/- @experiment
- name: dafnybench_program_count
  display_name: "DafnyBench — programs in the benchmark"
  lean_def: dafnybench_program_count
  value: 782
  uncertainty: 0
  unit: "count"
  theory_bound: "[100, 3028]"
  theory_bound_name: "vericoding_dafny_exceeds_dafnybench (782 < 3029); at least 100 so a percentage headline resolves to ±5 %"
  pass: true
  reference: "Loughridge et al., DafnyBench, arXiv:2406.08467 (2024)"
  doi: "10.48550/arXiv.2406.08467"
  year: 2024
  lab: "MIT (Tegmark group)"
  witness_level: intended
- name: vericoding_spec_count_total
  display_name: "Vericoding benchmark — specifications, all three languages"
  lean_def: vericoding_spec_count_total
  value: 12504
  uncertainty: 0
  unit: "count"
  theory_bound: "[12504, 12504]"
  theory_bound_name: "vericoding_counts_add (3029 + 2334 + 7141 = 12504)"
  pass: true
  reference: "Bursuc et al., A benchmark for vericoding, arXiv:2509.22908 (2025)"
  doi: "10.48550/arXiv.2509.22908"
  year: 2025
  lab: "MIT (Tegmark group) and collaborators"
  witness_level: intended
- name: vericoding_spec_count_dafny
  display_name: "Vericoding benchmark — Dafny specifications"
  lean_def: vericoding_spec_count_dafny
  value: 3029
  uncertainty: 0
  unit: "count"
  theory_bound: "[783, 7140]"
  theory_bound_name: "vericoding_language_order (verus < dafny < lean) and vericoding_dafny_exceeds_dafnybench"
  pass: true
  reference: "Bursuc et al., A benchmark for vericoding, arXiv:2509.22908 (2025)"
  doi: "10.48550/arXiv.2509.22908"
  year: 2025
  lab: "MIT (Tegmark group) and collaborators"
  witness_level: intended
- name: vericoding_spec_count_verus
  display_name: "Vericoding benchmark — Verus specifications"
  lean_def: vericoding_spec_count_verus
  value: 2334
  uncertainty: 0
  unit: "count"
  theory_bound: "[1000, 3028]"
  theory_bound_name: "vericoding_language_order: the smallest slice; at least 1000 so the 44.3 % union rate resolves to ±2 %"
  pass: true
  reference: "Bursuc et al., A benchmark for vericoding, arXiv:2509.22908 (2025)"
  doi: "10.48550/arXiv.2509.22908"
  year: 2025
  lab: "MIT (Tegmark group) and collaborators"
  witness_level: intended
- name: vericoding_spec_count_lean
  display_name: "Vericoding benchmark — Lean specifications"
  lean_def: vericoding_spec_count_lean
  value: 7141
  uncertainty: 0
  unit: "count"
  theory_bound: "[6253, 12503]"
  theory_bound_name: "vericoding_lean_majority (2 · 7141 > 12504): Lean is the majority of the benchmark"
  pass: true
  reference: "Bursuc et al., A benchmark for vericoding, arXiv:2509.22908 (2025)"
  doi: "10.48550/arXiv.2509.22908"
  year: 2025
  lab: "MIT (Tegmark group) and collaborators"
  witness_level: intended
- name: yao_lean_subset_count
  display_name: "Yao 2026 — Lean specifications in the evaluated subset"
  lean_def: yao_lean_subset_count
  value: 423
  uncertainty: 0
  unit: "count"
  theory_bound: "[423, 423]"
  theory_bound_name: "yao_subset_counts_add (62 + 172 + 189 = 423)"
  pass: true
  reference: "Yao, Automating Formal Verification with Agent-Guided Tree Search, arXiv:2605.27485 (2026)"
  doi: "10.48550/arXiv.2605.27485"
  year: 2026
  lab: "Leo Yao (arXiv:2605.27485)"
  witness_level: intended
- name: yao_subset_bignum
  display_name: "Yao 2026 subset — bignum specifications"
  lean_def: yao_subset_bignum
  value: 62
  uncertainty: 0
  unit: "count"
  theory_bound: "[1, 171]"
  theory_bound_name: "yao_subset_order (bignum < verified_cogen < verina)"
  pass: true
  reference: "Yao, Automating Formal Verification with Agent-Guided Tree Search, arXiv:2605.27485 (2026)"
  doi: "10.48550/arXiv.2605.27485"
  year: 2026
  lab: "Leo Yao (arXiv:2605.27485)"
  witness_level: intended
- name: yao_subset_verified_cogen
  display_name: "Yao 2026 subset — verified_cogen specifications"
  lean_def: yao_subset_verified_cogen
  value: 172
  uncertainty: 0
  unit: "count"
  theory_bound: "[63, 188]"
  theory_bound_name: "yao_subset_order (bignum < verified_cogen < verina)"
  pass: true
  reference: "Yao, Automating Formal Verification with Agent-Guided Tree Search, arXiv:2605.27485 (2026)"
  doi: "10.48550/arXiv.2605.27485"
  year: 2026
  lab: "Leo Yao (arXiv:2605.27485)"
  witness_level: intended
- name: yao_subset_verina
  display_name: "Yao 2026 subset — verina specifications"
  lean_def: yao_subset_verina
  value: 189
  uncertainty: 0
  unit: "count"
  theory_bound: "[173, 422]"
  theory_bound_name: "yao_subset_order (the largest of the three) and a proper part of the 423"
  pass: true
  reference: "Yao, Automating Formal Verification with Agent-Guided Tree Search, arXiv:2605.27485 (2026)"
  doi: "10.48550/arXiv.2605.27485"
  year: 2026
  lab: "Leo Yao (arXiv:2605.27485)"
  witness_level: intended
- name: mips_task_count
  display_name: "MIPS — algorithmic tasks in the benchmark"
  lean_def: mips_task_count
  value: 62
  uncertainty: 0
  unit: "count"
  theory_bound: "[43, 63]"
  theory_bound_name: "mips_gpt4_union_le_tasks (43 ≤ 62) and mips_solved_over_half (62 < 64)"
  pass: true
  reference: "Michaud et al., Opening the AI black box: program synthesis via mechanistic interpretability, arXiv:2402.05110 (2024)"
  doi: "10.48550/arXiv.2402.05110"
  year: 2024
  lab: "MIT (Tegmark group)"
  witness_level: intended
- name: mips_tasks_solved
  display_name: "MIPS — tasks solved"
  lean_def: mips_tasks_solved
  value: 32
  uncertainty: 0
  unit: "count"
  theory_bound: "[32, 62]"
  theory_bound_name: "mips_solved_over_half (2 · 32 > 62) and mips_beats_gpt4 (30 < 32)"
  pass: true
  reference: "Michaud et al., Opening the AI black box: program synthesis via mechanistic interpretability, arXiv:2402.05110 (2024)"
  doi: "10.48550/arXiv.2402.05110"
  year: 2024
  lab: "MIT (Tegmark group)"
  witness_level: intended
- name: gpt4_tasks_solved
  display_name: "MIPS benchmark — tasks solved by GPT-4"
  lean_def: gpt4_tasks_solved
  value: 30
  uncertainty: 0
  unit: "count"
  theory_bound: "[19, 31]"
  theory_bound_name: "mips_overlap_fits_gpt4 (32 − 13 = 19 ≤ 30) and mips_beats_gpt4 (30 < 32)"
  pass: true
  reference: "Michaud et al., Opening the AI black box: program synthesis via mechanistic interpretability, arXiv:2402.05110 (2024)"
  doi: "10.48550/arXiv.2402.05110"
  year: 2024
  lab: "MIT (Tegmark group)"
  witness_level: intended
- name: mips_only_tasks
  display_name: "MIPS benchmark — tasks solved by MIPS but not by GPT-4"
  lean_def: mips_only_tasks
  value: 13
  uncertainty: 0
  unit: "count"
  theory_bound: "[2, 32]"
  theory_bound_name: "mips_overlap_fits_gpt4 (32 − 13 ≤ 30 forces at least 2) and at most the 32 MIPS solved"
  pass: true
  reference: "Michaud et al., Opening the AI black box: program synthesis via mechanistic interpretability, arXiv:2402.05110 (2024)"
  doi: "10.48550/arXiv.2402.05110"
  year: 2024
  lab: "MIT (Tegmark group)"
  witness_level: intended
- name: feynman_equation_count
  display_name: "Feynman Symbolic Regression Database — equations in the main set"
  lean_def: feynman_equation_count
  value: 100
  uncertainty: 0
  unit: "count"
  theory_bound: "[72, 100]"
  theory_bound_name: "eureqa_gap (71 + 29 = 100) and aifeynman_complete (solved ≤ count)"
  pass: true
  reference: "Udrescu & Tegmark, AI Feynman, Science Advances 6, eaay2631 (2020)"
  doi: "10.1126/sciadv.aay2631"
  year: 2020
  lab: "MIT Physics (Tegmark group)"
  witness_level: intended
- name: aifeynman_solved
  display_name: "AI Feynman — main-set equations recovered"
  lean_def: aifeynman_solved
  value: 100
  uncertainty: 0
  unit: "count"
  theory_bound: "[100, 100]"
  theory_bound_name: "aifeynman_complete (all 100 recovered)"
  pass: true
  reference: "Udrescu & Tegmark, AI Feynman, Science Advances 6, eaay2631 (2020)"
  doi: "10.1126/sciadv.aay2631"
  year: 2020
  lab: "MIT Physics (Tegmark group)"
  witness_level: intended
- name: eureqa_solved
  display_name: "Eureqa — main-set equations recovered"
  lean_def: eureqa_solved
  value: 71
  uncertainty: 0
  unit: "count"
  theory_bound: "[51, 99]"
  theory_bound_name: "eureqa_gap: a majority but not all — the 29-equation gap is the paper's headline comparison"
  pass: true
  reference: "Udrescu & Tegmark, AI Feynman, Science Advances 6, eaay2631 (2020)"
  doi: "10.1126/sciadv.aay2631"
  year: 2020
  lab: "MIT Physics (Tegmark group)"
  witness_level: intended
- name: bonus_count
  display_name: "Feynman Symbolic Regression Database — equations in the bonus set"
  lean_def: bonus_count
  value: 20
  uncertainty: 0
  unit: "count"
  theory_bound: "[19, 99]"
  theory_bound_name: "bonus_not_complete (18 < 20); the bonus set is smaller than the main 100"
  pass: true
  reference: "Udrescu & Tegmark, AI Feynman, Science Advances 6, eaay2631 (2020)"
  doi: "10.1126/sciadv.aay2631"
  year: 2020
  lab: "MIT Physics (Tegmark group)"
  witness_level: intended
- name: aifeynman_bonus_solved
  display_name: "AI Feynman — bonus-set equations recovered"
  lean_def: aifeynman_bonus_solved
  value: 18
  uncertainty: 0
  unit: "count"
  theory_bound: "[4, 19]"
  theory_bound_name: "eureqa_bonus_gap (6 · 3 = 18) and bonus_not_complete (18 < 20)"
  pass: true
  reference: "Udrescu & Tegmark, AI Feynman, Science Advances 6, eaay2631 (2020)"
  doi: "10.1126/sciadv.aay2631"
  year: 2020
  lab: "MIT Physics (Tegmark group)"
  witness_level: intended
- name: eureqa_bonus_solved
  display_name: "Eureqa — bonus-set equations recovered"
  lean_def: eureqa_bonus_solved
  value: 3
  uncertainty: 0
  unit: "count"
  theory_bound: "[1, 17]"
  theory_bound_name: "eureqa_bonus_gap: strictly below AI Feynman's 18"
  pass: true
  reference: "Udrescu & Tegmark, AI Feynman, Science Advances 6, eaay2631 (2020)"
  doi: "10.1126/sciadv.aay2631"
  year: 2020
  lab: "MIT Physics (Tegmark group)"
  witness_level: intended
- name: engels_month_tasks
  display_name: "Engels et al. — months-of-the-year problems"
  lean_def: engels_month_tasks
  value: 144
  uncertainty: 0
  unit: "count"
  theory_bound: "[144, 144]"
  theory_bound_name: "engels_task_grids (12 × 12 = 144)"
  pass: true
  reference: "Engels, Michaud, Liao, Gurnee & Tegmark, Not All Language Model Features Are One-Dimensionally Linear, ICLR 2025, arXiv:2405.14860, Table 1"
  doi: "10.48550/arXiv.2405.14860"
  year: 2025
  lab: "MIT (Tegmark group)"
  witness_level: intended
- name: engels_weekday_tasks
  display_name: "Engels et al. — days-of-the-week problems"
  lean_def: engels_weekday_tasks
  value: 49
  uncertainty: 0
  unit: "count"
  theory_bound: "[49, 49]"
  theory_bound_name: "engels_task_grids (7 × 7 = 49)"
  pass: true
  reference: "Engels, Michaud, Liao, Gurnee & Tegmark, Not All Language Model Features Are One-Dimensionally Linear, ICLR 2025, arXiv:2405.14860, Table 1"
  doi: "10.48550/arXiv.2405.14860"
  year: 2025
  lab: "MIT (Tegmark group)"
  witness_level: intended
- name: llama3_month_correct
  display_name: "Engels et al. — month problems correct, Llama 3"
  lean_def: llama3_month_correct
  value: 143
  uncertainty: 0
  unit: "count"
  theory_bound: "[140, 144]"
  theory_bound_name: "engels_months_near_perfect (at least 140 of 144)"
  pass: true
  reference: "Engels, Michaud, Liao, Gurnee & Tegmark, Not All Language Model Features Are One-Dimensionally Linear, ICLR 2025, arXiv:2405.14860, Table 1"
  doi: "10.48550/arXiv.2405.14860"
  year: 2025
  lab: "MIT (Tegmark group)"
  witness_level: intended
- name: llama3_weekday_correct
  display_name: "Engels et al. — weekday problems correct, Llama 3"
  lean_def: llama3_weekday_correct
  value: 29
  uncertainty: 0
  unit: "count"
  theory_bound: "[8, 32]"
  theory_bound_name: "engels_weekdays_below_two_thirds (3 · 29 < 2 · 49) and above the 1-in-7 chance level (7)"
  pass: true
  reference: "Engels, Michaud, Liao, Gurnee & Tegmark, Not All Language Model Features Are One-Dimensionally Linear, ICLR 2025, arXiv:2405.14860, Table 1"
  doi: "10.48550/arXiv.2405.14860"
  year: 2025
  lab: "MIT (Tegmark group)"
  witness_level: intended
- name: mistral_month_correct
  display_name: "Engels et al. — month problems correct, Mistral"
  lean_def: mistral_month_correct
  value: 125
  uncertainty: 0
  unit: "count"
  theory_bound: "[73, 142]"
  theory_bound_name: "engels_weekday_ranking_reverses (125 < 143) and above half of 144"
  pass: true
  reference: "Engels, Michaud, Liao, Gurnee & Tegmark, Not All Language Model Features Are One-Dimensionally Linear, ICLR 2025, arXiv:2405.14860, Table 1"
  doi: "10.48550/arXiv.2405.14860"
  year: 2025
  lab: "MIT (Tegmark group)"
  witness_level: intended
- name: mistral_weekday_correct
  display_name: "Engels et al. — weekday problems correct, Mistral"
  lean_def: mistral_weekday_correct
  value: 31
  uncertainty: 0
  unit: "count"
  theory_bound: "[30, 32]"
  theory_bound_name: "engels_weekday_ranking_reverses (29 < 31) and below two thirds of 49 (3 · 31 < 98)"
  pass: true
  reference: "Engels, Michaud, Liao, Gurnee & Tegmark, Not All Language Model Features Are One-Dimensionally Linear, ICLR 2025, arXiv:2405.14860, Table 1"
  doi: "10.48550/arXiv.2405.14860"
  year: 2025
  lab: "MIT (Tegmark group)"
  witness_level: intended
- name: gpt2_month_correct
  display_name: "Engels et al. — month problems correct, GPT-2"
  lean_def: gpt2_month_correct
  value: 10
  uncertainty: 0
  unit: "count"
  theory_bound: "[1, 12]"
  theory_bound_name: "engels_gpt2_at_chance (10 · 12 ≤ 144): at or below the 1-in-12 chance level"
  pass: true
  reference: "Engels, Michaud, Liao, Gurnee & Tegmark, Not All Language Model Features Are One-Dimensionally Linear, ICLR 2025, arXiv:2405.14860, Table 1"
  doi: "10.48550/arXiv.2405.14860"
  year: 2025
  lab: "MIT (Tegmark group)"
  witness_level: intended
- name: gpt2_weekday_correct
  display_name: "Engels et al. — weekday problems correct, GPT-2"
  lean_def: gpt2_weekday_correct
  value: 8
  uncertainty: 0
  unit: "count"
  theory_bound: "[7, 14]"
  theory_bound_name: "engels_gpt2_at_chance (49 ≤ 8 · 7): at the 1-in-7 chance level and below half of Llama 3's 29"
  pass: true
  reference: "Engels, Michaud, Liao, Gurnee & Tegmark, Not All Language Model Features Are One-Dimensionally Linear, ICLR 2025, arXiv:2405.14860, Table 1"
  doi: "10.48550/arXiv.2405.14860"
  year: 2025
  lab: "MIT (Tegmark group)"
  witness_level: intended
- name: faults_findings_total
  display_name: "Faults in Our Formal Benchmarking — defect findings raised"
  lean_def: faults_findings_total
  value: 4833
  uncertainty: 0
  unit: "count"
  theory_bound: "[4423, 4975]"
  theory_bound_name: "faults_certified_rate_bracket (8 % < 398/4833 < 9 %)"
  pass: true
  reference: "Ammanamanchi, Bhat & Biderman, Faults in Our Formal Benchmarking, arXiv:2606.29493 (2026)"
  doi: "10.48550/arXiv.2606.29493"
  year: 2026
  lab: "EleutherAI and collaborators"
  witness_level: intended
- name: faults_findings_certified
  display_name: "Faults in Our Formal Benchmarking — findings certified"
  lean_def: faults_findings_certified
  value: 398
  uncertainty: 0
  unit: "count"
  theory_bound: "[387, 434]"
  theory_bound_name: "faults_certified_rate_bracket (8 % < 398/4833 < 9 %)"
  pass: true
  reference: "Ammanamanchi, Bhat & Biderman, Faults in Our Formal Benchmarking, arXiv:2606.29493 (2026)"
  doi: "10.48550/arXiv.2606.29493"
  year: 2026
  lab: "EleutherAI and collaborators"
  witness_level: intended
- name: physproof_done_headline
  display_name: "PhysProof headline done count (genuine + specified + axiom-discharged), commit 2a36cb2d5"
  lean_def: physproof_done_headline
  value: 657
  uncertainty: 0
  unit: "count"
  theory_bound: "[558, 679]"
  theory_bound_name: "physproof_headline_partition: strictly more than the 557 genuine, strictly fewer than the 680 kernel-accepted closures"
  pass: true
  reference: "PhysProof .proof-kind-summary.json (headline_done) at commit 2a36cb2d5, 2026-09-03"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
- name: physproof_genuine
  display_name: "PhysProof genuine proofs, commit 2a36cb2d5"
  lean_def: physproof_genuine
  value: 557
  uncertainty: 0
  unit: "count"
  theory_bound: "[400, 656]"
  theory_bound_name: "physproof_extractable_fraction_bracket: a majority of the 657 headline but not all of it"
  pass: true
  reference: "PhysProof .proof-kind-summary.json (counts.genuine) at commit 2a36cb2d5, 2026-09-03"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
- name: physproof_specified
  display_name: "PhysProof specified (conditional-form) closures, commit 2a36cb2d5"
  lean_def: physproof_specified
  value: 21
  uncertainty: 0
  unit: "count"
  theory_bound: "[1, 122]"
  theory_bound_name: "physproof_spec_failures_from_records (21 + 79 + 3 + 13 + 7 = 123); a detector-clean run (0) refutes"
  pass: true
  reference: "PhysProof .proof-kind-summary.json (counts.specified) at commit 2a36cb2d5, 2026-09-03"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
- name: physproof_axiom_discharged
  display_name: "PhysProof axiom-discharged closures, commit 2a36cb2d5"
  lean_def: physproof_axiom_discharged
  value: 79
  uncertainty: 0
  unit: "count"
  theory_bound: "[62, 122]"
  theory_bound_name: "physproof_axiom_discharge_dominates (2 · 79 > 123): the majority mode of spec-level failure"
  pass: true
  reference: "PhysProof .proof-kind-summary.json (counts.axiom_discharged) at commit 2a36cb2d5, 2026-09-03"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
- name: physproof_vacuous
  display_name: "PhysProof vacuous closures, commit 2a36cb2d5"
  lean_def: physproof_vacuous
  value: 3
  uncertainty: 0
  unit: "count"
  theory_bound: "[1, 21]"
  theory_bound_name: "physproof_minor_buckets_small (3 + 13 + 7 = 23 < 100)"
  pass: true
  reference: "PhysProof .proof-kind-summary.json (counts.vacuous) at commit 2a36cb2d5, 2026-09-03"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
- name: physproof_warrant_empty
  display_name: "PhysProof warrant-empty closures, commit 2a36cb2d5"
  lean_def: physproof_warrant_empty
  value: 13
  uncertainty: 0
  unit: "count"
  theory_bound: "[1, 21]"
  theory_bound_name: "physproof_minor_buckets_small (3 + 13 + 7 = 23 < 100)"
  pass: true
  reference: "PhysProof .proof-kind-summary.json (counts.warrant_empty) at commit 2a36cb2d5, 2026-09-03"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
- name: physproof_inhabitation_only
  display_name: "PhysProof inhabitation-only closures, commit 2a36cb2d5"
  lean_def: physproof_inhabitation_only
  value: 7
  uncertainty: 0
  unit: "count"
  theory_bound: "[1, 21]"
  theory_bound_name: "physproof_minor_buckets_small (3 + 13 + 7 = 23 < 100)"
  pass: true
  reference: "PhysProof .proof-kind-summary.json (counts.inhabitation_only) at commit 2a36cb2d5, 2026-09-03"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
- name: physproof_permanent_sorrys
  display_name: "PhysProof permanent-by-design sorrys, commit 2a36cb2d5"
  lean_def: physproof_permanent_sorrys
  value: 26
  uncertainty: 0
  unit: "count"
  theory_bound: "[8, 33]"
  theory_bound_name: "physproof_permanent_exceed_open (7 < 26) and physproof_sorry_tokens (7 + 26 = 33)"
  pass: true
  reference: "PhysProof CLAUDE.md § Current Project State and .sorry-db stats.permanent at commit 2a36cb2d5, 2026-09-03"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
- name: physproof_open_sorrys
  display_name: "PhysProof open sorrys, commit 2a36cb2d5"
  lean_def: physproof_open_sorrys
  value: 7
  uncertainty: 0
  unit: "count"
  theory_bound: "[1, 25]"
  theory_bound_name: "physproof_permanent_exceed_open: fewer than the 26 permanent admissions; at least 1 while road-001 is open"
  pass: true
  reference: "PhysProof .proof-kind-summary.json (counts.open) at commit 2a36cb2d5, 2026-09-03"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
- name: physproof_spec_failures_count
  display_name: "PhysProof spec-level failures among kernel-accepted closures, commit 2a36cb2d5"
  lean_def: physproof_spec_failures_count
  value: 123
  uncertainty: 0
  unit: "count"
  theory_bound: "[34, 340]"
  theory_bound_name: "spec_failure_consistent: a minority but not negligible — 5 % to 50 % of the 680 kernel-accepted closures"
  pass: true
  reference: "PhysProof .proof-kind-summary.json (specified + axiom_discharged + vacuous + warrant_empty + inhabitation_only) at commit 2a36cb2d5, 2026-09-03"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
-/

/- NARRATIVE
This module is the empirical half of "The Extractable Fraction, Compiled". The
paper's formal half — the session-902 Interpretability theorem modules — proves
that a kernel checks a proof against a specification and never the specification
against intent, so that "verified" bounds the trustworthy part of a corpus from
above, not from below. This module records what that bound looks like on real
corpora, including the one corpus PhysProof can audit to the last declaration:
itself.

Two kinds of number, recorded two different ways, for a reason. The benchmark
sizes and solve counts that Tegmark's IPAM lecture leans on are exact integers:
782 DafnyBench programs; 12,504 vericoding specifications, of which 3,029 Dafny,
2,334 Verus and 7,141 Lean; the 423-specification Lean subset (62 bignum + 172
verified_cogen + 189 verina) on which Yao's "95 %" is measured; 32 of 62 MIPS
tasks against GPT-4's 30, with 13 solved by MIPS alone; 100 of 100 Feynman
equations for AI Feynman against Eureqa's 71, and 18 of the 20 bonus equations
against Eureqa's 3; the Engels et al. Table 1 month and weekday counts; 4,833
defect findings across Lean benchmarks with 398 certified. Those become
`Measurement` records, and the `uncertainty := 0` on each is warranted by being
an integer count. The rates the lecture and the papers quote WITHOUT a
denominator — "∼68 %", "96 % now", the 82.2 / 44.3 / 26.8 % model-union rates, the
9 % + 15 % audit shares, the 95.0 / 24.6 / 32.2 % Yao rates — are transcribed as ℚ
defs and reasoned about arithmetically, the s763 rule: a `Measurement` with
`uncertainty := 0` would assert an exactness those figures do not carry.

The self-measurement. At commit 2a36cb2d5 (2026-09-03, the last commit before this
session) `.proof-kind-summary.json` reports a headline of 657 done declarations:
557 genuine, 21 specified (conditional-form), 79 axiom-discharged. Three further
buckets are kernel-accepted but excluded from the headline since s888: 3 vacuous,
13 warrant-empty, 7 inhabitation-only. So 680 closures passed the kernel and 123
of them — every bucket but genuine — the honest-count instrument classifies as not
establishing the claim they were meant to establish. The extractable fraction of
the headline is 557/657, strictly between 84 % and 85 %; the spec-level failure
rate among kernel-accepted closures is 123/680, strictly between 18 % and 19 %.
Axiom discharge is the majority mode (79 of 123).

The comparison. The vericoding paper's manual audit of successful outputs — five
per language per source, conditioned on success — found 9 % with a weak
specification and 15 % with a poor translation of the natural-language intent, 24 %
together. Two corpora that share no code, no instrument and no authorship both put
spec-level failure among kernel-accepted closures above one in seven. That is the
number the paper's title is about, and `spec_failure_is_not_negligible` is the
theorem that says it.

FALSIFIERS, stated in the `Validation/` idiom. `physproof_falsifies_free_spec` is
Popper's form: any theory implying that spec-level failures are absent is refuted
by the count. `extractable_fraction_falsifier` holds exactly while the headline
over-counts the genuine, the spec-failure rate exceeds 15 % and the vericoding
audit's defect share exceeds 15 %. The refutation in the other direction is the
NEXT `make honesty` run: a re-measurement at which every kernel-accepted closure
is genuine puts 0 in the `[34, 340]` band, fails `spec_failure_consistent`, and
breaks this build. A self-measurement is refutable by re-measurement, which is why
every PhysProof number here is pinned to one commit.

HONEST SCOPE, three times. First: the "extractable fraction" here has a measured
numerator and a headline denominator — PhysProof counts attempted exports, not the
intents behind them, so 557/657 is a proxy for the paper's quantity, not the
quantity. Second: the vericoding 24 % is an audit of five successes per cell, not
a census, and is conditioned on success. Third: none of the lecture's
uncorroborated figures — "one week", "five months" — is recorded as data.
-/

/- PLAIN
Picture a factory that stamps PASSED on every part that fits through a gauge. The gauge is honest — nothing that fails it ever gets the stamp — but it only checks the shape of the hole, never whether that hole is the one the customer ordered. This file writes down, from several published audits and from PhysProof's own inspection log, how often a stamped part is not what was ordered: in PhysProof, 123 of 680 stamped parts (a bit over 18 %) passed a gauge that had been re-cut, or was broken, or was checking nothing at all; in an audit of programs that a verifier had stamped, 24 % of the passing ones had a wrong or watered-down order sheet. It also writes down the reading that would prove the worry unfounded — a re-inspection finding zero re-cut gauges — so that if such a run ever happens, this file stops compiling.
confidence: 78
breaks: "Re-cut gauge" flattens five different mechanisms into one — a conditional-form proof assumes its conclusion as a hypothesis, an axiom discharge takes it outright, a vacuous proof checks an empty hole, a warrant-empty proof rests on a gauge already shown broken, and an inhabitation-only proof fits any part whatsoever; and the 24 % audit is five successful outputs per language per source, conditioned on success, which the analogy's "24 % of the passing ones" makes sound like a census.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <text x="10" y="17" font-size="5.5" fill="var(--text2)" stroke="none">PhysProof · 680 kernel-accepted</text>
  <rect x="10" y="21" width="49.1" height="11" stroke="var(--green)" fill="none"/>
  <rect x="59.1" y="21" width="8.9" height="11" stroke="var(--amber)" fill="var(--amber)"/>
  <rect x="68" y="21" width="2" height="11" stroke="var(--red)" fill="var(--red)"/>
  <text x="10" y="45" font-size="5.5" fill="var(--text2)" stroke="none">vericoding successes · audited</text>
  <rect x="10" y="49" width="45.6" height="11" stroke="var(--green)" fill="none"/>
  <rect x="55.6" y="49" width="14.4" height="11" stroke="var(--red)" fill="var(--red)"/>
  <text x="70" y="71" font-size="5.5" fill="var(--text3)" stroke="none" text-anchor="end">123/680 · 24 %</text>
</svg>
-/

/- REFERENCES
PAPER: Tegmark, M. — "Neural network interpretability: symmetry, geometry and formal verification" (2026)
  url: https://www.youtube.com/watch?v=nRrt7AczYV4
  cited_by: dafnybench_union_rate_2025, yao_gpt54_k50_rate, vericodingAnchoringScope
  "The IPAM lecture (recorded 2026-09-01) that the paper compiles. Its '96 % now' and '95 %' figures are recorded here against the papers that carry the denominators; its uncorroborated figures ('one week', 'five months') are not recorded as data."

PAPER: Loughridge, C., Sun, Q., Ahrenbach, S., Cassano, F., Sun, C., Sheng, Y., Mudide, A., Misu, M. R. H., Amin, N., Tegmark, M. — "DafnyBench: A Benchmark for Formal Software Verification" (2024)
  url: https://arxiv.org/abs/2406.08467
  doi: 10.48550/arXiv.2406.08467
  cited_by: dafnybench_program_count, dafnybench_claude3opus_rate, vericoding_dafny_exceeds_dafnybench
  "782 Dafny programs; Claude 3 Opus at about 68 % in the original evaluation. The benchmark the vericoding paper's Dafny slice and the lecture's '96 % now' both build on."

PAPER: Bursuc, S., Ehrenborg, T., Lin, S., Astefanoaei, I., Chiosa, I., Kukovec, J., Singh, N., Butterley, T., Bizid, M., Dougherty, Q., Zhao, S., Tan, T., Tegmark, M. — "A benchmark for vericoding: formally verified program synthesis" (2025)
  url: https://arxiv.org/abs/2509.22908
  doi: 10.48550/arXiv.2509.22908
  cited_by: vericoding_counts_add, vericoding_union_rate_lean, vericoding_success_spec_defect_rate, spec_failure_is_not_negligible
  "12,504 specifications (3,029 Dafny, 2,334 Verus, 7,141 Lean); model-union success 82.2 / 44.3 / 26.8 %; the manual audit of successful outputs (9 % weak specs, 15 % poor translations) that supplies the second corpus in spec_failure_is_not_negligible."

PAPER: Yao, L. — "Automating Formal Verification with Agent-Guided Tree Search" (2026)
  url: https://arxiv.org/abs/2605.27485
  doi: 10.48550/arXiv.2605.27485
  cited_by: yao_subset_counts_add, yao_subset_fraction_bracket, yao_search_multiplier
  "The 423-specification Lean subset (62 bignum + 172 verified_cogen + 189 verina) on which GPT-5.4 reaches 95.0 % at K = 50 calls, against 24.6 % single-call and a 32.2 % six-model union. The subset is under a sixteenth of the 7,141 Lean specifications — yao_subset_fraction_bracket."

PAPER: Michaud, E. J., Liao, I., Lad, V., Liu, Z., Mudide, A., Loughridge, C., Guo, Z. C., Rezaei Kheirkhah, T., Vukelić, M., Tegmark, M. — "Opening the AI black box: program synthesis via mechanistic interpretability" (2024)
  url: https://arxiv.org/abs/2402.05110
  doi: 10.48550/arXiv.2402.05110
  cited_by: mips_solved_over_half, mips_beats_gpt4, mips_gpt4_union_le_tasks
  "MIPS solves 32 of 62 algorithmic tasks, GPT-4 solves 30, and 13 are solved by MIPS alone; the overlap (19) and the union (43) are derived arithmetically and checked against the task count."

PAPER: Udrescu, S.-M., Tegmark, M. — "AI Feynman: A physics-inspired method for symbolic regression" (2020)
  url: https://doi.org/10.1126/sciadv.aay2631
  doi: 10.1126/sciadv.aay2631
  cited_by: aifeynman_complete, eureqa_gap, eureqa_bonus_gap
  "All 100 equations of the Feynman Symbolic Regression Database recovered, against Eureqa's 71; 18 of the 20 bonus equations against Eureqa's 3."

PAPER: Engels, J., Michaud, E. J., Liao, I., Gurnee, W., Tegmark, M. — "Not All Language Model Features Are One-Dimensionally Linear" (2025)
  url: https://arxiv.org/abs/2405.14860
  doi: 10.48550/arXiv.2405.14860
  cited_by: engels_months_near_perfect, engels_weekdays_below_two_thirds, engels_weekday_ranking_reverses, engels_gpt2_at_chance
  "Table 1: 144 month problems and 49 weekday problems; Llama 3 143 / 29, Mistral 125 / 31, GPT-2 10 / 8 correct. The circular-feature paper the lecture uses for its 'geometry' third."

PAPER: Ammanamanchi, P. S., Bhat, S., Biderman, S. — "Faults in Our Formal Benchmarking: Dataset Defects and Evaluation Failures in Lean Theorem Proving" (2026)
  url: https://arxiv.org/abs/2606.29493
  doi: 10.48550/arXiv.2606.29493
  cited_by: faults_certified_rate_bracket
  "4,833 defect findings raised across Lean theorem-proving benchmarks, 398 of them certified — between 8 % and 9 %. The benchmarks themselves carry a defect rate; the lecture's headline numbers sit on top of it."

PAPER: PhysProof — ".proof-kind-summary.json at commit 2a36cb2d5" (2026)
  url: https://physproof.thisness.us/
  cited_by: physproof_extractable_fraction, physproof_spec_failure_rate, spec_failure_consistent, physproof_falsifies_free_spec
  "The honest-count instrument's output (classify-proof-kind.py, s837; six buckets since s888): counts.genuine 557, counts.specified 21, counts.axiom_discharged 79, counts.vacuous 3, counts.warrant_empty 13, counts.inhabitation_only 7, counts.open 7, headline_done 657; permanent 26 from CLAUDE.md § Current Project State and .sorry-db stats.permanent. Pinned to one commit because the next `make honesty` run is the falsifier."
-/

import PhysProof.Validation.TestablePrediction
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Validation.VericodingTest

Empirical anchor for *The Extractable Fraction, Compiled* (`Papers/extractable-
fraction/`), the paper compiled from Max Tegmark's IPAM lecture "Neural network
interpretability: symmetry, geometry and formal verification" (YouTube
nRrt7AczYV4, recorded 2026-09-01).

## Units

Every number here is a count of programs, specifications, tasks, equations,
problems, findings or declarations, or a ratio of two such counts. All are
dimensionless, so every `Measurement` carries `Dimension.dimensionless`.

## Why the published rates are ℚ defs and not `Measurement` records

DafnyBench's "∼68 %", the lecture's "96 % now", the vericoding model-union rates
(82.2 / 44.3 / 26.8 %), the audit shares (9 % + 15 %) and Yao's 95.0 / 24.6 /
32.2 % are quoted without a denominator or with a denominator this file does
not independently hold. A `Measurement` with `uncertainty := 0` would claim an
exactness those figures do not offer. They are therefore transcribed as ℚ
constants and reasoned about arithmetically — the s763 rule, and the precedent
of `Metatheory/GlobalWorkspace.lean` and `LanguageOfThoughtTest.lean`. The
benchmark sizes and solve counts ARE exact integers and become `Measurement`
records.

## The self-measurement

PhysProof's own honest-count profile is read from `.proof-kind-summary.json` at
commit `2a36cb2d5` (2026-09-03). The records follow the `ProofEconomyTest.lean`
self-measurement idiom: `doi := ""`, a `source` naming the instrument and the
date. A self-measurement is refutable by re-measurement, so the numbers are
pinned to that one commit and the next `make honesty` run is their falsifier.
-/

namespace PhysProof

/-! ## A. Exact counts — `Measurement` records -/

/-! ### DafnyBench (Loughridge et al. 2024) -/

/-- **DafnyBench program count: 782.** The number of Dafny programs in
    DafnyBench (Loughridge, Sun, Ahrenbach, Cassano, Sun, Sheng, Mudide, Misu,
    Amin & Tegmark, arXiv:2406.08467, 2024). Exact count, so the uncertainty is
    zero. -/
def dafnybench_program_count : Measurement where
  experimentName := "DafnyBench program count"
  source := "Loughridge, Sun, Ahrenbach, Cassano, Sun, Sheng, Mudide, Misu, Amin & Tegmark, DafnyBench, arXiv:2406.08467 (2024)"
  doi := "10.48550/arXiv.2406.08467"
  year := 2024
  value := 782
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ### The vericoding benchmark (Bursuc et al. 2025) -/

/-- **Vericoding specifications, all languages: 12,504.** Bursuc, Ehrenborg,
    Lin, Astefanoaei, Chiosa, Kukovec, Singh, Butterley, Bizid, Dougherty, Zhao,
    Tan & Tegmark, "A benchmark for vericoding: formally verified program
    synthesis", arXiv:2509.22908 (2025). Exact count, so the uncertainty is
    zero; `vericoding_counts_add` checks it against the three language slices. -/
def vericoding_spec_count_total : Measurement where
  experimentName := "Vericoding benchmark specification count, all languages"
  source := "Bursuc et al., A benchmark for vericoding, arXiv:2509.22908 (2025)"
  doi := "10.48550/arXiv.2509.22908"
  year := 2025
  value := 12504
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Vericoding specifications, Dafny: 3,029.** Bursuc et al., arXiv:2509.22908
    (2025). Exact count, so the uncertainty is zero. -/
def vericoding_spec_count_dafny : Measurement where
  experimentName := "Vericoding benchmark specification count, Dafny"
  source := "Bursuc et al., A benchmark for vericoding, arXiv:2509.22908 (2025)"
  doi := "10.48550/arXiv.2509.22908"
  year := 2025
  value := 3029
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Vericoding specifications, Verus: 2,334.** Bursuc et al., arXiv:2509.22908
    (2025). Exact count, so the uncertainty is zero. -/
def vericoding_spec_count_verus : Measurement where
  experimentName := "Vericoding benchmark specification count, Verus"
  source := "Bursuc et al., A benchmark for vericoding, arXiv:2509.22908 (2025)"
  doi := "10.48550/arXiv.2509.22908"
  year := 2025
  value := 2334
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Vericoding specifications, Lean: 7,141.** Bursuc et al., arXiv:2509.22908
    (2025). Exact count, so the uncertainty is zero. This is the denominator the
    lecture's "95 %" is NOT measured on — see `yao_subset_fraction_bracket`. -/
def vericoding_spec_count_lean : Measurement where
  experimentName := "Vericoding benchmark specification count, Lean"
  source := "Bursuc et al., A benchmark for vericoding, arXiv:2509.22908 (2025)"
  doi := "10.48550/arXiv.2509.22908"
  year := 2025
  value := 7141
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **The three language slices sum to the total.** 3,029 + 2,334 + 7,141 =
    12,504 (Bursuc et al., arXiv:2509.22908). A cross-check on the four record
    values: a mistranscription of any one of them breaks this. -/
theorem vericoding_counts_add :
    vericoding_spec_count_dafny.value + vericoding_spec_count_verus.value +
      vericoding_spec_count_lean.value = vericoding_spec_count_total.value := by
  norm_num [vericoding_spec_count_dafny, vericoding_spec_count_verus,
    vericoding_spec_count_lean, vericoding_spec_count_total]

/-- **Lean is the majority of the vericoding benchmark.** 2 · 7,141 = 14,282 >
    12,504 (Bursuc et al., arXiv:2509.22908). The language with the lowest
    model-union rate (`vericoding_union_rates_ordered`) carries more than half
    of the specifications. -/
theorem vericoding_lean_majority :
    vericoding_spec_count_total.value < 2 * vericoding_spec_count_lean.value := by
  norm_num [vericoding_spec_count_total, vericoding_spec_count_lean]

/-- **Verus < Dafny < Lean by specification count.** 2,334 < 3,029 < 7,141
    (Bursuc et al., arXiv:2509.22908). -/
theorem vericoding_language_order :
    vericoding_spec_count_verus.value < vericoding_spec_count_dafny.value ∧
    vericoding_spec_count_dafny.value < vericoding_spec_count_lean.value := by
  constructor <;>
    norm_num [vericoding_spec_count_verus, vericoding_spec_count_dafny,
      vericoding_spec_count_lean]

/-- **The vericoding Dafny slice is larger than DafnyBench.** 782 < 3,029
    (Loughridge et al., arXiv:2406.08467; Bursuc et al., arXiv:2509.22908). The
    "96 % now" of the lecture and the "∼68 %" of 2024 are not measured on the
    same denominator by construction of the successor benchmark. -/
theorem vericoding_dafny_exceeds_dafnybench :
    dafnybench_program_count.value < vericoding_spec_count_dafny.value := by
  norm_num [dafnybench_program_count, vericoding_spec_count_dafny]

/-! ### Yao 2026 — the 423-specification Lean subset -/

/-- **Yao's Lean evaluation subset: 423 specifications.** Leo Yao, "Automating
    Formal Verification with Agent-Guided Tree Search", arXiv:2605.27485 (2026).
    The subset on which the "95 %" is measured — NOT the full 7,141 Lean
    specifications of the vericoding benchmark. Exact count, so the uncertainty
    is zero; `yao_subset_counts_add` checks it against the three sub-benchmarks. -/
def yao_lean_subset_count : Measurement where
  experimentName := "Yao 2026 Lean evaluation subset, specification count"
  source := "Yao, Automating Formal Verification with Agent-Guided Tree Search, arXiv:2605.27485 (2026)"
  doi := "10.48550/arXiv.2605.27485"
  year := 2026
  value := 423
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Yao subset, bignum: 62 specifications.** Yao, arXiv:2605.27485 (2026).
    Exact count, so the uncertainty is zero. -/
def yao_subset_bignum : Measurement where
  experimentName := "Yao 2026 subset, bignum specification count"
  source := "Yao, Automating Formal Verification with Agent-Guided Tree Search, arXiv:2605.27485 (2026)"
  doi := "10.48550/arXiv.2605.27485"
  year := 2026
  value := 62
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Yao subset, verified_cogen: 172 specifications.** Yao, arXiv:2605.27485
    (2026). Exact count, so the uncertainty is zero. -/
def yao_subset_verified_cogen : Measurement where
  experimentName := "Yao 2026 subset, verified_cogen specification count"
  source := "Yao, Automating Formal Verification with Agent-Guided Tree Search, arXiv:2605.27485 (2026)"
  doi := "10.48550/arXiv.2605.27485"
  year := 2026
  value := 172
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Yao subset, verina: 189 specifications.** Yao, arXiv:2605.27485 (2026).
    Exact count, so the uncertainty is zero. -/
def yao_subset_verina : Measurement where
  experimentName := "Yao 2026 subset, verina specification count"
  source := "Yao, Automating Formal Verification with Agent-Guided Tree Search, arXiv:2605.27485 (2026)"
  doi := "10.48550/arXiv.2605.27485"
  year := 2026
  value := 189
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **The three sub-benchmarks sum to the subset.** 62 + 172 + 189 = 423 (Yao,
    arXiv:2605.27485). A cross-check on the four record values. -/
theorem yao_subset_counts_add :
    yao_subset_bignum.value + yao_subset_verified_cogen.value +
      yao_subset_verina.value = yao_lean_subset_count.value := by
  norm_num [yao_subset_bignum, yao_subset_verified_cogen, yao_subset_verina,
    yao_lean_subset_count]

/-- **The "95 %" subset is between a seventeenth and a sixteenth of the Lean
    benchmark.** 16 · 423 = 6,768 < 7,141 < 7,191 = 17 · 423 (Yao,
    arXiv:2605.27485; Bursuc et al., arXiv:2509.22908). Recorded two-sided so
    the size of the gap between the lecture's headline and its denominator is a
    theorem rather than a remark: the 95.0 % was measured on under 6 % of the
    Lean specifications. -/
theorem yao_subset_fraction_bracket :
    16 * yao_lean_subset_count.value < vericoding_spec_count_lean.value ∧
    vericoding_spec_count_lean.value < 17 * yao_lean_subset_count.value := by
  constructor <;> norm_num [yao_lean_subset_count, vericoding_spec_count_lean]

/-- **bignum < verified_cogen < verina by specification count.** 62 < 172 < 189
    (Yao, arXiv:2605.27485). -/
theorem yao_subset_order :
    yao_subset_bignum.value < yao_subset_verified_cogen.value ∧
    yao_subset_verified_cogen.value < yao_subset_verina.value := by
  constructor <;>
    norm_num [yao_subset_bignum, yao_subset_verified_cogen, yao_subset_verina]

/-! ### MIPS (Michaud et al. 2024) -/

/-- **MIPS benchmark: 62 algorithmic tasks.** Michaud, Liao, Lad, Liu, Mudide,
    Loughridge, Guo, Rezaei Kheirkhah, Vukelić & Tegmark, "Opening the AI black
    box: program synthesis via mechanistic interpretability", arXiv:2402.05110
    (2024). Exact count, so the uncertainty is zero. -/
def mips_task_count : Measurement where
  experimentName := "MIPS benchmark task count"
  source := "Michaud et al., Opening the AI black box: program synthesis via mechanistic interpretability, arXiv:2402.05110 (2024)"
  doi := "10.48550/arXiv.2402.05110"
  year := 2024
  value := 62
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Tasks solved by MIPS: 32 of 62.** Michaud et al., arXiv:2402.05110 (2024).
    Exact count, so the uncertainty is zero. -/
def mips_tasks_solved : Measurement where
  experimentName := "Number of tasks solved by MIPS"
  source := "Michaud et al., Opening the AI black box: program synthesis via mechanistic interpretability, arXiv:2402.05110 (2024)"
  doi := "10.48550/arXiv.2402.05110"
  year := 2024
  value := 32
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Tasks solved by GPT-4 on the same benchmark: 30 of 62.** Michaud et al.,
    arXiv:2402.05110 (2024). Exact count, so the uncertainty is zero. -/
def gpt4_tasks_solved : Measurement where
  experimentName := "Number of tasks solved by GPT-4 (MIPS benchmark)"
  source := "Michaud et al., Opening the AI black box: program synthesis via mechanistic interpretability, arXiv:2402.05110 (2024)"
  doi := "10.48550/arXiv.2402.05110"
  year := 2024
  value := 30
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Tasks solved by MIPS but not by GPT-4: 13.** Michaud et al.,
    arXiv:2402.05110 (2024). Exact count, so the uncertainty is zero. -/
def mips_only_tasks : Measurement where
  experimentName := "Number of tasks solved by MIPS but not GPT-4"
  source := "Michaud et al., Opening the AI black box: program synthesis via mechanistic interpretability, arXiv:2402.05110 (2024)"
  doi := "10.48550/arXiv.2402.05110"
  year := 2024
  value := 13
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **"About half" is slightly more than half.** 62 < 2 · 32 = 64 (Michaud et
    al., arXiv:2402.05110). Stated as a strict inequality on the doubled count
    so that the lecture's rounding has a definite direction. -/
theorem mips_solved_over_half :
    mips_task_count.value < 2 * mips_tasks_solved.value := by
  norm_num [mips_task_count, mips_tasks_solved]

/-- **MIPS solved more tasks than GPT-4.** 30 < 32 (Michaud et al.,
    arXiv:2402.05110). A two-task margin, recorded as such. -/
theorem mips_beats_gpt4 :
    gpt4_tasks_solved.value < mips_tasks_solved.value := by
  norm_num [gpt4_tasks_solved, mips_tasks_solved]

/-- **The tasks both solved fit inside GPT-4's 30.** MIPS's 32 minus its 13
    exclusive tasks leaves 19 tasks both methods solved, and 19 ≤ 30 (Michaud et
    al., arXiv:2402.05110). A set-consistency check on the three counts. -/
theorem mips_overlap_fits_gpt4 :
    mips_tasks_solved.value - mips_only_tasks.value ≤ gpt4_tasks_solved.value := by
  norm_num [mips_tasks_solved, mips_only_tasks, gpt4_tasks_solved]

/-- **The union of the two solved sets fits inside the benchmark.** 32 + 30 − 19
    = 43 ≤ 62 (Michaud et al., arXiv:2402.05110): 43 tasks solved by at least
    one method, 19 by neither. Inclusion–exclusion on the recorded counts. -/
theorem mips_gpt4_union_le_tasks :
    mips_tasks_solved.value + gpt4_tasks_solved.value -
      (mips_tasks_solved.value - mips_only_tasks.value) ≤ mips_task_count.value := by
  norm_num [mips_tasks_solved, gpt4_tasks_solved, mips_only_tasks, mips_task_count]

/-! ### AI Feynman (Udrescu & Tegmark 2020) -/

/-- **Feynman Symbolic Regression Database, main set: 100 equations.** Udrescu &
    Tegmark, "AI Feynman: A physics-inspired method for symbolic regression",
    Science Advances 6, eaay2631 (2020). Exact count, so the uncertainty is zero. -/
def feynman_equation_count : Measurement where
  experimentName := "Feynman Symbolic Regression Database, equation count (main set)"
  source := "Udrescu & Tegmark, AI Feynman, Science Advances 6, eaay2631 (2020)"
  doi := "10.1126/sciadv.aay2631"
  year := 2020
  value := 100
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Main-set equations recovered by AI Feynman: 100 of 100.** Udrescu &
    Tegmark, Sci. Adv. 6, eaay2631 (2020). Exact count, so the uncertainty is
    zero. -/
def aifeynman_solved : Measurement where
  experimentName := "Number of Feynman equations recovered by AI Feynman"
  source := "Udrescu & Tegmark, AI Feynman, Science Advances 6, eaay2631 (2020)"
  doi := "10.1126/sciadv.aay2631"
  year := 2020
  value := 100
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Main-set equations recovered by Eureqa: 71 of 100.** Udrescu & Tegmark,
    Sci. Adv. 6, eaay2631 (2020). Exact count, so the uncertainty is zero. -/
def eureqa_solved : Measurement where
  experimentName := "Number of Feynman equations recovered by Eureqa"
  source := "Udrescu & Tegmark, AI Feynman, Science Advances 6, eaay2631 (2020)"
  doi := "10.1126/sciadv.aay2631"
  year := 2020
  value := 71
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Feynman bonus set: 20 equations.** Udrescu & Tegmark, Sci. Adv. 6,
    eaay2631 (2020). Exact count, so the uncertainty is zero. -/
def bonus_count : Measurement where
  experimentName := "Feynman bonus set, equation count"
  source := "Udrescu & Tegmark, AI Feynman, Science Advances 6, eaay2631 (2020)"
  doi := "10.1126/sciadv.aay2631"
  year := 2020
  value := 20
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Bonus equations recovered by AI Feynman: 18 of 20.** Udrescu & Tegmark,
    Sci. Adv. 6, eaay2631 (2020). Exact count, so the uncertainty is zero. -/
def aifeynman_bonus_solved : Measurement where
  experimentName := "Number of bonus equations recovered by AI Feynman"
  source := "Udrescu & Tegmark, AI Feynman, Science Advances 6, eaay2631 (2020)"
  doi := "10.1126/sciadv.aay2631"
  year := 2020
  value := 18
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Bonus equations recovered by Eureqa: 3 of 20.** Udrescu & Tegmark, Sci.
    Adv. 6, eaay2631 (2020). Exact count, so the uncertainty is zero. -/
def eureqa_bonus_solved : Measurement where
  experimentName := "Number of bonus equations recovered by Eureqa"
  source := "Udrescu & Tegmark, AI Feynman, Science Advances 6, eaay2631 (2020)"
  doi := "10.1126/sciadv.aay2631"
  year := 2020
  value := 3
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **AI Feynman recovered every main-set equation.** 100 = 100 (Udrescu &
    Tegmark, Sci. Adv. 6, eaay2631). -/
theorem aifeynman_complete :
    aifeynman_solved.value = feynman_equation_count.value := by
  norm_num [aifeynman_solved, feynman_equation_count]

/-- **Eureqa's gap is 29 equations.** 71 + 29 = 100 (Udrescu & Tegmark, Sci.
    Adv. 6, eaay2631). -/
theorem eureqa_gap :
    eureqa_solved.value + 29 = feynman_equation_count.value := by
  norm_num [eureqa_solved, feynman_equation_count]

/-- **AI Feynman did not recover every bonus equation.** 18 < 20 (Udrescu &
    Tegmark, Sci. Adv. 6, eaay2631). Recorded so the main-set 100 % cannot be
    read as "solves everything". -/
theorem bonus_not_complete :
    aifeynman_bonus_solved.value < bonus_count.value := by
  norm_num [aifeynman_bonus_solved, bonus_count]

/-- **On the bonus set AI Feynman recovered exactly six times as many equations
    as Eureqa.** 6 · 3 = 18 (Udrescu & Tegmark, Sci. Adv. 6, eaay2631). -/
theorem eureqa_bonus_gap :
    6 * eureqa_bonus_solved.value = aifeynman_bonus_solved.value := by
  norm_num [eureqa_bonus_solved, aifeynman_bonus_solved]

/-! ### Engels et al. 2025 — Table 1 -/

/-- **Months-of-the-year problems: 144.** Engels, Michaud, Liao, Gurnee &
    Tegmark, "Not All Language Model Features Are One-Dimensionally Linear",
    ICLR 2025, arXiv:2405.14860, Table 1. Exact count, so the uncertainty is
    zero. -/
def engels_month_tasks : Measurement where
  experimentName := "Months-of-the-year task count"
  source := "Engels, Michaud, Liao, Gurnee & Tegmark, ICLR 2025, arXiv:2405.14860, Table 1"
  doi := "10.48550/arXiv.2405.14860"
  year := 2025
  value := 144
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Days-of-the-week problems: 49.** Engels et al., ICLR 2025,
    arXiv:2405.14860, Table 1. Exact count, so the uncertainty is zero. -/
def engels_weekday_tasks : Measurement where
  experimentName := "Days-of-the-week task count"
  source := "Engels, Michaud, Liao, Gurnee & Tegmark, ICLR 2025, arXiv:2405.14860, Table 1"
  doi := "10.48550/arXiv.2405.14860"
  year := 2025
  value := 49
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Month problems correct, Llama 3: 143 of 144.** Engels et al., ICLR 2025,
    arXiv:2405.14860, Table 1. Exact count, so the uncertainty is zero. -/
def llama3_month_correct : Measurement where
  experimentName := "Number of month problems correct, Llama 3"
  source := "Engels, Michaud, Liao, Gurnee & Tegmark, ICLR 2025, arXiv:2405.14860, Table 1"
  doi := "10.48550/arXiv.2405.14860"
  year := 2025
  value := 143
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Weekday problems correct, Llama 3: 29 of 49.** Engels et al., ICLR 2025,
    arXiv:2405.14860, Table 1. Exact count, so the uncertainty is zero. -/
def llama3_weekday_correct : Measurement where
  experimentName := "Number of weekday problems correct, Llama 3"
  source := "Engels, Michaud, Liao, Gurnee & Tegmark, ICLR 2025, arXiv:2405.14860, Table 1"
  doi := "10.48550/arXiv.2405.14860"
  year := 2025
  value := 29
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Month problems correct, Mistral: 125 of 144.** Engels et al., ICLR 2025,
    arXiv:2405.14860, Table 1. Exact count, so the uncertainty is zero. -/
def mistral_month_correct : Measurement where
  experimentName := "Number of month problems correct, Mistral"
  source := "Engels, Michaud, Liao, Gurnee & Tegmark, ICLR 2025, arXiv:2405.14860, Table 1"
  doi := "10.48550/arXiv.2405.14860"
  year := 2025
  value := 125
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Weekday problems correct, Mistral: 31 of 49.** Engels et al., ICLR 2025,
    arXiv:2405.14860, Table 1. Exact count, so the uncertainty is zero. -/
def mistral_weekday_correct : Measurement where
  experimentName := "Number of weekday problems correct, Mistral"
  source := "Engels, Michaud, Liao, Gurnee & Tegmark, ICLR 2025, arXiv:2405.14860, Table 1"
  doi := "10.48550/arXiv.2405.14860"
  year := 2025
  value := 31
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Month problems correct, GPT-2: 10 of 144.** Engels et al., ICLR 2025,
    arXiv:2405.14860, Table 1. Exact count, so the uncertainty is zero. -/
def gpt2_month_correct : Measurement where
  experimentName := "Number of month problems correct, GPT-2"
  source := "Engels, Michaud, Liao, Gurnee & Tegmark, ICLR 2025, arXiv:2405.14860, Table 1"
  doi := "10.48550/arXiv.2405.14860"
  year := 2025
  value := 10
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Weekday problems correct, GPT-2: 8 of 49.** Engels et al., ICLR 2025,
    arXiv:2405.14860, Table 1. Exact count, so the uncertainty is zero. -/
def gpt2_weekday_correct : Measurement where
  experimentName := "Number of weekday problems correct, GPT-2"
  source := "Engels, Michaud, Liao, Gurnee & Tegmark, ICLR 2025, arXiv:2405.14860, Table 1"
  doi := "10.48550/arXiv.2405.14860"
  year := 2025
  value := 8
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **The two problem counts are the full pair grids.** 144 = 12 · 12 and 49 =
    7 · 7 (Engels et al., ICLR 2025, arXiv:2405.14860, Table 1): one problem per
    ordered pair of a month (or weekday) and an offset, which is what makes the
    circular-feature reading of the tasks well-posed. -/
theorem engels_task_grids :
    engels_month_tasks.value = 12 * 12 ∧ engels_weekday_tasks.value = 7 * 7 := by
  constructor <;> norm_num [engels_month_tasks, engels_weekday_tasks]

/-- **Every correct count fits inside its task count.** The six Table 1 cells
    (Engels et al., ICLR 2025, arXiv:2405.14860) against 144 and 49 — the
    transcription sanity check. -/
theorem engels_counts_within_tasks :
    llama3_month_correct.value ≤ engels_month_tasks.value ∧
    mistral_month_correct.value ≤ engels_month_tasks.value ∧
    gpt2_month_correct.value ≤ engels_month_tasks.value ∧
    llama3_weekday_correct.value ≤ engels_weekday_tasks.value ∧
    mistral_weekday_correct.value ≤ engels_weekday_tasks.value ∧
    gpt2_weekday_correct.value ≤ engels_weekday_tasks.value := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    norm_num [llama3_month_correct, mistral_month_correct, gpt2_month_correct,
      llama3_weekday_correct, mistral_weekday_correct, gpt2_weekday_correct,
      engels_month_tasks, engels_weekday_tasks]

/-- **Llama 3 is near-perfect on months.** 140 ≤ 143 of 144 (Engels et al.,
    ICLR 2025, arXiv:2405.14860, Table 1). -/
theorem engels_months_near_perfect :
    (140 : ℚ) ≤ llama3_month_correct.value := by
  norm_num [llama3_month_correct]

/-- **Llama 3 is below two thirds on weekdays.** 3 · 29 = 87 < 98 = 2 · 49
    (Engels et al., ICLR 2025, arXiv:2405.14860, Table 1). The same model that
    misses one month problem in 144 misses twenty weekday problems in 49. -/
theorem engels_weekdays_below_two_thirds :
    llama3_weekday_correct.value * 3 < engels_weekday_tasks.value * 2 := by
  norm_num [llama3_weekday_correct, engels_weekday_tasks]

/-- **Llama 3's month accuracy, derived from the two counts** rather than
    transcribed as a published rate: 143 / 144 (Engels et al., ICLR 2025,
    arXiv:2405.14860, Table 1). The one rate in this file whose denominator is
    on record, which is why it is a quotient of `Measurement` values and not a
    bare ℚ literal. -/
def engels_llama3_month_rate : ℚ :=
  llama3_month_correct.value / engels_month_tasks.value

/-- The derived rate evaluates to 143/144. -/
theorem engels_llama3_month_rate_eq : engels_llama3_month_rate = 143 / 144 := by
  norm_num [engels_llama3_month_rate, llama3_month_correct, engels_month_tasks]

/-- **The ranking of the two 7–8 B models reverses between tasks.** Mistral is
    below Llama 3 on months (125 < 143) and above it on weekdays (29 < 31)
    (Engels et al., ICLR 2025, arXiv:2405.14860, Table 1). -/
theorem engels_weekday_ranking_reverses :
    mistral_month_correct.value < llama3_month_correct.value ∧
    llama3_weekday_correct.value < mistral_weekday_correct.value := by
  constructor <;>
    norm_num [mistral_month_correct, llama3_month_correct,
      llama3_weekday_correct, mistral_weekday_correct]

/-- **GPT-2 is at chance.** 10 · 12 = 120 ≤ 144, i.e. at or below the 1-in-12
    month chance level, and 49 ≤ 56 = 8 · 7, i.e. at or above the 1-in-7 weekday
    chance level (Engels et al., ICLR 2025, arXiv:2405.14860, Table 1). The
    circular features the paper finds are not a property of every model. -/
theorem engels_gpt2_at_chance :
    gpt2_month_correct.value * 12 ≤ engels_month_tasks.value ∧
    engels_weekday_tasks.value ≤ gpt2_weekday_correct.value * 7 := by
  constructor <;>
    norm_num [gpt2_month_correct, engels_month_tasks, engels_weekday_tasks,
      gpt2_weekday_correct]

/-! ### Faults in Our Formal Benchmarking (Ammanamanchi, Bhat & Biderman 2026) -/

/-- **Defect findings raised across Lean theorem-proving benchmarks: 4,833.**
    Ammanamanchi, Bhat & Biderman, "Faults in Our Formal Benchmarking: Dataset
    Defects and Evaluation Failures in Lean Theorem Proving", arXiv:2606.29493
    (2026). Exact count, so the uncertainty is zero. -/
def faults_findings_total : Measurement where
  experimentName := "Faults in Our Formal Benchmarking, defect findings count"
  source := "Ammanamanchi, Bhat & Biderman, Faults in Our Formal Benchmarking, arXiv:2606.29493 (2026)"
  doi := "10.48550/arXiv.2606.29493"
  year := 2026
  value := 4833
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Findings certified: 398 of 4,833.** Ammanamanchi, Bhat & Biderman,
    arXiv:2606.29493 (2026). Exact count, so the uncertainty is zero. -/
def faults_findings_certified : Measurement where
  experimentName := "Faults in Our Formal Benchmarking, certified findings count"
  source := "Ammanamanchi, Bhat & Biderman, Faults in Our Formal Benchmarking, arXiv:2606.29493 (2026)"
  doi := "10.48550/arXiv.2606.29493"
  year := 2026
  value := 398
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Between 8 % and 9 % of the findings are certified.** 398 / 4,833 ≈ 0.0823
    (Ammanamanchi, Bhat & Biderman, arXiv:2606.29493). Two-sided, so the figure
    the lecture's benchmarks sit on top of has a definite size. -/
theorem faults_certified_rate_bracket :
    (8 : ℚ) / 100 < faults_findings_certified.value / faults_findings_total.value ∧
    faults_findings_certified.value / faults_findings_total.value < (9 : ℚ) / 100 := by
  constructor <;> norm_num [faults_findings_certified, faults_findings_total]

/-! ### PhysProof's own honest-count profile at commit 2a36cb2d5

Read from `.proof-kind-summary.json` (generated by `classify-proof-kind.py`,
six buckets since s888) at commit `2a36cb2d5`, 2026-09-03 — the last commit
before this session. The records follow the `ProofEconomyTest.lean`
self-measurement idiom. -/

/-- **Headline done count: 657.** `.proof-kind-summary.json` key `headline_done`
    at commit 2a36cb2d5 (2026-09-03); CLAUDE.md § Current Project State reads
    "Done: 657 — 557 genuine · 79 axiom-discharged · 21 specified". Exact count
    of declarations, so the uncertainty is zero; `physproof_headline_partition`
    checks it against the three buckets it sums. -/
def physproof_done_headline : Measurement where
  experimentName := "PhysProof headline done count (genuine + specified + axiom-discharged)"
  source := "PhysProof .proof-kind-summary.json (headline_done) at commit 2a36cb2d5, 2026-09-03"
  doi := ""
  year := 2026
  value := 657
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Genuine proofs: 557.** `.proof-kind-summary.json` key `counts.genuine`
    (also `honest_genuine_count`) at commit 2a36cb2d5. The instrument's
    default bucket: a proof that does actual work, or at least typechecks with
    none of the red flags below. Exact count, so the uncertainty is zero. -/
def physproof_genuine : Measurement where
  experimentName := "PhysProof genuine proof count"
  source := "PhysProof .proof-kind-summary.json (counts.genuine) at commit 2a36cb2d5, 2026-09-03"
  doi := ""
  year := 2026
  value := 557
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Specified (conditional-form) closures: 21.** `.proof-kind-summary.json`
    key `counts.specified` at commit 2a36cb2d5: theorems in
    `.conditional-form-report.json`, whose proof projects their hypotheses into
    their conclusion. Exact count, so the uncertainty is zero. -/
def physproof_specified : Measurement where
  experimentName := "PhysProof specified (conditional-form) closure count"
  source := "PhysProof .proof-kind-summary.json (counts.specified) at commit 2a36cb2d5, 2026-09-03"
  doi := ""
  year := 2026
  value := 21
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Axiom-discharged closures: 79.** `.proof-kind-summary.json` key
    `counts.axiom_discharged` at commit 2a36cb2d5: proofs whose body is a direct
    invocation of a project axiom. Exact count, so the uncertainty is zero. -/
def physproof_axiom_discharged : Measurement where
  experimentName := "PhysProof axiom-discharged closure count"
  source := "PhysProof .proof-kind-summary.json (counts.axiom_discharged) at commit 2a36cb2d5, 2026-09-03"
  doi := ""
  year := 2026
  value := 79
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Vacuous closures: 3.** `.proof-kind-summary.json` key `counts.vacuous`
    at commit 2a36cb2d5 (`gluonRep_dim`, `quantumDiscord_nonneg`,
    `wilsonAction_continuum_limit` in `vacuous_detail`, all disclosed):
    exfalso-on-false-hypothesis or `True`-conclusion patterns. Kernel-accepted,
    excluded from the headline. Exact count, so the uncertainty is zero. -/
def physproof_vacuous : Measurement where
  experimentName := "PhysProof vacuous closure count"
  source := "PhysProof .proof-kind-summary.json (counts.vacuous) at commit 2a36cb2d5, 2026-09-03"
  doi := ""
  year := 2026
  value := 3
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Warrant-empty closures: 13.** `.proof-kind-summary.json` key
    `counts.warrant_empty` (= `warrant_empty_excluded`) at commit 2a36cb2d5:
    proofs whose transitive axiom closure contains a kernel-refuted axiom — the
    proof form may be genuine, the warrant is void (s888, D3a). Kernel-accepted,
    excluded from the headline. Exact count, so the uncertainty is zero. -/
def physproof_warrant_empty : Measurement where
  experimentName := "PhysProof warrant-empty closure count"
  source := "PhysProof .proof-kind-summary.json (counts.warrant_empty) at commit 2a36cb2d5, 2026-09-03"
  doi := ""
  year := 2026
  value := 13
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Inhabitation-only closures: 7.** `.proof-kind-summary.json` key
    `counts.inhabitation_only` (= `inhabitation_only_excluded`) at commit
    2a36cb2d5: the curated `.inhabitation-only.json` registry — constant witness
    and a statement that admits no failing input, so the proof closes by
    inhabiting the type, not by establishing the content (s888, D3b).
    Kernel-accepted, excluded from the headline. Exact count, so the
    uncertainty is zero. -/
def physproof_inhabitation_only : Measurement where
  experimentName := "PhysProof inhabitation-only closure count"
  source := "PhysProof .proof-kind-summary.json (counts.inhabitation_only) at commit 2a36cb2d5, 2026-09-03"
  doi := ""
  year := 2026
  value := 7
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Permanent-by-design sorrys: 26.** CLAUDE.md § Current Project State
    ("Permanent (by design): 26 — documented admissions; DO NOT DISCHARGE") and
    `.sorry-db` `stats.permanent` at commit 2a36cb2d5. Not failures: each is an
    admission whose sorry IS the content. Exact count, so the uncertainty is
    zero. -/
def physproof_permanent_sorrys : Measurement where
  experimentName := "PhysProof permanent-by-design sorry count"
  source := "PhysProof CLAUDE.md § Current Project State and .sorry-db stats.permanent at commit 2a36cb2d5, 2026-09-03"
  doi := ""
  year := 2026
  value := 26
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Open sorrys: 7.** `.proof-kind-summary.json` key `counts.open` at commit
    2a36cb2d5 (CLAUDE.md § Current Project State: "Open: 7"). Exact count, so
    the uncertainty is zero. -/
def physproof_open_sorrys : Measurement where
  experimentName := "PhysProof open sorry count"
  source := "PhysProof .proof-kind-summary.json (counts.open) at commit 2a36cb2d5, 2026-09-03"
  doi := ""
  year := 2026
  value := 7
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **The headline is the sum of its three buckets.** 557 + 21 + 79 = 657
    (`.proof-kind-summary.json` at 2a36cb2d5). A transcription cross-check. -/
theorem physproof_headline_partition :
    physproof_genuine.value + physproof_specified.value +
      physproof_axiom_discharged.value = physproof_done_headline.value := by
  norm_num [physproof_genuine, physproof_specified, physproof_axiom_discharged,
    physproof_done_headline]

/-- **The extractable fraction of PhysProof's headline: 557/657.** Genuine over
    headline done, `.proof-kind-summary.json` at commit 2a36cb2d5. The paper's
    quantity is "the closures whose specification says what was meant"; this
    is its proxy on the one corpus with a complete audit — the numerator is
    measured by the honest-count instrument, the denominator is the headline.
    Pinned to one commit; the next `make honesty` run moves it. -/
theorem physproof_extractable_fraction :
    (physproof_genuine.value / physproof_done_headline.value : ℚ) = 557 / 657 := by
  norm_num [physproof_genuine, physproof_done_headline]

/-- **The extractable fraction lies strictly between 84 % and 85 %.** 557/657 ≈
    0.8478. Two-sided, so a re-measurement that moves it either way is
    detectable. -/
theorem physproof_extractable_fraction_bracket :
    (84 : ℚ) / 100 < 557 / 657 ∧ (557 : ℚ) / 657 < 85 / 100 := by
  constructor <;> norm_num

/-- **Spec-level failures among PhysProof's kernel-accepted closures: 123.** The
    sum 21 + 79 + 3 + 13 + 7 of every bucket the honest-count instrument
    classifies as kernel-accepted but not establishing its intended claim —
    specified, axiom-discharged, vacuous, warrant-empty, inhabitation-only
    (`.proof-kind-summary.json` at commit 2a36cb2d5). Written as the sum so the
    provenance of each summand is visible; `physproof_spec_failures_from_records`
    ties it to the five records. -/
def physproofSpecFailures : ℚ := 21 + 79 + 3 + 13 + 7

/-- **Kernel-accepted closures in PhysProof: 680.** The headline 657 plus the
    three headline-excluded buckets 3 + 13 + 7 — every declaration the Lean
    kernel accepted, whatever the instrument later said about it
    (`.proof-kind-summary.json` at commit 2a36cb2d5; the same figure appears
    there as `provenance_census.present` in `.sorry-db`). -/
def physproofKernelAccepted : ℚ := 657 + 3 + 13 + 7

/-- The five records sum to `physproofSpecFailures`. -/
theorem physproof_spec_failures_from_records :
    physproof_specified.value + physproof_axiom_discharged.value +
      physproof_vacuous.value + physproof_warrant_empty.value +
      physproof_inhabitation_only.value = physproofSpecFailures := by
  norm_num [physproof_specified, physproof_axiom_discharged, physproof_vacuous,
    physproof_warrant_empty, physproof_inhabitation_only, physproofSpecFailures]

/-- The headline record plus the three excluded-bucket records sum to
    `physproofKernelAccepted`. -/
theorem physproof_kernel_accepted_from_records :
    physproof_done_headline.value + physproof_vacuous.value +
      physproof_warrant_empty.value + physproof_inhabitation_only.value =
      physproofKernelAccepted := by
  norm_num [physproof_done_headline, physproof_vacuous, physproof_warrant_empty,
    physproof_inhabitation_only, physproofKernelAccepted]

/-- **PhysProof's spec-level failure rate: 123/680.** Spec failures over
    kernel-accepted closures at commit 2a36cb2d5 — the rate at which "the
    kernel accepted it" and "it establishes what it was meant to" come apart on
    this corpus. -/
theorem physproof_spec_failure_rate :
    physproofSpecFailures / physproofKernelAccepted = 123 / 680 := by
  norm_num [physproofSpecFailures, physproofKernelAccepted]

/-- **The spec-level failure rate lies strictly between 18 % and 19 %.** 123/680
    ≈ 0.1809. Two-sided. -/
theorem physproof_spec_failure_bracket :
    (18 : ℚ) / 100 < 123 / 680 ∧ (123 : ℚ) / 680 < 19 / 100 := by
  constructor <;> norm_num

/-- **Axiom discharge is the majority mode of spec-level failure.** 123 < 2 · 79
    = 158 (`.proof-kind-summary.json` at 2a36cb2d5): 79 of the 123 failures are
    proofs whose body is a project axiom, which is exactly the shape the paper's
    "specification, not proof" diagnosis names. -/
theorem physproof_axiom_discharge_dominates :
    physproofSpecFailures < 2 * physproof_axiom_discharged.value := by
  norm_num [physproofSpecFailures, physproof_axiom_discharged]

/-- **The three headline-excluded buckets are small next to the two included
    ones.** 3 + 13 + 7 = 23 < 100 = 21 + 79 (`.proof-kind-summary.json` at
    2a36cb2d5). The s888 exclusion moved a minority of the spec failures out of
    the headline; the majority were already inside it. -/
theorem physproof_minor_buckets_small :
    physproof_vacuous.value + physproof_warrant_empty.value +
      physproof_inhabitation_only.value <
      physproof_specified.value + physproof_axiom_discharged.value := by
  norm_num [physproof_vacuous, physproof_warrant_empty, physproof_inhabitation_only,
    physproof_specified, physproof_axiom_discharged]

/-- **Sorry tokens in source: 33 = 7 open + 26 permanent.** CLAUDE.md § Current
    Project State ("Sorry tokens in source: 33 (= open + permanent)") at commit
    2a36cb2d5. -/
theorem physproof_sorry_tokens :
    physproof_open_sorrys.value + physproof_permanent_sorrys.value = 33 := by
  norm_num [physproof_open_sorrys, physproof_permanent_sorrys]

/-- **Documented admissions outnumber open work.** 7 < 26 (CLAUDE.md § Current
    Project State at 2a36cb2d5). Recorded because the paper's argument turns on
    the difference between a sorry that admits and a closure that pretends. -/
theorem physproof_permanent_exceed_open :
    physproof_open_sorrys.value < physproof_permanent_sorrys.value := by
  norm_num [physproof_open_sorrys, physproof_permanent_sorrys]

/-! ## B. Published rates without denominators — ℚ defs (the s763 rule)

Each of these is a figure quoted as a percentage. None is a `Measurement`: a
record with `uncertainty := 0` would claim an exactness the quote does not
carry, and the denominator is either absent or not independently held here. -/

/-- **DafnyBench, Claude 3 Opus: "∼68 %".** Loughridge et al., arXiv:2406.08467
    (2024), the strongest model in the original evaluation. Quoted as an
    approximate percentage with no count given, hence a ℚ def and not a
    `Measurement`. -/
def dafnybench_claude3opus_rate : ℚ := 68 / 100

/-- **DafnyBench, model union, 2025: "96 % now".** The lecture's figure, carried
    by the vericoding paper's re-evaluation of DafnyBench as a union over models
    (Bursuc et al., arXiv:2509.22908). A union rate is not any one model's rate;
    a ℚ def, not a `Measurement`. -/
def dafnybench_union_rate_2025 : ℚ := 96 / 100

/-- **Vericoding, model union of nine LLMs, Dafny: 82.2 %.** Bursuc et al.,
    arXiv:2509.22908 (2025). Published as a percentage of the 3,029 Dafny
    specifications; the union count itself is not quoted, hence a ℚ def. -/
def vericoding_union_rate_dafny : ℚ := 822 / 1000

/-- **Vericoding, model union of nine LLMs, Verus: 44.3 %.** Bursuc et al.,
    arXiv:2509.22908 (2025). A ℚ def for the same reason as the Dafny rate. -/
def vericoding_union_rate_verus : ℚ := 443 / 1000

/-- **Vericoding, model union of nine LLMs, Lean: 26.8 %.** Bursuc et al.,
    arXiv:2509.22908 (2025). The lowest of the three, on the largest slice
    (`vericoding_lean_majority`). A ℚ def. -/
def vericoding_union_rate_lean : ℚ := 268 / 1000

/-- **Vericoding audit, share of successful outputs with a weak specification:
    9 %.** Bursuc et al., arXiv:2509.22908 (2025) — a manual audit of five
    successful outputs per language per source, CONDITIONED ON SUCCESS. A share
    of a small audited sample, hence a ℚ def and not a `Measurement`. -/
def vericoding_weak_spec_share : ℚ := 9 / 100

/-- **Vericoding audit, share of successful outputs with a poor translation of
    the natural-language intent: 15 %.** Bursuc et al., arXiv:2509.22908 (2025),
    the same five-per-cell audit conditioned on success. A ℚ def. -/
def vericoding_poor_translation_share : ℚ := 15 / 100

/-- **Yao 2026, GPT-5.4 at K = 50 LLM calls: 95.0 %.** Yao, arXiv:2605.27485
    (2026), on the 423-specification Lean subset (`yao_lean_subset_count`) —
    NOT on the full 7,141 Lean specifications. The lecture says "95 %". A ℚ def:
    the solved count is not quoted here, and the denominator is the subset. -/
def yao_gpt54_k50_rate : ℚ := 950 / 1000

/-- **Yao 2026, GPT-5.4 single call: 24.6 %.** Yao, arXiv:2605.27485 (2026), the
    same model without the tree search. A ℚ def. -/
def yao_gpt54_single_call_rate : ℚ := 246 / 1000

/-- **Yao 2026, union of six models: 32.2 %.** Yao, arXiv:2605.27485 (2026). A
    ℚ def; the comparison theorems below are arithmetic over the published
    rates as printed. -/
def yao_six_model_union_rate : ℚ := 322 / 1000

/-- **The audited spec-level defect share among vericoding successes is 24 %.**
    9 % weak specifications + 15 % poor translations (Bursuc et al.,
    arXiv:2509.22908). The two audit categories are the two ways a kernel-
    accepted program can fail to be what was asked for. -/
theorem vericoding_success_spec_defect_rate :
    vericoding_weak_spec_share + vericoding_poor_translation_share = 24 / 100 := by
  norm_num [vericoding_weak_spec_share, vericoding_poor_translation_share]

/-- **Spec-level failure is not negligible, on two independent corpora.** 15 % <
    123/680 (PhysProof at 2a36cb2d5) and 15 % < 24 % (the vericoding success
    audit, Bursuc et al., arXiv:2509.22908). Two corpora sharing no code, no
    instrument and no authorship both put the rate at which kernel-accepted
    closures fail to establish their intended claim above one in seven. -/
theorem spec_failure_is_not_negligible :
    (15 : ℚ) / 100 < 123 / 680 ∧ (15 : ℚ) / 100 < 24 / 100 := by
  constructor <;> norm_num

/-- **The union rates fall as the language's proof obligations grow.** Lean
    26.8 % < Verus 44.3 % < Dafny 82.2 % (Bursuc et al., arXiv:2509.22908). -/
theorem vericoding_union_rates_ordered :
    vericoding_union_rate_lean < vericoding_union_rate_verus ∧
    vericoding_union_rate_verus < vericoding_union_rate_dafny := by
  constructor <;>
    norm_num [vericoding_union_rate_lean, vericoding_union_rate_verus,
      vericoding_union_rate_dafny]

/-- **The Lean union rate is under a third of the Dafny one.** 3 · 0.268 = 0.804
    < 0.822 (Bursuc et al., arXiv:2509.22908). -/
theorem lean_union_below_dafny_third :
    3 * vericoding_union_rate_lean < vericoding_union_rate_dafny := by
  norm_num [vericoding_union_rate_lean, vericoding_union_rate_dafny]

/-- **DafnyBench climbed from "∼68 %" to "96 %".** One model in 2024 against a
    union of models in 2025 (Loughridge et al., arXiv:2406.08467; Bursuc et
    al., arXiv:2509.22908). The two figures have different denominators in the
    model direction, which the lecture's "now" elides; the inequality is what
    survives the elision. -/
theorem dafnybench_rate_climb :
    dafnybench_claude3opus_rate < dafnybench_union_rate_2025 := by
  norm_num [dafnybench_claude3opus_rate, dafnybench_union_rate_2025]

/-- **Tree search multiplies the single-call rate by between 3 and 4.** 3 ·
    0.246 = 0.738 < 0.950 < 0.984 = 4 · 0.246 (Yao, arXiv:2605.27485). Two-
    sided: the "95 %" is a search result, not a model capability, by a factor
    the bracket pins. -/
theorem yao_search_multiplier :
    3 * yao_gpt54_single_call_rate < yao_gpt54_k50_rate ∧
    yao_gpt54_k50_rate < 4 * yao_gpt54_single_call_rate := by
  constructor <;> norm_num [yao_gpt54_single_call_rate, yao_gpt54_k50_rate]

/-- **A six-model union at a single call is below one model with search.**
    32.2 % < 95.0 % (Yao, arXiv:2605.27485), as the two rates are printed. -/
theorem yao_union_below_search :
    yao_six_model_union_rate < yao_gpt54_k50_rate := by
  norm_num [yao_six_model_union_rate, yao_gpt54_k50_rate]

/-! ## The testable prediction -/

/-- **PhysProof spec-level failures as a `Measurement`: 123.** The record form
    of `physproofSpecFailures` — 21 specified + 79 axiom-discharged + 3 vacuous +
    13 warrant-empty + 7 inhabitation-only from `.proof-kind-summary.json` at
    commit 2a36cb2d5 (2026-09-03). Exact count of declarations, so the
    uncertainty is zero. `doi := ""` because the instrument is PhysProof's own,
    per the `ProofEconomyTest.lean` idiom: the datum is auditable at the pinned
    commit rather than at a DOI, and the unfalsifiable-prediction scanner's
    `uncited-measurement` note on this instance is the documented cost of a
    self-measurement, not a defect to suppress. -/
def physproof_spec_failures_count : Measurement where
  experimentName := "PhysProof spec-level failure count among kernel-accepted closures"
  source := "PhysProof .proof-kind-summary.json (specified + axiom_discharged + vacuous + warrant_empty + inhabitation_only) at commit 2a36cb2d5, 2026-09-03"
  doi := ""
  year := 2026
  value := 123
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- The record and the ℚ def agree. -/
theorem physproof_spec_failures_count_eq :
    physproof_spec_failures_count.value = physproofSpecFailures := by
  norm_num [physproof_spec_failures_count, physproofSpecFailures]

/-- Phantom label for the spec-failure prediction. -/
inductive SpecFailureExperiment : Type

/-- **The paper's claim as a testable prediction.** Spec-level failure among
    kernel-accepted closures is a minority but not negligible: between 5 % and
    50 % of the 680 kernel-accepted closures, i.e. the band `[34, 340]`. The
    measured count is 123, so the prediction is consistent.

    The band is violable in both directions, and both violations mean
    something. A detector-clean `make honesty` run — 0 spec failures — falls
    below 34 and refutes "not negligible"; that is the outcome the paper's
    critics should want, and it breaks this build. A count above 340 — more
    than half of what the kernel accepted — refutes "a minority", and would
    say the corpus is mostly specification wearing proof's clothes. Either is
    the reachable violator `TestablePrediction.falsify` needs. The datum is
    pinned to commit 2a36cb2d5; every re-measurement re-tests it. -/
noncomputable instance : TestablePrediction SpecFailureExperiment where
  theoreticalBound := Set.Icc 34 340
  measurement := physproof_spec_failures_count

/-- The measured spec-failure count is consistent with the minority-but-not-
    negligible band. -/
theorem spec_failure_consistent :
    TestablePrediction.isConsistent (alpha := SpecFailureExperiment) := by
  change physproof_spec_failures_count.consistentWith (Set.Icc 34 340)
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [physproof_spec_failures_count] <;> norm_num

/-! ## The falsifiers -/

/-- **Popper's form.** Any theory `T` that implies spec-level failures are
    absent — "a kernel-accepted closure establishes what it was meant to", the
    reading of "verified" the lecture invites — is refuted by the count: at
    commit 2a36cb2d5 there are 123, not 0. The hypothesis `hT` is the only
    thing a proponent of `T` has to supply; the count does the rest.

    The falsifier in the other direction is the NEXT `make honesty` run. This
    theorem is pinned to commit 2a36cb2d5: if a later run classifies every
    kernel-accepted closure as genuine, `physproofSpecFailures` must be
    re-recorded as 0, this theorem's proof stops going through, and the build
    breaks — which is what a self-measurement being refutable by re-measurement
    looks like in Lean. -/
theorem physproof_falsifies_free_spec (T : Prop)
    (hT : T → physproofSpecFailures = 0) : ¬ T :=
  fun t => absurd (hT t) (by norm_num [physproofSpecFailures])

/-- **The falsifier, in the `Validation/` idiom.** The extractable-fraction
    reading, as recorded here, holds exactly while (i) the headline over-counts
    the genuine, (ii) spec-level failure exceeds 15 % of PhysProof's
    kernel-accepted closures, and (iii) the vericoding success audit's
    spec-defect share exceeds 15 %.

    A `make honesty` run at which every kernel-accepted closure is genuine
    refutes (i) and (ii); a corrected vericoding audit under 15 % refutes
    (iii). Either breaks this build. That is the point of recording the
    conjunction as a theorem rather than a paragraph. -/
theorem extractable_fraction_falsifier :
    physproof_genuine.value < physproof_done_headline.value ∧
    (15 : ℚ) / 100 < physproofSpecFailures / physproofKernelAccepted ∧
    (15 : ℚ) / 100 < vericoding_weak_spec_share + vericoding_poor_translation_share := by
  refine ⟨?_, ?_, ?_⟩ <;>
    norm_num [physproof_genuine, physproof_done_headline, physproofSpecFailures,
      physproofKernelAccepted, vericoding_weak_spec_share,
      vericoding_poor_translation_share]

/-! ## The bridge the measurements do NOT license

Recorded explicitly, because the tempting inference is the one to refuse. -/

/-- **What is anchored, and what is not.** The paper's formal claims are proved
    in the session-902 Interpretability theorem modules and stand on their own;
    they are theorems about specifications and kernels, not about benchmarks.
    The measurements above stand on their own too. This `def` records, as a
    piece of prose the dashboard can display, that no implication runs between
    them, and that the "extractable fraction" measured here is a proxy with a
    headline denominator. -/
def vericodingAnchoringScope : List String :=
  [ "PROVED, independent of any measurement: the six Interpretability theorem modules of session 902 — a kernel checks a proof against a specification, never the specification against intent; none of them imports this file and this file imports none of them."
  , "MEASURED, independent of any theorem: the benchmark sizes and solve counts above, the published rates as printed, and PhysProof's own honest-count profile at commit 2a36cb2d5 (557 genuine of 657; 123 spec-level failures of 680 kernel-accepted)."
  , "NOT CLAIMED: that any benchmark number validates any theorem here; that the extractable fraction has a measured denominator — our proxy counts attempted exports, not intents; that the lecture's uncorroborated figures (\"one week\", \"five months\") are data." ]

/-- **Derived extractable-fraction ratio and headline partition.**
    Connects the three-bucket headline partition (`physproof_headline_partition`),
    the exact extractable-fraction ratio `557 / 657` (`physproof_extractable_fraction`),
    and the strict `[84%, 85%]` bracket (`physproof_extractable_fraction_bracket`). -/
theorem vericoding_extractable_fraction_matches_derived :
    physproof_genuine.value + physproof_specified.value +
      physproof_axiom_discharged.value = physproof_done_headline.value ∧
    physproof_genuine.value / physproof_done_headline.value = 557 / 657 ∧
    ((84 : ℚ) / 100 < physproof_genuine.value / physproof_done_headline.value ∧
     physproof_genuine.value / physproof_done_headline.value < 85 / 100) := by
  refine ⟨physproof_headline_partition, physproof_extractable_fraction, ?_⟩
  rw [physproof_extractable_fraction]
  exact physproof_extractable_fraction_bracket

/-/-- **Derived spec-level failure rate, consistency certificate, and cross-corpus lower bound.**
    Connects the five-bucket spec-failure sum (`physproof_spec_failures_from_records`),
    the kernel-accepted denominator (`physproof_kernel_accepted_from_records`),
    the exact spec-failure rate `123 / 680` (`physproof_spec_failure_rate`),
    its `[18%, 19%]` bracket (`physproof_spec_failure_bracket`), and the
    testable-prediction consistency certificate (`spec_failure_consistent`). -/
theorem vericoding_spec_failure_rate_matches_derived :
    physproof_specified.value + physproof_axiom_discharged.value +
      physproof_vacuous.value + physproof_warrant_empty.value +
      physproof_inhabitation_only.value = physproofSpecFailures ∧
    physproof_done_headline.value + physproof_vacuous.value +
      physproof_warrant_empty.value + physproof_inhabitation_only.value =
      physproofKernelAccepted ∧
    physproofSpecFailures / physproofKernelAccepted = 123 / 680 ∧
    ((18 : ℚ) / 100 < physproofSpecFailures / physproofKernelAccepted ∧
     physproofSpecFailures / physproofKernelAccepted < 19 / 100) ∧
    TestablePrediction.isConsistent (alpha := SpecFailureExperiment) := by
  refine ⟨physproof_spec_failures_from_records,
          physproof_kernel_accepted_from_records,
          physproof_spec_failure_rate, ?_,
          spec_failure_consistent⟩
  rw [physproof_spec_failure_rate]
  exact physproof_spec_failure_bracket

/-- Ratio of Yao's 423-specification Lean evaluation subset to the 7,141 Lean
    specifications in the full vericoding benchmark. -/
def vericoding_w5_lean_subset_ratio : ℚ :=
  yao_lean_subset_count.value / vericoding_spec_count_lean.value

/-- Certified defect rate across Lean theorem-proving benchmarks in
    Ammanamanchi, Bhat & Biderman (2026): `398 / 4833`. -/
def vericoding_w5_certified_defect_rate : ℚ :=
  faults_findings_certified.value / faults_findings_total.value

/-- Inclusion-exclusion union of tasks solved by MIPS or GPT-4 on the 62-task
    MIPS benchmark. -/
def vericoding_w5_mips_gpt4_union : ℚ :=
  mips_tasks_solved.value + gpt4_tasks_solved.value -
    (mips_tasks_solved.value - mips_only_tasks.value)

/-- **Derived vericoding 3-language partition, Yao Lean subset ratio, and benchmark defect rate.**
    Connects the 3-language vericoding specification sum (`12,504`), the 3-slice
    Yao Lean subset sum (`423`), the two-sided subset ratio bracket
    (`1/17 < 423/7141 < 1/16`), the `[8%, 9%]` certified benchmark-defect rate
    bracket (`398/4833`), and the singleton interval consistency of
    `vericoding_spec_count_total` and `yao_lean_subset_count`. -/
theorem vericoding_w5_benchmark_and_subset_partition_matches_derived :
    vericoding_spec_count_dafny.value + vericoding_spec_count_verus.value +
      vericoding_spec_count_lean.value = vericoding_spec_count_total.value ∧
    yao_subset_bignum.value + yao_subset_verified_cogen.value +
      yao_subset_verina.value = yao_lean_subset_count.value ∧
    ((1 : ℚ) / 17 < vericoding_w5_lean_subset_ratio ∧
     vericoding_w5_lean_subset_ratio < 1 / 16) ∧
    ((8 : ℚ) / 100 < vericoding_w5_certified_defect_rate ∧
     vericoding_w5_certified_defect_rate < 9 / 100) ∧
    vericoding_spec_count_total.consistentWith (Set.Icc (12504 : ℝ) 12504) ∧
    yao_lean_subset_count.consistentWith (Set.Icc (423 : ℝ) 423) := by
  refine ⟨vericoding_counts_add, yao_subset_counts_add, ?_,
          faults_certified_rate_bracket, ?_, ?_⟩
  · constructor <;>
      norm_num [vericoding_w5_lean_subset_ratio, yao_lean_subset_count,
        vericoding_spec_count_lean]
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [vericoding_spec_count_total])
      (by simp [vericoding_spec_count_total])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [yao_lean_subset_count])
      (by simp [yao_lean_subset_count])

/-- **Derived MIPS inclusion-exclusion union, AI Feynman recovery laws, and Engels circular-feature grids.**
    Connects the MIPS/GPT-4 inclusion-exclusion union (`43 ≤ 62`), the AI Feynman
    main-set (`100 = 100`, `71 + 29 = 100`) and bonus-set (`6 · 3 = 18`) recovery
    identities, the Engels et al. `12² = 144` and `7² = 49` circular-feature task
    grids and derived Llama-3 accuracy (`143/144`), and the interval consistency
    of `aifeynman_solved`, `engels_month_tasks`, and `engels_weekday_tasks`. -/
theorem vericoding_w5_mips_feynman_engels_matches_derived :
    (vericoding_w5_mips_gpt4_union = 43 ∧
     vericoding_w5_mips_gpt4_union ≤ mips_task_count.value) ∧
    (aifeynman_solved.value = feynman_equation_count.value ∧
     eureqa_solved.value + 29 = feynman_equation_count.value ∧
     6 * eureqa_bonus_solved.value = aifeynman_bonus_solved.value) ∧
    (engels_month_tasks.value = 12 * 12 ∧
     engels_weekday_tasks.value = 7 * 7 ∧
     engels_llama3_month_rate = 143 / 144) ∧
    aifeynman_solved.consistentWith (Set.Icc (100 : ℝ) 100) ∧
    engels_month_tasks.consistentWith (Set.Icc (144 : ℝ) 144) ∧
    engels_weekday_tasks.consistentWith (Set.Icc (49 : ℝ) 49) := by
  refine ⟨⟨by norm_num [vericoding_w5_mips_gpt4_union, mips_tasks_solved,
                gpt4_tasks_solved, mips_only_tasks],
            mips_gpt4_union_le_tasks⟩,
          ⟨aifeynman_complete, eureqa_gap, eureqa_bonus_gap⟩,
          ⟨engels_task_grids.1, engels_task_grids.2, engels_llama3_month_rate_eq⟩,
          ?_, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [aifeynman_solved])
      (by simp [aifeynman_solved])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [engels_month_tasks])
      (by simp [engels_month_tasks])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [engels_weekday_tasks])
      (by simp [engels_weekday_tasks])

/-- Audited extractable share on the vericoding manual sample:
    `1 - (weak_spec_share + poor_translation_share) = 1 - (13/100 + 11/100) = 76/100`. -/
def vericoding_w4_audited_extractable_share : ℚ :=
  1 - (vericoding_weak_spec_share + vericoding_poor_translation_share)

/-- Genuine extractable rate across all `680` kernel-accepted PhysProof theorems:
    `physproof_genuine.value / physproofKernelAccepted = 557 / 680`. -/
def vericoding_w4_kernel_extractable_rate : ℚ :=
  physproof_genuine.value / physproofKernelAccepted

/-- **Cross-corpus specification-defect complementarity, sorry taxonomy, and falsifier match derived bounds.**
    Connects the exact kernel-accepted extractable rate `557 / 680` and its complementarity
    `557 / 680 + 123 / 680 = 1` with `physproofSpecFailures / physproofKernelAccepted`,
    the vericoding manual-audit defect sum `9/100 + 15/100 = 24/100` and complementary
    extractable share `76 / 100`, `extractable_fraction_falsifier`,
    axiom-discharge dominance (`123 < 2 * 79`), minor-bucket smallness (`3 + 13 + 7 < 21 + 79`),
    the sorry-token decomposition (`7 + 26 = 33` and `7 < 26`), and the exact-point
    interval consistency of `physproof_genuine`, `physproof_done_headline`, and
    `physproof_axiom_discharged`. -/
theorem vericoding_w4_cross_corpus_defect_and_sorry_taxonomy_matches_derived :
    vericoding_w4_kernel_extractable_rate = 557 / 680 ∧
    vericoding_w4_kernel_extractable_rate +
      physproofSpecFailures / physproofKernelAccepted = 1 ∧
    vericoding_weak_spec_share + vericoding_poor_translation_share = 24 / 100 ∧
    vericoding_w4_audited_extractable_share = 76 / 100 ∧
    (physproof_genuine.value < physproof_done_headline.value ∧
     (15 : ℚ) / 100 < physproofSpecFailures / physproofKernelAccepted ∧
     (15 : ℚ) / 100 < vericoding_weak_spec_share + vericoding_poor_translation_share) ∧
    (physproofSpecFailures < 2 * physproof_axiom_discharged.value ∧
     physproof_vacuous.value + physproof_warrant_empty.value +
       physproof_inhabitation_only.value <
       physproof_specified.value + physproof_axiom_discharged.value) ∧
    (physproof_open_sorrys.value + physproof_permanent_sorrys.value = 33 ∧
     physproof_open_sorrys.value < physproof_permanent_sorrys.value) ∧
    physproof_genuine.consistentWith (Set.Icc (557 : ℝ) 557) ∧
    physproof_done_headline.consistentWith (Set.Icc (657 : ℝ) 657) ∧
    physproof_axiom_discharged.consistentWith (Set.Icc (79 : ℝ) 79) := by
  refine ⟨by norm_num [vericoding_w4_kernel_extractable_rate, physproof_genuine,
                physproofKernelAccepted],
          by norm_num [vericoding_w4_kernel_extractable_rate, physproof_genuine,
                physproofSpecFailures, physproofKernelAccepted],
          vericoding_success_spec_defect_rate,
          by norm_num [vericoding_w4_audited_extractable_share,
                vericoding_weak_spec_share, vericoding_poor_translation_share],
          extractable_fraction_falsifier,
          ⟨physproof_axiom_discharge_dominates,
           physproof_minor_buckets_small⟩,
          ⟨physproof_sorry_tokens, physproof_permanent_exceed_open⟩,
          ?_, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [physproof_genuine])
      (by simp [physproof_genuine])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [physproof_done_headline])
      (by simp [physproof_done_headline])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [physproof_axiom_discharged])
      (by simp [physproof_axiom_discharged])

/-- **Language-size vs union-rate inversion, DafnyBench climb, and Yao search gain match derived bounds.**
    Connects the benchmark size ordering (`Verus < Dafny < Lean`, with Lean holding `> 1/2` of all
    `12504` tasks and Dafny exceeding `dafnybench_program_count = 782`) to the
    inverted union-success ordering (`Lean 268/1000 < Verus 443/1000 < Dafny 822/1000`, with Lean
    below one-third of Dafny), the DafnyBench `68% → 96%` rate climb, the Yao tree-search
    `3×–4×` gain over single-shot GPT-5.4 (`3 * 0.246 < 0.950 < 4 * 0.246` and `0.322 < 0.950`),
    the Engels weekday ranking reversal (`Mistral 125 < Llama3 143` on months while
    `Llama3 29 < Mistral 31` on weekdays) and GPT-2 chance bounds,
    and the exact-point interval consistency of `dafnybench_program_count`,
    `vericoding_spec_count_dafny`, `vericoding_spec_count_verus`, and `vericoding_spec_count_lean`. -/
theorem vericoding_w4_language_obligation_inversion_and_search_gain_matches_derived :
    (vericoding_spec_count_total.value < 2 * vericoding_spec_count_lean.value ∧
     vericoding_spec_count_verus.value < vericoding_spec_count_dafny.value ∧
     vericoding_spec_count_dafny.value < vericoding_spec_count_lean.value ∧
     dafnybench_program_count.value < vericoding_spec_count_dafny.value) ∧
    (vericoding_union_rate_lean < vericoding_union_rate_verus ∧
     vericoding_union_rate_verus < vericoding_union_rate_dafny ∧
     3 * vericoding_union_rate_lean < vericoding_union_rate_dafny) ∧
    (dafnybench_claude3opus_rate < dafnybench_union_rate_2025 ∧
     (3 * yao_gpt54_single_call_rate < yao_gpt54_k50_rate ∧
      yao_gpt54_k50_rate < 4 * yao_gpt54_single_call_rate) ∧
     yao_six_model_union_rate < yao_gpt54_k50_rate ∧
     yao_subset_bignum.value < yao_subset_verified_cogen.value ∧
     yao_subset_verified_cogen.value < yao_subset_verina.value) ∧
    (mistral_month_correct.value < llama3_month_correct.value ∧
     llama3_weekday_correct.value < mistral_weekday_correct.value ∧
     (gpt2_month_correct.value * 12 ≤ engels_month_tasks.value ∧
      engels_weekday_tasks.value ≤ gpt2_weekday_correct.value * 7)) ∧
    dafnybench_program_count.consistentWith (Set.Icc (782 : ℝ) 782) ∧
    vericoding_spec_count_dafny.consistentWith (Set.Icc (3029 : ℝ) 3029) ∧
    vericoding_spec_count_verus.consistentWith (Set.Icc (2334 : ℝ) 2334) ∧
    vericoding_spec_count_lean.consistentWith (Set.Icc (7141 : ℝ) 7141) := by
  refine ⟨⟨vericoding_lean_majority,
           vericoding_language_order.1,
           vericoding_language_order.2,
           vericoding_dafny_exceeds_dafnybench⟩,
          ⟨vericoding_union_rates_ordered.1,
           vericoding_union_rates_ordered.2,
           lean_union_below_dafny_third⟩,
          ⟨dafnybench_rate_climb,
           yao_search_multiplier,
           yao_union_below_search,
           yao_subset_order.1,
           yao_subset_order.2⟩,
          ⟨engels_weekday_ranking_reverses.1,
           engels_weekday_ranking_reverses.2,
           engels_gpt2_at_chance⟩,
          ?_, ?_, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [dafnybench_program_count])
      (by simp [dafnybench_program_count])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [vericoding_spec_count_dafny])
      (by simp [vericoding_spec_count_dafny])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [vericoding_spec_count_verus])
      (by simp [vericoding_spec_count_verus])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [vericoding_spec_count_lean])
      (by simp [vericoding_spec_count_lean])

/-- Exact intersection of MIPS and GPT-4 solved task sets on the 62-task MIPS benchmark:
    `mips_tasks_solved - mips_only_tasks = 32 - 13 = 19`. -/
def vericoding_w12_mips_gpt4_overlap : ℚ :=
  mips_tasks_solved.value - mips_only_tasks.value

/-- Tasks solved by GPT-4 exclusively (not solved by MIPS):
    `gpt4_tasks_solved - overlap = 30 - 19 = 11`. -/
def vericoding_w12_gpt4_only_tasks : ℚ :=
  gpt4_tasks_solved.value - vericoding_w12_mips_gpt4_overlap

/-- Uncertified defect findings in Ammanamanchi, Bhat & Biderman (2026):
    `faults_findings_total - faults_findings_certified = 4833 - 398 = 4435`. -/
def vericoding_w12_faults_uncertified : ℚ :=
  faults_findings_total.value - faults_findings_certified.value

/-- **Derived MIPS/GPT-4 three-way Venn partition and AI Feynman vs Eureqa bonus recovery rates.**
    Connects the three-way disjoint Venn partition of `vericoding_w5_mips_gpt4_union = 43` into
    `mips_only_tasks = 13`, `vericoding_w12_mips_gpt4_overlap = 19`, and
    `vericoding_w12_gpt4_only_tasks = 11` (`13 + 19 + 11 = 43`, leaving `62 - 43 = 19` unsolved),
    the MIPS majority (`mips_solved_over_half`), advantage (`mips_beats_gpt4`), and overlap
    bound (`mips_overlap_fits_gpt4`), the AI Feynman vs Eureqa bonus-set recovery rates
    (`18/20 = 9/10` vs `3/20`, difference `3/4`, with `bonus_not_complete`), and the exact-point
    interval consistency of `mips_task_count`, `mips_tasks_solved`, `gpt4_tasks_solved`,
    `mips_only_tasks`, `feynman_equation_count`, `eureqa_solved`, `bonus_count`,
    `aifeynman_bonus_solved`, and `eureqa_bonus_solved`. -/
theorem vericoding_w12_mips_overlap_and_feynman_bonus_rates_matches_derived :
    (vericoding_w12_mips_gpt4_overlap = 19 ∧
     vericoding_w12_gpt4_only_tasks = 11 ∧
     mips_only_tasks.value + vericoding_w12_mips_gpt4_overlap +
       vericoding_w12_gpt4_only_tasks = vericoding_w5_mips_gpt4_union ∧
     mips_task_count.value - vericoding_w5_mips_gpt4_union = 19 ∧
     mips_task_count.value < 2 * mips_tasks_solved.value ∧
     gpt4_tasks_solved.value < mips_tasks_solved.value ∧
     mips_tasks_solved.value - mips_only_tasks.value ≤ gpt4_tasks_solved.value) ∧
    (aifeynman_bonus_solved.value / bonus_count.value = 9 / 10 ∧
     eureqa_bonus_solved.value / bonus_count.value = 3 / 20 ∧
     aifeynman_bonus_solved.value / bonus_count.value -
       eureqa_bonus_solved.value / bonus_count.value = 3 / 4 ∧
     aifeynman_bonus_solved.value < bonus_count.value) ∧
    mips_task_count.consistentWith (Set.Icc (62 : ℝ) 62) ∧
    mips_tasks_solved.consistentWith (Set.Icc (32 : ℝ) 32) ∧
    gpt4_tasks_solved.consistentWith (Set.Icc (30 : ℝ) 30) ∧
    mips_only_tasks.consistentWith (Set.Icc (13 : ℝ) 13) ∧
    feynman_equation_count.consistentWith (Set.Icc (100 : ℝ) 100) ∧
    eureqa_solved.consistentWith (Set.Icc (71 : ℝ) 71) ∧
    bonus_count.consistentWith (Set.Icc (20 : ℝ) 20) ∧
    aifeynman_bonus_solved.consistentWith (Set.Icc (18 : ℝ) 18) ∧
    eureqa_bonus_solved.consistentWith (Set.Icc (3 : ℝ) 3) := by
  refine ⟨⟨by norm_num [vericoding_w12_mips_gpt4_overlap, mips_tasks_solved, mips_only_tasks],
           by norm_num [vericoding_w12_gpt4_only_tasks, vericoding_w12_mips_gpt4_overlap,
                 gpt4_tasks_solved, mips_tasks_solved, mips_only_tasks],
           by norm_num [vericoding_w12_mips_gpt4_overlap, vericoding_w12_gpt4_only_tasks,
                 vericoding_w5_mips_gpt4_union, mips_tasks_solved, gpt4_tasks_solved,
                 mips_only_tasks],
           by norm_num [vericoding_w5_mips_gpt4_union, mips_task_count, mips_tasks_solved,
                 gpt4_tasks_solved, mips_only_tasks],
           mips_solved_over_half,
           mips_beats_gpt4,
           mips_overlap_fits_gpt4⟩,
          ⟨by norm_num [aifeynman_bonus_solved, bonus_count],
           by norm_num [eureqa_bonus_solved, bonus_count],
           by norm_num [aifeynman_bonus_solved, eureqa_bonus_solved, bonus_count],
           bonus_not_complete⟩,
          ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [mips_task_count]) (by simp [mips_task_count])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [mips_tasks_solved]) (by simp [mips_tasks_solved])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [gpt4_tasks_solved]) (by simp [gpt4_tasks_solved])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [mips_only_tasks]) (by simp [mips_only_tasks])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [feynman_equation_count]) (by simp [feynman_equation_count])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [eureqa_solved]) (by simp [eureqa_solved])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [bonus_count]) (by simp [bonus_count])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [aifeynman_bonus_solved]) (by simp [aifeynman_bonus_solved])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [eureqa_bonus_solved]) (by simp [eureqa_bonus_solved])

/-- **Derived Engels month-to-weekday accuracy drop and Ammanamanchi uncertified defect complement.**
    Connects the Engels et al. Table 1 bounds (`engels_counts_within_tasks`,
    `engels_months_near_perfect`, `engels_weekdays_below_two_thirds`) and exact month-to-weekday
    accuracy drops for Llama-3 (`143/144 - 29/49 = 2831/7056 > 2/5`) and Mistral
    (`125/144 - 31/49 = 1661/7056 > 1/5`), the Ammanamanchi et al. uncertified finding count
    `vericoding_w12_faults_uncertified = 4435`, complementary rate identity
    `4435/4833 + 398/4833 = 1`, and `[91%, 92%]` bracket, and the exact-point interval
    consistency of `faults_findings_total`, `faults_findings_certified`, `yao_subset_bignum`,
    `yao_subset_verified_cogen`, `yao_subset_verina`, `physproof_specified`, `physproof_vacuous`,
    `physproof_warrant_empty`, `physproof_inhabitation_only`, `physproof_permanent_sorrys`, and
    `physproof_open_sorrys`. -/
theorem vericoding_w12_engels_task_drop_and_faults_uncertified_matches_derived :
    ((140 : ℚ) ≤ llama3_month_correct.value ∧
     llama3_weekday_correct.value * 3 < engels_weekday_tasks.value * 2 ∧
     llama3_month_correct.value / engels_month_tasks.value -
       llama3_weekday_correct.value / engels_weekday_tasks.value = 2831 / 7056 ∧
     mistral_month_correct.value / engels_month_tasks.value -
       mistral_weekday_correct.value / engels_weekday_tasks.value = 1661 / 7056) ∧
    (vericoding_w12_faults_uncertified = 4435 ∧
     vericoding_w12_faults_uncertified / faults_findings_total.value +
       vericoding_w5_certified_defect_rate = 1 ∧
     (91 : ℚ) / 100 < vericoding_w12_faults_uncertified / faults_findings_total.value ∧
     vericoding_w12_faults_uncertified / faults_findings_total.value < 92 / 100) ∧
    faults_findings_total.consistentWith (Set.Icc (4833 : ℝ) 4833) ∧
    faults_findings_certified.consistentWith (Set.Icc (398 : ℝ) 398) ∧
    yao_subset_bignum.consistentWith (Set.Icc (62 : ℝ) 62) ∧
    yao_subset_verified_cogen.consistentWith (Set.Icc (172 : ℝ) 172) ∧
    yao_subset_verina.consistentWith (Set.Icc (189 : ℝ) 189) ∧
    physproof_specified.consistentWith (Set.Icc (21 : ℝ) 21) ∧
    physproof_vacuous.consistentWith (Set.Icc (3 : ℝ) 3) ∧
    physproof_warrant_empty.consistentWith (Set.Icc (13 : ℝ) 13) ∧
    physproof_inhabitation_only.consistentWith (Set.Icc (7 : ℝ) 7) ∧
    physproof_permanent_sorrys.consistentWith (Set.Icc (26 : ℝ) 26) ∧
    physproof_open_sorrys.consistentWith (Set.Icc (7 : ℝ) 7) := by
  refine ⟨⟨engels_months_near_perfect,
           engels_weekdays_below_two_thirds,
           by norm_num [llama3_month_correct, engels_month_tasks,
                 llama3_weekday_correct, engels_weekday_tasks],
           by norm_num [mistral_month_correct, engels_month_tasks,
                 mistral_weekday_correct, engels_weekday_tasks]⟩,
          ⟨by norm_num [vericoding_w12_faults_uncertified,
                 faults_findings_total, faults_findings_certified],
           by norm_num [vericoding_w12_faults_uncertified, vericoding_w5_certified_defect_rate,
                 faults_findings_total, faults_findings_certified],
           by norm_num [vericoding_w12_faults_uncertified,
                 faults_findings_total, faults_findings_certified],
           by norm_num [vericoding_w12_faults_uncertified,
                 faults_findings_total, faults_findings_certified]⟩,
          ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [faults_findings_total]) (by simp [faults_findings_total])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [faults_findings_certified]) (by simp [faults_findings_certified])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [yao_subset_bignum]) (by simp [yao_subset_bignum])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [yao_subset_verified_cogen]) (by simp [yao_subset_verified_cogen])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [yao_subset_verina]) (by simp [yao_subset_verina])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [physproof_specified]) (by simp [physproof_specified])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [physproof_vacuous]) (by simp [physproof_vacuous])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [physproof_warrant_empty]) (by simp [physproof_warrant_empty])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [physproof_inhabitation_only]) (by simp [physproof_inhabitation_only])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [physproof_permanent_sorrys]) (by simp [physproof_permanent_sorrys])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [physproof_open_sorrys]) (by simp [physproof_open_sorrys])

/-- Corpus-size-weighted model-union solve rate across all `12,504` vericoding specifications
    (`(3029 · 0.822 + 2334 · 0.443 + 7141 · 0.268) / 12504 = 1359397 / 3126000 ≈ 43.49%`). -/
def vericoding_w19_weighted_union_rate : ℚ :=
  (vericoding_spec_count_dafny.value * vericoding_union_rate_dafny +
   vericoding_spec_count_verus.value * vericoding_union_rate_verus +
   vericoding_spec_count_lean.value * vericoding_union_rate_lean) /
    vericoding_spec_count_total.value

/-- Combined main-plus-bonus equation count in the Feynman Symbolic Regression Database
    (`100 + 20 = 120`). -/
def vericoding_w19_feynman_total_equations : ℚ :=
  feynman_equation_count.value + bonus_count.value

/-- **Derived vericoding 3-language relative share partition, corpus-weighted model-union rate
    (`43.49%`), and Yao 3-slice relative share partition.**
    Proves that the Dafny (`3029/12504 ∈ [24%, 25%]`), Verus (`2334/12504 ∈ [18%, 19%]`), and
    Lean (`7141/12504 ∈ [57%, 58%]`) corpus shares sum to `1`, that the corpus-weighted union
    solve rate `vericoding_w19_weighted_union_rate` equals `1359397 / 3126000 ∈ [43%, 44%]`
    (pulled below `50%` by Lean's majority corpus weight), that the Yao subset slice shares
    `62/423 + 172/423 + 189/423 = 1` with `verina` share `21/47 ∈ [44%, 45%]`, and conjoins
    interval consistency of `vericoding_spec_count_total`, `vericoding_spec_count_dafny`,
    `vericoding_spec_count_verus`, `vericoding_spec_count_lean`, and `yao_lean_subset_count`. -/
theorem vericoding_w19_language_share_partition_and_weighted_union_rate_matches_derived :
    (vericoding_spec_count_dafny.value / vericoding_spec_count_total.value +
       vericoding_spec_count_verus.value / vericoding_spec_count_total.value +
       vericoding_spec_count_lean.value / vericoding_spec_count_total.value = 1 ∧
     vericoding_spec_count_lean.value / vericoding_spec_count_total.value ∈
       Set.Icc (57 / 100 : ℚ) (58 / 100) ∧
     vericoding_spec_count_dafny.value / vericoding_spec_count_total.value ∈
       Set.Icc (24 / 100 : ℚ) (25 / 100) ∧
     vericoding_spec_count_verus.value / vericoding_spec_count_total.value ∈
       Set.Icc (18 / 100 : ℚ) (19 / 100)) ∧
    (vericoding_w19_weighted_union_rate = 1359397 / 3126000 ∧
     vericoding_w19_weighted_union_rate ∈ Set.Icc (43 / 100 : ℚ) (44 / 100)) ∧
    (yao_subset_bignum.value / yao_lean_subset_count.value +
       yao_subset_verified_cogen.value / yao_lean_subset_count.value +
       yao_subset_verina.value / yao_lean_subset_count.value = 1 ∧
     yao_subset_verina.value / yao_lean_subset_count.value = 21 / 47 ∧
     yao_subset_verina.value / yao_lean_subset_count.value ∈
       Set.Icc (44 / 100 : ℚ) (45 / 100)) ∧
    vericoding_spec_count_total.consistentWith (Set.Icc (12504 : ℝ) 12504) ∧
    vericoding_spec_count_dafny.consistentWith (Set.Icc (3029 : ℝ) 3029) ∧
    vericoding_spec_count_verus.consistentWith (Set.Icc (2334 : ℝ) 2334) ∧
    vericoding_spec_count_lean.consistentWith (Set.Icc (7141 : ℝ) 7141) ∧
    yao_lean_subset_count.consistentWith (Set.Icc (423 : ℝ) 423) := by
  refine ⟨⟨by norm_num [vericoding_spec_count_dafny, vericoding_spec_count_verus,
                 vericoding_spec_count_lean, vericoding_spec_count_total],
           by simp only [vericoding_spec_count_lean, vericoding_spec_count_total, Set.mem_Icc]
              constructor <;> norm_num,
           by simp only [vericoding_spec_count_dafny, vericoding_spec_count_total, Set.mem_Icc]
              constructor <;> norm_num,
           by simp only [vericoding_spec_count_verus, vericoding_spec_count_total, Set.mem_Icc]
              constructor <;> norm_num⟩,
          ⟨by norm_num [vericoding_w19_weighted_union_rate,
                 vericoding_spec_count_dafny, vericoding_spec_count_verus,
                 vericoding_spec_count_lean, vericoding_spec_count_total,
                 vericoding_union_rate_dafny, vericoding_union_rate_verus,
                 vericoding_union_rate_lean],
           by simp only [vericoding_w19_weighted_union_rate,
                 vericoding_spec_count_dafny, vericoding_spec_count_verus,
                 vericoding_spec_count_lean, vericoding_spec_count_total,
                 vericoding_union_rate_dafny, vericoding_union_rate_verus,
                 vericoding_union_rate_lean, Set.mem_Icc]
              constructor <;> norm_num⟩,
          ⟨by norm_num [yao_subset_bignum, yao_subset_verified_cogen,
                 yao_subset_verina, yao_lean_subset_count],
           by norm_num [yao_subset_verina, yao_lean_subset_count],
           by simp only [yao_subset_verina, yao_lean_subset_count, Set.mem_Icc]
              constructor <;> norm_num⟩,
          ?_, ?_, ?_, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [vericoding_spec_count_total]) (by simp [vericoding_spec_count_total])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [vericoding_spec_count_dafny]) (by simp [vericoding_spec_count_dafny])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [vericoding_spec_count_verus]) (by simp [vericoding_spec_count_verus])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [vericoding_spec_count_lean]) (by simp [vericoding_spec_count_lean])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [yao_lean_subset_count]) (by simp [yao_lean_subset_count])

/-- **Derived combined 120-equation Feynman symbolic-regression recovery rates (`59/60` vs `37/60`)
    and PhysProof 5-bucket spec-failure mode shares.**
    Proves that across the combined `120`-equation Feynman benchmark (`100` main + `20` bonus),
    AI Feynman recovers `118 / 120 = 59 / 60 ∈ [98%, 99%]` while Eureqa recovers
    `74 / 120 = 37 / 60 ∈ [61%, 62%]` (advantage `11 / 30`), proves that the five PhysProof
    spec-failure bucket shares sum to `1` with axiom-discharge share `79 / 123 ∈ [64%, 65%]`,
    specified share `21 / 123 = 7 / 41 ∈ [17%, 18%]`, and excluded minor-bucket share
    `23 / 123 ∈ [18%, 19%]`, and conjoins `TestablePrediction.isConsistent (alpha := SpecFailureExperiment)`
    with interval consistency of `feynman_equation_count`, `aifeynman_solved`, `eureqa_solved`,
    `bonus_count`, `aifeynman_bonus_solved`, `eureqa_bonus_solved`, and `physproof_spec_failures_count`. -/
theorem vericoding_w19_feynman_combined_recovery_and_failure_mode_shares_matches_derived :
    (vericoding_w19_feynman_total_equations = 120 ∧
     (aifeynman_solved.value + aifeynman_bonus_solved.value) /
       vericoding_w19_feynman_total_equations = 59 / 60 ∧
     (aifeynman_solved.value + aifeynman_bonus_solved.value) /
       vericoding_w19_feynman_total_equations ∈ Set.Icc (98 / 100 : ℚ) (99 / 100) ∧
     (eureqa_solved.value + eureqa_bonus_solved.value) /
       vericoding_w19_feynman_total_equations = 37 / 60 ∧
     (eureqa_solved.value + eureqa_bonus_solved.value) /
       vericoding_w19_feynman_total_equations ∈ Set.Icc (61 / 100 : ℚ) (62 / 100) ∧
     (aifeynman_solved.value + aifeynman_bonus_solved.value) /
       vericoding_w19_feynman_total_equations -
       (eureqa_solved.value + eureqa_bonus_solved.value) /
         vericoding_w19_feynman_total_equations = 11 / 30) ∧
    (physproof_specified.value / physproofSpecFailures +
       physproof_axiom_discharged.value / physproofSpecFailures +
       physproof_vacuous.value / physproofSpecFailures +
       physproof_warrant_empty.value / physproofSpecFailures +
       physproof_inhabitation_only.value / physproofSpecFailures = 1 ∧
     physproof_axiom_discharged.value / physproofSpecFailures ∈
       Set.Icc (64 / 100 : ℚ) (65 / 100) ∧
     physproof_specified.value / physproofSpecFailures = 7 / 41 ∧
     physproof_specified.value / physproofSpecFailures ∈
       Set.Icc (17 / 100 : ℚ) (18 / 100) ∧
     (physproof_vacuous.value + physproof_warrant_empty.value +
       physproof_inhabitation_only.value) / physproofSpecFailures ∈
       Set.Icc (18 / 100 : ℚ) (19 / 100)) ∧
    TestablePrediction.isConsistent (alpha := SpecFailureExperiment) ∧
    feynman_equation_count.consistentWith (Set.Icc (100 : ℝ) 100) ∧
    aifeynman_solved.consistentWith (Set.Icc (100 : ℝ) 100) ∧
    eureqa_solved.consistentWith (Set.Icc (71 : ℝ) 71) ∧
    bonus_count.consistentWith (Set.Icc (20 : ℝ) 20) ∧
    aifeynman_bonus_solved.consistentWith (Set.Icc (18 : ℝ) 18) ∧
    eureqa_bonus_solved.consistentWith (Set.Icc (3 : ℝ) 3) ∧
    physproof_spec_failures_count.consistentWith (Set.Icc (123 : ℝ) 123) := by
  refine ⟨⟨by norm_num [vericoding_w19_feynman_total_equations,
                 feynman_equation_count, bonus_count],
           by norm_num [vericoding_w19_feynman_total_equations,
                 aifeynman_solved, aifeynman_bonus_solved,
                 feynman_equation_count, bonus_count],
           by simp only [vericoding_w19_feynman_total_equations,
                 aifeynman_solved, aifeynman_bonus_solved,
                 feynman_equation_count, bonus_count, Set.mem_Icc]
              constructor <;> norm_num,
           by norm_num [vericoding_w19_feynman_total_equations,
                 eureqa_solved, eureqa_bonus_solved,
                 feynman_equation_count, bonus_count],
           by simp only [vericoding_w19_feynman_total_equations,
                 eureqa_solved, eureqa_bonus_solved,
                 feynman_equation_count, bonus_count, Set.mem_Icc]
              constructor <;> norm_num,
           by norm_num [vericoding_w19_feynman_total_equations,
                 aifeynman_solved, aifeynman_bonus_solved,
                 eureqa_solved, eureqa_bonus_solved,
                 feynman_equation_count, bonus_count]⟩,
          ⟨by norm_num [physproof_specified, physproof_axiom_discharged,
                 physproof_vacuous, physproof_warrant_empty,
                 physproof_inhabitation_only, physproofSpecFailures],
           by simp only [physproof_axiom_discharged, physproofSpecFailures, Set.mem_Icc]
              constructor <;> norm_num,
           by norm_num [physproof_specified, physproofSpecFailures],
           by simp only [physproof_specified, physproofSpecFailures, Set.mem_Icc]
              constructor <;> norm_num,
           by simp only [physproof_vacuous, physproof_warrant_empty,
                 physproof_inhabitation_only, physproofSpecFailures, Set.mem_Icc]
              constructor <;> norm_num⟩,
          spec_failure_consistent, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [feynman_equation_count]) (by simp [feynman_equation_count])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [aifeynman_solved]) (by simp [aifeynman_solved])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [eureqa_solved]) (by simp [eureqa_solved])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [bonus_count]) (by simp [bonus_count])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [aifeynman_bonus_solved]) (by simp [aifeynman_bonus_solved])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [eureqa_bonus_solved]) (by simp [eureqa_bonus_solved])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [physproof_spec_failures_count]) (by simp [physproof_spec_failures_count])

/-- Jaccard similarity index `|A ∩ B| / |A ∪ B|` between two solved-task sets. -/
def vericoding_w23_jaccardSimilarity (inter union_count : ℚ) : ℚ :=
  inter / union_count

/-- Pooled micro-averaged accuracy `(month_ok + weekday_ok) / (144 + 49)` across all `193`
    circular-feature tasks in Engels et al. Table 1. -/
def vericoding_w23_engels_combined_accuracy (month_ok weekday_ok : ℚ) : ℚ :=
  (month_ok + weekday_ok) / (engels_month_tasks.value + engels_weekday_tasks.value)

/-- **Derived MIPS vs GPT-4 Jaccard similarity `19 / 43`, symmetric-difference complement `24 / 43`,
    and conditional rescue rates (`13 / 32` and `11 / 30`).**
    Proves the general Jaccard + symmetric-difference partition identity
    `inter / (a_only + inter + b_only) + (a_only + b_only) / (a_only + inter + b_only) = 1`,
    evaluates the MIPS/GPT-4 Jaccard similarity `19 / 43 ∈ [0.441, 0.442]` and symmetric-difference
    share `24 / 43 ∈ [0.558, 0.559]`, proves that MIPS rescues `13 / 32 ∈ [0.406, 0.407]` of GPT-4's
    unsolved tasks while GPT-4 rescues `11 / 30 ∈ [0.366, 0.367]` of MIPS's unsolved tasks, and
    conjoins interval consistency of `mips_task_count`, `mips_tasks_solved`, `gpt4_tasks_solved`,
    and `mips_only_tasks`. -/
theorem vericoding_w23_mips_gpt4_jaccard_similarity_and_conditional_rescue_matches_derived :
    (∀ a_only b_only inter : ℚ, a_only + inter + b_only ≠ 0 →
      vericoding_w23_jaccardSimilarity inter (a_only + inter + b_only) +
        (a_only + b_only) / (a_only + inter + b_only) = 1) ∧
    (vericoding_w23_jaccardSimilarity
       vericoding_w12_mips_gpt4_overlap vericoding_w5_mips_gpt4_union = 19 / 43 ∧
     vericoding_w23_jaccardSimilarity
       vericoding_w12_mips_gpt4_overlap vericoding_w5_mips_gpt4_union ∈
       Set.Icc (441 / 1000 : ℚ) (442 / 1000) ∧
     (mips_only_tasks.value + vericoding_w12_gpt4_only_tasks) /
       vericoding_w5_mips_gpt4_union = 24 / 43 ∧
     (mips_only_tasks.value + vericoding_w12_gpt4_only_tasks) /
       vericoding_w5_mips_gpt4_union ∈ Set.Icc (558 / 1000 : ℚ) (559 / 1000)) ∧
    (mips_only_tasks.value / (mips_task_count.value - gpt4_tasks_solved.value) = 13 / 32 ∧
     mips_only_tasks.value / (mips_task_count.value - gpt4_tasks_solved.value) ∈
       Set.Icc (406 / 1000 : ℚ) (407 / 1000) ∧
     vericoding_w12_gpt4_only_tasks / (mips_task_count.value - mips_tasks_solved.value) =
       11 / 30 ∧
     vericoding_w12_gpt4_only_tasks / (mips_task_count.value - mips_tasks_solved.value) ∈
       Set.Icc (366 / 1000 : ℚ) (367 / 1000)) ∧
    mips_task_count.consistentWith (Set.Icc (62 : ℝ) 62) ∧
    mips_tasks_solved.consistentWith (Set.Icc (32 : ℝ) 32) ∧
    gpt4_tasks_solved.consistentWith (Set.Icc (30 : ℝ) 30) ∧
    mips_only_tasks.consistentWith (Set.Icc (13 : ℝ) 13) := by
  refine ⟨?_,
          ⟨by norm_num [vericoding_w23_jaccardSimilarity, vericoding_w12_mips_gpt4_overlap,
                 vericoding_w5_mips_gpt4_union, mips_tasks_solved, gpt4_tasks_solved,
                 mips_only_tasks],
           by simp only [vericoding_w23_jaccardSimilarity, vericoding_w12_mips_gpt4_overlap,
                 vericoding_w5_mips_gpt4_union, mips_tasks_solved, gpt4_tasks_solved,
                 mips_only_tasks, Set.mem_Icc]
              constructor <;> norm_num,
           by norm_num [vericoding_w12_gpt4_only_tasks, vericoding_w12_mips_gpt4_overlap,
                 vericoding_w5_mips_gpt4_union, mips_tasks_solved, gpt4_tasks_solved,
                 mips_only_tasks],
           by simp only [vericoding_w12_gpt4_only_tasks, vericoding_w12_mips_gpt4_overlap,
                 vericoding_w5_mips_gpt4_union, mips_tasks_solved, gpt4_tasks_solved,
                 mips_only_tasks, Set.mem_Icc]
              constructor <;> norm_num⟩,
          ⟨by norm_num [mips_only_tasks, mips_task_count, gpt4_tasks_solved],
           by simp only [mips_only_tasks, mips_task_count, gpt4_tasks_solved, Set.mem_Icc]
              constructor <;> norm_num,
           by norm_num [vericoding_w12_gpt4_only_tasks, vericoding_w12_mips_gpt4_overlap,
                 gpt4_tasks_solved, mips_tasks_solved, mips_only_tasks, mips_task_count],
           by simp only [vericoding_w12_gpt4_only_tasks, vericoding_w12_mips_gpt4_overlap,
                 gpt4_tasks_solved, mips_tasks_solved, mips_only_tasks, mips_task_count,
                 Set.mem_Icc]
              constructor <;> norm_num⟩,
          ?_, ?_, ?_, ?_⟩
  · intro a_only b_only inter hne
    unfold vericoding_w23_jaccardSimilarity
    field_simp
    ring
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [mips_task_count]) (by simp [mips_task_count])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [mips_tasks_solved]) (by simp [mips_tasks_solved])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [gpt4_tasks_solved]) (by simp [gpt4_tasks_solved])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [mips_only_tasks]) (by simp [mips_only_tasks])

/-- **Derived Engels 193-task pooled accuracies (`172/193`, `156/193`, `18/193`) and
    PhysProof kernel-accepted genuine-vs-failure complement (`557/680 + 123/680 = 1`).**
    Proves that across the combined `144 + 49 = 193` circular-feature tasks in Engels et al. Table 1,
    the pooled accuracies are `172 / 193 ∈ [0.891, 0.892]` (Llama 3), `156 / 193 ∈ [0.808, 0.809]`
    (Mistral), and `18 / 193 ∈ [0.093, 0.094]` (GPT-2), proves that across all `680` kernel-accepted
    PhysProof closures the genuine share `557 / 680 ∈ [0.819, 0.820]` and spec-failure rate `123 / 680`
    sum to `1`, and conjoins `TestablePrediction.isConsistent (alpha := SpecFailureExperiment)` with
    interval consistency of the Engels and PhysProof measurements. -/
theorem vericoding_w23_engels_pooled_accuracy_and_kernel_accepted_genuine_share_matches_derived :
    (engels_month_tasks.value + engels_weekday_tasks.value = 193 ∧
     vericoding_w23_engels_combined_accuracy
       llama3_month_correct.value llama3_weekday_correct.value = 172 / 193 ∧
     vericoding_w23_engels_combined_accuracy
       llama3_month_correct.value llama3_weekday_correct.value ∈
       Set.Icc (891 / 1000 : ℚ) (892 / 1000) ∧
     vericoding_w23_engels_combined_accuracy
       mistral_month_correct.value mistral_weekday_correct.value = 156 / 193 ∧
     vericoding_w23_engels_combined_accuracy
       mistral_month_correct.value mistral_weekday_correct.value ∈
       Set.Icc (808 / 1000 : ℚ) (809 / 1000) ∧
     vericoding_w23_engels_combined_accuracy
       gpt2_month_correct.value gpt2_weekday_correct.value = 18 / 193 ∧
     vericoding_w23_engels_combined_accuracy
       gpt2_month_correct.value gpt2_weekday_correct.value ∈
       Set.Icc (93 / 1000 : ℚ) (94 / 1000)) ∧
    (physproof_genuine.value + physproofSpecFailures = physproofKernelAccepted ∧
     physproof_genuine.value / physproofKernelAccepted = 557 / 680 ∧
     physproof_genuine.value / physproofKernelAccepted ∈
       Set.Icc (819 / 1000 : ℚ) (820 / 1000) ∧
     physproof_genuine.value / physproofKernelAccepted +
       physproofSpecFailures / physproofKernelAccepted = 1) ∧
    TestablePrediction.isConsistent (alpha := SpecFailureExperiment) ∧
    engels_month_tasks.consistentWith (Set.Icc (144 : ℝ) 144) ∧
    engels_weekday_tasks.consistentWith (Set.Icc (49 : ℝ) 49) ∧
    llama3_month_correct.consistentWith (Set.Icc (143 : ℝ) 143) ∧
    llama3_weekday_correct.consistentWith (Set.Icc (29 : ℝ) 29) ∧
    mistral_month_correct.consistentWith (Set.Icc (125 : ℝ) 125) ∧
    mistral_weekday_correct.consistentWith (Set.Icc (31 : ℝ) 31) ∧
    gpt2_month_correct.consistentWith (Set.Icc (10 : ℝ) 10) ∧
    gpt2_weekday_correct.consistentWith (Set.Icc (8 : ℝ) 8) ∧
    physproof_genuine.consistentWith (Set.Icc (557 : ℝ) 557) ∧
    physproof_done_headline.consistentWith (Set.Icc (657 : ℝ) 657) := by
  refine ⟨⟨by norm_num [engels_month_tasks, engels_weekday_tasks],
           by norm_num [vericoding_w23_engels_combined_accuracy,
                 llama3_month_correct, llama3_weekday_correct,
                 engels_month_tasks, engels_weekday_tasks],
           by simp only [vericoding_w23_engels_combined_accuracy,
                 llama3_month_correct, llama3_weekday_correct,
                 engels_month_tasks, engels_weekday_tasks, Set.mem_Icc]
              constructor <;> norm_num,
           by norm_num [vericoding_w23_engels_combined_accuracy,
                 mistral_month_correct, mistral_weekday_correct,
                 engels_month_tasks, engels_weekday_tasks],
           by simp only [vericoding_w23_engels_combined_accuracy,
                 mistral_month_correct, mistral_weekday_correct,
                 engels_month_tasks, engels_weekday_tasks, Set.mem_Icc]
              constructor <;> norm_num,
           by norm_num [vericoding_w23_engels_combined_accuracy,
                 gpt2_month_correct, gpt2_weekday_correct,
                 engels_month_tasks, engels_weekday_tasks],
           by simp only [vericoding_w23_engels_combined_accuracy,
                 gpt2_month_correct, gpt2_weekday_correct,
                 engels_month_tasks, engels_weekday_tasks, Set.mem_Icc]
              constructor <;> norm_num⟩,
          ⟨by norm_num [physproof_genuine, physproofSpecFailures, physproofKernelAccepted],
           by norm_num [physproof_genuine, physproofKernelAccepted],
           by simp only [physproof_genuine, physproofKernelAccepted, Set.mem_Icc]
              constructor <;> norm_num,
           by norm_num [physproof_genuine, physproofSpecFailures, physproofKernelAccepted]⟩,
          spec_failure_consistent, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [engels_month_tasks]) (by simp [engels_month_tasks])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [engels_weekday_tasks]) (by simp [engels_weekday_tasks])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [llama3_month_correct]) (by simp [llama3_month_correct])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [llama3_weekday_correct]) (by simp [llama3_weekday_correct])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [mistral_month_correct]) (by simp [mistral_month_correct])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [mistral_weekday_correct]) (by simp [mistral_weekday_correct])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [gpt2_month_correct]) (by simp [gpt2_month_correct])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [gpt2_weekday_correct]) (by simp [gpt2_weekday_correct])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [physproof_genuine]) (by simp [physproof_genuine])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [physproof_done_headline]) (by simp [physproof_done_headline])

/-- Sørensen–Dice similarity coefficient `2 |A ∩ B| / (|A| + |B|)` between two solved-task sets. -/
def vericoding_w27_diceSimilarity (inter count_a count_b : ℚ) : ℚ :=
  2 * inter / (count_a + count_b)

/-- Relative unsolved-error reduction `(r_search - r_single) / (1 - r_single)` achieved by
    upgrading from single-shot generation `r_single` to multi-sample search `r_search`. -/
def vericoding_w27_searchErrorReduction (r_single r_search : ℚ) : ℚ :=
  (r_search - r_single) / (1 - r_single)

/-- **Derived MIPS vs GPT-4 Sørensen–Dice similarity `19 / 31`, Dice–Jaccard monotone conversion,
    and Yao/DafnyBench relative error reductions (`352 / 377` and `7 / 8`).**
    Proves the exact algebraic conversion `Dice · (1 + Jaccard) = 2 · Jaccard` and error-reduction
    complement `errorReduction(r₁, r₂) + (1 - r₂)/(1 - r₁) = 1`, evaluates the MIPS/GPT-4 Dice
    similarity `19 / 31 ∈ [0.612, 0.613]`, proves that Yao `k=50` search eliminates
    `352 / 377 ∈ [0.933, 0.934]` of single-shot GPT-5.4 failures while the 2025 DafnyBench model
    union eliminates `7 / 8` of Claude 3 Opus failures, and conjoins interval consistency of
    `mips_task_count`, `mips_tasks_solved`, `gpt4_tasks_solved`, `mips_only_tasks`, and
    `yao_lean_subset_count`. -/
theorem vericoding_w27_mips_gpt4_dice_jaccard_conversion_and_yao_error_reduction_matches_derived :
    (∀ a_only b_only inter : ℚ,
      a_only + inter + b_only ≠ 0 →
      a_only + b_only + 2 * inter ≠ 0 →
      vericoding_w27_diceSimilarity inter (a_only + inter) (b_only + inter) *
        (1 + vericoding_w23_jaccardSimilarity inter (a_only + inter + b_only)) =
        2 * vericoding_w23_jaccardSimilarity inter (a_only + inter + b_only)) ∧
    (∀ r1 r2 : ℚ, 1 - r1 ≠ 0 →
      vericoding_w27_searchErrorReduction r1 r2 + (1 - r2) / (1 - r1) = 1) ∧
    (vericoding_w27_diceSimilarity
       vericoding_w12_mips_gpt4_overlap mips_tasks_solved.value gpt4_tasks_solved.value = 19 / 31 ∧
     vericoding_w27_diceSimilarity
       vericoding_w12_mips_gpt4_overlap mips_tasks_solved.value gpt4_tasks_solved.value ∈
       Set.Icc (612 / 1000 : ℚ) (613 / 1000)) ∧
    (vericoding_w27_searchErrorReduction
       yao_gpt54_single_call_rate yao_gpt54_k50_rate = 352 / 377 ∧
     vericoding_w27_searchErrorReduction
       yao_gpt54_single_call_rate yao_gpt54_k50_rate ∈
       Set.Icc (933 / 1000 : ℚ) (934 / 1000) ∧
     vericoding_w27_searchErrorReduction
       dafnybench_claude3opus_rate dafnybench_union_rate_2025 = 7 / 8) ∧
    mips_task_count.consistentWith (Set.Icc (62 : ℝ) 62) ∧
    mips_tasks_solved.consistentWith (Set.Icc (32 : ℝ) 32) ∧
    gpt4_tasks_solved.consistentWith (Set.Icc (30 : ℝ) 30) ∧
    mips_only_tasks.consistentWith (Set.Icc (13 : ℝ) 13) ∧
    yao_lean_subset_count.consistentWith (Set.Icc (423 : ℝ) 423) := by
  refine ⟨?_, ?_,
          ⟨by norm_num [vericoding_w27_diceSimilarity, vericoding_w12_mips_gpt4_overlap,
                 mips_tasks_solved, gpt4_tasks_solved, mips_only_tasks],
           by simp only [vericoding_w27_diceSimilarity, vericoding_w12_mips_gpt4_overlap,
                 mips_tasks_solved, gpt4_tasks_solved, mips_only_tasks, Set.mem_Icc]
              constructor <;> norm_num⟩,
          ⟨by norm_num [vericoding_w27_searchErrorReduction,
                 yao_gpt54_single_call_rate, yao_gpt54_k50_rate],
           by simp only [vericoding_w27_searchErrorReduction,
                 yao_gpt54_single_call_rate, yao_gpt54_k50_rate, Set.mem_Icc]
              constructor <;> norm_num,
           by norm_num [vericoding_w27_searchErrorReduction,
                 dafnybench_claude3opus_rate, dafnybench_union_rate_2025]⟩,
          ?_, ?_, ?_, ?_, ?_⟩
  · intro a_only b_only inter hunion hsum
    unfold vericoding_w27_diceSimilarity vericoding_w23_jaccardSimilarity
    have hsum' : a_only + inter + (b_only + inter) ≠ 0 := by
      intro h
      apply hsum
      linarith
    field_simp
    ring
  · intro r1 r2 hr1
    unfold vericoding_w27_searchErrorReduction
    field_simp
    ring
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [mips_task_count]) (by simp [mips_task_count])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [mips_tasks_solved]) (by simp [mips_tasks_solved])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [gpt4_tasks_solved]) (by simp [gpt4_tasks_solved])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [mips_only_tasks]) (by simp [mips_only_tasks])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [yao_lean_subset_count]) (by simp [yao_lean_subset_count])

/-- **Derived 12,504-spec corpus-weighted unsolved rate (`1766603 / 3126000`), PhysProof 657-item
    headline audit partition, and 33-token sorry partition (`26 / 33 + 7 / 33 = 1`).**
    Proves that the corpus-weighted unsolved rate across all `12,504` vericoding specs is
    `1 - vericoding_w19_weighted_union_rate = 1766603 / 3126000 ∈ [0.565, 0.566]`, proves that
    PhysProof's `657` headline declarations partition into genuine (`557/657`), axiom-discharged
    (`79/657 ∈ [0.120, 0.121]`), and specified (`21/657 = 7/219 ∈ [0.031, 0.032]`) shares summing to `1`,
    proves that the `33` sorry tokens partition into permanent (`26/33 ∈ [0.787, 0.788]`) and open
    (`7/33`) shares with ratio `26/7 ∈ [3.71, 3.72]`, and conjoins `SpecFailureExperiment` and
    measurement consistency. -/
theorem vericoding_w27_corpus_weighted_unsolved_rate_and_headline_audit_partition_matches_derived :
    (1 - vericoding_w19_weighted_union_rate = 1766603 / 3126000 ∧
     1 - vericoding_w19_weighted_union_rate ∈ Set.Icc (565 / 1000 : ℚ) (566 / 1000)) ∧
    (physproof_genuine.value / physproof_done_headline.value +
       physproof_axiom_discharged.value / physproof_done_headline.value +
       physproof_specified.value / physproof_done_headline.value = 1 ∧
     physproof_axiom_discharged.value / physproof_done_headline.value = 79 / 657 ∧
     physproof_axiom_discharged.value / physproof_done_headline.value ∈
       Set.Icc (120 / 1000 : ℚ) (121 / 1000) ∧
     physproof_specified.value / physproof_done_headline.value = 7 / 219 ∧
     physproof_specified.value / physproof_done_headline.value ∈
       Set.Icc (31 / 1000 : ℚ) (32 / 1000)) ∧
    (physproof_permanent_sorrys.value /
       (physproof_permanent_sorrys.value + physproof_open_sorrys.value) +
       physproof_open_sorrys.value /
         (physproof_permanent_sorrys.value + physproof_open_sorrys.value) = 1 ∧
     physproof_permanent_sorrys.value /
       (physproof_permanent_sorrys.value + physproof_open_sorrys.value) = 26 / 33 ∧
     physproof_permanent_sorrys.value /
       (physproof_permanent_sorrys.value + physproof_open_sorrys.value) ∈
       Set.Icc (787 / 1000 : ℚ) (788 / 1000) ∧
     physproof_permanent_sorrys.value / physproof_open_sorrys.value ∈
       Set.Icc (371 / 100 : ℚ) (372 / 100)) ∧
    TestablePrediction.isConsistent (alpha := SpecFailureExperiment) ∧
    physproof_genuine.consistentWith (Set.Icc (557 : ℝ) 557) ∧
    physproof_done_headline.consistentWith (Set.Icc (657 : ℝ) 657) ∧
    physproof_axiom_discharged.consistentWith (Set.Icc (79 : ℝ) 79) ∧
    physproof_specified.consistentWith (Set.Icc (21 : ℝ) 21) ∧
    physproof_permanent_sorrys.consistentWith (Set.Icc (26 : ℝ) 26) ∧
    physproof_open_sorrys.consistentWith (Set.Icc (7 : ℝ) 7) := by
  refine ⟨⟨by norm_num [vericoding_w19_weighted_union_rate,
                 vericoding_spec_count_dafny, vericoding_spec_count_verus,
                 vericoding_spec_count_lean, vericoding_spec_count_total,
                 vericoding_union_rate_dafny, vericoding_union_rate_verus,
                 vericoding_union_rate_lean],
           by simp only [vericoding_w19_weighted_union_rate,
                 vericoding_spec_count_dafny, vericoding_spec_count_verus,
                 vericoding_spec_count_lean, vericoding_spec_count_total,
                 vericoding_union_rate_dafny, vericoding_union_rate_verus,
                 vericoding_union_rate_lean, Set.mem_Icc]
              constructor <;> norm_num⟩,
          ⟨by norm_num [physproof_genuine, physproof_axiom_discharged,
                 physproof_specified, physproof_done_headline],
           by norm_num [physproof_axiom_discharged, physproof_done_headline],
           by simp only [physproof_axiom_discharged, physproof_done_headline, Set.mem_Icc]
              constructor <;> norm_num,
           by norm_num [physproof_specified, physproof_done_headline],
           by simp only [physproof_specified, physproof_done_headline, Set.mem_Icc]
              constructor <;> norm_num⟩,
          ⟨by norm_num [physproof_permanent_sorrys, physproof_open_sorrys],
           by norm_num [physproof_permanent_sorrys, physproof_open_sorrys],
           by simp only [physproof_permanent_sorrys, physproof_open_sorrys, Set.mem_Icc]
              constructor <;> norm_num,
           by simp only [physproof_permanent_sorrys, physproof_open_sorrys, Set.mem_Icc]
              constructor <;> norm_num⟩,
          spec_failure_consistent, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [physproof_genuine]) (by simp [physproof_genuine])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [physproof_done_headline]) (by simp [physproof_done_headline])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [physproof_axiom_discharged]) (by simp [physproof_axiom_discharged])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [physproof_specified]) (by simp [physproof_specified])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [physproof_permanent_sorrys]) (by simp [physproof_permanent_sorrys])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [physproof_open_sorrys]) (by simp [physproof_open_sorrys])

/-- **Derived Sørensen–Dice dissimilarity (`12 / 31`), Dice–Jaccard gap (`228 / 1333`),
    and Feynman bonus relative error reduction (`15 / 17`).**
    Proves the exact Bray–Curtis / Sørensen dissimilarity identity
    `1 - Dice(inter, a, b) = (a + b - 2 · inter) / (a + b)` and Jaccard distance identity
    `1 - Jaccard(inter, u) = (u - inter) / u`, evaluates the MIPS/GPT-4 Sørensen dissimilarity
    `12 / 31 ∈ [0.387, 0.388]` and Dice-minus-Jaccard gap `228 / 1333 ∈ [0.171, 0.172]`,
    proves that AI Feynman eliminates `15 / 17 ∈ [0.882, 0.883]` of Eureqa's unsolved bonus
    equations, and conjoins interval consistency of the MIPS and Feynman bonus measurements. -/
theorem vericoding_w31_dice_jaccard_matches_derived :
    (∀ count_a count_b inter : ℚ, count_a + count_b ≠ 0 →
      1 - vericoding_w27_diceSimilarity inter count_a count_b =
        (count_a + count_b - 2 * inter) / (count_a + count_b)) ∧
    (∀ inter union_c : ℚ, union_c ≠ 0 →
      1 - vericoding_w23_jaccardSimilarity inter union_c =
        (union_c - inter) / union_c) ∧
    (1 - vericoding_w27_diceSimilarity
       vericoding_w12_mips_gpt4_overlap mips_tasks_solved.value gpt4_tasks_solved.value = 12 / 31 ∧
     1 - vericoding_w27_diceSimilarity
       vericoding_w12_mips_gpt4_overlap mips_tasks_solved.value gpt4_tasks_solved.value ∈
       Set.Icc (387 / 1000 : ℚ) (388 / 1000) ∧
     vericoding_w27_diceSimilarity
       vericoding_w12_mips_gpt4_overlap mips_tasks_solved.value gpt4_tasks_solved.value -
       vericoding_w23_jaccardSimilarity
         vericoding_w12_mips_gpt4_overlap vericoding_w5_mips_gpt4_union = 228 / 1333 ∧
     vericoding_w27_diceSimilarity
       vericoding_w12_mips_gpt4_overlap mips_tasks_solved.value gpt4_tasks_solved.value -
       vericoding_w23_jaccardSimilarity
         vericoding_w12_mips_gpt4_overlap vericoding_w5_mips_gpt4_union ∈
       Set.Icc (171 / 1000 : ℚ) (172 / 1000)) ∧
    (vericoding_w27_searchErrorReduction
       (eureqa_bonus_solved.value / bonus_count.value)
       (aifeynman_bonus_solved.value / bonus_count.value) = 15 / 17 ∧
     vericoding_w27_searchErrorReduction
       (eureqa_bonus_solved.value / bonus_count.value)
       (aifeynman_bonus_solved.value / bonus_count.value) ∈
       Set.Icc (882 / 1000 : ℚ) (883 / 1000)) ∧
    mips_task_count.consistentWith (Set.Icc (62 : ℝ) 62) ∧
    mips_tasks_solved.consistentWith (Set.Icc (32 : ℝ) 32) ∧
    gpt4_tasks_solved.consistentWith (Set.Icc (30 : ℝ) 30) ∧
    mips_only_tasks.consistentWith (Set.Icc (13 : ℝ) 13) ∧
    bonus_count.consistentWith (Set.Icc (20 : ℝ) 20) ∧
    aifeynman_bonus_solved.consistentWith (Set.Icc (18 : ℝ) 18) ∧
    eureqa_bonus_solved.consistentWith (Set.Icc (3 : ℝ) 3) := by
  refine ⟨?_, ?_,
          ⟨by norm_num [vericoding_w27_diceSimilarity, vericoding_w12_mips_gpt4_overlap,
                 mips_tasks_solved, gpt4_tasks_solved, mips_only_tasks],
           by simp only [vericoding_w27_diceSimilarity, vericoding_w12_mips_gpt4_overlap,
                 mips_tasks_solved, gpt4_tasks_solved, mips_only_tasks, Set.mem_Icc]
              constructor <;> norm_num,
           by norm_num [vericoding_w27_diceSimilarity, vericoding_w23_jaccardSimilarity,
                 vericoding_w12_mips_gpt4_overlap, vericoding_w5_mips_gpt4_union,
                 mips_tasks_solved, gpt4_tasks_solved, mips_only_tasks],
           by simp only [vericoding_w27_diceSimilarity, vericoding_w23_jaccardSimilarity,
                 vericoding_w12_mips_gpt4_overlap, vericoding_w5_mips_gpt4_union,
                 mips_tasks_solved, gpt4_tasks_solved, mips_only_tasks, Set.mem_Icc]
              constructor <;> norm_num⟩,
          ⟨by norm_num [vericoding_w27_searchErrorReduction,
                 eureqa_bonus_solved, aifeynman_bonus_solved, bonus_count],
           by simp only [vericoding_w27_searchErrorReduction,
                 eureqa_bonus_solved, aifeynman_bonus_solved, bonus_count, Set.mem_Icc]
              constructor <;> norm_num⟩,
          ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro count_a count_b inter hsum
    unfold vericoding_w27_diceSimilarity
    field_simp
  · intro inter union_c hu
    unfold vericoding_w23_jaccardSimilarity
    field_simp
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [mips_task_count]) (by simp [mips_task_count])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [mips_tasks_solved]) (by simp [mips_tasks_solved])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [gpt4_tasks_solved]) (by simp [gpt4_tasks_solved])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [mips_only_tasks]) (by simp [mips_only_tasks])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [bonus_count]) (by simp [bonus_count])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [aifeynman_bonus_solved]) (by simp [aifeynman_bonus_solved])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [eureqa_bonus_solved]) (by simp [eureqa_bonus_solved])

/-- **Derived Engels 193-task pooled error rates (`21 / 193` and `37 / 193`), Llama-vs-Mistral
    pooled lead (`16 / 193`), and Yao 6-model union error reduction (`38 / 377`).**
    Proves that `1 - vericoding_w23_engels_combined_accuracy m w` equals the pooled error rate
    `vericoding_w23_engels_combined_accuracy (144 - m) (49 - w)` and that pooled accuracy
    differences are linear in `(m₁ - m₂) + (w₁ - w₂)`, evaluates the Llama 3 pooled error rate
    `21 / 193 ∈ [0.108, 0.109]`, Mistral pooled error rate `37 / 193 ∈ [0.191, 0.192]`, and
    Llama-over-Mistral lead `16 / 193 ∈ [0.082, 0.083]`, proves that the Yao 6-model union
    eliminates `38 / 377 ∈ [0.100, 0.101]` of single-shot GPT-5.4 failures, and conjoins
    `SpecFailureExperiment` and Engels/Yao measurement consistency. -/
theorem vericoding_w31_engels_errors_matches_derived :
    (∀ m w : ℚ,
      1 - vericoding_w23_engels_combined_accuracy m w =
        vericoding_w23_engels_combined_accuracy
          (engels_month_tasks.value - m) (engels_weekday_tasks.value - w)) ∧
    (∀ m1 w1 m2 w2 : ℚ,
      vericoding_w23_engels_combined_accuracy m1 w1 -
        vericoding_w23_engels_combined_accuracy m2 w2 =
        ((m1 - m2) + (w1 - w2)) / (engels_month_tasks.value + engels_weekday_tasks.value)) ∧
    (1 - vericoding_w23_engels_combined_accuracy
       llama3_month_correct.value llama3_weekday_correct.value = 21 / 193 ∧
     1 - vericoding_w23_engels_combined_accuracy
       llama3_month_correct.value llama3_weekday_correct.value ∈
       Set.Icc (108 / 1000 : ℚ) (109 / 1000) ∧
     1 - vericoding_w23_engels_combined_accuracy
       mistral_month_correct.value mistral_weekday_correct.value = 37 / 193 ∧
     1 - vericoding_w23_engels_combined_accuracy
       mistral_month_correct.value mistral_weekday_correct.value ∈
       Set.Icc (191 / 1000 : ℚ) (192 / 1000) ∧
     vericoding_w23_engels_combined_accuracy
       llama3_month_correct.value llama3_weekday_correct.value -
       vericoding_w23_engels_combined_accuracy
         mistral_month_correct.value mistral_weekday_correct.value = 16 / 193 ∧
     vericoding_w23_engels_combined_accuracy
       llama3_month_correct.value llama3_weekday_correct.value -
       vericoding_w23_engels_combined_accuracy
         mistral_month_correct.value mistral_weekday_correct.value ∈
       Set.Icc (82 / 1000 : ℚ) (83 / 1000)) ∧
    (vericoding_w27_searchErrorReduction
       yao_gpt54_single_call_rate yao_six_model_union_rate = 38 / 377 ∧
     vericoding_w27_searchErrorReduction
       yao_gpt54_single_call_rate yao_six_model_union_rate ∈
       Set.Icc (100 / 1000 : ℚ) (101 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := SpecFailureExperiment) ∧
    engels_month_tasks.consistentWith (Set.Icc (144 : ℝ) 144) ∧
    engels_weekday_tasks.consistentWith (Set.Icc (49 : ℝ) 49) ∧
    llama3_month_correct.consistentWith (Set.Icc (143 : ℝ) 143) ∧
    llama3_weekday_correct.consistentWith (Set.Icc (29 : ℝ) 29) ∧
    mistral_month_correct.consistentWith (Set.Icc (125 : ℝ) 125) ∧
    mistral_weekday_correct.consistentWith (Set.Icc (31 : ℝ) 31) ∧
    yao_lean_subset_count.consistentWith (Set.Icc (423 : ℝ) 423) := by
  refine ⟨fun m w => by
            unfold vericoding_w23_engels_combined_accuracy
            simp only [engels_month_tasks, engels_weekday_tasks]
            ring,
          fun m1 w1 m2 w2 => by
            unfold vericoding_w23_engels_combined_accuracy
            ring,
          ⟨by norm_num [vericoding_w23_engels_combined_accuracy,
                 llama3_month_correct, llama3_weekday_correct,
                 engels_month_tasks, engels_weekday_tasks],
           by simp only [vericoding_w23_engels_combined_accuracy,
                 llama3_month_correct, llama3_weekday_correct,
                 engels_month_tasks, engels_weekday_tasks, Set.mem_Icc]
              constructor <;> norm_num,
           by norm_num [vericoding_w23_engels_combined_accuracy,
                 mistral_month_correct, mistral_weekday_correct,
                 engels_month_tasks, engels_weekday_tasks],
           by simp only [vericoding_w23_engels_combined_accuracy,
                 mistral_month_correct, mistral_weekday_correct,
                 engels_month_tasks, engels_weekday_tasks, Set.mem_Icc]
              constructor <;> norm_num,
           by norm_num [vericoding_w23_engels_combined_accuracy,
                 llama3_month_correct, llama3_weekday_correct,
                 mistral_month_correct, mistral_weekday_correct,
                 engels_month_tasks, engels_weekday_tasks],
           by simp only [vericoding_w23_engels_combined_accuracy,
                 llama3_month_correct, llama3_weekday_correct,
                 mistral_month_correct, mistral_weekday_correct,
                 engels_month_tasks, engels_weekday_tasks, Set.mem_Icc]
              constructor <;> norm_num⟩,
          ⟨by norm_num [vericoding_w27_searchErrorReduction,
                 yao_gpt54_single_call_rate, yao_six_model_union_rate],
           by simp only [vericoding_w27_searchErrorReduction,
                 yao_gpt54_single_call_rate, yao_six_model_union_rate, Set.mem_Icc]
              constructor <;> norm_num⟩,
          spec_failure_consistent, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [engels_month_tasks]) (by simp [engels_month_tasks])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [engels_weekday_tasks]) (by simp [engels_weekday_tasks])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [llama3_month_correct]) (by simp [llama3_month_correct])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [llama3_weekday_correct]) (by simp [llama3_weekday_correct])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [mistral_month_correct]) (by simp [mistral_month_correct])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [mistral_weekday_correct]) (by simp [mistral_weekday_correct])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [yao_lean_subset_count]) (by simp [yao_lean_subset_count])

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (dafnybench_program_count)
#check (physproof_spec_failures_count)
#check (physproof_extractable_fraction)
#check (physproof_spec_failure_rate)
#check (spec_failure_consistent)
#check (physproof_falsifies_free_spec)
#check (extractable_fraction_falsifier)
#check (vericoding_extractable_fraction_matches_derived)
#check (vericoding_spec_failure_rate_matches_derived)
#check (vericoding_w5_benchmark_and_subset_partition_matches_derived)
#check (vericoding_w5_mips_feynman_engels_matches_derived)
#check (vericoding_w4_cross_corpus_defect_and_sorry_taxonomy_matches_derived)
#check (vericoding_w4_language_obligation_inversion_and_search_gain_matches_derived)
#check (vericoding_w12_mips_overlap_and_feynman_bonus_rates_matches_derived)
#check (vericoding_w12_engels_task_drop_and_faults_uncertified_matches_derived)
#check (vericoding_w19_weighted_union_rate)
#check (vericoding_w19_feynman_total_equations)
#check (vericoding_w19_language_share_partition_and_weighted_union_rate_matches_derived)
#check (vericoding_w19_feynman_combined_recovery_and_failure_mode_shares_matches_derived)
#check (vericoding_w23_jaccardSimilarity)
#check (vericoding_w23_engels_combined_accuracy)
#check (vericoding_w23_mips_gpt4_jaccard_similarity_and_conditional_rescue_matches_derived)
#check (vericoding_w23_engels_pooled_accuracy_and_kernel_accepted_genuine_share_matches_derived)
#check (vericoding_w27_diceSimilarity)
#check (vericoding_w27_searchErrorReduction)
#check (vericoding_w27_mips_gpt4_dice_jaccard_conversion_and_yao_error_reduction_matches_derived)
#check (vericoding_w27_corpus_weighted_unsolved_rate_and_headline_audit_partition_matches_derived)
#check (vericoding_w31_dice_jaccard_matches_derived)
#check (vericoding_w31_engels_errors_matches_derived)

/-- Regression: the raw literals behind the four sum theorems, checked by
    kernel evaluation over ℕ (the `.value` forms are ℚ and go through
    `norm_num`). -/
example : 3029 + 2334 + 7141 = 12504 := by decide
example : 62 + 172 + 189 = 423 := by decide
example : 21 + 79 + 3 + 13 + 7 = 123 := by decide
example : 657 + 3 + 13 + 7 = 680 := by decide

/-- Regression: the extractable-fraction bracket is sharp — 85 % is not a lower
    bound. -/
example : ¬ ((85 : ℚ) / 100 < 557 / 657) := by norm_num

/-- Regression: the spec-failure bracket is sharp — 19 % is not a lower bound. -/
example : ¬ ((19 : ℚ) / 100 < 123 / 680) := by norm_num

/-- Regression: the prediction band is violable at both ends — a detector-clean
    run (0) and a majority (680) both fall outside it. -/
example : (0 : ℝ) ∉ Set.Icc (34 : ℝ) 340 ∧ (680 : ℝ) ∉ Set.Icc (34 : ℝ) 340 := by
  constructor <;> norm_num [Set.mem_Icc]

/-- Regression: every Measurement in this file is dimensionless. -/
example :
    dafnybench_program_count.dimension = Dimension.dimensionless ∧
    physproof_spec_failures_count.dimension = Dimension.dimensionless :=
  ⟨rfl, rfl⟩

/-- Regression: the three-line anchoring scope is on record. -/
example : vericodingAnchoringScope.length = 3 := rfl

/-- Regression: the two independent corpora agree on the direction but not the
    size — PhysProof's 18 % sits below the vericoding audit's 24 %. -/
example : (123 : ℚ) / 680 < 24 / 100 := by norm_num

assert_pure_kernel vericoding_extractable_fraction_matches_derived
assert_pure_kernel vericoding_spec_failure_rate_matches_derived
assert_pure_kernel vericoding_w5_benchmark_and_subset_partition_matches_derived
assert_pure_kernel vericoding_w5_mips_feynman_engels_matches_derived
assert_pure_kernel vericoding_w4_cross_corpus_defect_and_sorry_taxonomy_matches_derived
assert_pure_kernel vericoding_w4_language_obligation_inversion_and_search_gain_matches_derived
assert_pure_kernel vericoding_w12_mips_overlap_and_feynman_bonus_rates_matches_derived
assert_pure_kernel vericoding_w12_engels_task_drop_and_faults_uncertified_matches_derived
assert_pure_kernel vericoding_w19_language_share_partition_and_weighted_union_rate_matches_derived
assert_pure_kernel vericoding_w19_feynman_combined_recovery_and_failure_mode_shares_matches_derived
assert_pure_kernel vericoding_w23_mips_gpt4_jaccard_similarity_and_conditional_rescue_matches_derived
assert_pure_kernel vericoding_w23_engels_pooled_accuracy_and_kernel_accepted_genuine_share_matches_derived
assert_pure_kernel vericoding_w27_mips_gpt4_dice_jaccard_conversion_and_yao_error_reduction_matches_derived
assert_pure_kernel vericoding_w27_corpus_weighted_unsolved_rate_and_headline_audit_partition_matches_derived
assert_pure_kernel vericoding_w31_dice_jaccard_matches_derived
assert_pure_kernel vericoding_w31_engels_errors_matches_derived

end PhysProof

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof
assert_no_sorry vericoding_counts_add
assert_no_sorry vericoding_lean_majority
assert_no_sorry vericoding_language_order
assert_no_sorry vericoding_dafny_exceeds_dafnybench
assert_no_sorry yao_subset_counts_add
assert_no_sorry yao_subset_fraction_bracket
assert_no_sorry yao_subset_order
assert_no_sorry mips_solved_over_half
assert_no_sorry mips_beats_gpt4
assert_no_sorry mips_overlap_fits_gpt4
assert_no_sorry mips_gpt4_union_le_tasks
assert_no_sorry aifeynman_complete
assert_no_sorry eureqa_gap
assert_no_sorry bonus_not_complete
assert_no_sorry eureqa_bonus_gap
assert_no_sorry engels_task_grids
assert_no_sorry engels_counts_within_tasks
assert_no_sorry engels_months_near_perfect
assert_no_sorry engels_weekdays_below_two_thirds
assert_no_sorry engels_llama3_month_rate_eq
assert_no_sorry engels_weekday_ranking_reverses
assert_no_sorry engels_gpt2_at_chance
assert_no_sorry faults_certified_rate_bracket
assert_no_sorry physproof_headline_partition
assert_no_sorry physproof_extractable_fraction
assert_no_sorry physproof_extractable_fraction_bracket
assert_no_sorry physproof_spec_failures_from_records
assert_no_sorry physproof_kernel_accepted_from_records
assert_no_sorry physproof_spec_failure_rate
assert_no_sorry physproof_spec_failure_bracket
assert_no_sorry physproof_axiom_discharge_dominates
assert_no_sorry physproof_minor_buckets_small
assert_no_sorry physproof_sorry_tokens
assert_no_sorry physproof_permanent_exceed_open
assert_no_sorry vericoding_success_spec_defect_rate
assert_no_sorry spec_failure_is_not_negligible
assert_no_sorry vericoding_union_rates_ordered
assert_no_sorry lean_union_below_dafny_third
assert_no_sorry dafnybench_rate_climb
assert_no_sorry yao_search_multiplier
assert_no_sorry yao_union_below_search
assert_no_sorry physproof_spec_failures_count_eq
assert_no_sorry spec_failure_consistent
assert_no_sorry physproof_falsifies_free_spec
assert_no_sorry extractable_fraction_falsifier
assert_no_sorry vericoding_extractable_fraction_matches_derived
assert_no_sorry vericoding_spec_failure_rate_matches_derived
assert_no_sorry vericoding_w5_benchmark_and_subset_partition_matches_derived
assert_no_sorry vericoding_w5_mips_feynman_engels_matches_derived
assert_no_sorry vericoding_w4_cross_corpus_defect_and_sorry_taxonomy_matches_derived
assert_no_sorry vericoding_w4_language_obligation_inversion_and_search_gain_matches_derived
assert_no_sorry vericoding_w12_mips_overlap_and_feynman_bonus_rates_matches_derived
assert_no_sorry vericoding_w12_engels_task_drop_and_faults_uncertified_matches_derived
assert_no_sorry vericoding_w19_language_share_partition_and_weighted_union_rate_matches_derived
assert_no_sorry vericoding_w19_feynman_combined_recovery_and_failure_mode_shares_matches_derived
assert_no_sorry vericoding_w23_mips_gpt4_jaccard_similarity_and_conditional_rescue_matches_derived
assert_no_sorry vericoding_w23_engels_pooled_accuracy_and_kernel_accepted_genuine_share_matches_derived
assert_no_sorry vericoding_w27_mips_gpt4_dice_jaccard_conversion_and_yao_error_reduction_matches_derived
assert_no_sorry vericoding_w27_corpus_weighted_unsolved_rate_and_headline_audit_partition_matches_derived
assert_no_sorry vericoding_w31_dice_jaccard_matches_derived
assert_no_sorry vericoding_w31_engels_errors_matches_derived
assert_pure_kernel vericoding_counts_add
assert_pure_kernel vericoding_lean_majority
assert_pure_kernel vericoding_language_order
assert_pure_kernel vericoding_dafny_exceeds_dafnybench
assert_pure_kernel yao_subset_counts_add
assert_pure_kernel yao_subset_fraction_bracket
assert_pure_kernel yao_subset_order
assert_pure_kernel mips_solved_over_half
assert_pure_kernel mips_beats_gpt4
assert_pure_kernel mips_overlap_fits_gpt4
assert_pure_kernel mips_gpt4_union_le_tasks
assert_pure_kernel aifeynman_complete
assert_pure_kernel eureqa_gap
assert_pure_kernel bonus_not_complete
assert_pure_kernel eureqa_bonus_gap
assert_pure_kernel engels_task_grids
assert_pure_kernel engels_counts_within_tasks
assert_pure_kernel engels_months_near_perfect
assert_pure_kernel engels_weekdays_below_two_thirds
assert_pure_kernel engels_llama3_month_rate_eq
assert_pure_kernel engels_weekday_ranking_reverses
assert_pure_kernel engels_gpt2_at_chance
assert_pure_kernel faults_certified_rate_bracket
assert_pure_kernel physproof_headline_partition
assert_pure_kernel physproof_extractable_fraction
assert_pure_kernel physproof_extractable_fraction_bracket
assert_pure_kernel physproof_spec_failures_from_records
assert_pure_kernel physproof_kernel_accepted_from_records
assert_pure_kernel physproof_spec_failure_rate
assert_pure_kernel physproof_spec_failure_bracket
assert_pure_kernel physproof_axiom_discharge_dominates
assert_pure_kernel physproof_minor_buckets_small
assert_pure_kernel physproof_sorry_tokens
assert_pure_kernel physproof_permanent_exceed_open
assert_pure_kernel vericoding_success_spec_defect_rate
assert_pure_kernel spec_failure_is_not_negligible
assert_pure_kernel vericoding_union_rates_ordered
assert_pure_kernel lean_union_below_dafny_third
assert_pure_kernel dafnybench_rate_climb
assert_pure_kernel yao_search_multiplier
assert_pure_kernel yao_union_below_search
assert_pure_kernel physproof_spec_failures_count_eq
assert_pure_kernel spec_failure_consistent
assert_pure_kernel physproof_falsifies_free_spec
assert_pure_kernel extractable_fraction_falsifier
assert_pure_kernel vericoding_extractable_fraction_matches_derived
assert_pure_kernel vericoding_spec_failure_rate_matches_derived
assert_pure_kernel vericoding_w5_benchmark_and_subset_partition_matches_derived
assert_pure_kernel vericoding_w5_mips_feynman_engels_matches_derived
assert_pure_kernel vericoding_w4_cross_corpus_defect_and_sorry_taxonomy_matches_derived
assert_pure_kernel vericoding_w4_language_obligation_inversion_and_search_gain_matches_derived
assert_pure_kernel vericoding_w12_mips_overlap_and_feynman_bonus_rates_matches_derived
assert_pure_kernel vericoding_w12_engels_task_drop_and_faults_uncertified_matches_derived
assert_pure_kernel vericoding_w19_language_share_partition_and_weighted_union_rate_matches_derived
assert_pure_kernel vericoding_w19_feynman_combined_recovery_and_failure_mode_shares_matches_derived
assert_pure_kernel vericoding_w23_mips_gpt4_jaccard_similarity_and_conditional_rescue_matches_derived
assert_pure_kernel vericoding_w23_engels_pooled_accuracy_and_kernel_accepted_genuine_share_matches_derived
assert_pure_kernel vericoding_w27_mips_gpt4_dice_jaccard_conversion_and_yao_error_reduction_matches_derived
assert_pure_kernel vericoding_w27_corpus_weighted_unsolved_rate_and_headline_audit_partition_matches_derived
assert_pure_kernel vericoding_w31_dice_jaccard_matches_derived
assert_pure_kernel vericoding_w31_engels_errors_matches_derived
end PhysProof
-- ============================================================

