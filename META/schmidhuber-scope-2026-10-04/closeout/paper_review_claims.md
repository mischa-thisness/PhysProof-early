# Paper review, lens = claims against the kernel (session 917)

Subject: `META/schmidhuber-scope-2026-10-04/staging/paper/learning-curve/index.html`
(843 lines, read in full, including every SVG). Line numbers below are lines of
that file. Reviewer: Claude Opus 5.5, read-only paper reviewer. I edited nothing
except this file. I ran nothing forbidden: no `lake build`, make, git write,
emit or heartbeat. The only Lean evidence I read was the tracked source at HEAD
00d707139, the staged register
`staging/PhysProof/Foundations/Metatheory/SchmidhuberCompiled.lean` (2048 lines,
17:36), and the compile and axiom outputs already on disk.

## Verdict

**Ready with notes.** No claim in the paper is false of the mathematics. Every
one of the 105 tree names resolves, and every register count matches the staged
classifier. The defects are of four kinds:
- one wrong count (339 should be 341);
- three places where the text is stronger than the kernel statement it cites (D4, D5, D6);
- an overstated adversarial coverage (D2);
- two decision records the paper calls "recorded" that are not yet filed (D3).

The rest are low-severity precision fixes and nits. D1 to D3 must be fixed before
the paper is published. D4 to D8 should be fixed.

## Defects, with location and exact fix

Severity: **M** = medium (must fix), **L** = low (should fix), **n** = nit.

### D1 (M, count): the theorem count is 341, not 339
- **Where:** line 113, disclaimer: "339 theorems". Line 798, App. A: "339 theorem or lemma declarations".
- **Evidence:** a comment-stripped count of `theorem` and `lemma` declarations gives KolmogorovUncomputable 87, CompressionProgress 30, BayesMixture 42, CuriosityRewards 62, PrequentialProgress 51, BayesLearnerProgress 40 and ShortGapDetector 29, which is **341**.
  - The writer counted `^(theorem|lemma) ` (paper_write.md:6). That pattern misses `@[simp] theorem snd_mixJoint` (BayesMixture.lean:287) and `private theorem foldl_max_eq_or_mem` (ShortGapDetector.lean:334).
  - Both carry `assert_no_sorry` and `assert_pure_kernel`, at ShortGapDetector.lean:859 and :888 for the second.
- **Fix:** line 113, "339 theorems" → "341 theorems". Line 798, "339 theorem or lemma declarations" → "341 theorem or lemma declarations".

### D2 (M, adversarial coverage overstated): four critic-added candidates never met a skeptic
- **Where:**
  - line 113: "each the survivor of a scoping pass that set two skeptics and a critic on every candidate theorem";
  - line 194, the Fig. 1 aria-label: "each candidate passes a prober, two skeptics and a critic before seven modules land".
- **Evidence:** the critic ran after the skeptic and fidelity waves (workflow_result_run2.json logs: waves 1 to 3 are skeptics and fidelity only). It then added four compiled candidates (critic.md CP3 to CP6) that no skeptic attacked:
  - **M-A:** `fuelCost`, `KT`, `KT_isLeast`, `min_fuelCost_computable`, `fuel_aware_computable_limit_not`;
  - **M-B:** `known_joke_not_funny`, `retold_noisy_still_informative`;
  - **M-C:** `boring_iff_live_hypotheses_agree`;
  - **M-D:** `stepReward_eq_sum_counts`, `stepReward_counts_matter`.

  All four landed, and they were reviewed only in the module reviews. Register row 15 (provenInHouse) rests on M-A. The §5 theorem boxes rest on M-B and M-C. Row 47 rests on M-D.
- **Fix:**
  - line 113: replace the clause with "each implemented from candidates that a prober, two skeptics and a critic had read, plus four candidates the critic added after the skeptics had reported, which were reviewed only in the module reviews";
  - line 188, §2 item 6: after "It added four compiled candidates of its own and sketched a fifth", add "; no skeptic read these four, which were reviewed adversarially only at landing (item 7)";
  - line 194: change the aria-label to "… each of the sixteen candidates passes a prober, two skeptics and a critic …".

### D3 (M, dependency not disclosed): the two decision records cited are not filed
- **Where:**
  - line 637: "It stays open as decision `s917-inclass-expected-bayes-budget`";
  - line 703: "is recorded as open decision `s917-curiosity-agent-thesis`";
  - line 776: "It is recorded as an open decision, with its falsifier."
