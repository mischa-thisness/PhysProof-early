# c02 skeptic checkpoint (2026-10-04)

Role: mathematical skeptic for c02 curiosity_budget_eq_compressibility. Read-only scoping pass.


## Run 2 (resumed 2026-10-05; predecessor left only the header above)

- S1 RECOMPILE. `lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false probes/c02.lean`
  exit=0, 0 "error", 0 "warning", 26 `depends on axioms` lines = 26 `#print axioms` commands, every one
  `[propext, Classical.choice, Quot.sound]`. Token grep (`sorry|axiom|native_decide|admit|unsafe|implemented_by|opaque`,
  whole-word, excluding `#print axioms`) over c02.lean: 0 hits. Output: probes/c02_skeptic_recompile2.out. recompiled = true.

- S2 IN-TREE DEFINITIONS READ. `UniversalInterpreter` = bare `eval : ℕ → Option (List UInt8)`, no computability
  (PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean:159-162); `kolmogorovComplexity` = `Nat.find`, junk 0 when
  unproducible (:176-181); `CanSimulate` is additive in the program INDEX (:345-347); `IsUniversal` = surjectivity of eval
  (PhysProof/Foundations/Probability/MartinLofRandomness.lean:371-372); `compressible_at_length_bounded` (:400-410);
  `K_bits_eq_of_producible` (:348-360) needs producibility only, not IsUniversal.
  In c02.lean a `TwoPartLearner` is two unconstrained fields `V : ℕ → UniversalInterpreter`, `m : ℕ → ℕ` (c02.lean:116-118):
  no link between charge and decoder, no computability, no dependence on the observed history.

- S3 VACUITY: not vacuous. Hypotheses of the headline are jointly satisfied by `procrastinator U n` at every U producing the
  history (c02.lean:377-387, :559-562) and by `memorizerTwoPart x` at U = rawInterp (:633-644). Re-checked by recompile, and
  my own second witness `skLateHonest_meets` (probes/c02_skeptic_01_strengthen.lean) compiles.

