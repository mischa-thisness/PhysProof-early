# c12 skeptic checkpoint (definition repairs) — 2026-10-04

Subject: /home/mischa/projects/PhysProof/META/schmidhuber-scope-2026-10-04/probes/c12.lean
sha256 44e3080ac8e19bf50e58337891858166476ae280e170005329966ea7ac87321b (413 lines)

## F1. Recompile reproduced (prober status + axioms CONFIRMED)
- Command: `timeout 300 lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false .../probes/c12.lean`
- exit 0, about 2.8 s wall, no `error`, no `warning` lines.
- 33 `#print axioms` lines, every one `[propext, Classical.choice, Quot.sound]`. No sorryAx. `grep -c sorry` on the file = 0.
- Output byte-identical to the prober's c12.out apart from the shell timing line. Saved: probes/c12_skeptic_recompile.out

---
# Second skeptic (resume run, 2026-10-05). Predecessor's F1 re-verified, then new findings below.

## G1. Recompile re-run by me (2026-10-05): CONFIRMED
- sha256 of probes/c12.lean still 44e3080a...7321b (unchanged since predecessor's F1).
- Same command as F1; exit 0, 2.7 s wall; 33 `#print axioms` lines, each exactly `[propext, Classical.choice, Quot.sound]`; 0 lines matching error|warning; grep of the source for sorry|native_decide|axiom: no hits.
- Saved: probes/c12_skeptic_recompile2.out

## G2. Source lines re-read by me (not trusting the prober's cp2)
- lit/src_arxiv_0812.4360v2.txt:755-756 "r(t) is an additional real-valued reward input at time t, h(t) the ordered triple [x(t), y(t), r(t)]"; :773 "r(t) = g(rext(t), rint(t))"; :861 eq. (5) "rint(t+1) = f[C(p(t), h(≤ t+1)), C(p(t+1), h(≤ t+1))]". Self-reference in the printed eq. (5): CONFIRMED.
- same file :884-901: the asynchronous algorithm fixes h_old = h(≤ t) BEFORE generating r_int(τ) (eq. (6)). So the paper's own algorithm is the delayed scheme: CONFIRMED. Part (iv) is a remark on one displayed equation, not on the algorithm.
- same file :833-843 eq. (3): "given some compressor program p able to compress history h(≤ t) ... Cl(p, h(≤ t)) = l(p)". NEW observation: C(p(t), h(≤ t+1)) is literally defined only when the OLD program already outputs the new triple. This is the real gap behind part (iii); it is in the long version, not in SICE.
- SICE text (scratchpad paper/sicejl_48_21.txt) S3.3: "subjective beauty B(D | O, t) ... as being proportional to the number of bits required to encode D"; S3.4 eq. (1) "I(D | O, t) = ∂B(D | O, t)/∂t ... requiring fewer and fewer bits for their encoding ... Appendices of previous papers 54), 60) describe details of discrete time implementations". CONFIRMED as quoted by the fidelity report.

## G3. All 33 statements are TRUE as they stand; no statement of the file is refuted.
I found no false statement, no vacuous hypothesis, no circular or conditional form. What follows are grade findings (thin / definitional / name promises more than statement), each kernel-checked in
probes/c12_skeptic_01_checks.lean (exit 0, 19 theorems, axioms = propext, Classical.choice, Quot.sound only, one with none; output probes/c12_skeptic_01_checks.out).

## G4. Part (i) sign: thin (one line of ordered-field arithmetic)
- S1_sign_full: `0 < k*a - k*b ↔ (0 < k ∧ b < a) ∨ (k < 0 ∧ a < b)` for arbitrary reals, no hypothesis. `interestingness_pos_iff_neg_constant`, `sign_trilemma` are instances; nothing in them mentions a compressor, time or data.
- S1_trilemma_oneline: `sign_trilemma` closes by a single `nlinarith`.
- `printed_sign_interest_nonneg_iff` / `repaired_...`: Mathlib `monotone_nat_of_le_succ` / `antitone_nat_of_succ_le` after dividing by c. True, hypothesis `0 < c` needed (prober control ok). Thin.
- `literal_reading_interestingness_nonpos` = the definition of `Monotone` applied once; `corrected_reading_...` = `StrictAnti.lt_iff_gt`. Definitional.
- Degenerate model: L constant: both iffs hold with both sides true; L strictly decreasing: printed side false. Not vacuous.
- Statement matches the informal claim (i) and the names.

## G5. Part (ii) derivative: true, non-vacuous, elementary; three sharpenings
- S2_continuousAt_suffices: `differentiableAt_intCast_locally_const` needs only ContinuousAt (unnecessary hypothesis).
- S2_differentiable_iff_locally_const: its converse is TRUE, so the right statement is the iff `DifferentiableAt ↔ eventually constant`.
- S2_deriv_identically_zero: with Mathlib's `deriv` (junk value 0), `deriv (fun s => (f s : ℝ)) t = 0` for EVERY t with no hypothesis. So "eq. (1) is zero wherever defined" is, in Lean's own convention, "eq. (1) is the zero function".
- S2_right_deriv_zero: even the right derivative `HasDerivWithinAt _ d (Ioi t) t` is 0. This matters for the design sentence "only the forward difference makes sense": a one-sided derivative does not rescue eq. (1); only a finite difference does.
- S2_real_code_length_has_nonzero_derivative: the whole of (ii) rests on the type `f : ℝ → ℤ`. For a real code length (minus log probability, which the Bayesian candidates c05-c08 use) eq. (1) is perfectly well posed. (ii) is a statement about one typing of "number of bits", not about eq. (1).
- Grade: the one piece of the file with an actual (3-step, textbook) argument. Names match statements.

## G6. Part (iii) three_conventions: definitional; the informal "give different totals" is NOT what it states
- `three_conventions` is a conjunction of three closed forms. It never asserts the totals differ. S3_three_coincide_unit_cost: for ℓ ≡ 1, raw = 1 all three are 0 at every n. S3_three_coincide_state_dependent: they also coincide (0 = 0 = 0, n = 2) for a table whose final state re-prices both past symbols, so coincidence is not confined to non-learners.
- The only "different" evidence in the probe is `same_predictions_two_rewards` (two of the three views, one toy). Repair kernel-checked: S3_three_pairwise_distinct: on the same toy with raw = 1 the three totals are 0, 13/12, 7/6.
- First conjunct is true by construction: `adaptiveView` discards its state argument. S3_state_blind_zero: ANY table C with C s t independent of s has totalProgress = 0; ℓ plays no role.
- `views_agree_online`: both views are built from the same ℓ; the equality is unfolding + `sum_range_succ`.
- All of (iii) is theorems about four definitions introduced in the same file, proved by unfold / simp / telescoping. The only mathematics is `totalProgress_telescope`, which is the growing-history accounting identity already carried by instrument_00 / c04 (and whose constant-data case is Mittal-Gupta's Lean theorem, lit/prior_art.md:178-190). Must be single-sourced.

## G7. Part (iii), worst-case instantiation of each view (probes/c12_skeptic_02_more.lean, exit 0, 5 theorems, standard axioms)
The probe's `conventions_degenerate` tests the constant compressor only on the frozen view. Tested on all three, against the paper's own two qualitative requirements (a compressor that never changes earns nothing, S3.4-3.5; one that strictly improves on old data earns something, principle 3):
- rawExtension_pays_a_constant_coder: view (iii) with a coder that never changes (cost 1/2 per symbol in every state, raw = 1) is paid n/2. Unbounded reward with no learning. View (iii) measures compression (beauty), not progress.
- adaptive_pays_nothing_to_a_strict_improver: view (ii) pays exactly 0 at every horizon to a learner whose cost for EVERY symbol strictly falls at EVERY step (ℓ s i = 1/(s+1)). Under view (ii) nothing is ever interesting.
- frozen_step_pos_of_improvement: the frozen view alone meets both requirements (0 for a state-independent table by the probe's own conventions_degenerate; strictly positive at a step that makes some old symbol strictly cheaper and none dearer).
- Consequence for the informal claim: "three readings give different totals" is true on a witness, but two of the three readings are excluded by the same paper's prose. As evidence that "the printed definitions do not fix the reward" part (iii) is weaker than it looks; what it does show is that eq. (5) alone, without the prose, does not select the frozen view. (Paper-side basis: eq. (3) at 0812.4360v2:833-843 defines C(p,h) only for p "able to compress" h, see G2.)

## G8. Part (ii) addendum
- hasDerivAt_const_mul_intCast_eq_zero (same file): the paper's beauty is c times a bit count, not a bit count; the probe proves only the unscaled lemma. The scaled one holds for every real c (kernel-checked), so no gap, but it is the statement eq. (1) actually needs.
- Mathlib overlap search (probes/c12_skeptic_03_mathlib_search.lean; `exact?` on the headline lemma, on its continuity core, and on the recursion-theorem shape): all three "could not close the goal" (expected search failures, exit 1 by design). grep of Mathlib for discrete_rng / IsLocallyConstant derivative lemmas: only `continuous_discrete_rng` (Topology/Order.lean:331, global continuity) and the converse direction in Analysis/Calculus/MeanValue.lean:598 (fderiv = 0 implies locally constant). No single-lemma duplicate found. Search is `exact?` + grep, not exhaustive.

## G9. Part (iv): the existentials are worth less than their names; a realizable repair exists
All in probes/c12_skeptic_01_checks.lean unless noted.
- S4_nonneg_is_decorative: `sync_reward_no_solution` is EQUIVALENT to "some function ℝ → ℝ has no fixed point" (x ↦ x + 1). The two nonnegativity conjuncts do no work: every D is max(D,0) - max(-D,0). S4_nonneg_is_decorative_two: same for `sync_reward_two_solutions` ("some function has two fixed points"). The name says "sync_reward", the statement says nothing about rewards, histories or code lengths.
- S4_zero_length_not_injective: the probe's literal witnesses use B = 0 for every reward value. No lossless code has length 0 on two different histories. So the printed witnesses (|r|+1, 0) and (r², 0) are not code-length profiles; only their DIFFERENCE could be.
- S4_no_lossless_code_for_real_reward: with a real-valued reward entry there is no injective map ℝ → List Bool at all. So NO pair A B : ℝ → ℝ in section (iv) is the length profile of a lossless binary compressor on histories distinguished by r. The real-variable modelling (inherited from the long version's "real-valued reward", :755) puts the whole of (iv), including the Banach companion, outside the set of things a compressor can produce.
- REPAIR, kernel-checked: S4_sync_no_solution_realizable. Integer reward entry; `enc r` = sign bit + |r| in unary + terminator; `encOld r` = one wasted leading bit exactly when r ≤ 0. Both codes are proved PREFIX-FREE (hence injective and Kraft-valid), and `r = |encOld r| - |enc r|` has no integer solution. So the "no solution" phenomenon survives with genuine codes; the probe's caveat "A, B are INVENTED witnesses" can be retired for this half.
- S4_int_valued_contraction_is_const (and int_contraction_is_const in _02_more for an integer reward domain): if the progress A - B is an integer number of bits, which section (ii) of the same file insists on, then a K < 1 contraction in the reward entry is CONSTANT. `sync_reward_unique_of_contraction` therefore has no instance beyond `sync_reward_unique_of_const` in the bit-count regime; its "sharpness" statement is about real-valued code lengths only. Sections (ii) and (iv) of the file use incompatible typings of "number of bits".
- S4_recursion_theorem_any_type: `delayed_reward_exists_unique` holds verbatim, same proof, over an arbitrary type α. It is the course-of-values recursion theorem; `hF` is the definition of "causal". Nothing about rewards. True, non-circular (the conclusion is not among the hypotheses), non-vacuous (prober's F t r = r t + 1).
- S4_sync_sequence_can_be_unique: the informal sentence in the task text, "a reward that is part of the history it scores HAS no solution synchronously", is false as a universal: the synchronous sequence rule r(t+1) = r(t+1)/2 has exactly one solution. (So does the probe's own `sync_reward_unique_of_const`.) The Lean statements are existential ("can have none / two"), which is the correct strength; the prose must say "need not have a solution, and need not have only one".
- Reading-dependence (prose, nothing to kernel-check): under the long version's printed performance measure eq. (3), C_l(p, h) = l(p) (0812.4360v2:838), the code length does not depend on the content of h at all. Then A and B are constants wherever defined, the synchronous equation is the `sync_reward_unique_of_const` case with a definedness side condition, and it has at most one solution: "two solutions" cannot arise. The r-dependent A, B of the probe model a predictor-plus-corrections code (A.1, :797-801), not eq. (3). So which of 0 / 1 / 2 solutions is possible depends on the same ambiguity as part (iii).

## G10. Realizable TWO-solution witness (probes/c12_skeptic_04_two_solutions.lean, exit 0, standard axioms)
- sync_two_solutions_realizable: `enc` as in G9 and `encOld2 r` = `enc r` except one extra trailing bit at r = 1. Both proved prefix-free; r = 0 and r = 1 both satisfy r = |encOld2 r| - |enc r|. So "two solutions" also survives with genuine codes in the code-map reading (it cannot arise in the literal eq. (3) reading, G9 last bullet).
- This file doubles as the control for G9's no-solution statement: the same proposition shape is satisfiable for one old code and unsatisfiable for another, so neither result is an artefact of the encoding of the statement (integer casts taken before subtraction; no Nat subtraction).

## G11. Corrections to my own line cites, and two more source checks
- Eq. (3) is at 0812.4360v2:829-833 ("given some compressor program p able to compress history h(≤ t)" :829, display :833). G2 said 833-843 and G9 said 838: read both as 829-833.
- Predictor-plus-corrections passage is :798-800 (G9 said 797-801).
- 2010 preprint wording "beauty B(D, O(t)) of a sequence ... D is the negative number of bits required to encode D": CONFIRMED by me at lit/src_ieee_tamd_2010_preprint.txt:309-313 (right column). The author's later text already carries the sign repair of part (i).
- Long version prints eq. (1) as "I(D, O(t)) ∼ ∂B(D, O(t))/∂t" (0812.4360v2:316-317), with "∼"; SICE prints "=" (pdftotext of the SICE PDF, eq. (1) after S3.4). Parts (i) and (ii) are therefore remarks on the SICE display only; against the long version's "∼" neither bites.

## G12. Checks run with nothing found
- Vacuity: every hypothesis-bearing theorem has a kernel-checked inhabitant (prober's sign_trilemma_tight, derivative_nonvacuity, delayed_reward_nonvacuous; my S3/S4 witnesses). None vacuous.
- Circular / conditional form: none. No theorem has its conclusion, or a one-step variant, among its hypotheses. `delayed_reward_exists_unique` assumes causality (`hF`) and concludes existence + uniqueness: different propositions.
- Type traps: Nat subtraction absent (all subtractions in ℝ or cast first); `fun t => 10 - t : ℕ → ℝ` is real subtraction and the witness holds either way; no log, no probabilities, no Fintype, no decidability claim. The one type trap is the ℝ-valued reward of part (iv) (G9) and the ℤ versus ℝ typing of "bits" between (ii) and (iv).
- Axioms: prober's 33 lines reproduced byte-for-byte on the axiom lines (diff of c12.out against c12_skeptic_recompile2.out: identical).

## G13. Per-theorem grades
| theorem | grade | reason |
|---|---|---|
| sign_trilemma | thin | one `nlinarith`; instance of S1_sign_full; no compressor in it |
| interestingness_pos_iff_neg_constant | thin | sign of k(a-b) |
| printed_sign_interest_nonneg_iff / repaired_sign_interest_nonneg_iff | thin | Mathlib monotone_nat_of_le_succ after dividing by c; matches informal (i) |
| literal_reading_interestingness_nonpos / corrected_reading_interestingness_pos_iff | definitional | `Monotone` unfolded once / `StrictAnti.lt_iff_gt` |
| hasDerivAt_intCast_eq_zero (+ natCast, not_differentiableAt_of_frequently_ne) | content | true, non-vacuous, a real three-step argument; textbook exercise; rests entirely on the ℤ typing; not strongest (deriv is identically 0; right derivative also 0) |
| differentiableAt_intCast_locally_const | content | same argument; unnecessary hypothesis (ContinuousAt suffices) and true converse (it is an iff) |
| three_conventions | definitional | three closed forms of three same-file definitions; first conjunct true by construction; does not state the totals differ, and they coincide for the unit-cost coder |
| same_predictions_two_rewards | thin | honest toy counter-model, but for two of the three views only |
| totalProgress_telescope | thin | one induction; duplicate of instrument_00 / c04; constant-data case is prior art |
| adaptiveView_total | definitional | the definition discards its state argument |
| frozenView_total, rawExtensionView_total, views_agree_online, rawExtensionView_online_cost, rawExtensionView_agrees_online_iff, rawExtensionView_diag_eq_adaptive, conventions_degenerate | definitional | unfold + simp/ring on same-file definitions |
| sync_reward_no_solution | thin | equivalent to "some real function has no fixed point"; nonnegativity decorative; literal witness B = 0 is not a code length |
| sync_reward_liar_no_solution | thin | concrete instance; the only one of the three with a realizable difference profile |
| sync_reward_two_solutions | thin | equivalent to "some real function has two fixed points" |
| sync_reward_unique_of_const | definitional | r = a - b |
| sync_reward_unique_of_contraction / sync_reward_no_solution_lipschitz_one | thin | Banach fixed point quoted from Mathlib; collapses to the constant case for integer bit counts |
| delayed_reward_exists_unique | thin | course-of-values recursion theorem; holds verbatim over any type; nothing about rewards |
| sign_trilemma_tight, printed_sign_iff_fails_at_zero, derivative_nonvacuity, delayed_reward_needs_locality, delayed_reward_nonvacuous | thin | controls; all true and do their job |

## G14. VERDICT (c12): sound-but-trivial. refuted = false for the Lean statements.
- All 33 statements kernel-check, none false, none vacuous, none circular. Nothing in the file is a new result: part (i) is the sign of k(a-b), part (ii) a textbook exercise, part (iii) algebra on in-house definitions, part (iv) existence of fixed-point-free functions plus the recursion theorem.
- The INFORMAL claim fails in two places as worded:
  (iii) "three readings give different totals": not stated by `three_conventions`; false universally (S3_three_coincide_*); witnessed in the probe for two views only. Repaired by S3_three_pairwise_distinct (0, 13/12, 7/6). And two of the three readings break the paper's own prose (G7).
  (iv) "has no solution synchronously": false as a universal (S4_sync_sequence_can_be_unique; the probe's own unique_of_const). Correct strength is "need not have a solution, need not have only one". The probe's witnesses are not code lengths (G9); repaired by the two prefix-code witnesses (S4_sync_no_solution_realizable, sync_two_solutions_realizable).
- Landing advice: a short "conventions and errata" preamble, not a headline. Keep: S1_sign_full (one lemma replaces five), the differentiability iff + deriv-identically-zero + the scaled lemma, the pairwise-distinct table with the two worst-case facts of G7 beside it, the two realizable prefix-code witnesses, and the recursion theorem stated over an arbitrary type under an honest name. Drop: the nonnegativity dressing, the Banach companion (or restrict its docstring to real-valued code lengths), `literal_reading_*` / `corrected_reading_*`. Single-source `totalProgress_telescope`.

## Not checked
- Literature novelty: no search by me; arXiv:2606.11417 unfetched by me (known only through lit/prior_art.md:178-190). SICE refs 54) and 60) unfetched.
- Mathlib overlap for (ii): `exact?` and grep only; no Loogle, no search under generalised forms (discrete codomain, normed field).
- lit/formal_framework.md not re-read; the SICE "=" in eq. (1) read from pdftotext output, not from the PDF image.
- A uniqueness criterion for the synchronous equation in the integer setting: not attempted.
- Whether the frozen view is what refs 54) / 60) implement: not checked.

Files written by this skeptic (all under probes/, none named *Probe*): c12_skeptic_recompile2.out; c12_skeptic_01_checks.lean / .out (19 theorems); c12_skeptic_02_more.lean / .out (5 theorems); c12_skeptic_03_mathlib_search.lean / .out (three expected `exact?` failures); c12_skeptic_04_two_solutions.lean / .out (2 theorems).
DONE