- **Evidence:** both exist only as staged JSON: `closeout/decision-s917-curiosity-agent-thesis.json` and `closeout/decision-s917-inclass-expected-bayes-budget.json`. `git grep` outside META finds neither id, and `JOURNAL/continuity/` has neither. The writer's list of unverified items omits them. The falsifier text at line 703 matches the staged JSON.
- **Fix:** before publishing, the main session submits both records with `scripts/session-record.py add --file …` and then runs `check --session 917`. Add both to the paper's landing dependencies, next to the register module and the Mercury repair. If they are not filed, change the three sentences to "is filed with this paper as decision …".

### D4 (L-M, value stated beyond the kernel statement): ½ log 5/9
- **Where:** line 496, §5 theorem box: "Then the expected saving is $\tfrac12 \log \tfrac59 < 0$."
- **Evidence:**
  - `saving_negative_under_truth` (CuriosityRewards.lean:1225) states only `… < 0`. The value `(1/2) log (5/9)` appears only in its docstring.
  - The component values are kernel-checked: `fairOrConst_ev` = 1/2 and `fairOrConst_predAfter` = 5/6 or 1/6.
  - My arithmetic agrees with the value: ½(log(5/3) + log(1/3)) = ½ log(5/9).
- **Fix:** "Then the expected saving is strictly negative. Its value, $\tfrac12 \log \tfrac59$, is our arithmetic from the kernel-checked evidence $\tfrac12$ and predictive probabilities $\tfrac56, \tfrac16$ (`fairOrConst_ev`, `fairOrConst_predAfter`); it is not itself a stated theorem."

### D5 (L-M, the cited landed theorem is existential): "improvements, not errors"
- **Where:** line 504, §5 theorem box. It names the noise and reveal channels and the masses 1/4 and 3/4, but cites only `infoGain_predictionGain_zero_of_const_on_support` and `expected_surprisal_and_expected_infoGain_rank_oppositely`.
- **Evidence:** the landed type (CuriosityRewards.lean:1366) is `∃ KA KB : Fin 2 → FinDist (Fin 2), H (mixJoint skewCoin KB).fst < H (mixJoint skewCoin KA).fst ∧ mutualInfo (mixJoint skewCoin KA) < mutualInfo (mixJoint skewCoin KB)`. The channels appear only in the proof term. The explicit form, with the zero, is the register bridge `error_vs_improvement`, which is not yet in the tree. The Fig. 4 caption (line 547) already says this correctly.
- **Fix:** add "`error_vs_improvement` (register module)" to the parenthesised names in the box. After the box add: "The landed theorem states the ranking existentially; the register bridge writes both channels into its type."

### D6 (L-M, one instance stated as general): "Off the class it is unbounded"
- **Where:** line 636.
- **Evidence:** `alt_total_reward_unbounded` covers one class (`twoCoins`, uniform prior) on one string (`altData`). The register exhibit C49 says "unbounded along one string".
- **Fix:** "Off the class it can be unbounded: over two coins with biases $\tfrac14, \tfrac34$ and a uniform prior, on the alternating string, the total after $2m$ steps is exactly $m \log\tfrac43$ (…)". This also restores the omitted uniform prior.

### D7 (L, hypotheses dropped): "−log w(θ) plus a KL gap"
- **Where:** line 636, "and $-\log w(\theta)$ plus a KL gap (`bayes_total_reward_le_prior_surprisal_add_kl_gap`)".
- **Evidence:** the statement (BayesLearnerProgress.lean:701) needs `0 < w θ`, full support of `k θ` and `0 < n`. The gap is `n · (KL(emp_n ‖ k θ) − KL(emp_n ‖ q_n))`, and the docstring adds that "off class the bound can grow linearly in n".
- **Fix:** "and, for any hypothesis θ of positive prior weight and full support and any $n \ge 1$, $-\log w(\theta) + n\,(\mathrm{KL}(\hat p_n\|k_\theta) - \mathrm{KL}(\hat p_n\|q_n))$ (…), a bound that off the class can grow linearly in $n$".

### D8 (L, one witness stated as general): the noisy punchline
- **Where:** line 500: "For a noisy punchline the retelling still pays something: determinism is load-bearing." The same box also drops the positive-evidence hypothesis `h : 0 < evidence w K x`.
- **Evidence:** `retold_noisy_still_informative` is a single witness: uniform prior over `swingK`, outcome 0.
- **Fix:**
  - "Let a punchline $x$ that can occur be treated deterministically …";
  - "For one noisy punchline (a kernel-checked witness) the retelling still pays something, so determinism is load-bearing."