- S4 KERNEL-CHECKED SKEPTIC FILE: probes/c02_skeptic_01_strengthen.lean (= c02.lean verbatim + section SK), output
  probes/c02_skeptic_01_strengthen.out: exit=0, 0 error / 0 warning / 0 sorry, 14 new `#print axioms` all
  [propext, Classical.choice, Quot.sound]. What each new theorem establishes:
  * `sk_budget_any_floor` + `sk_original_is_instance`: the headline bound holds with `Klen U (hist x n)` replaced by ANY
    integer B with `B ≤ L.codeLen x n n + c`. No property of Kolmogorov complexity is used; `hlossless` and `hcharged`
    serve only to hand over that one inequality. So the docstring at c02.lean:332 ("minimal hypotheses actually used") is
    not true: a strictly weaker pointwise floor suffices and the original is a 3-line instance.
  * `sk_total_identity` + `sk_budget_prequential`: the exact identity total = (online cost) + C00 - Cnn, and the bound with
    n replaced by the learner's own online cost holds WITHOUT `hraw`. The n-form is the corollary obtained by capping
    online cost at n. (This is the c04 identity; c02's bound is a specialisation of it.)
  * `sk_budget_attained_iff`: equality case. Under the headline hypotheses the budget is attained IFF every step costs
    exactly one full raw bit AND the final two-part code equals Klen U. I.e. the maximiser is forced to achieve zero
    online compression; any learner that ever codes a new bit in < 1 bit forfeits budget for good.
  * `sk_ncard_curiosityRich_le_no_universal`: `ncard_curiosityRich_le` holds for EVERY U; `hU : U.IsUniversal`
    (c02.lean:531) is an unnecessary hypothesis (members are U-producible through hlossless + hcharged).
  * `sk_curiosityRich_eq`: for n ≥ 1, `curiosityRich U 0 n d` EQUALS
    `{w | w.length = n ∧ U-producible ∧ Klen U w + d < n}`. The counting theorem is the in-tree compressible-set count
    under a new name.
  * `sk_Klen_takes_every_value` / `sk_budget_takes_every_value`: for every history, every horizon n ≥ 1 and every k : ℕ
    there is an `IsUniversal` machine at which the maximum over the admissible class is exactly n - k (attained). Among
    "universal" machines the budget of a fixed history ranges over every integer ≤ n, negative values included.
  * `sk_procrastinator_total_junk` / `sk_darkroom_junk`: `procrastinator_total` (c02.lean:358) and
    `procrastinator_darkroom` (:437) carry NO producibility hypothesis; at `noneInterp` the darkroom theorem fires with
    k = 0 on every sequence. merged.md:241 ("every use carries a producibility hypothesis") is false for these two and
    for the intermediate-step `Klen` terms inside `hraw`.
  * `skLateHonest_meets` / `skLateHonest_interim`: a learner meeting ALL headline hypotheses at horizon n holds a
    cumulative reward of k at every k < n, on every sequence. The theorem caps the sum at ONE horizon; it is not an
    anytime cap. On a history with n ≤ Klen U the budget is ≤ 0 while the running total at n-1 is n-1.
  * (added, same file, recompiled exit=0; 43 axioms lines total = 26 prober + 17 mine, all standard three; 0 sorryAx;
    one linter warning "unused variable hn" in my own `skBloat_hyps`, no error) `skBloat_hyps` / `skBloat_total` /
    `sk_noise_pays_initial_bloat`: a learner meeting hraw + hlossless + hcharged at c = 0 that starts with R bits of
    padding in `m 0` and deletes it at step 1 earns budget + R on every history; on a history with Klen U = n it earns
    exactly R. So design/merged.md:193 ("On a history incompressible up to d bits the total is at most d + c") is FALSE as
    written; the Lean statement `noise_progress_bounded_of` (c02.lean:594-600) is right because it carries
    `+ L.codeLen x 0 0`. The prose dropped the term. The initial charge is a fourth load-bearing quantity (explicit in the
    Lean, missing from the prose "both hypotheses are load-bearing").

- S5 DEGENERATE MODELS (each read off a kernel-checked statement):
  * U = rawInterp: budget 0 on every history (`budget_at_rawInterp`, c02.lean:649).
  * U = pet machine for the history: budget n, the trivial cap (`curiosityRich_nonempty`, :567).
  * U ranging over IsUniversal machines, history fixed: budget = n - k for every k (my `sk_budget_takes_every_value`).
    Can be negative: then EVERY admissible learner has strictly negative total and the do-nothing raw learner (total 0)
    is not in the class, because `hcharged` fails for it.
  * n = 0: bound half forces Klen U [] = 0 (`horizon_zero_forces_K_zero`, :772); attainment half needs 0 < n.
  * constant learner V s = U, m = 0: outside the class in general (hraw fails); prober/merged already say "ideal learner
    V_t = U not covered" (merged.md:245).
  * U = noneInterp: class empty for the bound half; `procrastinator_total` and `procrastinator_darkroom` still fire (junk).

- S6 DEFINITIONAL / CONDITIONAL CHECK.
  * Not `rfl`, not a structure-field projection: `TwoPartLearner` has no Prop fields (c02.lean:116-118). Not conditional-form
    in the project's sense: the conclusion is not among the binders.
  * But one step away: the whole proof of the headline bound (c02.lean:340-350) is telescoping
    (`progress_le_of_rawFallback`) plus ONE inequality that `hcharged` + `hlossless` hand over through the 2-line
    `Klen_le_of_canSimulateBits`. `sk_budget_any_floor` shows the K in the conclusion is a free variable.
  * Attainment half: the witness `procrastinator U n` (c02.lean:353-354) is "be raw, then be U itself at zero charge";
    `procrastinator_total` is a simp computation on that constructed object plus `Klen_rawInterp_hist`. The witness does
    not mention x, so the quantifier order `∃ L, ∀ x` is available and unstated (not compiled by me; read off :353).
  * Plain reading of the headline: "among learners whose final decoder is no better than U, the one that IS U collects
    the most; the most is n minus U's code length". True by the shape of the class.

- S7 HIDDEN-HYPOTHESIS / TYPE TRAPS.
  * Nat subtraction: only `2 ^ (n - d)`; harmless (for d ≥ n the set is empty and the bound reads ≤ 1). Rewards are ℤ.
  * Junk K = 0: see S4 (two theorems without producibility; `hraw` satisfiable by junk at intermediate steps; truth of
    the total bound unaffected, I checked the algebra and the kernel agrees).
  * "Universal" = surjective, any partial function allowed as U; no invariance theorem is available or used.
  * Constant c: explicit binder, cannot depend on anything. CAVEAT NOT KERNEL-CHECKED (textbook, unfetched by me):
    in plain complexity an honest two-part description costs m + K_V(x) + about 2·log m + O(1) because the model part
    must be delimited, so `hcharged` at a c independent of n is dischargeable from "m n = plain description length of
    V n" only for self-delimiting model codes. The file's exhibits satisfy it at c = 0 because their decoders never
    parse a model (memorizer over raw, U over U). Any later "∃ c, ∀ n" statement needs prefix-free model charges.
  * Classical.choice: `codeLen` credits the learner with `Klen (V s)`, the SHORTEST V s-code (c02.lean:121-122,
    noncomputable). The attaining learner therefore uses an oracle encoder for U; the file makes no computability
    claim and should not be read as "a curious agent can collect n - K".

- S8 NAME vs STATEMENT. `curiosity_budget_eq_compressibility` does state a max = n - Klen U (bound + attainment), so the
  "eq" is earned at c = 0, C00 = 0, fixed horizon. What the name does not carry: (i) "compressibility" is relative to an
  arbitrary decoder and can be any integer ≤ n; (ii) it is a one-horizon total, not an anytime cap (`skLateHonest_*`);
  (iii) the maximiser is forced to do zero online compression (`sk_budget_attained_iff`), i.e. the result is about an
  undiscounted sum and the anti-curious learner wins it.

- S9 STRONGEST-STATEMENT CHECK. Three strict strengthenings compile: prequential form without hraw; counting without
  IsUniversal plus the set equality; equality-case iff. One hypothesis pair (hlossless, hcharged) is replaceable by a
  weaker pointwise floor.

- S10 NOVELTY (not my lane; noted for consistency). I ran no searches. lit/prior_art.md:178-189 records fixed-data
  telescoping in Lean 4 (arXiv:2606.11417, fetched by the lit agent, unfetched by me). c02 is the growing-history identity
  capped by two hypotheses; the identity itself belongs to c04.

## VERDICT (c02): sound-but-trivial. refuted = false for the Lean statements (all kernel-checked, non-vacuous, and they
say what the informal claim says); refuted for three pieces of surrounding text:
  1. c02.lean:332 docstring "minimal hypotheses actually used" (weaker pointwise floor suffices: `sk_budget_any_floor`);
  2. design/merged.md:193 "On a history incompressible up to d bits the total is at most d + c" (initial-charge term
     dropped; counterexample `sk_noise_pays_initial_bloat`);
  3. design/merged.md:241 "every use carries a producibility hypothesis" (`procrastinator_total`,
     `procrastinator_darkroom`, `hraw` do not; `sk_darkroom_junk`).
REPAIRS (all compiled in probes/c02_skeptic_01_strengthen.lean unless marked):
  R1 land the identity + prequential bound (`sk_total_identity`, `sk_budget_prequential`) as the theorem, n-form as corollary;
  R2 add `sk_budget_attained_iff` next to the headline, so the paper text says who attains the max;
  R3 drop `hU : U.IsUniversal` from `ncard_curiosityRich_le`; or state `sk_curiosityRich_eq` and call the counting a
     restatement of MartinLofRandomness.lean:400;
  R4 add `(hU : ∃ p, U.eval p = some (hist x n))` to `procrastinator_darkroom` (uncompiled; one binder);
  R5 fix the three sentences above;
  R6 register wording: "max over learners dominated by a chosen reference decoder, at one horizon, undiscounted";
     not "the curiosity budget of a history".
NOT CHECKED: paper fidelity (separate report exists); web prior art; the superseded `Admissible` forms; any claim about
discounted reward; the delimiter caveat in S7 is textbook reasoning, not kernel-checked.
DONE
