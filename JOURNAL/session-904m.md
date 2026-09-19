> **Provenance (merged s905, 2026-09-18).** This is the *Mac seat* line's session 904, written on a machine that pushed only to sourcehut (it could not reach the local Forgejo `origin`). Both lines numbered sessions 902–905 independently; in the merged history the Mac line's sessions carry an `m` suffix (this file was `JOURNAL/session-904.md` on sourcehut/main). The same-numbered file without the suffix is the other line's session.

# Session 904 — 2026-09-11 ("the polynomial haystack: what can be proved around an open question")

## Goal

A directed paper session from the Mac satellite, not a loop iteration.
Mischa asked: what is P = NP, how does PhysProof solve it, and produce all
necessary proof and experimental evidence plus a rigorous, college-legible
academic paper in HTML with canvas figures. The honest answer to the second
half is that PhysProof does not solve it and nobody has; a "proof" in either
direction would be fraud under Core Principle 5, and the honest-count
detectors exist to catch exactly that shape. The strategy going in, approved
in plan mode before any repo edit, was the shape the tree already uses for
the other Millennium problem — type the question, prove everything genuine
around it, mark the open core openly — with one deliberate difference: the
Yang-Mills open cores are registered `open` and attackable, while P ≠ NP is
registered `permanent`, because closing it in either direction is a paper
revision rather than a sorry-closure. The thesis that makes it a PhysProof paper is session 902's
`VerificationAsymmetry.lean`: checking a certificate is computable and
searching for one is not, and P versus NP is the same asymmetry with a
polynomial budget on both sides — with Baker–Gill–Solovay as the theorem
that explains why the diagonalisation which settles the unbounded case
cannot settle the bounded one. Four Lean agents in worktrees (P and NP over
Mathlib's TM2 model; the 2^k haystack; the random-3-SAT first-moment bound;
the Lloyd operation budgets), a seeded DPLL experiment written and
pre-registered off-repo while the peer window's session 903 finished, a
24-claim register-sort, a Validation module pinning the run, and the
fourteenth companion paper with the series' first `<canvas>` figures. The
session opened at 21:02 on 2026-09-10 and did its off-repo work overnight
behind the wait gate; `make session` ran at 07:11; the machine was shut
down at 07:58 with the full build already green and the gates half run.
This close-out was written by a recovery session the same evening from the
surviving tree, the transcript, and the agents' reports.

**Outcome:** 6/6 modules landed (4,087 lines of Lean), sorry-free apart
from the three designed permanent admissions; every headline theorem on
exactly `[propext, Classical.choice, Quot.sound]` and the register-sort audit
on no axioms at all; 24 claims sorted into 7 verdicts by `decide`; 20
`Measurement` records and one theorem-edged `TestablePrediction` from a
241-cell, 48,200-instance experiment whose four pre-registered predictions
went 3 held / 1 refuted (P4, reported as refuted); the paper live in the
tree with nine canvas figures and a 14-item fail-loud self-check, all green.
Full build clean: 8,747 jobs, 0 errors, twice — 07:55 before the shutdown
(the `lakebuild | full | PASS 142s` event and `.last-build-emit`) and 19:12
after it (run with `LAKE_NO_EMIT=1`, so its evidence is the build log and the
19:13 `.build-clean-stamp`, not a feed event). 0/0 sorry-db targets attacked; the Lean content is
construction, not sorry closure.

## What we proved

Four worktree agents (A–D), each seeded with statements already elaborated
in scratch under `lake env lean`, then the register-sort and the Validation
module written in the main session in parallel with them.

### Agent A — `Foundations/Complexity/PolyTime.lean` (626 lines, commit `f5a8c2e3d`)

- `DecisionProblem := List Bool → Bool`; `InP L := Nonempty
  (Turing.TM2ComputableInPolyTime id (fun b => [b]) L)` — the first use of
  Mathlib's polynomial-time TM2 predicate in PhysProof; `InNP` in the
  Arora–Barak Definition 2.1 verifier form: a polynomial `p` and a verifier
  `V ∈ P` with `L x = true ↔ ∃ u, u.length = p.eval x.length ∧ V (x ++ u) =
  true`. Certificate length is exact, not bounded, and the pair is plain
  list concatenation — a polynomial with natural coefficients is monotone,
  so the verifier can recover the split and nothing is smuggled through the
  encoding. "V ∈ P" is a clause of the definition, not a theorem, so no
  conditional-form "checking is polynomial" theorem exists to be flagged.
- `InP.toInNP` / `p_subset_np` — P ⊆ NP by `p := 0`, `V := L`, the empty
  certificate: `Polynomial.eval_zero` and `List.length_eq_zero_iff`. One
  line each.
- `p_eq_np_iff : (∀ L, InNP L → InP L) ↔ (∀ L, InP L ↔ InNP L)` and
  `PNeNP := ∃ L, InNP L ∧ ¬ InP L` with `pNeNP_iff : PNeNP ↔ ¬ (∀ L, InNP L
  → InP L)`. `PNeNP` is proved nowhere in this file (zero sorrys here); its
  permanent sorry lives in the register-sort.
- `constTrueMachine` — a two-stack `FinTM2` that pops the input until empty
  and pushes `true`; `constTrue_iter` by induction on the input via
  `Function.iterate_succ_apply`, `initList_constTrue` / `haltList_constTrue`,
  and the identity-alphabet lemmas `map_refl_invFun_in/out` stated at the
  stack element types so `rw` matches under instances transparency;
  `constTrueComputable` with `time := X + 1`; `inP_const_true`,
  `inNP_const_true`. The class is exhibited non-empty, so `InP`/`InNP` are
  not vacuous predicates. The optional machine was timeboxed in the plan
  and closed.
- 22 guarded declarations, 10 inline examples and 7 `#check`s (single steps of the machine,
  the polynomial evaluations, the concatenation split).

### Agent B — `Foundations/Complexity/BoundedVerificationAsymmetry.lean` (486 lines, commit `07df4ba64`)

- `certificate_space_card (k) : Fintype.card (List.Vector Bool k) = 2 ^ k` —
  the haystack has exactly `2^k` straws (`card_vector`).
- `np_witness_iff_vector` — the verifier-form condition is a search over
  `List.Vector Bool k`; `decidableBoundedWitness` is
  `Fintype.decidableExistsFintype`, inferred not proved — the bounded cousin
  of s902's `instDecidableFuelBoundedAgree` with certificate length in the
  role fuel played there; `bounded_search_is_finite` packages both.
- `Polynomial.eval_le_mul_pow (p) : ∃ C d, ∀ n, p.eval n ≤ C * (n + 1) ^ d`
  by `Polynomial.induction_on'`, and `Polynomial.exists_lt_two_pow (p) (M) :
  ∃ n, M < n ∧ p.eval n < 2 ^ n` from
  `tendsto_pow_const_div_const_pow_of_one_lt` with the crossing extracted by
  `eventually_gt_atTop` — two in-house helpers with no Mathlib counterpart.
- `agree_below_not_determine_growth (N) : ∃ f g, (∀ n ≤ N, f n = g n) ∧ (∃
  p, ∀ n, f n ≤ p.eval n) ∧ ∀ p, ∃ n, p.eval n < g n` — witnesses `f n = n²`
  and `g n = if n ≤ N then n² else 2^n`, disclosed in the docstring. This is
  the theorem that says why the experiment cannot bear on the question.
- `unbounded_verification_asymmetry` — reuse of s902's
  `verification_asymmetry`, so this module's register entry has an anchor.

### Agent C — `Foundations/Complexity/RandomSAT.lean` (764 lines, commit `84e3352e5`)

- The with-replacement model, exactly: `Literal n := Fin n × Bool`,
  `Clause3 n := Literal n × Literal n × Literal n`, `Formula n m := Fin m →
  Clause3 n`, `satisfies`, `Formula.Sat` (decidable by `unfold;
  infer_instance`), `satisfiable n m : Finset (Formula n m)`, `satProb n m :
  ℚ`. Counting formulas IS the probability model; this is the model the
  experiment samples as "model W".