### D9 (L, overreach): "Every uncomputability statement in the module"
- **Where:** line 421: "Every uncomputability statement in the module is derived from this one theorem."
- **Evidence:** `halting_indicator_not_upperSemicomputable` (KolmogorovUncomputable.lean:749) is a negative computability statement in the module. It is proved from Mathlib's `ComputablePred.halting_problem_not_re`, not from this theorem. The module's own diffRationale limits the claim to statements "about Kc, KcFuel and the in-tree kolmogorovComplexity".
- **Fix:** "Every uncomputability statement about `Kc`, `KcFuel` and the in-tree complexity is derived from this one theorem."

### D10 (L, precision): the provenance of the bridge bodies
- **Where:**
  - line 274: "twenty-seven bridge theorems, each restating with an explicit type a theorem that has already landed";
  - line 409: "the bridge theorems, whose bodies are proofs imported from the seven modules described in §4–§8".
- **Evidence:**
  - `predictors_are_codes` reuses the older SourceCoding.lean (`crossEntropy_coding_theorem`, `entropy_le_expected_length`).
  - `whole_vs_parts` reuses JointDistribution.lean (`rfl` on the definition, plus `mutualInfo_nonneg`).
  - `error_vs_improvement` and `surprise_vs_information` are tactic proofs inside the register. Each writes out the witness of a landed existential and re-proves it from landed lemmas (`fst_reveal`, `mutualInfo_reveal`, `H_skewCoin_lt_log_two`, …).
- **Fix:**
  - line 409: "… whose bodies reuse proofs from the seven modules and from two older in-tree files (SourceCoding.lean, JointDistribution.lean)";
  - line 274: append "(two of them, `error_vs_improvement` and `surprise_vs_information`, write out the witness of a landed existential and re-prove it from landed lemmas)".

### D11 (L, unmarked register names)
- **Where:** line 113: "Every Lean name in this document exists in the tree. The names of the register module, which lands with this paper, are marked where they appear." Three places break this:
  - the Fig. 2 row labels at lines 364–373 (`provenInHouse` … `outOfScope`, the constructors of `SchmidhuberVerdict`);
  - the Fig. 2 footer at line 404 (`schmidhuber_claims_audit`);
  - the dateline anchor at line 111 (`Foundations/Metatheory/SchmidhuberCompiled.lean`).

  None of the three is marked.
- **Fix:**
  - line 404: "schmidhuber_claims_audit (register module): …";
  - Fig. 2 caption (line 406): add "The row labels are the constructors of `SchmidhuberVerdict` (register module).";
  - line 111: "`Foundations/Metatheory/SchmidhuberCompiled.lean` (lands with this paper)".

### D12 (L, count presented next to non-matching examples): Heartbeat 686
- **Where:** lines 663–669: "Heartbeat 686 counted five of the eight mixed verdicts as cases of it". It is followed by four convention examples: c11, c09, c02 and c04.
- **Evidence:** in workflow_result_run2.json, c02 and c04 are graded **sound-but-trivial**, not mixed. In the later list, c08 is graded **sound**. The quote matches heartbeats.md:92 ("that pattern held across five of the eight 'mixed' verdicts"), but a reader will take the examples to be the five.
- **Fix:** keep the sentence and add: "The examples below are not those five: c02 and c04 were graded sound but trivial, and c08 sound." Alternatively, drop the heartbeat count, since the paper cannot re-derive it from its own examples.

### D13 (L, count): "the sixteen statements"
- **Where:** lines 116 (abstract), 175 and 261: "None of the sixteen statements was false" / "none of the sixteen statements was false".
- **Evidence:** each candidate is a family of statements. The sixteen prober files hold 512 theorem or lemma declarations (critic.md CP14 O2). The Fig. 1 caption has the right form: "every Lean statement on the list kernel-checks".
- **Fix:** "No Lean statement in the sixteen candidates was found false" (adapt the case at each site).

### D14 (L, quantifier in the abstract)
- **Where:** line 120: "holds in the learner's own prior expectation and fails under a fixed true hypothesis".
- **Evidence:** this rests on one counter-model (`saving_negative_under_truth`).
- **Fix:** "… and can fail under a fixed true hypothesis inside the prior's support (one kernel-checked counter-model)".

