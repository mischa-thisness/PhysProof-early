# c03 skeptic checkpoint (2026-10-04)

Target: META/schmidhuber-scope-2026-10-04/probes/c03.lean (450 lines + 22 #print axioms). Role: refute.

## 1. Recompile (reproduced)
- `lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false probes/c03.lean`: exit 0, ~7 s wall.
  Output saved: probes/c03_skeptic_recompile.out. All 22 `#print axioms` lines read
  [propext, Classical.choice, Quot.sound]. grep for sorry / native_decide / ^axiom / admit in c03.lean: no hits.
- Prober's status "proved" and axiom claim REPRODUCED.

---
# c03 skeptic, RESUMED run (2026-10-05). Predecessor's section 1 re-verified below; everything after this line is the second skeptic.

## 1b. Recompile (re-done by me, 2026-10-05)
- Command: `cd /home/mischa/projects/PhysProof && timeout 300 lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false META/schmidhuber-scope-2026-10-04/probes/c03.lean` -> exit 0.
  Output: probes/c03_skeptic_recompile2.out, 22 lines, all 22 are `depends on axioms: [propext, Classical.choice, Quot.sound]`; zero other lines (no error, no warning).
- `grep -nE "sorry|native_decide|^axiom|admit|unsafe|implemented_by|opaque" probes/c03.lean`: no hit.
- md5 of the file I attacked: d22e7895ff47e5977b24cc75e0ecfaa9 (473 lines).
- No theorem in the file takes a hypothesis except `Kc_le_of_mem*`, `Kt_le_of` (supporting) and `every_boredom_time_noncomputable` (hB; satisfiable, witness = `boredom_time_exists_noncomputably`, c03.lean:418). So vacuity-by-unsatisfiable-hypothesis is not available as an attack on the headline theorems; the attack surface is definitions, names, units, thinness, and strength.

## 2. Kernel-checked skeptic file: probes/c03_skeptic_02_checks.lean (c03.lean lines 19-449 verbatim + my additions)
Compile: exit 0, output probes/c03_skeptic_02_checks.out, 20 added theorems, every `#print axioms` = [propext, Classical.choice, Quot.sound], no warnings.

### 2a. THIN: `eventually_boring` and `total_interest` need no machine at all (kernel-checked)
- `generic_eventually_boring (f : ℕ → ℕ) (hf : Antitone f) : ∃ T, ∀ t, T ≤ t → f t - f (t+1) = 0` and
  `generic_total (f) (hf : Antitone f) (n) : ∑ t ∈ range n, (f t - f (t+1)) = f 0 - f n`.
- `eventually_boring_from_antitone_only` / `total_interest_from_antitone_only` re-derive the probe's two statements (c03.lean:231, :236)
  from `Kt_antitone` ALONE: no `Kc`, no `evaln_complete`, no `Kt_eventually_eq`, no computability.
  => "every datum eventually becomes boring" is well-foundedness of ℕ for any never-worsening ℕ-valued code length;
     "total interest = ..." at c03.lean:236 is fixed-data telescoping (the already-published-in-Lean shape, lit/prior_art.md:178-182, Mittal-Gupta `cumCP_telescope`).
- Docstring defect: c03.lean:235 says "exactly its initial excess over K" but the statement at :236-237 is `= Kt 0 x - Kt n x`; K does not occur. Only `total_interest_limit` (c03.lean:321) mentions Kc.
- Truncation traps (kernel-checked, harmless for Kt because it IS antitone, but they bite if `interest` is reused for an adaptive observer):
  `clipped_total_fails_without_antitone` (cycle 1,0,1: clipped total 1, endpoint change 0) and
  `clipped_interest_blind_to_regress` (f = id is strictly worsening yet f t - f (t+1) = 0 for all t: "interest = 0" does not mean "code length stopped changing").

### 2b. The two negative headlines are c01 pushed through a generic limit lemma (kernel-checked)
- `generic_no_computable_modulus {f} (hf : ¬ Computable f) (g) (hg : Computable₂ g) (hlim : ∀ x, ∃ T, ∀ t ≥ T, g t x = f x) : ¬ ∃ B, Computable B ∧ ∀ x t, B x ≤ t → g t x = g (B x) x`
  6-line proof, no K, no antitone. `no_computable_boredom_time_as_instance` = the probe's headline as `generic_no_computable_modulus Kc_not_computable Kt Kt_computable Kt_eventually_eq`.
- `generic_modulus_iff_computable`: for ANY f and ANY computable antitone approximation g of f:
  (computable modulus exists <-> Computable f) and (ComputablePred permanence <-> Computable f).
  Non-vacuous: `generic_TFAE_true_instance` exhibits a case where all sides are TRUE.
  `permanent_boredom_undecidable_as_instance` = the probe's second headline through this chain.
  => `no_computable_boredom_time` and `permanent_boredom_undecidable` are each EQUIVALENT to `Kc_not_computable` (c01) given `Kc_upperSemicomputable`.
     They are not independent results. Honest count: c01 + c03 = ONE uncomputability fact + the positive fact "Kt is a computable antitone approximation of Kc".
     (Not circular, not conditional-form: the instance is a genuine corollary. The objection is double counting.)

### 2c. NOT the strongest statement; four strictly stronger true statements kernel-checked
- `no_computable_boredom_time_any_observer`: for EVERY g with Computable₂ g converging pointwise to Kc (no monotonicity, no exhaustive search) there is no computable boredom time.
  This removes the candidate's own listed Risk ("observer is exhaustive search, not Schmidhuber's adaptive compressor") for all observers that converge to K, and shows the concrete Kt is irrelevant to the negative result.
- `no_computable_boredom_time_on_any_family (f) (hf : Computable f) (hinj : Injective f)`: no computable boredom time along ANY infinite computable list of distinct data.
  The probe's headline is the case f = id (`no_computable_boredom_time_from_family`). So a computable guess is not merely wrong somewhere: it cannot be right on any infinite c.e. family.
- `permanent_not_re`: "bored for good" is not even recursively enumerable; `not_permanent_re`: its negation IS r.e. This is the exact arithmetical placement (co-r.e., not r.e.); the probe's `not_permanent_iff_witness` only gestures at it.
- `permanent_boredom_undecidable_bits`: the bit-length version the prober listed as "not attempted" follows in 3 lines from the generic lemma.

### 2d. Quantifier order (kernel-checked): the undecidability is uniform only
- `permanent_decidable_per_datum (x) : ComputablePred (fun s => ∀ t, s ≤ t → Kt t x = Kt s x)`. For each single datum the question IS decidable.
  The informal sentence "whether a datum is already boring for good is undecidable" must read "no single algorithm decides it for all data".

### 2e. Non-degeneracy: prober's `interest_infinitely_often` is far from sharp (kernel-checked)
- `Kc_lt_Kt_zero_of_pos : 0 < x → Kc x < Kt 0 x` (elementary: replace the innermost `comp succ zero` by `succ`), `interest_zero_datum : interest t 0 = 0`,
  `total_interest_pos_iff : (∃ n, 0 < ∑ t ∈ range n, interest t x) ↔ x ≠ 0`.
  The prober proved "infinitely many x" by a detour through uncomputability; the truth is "every x except 0", by an encoding inequality.
  Reading: positivity of total interest is a fact about how bad the fallback code is, not about the datum.

## 3. Second kernel-checked file: probes/c03_skeptic_03_more.lean (exit 0, output probes/c03_skeptic_03_more.out, standard axioms only)

### 3a. Name trap: "within t steps" is false as a description; `evaln`'s first argument is FUEL (kernel-checked)
- Mathlib `evaln` (.lake/packages/mathlib/Mathlib/Computability/PartrecCode.lean, `def evaln`): the index bounds the size of every intermediate INPUT (`guard (n ≤ k)`) and the depth of `prec`/`rfind'` recursion; `pair`/`comp` recurse at the SAME index.
- `evaln_one_tower (n) : evaln 1 (tower n) 0 = some (towerVal n)` where `tower n` is a complete `pair`-tree with 2^n leaves; `towerVal_strictMono`;
  `fuel_one_prints_unboundedly_many (N) : ∃ x, N ≤ x ∧ ∃ e, evaln 1 (ofNat Code e) 0 = some x`.
  At t = 1 the observer has already run programs of unbounded size to completion and "printed" infinitely many distinct data.
- Consequence: c03.lean:157 docstring ("within `t` steps"), :164 ("Time-bounded complexity"), merged.md:253 ("printing x within t steps") and the informal claim overstate. Honest word: "fuel-bounded" / "resource-bounded".
  The theorems themselves are unaffected (fuel is a computable, monotone, exhaustive resource index; evaln_mono / evaln_complete).

### 3b. Definition check: `UpperSemicomputable` is not satisfied by everything (kernel-checked)
- `halting_indicator_not_upperSemicomputable : ¬ UpperSemicomputable (fun c : Code => if (eval c 0).Dom then 1 else 0)` (via Mathlib `halting_problem_not_re`).
- `upperSemicomputable_of_computable`: positive control. So `Kc_upperSemicomputable` (c03.lean:265) has content: Kc sits strictly between.

### 3c. Units (kernel-checked + compiler-evaluated)
- `interest` (c03.lean:228) is a difference of program INDICES; the docstring's "bits (index units)" is wrong about "bits". `total_interest_limit` (c03.lean:321) is in index units.
- `total_interest_bits_limit`: the bit-length version holds too: total = bitLen (encode (Code.const x)) - bitLen (Kc x). `index_interest_without_bit_interest`: the two unit systems disagree about WHEN there is interest.
- `#eval` (compiler-evaluated, NOT kernel evidence):
  encode (Code.const x), x = 0..3: [0, 14, 794, 2521754]; its bit length, x = 0..8: [0, 3, 9, 21, 44, 91, 184, 370, 742] (doubles: the fallback is exponential in x, doubly exponential in the length of x).
  Kt t 1, t = 0..3: [14, 1, 1, 1]. Kt t 2: [794, 12, 12, 12]; interest t 2: [782, 0, 0, 0]. Kt (t+1) 4, t = 0..3: [580, 298, 298, 298]. Kt 6 x, x = 0..11: [0, 1, 12, 16, 298, 584, 628, 632, 676, 614, 1032, 1076].
  => In index units "total interestingness" of x is ~ encode (Code.const x): it measures the designer's fallback (unary successor tower), not the datum. Change the fallback and the "initial excess over K" changes. The word "initial" in the informal claim names a free design parameter.

### 3d. Control for my own strengthening
- `family_control_noninjective`: without injectivity of the family a computable boredom time exists (f = const 0), so the hypothesis of `no_computable_boredom_time_on_any_family` is load-bearing.

## 4. Third kernel-checked file: probes/c03_skeptic_04_primrec.lean (exit 0, output .out, standard axioms)
- `Kt_primrec : Primrec₂ Kt`. `Kt_computable` (c03.lean:195, `Computable₂ Kt`) is true but not the strongest statement: the time-bounded code length is PRIMITIVE recursive
  (bounded search below the primitive recursive bound `encode (Code.const x)`, via `Primrec.list_findIdx` + `primrec_evaln`). All non-computability lives in the limit t -> ∞.

## 5. Fourth kernel-checked file: probes/c03_skeptic_05b_plateau_noeval.lean (exit 0, standard axioms; same theorems as c03_skeptic_05_plateau.lean, whose trailing `#eval` search is slow)

### 5a. Name/claim fidelity: `interest t x = 0` is NOT "bored"; the model CONTRADICTS the literal S3.4 sentence for instantaneous interest
- Paper txt:169-175 (left column, read by me): "As long as this process is not over the data remains interesting and rewarding."
- `plateau_before_progress : ∃ s x, interest s x = 0 ∧ ∃ t, s ≤ t ∧ Kt t x < Kt s x` (kernel-checked).
  In the Kt model there IS a time and a datum with zero instantaneous interest while the process is not over.
  So claim-register row 21 (merged.md:792, "interestingWhileProcessNotOver ... provenInHouse ... c03 ... eventually_boring, total_interest, no_computable_boredom_time") is not what c03 proves:
  for the probe's `interest` the sentence is false; it is true only if "interesting" is read as "has future progress", which is exactly the undecidable predicate.
- `interest_zero_is_decidable`: "boring now" is decidable; "boring for good" is not (probe :272). Two different predicates; the probe's name `eventually_boring` uses the first to talk about the second (legitimately, since it quantifies over all later t), but docstrings/register must not conflate them.

### 5b. A sharper statement for S3.6 than `permanent_boredom_undecidable` (kernel-checked)
- `no_computable_patience (w) (hw : Computable₂ w) : ∃ s x, Kt (s + w s x) x = Kt s x ∧ ∃ t, s ≤ t ∧ Kt t x < Kt s x`
  with `plateau_of_endpoints` (equal endpoints = constant on the whole window, by antitonicity).
  For EVERY computable waiting rule there is a datum that sits still for the whole wait and improves afterwards.
  This is the sentence S3.6's "apparently ... given the experience so far" (txt:174-181 right column) actually needs; it is equivalent in strength to the undecidability (each proves the other in a few lines) but is stated in the paper's own terms (experience so far).
  Still for the exhaustive fuel-bounded observer only; register row 25 (merged.md:796, '"apparently" is necessary') remains an overstatement for Schmidhuber's adaptive, finite-capacity compressors (no theorem here covers them unless they converge to Kc, see 2c).

## 6. Fifth and sixth kernel-checked files: probes/c03_skeptic_06_late_interest.lean, probes/c03_skeptic_07_fallback_dead.lean (both exit 0, standard axioms, no sorry)

### 6a. The probe's non-degeneracy lemmas only see the fallback (degenerate-model check)
- `interest_nontrivial` (c03.lean:297), `interest_infinitely_often` (:349), `total_interest_pos_infinitely_often` (:366) all reduce to `Kc x < Kt 0 x`, and `Kt 0 x = encode (Code.const x)` (`Kt_zero`, :315).
  They are satisfied in a model where every datum improves exactly once, at t = 0. They are also elementary (2e: true for every x ≠ 0 by an encoding inequality).
- The statement that excludes that model, and which the probe does not contain: `late_interest (c) : ∃ x t, c ≤ t ∧ 0 < interest t x` (kernel-checked; from the headline with B constant).
  Illustration, compiler-evaluated only: Kt (t+1) 4 for t = 0..3 = [580, 298, 298, 298], interest 1 4 = 282.

### 6b. The fallback disjunct is live only at t = 0, so "initial excess over K" is an artifact of one degenerate time step
- `fuel_one_prints_everything (x) : ∃ c : Code, evaln 1 c 0 = some x` (pair-decomposition tree), `fallback_not_needed_from_one`, `nothing_printed_at_zero`.
  For every t ≥ 1 a genuine printer exists, so the `|| decide (e = encode (Code.const x))` clause (c03.lean:158-159) only matters at t = 0, where `evaln 0 = none` by definition.
- `total_interest_split (hn : 1 ≤ n)`: total = (encode (Code.const x) - Kt 1 x) + (Kt 1 x - Kt n x). The first summand is the t = 0 jump off the fallback (astronomical: fallback bit length doubles with x, 3c), the second is everything the search ever does.
  Start the clock at t = 1 instead of t = 0 and "total interestingness" becomes Kt 1 x - Kc x, a different number. The informal clause "its total interestingness is exactly its initial excess over K" is true by the designer's choice of fallback and clock origin; it is not a property of the datum.

## 7. Corrections and concrete instance
- Correction to 5b: I wrote that `no_computable_patience` and `permanent_boredom_undecidable` "each prove the other in a few lines". Only patience-from-undecidability is kernel-checked. The converse is UNCOMPILED (sketch: from a decider D build w s x := if D(s,x) then 0 else least k with Kt (s+k) x < Kt s x).
- probes/c03_skeptic_05_plateau.lean now compiles in full (exit 0; first attempt with x = 0..24 timed out at 300 s in the `#eval`, range narrowed to x = 0..15).
  Compiler-evaluated (NOT kernel evidence) trajectories Kt (t+1) x, t = 0..7:
  x = 9: [1028, 1028, 614, 614, ...]; x = 12: [1092, 1092, 678, ...]; x = 15: [1156, 1156, 1142, ...]; x = 4: [580, 298, ...]; x = 0,1,2,3,5,6,7,8,10,11,13,14 constant from t = 1.
  So a concrete plateau-then-drop: at s = 1 the datum 9 has interest 1 9 = 0, and the code length still drops at t = 2 -> 3 (1028 -> 614).

## 8. Attacks that did NOT land
- Vacuity: headline theorems have no hypotheses. Controls proved (not merely asserted): `boredom_time_exists_noncomputably` (probe :418), `permanent_decidable_per_datum`, `family_control_noninjective`, `generic_TFAE_true_instance`, `halting_indicator_not_upperSemicomputable` (mine).
- Circular / conditional form: none. The generic lemma takes `¬ Computable f` as a hypothesis, but the instance discharges it with a proved theorem (`Kc_not_computable`, c03.lean:71).
- Rigged definitions: `Kt`, `interest`, `UpperSemicomputable` are not structures carrying the conclusion. `UpperSemicomputable` has a kernel-checked non-instance.
- ℕ subtraction: exact in every statement of the file because `Kt_antitone`; the truncation traps (2a) are latent, not live.
- Classical: `Kc` is `Nat.find` under `open Classical`; `Computable Kc` is an extensional statement, unaffected. `Kt` uses a Bool-valued predicate; no Classical decidability hides in `Computable₂ Kt` (and `Kt_primrec` holds).
- Degenerate machine: a constant (fallback-only) observer satisfies `eventually_boring`/`total_interest` trivially but FAILS `Kt_eventually_eq` and admits B = 0, so the headline pair does discriminate.

## 9. Per-theorem grades (statements as they stand in probes/c03.lean)
- Kt_computable (:195): CONTENT, routine; not strongest (`Kt_primrec` kernel-checked).
- Kt_antitone (:205), Kc_le_Kt (:213), Kt_spec/Kt_le_of/Kt_zero/exists_uniform_time/interest_computable/bitLen_computable: supporting, sound.
- Kt_eventually_eq (:221): CONTENT (3 lines from `evaln_complete`; this is the fact that the limit IS Kc).
- Kc_upperSemicomputable (:265): CONTENT (the real positive result of c03; definition validated by a non-instance).
- eventually_boring (:231): THIN. Holds for every antitone ℕ sequence; no machine, no K.
- total_interest (:236): THIN / definitional telescoping; docstring claims K, statement has none; same shape as the already-published Lean lemma recorded at lit/prior_art.md:178-182 (that preprint UNFETCHED by me).
- total_interest_limit (:321): THIN. Telescoping + limit; the "initial" term is the designer's fallback at the single step t = 0; index units.
- no_computable_boredom_time (:248): CONTENT, sound, non-vacuous; but equivalent to c01 through a generic 6-line lemma (double counting), and not the strongest form (any-observer, any-family versions kernel-checked).
- permanent_boredom_undecidable (:272): CONTENT, sound; same c01-equivalence; not strongest (`permanent_not_re`); uniform in the datum only (`permanent_decidable_per_datum`).
- no_computable_boredom_time_bits (:401): CONTENT (same corollary in bit units, of c01's `bitLen_Kc_not_computable`).
- interest_nontrivial (:297), interest_infinitely_often (:349), total_interest_pos_infinitely_often (:366): THIN. They see only the fallback; the sharp elementary truth is "iff x ≠ 0"; the non-degeneracy that matters is `late_interest` (absent from the probe).
- boredom_time_exists_noncomputably (:418): sound CONTROL.
- every_boredom_time_noncomputable (:424): DEFINITIONAL restatement of the headline (one-line currying).
- not_permanent_iff_witness (:430): THIN (push_neg + antitone). permanent_iff_eq_Kc (:441): supporting; it is the lemma that exposes the c01 equivalence.
- Kc_not_computable (:71), bitLen_Kc_not_computable (:125): CONTENT but they are c01's (copied verbatim), not c03's.

## 10. Verdict
NOT REFUTED as mathematics: every statement in probes/c03.lean is true, kernel-checked, hypothesis-free, with standard axioms only.
Verdict: MIXED. Three content statements (Kc is upper semicomputable via a primitive recursive antitone approximation; no computable modulus; permanence undecidable), where the two negative ones are c01 restated through a generic limit lemma; the remaining named companions (eventually_boring, total_interest, the non-degeneracy trio) are thin.
Informal-claim defects (none makes a Lean statement false): "within t steps" (it is evaln fuel), "code length"/"bits" (it is program index; a bit version exists only for the headline), "exactly its initial excess over K" (fallback + clock-origin artifact), "whether a datum is already boring for good is undecidable" (uniformly only), register row 21 (false for instantaneous interest: `plateau_before_progress`), register row 25 ("apparently is necessary" holds only for observers converging to Kc).

## 11. Repair (all kernel-checked unless marked)
Land c03 as ONE theorem family inside c01's file, with these statements instead of the probe's headline list:
 1. `Kt_primrec` + `Kt_antitone` + `Kt_eventually_eq` => `Kc_upperSemicomputable` (positive half).
 2. `generic_modulus_iff_computable` (generic TFAE) and `no_computable_boredom_time_any_observer` (every computable observer converging to Kc).
 3. `no_computable_boredom_time_on_any_family` (no infinite computable family of data) instead of the f = id case.
 4. `permanent_not_re` + `not_permanent_re` instead of bare undecidability; `permanent_boredom_undecidable_bits` for bit units; `permanent_decidable_per_datum` as the stated caveat.
 5. `no_computable_patience` as the S3.6 sentence; `plateau_before_progress` as the stated limit of the S3.4 sentence.
 6. `late_interest` as the non-degeneracy; `total_interest_pos_iff` if the fallback fact is kept at all.
 7. Demote `eventually_boring` / `total_interest` to unnamed lemmas with docstrings that say "any antitone ℕ sequence"; fix the :235 docstring; say "fuel", not "steps"; say "index", not "bits", or use `interestBits`; rename `Kt` (Levin's Kt; noted by the fidelity report).
 Count it with c01 as one uncomputability result.

## 12. Not checked
- Turing-degree form (every valid boredom-time function computes the halting problem): not attempted.
- Whether the Code numbering is additively optimal, so whether `bitLen ∘ Kc` is Kolmogorov complexity up to O(1): not checked (same open point as c01 skeptic O1).
- For a fixed s ≥ 1, decidability of {x | Kt s x = Kc x}: not checked (s = 0 slice is {0} by `total_interest_pos_iff` reasoning; x-slices are decidable).
- Whether the fallback index is never SELECTED for t ≥ 1 (needs ι(x) < encode (Code.const x)): not proved; only "not needed for well-definedness" is.
- Concrete plateau instance (s = 1, x = 9): compiler-evaluated only, not kernel-checked.
- Converse patience => undecidability: uncompiled.
- Mittal-Gupta arXiv:2606.11417 and all textbook citations: unfetched by me; taken from lit/prior_art.md and verdicts/c03_fidelity.md.

Files written by this skeptic (all under probes/, none named *Probe*): c03_skeptic_recompile2.out, c03_skeptic_02_checks.lean/.out, c03_skeptic_03_more.lean/.out, c03_skeptic_04_primrec.lean/.out, c03_skeptic_05_plateau.lean/.out, c03_skeptic_05b_plateau_noeval.lean/.out, c03_skeptic_06_late_interest.lean/.out, c03_skeptic_07_fallback_dead.lean/.out.
DONE