- `card_Clause3 : card (Clause3 n) = (2n)³`; `litFalse_card` (exactly `n` of
  the `2n` literals are false under σ); `card_filter_and3` (a product
  filter's card is the product of the cards) and `falsified_card (σ) :
  (univ.filter (satisfies σ · = false)).card = n ^ 3` via
  `Finset.filter_product` on the literal product — the step the plan had
  named hardest; `satisfied_card = 7 n³`; `card_formula = ((2n)³)^m`;
  `sat_by_card (σ) = (7 n³)^m` via `Fintype.card_piFinset_const`;
  `satisfiable_card_le ≤ 2^n (7 n³)^m` by `card_biUnion_le`; and
  `satProb_le (n m) (hn : 0 < n) : satProb n m ≤ 2 ^ n * (7/8 : ℚ) ^ m` —
  Franco–Paull's first-moment bound as a counting theorem.
- The numeric cells by `norm_num` with `exponentiation.threshold` raised:
  `first_moment_n60_alpha55 : 2^60 (7/8)^330 < 85/1000`,
  `first_moment_n60_alpha6 : … (7/8)^360 < 2/1000`, and the Popper cell
  `first_moment_n60_alpha7 : 200 · 2^60 (7/8)^420 < 1/1000`.
- Literature constants as documented ℚ definitions (not Measurements, the
  s763 rule): `kkl_lower = 3.52`, `dkmp_upper = 4.4898`, `mmz_cavity =
  4.2667`, `first_moment_alpha = 5.191`; `bracket_consistent` orders them.
- `first_moment_tendsto_zero (α) (hα : log 2 / log (8/7) < α) : Tendsto (fun
  n => 2^n · (7/8)^(α n)) atTop (𝓝 0)` — `rpow_def_of_pos`, `exp_log`,
  `log_pow`, `exp_add` fold the product into `exp (n (log 2 − α log (8/7)))`,
  then `tendsto_exp_atBot.comp (atTop_mul_const_of_neg …)`.
- `first_moment_constant_bracket : 5.19 < log 2 / log (8/7) < 5.20` — six
  Taylor terms of `log (1 − 1/8)` via `Real.abs_log_sub_add_sum_range_le`,
  Mathlib's `log_two_gt_d9` / `log_two_lt_d9`, `lt_div_iff₀`, `linarith`;
  closed on the first probe.

### Agent D — `Foundations/Complexity/PhysicalSearchBudget.lean` (410 lines, commit `039472329`)

- `universeOps_lloyd2002 : ℚ := 10^120`, `universeAge_s := 4351 · 10^14`
  (13.787 Gyr × 3.15576 × 10^7 s), `laptopLifetimeOps :=
  liter_laptop.ops_per_second_ceiling * universeAge_s` reusing
  `UltimateLaptop.lean`'s Margolus–Levitin ceiling 5.4258 × 10^50 ops/s;
  `laptopLifetimeOps_eq : laptopLifetimeOps = 236076558 · 10^60`. Documented
  ℚ definitions carrying their citations, not Measurements: Lloyd prints an
  order of magnitude with no error bar and a Measurement would have to
  invent one.
- `two_pow_crossover_universe : 2^398 < 10^120 ∧ 10^120 < 2^399`,
  `brute_force_exceeds_universe (n) (hn : 399 ≤ n) : universeOps_lloyd2002 <
  2^n` (`pow_le_pow_right₀` for the tail); `two_pow_crossover_laptop : 2^227
  < laptopLifetimeOps < 2^228`, `brute_force_exceeds_laptop_lifetime` for
  `228 ≤ n`; `sqrt_search_exceeds_universe` for `798 ≤ n` (Grover-speed
  search over `2^(n/2)` still leaves the universe; BBBV optimality stays
  prose). Exact arithmetic on cited constants — nothing here is a theorem of
  physics, and the module says so.

### Main session — `Foundations/Metatheory/PvsNPCompiled.lean` (887 lines)

- `inductive PvsNPClaim` (24 constructors, each docstring a citation),
  `inductive PvsNPVerdict` (provenInHouse · citedTheorem ·
  empiricallyAnchored · selfMeasured · openProblem · permanentGap ·
  outOfScope), `classifyPvsNPClaim`, 24 `*_verdict := rfl` exhibits, and
  `pvsnp_claims_audit` — **11 · 5 · 1 · 2 · 2 · 1 · 2** by `refine ⟨…⟩ <;>
  decide`, which `#print axioms` reports as depending on no axioms at all.
  The classifier is a tautology of construction and the module doc says so;
  the content is the citations, the eleven bridge theorems, and the three
  sorrys with their CANDOR paragraphs.
- Eleven bridge theorems by reuse, each a genuine proof imported from
  `Foundations/Complexity/`: `p_within_np`, `p_eq_np_iff_np_within_p`,
  `unbounded_needle_and_haystack`, `polynomial_haystack_is_finite`,
  `finite_table_does_not_fix_growth`, `every_polynomial_falls_below_two_pow`,
  `one_clause_in_eight_is_falsified`, `first_moment_bound_holds`,
  `first_moment_threshold_bracketed`, `brute_force_leaves_the_universe`,
  `brute_force_leaves_the_laptop`.
- `pvsnpPermanentGaps : List String` with the lockstep `example` (openProblem
  + permanentGap count = gap-list length, by `decide`), so the classifier and
  the sorry inventory cannot drift apart silently.
- The three permanent sorrys (5-part docstrings; `HONEST_OPEN_GAP` marker
  within six lines): `p_ne_np_open : PNeNP` (line 708) — the conjecture
  itself over Mathlib's TM2 model, whose CANDOR says, for the first time in
  this repository, that the literal Prop is **not** degenerately provable;
  `three_sat_threshold_constant_open` (line 737) — a threshold constant for
  the with-replacement 3-SAT model, not degenerately provable either;
  `physical_np_hardness_open` (line 776) — Aaronson's principle, the
  ordinary degenerate case (`Realizable := (∀ L, M.solvesPoly L ↔ InP L)`
  closes it), because the vocabulary cannot express physical
  realisability. Registered `permanent` with tags
  `honest-open-gap` / `paper-admission` / `permanent-by-design` / `p-vs-np`;
  `make admission-tags` clean both directions.

### Main session — `Validation/SATHardnessTest.lean` (914 lines)

- 20 `Measurement` records from `.sat-hardness.json` (seed 20260910, model
  W, 200 instances per cell, commit `7bbb94daf`), every one
  `Dimension.dimensionless` with the convention written in the module doc:
  five exact counts (`sat3_sat_count_n60_a30/a426/a55/a60/a70` = 200 / 94 /
  0 / 0 / 0, `uncertainty := 0`); two fractions (`sat3_sat_fraction_n60_a426`
  = 0.47 ± 0.071 at 2σ; `sat3_sat_fraction_n60_a55` = 3/400 ± 3/400, the
  rule-of-three interval [0, 0.015]); five median decision counts with the
  distribution-free order-statistic 95 % CI (α = 3.0 / 4.26 / 5.5 / 6.0 /
  7.0 → 11 ± 1 / 55 ± 10 / 39 ± 4 / 30 ± 3 / 20 ± 1); three median
  literal-evaluation counts ("visits": 26,836.5 ± 860 / 206,344 ± 41,000 /
  139,789.5 ± 12,000 at α = 3.0 / 4.26 / 6.0); the median propagation count
  974 ± 200 at α = 4.26; three crossovers `sat3_alpha_half_n20/n60/n100` =
  4.5818 ± 0.082 / 4.2375 ± 0.038 / 4.2525 ± 0.053; and the scaling slope
  `sat3_scaling_slope_w` = 0.0778 ± 0.0034 bits of median decisions per
  variable at α = 4.26.
- `Sat3FirstMomentN60Test` — the one cell a theorem reaches: a
  `TestablePrediction` with `theoreticalBound := Set.Icc 0 (85/1000)`,
  `sat3FirstMomentN60Test_consistent` (the [0, 0.015] window sits inside it
  via `Measurement.consistentWith_Icc`), and `sat3_bound_edge_is_theorem_backed :
  satProb 60 330 ≤ 85/1000` discharged from `satProb_le` and
  `first_moment_n60_alpha55`. The lower edge is a construction floor and
  says so.
- The Popper cell: `sat3_expected_count_tiny : 200 · 2^60 (7/8)^420 <
  1/1000`, `sat3_markov_falsifier`, `sat3_popper_cell_observed_zero`
  (`rfl` on the count).
- Easy–hard–easy: `sat3_easy_hard_easy_n60` — the α = 4.26 median (55 ± 10)
  is disjoint from both α = 3.0 (11 ± 1) and α = 6.0 (30 ± 3), twice via
  `Measurement.disjointFrom_of_upper_lt_lower`; `sat3_unsat_side_harder`,
  `sat3_unsat_side_decreases` (39 → 30 → 20 along α = 5.5, 6.0, 7.0),
  `sat3_easy_hard_easy_visits_n60` on the like-for-like unit,
  `sat3_falsifies_no_peak (T) (hT : T → median₄.₂₆ ≤ median₃.₀) : ¬ T`, and
  `sat3_a426_straddles_half`.
- Search versus verification: `sat3_verify_n60_a426 : sat3_verifyCost 256 =
  768` (3m literal evaluations). P4 was registered on unit **propagations**
  — "median propagations ≥ 100 × 3m" — and is refuted by
  `sat3_p4_refuted_on_propagations` (974 ± 200 against the 76,800 the
  prediction needed); `sat3_p4_refuted_on_decisions` refutes it by a wider
  margin on branch decisions (65 < 768). Both stay on the record as refuted; `sat3_search_exceeds_verify_100x` on the like-for-like unit and
  `sat3_visits_ratio_bracket` (215 × – 323 ×), added after the pilot and
  before the full run, disclosed as descriptive.
- Finite-size behaviour recorded, never tested against the asymptotic
  bracket: `sat3_crossover_drifts_down` (4.58 at n = 20 to 4.24 at n = 60),
  `sat3_crossover_flattens` (60 → 100 within uncertainty),
  `sat3_slope_positive`, `sat3_doubling_between_12_and_14` (median
  decisions double every 12–14 variables at α = 4.26 over n = 20…100).
- `satHardnessAnchoringScope` — exactly three entries (PROVED / MEASURED /
  NOT CLAIMED) with the `.length = 3 := rfl` fence; NOT CLAIMED names
  `agree_below_not_determine_growth` as the reason.

### The experiment — `scripts/sat-hardness.py` (723 lines, stdlib only)

Two seeded generators (W with replacement, exactly the Lean model; D with
three distinct variables, the literature model), DPLL with unit propagation
and pure-literal elimination branching on the most frequent variable,
counters for decisions / propagations / conflicts / literal evaluations, a
verifier counting literal evaluations, order-statistic median CIs, binomial
2σ with the rule of three at zero, a bootstrap scaling fit, `--self-test`
(determinism, DPLL against brute force on 300 instances per model at n ≤ 10, a hand-written SAT and UNSAT pair, the verifier's 3m cost, the
first-moment sanity cell; 0 failures), and `make sat-hardness`. The
in-session rerun (581 s on 6 workers) reproduced the summary pins byte for
byte; `.sat-hardness.json` (380 KB, 241 cells) and
`reports/sat-hardness-20260911.md` are tracked. Pre-registered in the
docstring before the run: P1 easy–hard–easy (held), P2 the theorem-backed
cell (held), P3 the Popper cell (held, 0 of 200), P4 median propagations ≥
100 × the 3m verification cost (refuted; the docstring's own post-pilot note,
added before the full run, predicted the refutation).

### The paper — `Papers/p-vs-np/index.html` (187 KB) + `README.md` + `refs.bib` (67 entries)

*The Polynomial Haystack, Compiled*: 13 sections and three appendices on
the s902 skeleton — the question in one page, definitions textbook-and-
kernel side by side, what is known, the three barriers, the bounded
asymmetry, physics (extended Church–Turing, Aaronson 2005, Lloyd budgets,
Shor/BBBV), random 3-SAT theory, the experiment, the register-sort,
self-measurement and the specimen, three admissions, where the analogies
break, what the paper does not claim; Appendix A Lean inventory, B
reproduction, C experiment tables. Nine `<canvas>` figures drawn by inline
JavaScript from the embedded run summary with tier labels (KERNEL-CHECKED /
MEASURED / COMPUTED / ILLUSTRATION), nine plain-language boxes with
confidence, three gap boxes, and a fail-loud self-check strip that compares
the embedded data against `PVSNP_LEAN_PINS` (copied from the Validation
file's rationals) and recomputes the crossover inequalities in BigInt: 14
of 14 green, 9 of 9 canvases painted, 0 console errors, verified by
puppeteer both before and after the shutdown. The specimen section reads
arXiv:2606.03194 (a June-2026 "Lean 4 machine-verified proof of P = NP")
from its own §10.3 axiom inventory — six literature results as axioms,
Cook's and Karp's theorems among them, class definitions not printed — and
says only what the preprint's own report says its kernel certified, and what
nothing in that report certifies.

### Registration (sub-agent, 20 files)

`scripts/bundle-p-vs-np-paper.js` → `dashboard/src/assets/p-vs-np-paper.js`
(197,736 bytes, idempotent, 0 Google-Fonts links, 9 canvases); the
`/p-vs-np` route in `dashboard/src/index.js`; `PP_PAPERS`, `SITE_PAGES`,
three glossary terms (`p-vs-np`, `np-completeness`, `phase-transition`) and
a Session 904 card; `check-glossary-coverage.py`, `paper-manifests.py`
(regenerated `.paper-manifests.json` and `.module-import-graph.json`, 429 →
436 modules), `lei-audit.py`, `tests/dashboard-mobile-audit.js`, the
`papers-index` skill, `Papers/README.md`, `docs/POST-PUBLICATION-PLAN.md`,
`CLAUDE.md` (fourteen papers), `docs/ARCHITECTURE.md` (the `Complexity/`
block). Its checks: validate-dashboard-js, esbuild, glossary-coverage
`--gate`, paper-manifests self-test 5/5, dashboard-smoke, lei-audit
self-test, and a local wrangler serve of `/p-vs-np` → 200 with the masthead,
nine canvases and the lean-refs injection.

## What we advanced but didn't complete

- **The paper's assembly pipeline is gone.** The parts
  (`part1…part4-refs.html`), `figs.js`, `assemble.py`, `pins.json`,
  `data-compact.json` and the puppeteer `render.cjs` lived only in the
  session scratch directory under `/private/tmp`, which macOS clears on
  reboot. The assembled `index.html` is self-contained and survived, so the
  paper is complete; a V1.1 must either edit `index.html` in place or rebuild
  the split-source pipeline (about a day of work; the assembled file is the
  spec). A 40-line replacement render script exists in the recovery
  session's scratchpad and is trivial to recreate.
- **`make integrity` on this machine.** Every check that ran passed;
  `envcheck` (lean4checker environment replay) hit its 900 s TIMEOUT as it
  does on the 18 GB satellite and took the umbrella target red, so the
  checks scheduled after it were run individually. Not verified here is not
  verified-and-broken; the replay runs on legion-cachy.
- **`tests/dashboard-mobile-audit.js`** was not run: both of its modes need
  a wrangler dev server plus live production `/api` data over the network,
  so it is not an offline gate. The canvas-paint check it would have made
  was done by puppeteer directly.
- **Build-queue items the paper names and does not deliver**: SAT ∈ NP at
  the TM2 level (`Foundations/Complexity/SATInNP.lean`, ~800 LOC, a TM2 CNF
  evaluator); Cook–Levin (`CookLevin.lean`, ~8 k LOC, model Balbach's
  Isabelle AFP entry); the time hierarchy theorem (~3 k LOC); closure of the
  class P under composition and complement (Mathlib's
  `TM2ComputableInPolyTime.comp` is `proof_wanted`). All cited, none
  formalised, each disclosed in the paper's §13.
- **The live deploy and the sourcehut push** were pending at the shutdown and
  are still pending as this journal is written; nothing is committed yet
  (`HEAD` = `7bbb94daf`, session 903's commit). A post-close-out addendum
  records the commit, the push and the live verification once they happen.

## What worked / what didn't

- **Probe-then-promote at scale worked.** Every headline statement of the
  four Complexity modules was elaborated in scratch before the agents were
  dispatched (three compile rounds; the only real failures were `rw` under
  instances transparency and the exponentiation threshold), so the agents
  spent their tokens on the house wrapper — headers, docstrings, inline
  tests, guards — and each landed clean in 13–18 minutes. Zero unplanned
  sorrys, zero post-mortems.
- **Off-repo work behind the wait gate worked.** The experiment script, the
  full grid run, the paper draft and its render check were all done in
  scratch overnight while session 903 held the repo, so the in-repo
  session was a 47-minute landing. The same choice is what the shutdown
  then punished: everything in scratch that had not been copied into the
  tree was lost. Deliverables had been copied; the pipeline had not.
- **`exponentiation.threshold` fails silently.** Lean 4.30's default (256)
  stops `norm_num` from evaluating `7^330` and `2^398`: the goal survives
  with the power intact and no message names the cause. `set_option
  exponentiation.threshold 1000 in` lifts the guard and assumes nothing;
  three RandomSAT cells and both Lloyd crossovers needed it. Now
  `docs/GOTCHAS.md` item 14.
- **P4 was refuted by its own units.** The pre-registration compared branch
  unit propagations with literal evaluations (verification), a category
  error visible only once the pilot printed both columns. The refutations
  stay on the record as `sat3_p4_refuted_on_propagations` and
  `sat3_p4_refuted_on_decisions`; the like-for-like ratio (215–323 ×) is
  reported as descriptive and dated after the pilot. The lesson is about
  specification, not search: the fifth of five STATED defects found in my own
  prior work this session against zero PROVED ones (pexp-899-01, recorded
  1.0 — the other four were the README's two non-existent Lean names, the
  task list's "heartbeat 647", the paper-manifests row reading 0 sorrys
  before the scan, and `start-daemons.sh` reading `/proc/<pid>/cmdline`).
- **What didn't:** the shutdown itself, at 07:58 with `make integrity` and
  the honesty batch mid-run; the task list still said "heartbeat 647" (903's
  number — 904's is 648); and the paper-manifests asset had been generated
  before the sorry scan, so the p-vs-np row showed 0 sorrys until it was
  regenerated at close-out.
- **Rejected alternatives:** proving Cook–Levin (a build-queue item, not a
  session); stating any theorem in model D, whose first-moment constant is
  not the model-exact 5.19 (all theorems are about model W, and every
  Measurement is taken from W; D feeds one literature-comparison figure,
  labelled); a "certificate checking is in P" theorem (it is a clause of the
  definition; as a theorem it would be conditional-form); testing the
  measured crossover against the asymptotic bracket [3.52, 4.4898] (a
  finite-n crossover is not the threshold, and the theorem
  `agree_below_not_determine_growth` is in the tree to say why — a
  consistency theorem would have been a fabricated test); `decide` on
  `satProb` (the Pi-type `univ` does not reduce and `native_decide` is
  banned); a 0-count *interval* for the Popper cell (the design review named
  it a detector trap; the exact count is recorded instead).

## Proof patterns discovered

- Make the random model a product type so counts are literal cubes: with
  `Clause3 n = Literal n × Literal n × Literal n`, the falsified-clause count
  is `Finset.filter_product` twice (inside `card_filter_and3`), and the
  formula count is `Fintype.card_piFinset_const`; the union bound is
  `Finset.card_biUnion_le` with `Finset.sum_const`. The with-replacement
  choice is what makes the 1/8 exact.
- Big rational powers close by `norm_num` once `set_option
  exponentiation.threshold 1000 in` is placed on the declaration; `7^420`
  (355 digits) is fine, and the option is a guard on evaluation, not an
  axiom.
- A log-ratio bracket from a Taylor tail: `Real.abs_log_sub_add_sum_range_le
  (x := 1/8) 6` brackets `log (7/8)` to six terms, `Real.log_two_gt_d9` /
  `Real.log_two_lt_d9` bracket the numerator, then `lt_div_iff₀` /
  `div_lt_iff₀` and `linarith` give both sides of `5.19 < log 2 / log (8/7)
  < 5.20`.
- Vanishing of `a^n b^(α n)`: rewrite each factor through `Real.rpow_def_of_pos`
  and `Real.exp_log`, fold with `Real.exp_add` and `Real.log_pow` into
  `exp (n · c)` with `c < 0`, and finish with `Real.tendsto_exp_atBot.comp
  (Filter.Tendsto.atTop_mul_const_of_neg …)`.
- Every polynomial below `2^n`, with the crossing past any `M`:
  `Polynomial.induction_on'` gives `p.eval n ≤ C (n+1)^d`,
  `tendsto_pow_const_div_const_pow_of_one_lt` gives `n^d / 2^n → 0`, and
  `Filter.eventually_gt_atTop` extracts a witness beyond `M`.
- TM2 machine run lemmas: state the identity-alphabet equalities at the
  stack element types (not at `Γ k` generically) so `rw` fires under
  instances transparency, and iterate the step function with
  `Function.iterate_succ_apply` by induction on the input list.
- A `TestablePrediction` whose upper edge is a theorem: set the bound to
  `Set.Icc 0 c` with `c` the kernel-checked first-moment number, prove
  consistency with `Measurement.consistentWith_Icc`, and add a separate theorem
  tying the edge to `satProb_le` so the bound is not a number the measurement
  chose.
- Pre-register predictions in the script's docstring before the run, and
  when one is refuted keep it as its own theorem (`sat3_p4_refuted_on_decisions`)
  beside the statement that survives on the corrected unit, dated after the
  pilot.
- The register-sort omnibus over 24 constructors closes by `refine ⟨…⟩ <;>
  decide` with no axioms at all, and a lockstep `example` between the
  verdict counts and the gap list keeps the classifier honest about its own
  sorry inventory.

## Difficulty calibration

No pre-existing sorry was touched. Ratings are for the six module targets as
planned versus as landed, plus the experiment's own prediction:

- `PolyTime` (core + optional machine): rated EASY core + MEDIUM-HARD machine
  (~190 lines), actually MEDIUM — the machine closed, but only after the
  identity-alphabet lemmas were restated at the stack element types; 626
  lines including docs and 10 inline tests.
- `BoundedVerificationAsymmetry`: rated MEDIUM (~120 lines), actually
  EASY-MEDIUM — both in-house polynomial lemmas closed on the first probe;
  the size (486) is docs and negative controls.
- `RandomSAT`: rated MEDIUM-HARD (~240 lines), actually MEDIUM —
  `falsified_card`, the predicted hardest step, fell to `Finset.filter_product`;
  the friction was tooling (the exponentiation threshold), not mathematics;
  764 lines.
- `PhysicalSearchBudget`: rated EASY (~70 lines), actually EASY — 410 lines,
  nearly all documentation; the crossovers needed the threshold.
- `PvsNPCompiled`: rated MEDIUM (~500 lines), actually EASY — compiled first
  time against the agents' real names, as `TegmarkIPAM` did in s902; 887
  lines.
- `SATHardnessTest`: rated EASY (~200 lines), actually EASY-MEDIUM — 914
  lines; the cost was uncertainty hygiene (2 s.f. half-widths, rule of three,
  crossover brackets), not proofs.
- P4 (median propagations ≥ 100 × the 3m verification cost): predicted to
  hold, actually refuted — the prediction was made in the wrong unit, and the
  script's own post-pilot note said so before the full run.

## Literature

**P, NP and the question** — S. A. Cook, "The complexity of theorem-proving
procedures", *Proc. 3rd ACM STOC* (1971) 151–158,
[doi:10.1145/800157.805047](https://doi.org/10.1145/800157.805047); L. A.
Levin, *Problemy Peredachi Informatsii* 9(3) (1973) 115–116; R. M. Karp,
"Reducibility among combinatorial problems" (1972); K. Gödel, letter to von
Neumann, 20 March 1956 (*Collected Works* V); S. Cook, *The P versus NP
problem*, Clay Mathematics Institute (2000). Our P and NP follow Arora &
Barak, *Computational Complexity* (2009), Definition 2.1, over Mathlib's
`Turing.TM2ComputableInPolyTime` (Carneiro's TM2). Textbooks state P ⊆ NP in
one line; Lean forced the exact-length certificate clause and the
concatenation convention to be chosen so that the verifier can recover the
split — the definitional decision the textbook proof hides inside "the
pair ⟨x, u⟩".

**Why it is open** — T. Baker, J. Gill, R. Solovay, "Relativizations of the
P =? NP question", *SIAM J. Comput.* 4(4) (1975) 431–442,
[doi:10.1137/0204037](https://doi.org/10.1137/0204037); A. A. Razborov, S.
Rudich, "Natural proofs", *JCSS* 55(1) (1997) 24–35,
[doi:10.1006/jcss.1997.1494](https://doi.org/10.1006/jcss.1997.1494); S.
Aaronson, A. Wigderson, "Algebrization", *ACM TOCT* 1(1) (2009),
[doi:10.1145/1490270.1490272](https://doi.org/10.1145/1490270.1490272). The
barriers stay in the paper's prose and out of the register: the honest
audit lists only what has a Lean anchor. The current frontier is R. R.
Williams, "Simulating time with square-root space", *Proc. 57th ACM STOC*
(2025), [doi:10.1145/3717823.3718225](https://doi.org/10.1145/3717823.3718225),
[arXiv:2502.17779](https://arxiv.org/abs/2502.17779) — TIME[t] ⊆
SPACE[O(√(t log t))] via Cook–Mertz tree evaluation — cited as the state of
the art, not formalised.

**Random 3-SAT** — J. Franco, M. Paull, *Discrete Appl. Math.* 5 (1983) 77
(the first-moment bound; ours is the same union bound as an exact count on a
finite type, and Lean forced the with-replacement model in which the
falsified fraction is exactly 1/8); D. Mitchell, B. Selman, H. Levesque,
AAAI-92; S. Kirkpatrick, B. Selman, *Science* 264 (1994) 1297,
[doi:10.1126/science.264.5163.1297](https://doi.org/10.1126/science.264.5163.1297)
(easy–hard–easy and the finite-size scaling our crossovers reproduce
descriptively: 4.58 → 4.24 → 4.25 at n = 20, 60, 100); E. Friedgut, *J.
Amer. Math. Soc.* 12 (1999) 1017,
[doi:10.1090/S0894-0347-99-00305-7](https://doi.org/10.1090/S0894-0347-99-00305-7)
(sharpness; whether the sequence converges is the second permanent sorry);
M. Mézard, G. Parisi, R. Zecchina, *Science* 297 (2002) 812,
[doi:10.1126/science.1073287](https://doi.org/10.1126/science.1073287) and
S. Mertens, M. Mézard, R. Zecchina, *RSA* 28 (2006) 340 (the cavity 4.2667,
out of scope as non-rigorous); M. T. Hajiaghayi, G. B. Sorkin,
arXiv:math/0310193 and A. C. Kaporis, L. M. Kirousis, E. G. Lalas, *RSA* 28
(2006) 444 (3.52); J. Díaz, L. Kirousis, D. Mitsche, X. Pérez-Giménez,
*Theoret. Comput. Sci.* 410 (2009) 2920 (4.4898); J. Ding, A. Sly, N. Sun,
"Proof of the satisfiability conjecture for large k", *Ann. Math.* 196(1)
(2022) 1–388,
[doi:10.4007/annals.2022.196.1.1](https://doi.org/10.4007/annals.2022.196.1.1),
[arXiv:1411.0650](https://arxiv.org/abs/1411.0650) (the constant for all
k ≥ k₀; k = 3 open). The bracket 5.19 < log 2 / log (8/7) < 5.20 is
numerics in every source; here it is six Taylor terms and Mathlib's
`log_two` bounds.

**Physics of the budget** — S. Lloyd, *Nature* 406 (2000) 1047,
[doi:10.1038/35023282](https://doi.org/10.1038/35023282) and *Phys. Rev.
Lett.* 88 (2002) 237901,
[doi:10.1103/PhysRevLett.88.237901](https://doi.org/10.1103/PhysRevLett.88.237901);
N. Margolus, L. B. Levitin, *Physica D* 120 (1998) 188; S. Aaronson,
"NP-complete problems and physical reality", *SIGACT News* 36(1) (2005)
30–52, [doi:10.1145/1052796.1052804](https://doi.org/10.1145/1052796.1052804)
(the principle behind the third permanent sorry); C. H. Bennett, E.
Bernstein, G. Brassard, U. Vazirani, *SIAM J. Comput.* 26 (1997) 1510,
[doi:10.1137/S0097539796300933](https://doi.org/10.1137/S0097539796300933)
(Grover optimality, cited; the `2^(n/2)` crossover is arithmetic). Lloyd's
figures are order-of-magnitude; our crossovers are exact inequalities on the
quoted constants and claim nothing about physics.

**Mechanised complexity theory** — F. J. Balbach, *The Cook-Levin Theorem*,
Archive of Formal Proofs (2023); L. Gäher, F. Kunze, "Mechanising
complexity theory: the Cook-Levin theorem in Coq", ITP 2021; P. Senellart,
*descriptive-complexity* (Lean 4, 2026); mathlib4 issue #35366 (step
counting and P/NP for TM1). And the specimen: T. S. Arthanari, "Lean 4
machine-verified proof of P = NP via the pedigree polytope membership
problem", [arXiv:2606.03194](https://arxiv.org/abs/2606.03194) (2 June
2026; code at github.com/TiruArt/Pedigree-Polytopes-Lean4) — quoted and
cited for what its own §10.3 says it assumes; no position on the
mathematics.

## Formalization insights

**(a) What Lean forced us to be more precise about:**

- **The certificate length is exact, and the pair is concatenation.** With
  `u.length = p.eval x.length` and `V (x ++ u)`, the verifier recovers `x`
  because `k ↦ k + p k` is injective for a polynomial over ℕ; with a
  bounded length or a pairing function the definition would quietly grant
  the verifier a separator. Arora–Barak write ⟨x, u⟩ and never say which.
- **"V ∈ P" is a clause, not a theorem.** Any theorem "checking a
  certificate is polynomial-time" would take that clause as a hypothesis
  and hand it back — precisely the conditional-form shape `make
  conditional-form` exists to catch. The definition owns it.
- **The model is the theorem.** Only in the with-replacement model is a
  clause falsified by exactly one assignment in eight; the literature's
  distinct-variable model has `8 · C(n,3)` clauses and a different exact
  count. The 5.19 constant is model-exact for W and only asymptotically the
  same for D; the second permanent sorry states the threshold for W, and
  the equivalence with D is cited, not proved.
- **`exponentiation.threshold` is an evaluation guard, not an axiom.** Raising
  it changes what the elaborator is willing to compute, not what is true,
  and `#print axioms` on the crossovers is unchanged.
- **Permanent sorrys cannot live in `Validation/`.** The benchmark extractor
  flips a file's `sorry_free` flag on any sorry, so the three admissions
  sit in `Metatheory/` and the Validation module references
  `PvsNPCompiled` by name only.
- **The CANDOR inversion.** Every permanent sorry since s646 has said its
  literal Prop closes with a degenerate witness. `PNeNP` over TM2 does not:
  it *is* the conjecture up to the cited model-robustness theorem, and so
  does `three_sat_threshold_constant_open` beside it — two of the three new
  markers mean what a reader assumes, which is the first time any permanent
  sorry here has. (`physical_np_hardness_open` is the ordinary degenerate
  case.)

**(b) What was surprising:**

- The register-sort audit depends on **no axioms** — not even `propext` —
  because `decide` on a 24-constructor enumeration is pure computation;
  every bridge theorem beside it needs the standard three.
- The measured crossover drifts *down* with n (4.58 → 4.24) and then
  flattens (4.25 at n = 100), the direction Kirkpatrick–Selman's
  finite-size scaling predicts, with both large-n values consistent with the
  cavity 4.2667 within 2σ; and the DPLL median peaks slightly *past* the
  crossover (69 decisions at α = 4.5 versus 55 at 4.26), because the
  satisfiable half of the threshold cell is cheap.
- A prediction registered in good faith was wrong in its units, and the
  honest record of that is a theorem with "refuted" in its name.
- The preprint claiming a machine-verified P = NP is, read through this
  repository's detectors, an `axiom-discharged` closure at best: by its own
  §10.3 inventory its kernel certified that `P_equals_NP` follows from six
  typed axioms, and nothing in that report certifies the typing. (This
  session did not build the preprint's code; the reading is of its own text.)
  It is a specimen of s902's thesis — the checker certifies the proof,
  nothing certifies the spec — that was published three months *before* the
  paper stating that thesis and found eight days after it.

## In plain language

A certificate is a note that says "here is the answer, check it". Checking a
note for a puzzle with n yes/no unknowns costs a glance — one pass over the
rules, a few hundred reads. Finding the note by brute force means opening
every straw in a haystack that has exactly 2^k straws, and this session
proved, in the kernel, that the haystack is that size and no smaller, that
looking through it always finishes, that every polynomial budget is
eventually smaller than it, and that a haystack of 399 straws-worth of
unknowns is bigger than every operation the universe has performed since
the big bang on Lloyd's count. It also proved the one elementary fact about
random puzzles — each rule eliminates exactly one arrangement in eight, so
past 5.19 rules per unknown almost no puzzle has a solution at all — and
then ran 48,200 random puzzles on this laptop to watch the hard region form
where theory says it should. What it did not prove, and says so in a sorry
with its own docstring, is whether some clever reader could always find the
note without opening the straws. And it proved that no finite table of
timings can answer that: two search costs can agree on every puzzle up to
size N and then part company forever.

Analogy confidence: 84/100
Breaks down where: "opening every straw" is exhaustive search over
certificates, which is only one search strategy; P versus NP asks about
every polynomial-time strategy at once, and the haystack picture says
nothing about the ones that never open a straw.

## How this connects to the mass gap

The tree now types both Millennium problems it touches the same way. The
Clay Yang-Mills statement is a specification — `HasMassGapB`, the Wightman
axioms, the spectral road — with its open core marked as an
`_unconditional` sorry; P versus NP is now `PNeNP`, a Prop over Mathlib's
machine model, with its open core marked as `p_ne_np_open`. In both the
honest content is what stands around the marker: for Yang-Mills the
constructive layers of the charter, for P versus NP the haystack count, the
first-moment bound, the physical budgets and the experiment, each
kernel-checked and each explicit about what it is not. The It-from-Bit
angle is the same as s903's: `it_from_bit` decides a physical yes/no under a
stated fuel on stated inputs, `BFFuelBoundedMeets` names what such a
certificate certifies, and `bounded_search_is_finite` is the certificate
count that makes the bounded question a question at all. The lattice
mass-gap decision of `it_from_bit` is NP-*shaped* in the informal sense — a
certificate the kernel checks under a stated budget — but no `InNP` instance
exists for it: the only inhabitant of either class in the tree is
`constTrueMachine`, and even SAT ∈ NP at the machine level is a build-queue
item. Whether the continuum statement admits a certificate at all is the
constructive road. s902 measured that eighteen
per cent of this repository's kernel-accepted closures are spec failures;
this session added a specimen from outside the repository of what a
spec-level failure looks like when the spec is P = NP itself.

## What should happen next

1. **road-001 U3a, from s903 W2's plan**
   (`PhysProof/Analysis/UnboundedOperator/DyadicAveragedSampling.lean`, new):
   the two kill-predictions as counterexample theorems first (midpoint at an
   odd level = left endpoint at the next even level; the offset-α family
   against a Dirac at 0), then the cell-averaged approximant `𝔼[f | 𝒟ₙ]` on
   the dyadic filtration and its L² convergence for bounded measurable `f`
   against a finite measure from `Mathlib/Probability/Martingale/Convergence.lean`.
   HARD, ~250 lines; run it first and alone. Unchanged by this session, which
   was a directed paper track.
2. **The bitmap instance** (`FuelBoundedAgreeBF.lean`): `gapDetectorBitmap_correct`
   as a `BFFuelBoundedMeets` instance with `encodeBitmap`. EASY, ~40 lines.
3. **SAT ∈ NP at the machine level** (`Foundations/Complexity/SATInNP.lean`,
   new): a TM2 evaluator for a CNF encoding with a polynomial time bound, so
   that `InNP` has a natural inhabitant beyond `constTrueMachine`. MEDIUM-HARD,
   ~800 lines; the risk is the TM2 step-count bookkeeping, for which
   `constTrue_iter` is the only in-house precedent.
4. **Closure of P under composition** — Mathlib's `TM2ComputableInPolyTime.comp`
   is `proof_wanted`; build it in-house (charter policy) so the class has
   the closure properties the paper's §13 currently declines to claim.
   MEDIUM-HARD, ~400 lines.
5. **Rebuild the paper's split-source pipeline** from the assembled
   `index.html` before any V1.1 revision, and copy every off-repo artifact
   into the tree the moment it exists (memory: `interrupted-session-recovery`).
6. **After the next `make honesty`**, re-read the certificate-corpus
   self-measurement (557/657) quoted in the paper's §10 against the new
   count and record the drift, as s902's `physproof_falsifies_free_spec`
   contract requires.

### Previous predictions

- `DyadicAveragedSampling` (s903): predicted HARD, ~250 lines — not attempted;
  this was a directed paper track by Mischa's instruction, so the prediction
  is not scored.
- `gapDetectorBitmap` meets instance (s903): predicted EASY, ~40 lines — not
  attempted, not scored.

### Predictions for next session

- `DyadicAveragedSampling` (new file): HARD — counterexample theorems for
  midpoint and offset-α first (~80 lines, EASY), then the averaged rule's L²
  convergence (~170 lines); key risk is matching the primitive's measure
  family to Mathlib's `condExp` hypotheses.
- `SATInNP` (new file): MEDIUM-HARD, ~800 lines; key risk is the TM2
  step-count arithmetic, which the plan should probe in scratch first as
  this session did.
- `gapDetectorBitmap` meets instance: EASY, ~40 lines, no risk.

## Open questions

- Are the with-replacement (W) and distinct-variable (D) thresholds equal
  for k = 3? Degenerate clauses (a repeated variable, or a literal beside its
  negation) occur with probability ~3/n per clause, so the models should
  agree asymptotically, but at n = 20 the measured satisfiable fractions at
  α = 4.26 differ (0.57 in W against 0.705 in D) and the second permanent
  sorry is stated for W only. The literature's model-equivalence argument is
  standard and unformalised.
- The DPLL median peaks past the crossover (α ≈ 4.5 at n = 60) while the
  literature's "hardest at the threshold" is about the mean or the
  unsatisfiable side. `sat3_easy_hard_easy_n60` compares 3.0 / 4.26 / 6.0
  and is true either way; should the Validation module also pin the peak's
  location, or is that a statistic of the solver rather than of the model?
- Is a session's off-repo scratch work a liability by policy? This session
  gained a clean 47-minute landing from it and lost the paper's build
  pipeline to it in the same hour.

---

## Sorry status changes

- `p_ne_np_open`: new → **permanent** (the conjecture itself over Mathlib's
  TM2 model; CANDOR: NOT degenerately provable; DO NOT DISCHARGE)
- `three_sat_threshold_constant_open`: new → **permanent** (threshold constant
  for the with-replacement 3-SAT model; not degenerately provable; DO NOT
  DISCHARGE)
- `physical_np_hardness_open`: new → **permanent** (Aaronson's NP-hardness
  principle; literal Prop closes degenerately, CANDOR says so; DO NOT
  DISCHARGE)
- No pre-existing sorry changed status. The open pool is the same 7 (2
  attackable `horizontalLift` markers, 5 statement findings).

Scanner: 7 open, 32 permanent (29 + 3), 39 sorry tokens in source, 657 done
(unchanged — the new theorems are not sorry closures)

## Session audit (22 dimensions)

```
make session (07:11–07:17): Wave 1 complete (0 failures) · Wave 2 build-dependent
checks complete · Integrity checks complete (0 failures) · build clean (cached)
· AUTO-STATE healed · doc freshness fresh
Briefing: 17/22 PASS | 5 warnings | 0 critical — WARNING axiom traces (two 60 s
elaboration timeouts on yang_mills_existence_and_mass_gap / free_scalar_has_mass_gap;
spectral_theoremB, stones_theorem, it_from_bit CLEAN), @[csimp] scan (2 registered
escapes, 46 native_decide uses, none new), import hygiene (50 nuclear imports,
pre-existing), environment replay (no prior verdict on this machine), vacuous
axioms (1 structure with 3 bare Prop fields, pre-existing).
```

Gates before the shutdown (07:55–07:58, `gates-1.log`): full `lake build`
8,747 jobs clean; `make honesty` (0 silent findings; 24 conditional-form /
21 done-counted, all disclosed; 70 axiom-discharge detector findings, 79 in
the sorry-db bucket); `conditional-form-gate`,
`orphan-check` (436/436 reachable), `check-bounds`, `dashboard-yaml-lint`
(436/436 valid, 5 pre-existing warnings) all exit 0. Gates re-run after the
reboot (19:10–19:18): `lake build` clean again; `name-exists-lint` (0
fabricated names; 16 pre-existing path findings, 4 allowlisted for the
specimen's quoted identifiers — `.name-existence-allowlist.json` is new this
session), `tautologies`, `vacuous`, `degenerate-witness`,
`construction-tautology-gate`, `admission-tags` (32 bound, both directions),
`glossary-coverage` all exit 0; `python3 scripts/sat-hardness.py --self-test`
0 failures; the paper's puppeteer render 0 errors, 9/9 canvases, self-check
14/14. `#print axioms` on every headline theorem: `[propext,
Classical.choice, Quot.sound]`; `pvsnp_claims_audit`: no axioms.

`make integrity`: the umbrella target (19:25–19:29) exited 2 on `envcheck`
alone — the lean4checker environment replay TIMEOUT after 900 s, NOT verified
on this 18 GB machine, which is not verified-and-broken; the replay runs on
legion-cachy. Every other member was then run **individually** (19:55–20:20,
one `make <target>` per check, exit code recorded): all 47 exit 0 —
audit, vacuous-update, contagion, contagion-gate, deps, csimp-gate, sig-drift,
sorry-docs, csimp, lint, imports, architecture-layers, axioms, proof-metrics,
noncomputable, struct-fields, tautologies, instance-sorrys, vacuous-axioms,
citation-lint, dashboard-yaml-lint, proof-chain-lint, glossary-semantic,
glossary-coverage, doc-freshness, doc-stale, pillar-links, nolint-audit,
check-bounds, honesty-self-test, test-bound-widening, plg-coverage,
admission-tags, axiom-gate, degenerate-witness, name-claim-lint, trust-factor,
name-exists-lint, allsets-lint, construction-tautology-gate,
phantom-params-gate, kernel-trust-gate, rigor-gate-advisory,
conclusion-defeq-gate, conditional-form-gate, orphan-check,
docstring-kind-lint. (An earlier parallel `make -k` pass over the same list
also reported every check's normal summary but exited 2 on a spurious `.o`
goal that is in no check's recipe, which is why the per-target loop was run;
its verdicts agree.) Two advisory notes inside green checks: rigor-gate is
advisory by design, and its measurement-hygiene detector flags two records in
`SATHardnessTest.lean` — the exact integer median 206,344 quoted beyond its
CI's precision, and the rule-of-three interval whose half-width equals its
centre — plus the accepted `doi := ""` self-measurement cost on every record;
the dimensional-consistency detector has 0 findings on the new modules.

Manual observations: AUTONOMY — the new directory `Foundations/Complexity/`
(level 2) and the paper (level 3) are covered by Mischa's request and the
approved plan; `make sat-hardness` is a level-2 Makefile target under the
same approval; no arXiv deposit or announcement (level 4). Translation
fidelity: every Measurement literal was read from the run's JSON summary and
the paper's self-check strip re-reads the same rationals from the Lean file;
the register's classifier is a tautology of construction and both the
module and the paper say so. The three permanent sorrys are deliberately
unguarded and live outside `Validation/`.

## Post-close-out addendum — review, commit, deploy (2026-09-11 evening)

Written after the events, as the entry above promised.

**An adversarial review of this close-out ran before `make end`** — five
independent lenses over the journal (facts, honesty, template form), the SVG
pair and heartbeat 648, each required to verify claims against the tree rather
than read them. It returned 40 findings, of which 9 were substantive, and the
corrections are in the text above. The one worth recording: I had written in
six places that `p_ne_np_open` is the *only* permanent sorry whose CANDOR says
its literal Prop is not degenerately provable. `three_sat_threshold_constant_open`
says the same thing nine lines below it, and `PvsNPCompiled.lean` contradicted
itself between its own line 684 and line 89. Corrected in the module docstring
and `@dashboard` desc, the `papers-index` skill, both glossary entries,
`Papers/README.md`, this journal and the heartbeat. The paper itself was
already right — it says the candour "points the other way from the series'
usual paragraph" and never claimed uniqueness — which is why the error is
worth naming: the prose surfaces drifted from the artifact they describe, in
the direction that flatters. Also corrected: P4's registered unit
(propagations, not decisions — the docstring is the pre-registration and it
says propagations), a claim that the `it_from_bit` lattice decision is an
`InNP` member when no such instance exists, `SATHardnessTest.lean`'s header
count of its own records (twenty-one → twenty), the self-test's instance size,
the consistency lemma actually applied, the script's line count, two
timestamps no log entry supports, and a sentence that had the specimen preprint
arriving three months *after* the paper it exemplifies when it was published
three months before.

**Commits.** `d5c2cb567` — the session (the six modules, the paper, this
journal, both SVGs, heartbeat 648, the registration set). `38792b9c0` — a
follow-up carrying three deliverables that Phase D's concurrent-session guard
unstaged as "foreign" because they sit outside its session-output directories:
`.sat-hardness.json` (the run the Measurements and the paper's self-check are
pinned to), `.name-existence-allowlist.json` (what holds name-exists-lint at 0
fabricated names over the specimen's quoted identifiers) and the `papers-index`
skill entry. Both pushed to sourcehut (`7bbb94daf..38792b9c0`); the Forgejo
mirror took `d5c2cb567`. `make sync-srht`: already up to date. Phase C pruned
three agent worktrees; the fourth was kept as dirty and removed by hand after
checking its only modification was `.last-build-emit` and its module was
byte-identical to the committed copy.

**A bug this close-out found in the close-out.** Phase E's dashboard sync died
with `mkstemp failed … File exists`: `scripts/emit.sh` built
`/tmp/physproof-api-XXXXXX.json` with a suffixed template, which BSD `mktemp`
creates as that literal filename — `docs/GOTCHAS.md` PhysProof-6 exactly, in a
fifth script the session-902 sweep missed. One run never shows it; the second
run of a session inherits the leftover file and then sources an empty path.
Fixed to one `mktemp -d` with both files inside, verified by running the path
twice, and the sync then completed (831 journals pushed, dashboard synced).

**A sixth macOS portability bug, found by reading a success message.** The
deploy printed "(push-dashboard failed)" *after* printing that the dashboard
was synced and 831 journals pushed. The cause was the last line of
`push-dashboard.sh`: `grep -oP 'session-\K\d+'` to extract the newest journal
number. BSD grep rejects `-P`, so `LATEST_SESSION` was empty, the script's own
"is the latest journal on the dashboard?" check was **silently skipped on every
satellite run** — not failed, skipped — and the failed grep set the non-zero
exit that the deploy reported. The message named work that had succeeded and
concealed a check that had never run. Replaced with a portable `sed`, tested
against `/usr/bin/sed`; the verification it restores is the one I had already
done by hand (`/api/session/904` → 200, 74,039 bytes). The near-miss is worth
more than the fix: reproducing the bug from this session's own shell shows it
*passing*, because the Claude Code shell defines a `grep` function (a ugrep
shim) that accepts `-P`. `/usr/bin/grep -P` is what the script reaches, and it
answers "invalid option -- P". A portability fix tested in the interactive
shell is not tested. Recorded in `docs/GOTCHAS.md` beside the other five.

**`make end` Phase E took 14 minutes after everything else had printed**, in
`compute-universe-metrics.py`. Its s860 fix — 1.7 s, the figure
`docs/SESSION-PROTOCOL.md` quotes — *is* the numpy path, and numpy is not
importable on this satellite, so the pure-Python Jacobi eigendecomposition of
the module Laplacian is what runs here; the cache is keyed on matrix content
and this session added six nodes, so the miss was guaranteed. Filed as
`prop-2026-09-12-001`; recorded in memory as a satellite cost.

**The close-out box reports a proof count that is not a measurement.**
`make end` finished 0 in 1818 s and printed "Proved: 20 new this session" —
for a session whose journal says, correctly, that no sorry-db target was
attacked. The public `session_end` feed event says the same. It is not a
rounding error or a stale cache: `end-session.sh` read its baseline from
`.sorry-db` `stats.done`, the **honest** classified count (657), and its
after-value from the scanner's raw stats line (677), so the subtraction was
raw-minus-honest — a constant equal to the exclusion set that `PROTOCOLS.md`
records as "677 → 657 (13 warrant-empty + 7 inhabitation-only)".

The activity log and its archive give the exact extent, and it is larger and
older than my first reading: **fifteen** `session_end` events carried a wrong
count. Two of them, s837 and s838, read "2 proved" — the same mismatch over
that era's 684/682 gap, which dates the defect to s837 rather than s888, about
fifty sessions earlier than I first wrote. The other thirteen — s888, s889,
s891–894, s896–900, s903 and s904 — each read "20 proved". Sessions between
s838 and s888 looked correct only because the two censuses agreed; s890's
event carried no count at all, and s895, s901 and s902 emitted no `session_end`.
Every session in the s888–s904 window in fact proved zero by the headline
measure, so "20" was never tracking anything. A correction to the feed has to
cover fifteen events, not the nine I first claimed.

This is a public count and the honest-count taxonomy's own subject matter, so
it was filed rather than self-fixed (`prop-2026-09-12-002`, level 3) and is
implemented below only because Mischa approved it the same evening. The irony
is the finding: the framework built to catch counts that overstate proved work
was itself the thing overstating it, in the one place a reader looks first.

**How the fix was implemented, and what an adversarial review of it caught.**
Mischa approved both proposals the same evening, so the fix landed here rather
than waiting. My first attempt pinned the *after* operand to the honest count
and left the baseline reading `.sorry-db` `stats.done` — and a four-lens review
of that patch found, independently in three lenses, that this does not fix the
defect but mirrors it. `stats.done` is metric-**ambiguous**: the scanner writes
a raw census, the classifier repairs it to the honest headline and stamps
`stats.done_source`, and `_sorry_stats.recount_stats` replaces the whole stats
dict with the raw census again while **deleting** both provenance keys. That
recount is called by `update-sorry.py` — the documented per-proof mark-done
step, run immediately before `make end`. So on exactly the sessions that record
a proof, my patch would have reported **−20**: the same constant, negated and
now silently negative. Verified directly rather than taken on faith:
`recount_stats` on a copy of the live database moves `stats.done` from 657 to
677 and drops `done_source` and `done_scanner_raw`.

The corrected fix takes **both** operands from `.proof-kind-summary.json`'s
`headline_done` — the one field with a single writer (`classify-proof-kind.py`;
every other reference in `scripts/` is a read) and which no recount touches.
The computation now lives in one place, `scripts/proof-delta.sh`, sourced by
both close-out scripts and by the fixture, so the test exercises the shipped
code instead of re-implementing its arithmetic — which the review also caught
my first fixture doing, and which would have let it stay green through a
regression. When either operand cannot be established the helper reports
`unavailable` and the close-out says so, instead of printing a raw census under
the word "honest": the previous fail-safe gated on the value being positive,
which the raw census satisfies, so it could not detect the condition it named.
The helper also renders the sign once, because a negative delta is reachable by
design and `"+" + "-2"` had shipped before as `+-682`.

Two further findings from the same review, both fixed here: the phantom-stub
guard's age and size signals used GNU-only `stat -c`, so on this satellite the
journal's age computed as 1.79 × 10⁹ seconds and neither signal could ever
fire — an eighth member of the portability family, and the reason my claim that
this fix "reactivates" that guard held only on the Linux box. And superend's
raw baseline now checks `stats.done_source` before preferring
`done_scanner_raw`, because the classifier writes that key only when the two
censuses diverge and it can otherwise persist stale.

The review also found six **sibling** defects of the same shape on other
surfaces — the live `vitals` event publishing `stats.total` (8, open plus
orphaned) as `sorrys_open` beside a `sorry_trajectory` of 7s; the briefing's
state table printing the raw 677 as "Proven (done)" twenty-five lines above its
own honest 657; `next-target.py` subtracting `stuck` from a total that contains
`orphaned` instead; `generate-auto-journal.py` writing a third and fourth
number for the same two quantities into committed journals; `update-sorry.py`'s
own summary line mislabelling both; and the close-out box's "Open: N remaining"
plus its `$((TOTAL + DONE))` denominator adding across metrics. Those are
public counts outside the approved scope, so they are filed
(`prop-2026-09-12-003`) with the evidence rather than changed here.

**A seventh GNU-ism, in the same box.** `WEAK_AXIOMS` ended
`… | paste -sd+ | bc`; `paste -sd+` with no file operand is a GNU extension,
so BSD paste printed its usage into the middle of the summary box (visible in
the close-out log, between "Ready" and "Weak") and the pipeline fell to its
`|| echo "0"` fallback. Fixed to `paste -sd+ -`, which reads stdin on both.
The honest part: the displayed `0` was **correct** — no file in the tree
carries `@[nolint … barePropField]`, so the sum really is empty. The count was
right by luck and the instrument was broken; had a bare-Prop structure existed,
this machine would have reported zero of them every session.

**Not fixed, environmental.** The offsite backup step failed with rclone IO
errors against the `PhysProof-Backup/memory` Google Drive remote ("directory
not found", three attempts). It prints its own re-run command
(`bash scripts/backup-offsite.sh --light`) and is outside this session's
subject; recorded, not chased.

**Deploy and live verification.** `make deploy` passed its pre-deploy gates
(dashboard JS valid, Worker startup, 2,086,541 B of HTML, narrative-overclaim
gate clean) and reported "Deployed successfully". Verified against production
with redirects disabled: `/p-vs-np` HTTP 200, 227,797 bytes, 0 redirects,
title *The Polynomial Haystack, Compiled — PhysProof*, nine `<canvas>` tags,
the self-check element present, zero Google-Fonts links, MathJax kept; the
site root 200 with a 2,091,643-byte body. Rendered headless against the live
URL: 9/9 canvases painted and the fail-loud strip green at 14 of 14 with zero
failures — the deployed JavaScript agrees with the rationals pinned in the Lean
file. All six new nodes (`poly_time`, `bounded_verification_asymmetry`,
`random_sat_first_moment`, `physical_search_budget`, `p_vs_np_compiled`,
`sat_hardness_test`) are on `/api/state`; this journal is on
`/api/session/904` (74,039 bytes); heartbeat 648 is on `/api/heartbeats`;
`/papers` lists the fourteenth paper and `/glossary` carries all three new
terms plus the Session 904 card. The two console errors the render reports —
Cloudflare's analytics beacon unresolvable in this sandbox, and a site-wide
`/favicon.ico` 404 — reproduce identically on `/extractable-fraction`, so
neither is from this session.

## Files modified

- `PhysProof/Foundations/Complexity/{PolyTime, BoundedVerificationAsymmetry, RandomSAT, PhysicalSearchBudget}.lean` (new; 626 + 486 + 764 + 410 lines)
- `PhysProof/Foundations/Metatheory/PvsNPCompiled.lean` (new, 887 lines), `PhysProof/Validation/SATHardnessTest.lean` (new, 914 lines)
- `PhysProof.lean` (six imports in one commented block after the TegmarkIPAM line)
- `scripts/sat-hardness.py` (new), `.sat-hardness.json` (new, tracked), `reports/sat-hardness-20260911.md` (new), `Makefile` (`sat-hardness`, `sat-hardness-test`)
- `Papers/p-vs-np/{index.html, README.md, refs.bib}` (new)
- Registration set: `scripts/bundle-p-vs-np-paper.js` (new), `dashboard/src/assets/p-vs-np-paper.js` (generated), `dashboard/src/index.js`, `dashboard/src/html/client-app.js`, `dashboard/src/lib/site-registry.js`, `dashboard/src/html/glossary.js`, `scripts/check-glossary-coverage.py`, `scripts/paper-manifests.py`, `scripts/lei-audit.py`, `tests/dashboard-mobile-audit.js`, `.claude/skills/papers-index/SKILL.md`, `Papers/README.md`, `docs/POST-PUBLICATION-PLAN.md`, `CLAUDE.md`, `docs/ARCHITECTURE.md`, regenerated `.paper-manifests.json` / `dashboard/src/assets/paper-manifests.js` / `.module-import-graph.json`
- `.name-existence-allowlist.json` (new: four identifiers quoted from the specimen preprint), `docs/GOTCHAS.md` (item 14, the exponentiation threshold), `.process-experiments.jsonl` (four metrics recorded; `pexp-904-01` filed from heartbeat 648's hypothesis)
- `JOURNAL/session-904.{md,svg,mobile.svg}`, `heartbeats.md` (heartbeat 648)

## Activity log highlights

- `07:20` strategy `p_vs_np_compiled` — the session plan: honest answer first, six modules, experiment, register, paper.
- `07:49` discovery `exponentiation_threshold` (norm_num's silent stop at 256); discovery `p4_refuted` (the unit mismatch, kept on the record); thinking `candor_inversion` (`p_ne_np_open` is the first permanent sorry whose CANDOR says NOT degenerately provable).
- `07:49` proved `satProb_le`, `first_moment_constant_bracket`, `constTrueComputable`, `agree_below_not_determine_growth`, `sat3FirstMomentN60Test_consistent`.
- `07:55` lakebuild full PASS 142 s, 0 sorry; `07:56` pipeline honesty 557 g / 21 s / 79 a / 3 v.
- `07:57` insight `bounded_asymmetry` (P vs NP as s902's asymmetry with a polynomial budget; BGS as the reason it stays open), insight `certificate_corpus` (557 of 657 closures are cheap-to-check certificates; says nothing about P vs NP), insight `specimen_lean_p_eq_np` (arXiv:2606.03194 read from its own axiom inventory); milestone `p_vs_np_build_clean` (the event said 21 Measurements; the file has 20).
- `07:57` proved `first_moment_tendsto_zero`, `Polynomial.exists_lt_two_pow`, `brute_force_exceeds_universe`, `p_subset_np`; pattern `probe_then_promote_headers` (four agents landed in 13–18 minutes each).
- `07:57:55` vitals — the last write before the shutdown (the reboot followed at 08:01). `19:15` the first post-reboot context event; `19:28` queue_flush after the feed came back; `19:41` strategy `session_904_closeout`, calibration `shutdown_recovery`, insight `crossover_finite_size`.