### D15 (L, location of a "kernel-checked" claim): the Mercury offsets
- **Where:** line 744: "These offsets were kernel-checked at the formula's scaling".
- **Evidence:** they are `example`s in `META/schmidhuber-scope-2026-10-04/staging/mercury/checks/mercury_docstring_numbers_check.lean`, whose header says "Not for landing; evidence only". Its `.out` is empty. The numbers themselves are right:
  - margin in (0.00078, 0.00079);
  - (0.00117, 0.00118), about 1.3σ;
  - (0.00177, 0.00178), about 2.0σ.
- **Fix:** "These offsets were kernel-checked at the formula's scaling, in an evidence file of the scoping directory rather than in the library".

### D16 (L, precision): the gate dry run
- **Where:** line 189: "The static integrity gates were dry-run on the merged tree."
- **Evidence:** staging/gates/SUMMARY.md shows that the 44-check dry run on the merge 998a1ea5b covered the **four first-layer modules**. The three second-layer modules ran a subset of gates on scratch copies inside their reviews (m4/m5/m6 review logs): construction-tautology, degenerate-witness, name-claim, tautology-audit, conditional-form, exfalso, module-header and yaml.
- **Fix:** "The static integrity gates were dry-run on the merged tree for the four first-layer modules; the second-layer modules went through the per-file gates during their reviews."

### D17 (n): "grade every theorem as bookkeeping, thin or content"
- **Where:** line 556.
- **Evidence:** fifteen theorems in the three modules are graded "Definitional" in their docstrings, for example `lazySchedule_final`, `discountedProgress_one`, `marginalCost_codeLen`, `lik_succ` and `altData_even`.
- **Fix:** "… as definitional, bookkeeping, thin or content".

### D18 (n, fidelity of the eq. (5) display)
- **Where:** line 554: "The long version makes this precise in its eq. (5)".
- **Evidence:** eq. (5) in arXiv v2 (src_arxiv_0812.4360v2.txt:861) is $r_{int}(t+1) = f[C(p(t),h(\le t+1)), C(p(t+1),h(\le t+1))]$ with $f$ general. The text calls $f(a,b) = a - b$ "most obvious".
- **Fix:** "… in its eq. (5), with the choice $f(a,b) = a - b$ that it calls the most obvious:".

### D19 (n, witness level): "horizon two"
- **Where:** line 669: "for every γ < 1, an eager learner strictly wins already at horizon two".
- **Evidence:** the type of `discount_reverses_for_every_gamma` is `∃ n C, …`. Horizon 2 is the proof's witness (docstring and `refine ⟨2, …⟩`).
- **Fix:** "… strictly wins on a two-step table (the witness of `discount_reverses_for_every_gamma`)".

### D20 (n): "some fifty further sentences"
- **Where:** line 171: "Around these theses the essay makes some fifty further sentences."
- **Evidence:** the register's fifty rows include the theses themselves (rows 9, 12, 13, 21 and 24).
- **Fix:** "Around these theses the essay makes many further checkable sentences; the register lists fifty claims in all, the theses included."

### D21 (n, the writer already flagged this): "read all forty-eight reports"
- **Where:** line 188.
- **Evidence:** critic.md CP1 shows that 29 reports were read on disk. The 16 skeptic reports and the c05, c07 and c16 fidelity reports were read as the structured task returns.
- **Fix:** "read all forty-eight reports (nineteen of them as the workflow's structured returns rather than the files on disk)".

### D22 (n): "at one unit of fuel"
- **Where:** line 431: "zero progress at one unit of fuel".
- **Evidence:** `interest s x = KcFuel s x − KcFuel (s+1) x`, which is progress over one fuel step and not progress at fuel 1.
- **Fix:** "zero progress over one fuel step".

## Verified as stated (no change needed)

**Module facts.**
- The seven modules total 8,879 lines.
- They contain 0 `sorry`, 0 `axiom` declarations and 0 `native_decide`.
- Every theorem carries both `assert_no_sorry` and `assert_pure_kernel`. I checked this as set equality per file, not by count. `assert_pure_kernel` permits only propext, Classical.choice and Quot.sound.
- `git log -p` over the three landing commits adds no `sorry` line, so no declaration was ever a `sorry`.
- App. B's import chain is right: BayesLearnerProgress imports PrequentialProgress and BayesMixture, PrequentialProgress imports CompressionProgress, and the staged register imports all seven modules plus SourceCoding.

**Names.**
- All 105 cited tree names resolve to declarations under `PhysProof/`.
- Every App. A name is declared in the module its row states.
- The 5 register names exist in the staged file.
- `Finset.sum_range_sub` and `Nat.Partrec.Code.fixed_point₂` exist in Mathlib, and the second is used in the module.

**Register (staged SchmidhuberCompiled.lean).**
- All 50 table verdicts match `classifySchmidhuberClaim` row by row.
- The counts are 4/1/6/16/1/0/0/1/4/17, with sum 50.
- There are 27 bridges and 50 `rfl` exhibits, each with a quotation.
- The audit "does not depend on any axioms" (register_review_evidence/axiom_trace_all_final.out).
- The lockstep check is an equality, which is stronger than the text says.
- Every anchor name in the table's anchor column appears in that row's exhibit or bridge.
- The Fig. 2 split of 11 solid and 5 dashed is right: rows 10, 18, 32, 35 and 37 have a prose outside.
- No earlier register in the tree uses "definitionalReading" or "notFormalized", so "two verdicts are new to the series" holds.

**Process counts.**
- Skeptic grades are 3/5/8, with sound = c01, c08, c15; sound-but-trivial = c02, c04, c12, c13, c14; and mixed = c03, c05, c06, c07, c09, c10, c11, c16.
- `refuted` is true on exactly c05, c11, c13 and c16.
- The draft register had provenInHouse 10 and correctedInHouse 9 (merged.md:765). The critic proposed 3 and 1 (critic.md:183).
- The critic compiled 4 candidates and sketched 1, listed 12 uncovered groups, and recompiled 16 skeptic files.
- There are 10 maps, 4 literature passes, and 5 designers with 50 slate candidates.
- Layer 1 (m1, m2, m3, m7) was reviewed twice and layer 2 (m4, m5, m6) once.

**§4.** Every theorem box matches its Lean type:
- `Kc` and `bitLen`;
- the unbounded-lower-bound form (`hunb → False`) and its two instances;
- the finder within k bits;
- `computable_finder_exists` using `encode (Code.const x)`;
- the simulation bridge and `general_interpreter_mutant_false`;
- `KcFuel` primrec, antitone and eventually equal;
- the boredom time for any `Computable₂` observer converging to `Kc`, with no antitonicity needed;
- `permanent_not_re` and `permanent_decidable_per_datum`;
- `generic_modulus_iff_computable`;
- `plateau_before_progress`;
- `fuelCost = bitLen (KcFuel t x) + bitLen t`, `KT` searching to the horizon `2^(fuelCost 0 x + 1)`, `KT_isLeast`, `min_fuelCost_computable` and `KT_one_lt_fuelCost_zero`.

The `K_not_computable` docstring still calls the full theorem an open target (KolmogorovComplexity.lean:313–315).

**§5.**
- The MI identity and `boring_iff_live_hypotheses_agree` (an iff over hypotheses of positive weight) match.
- The `[0, I(X;Θ)]` bounds match.
- `totalGain_le_prior_entropy` matches.
- `known_joke_not_funny` matches, with hdet over **all** hypotheses, as the text says.
- `reward_ladder` and `predictionGain_eq_infoGain_add_kl` match.
- `skewCoin` = (1/4, 3/4).
- The Fig. 4 bar heights (173 and 141 px at 250 px per nat) match log 2 and H(¼,¾) ≈ 0.562.
- The exact expressions are kernel lemmas: `H_uniform_eq_log_card`, `fst_reveal` and `mutualInfo_reveal`.

**§6.**
- `stepReward` is r(t+1) by definition.
- `totalProgress_eq_marginalCost_add_endpoints`, `procrastination_gap` (with `lazySchedule` as described), `discount_reverses_for_every_gamma` (any real γ < 1, nonnegative table, learning helps), `stepReward_eq_sum_counts` and `stepReward_genuine_ml` (with `0 < t`, the ML plug-in and a repeat symbol) all match.
- The dark-room bounds are (t+1)/(t+2)² and 1/(t+3), and the lifetime bracket is [log(n+1)−1, log(n+1)].
- Whole bits give 0 for t ≥ 3. The inline `example` at PrequentialProgress.lean:1312 gives 1 bit at t = 1. My arithmetic gives the whole-bit sequence 0, 1, 1, 0, 0, …, which matches the hatched values.
- "Step 4" for t = 3 matches the module's own wording at PrequentialProgress.lean:1302.
- The charged net is negative at every step, with total in [−1, 0].
- The Fig. 5 (iii) heights of 135.2, 56.6 and 31.4 px match t·lapLoss t − (t+1)·lapLoss(t+1) at 333.3 px per nat.
- The Fig. 5 (i) endpoints of 88.1 and 128.6 match.
- `alt_total_reward` equals m·log(4/3) at 2m.

**§7.**
- `hasGap_eq_gapFromPrefix2` is derived from `gapDetectorDirect_eq_hasGap`.
- The program string is confirmed by `example` at ShortGapDetector.lean:756.
- The program is fuel-sharp at 19.
- The flat counts are 19 and 102, and the rendered lengths are 19 and 102.
- `[2,1]` is off-image (`two_one_not_encoding`), and the outputs on it are 1 vs 0.
- `it_from_bit` concerns `gapDetectorUnaryAST`.

**§8.** The three sign lemmas and the derivative lemma match exactly.

**§10.**
- `isMaxOn_iff_of_alignedOn` matches the description.
- `is_implies_ought_gap` and `optimal_compressor_unrealizable` are permanent sorrys.

**§12.**
- The Measurement docstring quote is verbatim.
- `mercuryGRPrecession_matches_measured` is `|GR − 42.9799| < 0.0009`, with the 1PN value in (42.980686, 42.980687) and the margin in (0.00078, 0.00079).
- The Park abstract does not print 42.9799. β−1 is printed as −2.7 in the abstract and §5 and as −2.6 in Table 1.
- Commit 59f70646a touches the four named modules and regenerates `.references-db`.

## Not checked (outside this lens)

- Citation identifiers and the reference list.
- §11 empirical directions.
- The attribution of Lindley and Bellemare theorem numbers.
- The "factor of 1/2" quote: the arXiv pdftotext shows "21" because the superscript is lost. lit/formal_framework.md records "1/2".
- Essay quotations beyond spot checks. I did check the abstract, eq. (1) and its paragraph, S2 principles 3 and 4, S3.5, S3.13, S6 outlook (2), and ref. 21's volume 19.

## CHECKPOINT log
- started: reading README, critic, merged, paper
- milestone 1: finished resolving names.
  - All 105 tree names resolve under PhysProof/. The 5 register names resolve in the staged SchmidhuberCompiled.lean. Each App. A name is declared in the module stated.
  - Counts: 8,879 lines OK. Theorem and lemma declarations number 341, not 339; the writer missed `@[simp] theorem snd_mixJoint` and `private theorem foldl_max_eq_or_mem`.
  - The register's 50-row table matches the classifier row by row. Counts 4/1/6/16/1/0/0/1/4/17 match. I counted 27 bridges. The audit's `#print axioms` gives "does not depend on any axioms" (register_review_evidence/axiom_trace_all_final.out).
  - Section 4 statements are OK except the overreach "every uncomputability statement in the module" (halting_indicator_not_upperSemicomputable uses Mathlib's halting theorem).
- milestone 2: read the §5–§8 statements against BayesMixture, CuriosityRewards, CompressionProgress, PrequentialProgress, BayesLearnerProgress and ShortGapDetector.
  - workflow_result_run2.json confirms the skeptic tally 3/5/8 and refuted {c05, c11, c13, c16}.
  - merged.md:765 and critic.md:183 confirm the draft register's 10/9 and the critic's 3/1.
  - staging/mercury/checks confirms the Mercury offsets (as examples, not landed).
  - Defects found by this point:
    - theorem count 339→341;
    - the ½log(5/9) value is not kernel-stated;
    - the known-joke noisy control is one witness;
    - the landed type of rank_oppositely is ∃ (explicit channels only in the register bridge);
    - "off the class it is unbounded" is one instance;
    - the KL-gap upper bound drops hypotheses;
    - "every uncomputability statement" overreaches;
    - not all bridges come from the seven modules;
    - "every Lean name exists in the tree" is false for the Fig. 2 constructor labels and footer.
- milestone 3: found the coverage overclaim for critic-added candidates (D2), the unfiled decision records (D3), the heartbeat-686 example mismatch (D12), the "sixteen statements" count (D13) and the precision items D14–D22. Verified the figures' arithmetic, the inline examples, the guards (set equality) and the commit history. Wrote the final report.

DONE
